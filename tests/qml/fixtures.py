#!/usr/bin/env python3
"""Write the JSON data the QML tests load."""

import json
import pathlib
import sys

COUNT = 60


def write(path, data):
    path.write_text(json.dumps(data), encoding="utf-8")


def main():
    root = pathlib.Path(sys.argv[1]).resolve()
    root.mkdir(parents=True, exist_ok=True)

    # One real image stands in for every thumbnail so Image can decode it.
    thumb = root / "thumb.png"
    write(
        root / "keybinds.json",
        [
            {
                "keybind": f"SUPER+{i:02d}",
                "description": f"bind {i}",
                "category": "editor" if i % 2 else "terminal",
            }
            for i in range(COUNT)
        ],
    )
    write(
        root / "walls.json",
        [
            {"name": f"wall {i:02d}", "path": str(thumb), "thumb": "file://" + str(thumb)}
            for i in range(COUNT)
        ],
    )

    markdown = root / "cheatsheet.md"
    markdown.write_text("# Test cheatsheet\n", encoding="utf-8")
    files = [
        {
            "filename": "cheatsheet.md",
            "clean_name": "cheatsheet",
            "title": "Cheatsheet",
            "category": "emacs",
            "language": "en",
            "path": str(markdown),
        }
    ]
    write(root / "categories.json", ["emacs", "terminals"])
    write(root / "files.json", files)
    write(root / "files_emacs_en.json", files)


if __name__ == "__main__":
    main()
