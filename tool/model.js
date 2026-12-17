import {wheel,diagram,example,emblem,tokens} from './diagrams.js';
import * as THREE from 'three';
import {RoundedBoxGeometry} from 'three/addons/geometries/RoundedBoxGeometry.js';

const pi=Math.PI;
const normals=[[0,0,1],[1,0,0],[0,1,0],[0,-1,0],[-1,0,0],[0,0,-1]];
function material(color,metalness=.2){
  return new THREE.MeshStandardMaterial({color,metalness,roughness:.31});
}
function add(root,g,m){
  const item=new THREE.Mesh(g,m);
  root.add(item);
  return item;
}
function die(color=0x1257e5,pips=0xffffff){
  const obj=new THREE.Group();
  add(obj,new RoundedBoxGeometry(1.82,1.82,1.82,5,.19),material(color,.16));
  const white=material(pips,.03);
  const pip=new THREE.CircleGeometry(.137,40);
  const faces=[[4],[0,8],[0,4,8],[0,2,6,8],[0,2,4,6,8],[0,2,3,5,6,8]];
  faces.forEach((dots,i)=>{
    const group=new THREE.Group();
    group.quaternion.setFromUnitVectors(new THREE.Vector3(0,0,1),new THREE.Vector3(...normals[i]));
    for(const pos of dots){
      add(group,pip,white).position.set((pos%3-1)*.50,(Math.floor(pos/3)-1)*.50,.912);
    }
    obj.add(group);
  });
  return obj;
}
function coin(){
  const root=new THREE.Group();
  const side=material(0xd6a34c,.65);
  add(root,new THREE.CylinderGeometry(1.12,1.12,.18,100),side).rotation.x=pi/2;
  for(const [i,dir] of [1,-1].entries()){
    const canvas=document.createElement('canvas');
    canvas.width=canvas.height=512;
    const ctx=canvas.getContext('2d');
    ctx.fillStyle='#ffdb84';ctx.fillRect(0,0,512,512);
    ctx.lineWidth=6;ctx.strokeStyle='#ac7123';ctx.fillStyle='#a06414';
    for(const r of [208,235]){
      ctx.beginPath();ctx.arc(256,256,r,0,2*pi);ctx.stroke();
    }
    for(let j=0;j<90;j++){
      const angle=2*pi*j/90;
      ctx.fillRect(253+222*Math.cos(angle),253+222*Math.sin(angle),6,6);
    }
    if(i===1){
      ctx.textAlign='center';ctx.font='bold 300px Arial';ctx.fillText('1',256,357);
    }else{
      ctx.translate(256,256);
      for(let j=0;j<5;j++){
        ctx.rotate(2*pi/5);ctx.beginPath();ctx.ellipse(0,-88,46,73,0,0,pi*2);ctx.fill();
      }
      ctx.beginPath();ctx.arc(0,0,36,0,2*pi);ctx.fill();
    }
    const map=new THREE.CanvasTexture(canvas);
    map.colorSpace=THREE.SRGBColorSpace;
    const disk=add(root,new THREE.CircleGeometry(1.117,100),new THREE.MeshStandardMaterial({map,metalness:.33,roughness:.34}));
    disk.position.z=dir*.092; disk.rotation.y=i*pi;
    add(root,new THREE.TorusGeometry(1.10,.035,12,90),side).position.z=dir*.09;
  }
  return root;
}


