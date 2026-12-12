// Ocaklı: çevrim dışı çalışma. Site kabuğu önbellekte durur; köyde internet zayıfken de açılır.
// Kişisel veri (Supabase istekleri) önbelleğe alınmaz.
const SURUM = 'ocakli-v2';
const KABUK = ['./', 'index.html', 'manifest.webmanifest', 'veri/ayar.js', 
  'simgeler/simge-192.png', 'simgeler/simge-512.png'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(SURUM).then(c => c.addAll(KABUK)).then(() => self.skipWaiting()));
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(k => Promise.all(k.filter(x => x !== SURUM).map(x => caches.delete(x))))
    .then(() => self.clients.claim()));
});
self.addEventListener('fetch', e => {
  const u = new URL(e.request.url);
  if (e.request.method !== 'GET') return;
  if (u.origin !== location.origin) return;            // hava, Supabase ve diğer siteler: hep canlı
  if (u.pathname.endsWith('resmi.json')) {              // duyurular: önce internet, olmazsa son kopya
    e.respondWith(fetch(e.request).then(r => { const k = r.clone(); caches.open(SURUM).then(c => c.put(e.request, k)); return r; })
      .catch(() => caches.match(e.request)));
    return;
  }
  e.respondWith(caches.match(e.request).then(h => h || fetch(e.request).then(r => {
    if (r.ok) { const k = r.clone(); caches.open(SURUM).then(c => c.put(e.request, k)); }
    return r;
  })).catch(() => caches.match('index.html')));
});
