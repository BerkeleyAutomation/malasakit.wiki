Malasakit is a multilingual application that was designed to scale well with many languages.
This involves translating two classes of text:
* Comments (also known as ideas) should be translated by using the [history tracking functionality](https://github.com/BerkeleyAutomation/malasakit-v1/wiki/Models#tracking-history).
  Essentially, you want to create a revision that branches off from the original comment.
  1. From the admin panel, begin editing the comment you would like to translate.
  2. Translate the message, change the language, and click the "Save" button.
     This will create a new active comment instance with the translation, but mark the original comment as inactive.
  3. Click the inactive original comment, mark it as active using the checkbox, then click "Save".
* Templating text consists of all the static text that goes into the pages.
  Unlike comments, templating text is not user-generated, so the amount of translation that needs to be done is limited.
  For this type of text, we use Django's built-in localization system, which the remainder of this document addresses.

## Overview

Django extends the [GNU `xgettext` utility](https://www.gnu.org/savannah-checkouts/gnu/gettext/manual/html_node/xgettext-Invocation.html) to prepare strings in the code and templates for translation.
This preparation involves crawling through the source tree, gathering strings marked for translation, and exporting them to [text files](https://www.gnu.org/software/gettext/manual/html_node/PO-Files.html) for a translator to edit.
These text files are called message files.
Once the translator has finished translating each message, you compile the text files into production-ready [data files](https://www.gnu.org/software/gettext/manual/html_node/MO-Files.html).
These data files are loaded into memory when the application starts, so translation simply becomes a lookup operation (that is, computationally cheap, with no database involved).

## Enabling a Language

The languages Malasakit supports are listed in `malasakit-django/cafe/settings.py` under the `LANGUAGES` setting, like so:

```python
LANGUAGES = (
    ('en', _('English')),
    ('tl', _('Filipino')),
)
```

Each entry contains a tuple of two entries: a language code (such as `en`) and a translated version of the language's full name.
(See the "Marking Strings for Translation" section for why the language names are wrapped with the `_(...)` function.)
To begin adding a new language, you would add another entry to `LANGUAGES`, then run

```
$ python manage.py makemigrations
$ python manage.py migrate
```

from `malasakit-django`.
This will update the `language` fields of the `Comment` and `Respondent` models to be compatible the new `LANGUAGES`.

## Marking Strings for Translation

In Python sources, strings are marked for translation by wrapping them inside a function, such as `ugettext` or `ugettext_lazy` (the `u` prefix stands for Unicode).
These functions are often aliased as `_` for brevity, so you will often see code such as

```python
from django.utils.translation import ugettext_lazy as _

...

translated_hello_world = _('Hello world')
```

In templates, strings are marked for translation with Django-specific tags:
* Short static strings are often marked like `{% trans 'Hello world' %}`.
* Longer strings or strings containing placeholders for input may be marked as
```html
{% blocktrans trimmed %}
  {{ count }} have responded.
{% endblocktrans %}
```

Note that [Django considers English as a "base language"](https://docs.djangoproject.com/en/1.11/topics/i18n/translation/#using-a-non-english-base-language).
This means the English translation is used as a key to the translated text of every other language, and that strings marked for translation should be in English.

## Gathering Translatable Strings

Once you are ready to gather the translatable strings, from the repository top level, run

```
$ make preparetrans
```

to prepare for translation.
This target does several things:
1. Run a custom `manage.py` command called `makedbtrans`.
   Django, by default, only pulls translatable strings from `.py`, `.html`, and `.txt` files in the source tree.
   This means that text that lives in the database, such as question prompts, are excluded from the crawling process.
   `makedbtrans` was written to address this issue.
2. Run an augmented version of `makemessages`, Django's command for crawling the source tree.
   Malasakit extends `makemessages` to work with `makedbtrans`.
3. Delete intermediary files created from running `makedbtrans`.

At the conclusion of this process, for every language specified in `LANGUAGES` except for the base language `en`, there will be a new message file at `malasakit-django/locale/<language-code>/LC_MESSAGES/django.po`.
These text files are ready to be handed off to a translator.

## Messsage Files

The format of a new message file looks like this:

```
#: QuantitativeQuestion.prompt:1
msgid "I have suffered the consequence of a typhoon or flood"
msgstr ""

#: pcari/templates/rate-comments.html:17
msgid ""
"Each icon below is a comment made by another participant. Next to each icon "
"is the topic of the comment, or <span class=\"no-tag\">(?)</span> if no "
"topic was found. Comments that are closer together were authored by "
"participants who answered the quantitative questions similarly."
msgstr ""

...
```

The lines starting with `#` are comments to the translator.
Typically, comments are used to denote where the string was found.
Here, the first string came from the `prompt` field of a `QuantitativeQuestion` instance with an `id` of 1, and the second string came from line 17 of the `rate-comments.html` template.

The `msgid "..."` line gives the English text to be translated, and the `msgstr ""` line should give the translated text of the `msgid` line it is paired with.

You will notice that long messages can be broken up onto several separate lines.
When the message file is compiled, these lines are concatenated together.
For instance, for the second `msgid` in the example above would become

```
msgid "Each icon below is a comment made by another participant. Next to each icon is the topic of the comment, or <span class=\"no-tag\">(?)</span> if no topic was found. Comments that are closer together were authored by participants who answered the quantitative questions similarly."
```

## References

* [Django Translation Reference](https://docs.djangoproject.com/en/1.11/topics/i18n/translation/)
