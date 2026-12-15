// Offline cache: app shell first, data files cached as they are opened.
const CACHE = 'sajda-v1';
const SHELL = ['./', 'index.html', 'style.css', 'app.js', 'i18n.js', 'manifest.json', 'icon-180.png', 'icon-192.png',
  'data/quran/surahs.tsv', 'data/quran/names_uz.txt', 'data/quran/names_ru.txt', 'data/quran/duas.tsv'];
self.addEventListener('install', e => { e.waitUntil(caches.open(CACHE).then(c => c.addAll(SHELL))); self.skipWaiting(); });
self.addEventListener('activate', e => { e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k))))); self.clients.claim(); });
self.addEventListener('fetch', e => {
  const url = new URL(e.request.url);
  if (e.request.method !== 'GET' || url.origin !== location.origin) return;
  const fresh = url.pathname.includes('/times/') || SHELL.some(s => url.pathname.endsWith('/' + s.replace('./', '')));
  if (fresh) {
    e.respondWith(fetch(e.request).then(r => { const c = r.clone(); caches.open(CACHE).then(x => x.put(e.request, c)); return r; }).catch(() => caches.match(e.request)));
  } else {
    e.respondWith(caches.match(e.request).then(m => m || fetch(e.request).then(r => { const c = r.clone(); caches.open(CACHE).then(x => x.put(e.request, c)); return r; })));
  }
});
