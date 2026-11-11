const anyFn=new Proxy(function(){},{get:(t,k)=>k==='bind'?()=>anyFn:anyFn,apply:()=>ctxProxy});
const negR=(name,r)=>{if(!(r>=0))throw new RangeError('IndexSizeError: '+name+' radius '+r+' is negative');};
const ctxProxy=new Proxy({},{get:(t,k)=>{if(k==='canvas')return {width:800,height:600};if(k==='arc')return (x,y,r)=>{negR('arc',r);return ctxProxy;};if(k==='ellipse')return (x,y,rx,ry)=>{negR('ellipse',rx);negR('ellipse',ry);return ctxProxy;};if(k==='createRadialGradient')return (x0,y0,r0,x1,y1,r1)=>{negR('gradient',r0);negR('gradient',r1);return ctxProxy;};return anyFn;},set:()=>true});
function mkClassList(o){const set=new Set();return {add(...c){c.forEach(x=>set.add(x));o.className=[...set].join(' ');},remove(...c){c.forEach(x=>set.delete(x));o.className=[...set].join(' ');},toggle(c,f){const on=f===undefined?!set.has(c):!!f;on?set.add(c):set.delete(c);o.className=[...set].join(' ');return on;},contains(c){return set.has(c);}};}
function el(id){const listeners={},attrs={};const o={id,hidden:false,textContent:'',innerHTML:'',className:'',value:'',dataset:{},style:{},children:[],
  clientWidth:400,clientHeight:700,width:0,height:0,disabled:false,checked:false,tagName:'DIV',
  addEventListener(n,f){(listeners[n]=listeners[n]||[]).push(f);},removeEventListener(n,f){listeners[n]=(listeners[n]||[]).filter(g=>g!==f);},
  _fire(n,e){(listeners[n]||[]).forEach(f=>f(e||{preventDefault(){},stopPropagation(){},target:null}));},
  dispatchEvent(e){this._fire(e&&e.type,e);return true;},
  getContext(){return ctxProxy;},appendChild(c){this.children.push(c);return c;},append(...c){this.children.push(...c);},prepend(...c){this.children.unshift(...c);},removeChild(c){this.children=this.children.filter(x=>x!==c);},remove(){},insertBefore(c){this.children.push(c);return c;},
  setAttribute(k,v){attrs[k]=String(v);},getAttribute(k){return attrs[k]??null;},removeAttribute(k){delete attrs[k];},hasAttribute(k){return k in attrs;},contains(){return false;},closest(){return null;},matches(){return false;},
  querySelector(){return el('q');},querySelectorAll(){return [];},getBoundingClientRect(){return {left:0,top:0,width:400,height:700,right:400,bottom:700};},
  focus(){},blur(){},select(){},click(){this._fire('click');},scrollIntoView(){},
  get offsetWidth(){return 1;},get offsetHeight(){return 1;},type:'',_listeners:listeners,play(){return Promise.resolve();},pause(){},load(){},volume:1,currentTime:0,duration:10,paused:true,src:'',
  toDataURL(){return '';},toBlob(cb){cb&&cb({});},firstChild:null,lastChild:null,parentNode:null};o.classList=mkClassList(o);o.parentElement=null;return o;}
const els={};
const body=el('body');body.dataset={};
globalThis.document={body,documentElement:el('html'),head:el('head'),querySelectorAll:()=>[],querySelector:()=>null,getElementById(id){return els[id]||(els[id]=el(id));},createElement(t){return el(t);},createElementNS(ns,t){return el(t);},createTextNode(t){return {textContent:t};},addEventListener(){},removeEventListener(){},hidden:false,visibilityState:'visible',fonts:{ready:Promise.resolve(),load:()=>Promise.resolve()},activeElement:null,title:''};
let rafs=[];
globalThis.window=globalThis;globalThis.self=globalThis;globalThis.addEventListener=()=>{};globalThis.removeEventListener=()=>{};globalThis.requestAnimationFrame=f=>{rafs.push(f);return 1;};globalThis.cancelAnimationFrame=()=>{};
globalThis.devicePixelRatio=2;globalThis.innerWidth=400;globalThis.innerHeight=700;
const store={};globalThis.localStorage={getItem:k=>store[k]??null,setItem:(k,v)=>{store[k]=String(v);},removeItem:k=>{delete store[k];},clear(){for(const k in store)delete store[k];},key:i=>Object.keys(store)[i]??null,get length(){return Object.keys(store).length;}};
globalThis.sessionStorage=globalThis.localStorage;
globalThis.setTimeout=()=>0;globalThis.setInterval=()=>0;globalThis.clearTimeout=()=>{};globalThis.clearInterval=()=>{};globalThis.queueMicrotask=f=>{};
globalThis.performance={now:()=>globalThis.__t||0};
globalThis.navigator={userAgent:'jsc',clipboard:{writeText:()=>Promise.resolve(),readText:()=>Promise.resolve('')},vibrate(){},share:undefined,maxTouchPoints:0,language:'en'};
globalThis.location={href:'http://localhost/',search:'',hash:'',hostname:'localhost',origin:'http://localhost',protocol:'http:',pathname:'/',reload(){}};
globalThis.history={replaceState(){},pushState(){}};
globalThis.matchMedia=()=>({matches:false,addEventListener(){},addListener(){}});
globalThis.getComputedStyle=()=>({getPropertyValue:()=>''});
globalThis.fetch=()=>Promise.resolve({ok:false,status:404,arrayBuffer:()=>Promise.resolve(new ArrayBuffer(0)),json:()=>Promise.resolve({}),text:()=>Promise.resolve('')});
globalThis.Image=function(){return el('img');};globalThis.Audio=function(){return el('audio');};
globalThis.Path2D=function(){};globalThis.OffscreenCanvas=function(){return el('canvas');};
globalThis.URL={createObjectURL:()=>'blob:',revokeObjectURL(){}};globalThis.Blob=function(){};
globalThis.ResizeObserver=class{observe(){}disconnect(){}unobserve(){}};globalThis.IntersectionObserver=class{observe(){}disconnect(){}};globalThis.MutationObserver=class{observe(){}disconnect(){}};
globalThis.CustomEvent=class{constructor(t,o){this.type=t;Object.assign(this,o||{});}};globalThis.Event=globalThis.CustomEvent;
globalThis.crypto={getRandomValues(a){for(let i=0;i<a.length;i++)a[i]=Math.floor(Math.random()*256);return a;},randomUUID(){return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g,c=>(Math.random()*16|0).toString(16));}};
globalThis.alert=()=>{};globalThis.confirm=()=>true;globalThis.prompt=()=>'';globalThis.open=()=>null;globalThis.scrollTo=()=>{};globalThis.focus=()=>{};
globalThis.__els=els;globalThis.__rafs=()=>{const r=rafs;rafs=[];return r;};
