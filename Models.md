Django uses [models](https://docs.djangoproject.com/en/dev/topics/db/models/) to allow one to interface with a database without needing to write queries by hand.
Such an abstraction layer not only improves security by discouraging malicious code injection and portability across, for instance, multiple SQL implementations, but also improves query correctness.
This document specifies how the Malasakit database is structured.

## Overview

Models are set up as Python classes and are analogous to tables in SQL.
Each model contains [fields](https://docs.djangoproject.com/en/dev/ref/models/fields/), which are class attributes that are roughly equivalent to columns in a table.
A model instances is equivalent to a row in a table, and instance variables, which are automatically generated from the fields, are equivalent to cells in a table.

To reuse common fields and behavior between models, Malasakit uses [abstract inheritance](https://docs.djangoproject.com/en/1.11/topics/db/models/#abstract-base-classes) extensively.
Abstract models cannot be instantiated and have no tables of their own, but they pass down their fields to child models.

## Tracking History

Malasakit's database is designed to be insert-only, meaning that existing instances are essentially read-only.
When editing an instance, a new instance should be saved instead.
Therefore, all models inherit from an abstract `History` model, which has the following fields:
* `active`: a boolean flag indicating whether an instance is active or not.
* `predecessor`: a nullable foreign key to another instance of the same model.
