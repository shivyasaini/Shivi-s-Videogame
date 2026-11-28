load(__dir+'/stub.js');localStorage.setItem('hook-hero-music','0');localStorage.setItem('hook-hero-sfx','0');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
const code=c=>{E.code.value=c;E.cheat._fire('submit',{preventDefault(){}});step(3,0.016);};
step(3,0.016);tap();step(3,0.016);
const WORLDS=['apocUnlocked','clockUnlocked','gardenUnlocked','zombieUnlocked','castleUnlocked','stationUnlocked','xmasUnlocked','sakuraUnlocked','gothicUnlocked','candyUnlocked','pirateUnlocked','shroomUnlocked','canalUnlocked','desertUnlocked','jungleUnlocked','carnivalUnlocked'];
print('before: owned',__S.owned.length,'pets',__S.petsOwned.length,'worlds',WORLDS.filter(k=>__S[k]).length,'coins',__S.coins);
const coins=__S.coins,lvl=__S.level,map=__S.map,wear=__S.skin,turbo=__S.turbo,slow=__S.slowZ;
code('master key 13');
const msg=Object.keys(E).map(k=>E[k]&&E[k].textContent||'').find(t=>/Master key/.test(t))||'';
print('after: owned',__S.owned.length,'/',__SKINS.length,'pets',__S.petsOwned.length,'/',__PETS.length,'worlds',WORLDS.filter(k=>__S[k]).length,'flash',E.flash.textContent);
print('msg:',msg);
for(const sk of __SKINS)if(!__S.owned.includes(sk.id))throw new Error('skin not unlocked: '+sk.id);
for(const pt of __PETS)if(!__S.petsOwned.includes(pt.id))throw new Error('pet not unlocked: '+pt.id);
for(const k of WORLDS)if(!__S[k])throw new Error('world locked: '+k);
if(!__S.turboUnlocked||!__S.slowZUnlocked)throw new Error('switches locked');
if(new Set(__S.owned).size!==__S.owned.length||new Set(__S.petsOwned).size!==__S.petsOwned.length)throw new Error('duplicates');
// nothing else moves: coins, level, map, outfit and the switches stay as they were
if(__S.coins!==coins||__S.level!==lvl||__S.map!==map||__S.skin!==wear||__S.turbo!==turbo||__S.slowZ!==slow)throw new Error('master key changed progress');
if(!msg)throw new Error('no message');
// saved for good
if(localStorage.getItem('hook-hero-owned').split(',').length!==__SKINS.length)throw new Error('skins not saved');
if(localStorage.getItem('hook-hero-pets').split(',').length!==__PETS.length)throw new Error('pets not saved');
for(const k of ['apoc','clock','garden','zombie','castle','station','xmas','sakura','gothic','candy','pirate','shroom','canal','desert','jungle','carnival','turbo-unlocked','slowz-unlocked'])if(localStorage.getItem('hook-hero-'+k)!=='1')throw new Error('not saved: '+k);
// every world is now on the Map button, and each one loads and plays
E.close._fire('click',{});const seen=[];
for(let i=0;i<26;i++){__cycleMap(1);step(4,0.016);if(seen.includes(__S.map))break;seen.push(__S.map);tap();step(30,0.016);tap();step(2,0.016);}
print('map button visits:',seen.join(','));
for(const m of ['space','aqua','apoc','clock','garden','zombie','castle','station','xmas','sakura','gothic','candy','pirate','shroom','canal','desert','jungle','carnival'])if(!seen.includes(m))throw new Error('map not reachable: '+m);
// every skin wearable: secret cards no longer ask for a code
__setMap('space');step(2,0.016);E.skinsbtn._fire('click',{stopPropagation(){}});
const before=__S.owned.length;code('MASTERKEY13');
const again=Object.keys(E).map(k=>E[k]&&E[k].textContent||'').find(t=>/already have everything/.test(t));
print('second time:',again,'| owned still',__S.owned.length);if(!again||__S.owned.length!==before)throw new Error('second use misbehaved');
print('MASTER TEST OK');
