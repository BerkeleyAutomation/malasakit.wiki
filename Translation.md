Malasakit is a multilingual application that was designed to scale well with many languages.
This involves translating two different kinds of text:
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
Once the translator has finished translating each piece of text, you compile the text files into production-ready [data files](https://www.gnu.org/software/gettext/manual/html_node/MO-Files.html).
These data files are loaded into memory when the application starts, so translation simply becomes a lookup operation (that is, computationally cheap, with no database involved).

### Marking Strings for Translation

In Python sources, strings are marked for translation by wrapping them inside a function, such as `ugettext` or `ugettext_lazy` (the `u` prefix stands for Unicode).
These functions are often aliased as `_` for brevity, so you will often see code such as

```python
from django.translation.utils import ugettext_lazy as _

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

## Adding a Language

1.

## References

* [Django Translation Reference](https://docs.djangoproject.com/en/1.11/topics/i18n/translation/)
