/* S.O.C. Live: Live-Ansicht im Hochformat – statt das ganze Panel winzig zu verkleinern:
   Kachelseiten: Kacheln in Originalgroesse untereinander (meist zwei nebeneinander).
   Victron-Uebersicht (Firmware ab 0.2.29): Kaesten untereinander, Reiterleiste unten am Rand.
   Heizungsseite (ab 0.2.29): Bedienung in voller Breite.
   Runde und Raster-Displays sowie die alte Vorschau (Firmware vor 0.2.29) bleiben wie am Panel. */
(function(){
if(window.__socport)return;window.__socport=1;
var P='body.live.socp ',T='body.live.socp.soct ',G='body.live.socp.socg ',H='body.live.socp.soch ',L='body.live.socp.socl ';
var css=
 P+'.stage{display:block!important;overflow-y:auto!important;overflow-x:hidden!important;padding:0!important;touch-action:pan-y}'
+P+'.bezel{padding:0!important;background:none!important;box-shadow:none!important;border-radius:0!important}'
+P+'#screenwrap{width:auto!important;height:auto!important;overflow:visible!important;border-radius:0!important}'
+P+'#screen{position:relative!important;transform:none!important;width:auto!important;height:auto!important;background:none!important;overflow:visible!important}'
+P+'#bg{display:none!important}'
+P+'.pbar{position:sticky;top:0;width:auto;z-index:4}'
+P+'.ptabs{max-width:none;overflow-x:auto;scrollbar-width:none;padding-right:8px}'
+P+'.ptabs::-webkit-scrollbar{display:none}'
+P+'.pstat,'+P+'.pgear,'+P+'.content>.drop{display:none!important}'
+P+'.content{position:relative!important;top:0!important;width:auto!important;height:auto!important;zoom:var(--socz,1);touch-action:pan-y!important}'
/* Kacheln */
+T+'.content{display:flex;flex-wrap:wrap;justify-content:center;align-content:flex-start;gap:12px;padding:12px 8px 16px}'
+T+'.content>.tile{position:relative!important;left:auto!important;top:auto!important;flex:none}'
/* Heizung */
+H+'.content{display:block;padding:12px 10px 16px}'
+H+'.heatlive{position:relative!important;inset:auto!important;overflow:visible!important;max-width:640px;margin:0 auto}'
/* Wasserwaage (Firmware ab 0.2.30) */
+L+'.content{display:block}'
+L+'.levlive{position:relative!important;inset:auto!important;padding:24px 12px 32px}'
+L+'.levrow{flex-direction:column;gap:20px}'
+L+'.levtop svg{width:100%!important}'
+L+'.levlib svg{width:min(70vw,320px)!important}'
/* Victron */
+G+'.content{display:block}'
+G+'.gxov{position:relative!important;inset:auto!important}'
+G+'.gxarea{position:relative!important;height:auto!important;overflow:visible!important;padding:12px 10px 96px}'
+G+'.gxarea>.gxb{position:relative!important;left:auto!important;top:auto!important;width:auto!important;margin:0 0 12px}'
+G+'.gxarea>svg,'+G+'.gxarea>.gxring{left:50%!important;transform:translateX(-50%)}'
+G+'.gxl{display:none!important}'
+G+'.gxhint{position:static!important;transform:none!important;display:block;white-space:normal;text-align:center;background:none!important;margin:0 0 12px}'
+G+'.gxempty{position:static!important;margin:40px 0}'
+G+'.gxlvs{padding:0;gap:12px;grid-template-columns:repeat(auto-fill,minmax(160px,1fr))}'
+G+'.gxnote{margin:0 0 10px}'
+G+'.gxpills{padding:0 0 12px;flex-wrap:wrap}'
+G+'.gxnav{position:fixed!important;left:0;right:0;bottom:0;top:auto!important;z-index:5;padding-bottom:env(safe-area-inset-bottom)}'
+G+'.gxnav span{font-size:13px!important;gap:2px!important}';
var st=document.createElement('style');st.textContent=css;document.head.appendChild(st);
var busy=false;
function fit(){
  if(busy)return;busy=true;
  try{
    var b=document.body,c=document.getElementById('content'),sg=document.getElementById('stage');
    if(!b||!c||!sg||!b.classList.contains('live'))return;
    var portrait=window.innerWidth<window.innerHeight&&!b.classList.contains('round')&&!b.classList.contains('rgrid');
    var gx=c.querySelector('.gxov'),heat=c.querySelector('.heatlive'),lev=c.querySelector('.levlive');
    var mode=!portrait?'':heat?'h':lev?'l':gx?(gx.classList.contains('live')?'g':''):'t';
    var was=b.classList.contains('socp');
    b.classList.toggle('socp',!!mode);
    b.classList.toggle('soct',mode==='t');
    b.classList.toggle('socg',mode==='g');
    b.classList.toggle('soch',mode==='h');
    b.classList.toggle('socl',mode==='l');
    var area=c.querySelector('.gxarea');
    if(!mode){
      if(area)area.style.paddingTop='';
      if(was)setTimeout(function(){window.dispatchEvent(new Event('resize'));},0);
      return;
    }
    var sw=sg.clientWidth,z=1;
    if(mode==='t'){
      var tiles=c.querySelectorAll(':scope>.tile'),mw=0;
      for(var i=0;i<tiles.length;i++){var t=tiles[i];
        var x=parseFloat(t.style.left)||0,y=parseFloat(t.style.top)||0;
        t.style.order=String(Math.round(y)*4096+Math.round(x));
        mw=Math.max(mw,t.offsetWidth);}
      z=mw?Math.max(.45,Math.min(1.2,(sw-4)/(mw+16))):1;
    }else if(mode==='g'){
      z=Math.max(.6,Math.min(1.2,(sw-4)/440));
      if(area){
        /* Kurzinfo: Ring und Texte bleiben uebereinander (absolut), alles andere fliesst darunter */
        var ab=area.querySelectorAll(':scope>svg,:scope>.gxring'),bot=0;
        for(var j=0;j<ab.length;j++){var e=ab[j];
          var h=e.tagName.toLowerCase()==='svg'?(parseFloat(e.getAttribute('height'))||0):e.offsetHeight;
          bot=Math.max(bot,(parseFloat(e.style.top)||0)+h);}
        area.style.paddingTop=ab.length?(bot+16)+'px':'';
      }
    }
    c.style.setProperty('--socz',z.toFixed(3));
  }finally{busy=false;}
}
function hook(){
  var c=document.getElementById('content');
  if(!c){setTimeout(hook,100);return;}
  new MutationObserver(fit).observe(c,{childList:true});
  window.addEventListener('resize',function(){if(!busy)setTimeout(fit,0);});
  fit();
}
hook();
})();
