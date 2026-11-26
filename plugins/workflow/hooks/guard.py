#!/usr/bin/env python3
"""PreToolUse guard. Exit 2 blocks the tool call and shows stderr to Claude. Fails open on bad input."""
import json
import os
import re
import sys

SECRET_FILE = re.compile(r"(^|/)(\.env(\.(?!example$|sample$|template$)[\w.-]+)?|id_(rsa|ed25519)|.*\.pem|.*\.key)$|(^|/)secrets/")
DANGEROUS = [
    (re.compile(r"\brm\s+-[a-zA-Z]*r[a-zA-Z]*f?\s+(/|~|\$HOME)(\s|$|/\*?$)"), "rm -rf on / or home"),
    (re.compile(r"\bgit\s+push\b.*(--force\b|--force-with-lease\b|\s-f\b).*\b(main|master)\b"), "force push to main/master"),
    (re.compile(r"\bgit\s+push\b.*\b(main|master)\b.*(--force\b|\s-f\b)"), "force push to main/master"),
    (re.compile(r"\bgit\s+push\s+\S+\s+(HEAD:)?(main|master)\b"), "direct push to main/master (open a PR)"),
    (re.compile(r"(^|[\s;&|])(cat|less|head|tail|source|\.)\s+\S*\.env(\s|$)"), "reading a .env file"),
]


def check(tool: str, inp: dict) -> str | None:
    if tool == "Bash":
        cmd = inp.get("command", "")
        for rx, why in DANGEROUS:
            if rx.search(cmd):
                return why
        return None
    path = inp.get("file_path", "")
    if path and SECRET_FILE.search(path):
        return f"secret file {os.path.basename(path)}"
    return None


def main() -> int:
    try:
        data = json.load(sys.stdin)
    except (ValueError, OSError):
        return 0
    why = check(data.get("tool_name", ""), data.get("tool_input") or {})
    if why:
        print(f"Blocked by workflow guard: {why}. Ask the user to do this themselves if it is really needed.", file=sys.stderr)
        return 2
    return 0


def _selfcheck() -> None:
    assert check("Read", {"file_path": "/a/.env"})
    assert check("Read", {"file_path": "/a/.env.production"})
    assert not check("Read", {"file_path": "/a/.env.example"})
    assert check("Edit", {"file_path": "/a/secrets/postgres_password"})
    assert not check("Read", {"file_path": "/a/app/environment.py"})
    assert check("Bash", {"command": "rm -rf ~"})
    assert check("Bash", {"command": "rm -rf /"})
    assert not check("Bash", {"command": "rm -rf ./node_modules"})
    assert check("Bash", {"command": "git push --force origin main"})
    assert check("Bash", {"command": "git push origin main"})
    assert not check("Bash", {"command": "git push -u origin feat/x"})
    assert check("Bash", {"command": "cat .env"})
    assert not check("Bash", {"command": "cat .env.example"})
    print("guard self-check ok")


if __name__ == "__main__":
    if "--selfcheck" in sys.argv:
        _selfcheck()
        sys.exit(0)
    sys.exit(main())
