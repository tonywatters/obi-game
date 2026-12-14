// Obi's offline cache. deploy.sh replaces VERSION on every deploy, so players get each new build.
const VERSION = 'obi-deb62970ac';
const FILES = [
  './',
  'index.html',
  'manifest.webmanifest',
  'fonts/fredoka-latin.woff2',
  'fonts/fredoka-latin-ext.woff2',
  'icons/icon-192.png',
  'icons/icon-512.png',
  'icons/icon-maskable-192.png',
  'icons/icon-maskable-512.png',
  'icons/apple-touch-icon-180.png',
  'icons/favicon-48.png',
  'privacy.html',
  'support.html'
];

self.addEventListener('install', e => {
  // fetch fresh copies (skip the browser's HTTP cache) so a new version never caches old files
  e.waitUntil(caches.open(VERSION)
    .then(c => c.addAll(FILES.map(f => new Request(f, {cache: 'reload'}))))
    .then(() => self.skipWaiting()));
});

self.addEventListener('activate', e => {
  e.waitUntil(caches.keys()
    .then(keys => Promise.all(keys.filter(k => k !== VERSION).map(k => caches.delete(k))))
    .then(() => self.clients.claim()));
});

// Cache first: the game opens instantly and works with no signal.
// A new deploy changes this file, the browser installs the new version in the background,
// and the next launch uses it.
self.addEventListener('fetch', e => {
  const r = e.request;
  if (r.method !== 'GET' || new URL(r.url).origin !== location.origin) return;
  e.respondWith(caches.match(r, {ignoreSearch: true}).then(hit => hit || fetch(r).catch(() =>
    r.mode === 'navigate' ? caches.match('index.html') : Response.error())));
});
