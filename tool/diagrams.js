import * as T from 'three';
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';

const {PI,cos,sin}=Math;
const tau=2*PI;
const surface=(color,metalness=.08,roughness=.36)=>
  new T.MeshStandardMaterial({color,metalness,roughness});
const flat=color=>new T.MeshBasicMaterial({color});

function mesh(parent,geometry,material,x=0,y=0,z=0){
  const object=new T.Mesh(geometry, material.isMaterial ? material : surface(material));
  object.position.set(x,y,z);
  parent.add(object);
  return object;
}
function group(parent,x=0,y=0,z=0){
  const object=new T.Group();
  object.position.set(x,y,z);
  parent.add(object);
  return object;
}
function box(parent,x,y,z,w,h,d,r,color){
  return mesh(parent,new RoundedBoxGeometry(w,h,d,2,r),color,x,y,z);
}
function disc(parent,x,y,z,r,depth,color){
  const item=mesh(parent,new T.CylinderGeometry(r,r,depth,r>50?128:48),color,x,y,z);
  item.rotation.x=PI/2;
  return item;
}
function rim(parent,x,y,z,r,width,color){
  return mesh(parent,new T.TorusGeometry(r,width,10,r>50?128:48),color,x,y,z);
}
function rod(parent,a,b,width,color){
  const start=new T.Vector3(...a),end=new T.Vector3(...b);
  const at=start.clone().lerp(end,.5);
  const item=mesh(parent,new T.CylinderGeometry(width,width,start.distanceTo(end),12),color,...at);
  item.quaternion.setFromUnitVectors(new T.Vector3(0,1,0),end.sub(start).normalize());
}
function ink(parent,text,x,y,z,size,color){
  const canvas=document.createElement('canvas');
  canvas.width=256; canvas.height=128;
  const pen=canvas.getContext('2d');
  pen.fillStyle='white'; pen.font='bold 88px Arial, sans-serif';
  pen.textAlign='center'; pen.textBaseline='middle';
  pen.fillText(text,128,69);
  const map=new T.CanvasTexture(canvas);
  map.colorSpace=T.SRGBColorSpace;
  return mesh(parent,new T.PlaneGeometry(size*2.9,size*1.45),
    new T.MeshBasicMaterial({map,color,transparent:true,depthWrite:false}),x,y,z);
}
function extrude(shape,depth,bevel){
  return new T.ExtrudeGeometry(shape,{depth,curveSegments:24,
    bevelSegments:3,bevelSize:bevel,bevelThickness:bevel});
}

