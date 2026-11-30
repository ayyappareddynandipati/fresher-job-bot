// Offline support: the page opens instantly and works without internet, showing the last data it loaded.
const CACHE = 'fjr-v29';
const SHELL = ['./', './index.html', './manifest.webmanifest', './icon-192.png', './icon-512.png'];
self.addEventListener('install', (e) => {
  e.waitUntil(caches.open(CACHE).then((c) => c.addAll(SHELL)).then(() => self.skipWaiting()));
});
self.addEventListener('activate', (e) => {
  e.waitUntil(caches.keys().then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', (e) => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  // Data and the page itself: network first (fresh), cached copy when offline. Data stays encrypted in the cache.
  const fresh = /(?:data|app|docs)(\.enc)?\.json$/.test(url.pathname) || req.mode === 'navigate';
  if (fresh) {
    const key = url.origin + url.pathname; // ignore the ?t= cache-buster
    e.respondWith(
      // Always ask GitHub for the newest copy (skip the browser's 10-minute cache).
      fetch(req, { cache: 'no-cache' })
        .then((res) => {
          if (res.ok) {
            const copy = res.clone(); // copy now, before the page reads the body
            caches.open(CACHE).then((c) => c.put(key, copy));
          }
          return res;
        })
        .catch(() => caches.match(key).then((r) => r || (req.mode === 'navigate' ? caches.match('./index.html') : Response.error()))),
    );
    return;
  }
  // Fonts, icons: cache first.
  if (/fonts\.(googleapis|gstatic)\.com$/.test(url.hostname) || url.origin === location.origin) {
    e.respondWith(caches.match(req).then((r) => r || fetch(req).then((res) => { if (res.ok) { const copy = res.clone(); caches.open(CACHE).then((c) => c.put(req, copy)); } return res; })));
  }
});
