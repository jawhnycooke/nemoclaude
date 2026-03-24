#!/usr/bin/env python3
"""Validates an OpenShell policy YAML file for NemoClaw.

Checks: valid YAML, required fields, endpoint format, TLS settings.
Exit codes: 0 = valid, 1 = invalid, 2 = file error.

Usage:
    python validate_policy.py <policy.yaml>
"""

import sys
from pathlib import Path

try:
    import yaml
except ImportError:
    print("ERROR: PyYAML not installed. Run: pip install pyyaml")
    sys.exit(2)

VALID_TLS = {"terminate", "passthrough"}
VALID_ENFORCEMENT = {"enforce", "audit"}
VALID_ACCESS = {"read-only", "read-write"}
VALID_PROTOCOLS = {"rest", "grpc", "http", "https"}
VALID_COMPATIBILITY = {"best_effort", "strict"}

errors: list[str] = []
warnings: list[str] = []


def validate_endpoint(policy_key: str, idx: int, ep: dict) -> None:
    prefix = f"network_policies.{policy_key}.endpoints[{idx}]"

    if "host" not in ep:
        errors.append(f"{prefix}: missing required field 'host'")
    elif not isinstance(ep["host"], str) or not ep["host"]:
        errors.append(f"{prefix}.host: must be a non-empty string")

    if "port" not in ep:
        errors.append(f"{prefix}: missing required field 'port'")
    elif not isinstance(ep["port"], int) or ep["port"] < 1 or ep["port"] > 65535:
        errors.append(f"{prefix}.port: must be integer 1-65535")

    if "tls" in ep and ep["tls"] not in VALID_TLS:
        errors.append(f"{prefix}.tls: must be one of {VALID_TLS}, got '{ep['tls']}'")

    if "enforcement" in ep and ep["enforcement"] not in VALID_ENFORCEMENT:
        errors.append(
            f"{prefix}.enforcement: must be one of {VALID_ENFORCEMENT}, "
            f"got '{ep['enforcement']}'"
        )

    if "access" in ep and ep["access"] not in VALID_ACCESS:
        errors.append(
            f"{prefix}.access: must be one of {VALID_ACCESS}, got '{ep['access']}'"
        )

    if "protocol" in ep and ep["protocol"] not in VALID_PROTOCOLS:
        warnings.append(
            f"{prefix}.protocol: '{ep['protocol']}' is not a standard protocol"
        )

    port = ep.get("port", 0)
    tls = ep.get("tls")
    if port == 443 and tls is None:
        warnings.append(f"{prefix}: port 443 without TLS setting — consider adding tls: terminate")


def validate_policy(data: dict) -> None:
    if not isinstance(data, dict):
        errors.append("Policy must be a YAML mapping at the top level")
        return

    if "version" not in data:
        errors.append("Missing required field: version")
    elif data["version"] != 1:
        errors.append(f"Unsupported version: {data['version']} (must be 1)")

    fs = data.get("filesystem_policy")
    if fs is not None:
        if not isinstance(fs, dict):
            errors.append("filesystem_policy: must be a mapping")
        else:
            for key in ("read_only", "read_write"):
                val = fs.get(key)
                if val is not None and not isinstance(val, list):
                    errors.append(f"filesystem_policy.{key}: must be a list")

    landlock = data.get("landlock")
    if landlock is not None:
        if not isinstance(landlock, dict):
            errors.append("landlock: must be a mapping")
        else:
            compat = landlock.get("compatibility")
            if compat and compat not in VALID_COMPATIBILITY:
                errors.append(
                    f"landlock.compatibility: must be one of {VALID_COMPATIBILITY}"
                )

    process = data.get("process")
    if process is not None:
        if not isinstance(process, dict):
            errors.append("process: must be a mapping")

    net = data.get("network_policies")
    if net is not None:
        if not isinstance(net, dict):
            errors.append("network_policies: must be a mapping")
        else:
            for key, policy_block in net.items():
                if not isinstance(policy_block, dict):
                    errors.append(f"network_policies.{key}: must be a mapping")
                    continue

                endpoints = policy_block.get("endpoints", [])
                if not isinstance(endpoints, list):
                    errors.append(f"network_policies.{key}.endpoints: must be a list")
                else:
                    for i, ep in enumerate(endpoints):
                        validate_endpoint(key, i, ep)

                binaries = policy_block.get("binaries", [])
                if not isinstance(binaries, list):
                    errors.append(f"network_policies.{key}.binaries: must be a list")
                else:
                    for i, b in enumerate(binaries):
                        if isinstance(b, dict):
                            if "path" not in b:
                                errors.append(
                                    f"network_policies.{key}.binaries[{i}]: "
                                    "missing required field 'path'"
                                )
                        else:
                            errors.append(
                                f"network_policies.{key}.binaries[{i}]: "
                                "must be a mapping with 'path'"
                            )


def main() -> None:
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <policy.yaml>")
        sys.exit(2)

    path = Path(sys.argv[1])
    if not path.exists():
        print(f"ERROR: File not found: {path}")
        sys.exit(2)

    try:
        with open(path) as f:
            data = yaml.safe_load(f)
    except yaml.YAMLError as e:
        print(f"ERROR: Invalid YAML: {e}")
        sys.exit(1)

    if data is None:
        print("ERROR: Empty policy file")
        sys.exit(1)

    validate_policy(data)

    if warnings:
        print(f"WARNINGS ({len(warnings)}):")
        for w in warnings:
            print(f"  - {w}")
        print()

    if errors:
        print(f"ERRORS ({len(errors)}):")
        for e in errors:
            print(f"  - {e}")
        sys.exit(1)
    else:
        print("OK: Policy is valid")
        sys.exit(0)


if __name__ == "__main__":
    main()
