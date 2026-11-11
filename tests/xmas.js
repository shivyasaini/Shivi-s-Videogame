load(__dir+'/stub.js');localStorage.setItem('hook-hero-music','0');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);tap();step(3,0.016);
// the code unlocks it from anywhere
E.code.value='merry shivi 25';E.cheat._fire('submit',{preventDefault(){}});step(3,0.016);
print('code -> map',__S.map,'unlocked',__S.xmasUnlocked,'flash',E.flash.textContent,'body',document.body.dataset.map,'shop',E.shoptitle.textContent);
if(__S.map!=='xmas'||!__S.xmasUnlocked)throw new Error('merry code failed');
print('track',__trackInfo().len,'steps, skin',__skin().name,'level',__S.xmasLevel);if(__skin().id!=='elf')throw new Error('elf not default');
// play a while with drawing on (every frame draws the village)
tap();step(200,0.016);print('state after play:',__S.state,'hooked',!!__P.hook);
// win a level -> counter
__win();step(40,0.016);print('win state',__S.state,'xmasLevel',__S.xmasLevel,'sub',E.winsub.textContent);if(__S.xmasLevel!==2)throw new Error('level did not count');
// shop shows the five christmas skins
E.skinsbtn._fire('click',{stopPropagation(){}});const vis=Object.keys(__cards).filter(k=>!__cards[k].b.hidden);print('cards:',vis.join(','));for(const k of ['elf','santa','reindeer','snowman','gingerbread','candycane','mrsclaus','polarbear','nutcracker','xmastree'])if(!vis.includes(k))throw new Error('missing '+k);if(vis.includes('squire'))throw new Error('kingdom skin leaked');E.close._fire('click',{});
// every christmas skin draws in all modes without throwing
for(const id of ['elf','santa','reindeer','snowman','gingerbread','candycane','mrsclaus','polarbear','nutcracker','xmastree']){const sk=__SKINS.find(s=>s.id===id);for(const m of ['stand','hook','fly','win'])__figure(document.getElementById('game').getContext('2d'),0,0,-1.5,sk,m,{t:1,vx:10,vy:0,hx:0,hy:-100,grabs:1,legPh:0});}
print('skins draw ok');
// the natural way in: a snowy Kingdom night, swing above the clouds
__S.castleUnlocked=true;__setMap('castle');step(2,0.016);__KD.target='snow';__KD.wx='snow';__KD.mix=1;__S.state='play';__P.y=-1200;__P.vy=-50;__P.hook=null;step(2,0.016);
print('portal:',__S.state,__S.portal&&__S.portal.to,'caps',__PORTAL_CAPS.xmas.length);if(__S.state!=='portal'||__S.portal.to!=='xmas')throw new Error('star portal failed');
let caps=new Set();for(let k=0;k<620;k++){step(1,0.016);caps.add(E.caption.textContent);}print('captions:',[...caps].filter(Boolean).length,'| after:',__S.state,__S.map);if(__S.map!=='xmas')throw new Error('portal did not land');
// no snow -> no portal
__setMap('castle');step(2,0.016);__KD.target='clear';__KD.wx='clear';__KD.mix=1;__S.state='play';__P.y=-1200;__P.vy=-50;__P.hook=null;step(2,0.016);if(__S.state==='portal')throw new Error('portal without snow');
print('XMAS TEST OK');
