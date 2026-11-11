load(__dir+'/stub.js');
load(__dir+'/check.js');
const E=__els;globalThis.__t=0;
function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();if(!fs.length)throw new Error('no raf');for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(5,0.016);tap();step(60,0.016);
for(let k=0;k<6;k++){tap();step(30,0.016);}
E.skinsbtn._fire('click',{stopPropagation(){}});step(10,0.016);
E.code.value='ALL MINE 2026';E.cheat._fire('submit',{preventDefault(){}});print('code:',E.msg.textContent);
E.code.value='RICH SHIVI 999';E.cheat._fire('submit',{preventDefault(){}});print('coins:',E.coins.textContent);
const cards=E.skins.children;print('cards:',cards.length);E.close._fire('click');
for(const c of cards){c._fire('click');tap();step(20,0.016);}
__S.state='play';__win();step(40,0.016);print('space win:',__S.state,E.winsub.textContent,E.earned.textContent);
step(60,0.016);tap();step(5,0.016);
__S.state='play';let f=__S.finish;__P.x=f.x+f.w+15;__P.y=f.y+60;__P.vx=300;__P.vy=600;__P.hook=null;__S.hold=false;
let fr=0;while(__S.state==='play'&&fr<400){step(1,0.016);fr++;}print('near miss:',__S.state);
step(60,0.016);tap();step(5,0.016);
__S.state='play';f=__S.finish;__P.x=f.x+f.w+120;__P.y=f.y+250;__P.vx=300;__P.vy=600;__P.hook=null;__S.hold=false;
fr=0;while(__S.state==='play'&&fr<400){step(1,0.016);fr++;}print('far miss:',__S.state);
step(60,0.016);tap();step(5,0.016);
__setMap('aqua');print('map:',__S.map,'wearing:',__skin().id,'title:',E.shoptitle.textContent);
step(30,0.016);tap();step(5,0.016);tap();step(60,0.016);
E.skinsbtn._fire('click',{stopPropagation(){}});step(5,0.016);
const vis=__SKINS.filter(s=>!__cards[s.id].b.hidden).map(s=>s.id);print('visible in aqua:',vis.join(','));
for(const id of vis){__cards[id].b._fire('click');step(2,0.016);}
E.close._fire('click');
for(const id of vis){__S.skinAqua=id;tap();step(25,0.016);}
__S.state='play';__win();step(50,0.016);print('aqua win:',__S.state);
__setMap('space');
// ---- apocalypse ----
E.skinsbtn._fire('click',{stopPropagation(){}});step(3,0.016);
E.code.value='SHIVI DOOMSDAY 13';E.cheat._fire('submit',{preventDefault(){}});step(3,0.016);
print('apoc unlocked:',__S.apocUnlocked,'map:',__S.map,'level hud:',E.level.textContent,'body:',document.body.dataset.map,'shop open:',__S.shop);
step(120,0.016);print('meteors/booms/people/cars:',__apoc.meteors.length,__apoc.booms.length,__apoc.people.length,__apoc.cars.length);
tap();step(5,0.016);tap();step(90,0.016);
for(let L=1;L<=4;L++){__S.state='play';__win();step(50,0.016);print('apoc clear',L,'->',__S.state,E.winsub.textContent,'next',__S.apocLevel);step(40,0.016);tap();step(5,0.016);tap();step(5,0.016);tap();step(30,0.016);}
__S.state='play';__win();print('after 5th clear state:',__S.state,'cut?',!!__S.cut);
let n=0;while(__S.state==='cut'&&n<1200){step(1,0.016);n++;}
print('cut ended after',(n*0.016).toFixed(1),'s state:',__S.state,'done:',__S.apocDone,'restored hidden:',E.restored.hidden,'caption:',JSON.stringify(E.caption.textContent));
tap();step(5,0.016);print('after tap:',__S.state,'level',E.level.textContent);
step(120,0.016);tap();step(5,0.016);tap();step(60,0.016);
__S.state='play';__win();step(50,0.016);print('replay clear in restored world:',__S.state,'next level',__S.apocLevel);
__setMap('space');print('space again:',__S.map,'level hud',E.level.textContent);
print('ALL TESTS OK');
