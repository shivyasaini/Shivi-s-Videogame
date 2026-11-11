load(__dir+'/stub.js');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;
function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);tap();step(3,0.016);
// pets
E.skinsbtn._fire('click',{stopPropagation(){}});E.code.value='RICH SHIVI 999';E.cheat._fire('submit',{preventDefault(){}});
__petCards.bat.b._fire('click',{});print('bat:',E.msg.textContent,'pet',__S.pet,'coins',__S.coins);if(__S.pet!=='bat')throw new Error('pet buy failed');
__petCards.bat.b._fire('click',{});print('bat again:',E.msg.textContent,'pet',__S.pet||'(none)');__petCards.bat.b._fire('click',{});
__drawPreviews();E.close._fire('click',{});tap();step(60,0.016);print('pet follows: dist',Math.hypot(__PET.x-__P.x,__PET.y-__P.y).toFixed(0));
// dragon boss on Kingdom level 5
__S.castleUnlocked=true;__setMap('castle');__S.castleLevel=5;__setMap('space');__setMap('castle');step(2,0.016);print('castle L5 boss:',!!__S.boss,'anchors',__S.anchors.length);if(!__S.boss)throw new Error('no boss');
const a0=__S.anchors[0],y0=a0.y;step(40,0.016);print('boss hooks move:',(a0.y!==y0));tap();step(2,0.016);
let fired=false,hit=false;for(let k=0;k<700;k++){step(1,0.016);if(__S.boss.fire.length)fired=true;__P.hook=null;__P.x=__S.anchors[__S.anchors.length-1].x+100;__P.y=__S.anchors[__S.anchors.length-1].y;__P.vx=0;__P.vy=0;if(E.flash.textContent==='SCORCHED!')hit=true;if(fired&&hit)break;}
print('dragon fired:',fired,'scorched the player:',hit);if(!fired||!hit)throw new Error('boss fire broken');
__S.castleLevel=6;__setMap('space');__setMap('castle');step(2,0.016);print('castle L6 boss:',!!__S.boss);if(__S.boss)throw new Error('boss on non-5 level');
// station: fly off the top of Space
__setMap('space');step(2,0.016);tap();step(2,0.016);__P.hook=null;__S.hold=false;__P.y=-1500;step(1,0.016);print('space at -1500:',__S.state,'flash',E.flash.textContent);if(__S.state!=='portal')throw new Error('station portal missing');
const caps=new Set();for(let k=0;k<620;k++){step(1,0.016);if(E.caption.textContent)caps.add(E.caption.textContent);}
print('captions:',[...caps].join(' | '));print('after: map',__S.map,'unlocked',__S.stationUnlocked,'hud',E.level.textContent,'skin',__skin().id);if(__S.map!=='station')throw new Error('not in station');
// zero-g: no gravity while drifting, reel-in while hooked
tap();step(2,0.016);__P.hook=null;__S.hold=false;__P.vx=0;__P.vy=0;const py=__P.y;step(30,0.016);print('drift 0.5s dy:',(__P.y-py).toFixed(1));if(Math.abs(__P.y-py)>2)throw new Error('gravity in space');
const an=__S.anchors[1];__P.x=an.x-250;__P.y=an.y+150;__P.vx=0;__P.vy=0;__P.hook=an;const d0=Math.hypot(an.x-__P.x,an.y-__P.y);step(20,0.016);const d1=Math.hypot(an.x-__P.x,an.y-__P.y);print('reel-in: dist',d0.toFixed(0),'->',d1.toFixed(0));if(d1>=d0)throw new Error('reel not pulling');
__P.hook=null;__P.y=-2400;step(1,0.016);print('drifted away ->',__S.state,'title',document.getElementById('deadtitle').textContent);if(__S.state!=='dead')throw new Error('no lost in space');
step(60,0.016);tap();step(2,0.016);tap();step(2,0.016);__win();step(30,0.016);print('station win -> level',E.level.textContent);
// astronaut feels some gravity on the station, others none
__S.owned.push('astro');__S.skin='astro';__S.state='win';__S.endAt=-100;tap();step(2,0.016);tap();step(2,0.016);__P.hook=null;__S.hold=false;__P.vx=0;__P.vy=0;const ay=__P.y;step(30,0.016);print('astro drift 0.5s dy:',(__P.y-ay).toFixed(1));if(__P.y-ay<20)throw new Error('astro has no gravity');
__S.skin='classic';__P.vx=0;__P.vy=0;const cy=__P.y;step(30,0.016);print('classic drift 0.5s dy:',(__P.y-cy).toFixed(1));if(Math.abs(__P.y-cy)>2)throw new Error('classic gained gravity');
print('NEWSTUFF TEST OK');
