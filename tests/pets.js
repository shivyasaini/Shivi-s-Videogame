load(__dir+'/stub.js');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
step(3,0.016);const c=E.game.getContext('2d');
for(const pt of __PETS){const fn=check=>{};try{for(let t=0;t<2;t+=0.3)globalThis.__drawPreviews();}catch(e){throw new Error('preview threw for '+pt.id+': '+e.message);}}
print('pets:',__PETS.map(p=>p.id+' '+p.price).join(', '));print('PETS TEST OK');
