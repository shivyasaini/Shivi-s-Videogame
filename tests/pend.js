load(__dir+'/stub.js');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;
function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);tap();step(3,0.016);__S.clockUnlocked=true;
__setMap('clock');__S.clockLevel=10;__setMap('space');__setMap('clock');step(2,0.016);print('level 10: gears',__S.anchors.filter(a=>a.gr).length,'pendulums',__S.anchors.filter(a=>a.pL).length);
if(__S.anchors.some(a=>a.pL))throw new Error('pendulums too early');
__S.clockLevel=11;__setMap('space');__setMap('clock');step(2,0.016);print('level 11: gears',__S.anchors.filter(a=>a.gr).length,'pendulums',__S.anchors.filter(a=>a.pL).length);
if(!__S.anchors.every(a=>a.pL))throw new Error('no pendulums at 11');
const a0=__S.anchors[0];let minx=1e9,maxx=-1e9;for(let k=0;k<400;k++){step(1,0.016);minx=Math.min(minx,a0.x);maxx=Math.max(maxx,a0.x);}
print('bob sweep width:',(maxx-minx).toFixed(0),'px; rod length',a0.pL.toFixed(0));if(maxx-minx<120)throw new Error('pendulum barely moves');
tap();step(40,0.016);print('grabbed a bob:',!!__P.hook,'state',__S.state);
__win();step(40,0.016);print('clear -> level',E.level.textContent);
print('PENDULUM TEST OK');

