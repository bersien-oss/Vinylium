// iNyl – Offline-Speicher für die App selbst (nicht für Daten, die liegen in IndexedDB)
const CACHE = 'inyl-v512';
const SHELL = ['./', './index.html', './manifest.webmanifest', './vendor/zxing.min.js',
  './i18n.js', './icons/icon-180.png', './icons/icon-192.png', './icons/icon-512.png', './icons/favicon-64.png',
  './icons/heal-2.png', './icons/heal-1.png', './icons/heal-0.png', './vendor/fonts/vt323-latin.woff2', './vendor/fonts/vt323-latin-ext.woff2', './looks/sub-shell.svg', './looks/earth-day.jpg', './looks/timeless-works.svg', './looks/metron-deck.svg', './looks/dots-shell.svg', './looks/dots-deck.svg', './looks/pop-shell.svg', './looks/pop-deck.svg', './looks/bros-shell.svg', './looks/bros-deck.svg', './looks/croco-shell.jpg', './looks/croco-deck.jpg', './looks/surreal-deck.svg', './looks/surreal-ledge.svg', './looks/surreal-tree.svg', './looks/surreal-drip.svg', './looks/surreal-droop.svg', './looks/surreal-drape.svg', './looks/surreal-horse.svg', './looks/rail-deck.svg', './looks/pearl-mat.webp', './looks/ivory-deck.svg', './looks/ivory-shell.svg', './looks/astro-shell.jpg', './looks/ref-shell.jpg', './looks/berlin-shell.jpg', './looks/berlin-deck.jpg', './looks/berlin-land.jpg', './looks/calc-deck.jpg', './looks/slot-shell.svg', './looks/slot-deck.svg', './looks/juke-shell.jpg', './looks/juke-deck.jpg', './looks/juke-land.jpg', './looks/juke-tubes.svg', './looks/calc-bar.png', './looks/fire-shell.svg', './looks/fire-deck.svg', './looks/rock-shell.webp', './looks/rock-deck.webp', './looks/rock-strip.webp', './looks/rock-flash.webp', './looks/rock-mat.webp', './looks/calc-shell.jpg', './looks/zebra-deck.jpg', './looks/zebra-shell.jpg', './looks/leopard-shell.jpg', './looks/leopard-deck.jpg', './looks/cow-mat.webp', './looks/piano-deck.svg', './looks/piano-shell.svg', './looks/neon-sun.svg', './looks/neon-floor.svg', './looks/neon-stars.svg', './looks/steam-deck.svg', './looks/steam-shell.svg', './looks/steam-loco.svg', './looks/steam-gauge.svg'];

self.addEventListener('install', e => {
  // cache:'reload' umgeht den Browser-Cache, damit wirklich die neue Version gespeichert wird
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(SHELL.map(u => new Request(u, { cache: 'reload' })))).then(() => self.skipWaiting()));
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k))))
    .then(() => self.clients.claim()));
});
self.addEventListener('fetch', e => {
  const url = new URL(e.request.url);
  if (e.request.method !== 'GET' || url.origin !== location.origin) return; // APIs immer live
  // Netz zuerst und am Browser-Cache vorbei nachfragen (GitHub Pages erlaubt sonst 10 Minuten alte Dateien)
  e.respondWith(fetch(url.href, { cache: 'no-cache', credentials: 'same-origin' }).then(r => {
    if (r.ok) { const copy = r.clone(); caches.open(CACHE).then(c => c.put(e.request, copy)); }
    return r;
  }).catch(() => caches.match(e.request, { ignoreSearch: true }).then(r => r || caches.match('./index.html'))));
});
// Mitteilung „Frischgepresste Vinyls“ antippen: iNyl öffnen bzw. nach vorn holen
self.addEventListener('notificationclick', e => {
  e.notification.close();
  e.waitUntil(self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then(cs => {
    for (const c of cs) if ('focus' in c) return c.focus();
    return self.clients.openWindow('./');
  }));
});
