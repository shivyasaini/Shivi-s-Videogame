load(__dir+'/stub.js');localStorage.setItem('hook-hero-owned','classic,shivya');localStorage.setItem('hook-hero-skin','shivya');localStorage.setItem('hook-hero-shivya-knight','1');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
step(3,0.016);print('after reload: owned',__S.owned.join(','),'skin',__skin().name,'flag',__S.shivyaKnight);if(__skin().name!=='Sir Shivya')throw new Error('armour not restored');print('SIR SHIVYA 2 OK');
