# Conditional Gating Reference

Skills can specify conditions that must be met before they load. Add gating metadata to the SKILL.md frontmatter.

## Binary Requirements

Require specific binaries to be available:

```yaml
---
name: docker-skill
description: Manages Docker containers.
requires:
  bins:
    - docker
    - docker-compose
---
```

The skill only loads if both `docker` and `docker-compose` are found in PATH.

## Environment Variable Requirements

Require specific environment variables to be set:

```yaml
---
name: github-skill
description: Interacts with GitHub API.
requires:
  env:
    - GITHUB_TOKEN
---
```

The skill only loads if `GITHUB_TOKEN` is set in the environment.

## Configuration Requirements

Require specific configuration values:

```yaml
---
name: database-skill
description: Manages database operations.
requires:
  config:
    - database.enabled
---
```

## OS Gating

Restrict skill to specific operating systems:

```yaml
---
name: linux-only-skill
description: Linux-specific operations.
os:
  - linux
---
```

Valid values: `linux`, `darwin`, `win32`

## Combining Gates

All conditions must be met (AND logic):

```yaml
---
name: advanced-skill
description: Requires Docker on Linux with API key.
requires:
  bins:
    - docker
  env:
    - API_KEY
os:
  - linux
---
```
