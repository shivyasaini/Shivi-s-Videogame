load(__dir+'/stub.js');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;
function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
step(3,0.016);
// still on the title screen: unlock + switch via the cheat code
E.skinsbtn._fire('click',{stopPropagation(){}});E.code.value='SHIVI DOOMSDAY 13';E.cheat._fire('submit',{preventDefault(){}});
print('state:',__S.state,'map:',__S.map,'bldgs:',__apoc.bldgs.length,'cars:',__apoc.cars.length,'people:',__apoc.people.length,'fires:',__apoc.fires.length,'ads:',__apoc.ads.length,'clouds:',__apoc.clouds.length);
if(__apoc.bldgs.length===0||__apoc.cars.length===0)throw new Error('apoc not set up from title');
step(120,0.016);
// toggle back to space and again to apoc from title, must still be set up
__setMap('space');__setMap('apoc');if(__apoc.cars.length===0)throw new Error('apoc not set up on toggle');
step(60,0.016);print('TITLE TEST OK');

