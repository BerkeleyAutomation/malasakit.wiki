## Overview
To allow Malasakit to run offline, the site backend has been designed to serve essentially static pages, with most of the data storage and rendering logic delegated to the client.
This design allows [service workers](https://developers.google.com/web/fundamentals/getting-started/primers/service-workers) to cache pages and static files, which are then served when the client is offline.

At the time of this writing, service workers are a relatively new technology intended replace the [deprecated `AppCache` standard](https://html.spec.whatwg.org/multipage/offline.html#offline), so [not all browsers may support this feature](https://developer.mozilla.org/en-US/docs/Web/API/Service_Worker_API#Browser_compatibility).
**For offline field tests, Google Chrome for Android platforms is generally recommended.**

When a device first connects to Malasakit, a service worker script is installed and caches a predetermined list of pages and files.
The script then monitors outgoing `GET` requests, and serves the requested files from the cache when network connectivity is not available.
The purpose of a service worker is to execute JavaScript independent of any page, so the script will run in the background even when the Malasakit site is closed.
Whenever connectivity is available, the cache should be refreshed with the latest set of pages and files.

To determine whether a service worker was successfully installed on a device, disable the device's network connection, then reload the site.
The desired page should appear even without a connection.

## Developing with Service Workers
Service workers can be finicky to test and debug.
Because they are only registered once and run in the background, they must be manually unregistered and reloaded every time a change is made.
This can be done by navigating to `chrome://serviceworker-internals`, where a service worker can be unregistered by clicking "Unregister".
Additionally, clicking "Inspect" will bring up a debug console for the service worker.

![Service worker internals interface](assets/img/service-worker-internals-interface.png)

### JavaScript Promises
The service worker API is implemented on top of the promises API.
In short, a `Promise` represents a delayed computation.
Each `Promise` can be passed callbacks that will be called upon its resolution.

For more information, see the [promises API specification](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Promise),

### Service Worker Registration
A Service Worker must be called from other JavaScript running in a page.

### Service Worker Installation
The Service Worker script should have an event listener bound to the `install` event.
Upon firing, the passed-in callback should open the cache (in a promise), then add all desired resources to the cache.
Each resource is identified in the cache by the URL that was called in order to request it.

### Service Worker Fetching
The script should have an additional event bound to the `fetch` event.
With a proper Service Worker installation, this event will fire whenever a request is made on a page in the domain.

In this app, we are using the [network first, then cache](https://developers.google.com/web/fundamentals/instant-and-offline/offline-cookbook/#network-falling-back-to-cache) design. This means that the when a page makes a request, the Service Worker will first attempt to pull the most updated resources from the server, and if it fails (due to a bad Internet connection), it will then serve it up from the cache. A drawback is that a spotty Internet connection may mean the request to the server takes several seconds to time out before falling back to the cache. Implementation details are covered in the link above.

### Service Worker Script Location and URL Resolution
For security reasons, a Service Worker cannot request any resources outside of its own scope, as defined by its URL. For example, if the script's URL is `/pcari/sw.js`, it can only request other resources that also are "in `/pcari/`", such as `/pcari/resource1.html` or `/pcari/static/resource2.html`.

For more information, please see [Google's introduction to service workers](https://developers.google.com/web/fundamentals/getting-started/primers/service-workers) and the [Service Worker API spec on MDN](https://developer.mozilla.org/en-US/docs/Web/API/Service_Worker_API)