// WebGL uses one context across every card and route. After drawing a scene,
// copy its frame to its own 2D canvas so idle models need no animation loop.
let renderer;
const activeViews=new Set();
const reduceMotion=window.matchMedia('(prefers-reduced-motion: reduce)');
let clock=0;
// One clock for all platform views. Only the active card moves during each
// slot. Stop requesting frames when all previews are hidden or off screen.
function refreshClock(){
  cancelAnimationFrame(clock);
  if(document.hidden || ![...activeViews].some(v=>v.visible && !v.reduced)){
    clock=0;
    return;
  }
  clock=requestAnimationFrame(tick);
}
function tick(now){
  for(const view of activeViews){
    if(view.visible && !view.reduced && !view.frame && now-view.lastDraw>=31 && view.motion(now*.001))view.draw();
  }
  clock=requestAnimationFrame(tick);
}
document.addEventListener('visibilitychange',refreshClock);
window.addEventListener('pageshow',refreshClock);
window.addEventListener('focus',refreshClock);
reduceMotion.addEventListener('change',()=>{
  // Older Flutter builds do not pass an explicit motion preference.
  for(const view of activeViews)if(!view.hasAttribute('data-reduce'))view.syncMotion();
});
function createRenderer(){
  const canvas=document.createElement('canvas');
  const context=canvas.getContext('webgl2',{alpha:true,antialias:true});
  if(!context)return;
  const engine=new THREE.WebGLRenderer({canvas,context,alpha:true,antialias:true});
  canvas.addEventListener('webglcontextrestored',()=>{
    for(const view of activeViews)view.draw();
    refreshClock();
  });
  return engine;
}
// The spinner and simulation header reuse the actual lab meshes.
function spinner(scene){
  const dial=wheel(scene);
  const cube=die(0xeaf4ff,0x1943ba), token=coin();
  cube.scale.setScalar(21);
  token.scale.setScalar(21);
  scene.add(cube,token);
  const idle=time=>{
    cube.rotation.set(.55+.16*Math.sin(time),-.56+time*.32,.24);
    cube.position.set(-137+4*Math.sin(time*.85),86+6*Math.cos(time*1.23),15);
    token.rotation.set(.29,.55+.42*Math.sin(time*1.25),-.26);
    token.position.set(135+3*Math.sin(time),-86+6*Math.sin(time*1.48),23);
  };
  idle(0);
  return {...dial,width:354,height:278,idle};
}
function labHeader(scene){
  const cube=die(), token=coin();
  cube.scale.setScalar(44);token.scale.setScalar(30);
  scene.add(cube,token);
  let yaw=0,seconds=0;
  const idle=time=>{
    seconds=time;
    cube.rotation.set(.42+.16*Math.sin(time),-.54+yaw+time*.35,.17);
    cube.position.set(-19,4*Math.sin(time*1.45),0);
    token.rotation.set(-.18,-.42+.34*Math.sin(time*1.92)+yaw,.17);
    token.position.set(49,-21+5*Math.cos(time*1.47),63);
  };
  return {width:204,height:157,idle,update([,,,angle]){yaw=angle;idle(seconds);}};
}

function lab(scene){
  const pieces=[coin(),die()];
  scene.add(...pieces);
  let stamp;
  return {perspective:true,update([sides,face,n,yaw,pitch,reduce]){
    const item=sides===2 ? pieces[0] : pieces[1];
    for(const piece of pieces)piece.visible=piece===item;
    const normal=new THREE.Vector3(...normals[sides===2?face*5:face]);
    const target=new THREE.Quaternion().setFromUnitVectors(normal,new THREE.Vector3(0,0,1));
    const tilt=new THREE.Quaternion().setFromEuler(new THREE.Euler(.24+pitch,-.33+yaw,.07));
    const final=tilt.multiply(target);
    const prev=item.quaternion.clone();
    const spin=!reduce && n>0 && stamp!==sides+':'+n;
    stamp=sides+':'+n;
    return elapsed=>{
      const f=spin?Math.min(elapsed/680,1):1;
      const t=1-Math.pow(1-f,3);
      item.quaternion.copy(prev).slerp(final,t);
      item.rotateOnWorldAxis(new THREE.Vector3(1,0,0),4*pi*t);
      if(sides===6)item.rotateOnWorldAxis(new THREE.Vector3(0,1,0),2*pi*t);
      // Short lift, impact, then a smaller rebound. Keep the final quaternion
      // exactly aligned with the sampled face even on rapid repeated throws.
      const flight=Math.min(1,f/.76);
      const bounce=Math.max(0,(f-.76)/.24);
      item.position.y=.21*4*flight*(1-flight)+.055*Math.sin(pi*bounce);
      item.position.z=-.64*Math.sin(pi*flight);
      const impact=(f-.76)/.045;
      item.scale.set(1,1-.055*Math.exp(-impact*impact),1);
      return f<1;
    };
  }};
}
// Reuse geometry, text textures and shader programs on return visits. Only the
// fixed illustrations participate: no DOM nodes, attempts or answers are kept.
const illustrations=new Map();
const maxIllustrations=12;
function disposeScene(scene){
  const resources=new Set();
  scene.traverse(o=>{
    if(o.isInstancedMesh)resources.add(o);
    if(o.geometry)resources.add(o.geometry);
    if(o.material?.map)resources.add(o.material.map);
    if(o.material)resources.add(o.material);
  });
  for(const entry of resources)entry.dispose();
}