// The pointer is attached to the casing. The rotor and its upright labels
// use exactly the same turn count as the accessible Flutter wheel.
export function wheel(scene){
  const root=group(scene,0,-3,0);
  root.rotation.set(-.36,-.25,0,'YXZ');
  const dark=surface(0x0c235e,.25), steel=surface(0xb3e1ff,.27,.22);
  disc(root,0,0,-12,124,25,dark);
  rim(root,0,0,-23,121.7,2.5,steel);
  rim(root,0,0,-15,123.5,1.65,flat(0x479aff));
  rim(root,0,0,-2,122.6,2.4,steel);
  rim(root,0,0,-8,124,1.8,flat(0x528cff));
  rim(root,0,0,1,110,1,flat(0x70cfff));
  rim(root,0,0,1,111.5,1.55,0x081d4a);
  // Graduation marks on the fixed bezel.
  const ticks=new T.InstancedMesh(new T.BoxGeometry(1,1,1),flat(0xa6daff),80);
  const matrix=new T.Object3D();
  for(let i=0;i<80;i++){
    const angle=i*tau/80;
    matrix.position.set(116.8*sin(angle),116.8*cos(angle),.3);
    matrix.rotation.z=-angle;
    matrix.scale.set(i%5 ? .85 : 1.9, i%5 ? 3.1 : 6.6,.55);
    matrix.updateMatrix();
    ticks.setMatrixAt(i,matrix.matrix);
  }
  root.add(ticks);
  const rotor=group(root);
  const sector=new T.Shape();
  sector.absarc(0,0,108,3*PI/8+.022,5*PI/8-.022);
  sector.absarc(0,0,24,5*PI/8-.081,3*PI/8+.081,true);
  sector.closePath();
  const slice=extrude(sector,6,1.35);
  const sectors=[];
  for(let i=0;i<8;i++){
    const piece=group(rotor);
    piece.rotation.z=-i*PI/4;
    const face=mesh(piece,slice,surface(0x326aed,.06,.26));
    const number=ink(piece,i+1,0,73,8,25,0xffffff);
    sectors.push({piece,face,number});
  }
  disc(root,0,0,7,29,14,dark);
  rim(root,0,0,14,26.8,1.6,steel);
  disc(root,0,0,15,24.8,4,0xffffff);
  const arrow=group(root,0,0,17.5);
  const blue=flat(0x133773);
  mesh(arrow,new T.TorusGeometry(9.4,1.3,10,44,PI*1.69),blue).rotation.z=.76;
  const tip=new T.Shape();
  tip.moveTo(3,5);tip.lineTo(10,11.5);tip.lineTo(11,2);tip.closePath();
  mesh(arrow,extrude(tip,.32,.35),blue);
  const pointer=new T.Shape();
  pointer.moveTo(-11,131);pointer.lineTo(0,98);pointer.lineTo(11,131);pointer.closePath();
  const pivot=group(root,0,128,11);
  mesh(pivot,extrude(pointer,6,1.5),surface(0xffbe46,.12,.22),0,-128,0);
  disc(pivot,0,-4,8,4,2,0xfff2bf);
  return {width:272,height:272,update:([,selected,turns,result])=>{
    rotor.rotation.z=-turns*tau;
    pivot.rotation.z=-.13*Math.sin(turns*8*PI)**8;
    for(const [i,{piece,face,number}] of sectors.entries()){
      const hit=selected.includes(i+1);
      const landed=result===i+1;
      piece.position.z=landed?5:0;
      face.material.color.setHex(hit?0x46f5cc:0x2359ef);
      face.material.emissive.setHex(landed?0x234545:0x000000);
      number.material.color.setHex(hit?0x092b4b:0xffffff);
      number.rotation.z=-piece.rotation.z-rotor.rotation.z;
    }
  }};
}

