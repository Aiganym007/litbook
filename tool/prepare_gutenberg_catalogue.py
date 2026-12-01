import csv
import json
from pathlib import Path

source = Path("/tmp/pg_catalog.csv")
destination = Path("assets/catalogue/gutenberg_catalogue.json")

books = []

with source.open(encoding="utf-8-sig") as f:
    reader = csv.DictReader(f)

    required = {
        "Text#", "Type", "Title",
        "Language", "Authors"
    }

    missing = required - set(reader.fieldnames or [])

    if missing:
        raise ValueError(f"Missing fields: {missing}")

    for row in reader:
        if row["Type"].strip().lower() != "text":
            continue

        raw_id = row["Text#"].strip()
        title = " ".join(row["Title"].split())

        if not raw_id.isdigit() or not title:
            continue

        book_id = int(raw_id)

        authors = [
            name.strip()
            for name in row["Authors"].split(";")
            if name.strip()
        ]

        languages = [
            language.strip()
            for language in row["Language"].split(";")
            if language.strip()
        ]

        books.append({
            "id": book_id,
            "title": title,
            "authors": authors,
            "languages": languages
        })

books.sort(key=lambda book: book["id"])

destination.parent.mkdir(
    parents=True,
    exist_ok=True
)

destination.write_text(
    json.dumps(
        books,
        ensure_ascii=False,
        separators=(",", ":")
    ),
    encoding="utf-8"
)

print("Total text books:", len(books))
print("JSON size:", round(destination.stat().st_size / 1024 / 1024, 2), "MB")
print("Saved to:", destination)

for book in books:
    if book["id"] == 1342:
        print("Example:", book)
        break
