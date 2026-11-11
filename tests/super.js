load(__dir+'/stub.js');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;
function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);tap();step(3,0.016);
for(const [code,id] of [['krishiv loves RE8','krishiv'],['shivya loves RE7','shivya']]){E.skinsbtn._fire('click',{stopPropagation(){}});E.code.value=code;E.cheat._fire('submit',{preventDefault(){}});print(code,'->',E.msg.textContent,'wearing',__skin().id);if(__skin().id!==id)throw new Error(id+' not worn');E.close._fire('click',{});}
// fall off the world: rescued, not dead
tap();step(2,0.016);__P.hook=null;__S.hold=false;__P.x=300;__P.y=__S.deathY+5;__P.vx=0;__P.vy=100;step(1,0.016);
print('fell -> state',__S.state,'y',__P.y.toFixed(0),'vy',__P.vy.toFixed(0),'flash',E.flash.textContent);if(__S.state!=='play')throw new Error('immortal died');
// drawing both in every mode
for(const id of ['krishiv','shivya']){const sk=__SKINS.find(s=>s.id===id);for(const mode of ['stand','hook','fly','win'])__figure(E.game.getContext('2d'),0,0,-Math.PI/2,sk,mode,{t:1,vx:100,vy:0,hx:40,hy:-80,grabs:1});}
// zombies cannot eat them either
__S.zombieUnlocked=true;__setMap('zombie');step(2,0.016);tap();step(2,0.016);let dead=false;const bx=__P.x;for(let k=0;k<900;k++){const tt=k*0.016;__P.x=bx+50*Math.sin(tt*3);__P.y=-120;__P.vx=150*Math.cos(tt*3);__P.vy=0;__P.hook=null;step(1,0.016);if(__S.state==='dead'){dead=true;break;}}
print('dawdling with zombies as super skin -> dead:',dead,'gap',__S.horde.gap.toFixed(2));if(dead)throw new Error('zombies ate an immortal');
// garden level 5 death: no fall to Dead Earth while immortal
__S.gardenUnlocked=true;__setMap('garden');__S.skinGarden='krishiv';__S.gardenLevel=5;step(2,0.016);tap();step(2,0.016);__die();print('garden L5 as immortal ->',__S.state,'map',__S.map);if(__S.map!=='garden')throw new Error('immortal fell from heaven');
// classic still dies
__S.skin='classic';__setMap('space');step(2,0.016);tap();step(2,0.016);__die();print('classic die ->',__S.state);if(__S.state!=='dead')throw new Error('classic immortal?!');
print('SUPER TEST OK');

