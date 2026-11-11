load(__dir+'/stub.js');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;
function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);tap();step(3,0.016);
__S.gardenUnlocked=true;__setMap('garden');__S.gardenLevel=4;step(2,0.016);
// dying on garden level 4 is a normal death
tap();step(2,0.016);__die();print('garden L4 death ->',__S.state);if(__S.state!=='dead')throw new Error('should be normal death');
tap();step(2,0.016);
// clear level 4 -> level 5, then die -> fall
__win();step(50,0.016);print('garden level now',__S.gardenLevel,'hud',E.level.textContent);tap();step(3,0.016);tap();step(2,0.016);
__die();print('garden L5 death ->',__S.state,'map',__S.map,'unlocked',__S.zombieUnlocked,'flash',E.flash.textContent,'anchors',__S.anchors.length,'horde',__S.horde&&__S.horde.zombies.length);
if(__S.state!=='fall'||__S.map!=='zombie')throw new Error('fall not started');
const caps=new Set();for(let k=0;k<480;k++){step(1,0.016);if(E.caption.textContent)caps.add(E.caption.textContent);}
print('fall captions:',[...caps].join(' | '));print('after fall: state',__S.state,'hud',E.level.textContent,'horde x',__S.horde.x.toFixed(0),'player y',__P.y.toFixed(0));
if(__S.state!=='ready')throw new Error('no control after fall');
// stand still: the horde should eat you
tap();step(1,0.016);__P.vx=0;__P.vy=0;let ate=false;for(let k=0;k<400;k++){step(1,0.016);__P.x=0;__P.y=-26;__P.vx=0;__P.vy=0;if(__S.state==='dead'){ate=true;break;}}
print('standing still -> eaten:',ate,'deadsub:',E.deadsub.textContent,'flash:',E.flash.textContent);if(!ate)throw new Error('horde never caught player');
// retry resets the horde
step(60,0.016);tap();print('retry: state',__S.state,'horde x',__S.horde.x.toFixed(0));if(__S.horde.x>-600)throw new Error('horde not reset');
// reach the finish -> rifle finale
tap();step(2,0.016);__win();print('finish -> state',__S.state);if(__S.state!=='rifle')throw new Error('rifle not started');
const caps2=new Set();let maxShots=0,dead=0;for(let k=0;k<700;k++){step(1,0.016);if(__S.state!=='rifle')break;if(E.caption.textContent)caps2.add(E.caption.textContent);maxShots=Math.max(maxShots,__S.rifle.shots);dead=__S.horde?__S.horde.zombies.filter(z=>!z.alive).length:dead;}
print('rifle captions:',[...caps2].join(' | '));print('shots',maxShots,'zombies down',dead,'-> state',__S.state,'map',__S.map,'garden level',__S.gardenLevel,'coins',__S.coins,'flash',E.flash.textContent);
if(__S.map!=='garden'||__S.gardenLevel!==5||__S.state!=='ready')throw new Error('did not return to garden 5');
// zombie map is now in the unlock list and playable directly
__setMap('zombie');step(30,0.016);print('direct zombie map: hud',E.level.textContent,'state',__S.state);
__setMap('space');print('ZOMBIE TEST OK');

