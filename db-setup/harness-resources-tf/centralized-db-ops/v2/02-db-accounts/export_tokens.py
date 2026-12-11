#!/usr/bin/env python3
"""Export DB provisioner and deployer tokens."""

import argparse
import json
import os
from pathlib import Path
import re
import shlex
import subprocess
import tempfile


def shell_exports(root, output_name):
    try:
        result = subprocess.run(
            ["tofu", "output", "-raw", output_name],
            cwd=root,
            check=True,
            capture_output=True,
            text=True,
        )
    except subprocess.CalledProcessError as error:
        raise ValueError(f"Could not read {output_name}. Check the Terraform state in {root}.") from error

    try:
        tokens = json.loads(result.stdout)
    except json.JSONDecodeError as error:
        raise ValueError(f"{output_name} must contain a JSON object.") from error

    if not isinstance(tokens, dict):
        raise ValueError(f"{output_name} must contain a JSON object.")

    exports = []
    for account_id, token in sorted(tokens.items()):
        if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", account_id):
            raise ValueError(f"{output_name} contains an invalid shell variable name.")
        if not isinstance(token, str) or not token.strip() or "\0" in token:
            raise ValueError(f"{output_name} has a missing or invalid token for {account_id}.")
        exports.append(f"export {account_id}={shlex.quote(token)}\n")
    if output_name == "db_provisioner_tokens":
        # OpenTofu needs public instance keys and ephemeral credential values separately.
        ids_json = shlex.quote(json.dumps(sorted(tokens)))
        tokens_json = shlex.quote(json.dumps(tokens))
        exports.extend([
            f"export TF_VAR_db_provisioner_ids={ids_json}\n",
            f"export TF_VAR_db_provisioner_tokens={tokens_json}\n",
        ])
    return "".join(exports)


def write_private_file(path, content):
    descriptor, name = tempfile.mkstemp(prefix=f".{path.name}.", dir=path.parent)
    temporary_path = Path(name)
    try:
        with os.fdopen(descriptor, "w", encoding="utf-8") as handle:
            handle.write(content)
        temporary_path.replace(path)
    finally:
        temporary_path.unlink(missing_ok=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("-o", "--out-dir", required=True, type=Path)
    args = parser.parse_args()

    root = Path(__file__).resolve().parent
    output_files = {
        "db_provisioner_tokens": "db_provisioner_tokens.sh",
        "db_deployer_tokens": "db_deployer_tokens.sh",
    }

    try:
        generated = {name: shell_exports(root, name) for name in output_files}
        args.out_dir.mkdir(parents=True, exist_ok=True, mode=0o700)
        for name, content in generated.items():
            path = args.out_dir / output_files[name]
            write_private_file(path, content)
            print(path)
    except (OSError, ValueError) as error:
        parser.exit(1, f"{error}\n")


if __name__ == "__main__":
    main()
