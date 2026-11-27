load(__dir+'/stub.js');localStorage.setItem('hook-hero-music','0');localStorage.setItem('hook-hero-sfx','0');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);tap();step(3,0.016);
E.code.value='PIRATE COVE 11';E.cheat._fire('submit',{preventDefault(){}});step(3,0.016);
print('code -> map',__S.map,'unlocked',__S.pirateUnlocked,'flash',E.flash.textContent,'body',document.body.dataset.map,'shop',E.shoptitle.textContent);
if(__S.map!=='pirate'||!__S.pirateUnlocked)throw new Error('pirate code failed');
print('track',__trackInfo().len,'skin',__skin().name,'level',__S.pirateLevel);if(__skin().id!=='deckhand')throw new Error('deckhand not default');
tap();step(300,0.016);print('state after play:',__S.state);
__S.pirateLevel=9;__setMap('space');__setMap('pirate');step(2,0.016);tap();step(200,0.016);print('level 9: bumpers',__S.bumpers.length);
// long enough for the kraken to surface and the cannon to fire, at several places along the beach
for(const cam of [0,2600,5200,11000,-3000]){__S.camX=cam;step(3,0.016);}
for(let k=0;k<70;k++){step(40,0.05);__S.camX+=260;}
for(let cam=-900;cam<11200;cam+=230){__S.camX=cam;step(2,0.016);step(1,0.7);}
__S.pirateLevel=1;__win();step(40,0.016);print('win -> pirateLevel',__S.pirateLevel,'sub',E.winsub.textContent);if(__S.pirateLevel!==2)throw new Error('level did not count');
E.skinsbtn._fire('click',{stopPropagation(){}});const vis=Object.keys(__cards).filter(k=>!__cards[k].b.hidden);print('cards:',vis.join(','));
const SK=['deckhand','corsair','polly','admiral','captain','bones','ghostcap'];for(const k of SK)if(!vis.includes(k))throw new Error('missing '+k);if(vis.includes('gummy')||vis.includes('diver')||vis.includes('pirate'))throw new Error('other map skin leaked');step(3,0.016);E.close._fire('click',{});
for(const id of SK){const sk=__SKINS.find(s=>s.id===id);for(const m of ['stand','hook','fly','win'])__figure(document.getElementById('game').getContext('2d'),0,0,-1.5,sk,m,{t:1,vx:10,vy:0,hx:0,hy:-100,grabs:1,legPh:0});}print('skins draw ok');
// the natural way in: up through the surface of the Aqua sea
__setMap('aqua');step(2,0.016);__S.state='play';__P.y=-1200;__P.vy=-50;__P.hook=null;step(2,0.016);
print('portal:',__S.state,__S.portal&&__S.portal.to);if(__S.state!=='portal'||__S.portal.to!=='pirate')throw new Error('aqua portal failed');
let caps=new Set();for(let k=0;k<620;k++){step(1,0.016);caps.add(E.caption.textContent);}print('captions:',[...caps].filter(Boolean).length,'| after:',__S.state,__S.map);if(__S.map!=='pirate')throw new Error('portal did not land');
// the old way down from Aqua into the Dream Garden still works
__setMap('aqua');step(2,0.016);if(!__S.portalSpot||__S.portalSpot.to!=='garden')throw new Error('garden gap lost');
// saved, and both worlds come back after a reload of state
if(localStorage.getItem('hook-hero-pirate')!=='1'||localStorage.getItem('hook-hero-pirate-level')!=='2')throw new Error('not saved');
print('PIRATE TEST OK');
