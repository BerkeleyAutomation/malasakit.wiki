Django uses [models](https://docs.djangoproject.com/en/dev/topics/db/models/) to allow one to interface with a database without needing to write queries by hand.
Such an abstraction layer not only improves security by discouraging malicious code injection and portability across, for instance, multiple SQL implementations, but also improves query correctness.
This document specifies how the Malasakit database is structured.

## Tracking History
