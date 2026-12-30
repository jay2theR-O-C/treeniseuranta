// Pitää sivun auki ilman verkkoa. Verkko ensin, välimuisti varalla.
const C='treeni-1', F=['./','index.html','config.js','supabase.js','manifest.webmanifest','icon-192.png'];
self.addEventListener('install',e=>e.waitUntil(caches.open(C).then(c=>c.addAll(F)).then(()=>self.skipWaiting())));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x.startsWith('treeni-')&&x!==C).map(x=>caches.delete(x)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{const r=e.request;if(r.method!=='GET'||new URL(r.url).origin!==location.origin)return;
const net=fetch(r).then(async a=>{if(a.ok){const c=await caches.open(C);await c.put(r,a.clone())}return a});
const old=()=>caches.match(r,{ignoreSearch:true}).then(a=>a||(r.mode==='navigate'?caches.match('index.html'):null));
e.waitUntil(net.catch(()=>{}));
// huono kenttä: 3 s jälkeen välimuistista
e.respondWith(Promise.race([net,new Promise(f=>setTimeout(f,3000))]).catch(()=>null).then(async a=>a||await old()||net))});
