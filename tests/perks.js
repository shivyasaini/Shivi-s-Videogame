load(__dir+'/stub.js');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);tap();step(3,0.016);
let stopped=false;E.roomopen._fire('pointerdown',{stopPropagation(){stopped=true;}});print('play together press stops the game tap:',stopped);if(!stopped)throw new Error('roomopen still leaks');
__S.petsOwned=__PETS.map(p=>p.id);
const play=()=>{__S.state='ready';tap();step(2,0.016);__P.hook=null;__S.hold=false;};const fresh=()=>{__S.state='win';__S.endAt=-100;tap();step(2,0.016);tap();step(2,0.016);__P.hook=null;__S.hold=false;};
// cat: one save per level
__S.pet='cat';__setMap('aqua');__setMap('space');play();__P.x=600;__P.y=__S.deathY+5;__P.vx=0;__P.vy=50;step(1,0.016);print('cat fall ->',__S.state,'flash',E.flash.textContent,'vy',__P.vy.toFixed(0));if(__S.state!=='play')throw new Error('cat did not save');
__P.y=__S.deathY+5;__P.vy=50;step(1,0.016);print('cat second fall ->',__S.state);if(__S.state!=='dead')throw new Error('cat saved twice');
// bunny hop
__S.pet='bunny';__setMap('aqua');__setMap('space');play();const an=__S.anchors[0];__P.hook=an;__P.vy=0;__release();print('bunny release vy',__P.vy);if(__P.vy>-200)throw new Error('no hop');
// fox reach
__S.pet='fox';__P.hook=null;__P.x=an.x-480;__P.y=an.y;__P.vx=0;__P.vy=0;__S.hold=true;step(1,0.016);print('fox grab at 480px:',!!__P.hook);if(!__P.hook)throw new Error('fox reach missing');__S.hold=false;__P.hook=null;
__S.pet='';__P.x=an.x-480;__P.y=an.y;__S.hold=true;step(1,0.016);print('no pet grab at 480px:',!!__P.hook);if(__P.hook)throw new Error('reach changed without fox');__S.hold=false;__P.hook=null;
// owl reward, unicorn coins
const c0=__S.coins;__S.pet='owl';__win();const r1=__S.coins-c0;step(40,0.016);__S.pet='';__S.state='ready';tap();step(2,0.016);const c1=__S.coins;__win();const r2=__S.coins-c1;print('reward owl',r1,'vs plain',r2);if(r1<=r2)throw new Error('owl bonus missing');
step(40,0.016);__S.pet='unicorn';fresh();const coin=__S.coinsArr.find(c=>!c.got);const cc=__S.coins;__P.hook=null;__P.x=coin.x;__P.y=coin.y;__P.vx=0;__P.vy=0;step(1,0.016);print('unicorn coin worth',__S.coins-cc);if(__S.coins-cc!==10)throw new Error('unicorn coin wrong');
// dog magnet
__S.pet='dog';fresh();const c2=__S.coinsArr.filter(c=>!c.got)[1]||__S.coinsArr.find(c=>!c.got),d0=Math.hypot(c2.x-__P.x,c2.y-__P.y);__P.hook=null;__P.x=c2.x-120;__P.y=c2.y;__P.vx=0;__P.vy=0;const dd0=Math.hypot(c2.x-__P.x,c2.y-__P.y);const fx=__P.x,fy=__P.y;for(let k=0;k<10;k++){step(1,0.016);__P.x=fx;__P.y=fy;__P.vx=0;__P.vy=0;}const dd1=Math.hypot(c2.x-__P.x,c2.y-__P.y);print('dog pulls coin:',dd0.toFixed(0),'->',dd1.toFixed(0),'got',c2.got);if(!(dd1<dd0-30||c2.got))throw new Error('dog magnet not pulling');
// baby dragon toasts a bumper
__S.pet='dragonling';__S.level=8;__setMap('aqua');__setMap('space');play();if(!__S.bumpers.length)__S.bumpers.push({x:__P.x+200,y:__P.y,r:26});const nb=__S.bumpers.length;const b=__S.bumpers[0];
let toasted=false;for(let k=0;k<700;k++){__P.x=b.x-200;__P.y=b.y;__P.vx=100;__P.vy=0;__P.hook=null;step(1,0.016);if(__S.bumpers.length<nb){toasted=true;break;}}
print('baby dragon toasted a bumper:',toasted,'flash',E.flash.textContent);if(!toasted)throw new Error('no fire breath');
// menu button returns to the title
E.menubtn._fire('click',{stopPropagation(){}});step(2,0.016);print('menu -> state',__S.state,'title hidden',E.title.hidden);if(__S.state!=='title')throw new Error('menu failed');
print('PERKS TEST OK');
