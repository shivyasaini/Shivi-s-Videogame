load(__dir+'/stub.js');for(const [k,v] of [['candy','1'],['candy-level','6'],['pirate','1'],['pirate-level','3'],['map','pirate'],['owned','classic,bones,sundae'],['skin-pirate','bones'],['skin-candy','sundae']])localStorage.setItem('hook-hero-'+k,v);load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
step(3,0.016);print('reload: map',__S.map,'level',__S.pirateLevel,'skin',__skin().name);if(__S.map!=='pirate'||__S.pirateLevel!==3||__skin().id!=='bones')throw new Error('pirate save lost');
__setMap('candy');step(3,0.016);print('candy: level',__S.candyLevel,'skin',__skin().name);if(__S.candyLevel!==6||__skin().id!=='sundae')throw new Error('candy save lost');
print('WORLDS2 OK');