function frequency(root,en,dark){
  const base=0x1746af;
  box(root,0,-37,0,155,5,27,2,base);
  box(root,-75,2,0,4,80,6,1.5,base);
  for(let i=0;i<14;i++) box(root,-70+10.6*i,2,-5,5,1.5,1,.3,0x427bc7);
  const points=[[-72,-24],[-57,24],[-40,-11],[-21,14],[-4,-5],[15,10],[33,-2],[50,5],[71,2]];
  const path=new T.Shape();
  path.moveTo(-72,-34);
  for (const [x,y] of points)path.lineTo(x,y);
  path.lineTo(71,-34);path.closePath();
  const body=mesh(root,extrude(path,9,.8),0x8ebeff,0,0,-4);
  // Light blue beneath the curve. Rounded cobalt line sits on its top edge.
  body.material.roughness=.48;
  for(let i=0;i<points.length;i++){
    const [x,y]=points[i];
    if(i)rod(root,[...points[i-1],6],[x,y,6],2,base);
    mesh(root,new T.SphereGeometry(4.5,20,14),0x1551dd,x,y,6);
    disc(root,x,y,10.3,2,.6,0xffffff);
  }
  ink(root,'0.5',51,21,6,14,dark?0xf2f7ff:0x1544a9);
  const cursor=mesh(root,new T.SphereGeometry(5.4,20,14),0xffbb35);
  cursor.visible=false;
  return t=>{
    cursor.visible=t>0;
    const position=t*(points.length-1), i=Math.min(points.length-2,Math.floor(position));
    const [x,y]=points[i], [u,v]=points[i+1];
    cursor.position.set(x+(u-x)*(position-i),y+(v-y)*(position-i),11);
  };
}
function outcomes(root,en){
  const emerald=0x008977;
  const first=en?'H':'G',second=en?'T':'A';
  const nodes=[];
  const node=(x,y,text,on=false)=>{
    const parent=group(root,x,y);
    nodes.push(parent);
    disc(parent,0,0,0,12.5,10,emerald);
    rim(parent,0,0,5,11.5,1.1,0x00957e);
    disc(parent,0,0,5.2,10.9,1,on?0x008372:0xf6fffc);
    ink(parent,text,0,0,6,text.length>1?11.4:13,on?0xffffff:0x005f55);
  };
  for(const [i,a] of [first,second].entries()){
    const y=i===0?23:-23;
    rod(root,[-68,0,0],[-4,y,0],2.3,emerald);
    for(const [j,b] of [first,second].entries()){
      const v=(1.5-i*2-j)*28.5;
      rod(root,[-4,y,0],[64,v,0],2,emerald);
      node(64,v,a+b,i!==j);
    }
    node(-4,y,a);
  }
  node(-68,0,'S',true);
  return t=>{
    for(const node of nodes){
      const phase=Math.max(0,Math.min(1,2*t-(node.position.x+68)/132));
      node.position.z=10*sin(PI*phase)**2;
      node.scale.setScalar(1+node.position.z*.012);
    }
  };
}
function complement(root){
  box(root,0,0,-6,148,88,14,7,0x7445da);
  box(root,0,0,1,144,84,5,2.5,0xbda6ff);
  disc(root,-19,0,8,33,12,0x7442e3);
  rim(root,-19,0,14,31,2.2,0x8955fc);
  disc(root,-19,0,14.2,29.5,1,0xf9f6ff);
  ink(root,'S',-59,30,4,13,0x462197);
  ink(root,'A',-19,0,15,23,0x5920c1);
  ink(root,'A′',42,0,4,22,0x45228b);
  const beads=[];
  for(const [x,y] of [[29,24],[55,19],[29,-20],[54,-24]]){
    beads.push(mesh(root,new T.SphereGeometry(5.8,24,16),0x713cd5,x,y,8));
  }
  return t=>beads.forEach((bead,i)=>{
    const phase=Math.max(0,Math.min(1,t*2.5-i*.45));
    bead.position.z=8+12*sin(PI*phase)**2;
  });
}
function bars(root,en,dark){
  const items=[];
  box(root,0,-37,0,163,6,42,3,0xd86213);
  for(const [i,n] of [3,5,7,9].entries()){
    const x=(i-1.5)*39,h=n*7.4;
    const bar=box(root,x,h/2-34,0,26,h,25,2.4,[0xffc891,0xffab57,0xf98626,0xe16005][i]);
    const label=ink(root,n,x,h-21,0,15,dark?0xffebcf:0xa63d04);
    items.push({bar,label,h});
  }
  return t=>items.forEach(({bar,label,h},i)=>{
    const phase=Math.max(0,Math.min(1,t*2.5-i*.45));
    const lift=6*sin(PI*phase)**2;
    bar.position.y=h/2-34+lift;
    label.position.y=h-21+lift;
  });
}
export function diagram(scene,[,index,en,,,dark]){
  const root=group(scene);
  const idle=[frequency,outcomes,complement,bars][index](root,en,dark);
  const pitch=[.32,.26,.48,.42][index],yaw=[-.36,-.35,-.34,-.4][index];
  return {width:184,height:128,idle,update:([,,,hover,compact])=>{
    root.position.x=compact ? 0 : 10;
    root.rotation.set(pitch-hover*.14,yaw+hover*.27,0,'YXZ');
    root.scale.setScalar(1+hover*.05);
  }};
}

