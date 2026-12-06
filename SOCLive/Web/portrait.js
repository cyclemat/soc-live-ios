/* S.O.C. Live: Live-Ansicht im Hochformat – Kacheln in Originalgroesse untereinander statt winzig verkleinert.
   Nur Kachelseiten; Victron-/Heizungsseite, runde und Raster-Displays bleiben wie am Panel. */
(function(){
if(window.__socport)return;window.__socport=1;
var P='body.live.socp ';
var css=P+'.stage{display:block!important;overflow-y:auto!important;overflow-x:hidden!important;padding:0 0 16px!important;touch-action:pan-y}'
+P+'.bezel{padding:0!important;background:none!important;box-shadow:none!important;border-radius:0!important}'
+P+'#screenwrap{width:auto!important;height:auto!important;overflow:visible!important;border-radius:0!important}'
+P+'#screen{position:relative!important;transform:none!important;width:auto!important;height:auto!important;background:none!important;overflow:visible!important}'
+P+'#bg{display:none!important}'
+P+'.pbar{position:sticky;top:0;width:auto;z-index:4}'
+P+'.ptabs{max-width:none;overflow-x:auto;scrollbar-width:none;padding-right:8px}'
+P+'.ptabs::-webkit-scrollbar{display:none}'
+P+'.pstat,'+P+'.pgear,'+P+'.content>.drop{display:none!important}'
+P+'.content{position:relative!important;top:0!important;width:auto!important;height:auto!important;display:flex;flex-wrap:wrap;justify-content:center;align-content:flex-start;gap:12px;padding:12px 8px;zoom:var(--socz,1);touch-action:pan-y!important}'
+P+'.content>.tile{position:relative!important;left:auto!important;top:auto!important;flex:none}';
var st=document.createElement('style');st.textContent=css;document.head.appendChild(st);
var busy=false;
function fit(){
  if(busy)return;busy=true;
  try{
    var b=document.body,c=document.getElementById('content'),sg=document.getElementById('stage');
    if(!b||!c||!sg||!b.classList.contains('live'))return;
    var tiles=c.querySelectorAll(':scope>.tile');
    var on=window.innerWidth<window.innerHeight&&!b.classList.contains('round')&&!b.classList.contains('rgrid')
      &&!c.querySelector('.gxov,.heatlive');
    var was=b.classList.contains('socp');
    b.classList.toggle('socp',on);
    if(!on){if(was)setTimeout(function(){window.dispatchEvent(new Event('resize'));},0);return;}
    var mw=0;
    for(var i=0;i<tiles.length;i++){var t=tiles[i];
      var x=parseFloat(t.style.left)||0,y=parseFloat(t.style.top)||0;
      t.style.order=String(Math.round(y)*4096+Math.round(x));
      mw=Math.max(mw,t.offsetWidth);}
    var z=mw?Math.max(.45,Math.min(1.2,(sg.clientWidth-4)/(mw+16))):1;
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
