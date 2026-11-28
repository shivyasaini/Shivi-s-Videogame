load(__dir+'/stub.js');localStorage.setItem('hook-hero-music','0');localStorage.setItem('hook-hero-sfx','0');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);tap();step(3,0.016);
const WS=[['shroom','MUSHROOM HOLLOW 14','sporeling',['sporeling','pixie','snailkid','toadprince','glowcap'],'sakura','Mushroom Hollow'],
  ['canal','lantern canals 15','gondolier',['gondolier','masker','harlequin','lamplighter','contessa'],'pirate','Lantern Canals'],
  ['desert','Desert of Kings 16','nomad',['nomad','explorer','mummy','jackal','pharaoh'],'candy','Desert of Kings'],
  ['jungle','JUNGLE-TEMPLE-17','wildchild',['wildchild','monkey','toucan','jaguar','guardian'],'shroom','Jungle Temple'],
  ['carnival','HAUNTED CARNIVAL 18','ghostkid',['ghostkid','pumpkinjack','trickster','ringmaster','rattles'],'gothic','Haunted Carnival']];
const g=document.getElementById('game').getContext('2d');
for(const [m,code,def,skins,from,name] of WS){
  E.code.value=code;E.cheat._fire('submit',{preventDefault(){}});step(3,0.016);
  print(m,'code -> map',__S.map,'unlocked',__S[m+'Unlocked'],'flash',E.flash.textContent,'body',document.body.dataset.map,'shop',E.shoptitle.textContent);
  if(__S.map!==m||!__S[m+'Unlocked'])throw new Error(m+' code failed');
  if(document.body.dataset.map!==m)throw new Error(m+' theme not applied');
  if(__skin().id!==def)throw new Error(m+' default skin wrong: '+__skin().id);
  const ti=__trackInfo();if(!ti||!ti.len||!ti.play)throw new Error(m+' has no music');
  tap();step(260,0.016);
  // bumpers appear on later levels; sweep the whole strip with time moving so every set piece and every cycle gets drawn
  __S[m+'Level']=9;__setMap('space');__setMap(m);step(2,0.016);tap();step(120,0.016);
  for(const cam of [0,3000,6000,12000,-3500]){__S.camX=cam;step(3,0.016);}
  for(let k=0;k<60;k++){step(30,0.05);__S.camX+=310;}
  for(let cam=-900;cam<12400;cam+=260){__S.camX=cam;step(2,0.016);step(1,0.9);}
  __S[m+'Level']=1;__win();step(40,0.016);if(__S[m+'Level']!==2)throw new Error(m+' level did not count: '+E.winsub.textContent);
  E.skinsbtn._fire('click',{stopPropagation(){}});const vis=Object.keys(__cards).filter(k=>!__cards[k].b.hidden);
  for(const k of skins)if(!vis.includes(k))throw new Error(m+' missing skin card '+k);
  if(vis.includes('gummy')||vis.includes('deckhand')||vis.includes('diver'))throw new Error(m+': other map skin leaked');
  step(3,0.016);E.close._fire('click',{});
  for(const id of skins){const sk=__SKINS.find(s=>s.id===id);if(!sk)throw new Error('no skin '+id);for(const md of ['stand','hook','fly','win'])__figure(g,0,0,-1.5,sk,md,{t:1,vx:10,vy:0,hx:0,hy:-100,grabs:1,legPh:0});}
  if(localStorage.getItem('hook-hero-'+m)!=='1'||localStorage.getItem('hook-hero-'+m+'-level')!=='2')throw new Error(m+' not saved');
  print(m,'ok: track',ti.len,'cards',skins.length,'win sub',E.winsub.textContent);
}
print('WORLDS3 OK');
