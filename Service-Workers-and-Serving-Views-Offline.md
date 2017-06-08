# Introduction
Malasakit uses the Service Worker API to continue serving content to a client in areas with unreliable or no Internet connectivity. This document provides a brief introduction to service workers and the programming conventions surrounding them, lays down protocol for using the app field testers and developers, and lists additional resources and documentations for using service workers.

# Overview of Functionality
The Service Worker API is a relatively new standard, currently in development to replace the deprecated AppCache, another standard for handling offline Web behavior. As such, it is not yet supported by all desktop and mobile browsers. **We highly recommend fieldtesters only use Malasakit on devices running new versions of Google Chrome*.*