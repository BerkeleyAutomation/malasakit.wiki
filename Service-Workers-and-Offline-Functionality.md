# Introduction
Malasakit uses the Service Worker API to continue serving content to a client in areas with unreliable or no Internet connectivity. This document provides a brief introduction to service workers and the programming conventions surrounding them, lays down protocol for using the app field testers and developers, and lists additional resources and documentations for using service workers.

# Overview of Functionality
The [Service Worker API](https://developer.mozilla.org/en-US/docs/Web/API/Service_Worker_API) is a relatively new standard, currently in development to replace the deprecated AppCache, another standard for handling offline Web behavior. As such, it is [not yet supported by all desktop and mobile browsers](https://developer.mozilla.org/en-US/docs/Web/API/Service_Worker_API#Browser_compatibility). **We highly recommend fieldtesters only use Malasakit on devices running new versions of Google Chrome.**

When a Malasakit user first connects to a landing page, a service worker script will be installed on their device. It will then cache all required views, scripts, and other assets from the server. This script is page-independent and will run in the background even when the Malasakit tab is closed. If Internet access is lost, the script will serve the static resources cached earlier, including the script that [[caches user responses in local storage | Response-Storage-and-Transmission-Specification ]]. This will allow the app to continue collecting responses as normal.

# For Fieldtesters
Fieldtesters operating in areas with little to no Internet connectivity should do the following:
1. Download Google Chrome onto the field test device
2. In an area with Internet connectivity, connect to Malasakit on the field test device.
3. To test if service worker installation succeeded, disable the device's Internet connection. Then, reload the webpage.
4. If the service worker was properly installed, the landing page should reappear despite the lack of connection. 

# For Developers
Service workers can be finicky to test and debug. Because they are only registered once and run in the background, they must be manually unregistered and reloaded every time a change is made. This can be done by navigating to `chrome://serviceworker-internals`, where a service worker can be unregistered by clicking "Unregister". Additionally, clicking "Inspect" will bring up a debug console for the service worker.

![Service Worker window](http://i.imgur.com/QYa6PfI.png)

For more information, please see [Google's introduction to service workers](https://developers.google.com/web/fundamentals/getting-started/primers/service-workers) and the [Service Worker API spec on MDN](https://developer.mozilla.org/en-US/docs/Web/API/Service_Worker_API)