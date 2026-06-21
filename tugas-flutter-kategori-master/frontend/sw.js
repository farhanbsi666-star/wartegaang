const CACHE_NAME = 'kasir-warteg-v5';
const urlsToCache = [
  './index.html',
  './kasir.html',
  './admin.html',
  './css/style.css',
  './js/api.js',
  './js/auth.js',
  './js/kasir.js',
  './js/admin.js',
  './manifest.json'
];

self.addEventListener('install', event => {
  // Force the new service worker to become active immediately
  self.skipWaiting();
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then(cache => {
        console.log('Opened cache v5');
        return cache.addAll(urlsToCache);
      })
  );
});

self.addEventListener('activate', event => {
  // Claim any clients immediately so they use this SW
  event.waitUntil(self.clients.claim());
  const cacheWhitelist = [CACHE_NAME];
  event.waitUntil(
    caches.keys().then(cacheNames => {
      return Promise.all(
        cacheNames.map(cacheName => {
          if (cacheWhitelist.indexOf(cacheName) === -1) {
            return caches.delete(cacheName);
          }
        })
      );
    })
  );
});

// Network First strategy
self.addEventListener('fetch', event => {
  event.respondWith(
    fetch(event.request).catch(() => {
      return caches.match(event.request);
    })
  );
});
