load(__dir+'/stub.js');localStorage.setItem('hook-hero-music','0');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);tap();step(3,0.016);
E.code.value='SAKURA SHIVI 8';E.cheat._fire('submit',{preventDefault(){}});step(3,0.016);
print('code -> map',__S.map,'unlocked',__S.sakuraUnlocked,'flash',E.flash.textContent,'body',document.body.dataset.map,'shop',E.shoptitle.textContent);
if(__S.map!=='sakura'||!__S.sakuraUnlocked)throw new Error('sakura code failed');
print('track',__trackInfo().len,'skin',__skin().name,'level',__S.sakuraLevel);if(__skin().id!=='samurai')throw new Error('samurai not default');
tap();step(240,0.016);print('state after play:',__S.state);
__win();step(40,0.016);print('win -> sakuraLevel',__S.sakuraLevel,'sub',E.winsub.textContent);if(__S.sakuraLevel!==2)throw new Error('level did not count');
E.skinsbtn._fire('click',{stopPropagation(){}});const vis=Object.keys(__cards).filter(k=>!__cards[k].b.hidden);print('cards:',vis.join(','));
const JP=['samurai','shinobi','geisha','koi','kitsune','yukata','miko','monk','tengu'];for(const k of JP)if(!vis.includes(k))throw new Error('missing '+k);if(vis.includes('elf')||vis.includes('squire'))throw new Error('other map skin leaked');E.close._fire('click',{});
for(const id of JP){const sk=__SKINS.find(s=>s.id===id);for(const m of ['stand','hook','fly','win'])__figure(document.getElementById('game').getContext('2d'),0,0,-1.5,sk,m,{t:1,vx:10,vy:0,hx:0,hy:-100,grabs:1,legPh:0});}print('skins draw ok');
// the natural way in: high above the Dream Garden
__S.gardenUnlocked=true;__setMap('garden');step(2,0.016);__S.state='play';__P.y=-1200;__P.vy=-50;__P.hook=null;step(2,0.016);
print('portal:',__S.state,__S.portal&&__S.portal.to);if(__S.state!=='portal'||__S.portal.to!=='sakura')throw new Error('garden portal failed');
let caps=new Set();for(let k=0;k<620;k++){step(1,0.016);caps.add(E.caption.textContent);}print('captions:',[...caps].filter(Boolean).length,'| after:',__S.state,__S.map);if(__S.map!=='sakura')throw new Error('portal did not land');
print('SAKURA TEST OK');