function createView(data){
  const [type]=data;
  const build=type==='emblem'&&data[1]==='lab' ? labHeader :
    {wheel:spinner,diagram,example,emblem,tokens}[type]??lab;
  const scene=new THREE.Scene();
  const studio=build!==lab;
  scene.add(new THREE.HemisphereLight(0xffffff,0xc0d5ff,studio?1.72:1.95));
  const lights=type==='wheel' ? [[4,4,5,1.9],[-4,4,-1,2],[1,-4,5,.5]]
    :studio ? [[-4,6,5,2.32],[3,4,-2,2.85],[3,-2,5,.65]]
    : [[4,5,6,2.4],[-4,2,-3,3],[0,-4,4,.65]];
  for(const [x,y,z,intensity] of lights){
    const light=new THREE.DirectionalLight(0xffffff,intensity);
    light.position.set(x,y,z);scene.add(light);
  }
  const rig=new THREE.Group();
  scene.add(rig);
  const model=build(rig,data);
  const camera=studio ? new THREE.OrthographicCamera(-1,1,1,-1,.1,1500)
    :new THREE.PerspectiveCamera(32,1,.1,30);
  camera.position.set(0,0,studio?500:5.7);
  const filter=type==='wheel' ? 'drop-shadow(3px 8px 5px rgba(0,9,32,.4))'
    :studio ? 'drop-shadow(2px 5px 3px rgba(24,43,86,.17))'
    :'drop-shadow(1px 7px 5px rgba(30,53,95,.14))';
  return {scene,model,rig,camera,filter};
}

function renderScale(){
  return Math.min(2,Math.max(1.65,window.devicePixelRatio));
}
function reserveSurface(width,height){
  const surface=renderer.domElement;
  if(surface.width<width||surface.height<height){
    renderer.setSize(Math.max(surface.width,width),Math.max(surface.height,height),false);
  }
  return surface;
}

// Prepare one static destination per idle period, after the first Flutter
// frame. A visit always wins the race. No extra platform views, renderer,
// timers or simulation attempts are needed.
function prepareDestinations(){
  if(!window.requestIdleCallback)return;
  const expires=performance.now()+2500;
  const queue=[[2,0,0,0,0,true],...['lab','ai','quiz','progress','bank'].map(id=>['emblem',id])];
  function next(deadline){
    if(document.hidden||performance.now()>expires||renderer.getContext().isContextLost()||
       ![...activeViews].some(v=>v.data?.[0]==='wheel'))return;
    if(deadline.timeRemaining()>=6){
      const data=queue.shift();
      const key=data[0]==='emblem'?JSON.stringify(data):'lab';
      if(!illustrations.has(key)&&illustrations.size<maxIllustrations){
        const view=createView(data);
        illustrations.set(key,view);
        if(key==='lab'){
          // Reserve room for the 178px simulation panel while idle. Growing
          // the shared WebGL buffer on the first coin frame stalls Chrome.
          const scale=renderScale();
          reserveSurface(Math.ceil(Math.min(640,window.innerWidth)*scale),Math.ceil(178*scale));
          // Compile the material on a tiny patch. Each visible draw resets
          // the viewport and scissor before copying into its own canvas.
          renderer.setViewport(0,0,2,2);
          renderer.setScissor(0,0,2,2);
          renderer.setScissorTest(true);
          renderer.render(view.scene,view.camera);
        }
      }
    }
    if(queue.length)window.requestIdleCallback(next);
  }
  window.requestIdleCallback(next);
}