// All highlighted indices are supplied by Dart, the same source used for
// the fraction and the screen-reader description next to each model.
export function example(scene,[,index,en,total]){
  const root=group(scene);
  const cells=[];
  const color=[0x215fe5,0x008473,0x7335db,0xe1650b][index];
  const pale=[0xb0cff5,0xaadfd4,0xcebafa,0xffc581][index];
  const columns=[5,3,5,total===60?12:20][index];
  const rows=total/columns;
  const gapX=[29,53,36,11][index];
  const gapY=[29,54,0,20][index];
  const pipSets=[[4],[0,8],[0,4,8],[0,2,6,8],[0,2,4,6,8],[0,2,3,5,6,8]];
  if(index===3){
    const tiles=new T.InstancedMesh(new RoundedBoxGeometry(9,17,4,1,1.7),surface(0xffffff),total);
    const stubs=new T.InstancedMesh(new T.BoxGeometry(7,1.4,.5),flat(0xfff4e4),total);
    root.add(tiles,stubs);
    const matrix=new T.Matrix4();
    const fill=new T.Color();
    cells.push(selected=>{
      for(let i=0;i<total;i++){
        const x=(i%columns-(columns-1)/2)*gapX,y=((rows-1)/2-Math.floor(i/columns))*gapY;
        const hit=selected.includes(i),z=hit?6:0;
        tiles.setMatrixAt(i,matrix.makeTranslation(x,y,z));
        tiles.setColorAt(i,fill.setHex(hit?color:pale));
        stubs.setMatrixAt(i,matrix.makeTranslation(x,y-4,z+2.2));
      }
      tiles.instanceMatrix.needsUpdate=tiles.instanceColor.needsUpdate=stubs.instanceMatrix.needsUpdate=true;
    });
  }else{
    const pip=new T.CircleGeometry(3.3,18);
    for(let i=0;i<total;i++){
      const item=group(root,(i%columns-(columns-1)/2)*gapX,((rows-1)/2-Math.floor(i/columns))*gapY,0);
      const body=surface(color);
      const print=flat(0xffffff);
      if(index===0){
        disc(item,0,0,0,12,5,body);
        rim(item,0,0,2.5,10.8,.65,body);
        const letter=ink(item,i<14?(en?'H':'G'):(en?'T':'A'),0,0,3,12,0xffffff);
        print.color=letter.material.color;
      }else if(index===1){
        box(item,0,0,0,41,41,26,5,body);
        for(const p of pipSets[i])mesh(item,pip,print,(p%3-1)*10,(Math.floor(p/3)-1)*10,13.1);
      }else{
        box(item,0,0,0,31,60,7,3,body);
        const number=ink(item,i+1,0,0,4,21,0xffffff);
        print.color=number.material.color;
      }
      cells.push(selected=>{
        const hit=selected.includes(i);
        item.position.z=hit?9:0;
        body.color.setHex(hit?color:pale);
        print.color.setHex(hit?0xffffff:0x243954);
      });
    }
  }
  let active,angle=0;
  return {width:[184,203,220,250][index],height:[168,148,112,145][index],
    update:([,,,,selected,yaw,pitch,reduce])=>{
      root.rotation.set(.33+pitch,-.24+yaw,0,'YXZ');
      root.scale.setScalar(1);
      if(active!==selected.join()){
        active=selected.join();
        cells.forEach(update=>update(selected));
        if(reduce)return;
        angle=angle>0?-.11:.11;
        return elapsed=>{
          const t=Math.min(1,elapsed/310);
          root.rotation.y=-.24+yaw+(1-t)**3*angle;
          root.scale.setScalar(1-.07*(1-t)**3);
          return t<1;
        };
      }
    }
  };
}

