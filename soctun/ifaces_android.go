//go:build android

package soctun

import (
	"errors"

	"tailscale.com/net/netmon"
)

// Android verbietet Apps die Netlink-Abfrage der Netzwerkschnittstellen; die App liefert sie (SetInterfaces).
func init() {
	netmon.RegisterInterfaceGetter(func() ([]netmon.Interface, error) {
		ifMu.Lock()
		defer ifMu.Unlock()
		if len(ifaces) == 0 {
			return nil, errors.New("noch keine Schnittstellen von der App")
		}
		return append([]netmon.Interface(nil), ifaces...), nil
	})
}
