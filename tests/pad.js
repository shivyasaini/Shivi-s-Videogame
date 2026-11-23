load(__dir+'/stub.js');localStorage.setItem('hook-hero-music','0');
// a fake DualSense: 17 buttons, 4 axes, a rumble motor that counts its calls
const btn=()=>({pressed:false,value:0});const pad={connected:true,buttons:Array.from({length:17},btn),axes:[0,0,0,0],rumbles:0,vibrationActuator:{playEffect(){pad.rumbles++;return Promise.resolve();}}};
let plugged=false;navigator.getGamepads=()=>plugged?[pad]:[];
const press=i=>{pad.buttons[i]={pressed:true,value:1};},lift=i=>{pad.buttons[i]={pressed:false,value:0};};
load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
step(3,0.016);print('no pad: on',__PAD.on,'state',__S.state);if(__PAD.on)throw new Error('pad on without a pad');
plugged=true;step(2,0.016);print('plugged: on',__PAD.on,'flash',E.flash.textContent,'hint hidden',E.padhint.hidden);if(!__PAD.on)throw new Error('pad not detected');
// X starts the run and grapples while held
press(0);step(2,0.016);print('X down: state',__S.state,'hold',__S.hold);if(__S.state!=='play'||!__S.hold)throw new Error('X did not start/hold');
step(40,0.016);print('holding: hooked',!!__P.hook,'rumbles',pad.rumbles);if(!__P.hook)throw new Error('X did not grapple');if(pad.rumbles<1)throw new Error('no grab rumble');
lift(0);step(2,0.016);print('X up: hooked',!!__P.hook,'hold',__S.hold);if(__P.hook||__S.hold)throw new Error('release failed');
// R2 grapples too
press(7);step(30,0.016);const r2=!!__P.hook||__S.hold;lift(7);step(2,0.016);print('R2 grapple:',r2);if(!r2)throw new Error('R2 failed');
// Triangle opens the shop, X is swallowed by the menu, Circle closes it
press(3);step(2,0.016);lift(3);step(1,0.016);print('triangle: shop',__S.shop);if(!__S.shop)throw new Error('shop did not open');
const st=__S.state;press(0);step(2,0.016);lift(0);step(1,0.016);if(__S.hold)throw new Error('grapple fired inside the shop');
press(5);step(2,0.016);lift(5);step(1,0.016);press(1);step(2,0.016);lift(1);step(1,0.016);print('circle: shop',__S.shop);if(__S.shop)throw new Error('shop did not close');
// L1 / R1 change map; Options goes to the menu
__S.castleUnlocked=true;__S.xmasUnlocked=true;const m0=__S.map;press(5);step(2,0.016);lift(5);step(1,0.016);const m1=__S.map;press(4);step(2,0.016);lift(4);step(1,0.016);print('maps:',m0,'>',m1,'>',__S.map);if(m1===m0||__S.map!==m0)throw new Error('map cycling failed');
press(9);step(2,0.016);lift(9);step(2,0.016);print('options: state',__S.state);if(__S.state!=='title')throw new Error('options did not open the menu');
// Square toggles Super Swing only once unlocked
press(2);step(2,0.016);lift(2);step(1,0.016);if(__S.turbo)throw new Error('super toggled while locked');__S.turboUnlocked=true;press(2);step(2,0.016);lift(2);step(1,0.016);print('square: super',__S.turbo);if(!__S.turbo)throw new Error('super toggle failed');
// TV mode: Create toggles it, the world zooms, the button reflects it
const d0=__dims();E.wrap.clientHeight=1080;E.wrap.clientWidth=1920;press(8);step(2,0.016);lift(8);step(1,0.016);const d1=__dims();
print('TV on',__TV.on,'zoom',__TV.z.toFixed(2),'view',Math.round(d1.W)+'x'+Math.round(d1.H),'canvas',E.game.width+'x'+E.game.height,'body',document.body.className,'btn',E.tvbtn.getAttribute('aria-pressed'));
if(!__TV.on||Math.abs(d1.H-640)>1||!/tv/.test(document.body.className))throw new Error('tv mode failed');if(E.game.width>2600)throw new Error('canvas too large');
press(8);step(2,0.016);lift(8);step(1,0.016);const d2=__dims();print('TV off',__TV.on,'view',Math.round(d2.W)+'x'+Math.round(d2.H));if(__TV.on||d2.H!==1080)throw new Error('tv off failed');
// unplugging mid-hold lets go
E.tvbtn._fire('click',{stopPropagation(){}});if(!__TV.on)throw new Error('tv button failed');E.tvbtn._fire('click',{stopPropagation(){}});
press(0);step(20,0.016);plugged=false;step(2,0.016);print('unplugged: on',__PAD.on,'hold',__S.hold);if(__PAD.on||__S.hold)throw new Error('unplug did not release');
print('PAD TEST OK');
