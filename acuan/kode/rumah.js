// rumah Bara & Lintang, Kampung Lirih. meter, lantai y=0. pintu di dinding belakang (z=-3), x 1.2..2.1
import * as T from '/three.module.js';import {scene,matG,matActor,U} from './mesin.js';import {B,hx,mx,rng} from './orang.js';
export function kanvas(w,h,px,py,fn,o={}){const c=document.createElement('canvas');c.width=px;c.height=py;const g=c.getContext('2d');fn(g,px,py,0);const t=new T.CanvasTexture(c);t.colorSpace=T.NoColorSpace;t.minFilter=T.LinearFilter;t.generateMipmaps=false;const m=matActor({map:t,gmap:o.nyala?t:null,wet:o.wet??.05});m.uniforms.mk.value=1;if(o.nyala){m.uniforms.tint.value.set(.05,.05,.05);m.uniforms.eyeC.value.set(1,1,1);m.uniforms.eye.value=o.nyala}const geo=new T.PlaneGeometry(w,h);geo.setAttribute('color',new T.Float32BufferAttribute(new Array(12).fill(1),3));const q=new T.Mesh(geo,m);q.frustumCulled=false;scene.add(q);q.gambar=t_=>{fn(g,px,py,t_);t.needsUpdate=true};return q}
export const MJ={x:-.9,z:.4,y:.74},LAMPU=[-.9,2.12,.35],TVP=[-2.66,1.06,-1.5];
export function bangun(){const b=new B,mt=[],tag=m=>{while(mt.length<b.p.length/3)mt.push(m)},K=(x0,y0,z0,x1,y1,z1,c,m=0,r)=>{b.box((x0+x1)/2,(y0+y1)/2,(z0+z1)/2,x1-x0,y1-y0,z1-z0,c,r);tag(m)},R=rng(9);
 const UB=hx('#8f7c66'),TB=hx('#c8bd9c'),KY=hx('#7a5636'),KT=hx('#5a3c26'),SG=hx('#6d747a');
 K(-3.5,-.15,-3.1,3.5,0,3.9,UB,8);K(-3.5,2.75,-3.1,3.5,2.85,3.9,hx('#6b5a44'),4);for(let z=-2.4;z<3.8;z+=1.2)K(-3.5,2.62,z-.05,3.5,2.75,z+.05,KT,4);
 K(-3.5,0,-3.1,-3.4,2.75,3.9,TB,10);K(3.4,0,-3.1,3.5,2.75,3.9,TB,10);K(-3.5,0,3.8,3.5,2.75,3.9,TB,10);
 // dinding belakang: jendela x -2.1..-.7, y 1..2 ; pintu x 1.2..2.1, y 0..2.05
 K(-3.5,0,-3.1,-2.1,2.75,-3,TB,10);K(-2.1,0,-3.1,-.7,1,-3,TB,10);K(-2.1,2,-3.1,-.7,2.75,-3,TB,10);K(-.7,0,-3.1,1.2,2.75,-3,TB,10);K(1.2,2.05,-3.1,2.1,2.75,-3,TB,10);K(2.1,0,-3.1,3.5,2.75,-3,TB,10);
 for(const[a,c,d,e]of[[-2.14,.96,-.66,1.02],[-2.14,1.98,-.66,2.04],[-2.14,.96,-2.07,2.04],[-.73,.96,-.66,2.04],[-1.42,1,-1.38,2],[-2.1,1.48,-.7,1.52]])K(a,c,-3.13,d,e,-2.97,KT,4);K(1.14,0,-3.13,1.2,2.11,-2.97,KT,4);K(2.1,0,-3.13,2.16,2.11,-2.97,KT,4);K(1.14,2.05,-3.13,2.16,2.12,-2.97,KT,4);
 // meja & kursi
 const{x,z,y}=MJ;K(x-.65,y-.035,z-.40,x+.65,y,z+.40,KY,4);for(const a of[-.58,.58])for(const c of[-.33,.33])K(x+a-.03,0,z+c-.03,x+a+.03,y-.035,z+c+.03,KT,4);K(x-.60,y-.12,z-.36,x+.60,y-.035,z-.34,KT,4);K(x-.60,y-.12,z+.34,x+.60,y-.035,z+.36,KT,4);
 const kursi=(a,c,s)=>{K(a-.21,.43,c-.21,a+.21,.465,c+.21,KY,4);for(const p of[-.18,.18])for(const q of[-.18,.18])K(a+p-.02,0,c+q-.02,a+p+.02,q*s>0?.95:.43,c+q+.02,KT,4);K(a-.2,.62,c+s*.18-.012,a+.2,.72,c+s*.18+.012,KY,4);K(a-.2,.82,c+s*.18-.012,a+.2,.93,c+s*.18+.012,KY,4)};kursi(-.9,1.16,1);kursi(-1.85,.3,-1);
 // bufet + TV tabung
 K(-3.38,0,-2.1,-2.86,.78,-.9,KY,4);K(-3.39,.78,-2.13,-2.83,.81,-.87,KT,4);for(const q of[-1.79,-1.21]){K(-2.865,.08,q-.27,-2.85,.72,q+.27,mx(KY,[0,0,0],.18),4);b.sph(-2.84,.42,q+.2,.014,.014,.014,hx('#b79a4a'),null,8);tag(0)}K(-3.25,.81,-1.86,-2.70,1.34,-1.14,hx('#2b2624'),6);K(-2.71,.86,-1.83,-2.685,1.29,-1.17,hx('#171414'),0);b.cyl([-3,1.34,-1.5],[-3.2,1.72,-1.75],.006,.004,hx('#9aa0a4'),5);b.cyl([-3,1.34,-1.5],[-2.95,1.74,-1.2],.006,.004,hx('#9aa0a4'),5);tag(0);
 // rak piring di dinding kanan
 for(const h of[1.15,1.52]){K(3.08,h,.3,3.4,h+.025,1.5,KT,4)}K(3.02,.0,.25,3.4,.86,1.55,KY,4);for(let i=0;i<7;i++){b.cyl([3.26,1.30,.42+i*.085],[3.275,1.30,.435+i*.085],.115,.115,mx(hx('#d9d4c6'),hx('#8aa0b0'),i%3*.3),20);tag(6)}for(let i=0;i<5;i++){b.cyl([3.22,1.545,.45+i*.2],[3.22,1.65,.45+i*.2],.032,.038,[hx('#b04a3a'),hx('#d9d4c6'),hx('#5b7c8a')][i%3],14);tag(6)}b.cyl([3.2,.86,.6],[3.2,1.02,.6],.13,.13,hx('#8d9296'),18);b.cyl([3.2,.86,1.1],[3.2,.95,1.1],.15,.16,hx('#3b3b3e'),18);tag(6);
 // dipan, tas, sandal, kalender, kabel
 K(2.3,.0,2.3,3.38,.42,3.78,KY,4);K(2.32,.42,2.32,3.36,.50,3.76,hx('#7d8f86'),5);K(.5,0,3.3,1.2,.5,3.75,hx('#a98a5e'),5);b.box(2.55,.12,-2.6,.34,.26,.16,hx('#3d4a5c'),[0,.4,0]);b.box(2.57,.10,-2.5,.22,.14,.06,hx('#4b5a70'),[0,.4,0]);tag(7);for(const[a,c,r]of[[.75,-2.72,.1],[.90,-2.70,-.05]]){b.box(a,.014,c,.095,.022,.25,hx('#35506e'),[0,r,0]);b.box(a,.035,c+.05,.07,.012,.02,hx('#c9c3b4'),[0,r,0])}tag(7);
 b.cyl([LAMPU[0],2.62,LAMPU[2]],[LAMPU[0],2.22,LAMPU[2]],.005,.005,[.04,.04,.04],5);b.cyl([LAMPU[0],2.22,LAMPU[2]],[LAMPU[0],2.17,LAMPU[2]],.016,.018,hx('#2a2622'),10);tag(0);
 // luar: tanah becek, pagar, rumah tetangga
 K(-14,-.3,-16,14,-.12,-3.1,hx('#4a4238'),1);for(const[a,c,w]of[[-7,-9,4],[1,-11,5],[7.5,-8.5,4]]){K(a-w/2,-.1,c-2,a+w/2,2.5,c,hx('#5c5346'),2);K(a-w/2-.3,2.5,c-2.3,a+w/2+.3,2.62,c+.4,SG,3)}for(let a=-5;a<5;a+=.28)if(Math.abs(a-1.65)>.9)K(a,-.1,-6.03,a+.06,.95+.08*R(),-5.99,KT,4);
 const me=b.mesh(matG());me.geometry.setAttribute('mt',new T.Float32BufferAttribute(mt,1));scene.add(me);me.userData={z0:-99,z1:99};
 // daun pintu (engsel di x=1.2)
 const p=new B,pm=[];for(let i=0;i<6;i++){p.box(.075+i*.15,1.02,0,.146,2.03,.035,mx(KY,[0,0,0],.05+.15*(i%3)/2))}for(const h of[.35,1.05,1.75])p.box(.45,h,.028,.84,.10,.022,KT);p.sph(.82,1.0,.045,.022,.022,.03,hx('#b79a4a'),null,10);const pg=new T.Group,pmh=p.mesh(matG());pmh.geometry.setAttribute('mt',new T.Float32BufferAttribute(new Array(p.p.length/3).fill(4),1));pg.add(pmh);pg.position.set(1.2,0,-3.02);scene.add(pg);
 const t3=new T.Data3DTexture(new Uint8Array(4),1,1,1);t3.needsUpdate=true;U.gi3.value=t3;U.occ.value=t3;return{pintu:pg}}