class ProbabilityModel extends HTMLElement {
  static observedAttributes=['data-scene','data-reduce'];
  get reduced(){
    return this.hasAttribute('data-reduce') ? this.getAttribute('data-reduce')==='true' : reduceMotion.matches;
  }
  syncMotion(){
    if(this.rig){
      this.rig.position.set(0,0,0);
      this.rig.rotation.set(0,0,0);
      this.model.idle?.(0);
      this.apply();
    }
    refreshClock();
  }
  connectedCallback(){
    if(this.canvas)return;
    this.canvas=document.createElement('canvas');
    this.ctx=this.canvas.getContext('2d',{alpha:true});
    Object.assign(this.canvas.style,{display:'block',width:'100%',height:'100%'});
    this.replaceChildren(this.canvas);
    // Flutter lays out several HTML views in one frame. Read the observer's
    // dimensions instead of forcing a layout for every draw during a transition.
    this.width=this.height=0;
    this.observer=new ResizeObserver(([entry])=>{
      this.width=entry.contentRect.width;
      this.height=entry.contentRect.height;
      this.draw();
    });
    this.observer.observe(this);
    this.visibility=new IntersectionObserver(entries=>{
      this.visible=entries.at(-1).isIntersecting;
      refreshClock();
    });
    this.visibility.observe(this);
    activeViews.add(this);
    this.apply();
  }
  build(data,key){
    this.release();
    const [type]=data;
    this.cacheable=type==='diagram'||type==='wheel'||type==='emblem';
    this.moving=false;
    const view=illustrations.get(key)??createView(data);
    illustrations.delete(key);
    this.scene=view.scene;
    this.model=view.model;
    this.rig=view.rig;
    this.camera=view.camera;
    this.canvas.style.filter=view.filter;
  }
  motion(time){
    if(!this.model)return false;
    const [kind,variant]=this.data;
    const rig=this.rig;
    if(kind==='diagram'){
      // Each module has a turn in a four-part wave, then rests.
      const t=(time+8-variant*2)%8;
      if(t>=2&&!this.moving)return false;
      this.moving=t<2;
      const lift=this.moving ? Math.sin(t*pi/2)**2 : 0;
      rig.rotation.y=.245*lift;
      rig.rotation.x=-.095*lift;
      rig.position.y=2.8*lift;
      this.model.idle?.(this.moving ? t/2 : 0);
    }else if(kind==='wheel'){
      rig.rotation.y=.093*Math.sin(time*1.24);
      rig.rotation.x=.038*Math.cos(time*1.24);
      rig.position.y=1.8*Math.sin(time*1.55);
      this.model.idle(time);
    }else if(kind==='emblem'){
      rig.position.y=3*Math.sin(time*1.95);
      rig.rotation.y=.21*Math.sin(time*1.15);
      rig.rotation.z=.042*Math.cos(time*1.28);
      this.model.idle?.(time);
    }else if(kind==='example'||kind==='tokens'){
      if(this.data.at(-1))return false;
      rig.rotation.y=.073*Math.sin(time*1.5);
      rig.rotation.x=.042*Math.sin(time*1.2);
    }else{
      // Keep the chosen face readable and user's inspected angles stable.
      const [,,count,yaw,pitch]=this.data;
      if(count || yaw || pitch || this.data[5])return false;
      rig.rotation.y=.32*Math.sin(time*1.12);
      rig.rotation.z=.045*Math.sin(time*1.47);
      rig.position.y=.061*Math.sin(time*1.75);
    }
    return true;
  }
  draw(){
    const w=this.width, h=this.height;
    if(!this.model||!w||!h)return;
    const scale=renderScale();
    const width=Math.round(w*scale),height=Math.round(h*scale);
    if(this.canvas.width!==width||this.canvas.height!==height){
      this.canvas.width=width;this.canvas.height=height;
    }
    const camera=this.camera;
    if(this.model.perspective)camera.aspect=w/h;
    else{
      const k=Math.max(this.model.height/h,this.model.width/w)/2;
      camera.left=-k*w;camera.right=k*w;camera.top=k*h;camera.bottom=-k*h;
    }
    camera.updateProjectionMatrix();
    const surface=reserveSurface(width,height);
    renderer.setViewport(0,0,width,height);
    renderer.setScissor(0,0,width,height);
    renderer.setScissorTest(true);
    renderer.render(this.scene,camera);
    this.ctx.globalCompositeOperation='copy';
    this.ctx.drawImage(surface,0,surface.height-height,width,height,0,0,width,height);
    this.lastDraw=performance.now();
  }
  attributeChangedCallback(name,oldValue,newValue){
    if(!this.canvas || oldValue===newValue)return;
    if(name==='data-reduce')this.syncMotion();
    else this.apply();
  }
  apply(){
    const source=this.getAttribute('data-scene');
    if(!source)return;
    const data=JSON.parse(source);
    this.data=data;
    const kind=data[0];
    const prefix={wheel:1,diagram:3,example:4,emblem:2,tokens:4}[kind];
    const key=kind==='diagram' ? JSON.stringify([kind,data[1],data[2],data[5]])
      :kind==='emblem' && data[1]==='result' ? JSON.stringify([kind,data[1],data[4]])
      :prefix?JSON.stringify(data.slice(0,prefix)):'lab';
    cancelAnimationFrame(this.frame);
    this.frame=0;
    const fresh=key!==this.key;
    if(fresh){
      this.build(data,key);
      this.key=key;
    }
    if(key==='lab'){
      this.rig.rotation.set(0,0,0);
      this.rig.position.set(0,0,0);
    }
    if(key==='lab'||kind==='example'||kind==='tokens'){
      data[data.length-1]=this.reduced;
    }
    const animate=this.model.update(data);
    if(fresh && this.cacheable && !this.reduced){
      this.motion(performance.now()*.001);
    }
    if(!animate){this.draw();return;}
    const start=performance.now();
    const step=now=>{
      const more=animate(Math.max(now-start,0));
      this.draw();
      this.frame=more?requestAnimationFrame(step):0;
    };
    step(start);
  }
  release(){
    if(!this.scene)return;
    const {key,scene,model,rig,camera}=this;
    if(this.cacheable && !illustrations.has(key)){
      rig.position.set(0,0,0);
      rig.rotation.set(0,0,0);
      model.idle?.(0);
      illustrations.set(key,{scene,model,rig,camera,filter:this.canvas.style.filter});
      if(illustrations.size>maxIllustrations){
        const oldest=illustrations.keys().next().value;
        disposeScene(illustrations.get(oldest).scene);
        illustrations.delete(oldest);
      }
    }else{
      disposeScene(scene);
    }
    this.model=this.rig=this.camera=this.scene=this.key=null;
  }
  disconnectedCallback(){
    cancelAnimationFrame(this.frame);
    this.frame=0;
    activeViews.delete(this);
    this.visible=false;
    this.visibility?.disconnect();
    refreshClock();
    this.observer?.disconnect();
    this.release();
    this.canvas=null;this.ctx=null;
  }
}
try {
  renderer=createRenderer();
  if(renderer){
    customElements.define('mathhub-model',ProbabilityModel);
    window.addEventListener('flutter-first-frame',prepareDestinations,{once:true});
  }
} catch(error) {
  console.warn('MathHUB 3D',error);
}

