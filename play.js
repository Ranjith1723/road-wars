'use strict';
const el=id=>document.getElementById(id);
const canvas=el('canvas'),hint=el('hint'),start=el('play'),sensor=el('sensor');
const mobile=matchMedia('(pointer:coarse)').matches;
if(mobile){canvas.width=960;canvas.height=540}
window.rwHasTilt=false;
window.rwRoll=0;
let listening=false;
function rotate(e){
 if(!Number.isFinite(e.beta)||!Number.isFinite(e.gamma))return;
 const angle=screen.orientation?.angle??window.orientation??0;
 const axis=angle===90?e.beta:angle===270||angle===-90?-e.beta:e.gamma;
 window.rwRoll=axis*.155;
 window.rwHasTilt=true;
 hint.textContent='Motion enabled. Choose Tilt and tap Center Tilt while holding your phone level.';
 sensor.hidden=true;
}
async function requestTilt(){
 try{
  const Orientation=window.DeviceOrientationEvent;
  if(!Orientation)throw Error();
  if(Orientation.requestPermission && await Orientation.requestPermission()!=='granted')throw Error();
  if(!listening)window.addEventListener('deviceorientation',rotate);
  listening=true;
  hint.textContent='Waiting for motion data…';
  setTimeout(()=>{if(!window.rwHasTilt)hint.textContent='No motion data. Wheel and arrow steering are available.'},2500);
 }catch{
  hint.textContent='Motion unavailable. You can still steer with arrows or the wheel.';
  sensor.textContent='Tilt blocked · use wheel';
  setTimeout(()=>sensor.hidden=true,3000);
 }
}
el('allow').onclick=requestTilt;
sensor.onclick=requestTilt;
window.addEventListener('orientationchange',()=>window.rwHasTilt=false);
document.addEventListener('contextmenu',e=>e.preventDefault());
const baseFetch=window.fetch.bind(window);
window.fetch=async(file,options)=>{
 if(!['game.wasm','game.pck'].includes(file))return baseFetch(file,options);
 const r=await baseFetch(file+'.bin?v=c1a3fc0',options);
 if(!r.ok)throw Error('Game download failed. Reload to retry.');
 return new Response(r.body.pipeThrough(new DecompressionStream('gzip')),{headers:{'Content-Type':file.endsWith('wasm')?'application/wasm':'application/octet-stream'}});
};
start.onclick=async()=>{
 if(!window.DecompressionStream||!Engine.isWebGLAvailable(2)){
  el('status').textContent='Open this link in a current browser with WebGL 2 enabled.';return;
 }
 start.disabled=true;
 el('status').textContent='Downloading the game…';
 el('bar').hidden=false;
 if(mobile && document.documentElement.requestFullscreen)document.documentElement.requestFullscreen().catch(()=>{});
 try{
  const engine=new Engine({executable:'game',canvas,canvasResizePolicy:0,focusCanvas:true,ensureCrossOriginIsolationHeaders:false,fileSizes:{"game.wasm": 38034280, "game.pck": 28725360}});
  await engine.startGame({onProgress:(n,total)=>{
   if(total){el('bar').value=n/total;el('status').textContent=n===total?'Preparing the track…':'Loading  '+Math.floor(100*n/total)+'%'}
  }});
  el('launch').hidden=true;
  setInterval(()=>{sensor.hidden=!mobile||window.rwHasTilt||!window.rwTiltSelected},300);
  canvas.focus();
 }catch(err){
  console.error(err);
  el('status').textContent='Could not start. '+err;
  start.disabled=false;start.textContent='RELOAD';start.onclick=()=>location.reload();
 }
};

