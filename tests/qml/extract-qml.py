#!/usr/bin/env python3
"""Extract the QML template a quickshell tool writes at runtime.

Every qs-* script builds its interface from a heredoc, so the QML tests load
the same template the tool generates instead of a copy of the logic.
"""

import argparse
import pathlib
import re
import sys

HEREDOC = 'cat > "$qml" <<'
INLINE_JSON = '$(cat "$json")'


def read_heredoc(source, name):
    start = source.find(HEREDOC)
    if start < 0:
        sys.exit(f"{name}: no QML heredoc found")
    line_end = source.index("\n", start)
    marker = source[start + len(HEREDOC) : line_end].strip().strip("'")
    body = []
    for line in source[line_end + 1 :].split("\n"):
        if line.strip() == marker:
            return "\n".join(body) + "\n"
        body.append(line)
    sys.exit(f"{name}: heredoc {marker} is never closed")


def unescape_nix(text):
    """Undo the escapes an indented Nix string needs."""
    return text.replace("''${", "${").replace("'''", "''")


def substitute(text, values):
    def lookup(match):
        return values.get(match.group(1), match.group(0))

    text = re.sub(r"\$\{([A-Za-z_][A-Za-z0-9_.]*)\}", lookup, text)
    return re.sub(r"\$([A-Za-z_][A-Za-z0-9_]*)", lookup, text)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("source")
    parser.add_argument("output")
    parser.add_argument("--define", action="append", default=[], metavar="NAME=VALUE")
    parser.add_argument("--inline-json", metavar="PATH")
    args = parser.parse_args()

    values = {}
    for item in args.define:
        name, _, value = item.partition("=")
        values[name] = value

    source = pathlib.Path(args.source).read_text(encoding="utf-8")
    text = unescape_nix(read_heredoc(source, args.source))

    if args.inline_json:
        if INLINE_JSON not in text:
            sys.exit(f"{args.source}: no {INLINE_JSON} to fill in")
        inline = pathlib.Path(args.inline_json).read_text(encoding="utf-8").strip()
        text = text.replace(INLINE_JSON, inline)

    # The scripts fill their *_PLACEHOLDER tokens with sed, the rest are shell
    # variables, so replace the tokens first and the variables after.
    for name, value in values.items():
        if name.endswith("_PLACEHOLDER"):
            text = text.replace(name, value)
    text = substitute(text, values)

    missing = sorted(set(re.findall(r"\$\{?([A-Za-z_][A-Za-z0-9_.]*)\}?", text)) - set(values))
    if missing:
        sys.exit(f"{args.source}: no value for {', '.join(missing)}")

    pathlib.Path(args.output).write_text(text, encoding="utf-8")


if __name__ == "__main__":
    main()
