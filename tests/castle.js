load(__dir+'/stub.js');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;
function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);tap();step(3,0.016);
for(const code of ['KING SHIVI 42','SUPER SWING 99']){E.skinsbtn._fire('click',{stopPropagation(){}});E.code.value=code;E.cheat._fire('submit',{preventDefault(){}});}E.close._fire('click',{});
__S.clockUnlocked=true;__setMap('clock');__S.clockLevel=10;__setMap('space');__setMap('clock');__S.skinClock='royal';step(2,0.016);
print('setup: map',__S.map,'level',__S.clockLevel,'wearing',__skin().id,'turbo',__S.turbo);
// not high enough: nothing happens
tap();step(2,0.016);__P.hook=null;__S.hold=false;__P.x=400;__P.y=-900;__P.vy=-100;step(1,0.016);print('at -900:',__S.state);if(__S.state!=='play')throw new Error('triggered too low');
// high enough: through the ceiling
__P.y=-1200;step(1,0.016);print('at -1200:',__S.state,'flash',E.flash.textContent);if(__S.state!=='portal')throw new Error('no portal');
const caps=new Set();for(let k=0;k<620;k++){step(1,0.016);if(E.caption.textContent)caps.add(E.caption.textContent);}
print('captions:',[...caps].join(' | '));print('after: map',__S.map,'state',__S.state,'unlocked',__S.castleUnlocked,'body',document.body.dataset.map,'skin',__skin().id,'hud',E.level.textContent);
if(__S.map!=='castle'||!__S.castleUnlocked)throw new Error('kingdom not entered');
print('kingdom cards:',__SKINS.filter(sk=>!__cards[sk.id].b.hidden).map(sk=>sk.id).join(','));
tap();step(120,0.016);print('playing: state',__S.state,'hooked',!!__P.hook);__win();step(40,0.016);print('win -> level',E.level.textContent);
// wrong skin on level 10: no trigger
__setMap('clock');__S.skinClock='gear';step(2,0.016);tap();step(2,0.016);__P.hook=null;__S.hold=false;__P.y=-1300;step(1,0.016);print('as Gearhead at -1300:',__S.state);if(__S.state==='portal')throw new Error('triggered without royal');
print('CASTLE TEST OK');

