## Overview

This page documents the design for Malasakit's user interface, which was driven by the following considerations:
1. Users who may not be technically proficient.
   As much as possible, actions should rely on some form of simple touching, clicking, or dragging.
   Asking for inputs through a keypad should be avoided.
2. Limited network connectivity.
   As few stylesheets and scripts should be requested as possible, and the files should be as small as possible.
   Furthermore, the simple inputs required by (1) meant there were fewer benefits to using a full-blown frontend framework with components Malasakit does not need.
   Thus, Malasakit uses only custom-build styling.
   In fact, everything fits in one stylesheet, `main.min.css`.

Malasakit uses [LESS](http://lesscss.org/), a CSS preprocessor with useful abstractions.
A `main.less` file imports directives from other `.less` files, and is compiled into `main.min.css`, which should be minified in production.

## Page Structure

Every template is derived from `base.html` using [template inheritance](https://docs.djangoproject.com/en/dev/ref/templates/language/#id1).
This base template does the following:
- Link to static files: jQuery, `client.js`, `sw-bootstrap.js` (imports a service worker script `sw.js`), and `main.min.css`.
- Add a navigation bar to the top of the page with a list of languages to select from (uses hyperlinks to navigate between languages).
- Add a heading.
- Add a footnote with brief acknowledgements.

Each of the visible components is wrapped in a `div.container` element, which centers the content and constrains it to a maximum width of 960 pixels.

## Pages

### Landing

This page is minimal, so that the user can acquaint themselves with the system and change languages, if need be.
Ideally, the landing page should fit all on one page to avoid users having to scroll down to find the "Begin" navigation button.

### Quantitative Questions

* Quantitative questions are displayed one at a time so that users do not get overwhelmed by multiple questions at once, and so that they can focus on the question at hand. This observation is validated by observations in the field, which indicate that such may be necessary.

* By default, quantitative questions are represented as a range slider, with left and right anchor text on either side to denote the scale. This is more intuitive than direct numerical input.

* The user's numerical response is also displayed, for two reasons. First, it clears up ambiguity with regard to the user's exact answer. Second, it makes the Peer Responses page more understandable by illustrating the user's reply is numerical in nature.

* The `Skip` and `Submit` buttons are colored red and blue, respectively, so that the user does not mistake one for the other.

### Rate Comments by Other Users

* Other users' suggestions are displayed in clusters, such that the proximity of two comments is proportional to the similarity of their posters' answers to the quantitative questions. This is achieved using principle component analysis.

* Researchers can tag comments, so that users know the topic of the comment he or she decides to rate.

* Users must rate at least two comments before continuing, so that we receive enough data to be useful for analysis.

* Users are able to drag comments around the screen, in order to reveal comment tags that may be obstructed from view.

* When a user selects a comment to rate, the rating window appears as a pop-up. This is so that the user understands rating a comment is just a sub-section of the section.

### Qualitative Questions

* The qualitative questions are displayed on the same page since there should be very few. This makes it more explicit the number of questions on the page, which may help reduce survey fatigue.

### Personal Information

* This page appears at the end of the survey, so that it does not affect the user's responses through stereotype threat. There is numerous research to back up the importance of this decision, including research on the topic of standardized tests such as the SAT.

* The user is queried for their city name in addition to their barangay name, since two barangays may have the same name. By asking for both, we aim to guarantee uniqueness for each barangay.

* We use autocomplete in each text field to help eliminate errors due to typos.

### Peer Responses

* The peer responses page has to communicate a lot of information, including all the quantitative question prompts, the user's reply, and the average reply from other users. To make the page less overwhelming, we use a lot of whitespace and we display numerical data in large, easy-to-read bubbles.

### Thank You

* This page is short and simple. It takes very little time and expresses gratitude to the user for contributing to our data.
