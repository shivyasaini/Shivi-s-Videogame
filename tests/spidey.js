load(__dir+'/stub.js');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;
function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);tap();step(3,0.016);
E.skinsbtn._fire('click',{stopPropagation(){}});E.code.value='WEB HEAD 62';E.cheat._fire('submit',{preventDefault(){}});
print('code msg:',E.msg.textContent,'wearing',__skin().id,'map',__skin().map);if(__skin().id!=='spidey')throw new Error('spidey not worn');
E.close._fire('click',{});
for(const m of ['space','aqua','apoc','clock','garden','zombie']){__S.apocUnlocked=__S.clockUnlocked=__S.gardenUnlocked=__S.zombieUnlocked=true;__setMap(m);print(m,'visible:',!__cards.spidey.b.hidden,'skin now',__skin().id);}
__setMap('space');tap();step(2,0.016);tap();step(60,0.016);print('hooked:',!!__P.hook,'grabs',__S.grabs,'state',__S.state);
for(const mode of ['stand','hook','fly','win'])__figure(E.game.getContext('2d'),0,0,-Math.PI/2,__skin(),mode,{t:1,vx:100,vy:0,hx:40,hy:-80,grabs:1});
__figure(E.game.getContext('2d'),0,0,-Math.PI/2,__skin(),'hook',{t:1,vx:100,vy:0,hx:40,hy:-80,grabs:2});
print('SPIDEY TEST OK');

