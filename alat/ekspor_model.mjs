// Mengubah manusia prosedural (acuan/kode/orang.js) menjadi GLB berangka untuk Godot.
// Pakai: cd alat && npm i && node ekspor_model.mjs
import * as T from 'three';import fs from 'fs';import {GLTFExporter} from 'three/examples/jsm/exporters/GLTFExporter.js';
import {orang,Q,B,hx,mx,sepatu,rng} from './orang.mjs';
globalThis.FileReader=class{readAsArrayBuffer(b){b.arrayBuffer().then(a=>{this.result=a;this.onloadend?.()})}readAsDataURL(b){b.arrayBuffer().then(a=>{this.result='data:;base64,'+Buffer.from(a).toString('base64');this.onloadend?.()})}};
const ss=(a,b,v)=>{v=Math.max(0,Math.min(1,(v-a)/(b-a)));return v*v*(3-2*v)};
const OUT='../game/model/';
async function simpan(root,nama){const e=new GLTFExporter;const a=await e.parseAsync(root,{binary:true,onlyVisible:false});fs.writeFileSync(OUT+nama+'.glb',Buffer.from(a));}
const DAFTAR={
 bara:{q:.85,jenis:'parka',jenggot:.22},
 lintang:{q:.85,jenis:'sma',fem:1,skin:'#d9a27c',hair:'#1a1416'},
 lintang_polos:{q:.85,jenis:'sma',fem:1,skin:'#d9a27c',hair:'#1a1416',polos:1},
 garuda:{q:.62,jenis:'garuda'},
 sangkala:{q:.75,jenis:'garuda',kolonel:1},
 polisi:{q:.7,jenis:'umum',skin:'#b98058',atas:'#8a7448',bawah:'#4a3c26',bw:'celana',lengan:'pendek',sabuk:'#1e1712',polisi:1,topi:'polisi',gemuk:1.14,sepatu:'#141110'},
 warga1:{q:.55,jenis:'umum',skin:'#b47c56',atas:'#7c8a94',bawah:'#3b3a40',bw:'celana',baju:'kaus',lengan:'pendek',seed:3,sepatu:'#4a3b2c',jenggot:.3,senyum:0},
 warga2:{q:.55,jenis:'umum',fem:1,skin:'#c08a64',atas:'#9a5a60',bawah:'#5a4a62',bw:'panjang',batik:'#c9a15a',baju:'daster',lengan:'pendek',rambut:'sanggul',seed:4,sepatu:'#3a4a5c'},
 warga3:{q:.55,jenis:'umum',skin:'#a87450',atas:'#8f8a6a',bawah:'#3a4a3a',bw:'panjang',batik:'#8a9a6a',baju:'kaus',lengan:'panjang',hair:'#7a766e',seed:6,keriput:1,sepatu:'#3a2f28'},
 warga4:{q:.55,jenis:'umum',fem:1,skin:'#b9835e',atas:'#4f7a72',bawah:'#3b4a6a',bw:'rok',baju:'kaus',lengan:'pendek',rambut:'panjang',seed:7,sepatu:'#5a3a3a'},
 busari:{q:.8,jenis:'umum',fem:1,skin:'#c08a64',atas:'#4f7a80',bawah:'#3f5f66',bw:'panjang',batik:'#c9b27a',baju:'daster',lengan:'pendek',rambut:'sanggul',seed:9,senyum:1,sepatu:'#3a4a5c'},
 anak:{q:.7,jenis:'umum',fem:1,skin:'#cf9870',atas:'#e0c25a',bawah:'#c9757a',bw:'anak',baju:'kaus',lengan:'pendek',rambut:'kucir',seed:11,sepatu:'#a04a4a'},
 purbasari:{q:.85,jenis:'umum',fem:1,skin:'#d2a07a',atas:'#a3161c',bawah:'#5a3418',bw:'panjang',batik:'#c9973f',baju:'kebaya',tepi:'#e0b040',lengan:'panjang',rambut:'sanggul',tusuk:'#e0b040',lip:1,seed:12,sepatu:'#7a1216'},
 koki:{q:.6,jenis:'umum',skin:'#b07a56',atas:'#b9b4a8',bawah:'#4a4a4e',bw:'celana',baju:'kaus',lengan:'panjang',celemek:1,topi:'koki',seed:14,sepatu:'#1c1a18'},
 kokitua:{q:.85,jenis:'umum',skin:'#a06e4c',atas:'#b9b4a8',bawah:'#4a4a4e',bw:'celana',baju:'kaus',lengan:'pendek',celemek:1,hair:'#8f8b84',keriput:1,jenggot:.3,seed:15,sepatu:'#1c1a18'},
 pemuda:{q:.7,jenis:'umum',skin:'#b9835e',atas:'#5a6a7a',bawah:'#3a3a3e',bw:'celana',baju:'kaus',lengan:'pendek',seed:16,sepatu:'#2a211c'},
 ratri:{q:.85,jenis:'umum',fem:1,skin:'#8f6244',atas:'#1d1b20',bawah:'#3a2a20',bw:'panjang',batik:'#8a6a3a',baju:'kebaya',tepi:'#3a3438',lengan:'panjang',rambut:'sanggul',hair:'#a8a49c',keriput:1,lip:1.1,seed:17,sepatu:'#2a211c'},
 kembang:{q:.85,jenis:'umum',fem:1,skin:'#c9b2a4',atas:'#d9d8d2',bawah:'#3a4252',bw:'celana',baju:'kemeja',lengan:'panjang',rambut:'panjang',ikat:'#b01c1c',lubang:1,seed:18,sepatu:'#2a211c'},
};
function gabung(r,nama){const root=new T.Group;root.name=nama;r.root.scale.setScalar(1);r.root.position.set(0,0,0);r.root.rotation.set(0,0,0);
 const beri=(o,n)=>{o.userData.t=n};beri(r.hips,'hips');beri(r.sp,'sp');beri(r.chest,'chest');beri(r.neck,'neck');beri(r.head,'head');
 for(const[k,a]of[['aR',r.aR],['aL',r.aL]]){beri(a.u,k+'_u');beri(a.e,k+'_e');beri(a.h,k+'_h');beri(a.tg,k+'_t');a.fg.forEach(([g,h],i)=>{beri(g,k+'_f'+i);beri(h,k+'_g'+i)})}
 for(const[k,a]of[['lR',r.lR],['lL',r.lL]]){beri(a.u,k+'_u');beri(a.e,k+'_e');beri(a.h,k+'_h')}
 const F=r.face;if(F.mt){for(const s of['R','L']){beri(F[s].eg,'mata'+s);beri(F[s].up,'kelopakA'+s);beri(F[s].lo,'kelopakB'+s);beri(F['b'+s],'alis'+s)}beri(F.mi,'mulut');beri(F.mu,'bibirA');beri(F.ml,'bibirB')}(F.kepang||[]).forEach((g,i)=>beri(g,'kepang'+i));
 r.root.updateMatrixWorld(true);
 const tul=[],peta=new Map;const v=new T.Vector3;
 const jalan=(o,ind)=>{let p=ind;if(o.userData.t){const b=new T.Bone;b.name=o.userData.t;const w=new T.Matrix4().copy(ind?ind.userData.w:new T.Matrix4).invert().multiply(new T.Matrix4().makeTranslation(v.setFromMatrixPosition(o.matrixWorld)));
   // istirahat = tanpa putaran; putaran diatur dari GDScript
   b.userData.w=new T.Matrix4().makeTranslation(new T.Vector3().setFromMatrixPosition(o.matrixWorld));w.decompose(b.position,b.quaternion,b.scale);(ind||root).add(b);tul.push(b);p=b}peta.set(o,p);o.children.forEach(c=>jalan(c,p))};
 jalan(r.root,null);const id=n=>tul.findIndex(b=>b.name===n);const wy=n=>new T.Vector3().setFromMatrixPosition(tul[id(n)].userData.w).y;
 const P=[],N=[],C=[],SI=[],SW=[],I=[];const nm=new T.Matrix3;
 const tulis=(o)=>{if(o.isMesh){const g=o.geometry,p=g.attributes.position,n=g.attributes.normal,c=g.attributes.color,b=peta.get(o),bn=b.name,off=P.length/3;
   // mesh pada tulang yang istirahatnya berputar (jari, kelopak): pakai matriks dunia tanpa putaran tulang itu
   let m=o.matrixWorld;const pu=o.userData.t?o:cariTulang(o);if(pu){const inv=new T.Matrix4().copy(pu.matrixWorld).invert();m=new T.Matrix4().multiplyMatrices(inv,o.matrixWorld);m.premultiply(b.userData.w)}
   nm.getNormalMatrix(m);for(let i=0;i<p.count;i++){v.fromBufferAttribute(p,i).applyMatrix4(m);if(nama==='bara'&&/^l[RL]_u$/.test(bn)){const t=ss(-.26,-.15,v.y-wy('hips')),bx=.22-.082*t;v.x=Math.max(-bx,Math.min(bx,v.x));v.z*=1-.24*t}const[X,Y,Z]=[v.x,v.y,v.z];P.push(X,Y,Z);v.fromBufferAttribute(n,i).applyMatrix3(nm).normalize();N.push(v.x||0,v.y||0,v.z||0);C.push(c.getX(i),c.getY(i),c.getZ(i));
    let w=[[bn,1]];if(['hips','sp','chest'].includes(bn)){if(o.userData.rok){const hy=wy('hips'),k=Math.min(.92,ss(-.08,-.42,Y-hy)*.95),s=ss(-.07,.07,X),ky=wy('lR_e'),e=ss(ky+.10,ky-.16,Y);w=[['hips',1-k],['lR_u',k*(1-s)*(1-e)+0],['lL_u',k*s*(1-e)],['lR_e',k*(1-s)*e],['lL_e',k*s*e]].sort((a,b)=>b[1]-a[1]).slice(0,4)}else{const a=ss(wy('chest')-.10,wy('chest')+.10,Y),h=1-ss(wy('sp')-.10,wy('sp')+.10,Y);w=[['chest',a],['hips',h],['sp',Math.max(0,1-a-h)]];if(nama==='bara'&&bn==='hips'){const k=.62*ss(.02,-.16,Y-wy('hips')),s=ss(-.07,.07,X);w=[['hips',h*(1-k)],['lR_u',h*k*(1-s)],['lL_u',h*k*s],['sp',1-h]]}}}
    else if(/^[al][RL]_[ue]$/.test(bn)){const k=bn.slice(0,2),j=wy(k+'_e'),t=ss(j+.055,j-.055,Y);w=[[k+'_u',1-t],[k+'_e',t]]}
    const tot=w.reduce((a,q)=>a+q[1],0);for(let q=0;q<4;q++){SI.push(w[q]?id(w[q][0]):0);SW.push(w[q]?w[q][1]/tot:0)}}
   const ix=g.index.array;for(const k of ix)I.push(k+off)}o.children.forEach(tulis)};
 function cariTulang(o){let p=o.parent;while(p&&!p.userData.t)p=p.parent;return p}
 tulis(r.root);
 const g=new T.BufferGeometry;g.setAttribute('position',new T.Float32BufferAttribute(P,3));g.setAttribute('normal',new T.Float32BufferAttribute(N,3));g.setAttribute('color',new T.Float32BufferAttribute(C,3));g.setAttribute('skinIndex',new T.Uint16BufferAttribute(SI,4));g.setAttribute('skinWeight',new T.Float32BufferAttribute(SW,4));g.setIndex(I);
 const m=new T.SkinnedMesh(g,new T.MeshStandardMaterial({vertexColors:true,name:'orang'}));m.name='badan';root.add(m);root.updateMatrixWorld(true);m.bind(new T.Skeleton(tul));return[root,I.length/3,tul.length]}
