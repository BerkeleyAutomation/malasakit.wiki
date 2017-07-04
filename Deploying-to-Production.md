TODO:
* Disable debug mode with `DEBUG = False`.
* Minify static assets.
* Generate a new `SECRET_KEY` and the secret key to Apache's `envvars`.
* Add the `mysql_pass` to Apache's `envvars`.
* Create superuser accounts for accessing the admin panel.
* Fill out translations.
* Run `make all`.
* Set `STATIC_ROOT` appropriately, run `python manage.py collectstatic` to gather all static files, and map the `STATIC_URL` to the `STATIC_ROOT` in the Apache configuration.
* Set up site to serve HTTPS only, and redirect HTTP to HTTPS.
