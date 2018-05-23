Django uses [models](https://docs.djangoproject.com/en/dev/topics/db/models/) to allow one to interface with a database without needing to write queries by hand.
Such an abstraction layer not only improves security by discouraging malicious code injection and portability across, for instance, multiple SQL implementations, but also improves query correctness.
This document specifies how the Malasakit database is structured.

## Overview
Models are set up as Python classes and are analogous to tables in SQL.
Each model contains [fields](https://docs.djangoproject.com/en/dev/ref/models/fields/), which are class attributes that are roughly equivalent to columns in a table.
A model instances is equivalent to a row in a table, and an instance's attributes, which are automatically generated from the fields, are equivalent to cells in a table.

To reuse common fields and behavior between models, Malasakit uses [abstract inheritance](https://docs.djangoproject.com/en/dev/topics/db/models/#abstract-base-classes) extensively.
Abstract models cannot be instantiated and have no tables of their own, but they pass down their fields to child models.

## Interfacing with a Database
While models are Python classes, they need to interface with a low-level database such as SQLite.
However, the database is not automatically in sync with the model definitions.
Making changes to the Python source, such as adding a new field, do not automatically restructure the database.
Django provides [migration tools](https://docs.djangoproject.com/en/dev/topics/migrations/) for addressing this issue.

Migrations essentially allow one to record how the database structure changes over time.
In Django, migrations are implemented as Python sources in the `migrations` directory of every application.
These sources can be picked up by version control and shared.

When the model definitions are changed, the `makemigrations` command of `manage.py` should be invoked.
This command scans the source tree to look for what changes have been made since the last migration, and determines what tables and fields need to be altered, and how.
Django then writes migration files to the `migrations` directory of the targeted application specifying what operations should be performed.

While `makemigrations` is intelligent, it will not be able to handle complex changes, such as moving data in one model into two separate ones.
Therefore, one may need to [manually edit the latest migration source](https://docs.djangoproject.com/en/1.11/howto/writing-migrations/) at this point to obtain the desired database state.
Generally speaking, operations such as adding new models, adding new fields, and altering exiting fields do not require intervention.
Finally, use the `migrate` of `manage.py` to apply migrations to the current database.

Migration files should never be changed retroactively because doing so could result in inconsistent states.
Instead, create new migrations to roll back unwanted changes.

### Choosing a Database Implementation
As discussed, Django uses models (through an object-relational mapper, abbreviated ORM) to provide database-agnostic functionality.
This means that, regardless of one's underlying database implementation, such as SQLite or MySQL, the Python-level behavior of the models should remain the same.
However, the choice of database implementation is still important:
* For local development, the Malasakit project uses SQLite, which is a lightweight SQL implementation that operates on files.
  There are no passwords, accounts, or other complex configuration hurdles to contend with.
  Furthermore, because data are written to files, it is easy to share and export them for others to use.
* In production, MySQL, which is a more robust implementation of SQL, is preferred.
  MySQL, unlike SQLite, allows for concurrent writes, which is not an important feature for development, but is critical in production.

## Question and Response Models
The core of the database consists of concrete models derived from the abstract `Question` and `Response` models.
Generally speaking, there is a one-to-one correspondence between question and response models:
* The `QuantitativeQuestion` model is paired with the `QuantitativeQuestionRating` model.
* The `QualitativeQuestion` model is paired with the `Comment` model.
* The `OptionQuestion` model is paired with the `OptionQuestionChoice` model.

Each of these pairings allow for the collection of different types of data:
* Quantitative questions collect numeric data (typically gauging sentiment on a numerical scale).
* Qualitative questions collect unstructured text responses.
* Option questions collect selections from sets of items (not necessarily ordered).

One could also easily extend the `Question` and `Response` base models to allow for other types of data collection.

Note that these models should be independent of any input types because, besides breaking the abstraction barrier between the presentation and the function of questions, two different input types can still collect the same fundamental type of data.
For instance, ranges and numeric text box inputs can both collect quantitative question data, so creating `SliderQuestion` and `NumberQuestion` models would be redundant.
Instead, to enable one to choose what input type to use for a given question, each question should define an `input_type` field with static choices (or a class attribute, for question types with a single fixed input type).

## Additional References
* [Internal workings of Django's Object-Relational Mapper (ORM)](https://docs.djangoproject.com/en/dev/ref/models/meta/)
* [Foreign key usage (used extensively)](https://docs.djangoproject.com/en/dev/ref/models/fields/#django.db.models.ForeignKey)
* [`QuerySet` API reference (used extensively)](https://docs.djangoproject.com/en/dev/ref/models/querysets/)
