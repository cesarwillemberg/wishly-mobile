/* Runs on the old GitHub Pages address. It clears what the old Flutter Web app left in the
   browser, then sends the visit to the new site, keeping the route. */
(function (root) {
  var SITE = 'https://wishly-web-sigma.vercel.app';
  var BASE = '/wishly-mobile/';
  var WISHLY_CACHE = /^(wishly|flutter)/i;

  // Old routes were hash routes (#/l/abc, #/c/abc, #/list/id, #/compartilhar?url=...). The new
  // site turns those hashes into real paths. The old PWA share target sent ?url=&text=&title=.
  function wishlyTarget(href) {
    var url = new URL(href);
    var hash = url.hash || '';
    if (hash.slice(0, 2) === '#/') return SITE + '/' + hash;
    var shared = new URLSearchParams();
    ['url', 'text', 'title'].forEach(function (key) {
      var value = url.searchParams.get(key);
      if (value) shared.set(key, value);
    });
    if (shared.has('url') || shared.has('text')) return SITE + '/compartilhar?' + shared.toString();
    return SITE + '/';
  }

  // github.io is shared by every project of the account, so only Wishly's own worker and
  // caches are removed.
  function cleanup() {
    var tasks = [];
    if (root.navigator && navigator.serviceWorker && navigator.serviceWorker.getRegistrations) {
      tasks.push(
        navigator.serviceWorker.getRegistrations().then(function (registrations) {
          return Promise.all(
            registrations
              .filter(function (registration) {
                return new URL(registration.scope).pathname.indexOf(BASE) === 0;
              })
              .map(function (registration) {
                return registration.unregister();
              }),
          );
        }),
      );
    }
    if (root.caches && caches.keys) {
      tasks.push(
        caches.keys().then(function (keys) {
          return Promise.all(
            keys
              .filter(function (key) {
                return WISHLY_CACHE.test(key);
              })
              .map(function (key) {
                return caches.delete(key);
              }),
          );
        }),
      );
    }
    return Promise.all(tasks).catch(function () {});
  }

  function go() {
    var target = wishlyTarget(location.href);
    var link = document.getElementById('go');
    if (link) link.href = target;
    var left = false;
    function leave() {
      if (left) return;
      left = true;
      location.replace(target);
    }
    // Never wait on the cleanup for long: the new site matters more.
    setTimeout(leave, 1500);
    cleanup().then(leave, leave);
  }

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = { wishlyTarget: wishlyTarget, SITE: SITE };
  } else {
    go();
  }
})(typeof window !== 'undefined' ? window : globalThis);
