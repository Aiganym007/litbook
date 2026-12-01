# Book Sources

## Open Library

Website: https://openlibrary.org/

API documentation: https://openlibrary.org/developers/api

Open Library provides book metadata, author information,
cover images and search results.

A catalogue entry does not automatically provide access
to the complete book.

## Project Gutenberg

Website: https://www.gutenberg.org/

Catalogue documentation:
https://www.gutenberg.org/ebooks/offline_catalogs.html

Terms of use:
https://www.gutenberg.org/policy/terms_of_use.html

LitBook uses a local metadata snapshot generated from
the Project Gutenberg CSV catalogue.

The catalogue contains book information, not complete
ebook files.

The application downloads an EPUB when the user selects
Download & Read.

The RDF metadata is checked before new downloads to
identify editions marked as public domain in the USA.

Copyright restrictions may differ outside the USA.
Users must comply with applicable local laws.

## Catalogue Preparation

Source:

https://gutenberg.pglaf.org/cache/epub/feeds/pg_catalog.csv

The CSV is converted into a compact JSON asset using:

```bash
python3 tool/prepare_gutenberg_catalogue.py
```

Generated asset:

assets/catalogue/gutenberg_catalogue.json

## Fake Mode

Fake Mode uses original demonstration text generated
locally by the application.

The sample content is not presented as a complete
published literary work.
