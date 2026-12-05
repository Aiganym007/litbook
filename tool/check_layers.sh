#!/usr/bin/env bash

set -eu

cd "$(dirname "$0")/.."

python3 <<'PY'
from pathlib import Path
import re
import sys

violations = []

for path in sorted(Path("lib").rglob("*.dart")):
    source = path.read_text(encoding="utf-8")
    name = path.as_posix()

    for number, line in enumerate(source.splitlines(), 1):
        if line.lstrip().startswith("//"):
            continue

        if re.search(r"""(?:import|export)\s+['"]package:http/""", line):
            allowed = (
                name.startswith("lib/core/api/")
                or path.name.endswith("_repository.dart")
                or name == "lib/features/free_books/repositories/free_books_repository_factory.dart"
            )

            if not allowed:
                violations.append(
                    f"{name}:{number}: HTTP import outside allowed layers"
                )

        if re.search(r"\bprint\s*\(", line):
            violations.append(
                f"{name}:{number}: print() is not allowed"
            )

        if re.search(
            r"""import\s+['"][^'"]*(?:http_|fake_)[^'"]*_repository\.dart['"]""",
            line,
        ):
            if name != "lib/main.dart" and (
                "/screens/" in name
                or "/widgets/" in name
                or "/state/" in name
            ):
                violations.append(
                    f"{name}:{number}: Concrete repository in UI or state"
                )

    for match in re.finditer(
        r"catch\s*\([^)]*\)\s*\{\s*\}",
        source,
    ):
        number = source[:match.start()].count("\n") + 1

        violations.append(
            f"{name}:{number}: Empty catch block"
        )

for violation in violations:
    print(violation)

sys.exit(1 if violations else 0)
PY
