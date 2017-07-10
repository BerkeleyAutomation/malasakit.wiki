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

## Tracking History
Malasakit's database is designed to be insert-only, meaning that existing instances are essentially read-only.
When editing an instance, a new instance should be saved instead.
Therefore, all models inherit from an abstract `History` model, which has the following fields:
* `active`: a boolean flag indicating whether an instance is considered "active" or not.
  Only active instances are selected when rendering pages and processing data.
  Inactive instances are effectively hidden from end users, and are intended to act as archived versions of active instances.
  Therefore, inactive instances cannot be edited from the admin panel.
* `predecessor`: a nullable foreign key to another instance of the same model.
  This field points to which "parent" instance the more recent "child" descended from, or a null value if the "child" is the original.
  Note that the field is many-to-one rather than one-to-one, so a "parent" can have multiple "children", which allows for a tree structure of revisions (much like barebones `git`, except there's no ability to merge two branches together).

### Saving and Deleting Revisions
Internally, history tracking functionality consists of two separate processes: saving and deletion.
The former, saving version history, is implemented at the site administration layer.
When an existing instance is saved from the [admin panel](https://github.com/BerkeleyAutomation/malasakit-v1/wiki/Site-Administration), the admin site invokes a custom save processing hook.
First, the site uses the instance primary key to fetch the old instance from the database.
Next, the revised instance is compared field-by-field to the old one.
If only the field that changed was `active` (or no field at all), then the instance is updated in-place (that is, no new instance is created).
Otherwise, a new instance is created whose predecessor is the old instance, and the old instance is marked as inactive.

Version history deletion is implemented at the signal dispatching layer, which exists at a lower layer of abstraction than the site administration layer.
When an instance is deleted, Django emits `pre_delete` and `post_delete` [signals](https://docs.djangoproject.com/en/1.11/topics/signals/) before and after the object is removed from the database.
Custom hooks on history tracking models receive these signals and perform the following actions:
* All "children" have their `predecessor` field updated to point to the deleted instance's `predecessor`, much like how one would perform deletion at an arbitrary node for trees.
  This avoids issues with dangling pointers.
* Next, the deleted instance passes on its `active` status to its predecessor (if the predecessor exists).
  The rationale behind this action is to imitate "rollback" behavior, where an active deleted instance defers to its predecessor, a previous revision, which is activated.

Note that the deletion hook is run on *all* instances, including those deleted from the console, for instance, whereas saving an instance from the console will bypass the save procedure described above, using the default in-place update procedure instead.
This is because there is never a case where "children" revisions should lose contact with previous revisions, but there are a few edge cases where saving should *not* create a new instance (toggling the "active" flag is the best example of this exception).

### History Structure
As discussed, the many-to-one `predecessor` relationship supports a tree structure of revisions.
* In cases where there should only be one variant of an object (for instance, only one up-to-date version of a question), one should get a linear revision tree (that is, a singly linked list).
  The tail of this list should be the only active node.
  This is the default behavior expected by the admin site.
  Parent nodes are deactivated automatically when saving a new revision, so as long as one only edits the tail, no further actions are necesary to create this pattern.
* There are other cases where having several active variants at once is desired (for instance, multiple translations of a comment).
  This is achieved by editing the parent as in the linear history case, but reactivating a parent revision to create a separate branch.

Note that child revisions do not receive the relationships of their parent.
For instance, a revised comment does not receive the ratings of its unrevised predecessor.
The reason for this behavior is twofold.
Transferring comments to children would necessitate a many-to-many relationship, which significantly complicates the structure of the models.
Furthermore, there is a need to distinguish between revisions.
For instance, if the rating distribution changes dramatically after a quantitative question's wording is revised, then lumping all of the ratings together rather than attaching them to their respective question instances would result in a loss of information.
Instead, you would traverse the revision tree if you wanted to obtain some sort of aggregate over all revisions.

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