// Orbiting nodes and a faceted core illustrate the local opponent. A change
// of level rotates the assembly into place without a continuous render loop.
function network(root){
  const cage=new T.IcosahedronGeometry(52,0);
  const wire=new T.EdgesGeometry(cage);
  const edges=wire.getAttribute('position');
  const seen=new Set();
  const hub=surface(0xdcfaff,.3),beam=surface(0x8bcaff,.35);
  for(let k=0;k<edges.count;k+=2){
    const a=new T.Vector3().fromBufferAttribute(edges,k).toArray();
    const b=new T.Vector3().fromBufferAttribute(edges,k+1).toArray();
    rod(root,a,b,.64,beam);
    for(const v of [a,b]){
      if(seen.has(v.join()))continue;
      seen.add(v.join());
      mesh(root,new T.SphereGeometry(4.1,18,14),hub,...v);
    }
  }
  wire.dispose();cage.dispose();
  const stone=surface(0x437fff,.27,.21);
  stone.emissive.setHex(0x102163);
  // This non-indexed mesh can store one normal per face. Keep the facets
  // without compiling another shader the first time the duel opens.
  const crystal=new T.IcosahedronGeometry(39,1);
  crystal.computeVertexNormals();
  const core=mesh(root,crystal,stone);
  const orbit=group(root);
  orbit.rotation.set(1.29,-.39,.1);
  rim(orbit,0,0,0,75,1.75,surface(0x55fadb,.38));
  mesh(orbit,new T.SphereGeometry(6,28,18),0x75ffe8,-60,45,0);
  const hoop=group(root);
  hoop.rotation.set(1.16,.53,-.2);
  rim(hoop,0,0,0,68,.84,surface(0xa8cfff,.1));
  mesh(hoop,new T.SphereGeometry(4.8,18,16),0x93d6ff,0,-68,0);
  return (t,time)=>{
    core.rotation.set(t*.62+time*.25,.8+t*.65+time*.39,.58);
    stone.color.setHex([0x17c39c,0x407bff,0x995bff][Math.round(t)]);
    orbit.rotation.z=t*1.72+time*.76;
    hoop.rotation.z=-t*.8-time*.54;
  };
}
function studyCards(root,quiz){
  const pile=[];
  for(let i=0;i<3;i++){
    const item=group(root,(i-1)*33,0,(i-1)*12);
    box(item,0,0,0,71,88,6,3,[0x3261f2,0x2ad6b6,0xf7fbff][i]);
    if(i===2){
      ink(item,quiz?'?':'P(A)',0,14,3.5,quiz?33:20,0x1844be);
      for(let j=0;j<3;j++) box(item,j===2?-6:0,-8-j*8,3.5,j===2?32:44,3,.8,.4,j===0?0x6699fe:0x91b7ff);
    }else{
      rim(item,-20,29,3.5,5,1.5,0xcfffff);
      for(let j=0;j<3;j++)box(item,-18,14-j*8,3.5,16,2,.8,.4,0xc6f9ff);
    }
    pile.push(item);
  }
  return (t,time)=>pile.forEach((item,i)=>{
    item.rotation.z=(1-i)*(.32+.045*t+.047*sin(time*1.4));
    item.position.y=(i===1?9:0)+2.4*sin(time*1.6+i*1.7);
    item.position.x=(i-1)*(36+3*t);
  });
}
// One illuminated arc per completed module or correct answer.
// Keep the exact fraction in Flutter for keyboard and screen-reader users.
function scoreDial(root,total){
  const step=tau/total;
  disc(root,0,0,-6,59,15,surface(0x132e70,.26));
  rim(root,0,0,1,58,1.8,0x85baff);
  disc(root,0,0,0,38,9,surface(0x102555,.15));
  const section=new T.Shape();
  section.absarc(0,0,54,.05,step-.05);
  section.absarc(0,0,41,step-.06,.06,true);
  section.closePath();
  const geometry=extrude(section,5,1);
  const arcs=[],labels=[];
  for(let i=0;i<total;i++){
    const arc=mesh(root,geometry,0x3153a2);
    arc.rotation.z=PI/2-(i+1)*step;
    arcs.push(arc);
  }
  for(let i=0;i<=total;i++){
    const percent=Math.round(1000*i/total)/10;
    labels.push(ink(root,percent+'%',0,0,6,Number.isInteger(percent)?22:20,0xffffff));
  }
  const track=group(root);
  track.rotation.set(1.15,.34,0);
  rim(track,0,0,0,81,.85,0x7bafff);
  mesh(track,new T.SphereGeometry(4.4,18,12),0x62ffdf,81,0,0);
  return (score,time)=>{
    const count=Math.round(score);
    labels.forEach((label,i)=>label.visible=count===i);
    arcs.forEach((arc,i)=>{
      arc.material.color.setHex(i<count ? 0x4cf5ce : 0x355db0);
      arc.position.z=i<count?4+1.25*sin(time*2-i):1;
    });
    track.rotation.z=time*.79;
  };
}
export function emblem(scene,[,kind,,,total]){
  const root=group(scene);
  const score=kind==='progress'||kind==='result';
  const update=score ? scoreDial(root,total??(kind==='progress'?4:8))
    :kind==='ai'?network(root):studyCards(root,kind==='quiz');
  let current=0,seconds=0;
  return {width:190,height:145,idle(time){
    seconds=time;
    update(current,time);
  },update:([,,level,yaw])=>{
    current=level;
    update(level,seconds);
    root.rotation.set(-.19,-.28+yaw+(score?0:.12*level),.04,'YXZ');
  }};
}

