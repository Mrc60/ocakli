// Ocaklı: çevrim dışı çalışma. Site kabuğu önbellekte durur; köyde internet zayıfken de açılır.
// Kişisel veri (Supabase istekleri) önbelleğe alınmaz.
// Sayfanın kendisi (index.html, ayar.js) ÖNCE İNTERNETTEN alınır; internet yoksa önbellekteki kopya açılır.
// Böylece site güncellenince eski sürüm takılı kalmaz.
const SURUM = 'ocakli-v10';
const KABUK = ['./', 'index.html', 'koy.html', 'manifest.webmanifest', 'veri/ayar.js',
  'simgeler/ocakli-192.png', 'simgeler/ocakli-512.png', 'img/logo-ocakli.webp'];

self.addEventListener('install', e => {
  // cache:'reload' = tarayıcının kendi önbelleğini atla, dosyanın en yenisini al
  e.waitUntil(caches.open(SURUM).then(c => c.addAll(KABUK.map(u => new Request(u, { cache: 'reload' }))))
    .then(() => self.skipWaiting()));
});
self.addEventListener('activate', e => {
  let guncelleme = false;
  e.waitUntil(caches.keys().then(k => { const eski = k.filter(x => x !== SURUM); guncelleme = eski.length > 0;
      return Promise.all(eski.map(x => caches.delete(x))); })
    .then(() => self.clients.claim())
    // Güncellemeyse (ilk ziyaret değilse) eski sürümle açık duran sayfaları bir kez yenile
    .then(() => guncelleme ? self.clients.matchAll({ type: 'window' }) : [])
    .then(l => Promise.all(l.map(c => c.navigate(c.url).catch(() => {})))));
});
const sakla = (req, r) => { if (r && r.ok) { const k = r.clone(); caches.open(SURUM).then(c => c.put(req, k)); } return r; };
self.addEventListener('fetch', e => {
  const u = new URL(e.request.url);
  if (e.request.method !== 'GET') return;
  if (u.origin !== location.origin) return;            // hava, Supabase ve diğer siteler: hep canlı
  if (u.pathname.endsWith('.mp4')) return;              // video önbelleğe alınmaz, hep internetten
  const sayfa = e.request.mode === 'navigate' || u.pathname.endsWith('/') || u.pathname.endsWith('.html')
    || u.pathname.endsWith('.json') || u.pathname.endsWith('.js') || u.pathname.endsWith('.webmanifest');
  if (sayfa) {                                          // önce internet, olmazsa son kopya
    e.respondWith(fetch(e.request, { cache: 'no-cache' }).then(r => sakla(e.request, r))
      .catch(() => caches.match(e.request, { ignoreSearch: true }).then(h => h || caches.match('index.html'))));
    return;
  }
  e.respondWith(caches.match(e.request).then(h => h || fetch(e.request).then(r => sakla(e.request, r))));
});
