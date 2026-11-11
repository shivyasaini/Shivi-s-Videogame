load(__dir+'/stub.js');
// a fake room capability, installed before the game boots
globalThis.__lastPresence=null;globalThis.__peerHandlers=[];globalThis.__joined=[];
const fakeNR={name:'',presence(p){__lastPresence=p;return Promise.resolve();},onPeers(h){__peerHandlers.push(h);return()=>{};},peers(){return[];},leave(){return Promise.resolve();},emit(){return Promise.resolve();},on(){return()=>{};},connected(){return true;},onConnection(){return()=>{};}};
window.claude={use:async(n)=>n==='room'?{join:async(name)=>{__joined.push(name);fakeNR.name=name;return fakeNR;},presence(){},onPeers(){return()=>{};},peers(){return[];},connected(){return true;}}:null};
load(__dir+'/check.js');drainMicrotasks();
const E=__els;globalThis.__t=0;
function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;drainMicrotasks();}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);print('room cap:',!!__mp().ROOM,'status:',E.roomstatus.textContent);
E.roomopen._fire('click',{stopPropagation(){}});E.nick.value='Shivi';E.roomcode.value='abcd';E.roomjoin._fire('click',{});drainMicrotasks();step(2,0.016);
print('joined:',__joined.join(','),'room',JSON.stringify(__S.room),'map',__S.map,'hud',E.level.textContent,'ctl',E.roomctl.textContent,'hidden',E.roomctl.hidden);
if(!__S.room||__S.room.code!=='ABCD'||__joined[0]!=='hh-abcd')throw new Error('join failed');
const sig1=__S.anchors.map(a=>Math.round(a.x)+':'+Math.round(a.y)).join('|');
E.roomclose._fire('click',{});tap();step(30,0.016);print('presence:',JSON.stringify(__lastPresence));if(!__lastPresence||__lastPresence.nm!=='Shivi'||__lastPresence.lv!==1)throw new Error('presence missing');
// a friend appears on the same level: drawn without errors, listed, and a flash when they clear a level
const friend={peer:'k1',by:null,isMe:false,sameTab:false,kind:'viewer',guest:true,updatedAt:Date.now(),presence:{x:300,y:-200,vx:100,vy:0,hk:1,sk:'spidey',lv:1,st:'play',nm:'Krishiv',pet:'bat',ts:Date.now()}};
__peerHandlers[0]({peers:[friend],joined:[friend],left:[],updated:[]});step(30,0.016);print('peers:',__mp().ROOM_PEERS.length,'list:',E.roompeers.textContent,'ctl:',E.roomctl.textContent);
const friend2={...friend,presence:{...friend.presence,lv:2}};__peerHandlers[0]({peers:[friend2],joined:[],left:[],updated:[friend2]});step(2,0.016);print('friend cleared -> flash:',E.flash.textContent);if(!/krishiv cleared level 1/i.test(E.flash.textContent))throw new Error('no clear flash');
// win in a room: room level counts, personal level untouched
const lvl=__S.level;__win();step(40,0.016);print('room win -> room level',__S.room.level,'hud',E.level.textContent,'personal level',__S.level);if(__S.room.level!==2||__S.level!==lvl)throw new Error('room win wrong');
// same code -> identical level layout
E.roomleave._fire('click',{});step(2,0.016);print('left: room',__S.room,'ctl hidden',E.roomctl.hidden);
E.roomopen._fire('click',{stopPropagation(){}});E.roomcode.value='ABCD';E.roomjoin._fire('click',{});drainMicrotasks();step(2,0.016);
const sig2=__S.anchors.map(a=>Math.round(a.x)+':'+Math.round(a.y)).join('|');print('same layout for same code:',sig1===sig2);if(sig1!==sig2)throw new Error('levels differ');
E.roomleave._fire('click',{});step(2,0.016);
// switching map leaves the room
E.roomopen._fire('click',{stopPropagation(){}});E.roomcreate._fire('click',{});drainMicrotasks();step(2,0.016);print('created:',__S.room&&__S.room.code);__setMap('aqua');print('after map switch: room',__S.room);if(__S.room)throw new Error('room survived map switch');
print('MP TEST OK');
