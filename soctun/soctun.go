// Package soctun: Tailscale in der App "S.O.C. Live" – per gomobile gebaut (iOS: GitHub-Action build-ipa.yml,
// Android: tools/build_apk.py im Hauptprojekt). Gleicher Code wie app/android/soctun in simple-open-camper.
//
// Ein eigener Tailscale-Knoten (tailscale.com/tsnet, BSD-3) laeuft nur, solange die App ihn braucht – ohne VPN,
// ohne die Tailscale-App. Ein kleiner Weiterleiter auf 127.0.0.1 reicht die Anfragen der WebView ueber das Tailnet
// an das Panel weiter (Adresse = Tailnet-IP oder MagicDNS-Name des Panels).
//
// Android verbietet Apps die Netlink-Abfrage der Netzwerkschnittstellen; die App liefert sie deshalb selbst
// (SetInterfaces, aus java.net.NetworkInterface).
package soctun

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log"
	"net"
	"net/http"
	"net/http/httputil"
	"os"
	"runtime"
	"sort"
	"strconv"
	"strings"
	"sync"
	"time"

	"tailscale.com/ipn"
	"tailscale.com/net/netmon"
	"tailscale.com/tsnet"
)

const fixedPort = 47820 // fester Port: Cookies/Speicher der WebView bleiben gleich

var (
	mu       sync.Mutex
	srv      *tsnet.Server
	httpSrv  *http.Server
	port     int
	target   string
	lastErr  string
	logMu    sync.Mutex // eigene Sperre: Tailscale protokolliert auch, waehrend Start() mu haelt
	logLines []string
	ifaces   []netmon.Interface
	ifMu     sync.Mutex
	loginReq bool
)

func logf(format string, a ...any) {
	s := fmt.Sprintf(format, a...)
	log.Print("soctun: " + s) // landet im Android-Protokoll (Tag GoLog)
	logMu.Lock()
	logLines = append(logLines, time.Now().Format("15:04:05 ")+s)
	if len(logLines) > 200 {
		logLines = logLines[len(logLines)-200:]
	}
	logMu.Unlock()
}

func init() {
	// Keine Protokolle an log.tailscale.io
	os.Setenv("TS_NO_LOGS_NO_SUPPORT", "true")
	// Android: Schnittstellen kommen von der App (ifaces_android.go). iOS liest sie selbst.
}

// SetInterfaces: je Zeile "name|index|mtu|up|loopback|adresse/praefix,adresse/praefix" (aus Java).
func SetInterfaces(s string) {
	var out []netmon.Interface
	for _, ln := range strings.Split(s, "\n") {
		f := strings.Split(strings.TrimSpace(ln), "|")
		if len(f) < 6 {
			continue
		}
		idx, _ := strconv.Atoi(f[1])
		mtu, _ := strconv.Atoi(f[2])
		var flags net.Flags
		if f[3] == "1" {
			flags |= net.FlagUp | net.FlagRunning
		}
		if f[4] == "1" {
			flags |= net.FlagLoopback
		} else {
			flags |= net.FlagMulticast | net.FlagBroadcast
		}
		ni := &net.Interface{Index: idx, MTU: mtu, Name: f[0], Flags: flags}
		var addrs []net.Addr
		for _, a := range strings.Split(f[5], ",") {
			if a == "" {
				continue
			}
			if ip, pfx, err := net.ParseCIDR(a); err == nil {
				pfx.IP = ip
				addrs = append(addrs, pfx)
			}
		}
		out = append(out, netmon.Interface{Interface: ni, AltAddrs: addrs})
	}
	ifMu.Lock()
	ifaces = out
	ifMu.Unlock()
}

