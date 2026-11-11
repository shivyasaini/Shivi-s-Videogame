load(__dir+'/stub.js');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
step(3,0.016);E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));step(3,0.016);
E.code.value='SHIVYA KNIGHT 7';E.cheat._fire('submit',{preventDefault(){}});step(2,0.016);print('before unlock:',E.msg.textContent);if(__S.shivyaKnight)throw new Error('armour without shivya');
E.code.value='shivya loves RE7';E.cheat._fire('submit',{preventDefault(){}});step(2,0.016);print('skin now',__skin().name);
E.code.value='SHIVYA KNIGHT 7';E.cheat._fire('submit',{preventDefault(){}});step(2,0.016);print('armour on:',__skin().name,'id',__skin().id,'immortal',__skin().immortal,'accs',__skin().accs.join(','),'rope',__skin().rope.type,'flash',E.flash.textContent,'stored',localStorage.getItem('hook-hero-shivya-knight'));
if(__skin().name!=='Sir Shivya'||!__skin().immortal||__skin().id!=='shivya')throw new Error('armour failed');
// draws without throwing in play and in previews, on several maps
__drawPreviews();for(const m of ['space','aqua','castle']){__setMap(m);__S[m==='aqua'?'skinAqua':m==='castle'?'skinCastle':'skin']='shivya';step(30,0.016);if(__skin().name!=='Sir Shivya')throw new Error('armour lost on '+m);}
print('armour sticks across maps');
// die -> rescued (still immortal)
__S.state='play';__P.y=__S.deathY+50;__P.hook=null;step(2,0.016);print('after falling:',__S.state);if(__S.state==='dead')throw new Error('sir shivya died');
E.code.value='SHIVYA KNIGHT 7';E.cheat._fire('submit',{preventDefault(){}});step(2,0.016);print('armour off:',__skin().name,'stored',localStorage.getItem('hook-hero-shivya-knight'));if(__skin().name!=='Shivya')throw new Error('toggle off failed');
print('SIR SHIVYA TEST OK');
