One major feature Django provides out of the box is the admin site, which is automatically generated from [model definitions](https://github.com/BerkeleyAutomation/malasakit-v1/wiki/Models) to allow website maintainers to easily oversee the application.
Malasakit extends the default admin site to provide a number of enhancements.

## Moderating Comments

The home page of the admin site is shown below.

![Admin site home](assets/img/admin/home.png)

Some useful auxillary pages are linked on the right side of the blue navigation bar at the top.
There are two modules under the "Site Administration" heading.
The first is for managing users and permissions through the authentication system (`django.contrib.auth`), which can be used to create new user accounts, for instance.
The second is for managing PCARI-specific data.

<div style="page-break-after: always;"></div>

Clicking on the "Comments" link takes you to the following page.

![Admin comments page](assets/img/admin/comments.png)

Generally, model administration pages feature a paginated table of instance data, like the table shown above for the `Comment` model.
Each column in the table is either a field or a dynamically calculated property (for instance, "mean score").
Every row is an instance that has a hyperlink to a page for editing that instance.
The rows can be sorted on certain columns (for instance, by "timestamp") or filtered using either the search bar or the menu on the right-hand side of the page.
Note that not all fields may be shown in a table due to space constraints.

On the left end of the table are checkboxes for selecting instances.
This enables one to execute bulk operations on selected instances using [actions](https://docs.djangoproject.com/en/dev/ref/contrib/admin/actions/).
This pairs nicely with the filtering capabilities of the admin panel.
For instance, here, one can filter for flagged comments, select all rows that pass the filter, and delete the selected instances to remove unconstructive comments.
An action that was successfully executed typically displays a message, as shown by the green bar above.

## Exporting Data

Currently, Malasakit supports exporting a model's table as either CSV (comma-separated values) or Excel spreadsheet through admin actions, as explained above.
For portability, only concrete fields are exported.
That is, reference fields such as foreign keys or one-to-one relationships are replaced with the related instance's primary key.

## Changing the Bloom Icon

The icon displayed when respondents can review the ideas of others is configurable from the "Configuration" page, which is reachable through the navigation bar links.

![Admin site configuration page](assets/img/admin/config.png)

Any image file with a maximum size of 24 by 24 pixels may be chosen.
When the bloom icon is changed, a `bloom-icon.json` static file is created or updated (for instance, `/pcari/static/data/bloom-icon.json`).
**This means that the static root needs to be writeable by the process running Malasakit.**
By default, the bloom icon is a speech bubble depicted by the [`comment` icon of Font Awesome](http://fontawesome.io/icon/comment/).

<div style="page-break-after: always;"></div>

## Viewing Quantitative Responses

On the "Statistics" page, which is reachable through the navigation bar links, you can compare the distribution of responses for multiple quantitative questions.
The histogram is drawn with [`Chart.js`](http://www.chartjs.org/).

![Admin site quantitative responses histogram](assets/img/admin/quantitative-responses.png)

In the example shown above, we can already see an interesting distribution for question 8,

> How many weeks has it been since you participated in a disaster drill?

A significant number of respondents either skipped the question entirely (since they may have never participated in a disaster drill, so the question may not apply to them), or chose the maximum response of "9".

## Adding Users