fs.mkdirSync(OUT,{recursive:true});
for(const[n,o]of Object.entries(DAFTAR)){Q.k=o.q;const r=orang(o);if(o.topi){}const[root,tri,tl]=gabung(r,n);await simpan(root,n);console.log(n,'segitiga',Math.round(tri),'tulang',tl)}
// ---- benda kecil
const mat=new T.MeshStandardMaterial({vertexColors:true,name:'benda'});const ben=async(n,f)=>{const b=new B;f(b);const m=b.mesh(mat);m.name=n;const g=new T.Group;g.name=n;g.add(m);await simpan(g,n);console.log(n,b.i.length/3)};
const PI=Math.PI;Q.k=1;const bintang=(b,M)=>{const sg=new T.Shape;for(let k=0;k<10;k++){const a=k/10*2*PI+PI/2,q=k%2?.0085:.020;k?sg.lineTo(Math.cos(a)*q,Math.sin(a)*q):sg.moveTo(Math.cos(a)*q,Math.sin(a)*q)}b.add(new T.ExtrudeGeometry(sg,{depth:.005,bevelEnabled:true,bevelSize:.0015,bevelThickness:.0015,bevelSegments:1}),hx('#ffcb1f'),M)};
const MM=(p,r)=>new T.Matrix4().compose(new T.Vector3(...p),new T.Quaternion().setFromEuler(new T.Euler(...r)),new T.Vector3(1,1,1));
await ben('jepit',b=>bintang(b,MM([0,0,0],[0,0,0])));
await ben('sepatu_lintang',b=>{sepatu(b,'sekolah',hx('#17161a'));bintang(b,MM([.006,.004,.090],[-.75,.1,.25]));b.sph(0,.014,-.004,.032,.010,.040,hx('#3a0c0a'),null,12)});
await ben('sepatu_kaki',b=>{sepatu(b,'bot',hx('#4a3324'));b.loft([{y:.06,x:.036,z:.040},{y:.13,x:.034,z:.038}],hx('#9a9088'),12);b.sph(0,.13,0,.034,.006,.038,hx('#3a0c0a'),null,12)});
await ben('sepatu_kerja',b=>{sepatu(b,'bot',hx('#6e5a3e'));});
await ben('sepatu_bayi',b=>{sepatu(b,'kets',hx('#c98a94'))});
await ben('sandal',b=>{for(const s of[-1,1]){b.box(s*.07,.011,0,.085,.020,.24,hx('#3f6a8e'),[0,s*.06,0]);b.box(s*.07,.0215,0,.075,.002,.225,hx('#d8d4c8'),[0,s*.06,0]);b.cyl([s*.07,.02,.07],[s*.07-.03,.035,-.02],.006,.006,hx('#3f6a8e'),6);b.cyl([s*.07,.02,.07],[s*.07+.03,.035,-.02],.006,.006,hx('#3f6a8e'),6)}});
await ben('senter',b=>{const K=hx('#1c1d20');b.cyl([0,0,-.07],[0,0,.07],.015,.016,K,10);b.cyl([0,0,.065],[0,0,.11],.018,.027,K,12);b.cyl([0,0,.110],[0,0,.112],.023,.023,hx('#fff6d8'),12)});
await ben('bedil',b=>{const K=hx('#18181b'),W=hx('#3a2416');b.box(0,0,0,.040,.070,.34,K);b.cyl([0,.012,.16],[0,.012,.52],.011,.010,K,8);b.box(0,-.010,.25,.036,.046,.18,W);b.box(0,-.015,-.28,.036,.085,.22,W,[.12,0,0]);b.box(0,-.10,.05,.026,.15,.055,K,[.2,0,0]);b.box(0,-.08,-.085,.028,.11,.042,W,[-.35,0,0]);b.cyl([.034,.015,.18],[.034,.015,.31],.014,.018,K,10)});
await ben('sendok',b=>{b.cyl([0,0,0],[0,.34,0],.007,.006,hx('#e0b040'),8);b.sph(0,-.02,.02,.05,.022,.05,hx('#e0b040'),null,12)});
await ben('gergaji',b=>{b.box(0,0,0,.03,.12,.03,hx('#5a3c26'));b.box(0,.20,0,.004,.30,.05,hx('#a8acb0'));for(let i=0;i<14;i++)b.box(0,.06+i*.021,.027,.004,.010,.010,hx('#7a7e84'),[.7,0,0])});
await ben('hp',b=>{b.box(0,0,0,.070,.140,.009,hx('#17181b'));b.box(0,0,.0048,.062,.128,.001,hx('#bcd4ff'))});
Q.k=.8;const Jari=b=>{b.wajib=1;const S=hx('#9a8a78'),S2=hx('#7d6a5c');const g=new T.Object3D;b.loft([{y:0,x:.0085,z:.0085},{y:.022,x:.0082,z:.0080},{y:.027,x:.0090,z:.0088},{y:.033,x:.0078,z:.0076},{y:.050,x:.0074,z:.0070},{y:.058,x:.0060,z:.0056},{y:.062,x:.0025,z:.0025}],(x,y,z)=>mx(S,S2,.5+.5*Math.sin(y*900)*.3),14);b.sph(0,.0535,.0048,.0050,.0075,.0022,hx('#b7a896'),[-.18,0,0],10);b.sph(0,-.001,0,.0084,.003,.0084,hx('#4a0f0d'),null,12);const rg=new T.TorusGeometry(.0088,.0019,6,18);rg.rotateX(PI/2);rg.translate(0,.014,0);b.add(rg,hx('#e0b040'))};
await ben('kotak_isi',b=>{b.wajib=1;const C=hx('#d9cdb0'),D=hx('#b9a985');b.box(0,.003,0,.20,.006,.15,D);for(const[x,z,w,d]of[[0,.074,.20,.004],[0,-.074,.20,.004],[.099,0,.004,.15],[-.099,0,.004,.15]])b.box(x,.026,z,w,.052,d,C);b.sph(-.022,.018,.0,.066,.034,.058,hx('#e9e5d8'),null,18);const r=rng(4),W=hx('#efece2');for(let i=0;i<220;i++){const a=r()*6.283,q=Math.sqrt(r())*.98,x=-.022+Math.cos(a)*q*.066,z=Math.sin(a)*q*.058,y=.018+.034*Math.sqrt(Math.max(0,1-q*q));b.sph(x,y,z,.0050,.0020,.0020,W,[r()*1.2,r()*6.28,r()*.8],5)}for(let i=0;i<3;i++)b.box(.064,.016+.004*i,-.034+i*.030,.044,.012,.024,hx('#8a5a2c'),[.1,.25*i-.2,.12]);b.sph(.066,.016,.046,.022,.010,.018,hx('#8d1f12'),null,12);for(let i=0;i<4;i++)b.cyl([-.082+i*.012,.030,.050+.003*i],[-.080+i*.012,.033,.052+.003*i],.013,.013,hx('#9fb96a'),12)});
await ben('kotak_tutup',b=>{const C=hx('#d9cdb0');b.box(0,0,.075,.202,.004,.152,C);b.box(0,-.012,.150,.202,.024,.004,C);b.box(0,.0025,.075,.16,.0012,.09,hx('#8d1a1c'))});
await ben('jari',Jari);
// sepatu murah untuk gunungan (MultiMesh), warna putih supaya bisa diwarnai per buah
await ben('sepatu_murah',b=>{const W=[1,1,1],S=[.62,.60,.56],P=(y,k,a,z)=>({y,x:.042*k,z,zf:a,oz:.020,e:2.6});b.loft([P(-.075,1.05,.128,.082),P(-.054,1.05,.128,.082)],S,6,1);b.loft([P(-.054,.98,.118,.076),{y:-.020,x:.040,z:.070,zf:.080,oz:.012},{y:.030,x:.038,z:.050,zf:.044,oz:-.004}],W,6,1)});
