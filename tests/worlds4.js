// the natural ways in, the cutscenes, the map cycle, and a reload
load(__dir+'/stub.js');for(const [k,v] of [['music','0'],['sfx','0'],['sakura','1'],['pirate','1'],['candy','1'],['gothic','1'],['jungle','1'],['jungle-level','4'],['owned','classic,jaguar'],['skin-jungle','jaguar']])localStorage.setItem('hook-hero-'+k,v);load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
step(3,0.016);
__setMap('jungle');step(3,0.016);if(__S.jungleLevel!==4||__skin().id!=='jaguar')throw new Error('jungle save lost');
for(const [from,to] of [['sakura','shroom'],['pirate','canal'],['candy','desert'],['shroom','jungle'],['gothic','carnival']]){
  __S[to+'Unlocked']=to==='jungle';__setMap(from);step(2,0.016);__S.state='play';__P.y=-1200;__P.vy=-50;__P.hook=null;step(2,0.016);
  if(__S.state!=='portal'||__S.portal.to!==to)throw new Error(from+' -> '+to+' portal failed: '+__S.state);
  const caps=new Set();for(let k=0;k<620;k++){step(1,0.016);caps.add(E.caption.textContent);}
  const n=[...caps].filter(Boolean).length;print(from,'->',to,'captions',n,'after:',__S.state,__S.map,'flash',E.flash.textContent);
  if(__S.map!==to||!__S[to+'Unlocked'])throw new Error('portal did not land in '+to);if(n<4)throw new Error('captions missing for '+to);
}
// older ways in still work
__setMap('aqua');step(2,0.016);__S.state='play';__P.y=-1200;__P.vy=-50;__P.hook=null;step(2,0.016);if(__S.portal.to!=='pirate')throw new Error('aqua -> pirate lost');
print('WORLDS4 OK');
