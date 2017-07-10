One major feature Django provides out of the box is the admin site, which is automatically generated from [model definitions](https://github.com/BerkeleyAutomation/malasakit-v1/wiki/Models) to allow website maintainers to easily oversee the application.
Malasakit extends the default admin site to provide a number of enhancements.

## Moderating Comments

The home page of the admin site is shown below.

![Admin site home](assets/img/admin-home.png)

Some useful auxillary pages are linked on the right side of the blue navigation bar at the top.
Under the "Site Administration" heading are two modules.
The first is for managing users and permissions through the authentication system (`django.contrib.auth`), which can be used to create new user accounts, for instance.
The second is for managing PCARI-specific data.
Clicking on the "Comments" link takes you to the following page.

![Admin comments page](assets/img/admin-comments-page.png)



## Exporting Data

## Viewing Quantitative Responses

On the "Statistics" page, you can compare the distribution of responses for different quantitative questions.

![Admin site quantitative responses histogram](assets/img/quantitative-responses.png)
