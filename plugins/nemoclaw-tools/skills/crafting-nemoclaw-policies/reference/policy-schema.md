# OpenShell Policy YAML Schema Reference

## Top-Level Structure

```yaml
version: 1                    # Required. Always 1.
filesystem_policy: {}         # Filesystem access controls
landlock: {}                  # Linux landlock LSM settings
process: {}                   # Process identity and restrictions
network_policies: {}          # Named network egress rules
```

## filesystem_policy

| Field | Type | Description |
|-------|------|-------------|
| `include_workdir` | bool | Include the agent's working directory as read-write |
| `read_only` | list[str] | Paths the sandbox can read but not modify |
| `read_write` | list[str] | Paths the sandbox can read and write |

Common read-only paths: `/usr`, `/lib`, `/proc`, `/dev/urandom`, `/etc`, `/app`
Common read-write paths: `/sandbox`, `/tmp`, `/dev/null`, `/var/log`

## landlock

| Field | Type | Description |
|-------|------|-------------|
| `compatibility` | str | `best_effort` or `strict`. Use `best_effort` for broader kernel compatibility. |

## process

| Field | Type | Description |
|-------|------|-------------|
| `run_as_user` | str | Unix user the sandboxed process runs as |
| `run_as_group` | str | Unix group the sandboxed process runs as |

Standard value: `sandbox` / `sandbox`

## network_policies

A map of named policy blocks. Each block defines allowed network egress.

```yaml
network_policies:
  <policy-key>:
    name: <human-readable-name>
    endpoints: []
    binaries: []
```

### Endpoint Fields

| Field | Type | Values | Description |
|-------|------|--------|-------------|
| `host` | str | hostname | Target host (e.g., `api.github.com`) |
| `port` | int | 80, 443, etc. | Target port |
| `protocol` | str | `rest`, `grpc`, etc. | Wire protocol |
| `tls` | str | `terminate`, `passthrough` | TLS handling mode |
| `enforcement` | str | `enforce`, `audit` | Whether to block or log violations |
| `access` | str | `read-only`, `full` | Access level for the endpoint |
| `rules` | list | allow/deny rules | Fine-grained HTTP method and path rules (optional, alternative to `access`) |

### Rules Block

When `rules` is used instead of `access`, each entry specifies HTTP method and path patterns:

```yaml
endpoints:
  - host: api.example.com
    port: 443
    protocol: rest
    tls: terminate
    enforcement: enforce
    rules:
      - allow:
          method: GET
          path: /**
      - allow:
          method: POST
          path: /api/v1/**
```

- `method`: HTTP method (`GET`, `POST`, `PUT`, `DELETE`, `*` for any)
- `path`: URL path pattern (`/**` for all paths, `/api/**` for prefix matching)

### Binary Fields

| Field | Type | Description |
|-------|------|-------------|
| `path` | str | Absolute path to the binary allowed to use this network policy |

Only binaries listed here can make network requests to the defined endpoints.

## Example: Full Policy

```yaml
version: 1

filesystem_policy:
  include_workdir: true
  read_only: [/usr, /lib, /proc, /dev/urandom, /etc]
  read_write: [/sandbox, /tmp, /dev/null]

landlock:
  compatibility: best_effort

process:
  run_as_user: sandbox
  run_as_group: sandbox

network_policies:
  api_access:
    name: external-api
    endpoints:
      - host: api.example.com
        port: 443
        protocol: rest
        tls: terminate
        enforcement: enforce
        rules:
          - allow:
              method: GET
              path: /**
    binaries:
      - { path: /usr/bin/curl }
  github:
    name: github
    endpoints:
      - host: github.com
        port: 443
        access: full
      - host: api.github.com
        port: 443
        access: full
    binaries:
      - { path: /usr/bin/gh }
      - { path: /usr/bin/git }
```
