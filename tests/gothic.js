load(__dir+'/stub.js');localStorage.setItem('hook-hero-music','0');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);tap();step(3,0.016);
E.code.value='DARK CITADEL 9';E.cheat._fire('submit',{preventDefault(){}});step(3,0.016);
print('code -> map',__S.map,'unlocked',__S.gothicUnlocked,'flash',E.flash.textContent,'shop',E.shoptitle.textContent);if(__S.map!=='gothic'||!__S.gothicUnlocked)throw new Error('gothic code failed');
print('track',__trackInfo().len,'skin',__skin().name);if(__skin().id!=='hunter')throw new Error('hunter not default');
tap();step(300,0.016);print('state after play:',__S.state);
__win();step(40,0.016);print('win -> gothicLevel',__S.gothicLevel);if(__S.gothicLevel!==2)throw new Error('level did not count');
E.skinsbtn._fire('click',{stopPropagation(){}});const vis=Object.keys(__cards).filter(k=>!__cards[k].b.hidden);print('cards:',vis.join(','));
const G=['hunter','vampire','witch','plague','wraith'];for(const k of G)if(!vis.includes(k))throw new Error('missing '+k);if(vis.includes('samurai')||vis.includes('elf'))throw new Error('other map skin leaked');E.close._fire('click',{});
for(const id of G){const sk=__SKINS.find(s=>s.id===id);for(const m of ['stand','hook','fly','win'])__figure(document.getElementById('game').getContext('2d'),0,0,-1.5,sk,m,{t:1,vx:10,vy:0,hx:0,hy:-100,grabs:1,legPh:0});}print('skins draw ok');
// the storm way in: Kingdom, raining, high above the clouds
__S.castleUnlocked=true;__setMap('castle');step(2,0.016);__KD.target='rain';__KD.wx='rain';__KD.mix=1;__S.state='play';__P.y=-1200;__P.vy=-50;__P.hook=null;step(2,0.016);
print('portal:',__S.state,__S.portal&&__S.portal.to);if(__S.state!=='portal'||__S.portal.to!=='gothic')throw new Error('storm portal failed');
let caps=new Set();for(let k=0;k<620;k++){step(1,0.016);caps.add(E.caption.textContent);}print('captions:',[...caps].filter(Boolean).length,'| after:',__S.state,__S.map);if(__S.map!=='gothic')throw new Error('portal did not land');
// snow still goes to christmas, clear sky nowhere
__setMap('castle');step(2,0.016);__KD.target='snow';__KD.wx='snow';__KD.mix=1;__S.state='play';__P.y=-1200;__P.vy=-50;__P.hook=null;step(2,0.016);if(__S.portal.to!=='xmas')throw new Error('snow should still lead to christmas');
print('GOTHIC TEST OK');