// Start: Knoten starten (dir = Speicherort des Zustands, authKey leer = Anmeldung per Link) und Weiterleiter oeffnen.
// Gibt den lokalen Port zurueck.
func Start(dir, hostname, authKey, controlURL string) (int, error) {
	mu.Lock()
	defer mu.Unlock()
	if srv != nil {
		return port, nil
	}
	lastErr = ""
	// Android hat kein HOME/Cache-Verzeichnis: Tailscale sucht dort seinen Protokoll-Zustand ("no safe place found")
	os.MkdirAll(dir, 0o700)
	os.Setenv("TS_LOGS_DIR", dir)
	if os.Getenv("HOME") == "" {
		os.Setenv("HOME", dir)
	}
	if os.Getenv("XDG_CACHE_HOME") == "" {
		os.Setenv("XDG_CACHE_HOME", dir)
	}
	s := &tsnet.Server{
		Dir:        dir,
		Hostname:   hostname,
		AuthKey:    authKey,
		ControlURL: controlURL,
		Logf:       tsLogf, // nur Wichtiges ins Protokoll
		UserLogf:   logf,
	}
	// Haengt der Start? Nach 20 s alle Goroutinen ins Protokoll (Fehlersuche)
	started := make(chan struct{})
	go func() {
		select {
		case <-started:
		case <-time.After(20 * time.Second):
			buf := make([]byte, 1<<20)
			n := runtime.Stack(buf, true)
			for _, ln := range strings.Split(string(buf[:n]), "\n") {
				log.Print("stack: " + ln)
			}
		}
	}()
	err := s.Start()
	close(started)
	if err != nil {
		lastErr = err.Error()
		return 0, err
	}
	srv = s
	ln, err := net.Listen("tcp", fmt.Sprintf("127.0.0.1:%d", fixedPort))
	if err != nil {
		ln, err = net.Listen("tcp", "127.0.0.1:0")
	}
	if err != nil {
		lastErr = err.Error()
		return 0, err
	}
	port = ln.Addr().(*net.TCPAddr).Port
	// Keine offenen Verbindungen halten: das Panel hat nur wenige Sockets, und verschwindet das Handy (App im
	// Hintergrund, kein Netz), haengen offene Verbindungen dort fest.
	tr := &http.Transport{
		DialContext:       s.Dial,
		DisableKeepAlives: true,
	}
	rp := &httputil.ReverseProxy{
		Director: func(r *http.Request) {
			mu.Lock()
			t := target
			mu.Unlock()
			if !strings.Contains(t, ":") || strings.HasSuffix(t, "]") {
				t += ":80"
			}
			r.URL.Scheme = "http"
			r.URL.Host = t
			r.Host = strings.TrimSuffix(t, ":80")
		},
		Transport:     tr,
		FlushInterval: -1,
		ErrorHandler: func(w http.ResponseWriter, r *http.Request, err error) {
			logf("Weiterleiten: %v", err)
			w.Header().Set("Content-Type", "application/json")
			w.WriteHeader(http.StatusBadGateway)
			b, _ := json.Marshal(map[string]string{"error": "Panel über Tailscale nicht erreichbar: " + err.Error()})
			w.Write(b)
		},
	}
	httpSrv = &http.Server{Handler: rp, ReadHeaderTimeout: 20 * time.Second}
	go httpSrv.Serve(ln)
	logf("Weiterleiter auf 127.0.0.1:%d", port)
	return port, nil
}

// tsLogf: Meldungen von Tailscale selbst – nur, was bei der Fehlersuche hilft (Anmeldung, Steuerserver, Netz, Fehler)
func tsLogf(format string, a ...any) {
	s := fmt.Sprintf(format, a...)
	log.Print("ts: " + s) // Beta: alles ins Android-Protokoll (Tag GoLog)
	l := strings.ToLower(s)
	for _, k := range []string{"auth", "login", "control", "netmon", "interface", "dns", "error", "fail", "derp", "state", "magicsock: home", "peerapi"} {
		if strings.Contains(l, k) {
			if len(s) > 300 {
				s = s[:300]
			}
			logf("ts: %s", s)
			return
		}
	}
}

// SetTarget: Adresse des Panels im Tailnet (100.x.y.z oder Name, optional :Port).
func SetTarget(host string) {
	mu.Lock()
	target = strings.TrimSpace(host)
	mu.Unlock()
}

// Status als JSON: state (NoState, NeedsLogin, Starting, Running …), auth_url, ip, name, error, port.
func Status() string {
	mu.Lock()
	s := srv
	p := port
	e := lastErr
	mu.Unlock()
	o := map[string]any{"state": "Stopped", "port": p, "error": e}
	if s != nil {
		lc, err := s.LocalClient()
		if err == nil {
			ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
			st, err := lc.StatusWithoutPeers(ctx)
			if err == nil {
				o["state"] = st.BackendState
				o["auth_url"] = st.AuthURL
				if len(st.TailscaleIPs) > 0 {
					o["ip"] = st.TailscaleIPs[0].String()
				}
				if st.Self != nil {
					o["name"] = strings.TrimSuffix(st.Self.DNSName, ".")
				}
				// Ohne Auth-Key: Anmeldung per Link einmal anstossen
				if st.BackendState == ipn.NeedsLogin.String() && st.AuthURL == "" {
					mu.Lock()
					first := !loginReq
					loginReq = true
					mu.Unlock()
					if first {
						go func() {
							c2, cn := context.WithTimeout(context.Background(), 20*time.Second)
							defer cn()
							if err := lc.StartLoginInteractive(c2); err != nil {
								logf("Anmeldung: %v", err)
							}
						}()
					}
				}
			} else {
				o["error"] = err.Error()
			}
			cancel()
		}
	}
	b, _ := json.Marshal(o)
	return string(b)
}

