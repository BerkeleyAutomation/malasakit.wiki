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

## References

* [Django Translation Reference](https://docs.djangoproject.com/en/1.11/topics/i18n/translation/)
