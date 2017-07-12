## Overview

One of the advantages of Malasakit over, for instance, a standard Google Form is that Malasakit is adapted for gathering feedback from the residents of developing areas, where internet access may be intermittent or nonexistent.
This document proposes a scheme for storing user responses and data from the server locally, and pushing or pulling data from a server when network connectivity is available.

## Resources

Data is stored locally using the [`localStorage` API](https://developer.mozilla.org/en-US/docs/Web/API/Window/localStorage).
`localStorage` is essentially an object created on a per-origin basis that implements a persistent associative array of strings (analogous to a Python dictionary).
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

What the `Resource` API essentially does is wrap some metadata around `data` and wrap JSON serialization and unserialization around the `localStorage.getItem` and `localStorage.setItem` methods.
Note that resources are not limited to these attributes--resources can define custom attributes as needed.

<div style="page-break-after: always;"></div>

### Response Storage

Responses by users are stored just like any other resource.
The `data` object for a response resource has the following structure:

```js
{
  "question-ratings": {
    <qid>: <score>,
    ...
  },
  "comments": {
    <qid>: <message>,
    ...
  },
  "comment-ratings": {
    <cid>: <score>,
    ...
  },
  "respondent-data": {
    "age": ...,
    "gender": ...,
    "location": ...,
    "language": ...,
    "submitted-personal-data": ...,
    "completed-survey": ...
  }
}
```

Some notes:
* The `language` attribute of the `respondent-data` object is mandatory (this field is automatically deduced from the `lang` attribute of the `html` tag of the last page visited).
* The `language` determines what language we believe the comments are written in.
* Because `language` is required, this implies `respondent-data` is also required.
* The `<qid>` keys of the `question-ratings` and `comments` objects correspond to the `id` fields of the `QuantitativeQuestion` and `QualitativeQuestion` models, respectively.

The name of a response starts with the prefix `response-`, followed by a UNIX timestamp (milliseconds since the epoch) of when the response was started.
For instance, `response-1499807909576`.
Assuming one client cannot start two responses simulatenously, this scheme guarantees uniqueness.

The `current` resource uses its `data` attribute to track the name of the response currently in use, or `null` if no response is currently being recorded.
Once the user clicks the "Begin" button on the landing page, a new response resource is created, and pointed to by `current`.
All responses that are not `current` are capable of being pushed to the server.
If connectivity is available and the response is successfully pushed, the response resource is deleted from local storage.
Otherwise, the client holds onto the non-`current` responses.

### Expiration Behavior

Expired non-response resources (that have names not starting with the `response-` prefix) that also have a defined endpoint will attempt to retrieve JSON from that endpoint and write the data to their `data` attributes.
Fetching data successfully will also update the `timestamp`.

`current` is a special case.
On expiration, `data` is set to `null`, freeing up a stale response to be pushed to the server, even if the response was never completed.
