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