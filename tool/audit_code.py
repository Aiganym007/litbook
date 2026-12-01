from pathlib import Path
import re

root = Path("lib")
files = sorted(root.rglob("*.dart"))

long_builds = []
null_assertions = []
empty_catches = []
print_calls = []

pattern = re.compile(
    r'//[^\n]*|/\*[\s\S]*?\*/|'
    r'"""[\s\S]*?"""|'
    r"'''[\s\S]*?'''|"
    r'"(?:\\.|[^"\\])*"|'
    r"'(?:\\.|[^'\\])*'"
)

def mask(match):
    return ''.join(
        '\n' if c == '\n' else ' '
        for c in match.group()
    )

for file in files:
    source = file.read_text()
    code = pattern.sub(mask, source)

    for match in re.finditer(
        r'\bWidget\s+build\s*\([^)]*\)\s*\{',
        code
    ):
        start = match.end() - 1
        depth = 0

        for i in range(start, len(code)):
            if code[i] == '{':
                depth += 1
            elif code[i] == '}':
                depth -= 1

                if depth == 0:
                    first = code.count('\n', 0, match.start()) + 1
                    last = code.count('\n', 0, i) + 1
                    length = last - first + 1

                    if length > 60:
                        long_builds.append(
                            f"{file}:{first} - {length} lines"
                        )

                    break

    for match in re.finditer(
        r'(?<=[\w\]\)])!(?=[\s.;,\)\]\[])',
        code
    ):
        if re.search(r'\bis$', code[:match.start()]):
            continue

        line = code.count('\n', 0, match.start()) + 1
        original = source.splitlines()[line - 1].strip()

        null_assertions.append(
            f"{file}:{line} - {original}"
        )

    for match in re.finditer(
        r'\bcatch\s*\([^)]*\)\s*\{\s*\}',
        code
    ):
        line = code.count('\n', 0, match.start()) + 1
        empty_catches.append(f"{file}:{line}")

    for match in re.finditer(r'\bprint\s*\(', code):
        line = code.count('\n', 0, match.start()) + 1
        print_calls.append(f"{file}:{line}")

def report(title, items):
    print(f"\n{'=' * 65}")
    print(title)
    print('=' * 65)

    if not items:
        print("PASS - No issues found")
    else:
        for item in items:
            print(item)

    print(f"Total: {len(items)}")

print("LITBOOK CODE QUALITY AUDIT")
print(f"Dart files scanned: {len(files)}")

report("BUILD METHODS OVER 60 LINES", long_builds)
report("POTENTIAL NULL ASSERTIONS", null_assertions)
report("POTENTIAL EMPTY CATCH BLOCKS", empty_catches)
report("PRINT CALLS", print_calls)

print("\nAUDIT COMPLETE")
