load(__dir+'/stub.js');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;
function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
const up=()=>{};
step(3,0.016);tap();step(3,0.016);tap();step(2,0.016);
print('space spot:',JSON.stringify(__S.portalSpot));if(!__S.portalSpot||__S.portalSpot.to!=='clock')throw new Error('no clock spot');
// fall exactly through the gap
__P.hook=null;__P.x=__S.portalSpot.x;__P.y=__S.deathY+2;__P.vx=0;__P.vy=50;step(1,0.016);
print('state after fall:',__S.state,'flash:',E.flash.textContent);if(__S.state!=='portal')throw new Error('portal not started');
step(80,0.016);print('mid portal caption:',E.caption.textContent);
step(560,0.016);print('after portal: map',__S.map,'state',__S.state,'unlocked',__S.clockUnlocked,'body',document.body.dataset.map,'stored',localStorage.getItem('hook-hero-clock'));
if(__S.map!=='clock'||__S.state!=='ready'||!__S.clockUnlocked)throw new Error('clock not entered');
const a0=__S.anchors[0],x0=a0.x;step(30,0.016);print('gear anchor moved:',(a0.x!==x0),'gr',a0.gr);if(a0.x===x0)throw new Error('anchors not moving');
print('clock skin:',__skin().id,'visible cards:',__SKINS.filter(sk=>!__cards[sk.id].b.hidden).map(sk=>sk.id).join(','));
// play a bit in clockwork and win it
tap();step(40,0.016);__win();step(50,0.016);print('clock win -> level',E.level.textContent,'state',__S.state);
// now aqua -> garden
__setMap('aqua');step(3,0.016);tap();step(2,0.016);print('aqua spot:',JSON.stringify(__S.portalSpot));
__P.hook=null;__P.x=__S.portalSpot.x;__P.y=__S.deathY+2;__P.vx=0;__P.vy=50;step(1,0.016);print('state:',__S.state,'flash:',E.flash.textContent);
step(600,0.016);print('after: map',__S.map,'state',__S.state,'unlocked',__S.gardenUnlocked,'skin',__skin().id);
if(__S.map!=='garden'||!__S.gardenUnlocked)throw new Error('garden not entered');
print('garden cards:',__SKINS.filter(sk=>!__cards[sk.id].b.hidden).map(sk=>sk.id).join(','));
// low gravity check
tap();__P.vx=0;__P.vy=0;const y1=__P.y;step(30,0.016);const dyG=__P.y-y1;print('garden fall in 0.5s:',dyG.toFixed(0));
// miss the gap -> normal death still works
__setMap('space');step(2,0.016);tap();step(2,0.016);__P.hook=null;__P.x=__S.portalSpot.x+200;__P.y=__S.deathY+2;__P.vx=0;__P.vy=80;step(1,0.016);print('miss gap state:',__S.state);if(__S.state!=='dead')throw new Error('death broken');
// map toggle cycles through all five

// draw every map a few frames without exceptions
for(const m of ['space','aqua','apoc','clock','garden']){__S.apocUnlocked=true;__setMap(m);step(20,0.016);}
print('PORTAL TEST OK');

