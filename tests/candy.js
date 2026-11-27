load(__dir+'/stub.js');localStorage.setItem('hook-hero-music','0');localStorage.setItem('hook-hero-sfx','0');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);tap();step(3,0.016);
E.code.value='sweet tooth 10';E.cheat._fire('submit',{preventDefault(){}});step(3,0.016);
print('code -> map',__S.map,'unlocked',__S.candyUnlocked,'flash',E.flash.textContent,'body',document.body.dataset.map,'shop',E.shoptitle.textContent);
if(__S.map!=='candy'||!__S.candyUnlocked)throw new Error('candy code failed');
print('track',__trackInfo().len,'skin',__skin().name,'level',__S.candyLevel);if(__skin().id!=='gummy')throw new Error('gummy not default');
for(let i=0;i<64;i++)__trackInfo().play;
tap();step(300,0.016);print('state after play:',__S.state,'bumpers',__S.bumpers.length);
// a late level so doughnut bumpers are on screen while it draws
__S.candyLevel=9;__setMap('space');__setMap('candy');step(2,0.016);tap();step(200,0.016);print('level 9: bumpers',__S.bumpers.length);if(!__S.bumpers.length)print('(no bumpers rolled this time)');
// sweep the whole valley, twice over, with time moving so every animation cycle gets drawn
for(let cam=-900;cam<10400;cam+=230){__S.camX=cam;step(2,0.016);step(1,0.9);}
__S.candyLevel=1;__win();step(40,0.016);print('win -> candyLevel',__S.candyLevel,'sub',E.winsub.textContent);if(__S.candyLevel!==2)throw new Error('level did not count');
E.skinsbtn._fire('click',{stopPropagation(){}});const vis=Object.keys(__cards).filter(k=>!__cards[k].b.hidden);print('cards:',vis.join(','));
const SK=['gummy','lolly','baker','cupcake','donut','floss','chocobar','sundae'];for(const k of SK)if(!vis.includes(k))throw new Error('missing '+k);if(vis.includes('elf')||vis.includes('deckhand')||vis.includes('samurai'))throw new Error('other map skin leaked');step(3,0.016);E.close._fire('click',{});
for(const id of SK){const sk=__SKINS.find(s=>s.id===id);for(const m of ['stand','hook','fly','win'])__figure(document.getElementById('game').getContext('2d'),0,0,-1.5,sk,m,{t:1,vx:10,vy:0,hx:0,hy:-100,grabs:1,legPh:0});}print('skins draw ok');
// the natural way in: high above the Christmas Village
__S.xmasUnlocked=true;__setMap('xmas');step(2,0.016);__S.state='play';__P.y=-1200;__P.vy=-50;__P.hook=null;step(2,0.016);
print('portal:',__S.state,__S.portal&&__S.portal.to);if(__S.state!=='portal'||__S.portal.to!=='candy')throw new Error('xmas portal failed');
let caps=new Set();for(let k=0;k<620;k++){step(1,0.016);caps.add(E.caption.textContent);}print('captions:',[...caps].filter(Boolean).length,'| after:',__S.state,__S.map);if(__S.map!=='candy')throw new Error('portal did not land');
if(localStorage.getItem('hook-hero-candy')!=='1')throw new Error('not saved');
print('CANDY TEST OK');
