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

The contents of the top-level components ([`nav`, `header`, `main`, `footer`](https://developer.mozilla.org/en-US/docs/Web/HTML/Element)) is wrapped in a `div.container` element, which centers the content and constrains it to a maximum width of 960 pixels.

<div style="page-break-after: always;"></div>

## Pages

### Landing

![Landing page](assets/img/walkthrough/landing.png)

This page is minimal, so that the user can acquaint themselves with the system and change languages, if need be.
Ideally, the landing page should fit all on one page to avoid users having to scroll down to find the "Begin" navigation button.

<div style="page-break-after: always;"></div>

### Quantitative Questions

![Quantitative questions page](assets/img/walkthrough/quantitative-questions.png)

Quantitative questions are displayed one at a time to avoid overwhelming users and allow them to focus on the question at hand.
This observation is validated by observations in the field.

By default, quantitative questions are represented as a range (slider), with left and right labels on either side to add context and provide a scale.
This is more intuitive than direct numerical input.
The user's numerical response is also displayed, for two reasons.
1. First, it clears up ambiguity with regard to the user's exact answer.
2. Second, it makes the ["Peer Responses"](#peer-responses) page more understandable by illustrating the user's reply is numerical in nature.

The "Skip" and "Submit" buttons are colored red and blue, respectively, to distinguish them to a user at a glance.

![Quantitative questions page, previously skipped question](assets/img/walkthrough/quantitative-questions-skipped.png)

Users can always return to previous questions, where the slider with either be set to their previous response or reminded that they chose to skip a question.

<div style="page-break-after: always;"></div>

### Rate Comments by Other Users

![Comment rating page (bloom)](assets/img/walkthrough/rate-comments-bloom.png)

Other users' suggestions are displayed in clusters by the similarity of the comment authors' quantitative question responses.
This is achieved using principle component analysis, then projecting the authors' responses onto the first two principal components.

Researchers can tag comments, so that users have context for the comments before choosing what to rate.
Comments with no tags display a placeholder `(?)`.

Users must rate at least two comments before continuing to encourage data collection and expose users to other suggestions.
(Skipped comments count towards this two comment requirement, as users cannot be forced to provide a definite rating.)
The "Next" button is disabled and colored gray while fewer than two comments have been rated.
Users are free to rate up to all eight comments displayed.

The bloom icons and tags are rendered with [`d3`'s force simulation](https://github.com/d3/d3-force) (with repulsive forces) so that overlapping icons naturally push away from one another (the exactness of the PCA projection is not a major concern).
Users also are able to drag comments around the screen, in order to reveal comment tags that may be obstructed from view (when the force simulation fails to adequately separate comments).

![Comment rating page (model)](assets/img/walkthrough/rate-comments-modal.png)

When a user selects a comment to rate, the rating window appears as a modal so the user understands rating a comment is just a sub-section of current page.

<div style="page-break-after: always;"></div>

### Qualitative Questions

![Qualitative questions page](assets/img/walkthrough/qualitative-questions.png)

The qualitative questions are displayed on the same page since there should be very few of them (to reduce survey fatigue).

<div style="page-break-after: always;"></div>

### Personal Information

![Personal information page](assets/img/walkthrough/personal-information.png)

This page appears at the end of the survey to minimize possible effects of stereotype threat on the users' other responses.

Userse are queried for their province, city or municipality, and barangay.
Each of these fields implement autocomplete functionality, but users are free to ignore suggestions (in the event districts change or our location data have mistakes in them).
Collecting multiple fields not only narrows down how many suggestions the autocomplete makes, but also helps guarantee uniqueness (among the tens of thousands of barangays, many share the same name).

![Confirm submission modal](assets/img/walkthrough/submission-confirmation.png)

Because this is the last page in the survey, the "Next" button prompts the user to confirm their responses.
Once this confirmation is obtained, previous responses cannot be edited (both for technical reasons and for minimizing social influence bias).
As with the quantitative questions, the "Yes" and "No" buttons are colored blue and red, respectively, for immediate visual distinction.

<div style="page-break-after: always;"></div>

### Peer Responses

![Peer responses page](assets/img/walkthrough/peer-responses.png)

The peer responses page has to communicate a lot of information, including all the quantitative question prompts (as a reminder of what each question was about), the user's ratings, and the average ratings from other users.
To make the page less overwhelming, distinct boxes and extensive whitespace separate the questions, and numerical data are displayed in large, easy-to-read bubbles.
This page is shown after the user has submitted their responses (that is, cannot edit previous responses anymore) to minimize the effects of [social influence bias](http://goldberg.berkeley.edu/pubs/sanjay-recsys-v10.pdf).

<div style="page-break-after: always;"></div>

### Thank You

![End-of-survey page](assets/img/walkthrough/end.png)

This page simply thanks the user for participating.
The social media hooks and links to disaster preparedness resources were removed to reduce confusion regarding navigation.
