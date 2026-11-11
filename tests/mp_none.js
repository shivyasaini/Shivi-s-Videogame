load(__dir+'/stub.js');load(__dir+'/check.js');drainMicrotasks();
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;drainMicrotasks();}
step(3,0.016);E.roomopen._fire('click',{stopPropagation(){}});print('no capability status:',E.roomstatus.textContent);if(!/sign-in|signed in/.test(E.roomstatus.textContent))throw new Error('absence text missing');
E.roomcode.value='zx9';E.roomjoin._fire('click',{});drainMicrotasks();step(2,0.016);print('join without live link: room',JSON.stringify(__S.room),'ctl',E.roomctl.textContent,'status:',E.roomstatus.textContent.slice(0,60));if(!__S.room||!__S.room.offline)throw new Error('offline race not started');
const sig=__S.anchors.map(a=>Math.round(a.x)).join('|');E.roomclose._fire('click',{});E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));step(90,0.016);print('timer:',E.roomctl.textContent);if(!/s$/.test(E.roomctl.textContent))throw new Error('no timer');
__win();step(40,0.016);print('race clear:',E.winsub.textContent,'level now',__S.room.level);if(__S.room.level!==2)throw new Error('race level');
E.roomopen._fire('click',{stopPropagation(){}});E.roomleave._fire('click',{});step(2,0.016);E.roomcode.value='ZX9';E.roomjoin._fire('click',{});drainMicrotasks();step(2,0.016);const sig2=__S.anchors.map(a=>Math.round(a.x)).join('|');print('same code same level:',sig===sig2);if(sig!==sig2)throw new Error('seed mismatch');
print('MP NONE OK');
