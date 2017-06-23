TODO: 
* Disable debug mode with `DEBUG = False`.
* Enable minification with `HTML_MINIFY = True`.
* Minify static assets.
* Generate a new `SECRET_KEY` and the secret key to Apache's `envvars`.
* Add the `mysql_pass` to Apache's `envvars`.
* Create superuser accounts for accessing the admin panel.
* Set all blank comment message strings to `None`.
* Run `makemessages` and fill out translations.
* Run `compilemessages` to compile translations.
* Set `STATIC_ROOT` appropriately, run `python manage.py collectstatic` to gather all static files, and map the `STATIC_URL` to the `STATIC_ROOT` in the Apache configuration.
* Set up site to serve HTTPS only, and redirect HTTP to HTTPS.
* Compile static files (e.g. `lessc`).