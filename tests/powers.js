load(__dir+'/stub.js');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
const fresh=()=>{__S.state='win';__S.endAt=-100;tap();step(2,0.016);tap();step(2,0.016);__P.hook=null;__S.hold=false;};
step(3,0.016);tap();step(3,0.016);
for(const [code,id] of [['RISE AGAIN 7','phoenix'],['SLOW TIME 60','chrono'],['IRON PULL 21','magnet'],['ICE QUEEN 8','icequeen']]){E.skinsbtn._fire('click',{stopPropagation(){}});E.code.value=code;E.cheat._fire('submit',{preventDefault(){}});print(code,'->',__skin().id);if(__skin().id!==id)throw new Error(id+' code failed');E.close._fire('click',{});}
// immortal drifting off the station: beamed back once, no scream
__S.owned.push('shivya');__S.skin='shivya';__S.stationUnlocked=true;__setMap('station');fresh();__P.y=-3000;__P.vy=-500;let flashes=0,lastF='';for(let k=0;k<120;k++){step(1,0.016);if(E.flash.textContent!==lastF){lastF=E.flash.textContent;flashes++;}}
print('lost immortal -> y',__P.y.toFixed(0),'state',__S.state,'flashes',flashes,'last',lastF);if(__P.y<-2000||flashes>3)throw new Error('still screaming');
// phoenix: dies once, reborn at the last hook, second death real
__S.skin='phoenix';__setMap('space');fresh();const an=__S.anchors[0];__P.hook=an;__S.hold=true;step(2,0.016);__S.hold=false;__P.hook=null;__P.x=an.x+100;__P.y=__S.deathY+5;__P.vy=100;step(1,0.016);
print('phoenix fall ->',__S.state,'flash',E.flash.textContent,'hooked',!!__P.hook);if(__S.state!=='play'||!__P.hook)throw new Error('phoenix not reborn');
__S.hold=false;__P.hook=null;__P.y=__S.deathY+5;__P.vy=100;step(1,0.016);print('phoenix second fall ->',__S.state);if(__S.state!=='dead')throw new Error('phoenix reborn twice');
// chrono: slows time when plunging
__S.skin='chrono';fresh();__P.hook=null;__S.hold=false;__P.x=500;__P.y=__S.deathY-200;__P.vx=0;__P.vy=400;const y0=__P.y;step(10,0.016);print('chrono plunge dy over 10 frames:',(__P.y-y0).toFixed(1),'slow on',__S.chronoOn,'left',__S.chronoLeft.toFixed(2));if(!__S.chronoOn||(__P.y-y0)>45)throw new Error('time not slowed');
// magnet: pulls a far coin
__S.skin='magnet';fresh();const c=__S.coinsArr.find(q=>!q.got);__P.hook=null;__P.x=c.x-240;__P.y=c.y;__P.vx=0;__P.vy=0;const d0=Math.hypot(c.x-__P.x,c.y-__P.y);const fx=__P.x,fy=__P.y;for(let k=0;k<12;k++){step(1,0.016);__P.x=fx;__P.y=fy;__P.vx=0;__P.vy=0;}print('magnet coin',d0.toFixed(0),'->',Math.hypot(c.x-__P.x,c.y-__P.y).toFixed(0),'got',c.got);if(!(c.got||Math.hypot(c.x-__P.x,c.y-__P.y)<d0-40))throw new Error('magnet weak');
// frost: gears stop while hanging
__S.skin='icequeen';__S.skinClock='icequeen';__S.clockUnlocked=true;__setMap('clock');__S.clockLevel=3;__setMap('space');__setMap('clock');fresh();const g0=__S.anchors[0];__P.hook=g0;const gx=g0.x;step(20,0.016);print('frost: gear hook moved while hanging?',g0.x!==gx);if(g0.x!==gx)throw new Error('frost not freezing');__P.hook=null;step(20,0.016);print('frost: gear moves after release?',g0.x!==gx);if(g0.x===gx)throw new Error('gears stuck');
print('POWERS TEST OK');
