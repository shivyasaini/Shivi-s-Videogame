load(__dir+'/stub.js');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);tap();step(3,0.016);__S.castleUnlocked=true;__setMap('castle');step(2,0.016);
print('songs:',Object.keys(__SONGS).join(','),'castle file',__SONGS.castle.file);
const seen=new Set(),wx=new Set();let lights=[];
for(let k=0;k<330*20;k++){step(1,0.05);seen.add(__KD.phase);wx.add(__KD.target);if(k%600===0)lights.push(__KD.light.toFixed(2));}
print('phases seen over a day:',[...seen].join(' > '));print('light samples:',lights.join(' '));print('weather targets seen:',[...wx].join(','));
if(!seen.has('NIGHT')||!seen.has('NOON')||!seen.has('SUNSET'))throw new Error('day cycle incomplete');
E.skinsbtn._fire('click',{stopPropagation(){}});print('knight visible in Kingdom:',!__cards.knight.b.hidden,'| visible in aqua?');if(__cards.knight.b.hidden)throw new Error('knight missing in kingdom');E.close._fire('click',{});
__setMap('aqua');E.skinsbtn._fire('click',{stopPropagation(){}});print('knight hidden in aqua:',__cards.knight.b.hidden);if(!__cards.knight.b.hidden)throw new Error('knight leaked to aqua');
E.code.value='DARK RAIN 9';E.cheat._fire('submit',{preventDefault(){}});step(3,0.016);print('dark rain -> map',__S.map,'phase',__KD.phase,'light',__KD.light.toFixed(2),'weather',__KD.wx,'flash',E.flash.textContent);if(__S.map!=='castle'||__KD.light>0.3||__KD.wx!=='rain')throw new Error('dark rain code failed');
let bolts=0;for(let k=0;k<1500;k++){step(1,0.016);if(__KD.flash===1)bolts++;}print('bolts in 24 s of rain:',bolts);if(bolts<1)throw new Error('no lightning');
__setMap('space');step(5,0.016);print('KDAY TEST OK');
