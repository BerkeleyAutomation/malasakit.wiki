## Overview

One of the advantages of Malasakit over, for instance, a standard Google Form is that Malasakit is adapted for gathering feedback from the residents of developing areas, where internet access may be intermittent or nonexistent.
This document proposes a scheme for storing user responses and data from the server locally, and pushing or pulling data from a server when network connectivity is available.

## Resources

Data is stored locally using the [`localStorage` API](https://developer.mozilla.org/en-US/docs/Web/API/Window/localStorage).
`localStorage` is essentially an object created on a per-origin basis that implements a persistent associative array of strings.
Browser support for `localStorage` is [fairly widespread](https://en.wikipedia.org/wiki/Web_storage), but, at this time, the limit upperbound can vary from one megabyte to five.
As an example, after visiting `https://opinion.berkeley.edu/page-a/`, which maps `"hello"` to `"world"` in `localStorage`, closing the browser, reopening the browser, and navigating to `https://opinion.berkeley.edu/page-b/`, the mapping from `"hello"` to `"world"` will exist.

Any data stored locally is a resource, defined by a `Resource` class in `client.js`.
Resources have the following attributes:
- `name`: A unique string identifier for a resource.
  A resource is stored in `localStorage` by mapping the resource's `name` to the object represented as a JSON string.
- `timestamp`: When this resource was last created or updated.
  This attribute is an integer of the number of milliseconds since the [UNIX epoch (January 1st, 1970, 00:00:00 UTC)](https://en.wikipedia.org/wiki/Unix_time).
- `lifetime`: An integer identifying how long this resource should last before it ["expires"](#expiration-behavior).
- `endpoint`: A URL path, such as `/api/fetch/something/`, where the resource pulls from or pushes to.
- `timeout`: The maximum amount of time (in milliseconds) a request can last.
  When the timeout is reached, the connection is considered too poor to continue attempting to communicate with the server.
- `data`: The desired data to store.

What the `Resource` API essentially does is wrap some metadata around `data` and wrap serialization and unserialization around the `localStorage.getItem` and `localStorage.setItem` methods.
Note that resources are not limited to these attributes--resources can define custom attributes as needed.

### Expiration Behavior
