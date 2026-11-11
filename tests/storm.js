load(__dir+'/stub.js');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);tap();step(3,0.016);__S.castleUnlocked=true;__setMap('castle');step(2,0.016);
// lock the storm
E.code.value='storm forever 9';E.cheat._fire('submit',{preventDefault(){}});step(3,0.016);
print('lock -> map',__S.map,'lock',__KD.lock,'phase',__KD.phase,'light',__KD.light.toFixed(2),'wx',__KD.wx,'flash',E.flash.textContent,'stored',localStorage.getItem('hook-hero-storm'));
if(!__KD.lock||__S.map!=='castle'||__KD.wx!=='rain')throw new Error('lock failed');
// run two full days: must stay night + rain
const seen=new Set(),wx=new Set();let bolts=0;
for(let k=0;k<2*300*20;k++){step(1,0.05);seen.add(__KD.phase);wx.add(__KD.target);if(__KD.flash===1)bolts++;}
print('phases over 2 days while locked:',[...seen].join(','),'| weather:',[...wx].join(','),'| light',__KD.light.toFixed(2),'| bolts',bolts);
if(seen.size!==1||!seen.has('NIGHT')||wx.size!==1||!wx.has('rain')||__KD.light>0.3)throw new Error('storm did not hold');
if(bolts<20)throw new Error('too few bolts');
const E2=E;
// back to normal
E2.code.value='CLEAR SKIES 9';E2.cheat._fire('submit',{preventDefault(){}});step(3,0.016);
print('clear -> lock',__KD.lock,'wx',__KD.wx,'phase',__KD.phase,'light',__KD.light.toFixed(2),'flash',E2.flash.textContent,'stored',localStorage.getItem('hook-hero-storm'));
if(__KD.lock||__KD.wx!=='clear'||__KD.light<0.9||localStorage.getItem('hook-hero-storm'))throw new Error('clear skies failed');
const seen2=new Set();for(let k=0;k<300*20;k++){step(1,0.05);seen2.add(__KD.phase);}
print('phases after clear:',[...seen2].join(' > '));if(!seen2.has('SUNSET')||!seen2.has('NIGHT'))throw new Error('day cycle did not resume');
// plain DARK RAIN 9 still temporary
E2.code.value='DARK RAIN 9';E2.cheat._fire('submit',{preventDefault(){}});step(3,0.016);if(__KD.lock)throw new Error('dark rain should not lock');
const seen3=new Set();for(let k=0;k<300*20;k++){step(1,0.05);seen3.add(__KD.phase);}print('phases after dark rain:',[...seen3].join(' > '));if(seen3.size<3)throw new Error('dark rain stuck');
print('STORM TEST OK');
