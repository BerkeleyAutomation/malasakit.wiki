One major feature Django provides out of the box is the admin site, which is automatically generated from [model definitions](https://github.com/BerkeleyAutomation/malasakit-v1/wiki/Models) to allow website maintainers to easily oversee the application.
Malasakit extends the default admin site to provide a number of enhancements.

## Moderating Comments

The home page of the admin site is shown below.

![Admin site home](assets/img/admin-home.png)

Some useful auxillary pages are linked on the right side of the blue navigation bar at the top.
There are two modules under the "Site Administration" heading.
The first is for managing users and permissions through the authentication system (`django.contrib.auth`), which can be used to create new user accounts, for instance.
The second is for managing PCARI-specific data.
Clicking on the "Comments" link takes you to the following page.

![Admin comments page](assets/img/admin-comments-page.png)

In the center of the page is a paginated table of comment data.
Each column in the table is either a field or a dynamically calculated property (for instance, "mean score").
Every row is a comment instance that has a hyperlink to a page for editing that instance.
The rows can be sorted on certain columns (for instance, by "timestamp") or filtered using either the search bar or the menu on the right-hand side of the page.
Note that not all fields may be shown in the table.

On the left end of the table are checkboxes for selecting comment instances.
This enables one to execute bulk operations on selected instances using [actions](https://docs.djangoproject.com/en/dev/ref/contrib/admin/actions/).
This pairs nicely with the filtering capabilities of the admin panel.
For instance, one can filter for flagged comments, select all rows that pass the filter, and delete the selected instances to remove unconstructive comments.
An action that was successfully executed typically displays a message, as shown by the green bar above.

## Exporting Data

## Viewing Quantitative Responses

On the "Statistics" page, you can compare the distribution of responses for different quantitative questions.

![Admin site quantitative responses histogram](assets/img/quantitative-responses.png)
