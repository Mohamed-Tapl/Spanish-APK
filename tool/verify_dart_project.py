import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))

BANNED_PATTERNS = [
    ("Legacy CardTheme(", re.compile(r"\bCardTheme\(")),
    ("Legacy DialogTheme(", re.compile(r"\bDialogTheme\(")),
    ("Legacy TabBarTheme(", re.compile(r"\bTabBarTheme\(")),
    ("Legacy AppBarTheme(", re.compile(r"\bAppBarTheme\(")),
    ("Legacy InputDecorationTheme(", re.compile(r"\bInputDecorationTheme\(")),
    ("Deprecated .withOpacity(", re.compile(r"\.withOpacity\(")),
    ("Deprecated WillPopScope", re.compile(r"\bWillPopScope\b")),
    ("Deprecated MaterialStateProperty", re.compile(r"\bMaterialStateProperty\b")),
    ("Removed file_picker FilePickerResult", re.compile(r"\bFilePickerResult\b")),
    ("Legacy share_plus Share.share", re.compile(r"\bShare\.share")),
    ("Switch activeColor", re.compile(r"\bactiveColor\s*:")),
    ("TODO / FIXME marker", re.compile(r"\b(TODO|FIXME)\b")),
    ("UnimplementedError", re.compile(r"\bUnimplementedError\b")),
    ("Placeholder() stub", re.compile(r"\bPlaceholder\s*\(")),
]

PACKAGE_IMPORT_RE = re.compile(r"import\s+['\"]package:solara/([^'\"]+)['\"]")
REL_IMPORT_RE = re.compile(r"import\s+['\"](\.\.?/[^'\"]+)['\"]")


def check_balanced_delimiters(path: str, text: str):
    # Strip single-line and multi-line comments and string literals lightly
    # (good heuristic for balanced () [] {})
    stack = []
    pairs = {")": "(", "]": "[", "}": "{"}
    i = 0
    n = len(text)
    in_sq = False
    in_dq = False
    in_line_comment = False
    in_block_comment = False

    while i < n:
        ch = text[i]
        nxt = text[i + 1] if i + 1 < n else ""

        if in_line_comment:
            if ch == "\n":
                in_line_comment = False
            i += 1
            continue
        if in_block_comment:
            if ch == "*" and nxt == "/":
                in_block_comment = False
                i += 2
                continue
            i += 1
            continue
        if in_sq:
            if ch == "\\":
                i += 2
                continue
            if ch == "'":
                in_sq = False
            i += 1
            continue
        if in_dq:
            if ch == "\\":
                i += 2
                continue
            if ch == '"':
                in_dq = False
            i += 1
            continue

        if ch == "/" and nxt == "/":
            in_line_comment = True
            i += 2
            continue
        if ch == "/" and nxt == "*":
            in_block_comment = True
            i += 2
            continue
        if ch == "'":
            in_sq = True
            i += 1
            continue
        if ch == '"':
            in_dq = True
            i += 1
            continue

        if ch in "([{":
            stack.append(ch)
        elif ch in ")]}":
            if not stack or stack[-1] != pairs[ch]:
                return f"Unbalanced delimiter '{ch}' at offset {i}"
            stack.pop()
        i += 1

    if stack:
        return f"Unclosed delimiters remaining: {stack}"
    return None


def main():
    errors = []
    dart_files = []

    for sub in ("lib", "test", "tool"):
        base = os.path.join(ROOT, sub)
        if not os.path.exists(base):
            continue
        for dirpath, _, filenames in os.walk(base):
            for fn in filenames:
                if fn.endswith(".dart"):
                    dart_files.append(os.path.join(dirpath, fn))

    for fpath in dart_files:
        rel = os.path.relpath(fpath, ROOT)
        try:
            with open(fpath, "r", encoding="utf-8") as f:
                content = f.read()
        except Exception as e:
            errors.append(f"{rel}: UTF-8 read error: {e}")
            continue

        # 1. Check package:solara/... imports resolve
        for m in PACKAGE_IMPORT_RE.finditer(content):
            target = os.path.join(ROOT, "lib", m.group(1))
            if not os.path.exists(target):
                errors.append(f"{rel}: Broken package import package:solara/{m.group(1)}")

        # 2. Check relative imports resolve
        for m in REL_IMPORT_RE.finditer(content):
            target = os.path.normpath(os.path.join(os.path.dirname(fpath), m.group(1)))
            if not os.path.exists(target):
                errors.append(f"{rel}: Broken relative import {m.group(1)}")

        # 3. Check banned / deprecated patterns (skip validate_datasets.dart string literals for TODO)
        for label, regex in BANNED_PATTERNS:
            if rel.replace("\\", "/") == "tool/validate_datasets.dart" and "TODO" in label:
                continue
            if regex.search(content):
                errors.append(f"{rel}: Found banned/deprecated pattern -> {label}")

        # 4. Check balanced delimiters
        delim_err = check_balanced_delimiters(rel, content)
        if delim_err:
            errors.append(f"{rel}: {delim_err}")

    # Verify pubspec.yaml assets exist
    pubspec_path = os.path.join(ROOT, "pubspec.yaml")
    with open(pubspec_path, "r", encoding="utf-8") as f:
        pub_lines = f.readlines()
    in_assets = False
    for line in pub_lines:
        stripped = line.strip()
        if stripped == "assets:":
            in_assets = True
            continue
        if in_assets:
            if stripped.startswith("- "):
                asset_rel = stripped[2:].strip()
                asset_abs = os.path.join(ROOT, asset_rel)
                if not os.path.exists(asset_abs):
                    errors.append(f"pubspec.yaml missing asset path: {asset_rel}")
            elif stripped and not stripped.startswith("#"):
                in_assets = False

    # Verify required Android files exist
    required_android = [
        "android/settings.gradle.kts",
        "android/build.gradle.kts",
        "android/gradle.properties",
        "android/gradle/wrapper/gradle-wrapper.properties",
        "android/app/build.gradle.kts",
        "android/app/src/main/AndroidManifest.xml",
        "android/app/src/main/kotlin/com/solara/spanish/MainActivity.kt",
        ".github/workflows/build-apk.yml",
    ]
    for req in required_android:
        if not os.path.exists(os.path.join(ROOT, req)):
            errors.append(f"Missing required project file: {req}")

    if errors:
        print(f"PROJECT VERIFICATION FAILED ({len(errors)} issues):")
        for e in errors:
            print("  -", e)
        sys.exit(1)

    print(f"PROJECT VERIFICATION PASSED: {len(dart_files)} Dart files, all imports resolved, 0 banned/deprecated APIs, all assets & Android/CI files verified.")


if __name__ == "__main__":
    main()