// Log: letzte Meldungen (fuer die Einrichtungsseite).
func Log() string {
	logMu.Lock()
	defer logMu.Unlock()
	return strings.Join(logLines, "\n")
}

// Stop: Weiterleiter und Knoten beenden (Anmeldung bleibt im Zustand gespeichert).
func Stop() {
	mu.Lock()
	h, s := httpSrv, srv
	httpSrv, srv, port, loginReq = nil, nil, 0, false
	mu.Unlock()
	if h != nil {
		h.Close()
	}
	if s != nil {
		s.Close()
	}
}

// Logout: abmelden und Zustand loeschen (naechster Start = neue Anmeldung).
func Logout(dir string) {
	mu.Lock()
	s := srv
	mu.Unlock()
	if s != nil {
		if lc, err := s.LocalClient(); err == nil {
			ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
			lc.Logout(ctx)
			cancel()
		}
	}
	Stop()
	if dir != "" {
		os.RemoveAll(dir)
	}
	log.Printf("soctun: abgemeldet")
}

// ---- Panels im Tailnet finden
// StartFind fragt alle Geraete im Tailnet (ausser sich selbst) an: GET http://<ip>/api/auth – ein Panel antwortet ohne
// Anmeldung mit {"setup":…,"authed":…}. Ergebnis per FindResult() abholen.

type found struct {
	Name   string `json:"name"` // Hostname im Tailnet
	DNS    string `json:"dns"`  // voller MagicDNS-Name
	IP     string `json:"ip"`   // 100.x
	OS     string `json:"os"`
	Online bool   `json:"online"`
	Panel  bool   `json:"panel"` // antwortet wie ein S.O.C.-Panel
}

var (
	findMu      sync.Mutex
	findRunning bool
	findList    []found
	findErr     string
)

func StartFind() {
	findMu.Lock()
	if findRunning {
		findMu.Unlock()
		return
	}
	findRunning, findList, findErr = true, nil, ""
	findMu.Unlock()
	go func() {
		list, err := doFind()
		findMu.Lock()
		findRunning, findList = false, list
		if err != nil {
			findErr = err.Error()
		}
		findMu.Unlock()
	}()
}

// FindResult als JSON: {"running":bool,"error":"…","devices":[…]} – Panels zuerst.
func FindResult() string {
	findMu.Lock()
	defer findMu.Unlock()
	b, _ := json.Marshal(map[string]any{"running": findRunning, "error": findErr, "devices": findList})
	return string(b)
}

func doFind() ([]found, error) {
	mu.Lock()
	s := srv
	mu.Unlock()
	if s == nil {
		return nil, errors.New("Tailscale läuft nicht")
	}
	lc, err := s.LocalClient()
	if err != nil {
		return nil, err
	}
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	st, err := lc.Status(ctx)
	cancel()
	if err != nil {
		return nil, err
	}
	var devs []found
	for _, p := range st.Peer {
		if len(p.TailscaleIPs) == 0 {
			continue
		}
		devs = append(devs, found{Name: p.HostName, DNS: strings.TrimSuffix(p.DNSName, "."), IP: p.TailscaleIPs[0].String(),
			OS: p.OS, Online: p.Online})
	}
	cl := &http.Client{Timeout: 5 * time.Second, Transport: &http.Transport{DialContext: s.Dial}}
	var wg sync.WaitGroup
	sem := make(chan struct{}, 8)
	for i := range devs {
		wg.Add(1)
		go func(d *found) {
			defer wg.Done()
			sem <- struct{}{}
			defer func() { <-sem }()
			r, err := cl.Get("http://" + d.IP + "/api/auth")
			if err != nil {
				return
			}
			defer r.Body.Close()
			var m map[string]any
			if json.NewDecoder(io.LimitReader(r.Body, 4096)).Decode(&m) == nil {
				_, a := m["setup"]
				_, b := m["authed"]
				d.Panel = a && b
				d.Online = true
			}
		}(&devs[i])
	}
	wg.Wait()
	sort.SliceStable(devs, func(i, j int) bool {
		if devs[i].Panel != devs[j].Panel {
			return devs[i].Panel
		}
		if devs[i].Online != devs[j].Online {
			return devs[i].Online
		}
		return devs[i].Name < devs[j].Name
	})
	logf("Suche: %d Geräte im Tailnet", len(devs))
	return devs, nil
}
