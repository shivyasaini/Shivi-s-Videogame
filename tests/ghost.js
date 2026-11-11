load(__dir+'/stub.js');
globalThis.btoa=globalThis.btoa||(s=>{const c='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';let o='';for(let i=0;i<s.length;i+=3){const a=s.charCodeAt(i),b=s.charCodeAt(i+1),d=s.charCodeAt(i+2);const n=(a<<16)|((b||0)<<8)|(d||0);o+=c[n>>18&63]+c[n>>12&63]+(isNaN(b)?'=':c[n>>6&63])+(isNaN(d)?'=':c[n&63]);}return o;});
globalThis.atob=globalThis.atob||(s=>{const c='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';let o='';s=s.replace(/=+$/,'');let bits=0,val=0;for(const ch of s){val=(val<<6)|c.indexOf(ch);bits+=6;if(bits>=8){bits-=8;o+=String.fromCharCode((val>>bits)&255);}}return o;});
load(__dir+'/check.js');drainMicrotasks();
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;drainMicrotasks();}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);E.roomopen._fire('click',{stopPropagation(){}});E.nick.value='Shivi';E.roomcode.value='RACE';E.roomjoin._fire('click',{});drainMicrotasks();step(2,0.016);E.roomclose._fire('click',{});
tap();step(90,0.016);print('recording pts:',__RACE.rec&&__RACE.rec.pts.length);__win();step(40,0.016);
print('board:',E.boardlist.textContent.replace(/\n/g,' / '));if(!/Shivi/.test(E.boardlist.textContent))throw new Error('no board entry');
const myKey=Object.keys(__RACE.ghosts)[0];print('ghost saved:',myKey,'pts',__RACE.ghosts[myKey].pts.length,'time',__RACE.ghosts[myKey].time.toFixed(2));
// encode -> decode round trip
const code=__ghostEncode(__RACE.ghosts[myKey]);const g=__ghostDecode(code);print('ghost code length',code.length,'decoded',g.name,g.lv,g.pts.length,'first',g.pts[0]);if(!g||g.pts.length!==__RACE.ghosts[myKey].pts.length)throw new Error('round trip failed');
// a friend's ghost pasted in for level 1 shows up and is drawn when replaying level 1
const friendCode=code.replace('|Shivi|','|Krishiv|');E.roomopen._fire('click',{stopPropagation(){}});E.ghostbox.value=friendCode;E.ghostadd._fire('click',{});print('add ghost:',E.ghostmsg.textContent,'| board:',E.boardlist.textContent.replace(/\n/g,' / '));if(!/Krishiv/.test(E.boardlist.textContent))throw new Error('friend not on board');
E.friendname.value='Kabir';E.friendlvl.value='1';E.friendtime.value='9.5';E.friendadd._fire('click',{});print('manual time:',E.boardlist.textContent.split('\n')[0]);if(!/Kabir 9\.5s/.test(E.boardlist.textContent))throw new Error('manual time missing');
E.roomleave._fire('click',{});step(2,0.016);E.roomcode.value='RACE';E.roomjoin._fire('click',{});drainMicrotasks();step(2,0.016);E.roomclose._fire('click',{});tap();step(30,0.016);print('ghosts replaying on level 1:',__RACE.play.length,__RACE.play.map(g=>g.name).join(','));if(__RACE.play.length<2)throw new Error('ghosts not loaded');
print('GHOST TEST OK');
