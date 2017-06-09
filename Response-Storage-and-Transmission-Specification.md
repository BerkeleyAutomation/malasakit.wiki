## Rationale

One of the advantages of Malasakit over, for instance, a standard Google Form is that Malasakit is adapted for gathering feedback from the residents of developing areas, where internet access may be intermittent or nonexistent.
Therefore, in this document, we propose a scheme for storing user responses locally (that is, client-side) and pushing data to a server when network connectivity is available.

## Response Definition

A complete response by one respondent is a JSON object that has the following form:

```js
{
    "question-ratings": [
        {
            "qid": ...,
            "score": ...
        },
        ...
    ],
    "comments": [
        {
            "qid": ...,
            "score": ...
        },
        ...
    ],
    "comment-ratings": [
        {
            "cid": ...,
            "msg": ...
        },
        ...
    ],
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
* The `language` attribute of the object bound to the `respondent-data` attribute is mandatory. 
  The `language` is determined by the language last used by the respondent.
  This also determines what language we believe the comments are written in.
* Because `language` is required, it is implied that `respondent-data` is also required.
* The `qid` fields for objects in the lists bound to the `question-ratings` and `comments` attributes correspond to the `id` fields of the `QuantitativeQuestion` and `QualitativeQuestion` models, respectively.
* The `qid`, `score`, `cid`, and `msg` fields are required for any user feedback objects (that is, members of the `question-ratings`, `comments`, and `comment-ratings` lists).

## Response Storage

All response data is stored using the [`localStorage` API](https://developer.mozilla.org/en-US/docs/Web/API/Window/localStorage), which, while basic, is widely supported by browsers and easy to use.
`localStorage` is essentially a persistent object that stores key-value pairs (analogous to Python's dictionary), where the keys and values are of JavaScript's `string` type.
Most browser implementations limit `localStorage` to the neighborhood of 5 MB to 10 MB, which is adequate for storing small amounts of plain text.

When the respondent starts the survey (which we define as clicking the "Begin" button on the landing page), the client should generate an identifier `id-<timestamp>`, where `<timestamp>` is the time in milliseconds since the UNIX epoch (that is, an integer).
We can assume this identifier is unique on a particular device because only one respondent can use the device at a time.
Therefore, a new respondent should never be able to overwrite the responses of a previous user (see below).
This identifier is not related to the `id` field of the `Respondent` model (this is merely a client-side bookkeeping mechanism).

Since we assume only one respondent is using a device at a time, we store a key `current` that maps to the identifier of the current respondent.
We also map the current user's identifier to the string representation of an empty response object (see above for that object's structure).
As the user completes the survey, we unserialize the response object of the current user, edit that object, reserialize the response (that is, get the object's string representation with JSON), and remap the current user's identifier to the serialized object.

## Response Transmission

On every page, the client will attempt to push any responses by inactive respondents to the server at the endpoint `/pcari/save-response` using an AJAX POST request. An inactive respondent is one whose identifier is not the `current` identifier. The client only deletes the inactive respondent's response from `localStorage` if the request completes successfully. When the client is offline (which we can detect by using a timeout on the POST request), the inactive respondent's data is kept. This way, we can accumulate the responses of multiple users offline.

There are three ways in which a user's session is invalidated (that is, their identifier no longer becomes the value mapped to by `current`): 
1. The user completes the survey. In this case, the `current` key-value pair is removed from `localStorage`, which allows the client to push the last user's responses as soon as the application is online (retrieving a nonexistent key from `localStorage` returns `null`, which will not be equal to any ID).
2. The user clicks the "Begin" button. This covers the case where a respondent does not complete the survey. The next respondent forces the previous respondent to be marked as "inactive".
3. The date and time at which the user began their session is more than a day old (this time delta can be computed from the ID timestamp). This also covers the case of (2), but does not require a new `current` respondent (this is particularly helpful for field staff).