// Each outcome is one object. The count is determined by the question.
// For a duel, lift the favourable outcomes only after an answer is locked in.
export function tokens(scene,[,kind,labels,colors]){
  const root=group(scene);
  const n=labels.length;
  const cols=n<=8?n:n===10?5:n%8===0?8:n%6===0?6:5;
  const rows=Math.ceil(n/cols), step=33;
  const items=[];
  const palette=[0xe5edff,0x315bd9,0xf45266,0x15bc98,0xffad36,0x8548e5];
  const ball=new T.SphereGeometry(13,24,18);
  const tile=new RoundedBoxGeometry(26,27,6,2,3);
  for(const [i,text] of labels.entries()){
    const item=group(root,(i%cols-(cols-1)/2)*step,((rows-1)/2-Math.floor(i/cols))*step);
    const paint=surface(palette[colors[i]??0],.12,.27);
    if(kind==='balls'){
      mesh(item,ball,paint);
      rim(item,0,0,0,12.95,.52,0xffffff).rotation.x=1.22;
    }else if(kind==='coins'){
      disc(item,0,0,0,13,5,paint);
      rim(item,0,0,2.5,11.6,.66,paint);
    }else{
      mesh(item,tile,paint);
      if(kind==='tickets'){
        box(item,0,-6.5,3,21,1.35,1,.4,0xffffff);
        for(let j=0;j<5;j++) box(item,(j-2)*3,-10,3,1,2,1,.3,0xffffff);
      }
    }
    if(text) ink(item,text,0,kind==='tickets'?4:0,3.7,text.length===1?15:13,colors[i]?0xffffff:0x193b82);
    items.push(item);
  }
  return {width:(cols+.45)*step,height:(rows+.55)*step,update:([,,,,hits,yaw,focus,reduce])=>{
    root.rotation.set(.29,-.18+yaw,0,'YXZ');
    for(const [i,item] of items.entries()){
      const hit=hits.includes(i);
      const mat=item.children[0].material;
      mat.color.setHex(hit?0x008b79:palette[colors[i]??0]);
      item.position.z=hit ? focus*11 : 0;
      item.scale.setScalar(!hit&&hits.length ? 1-.14*focus:1);
    }
    if(!reduce && !focus && !yaw && !hits.length){
      return elapsed=>{
        const t=Math.min(1,elapsed/300);
        root.rotation.y=-.18-.17*(1-t)**3;
        return t<1;
      };
    }
  }};
}
