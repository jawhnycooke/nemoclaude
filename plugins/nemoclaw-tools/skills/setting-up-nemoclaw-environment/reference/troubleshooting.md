# Troubleshooting

Common setup failures and their fixes when configuring the NemoClaw environment.

## Docker Not Running

**Symptom**: `nemoclaw setup` fails with "Cannot connect to Docker daemon" or similar.

**Fix**:
- macOS: Open Docker Desktop, or start Colima with `colima start`.
- Linux: Start the Docker service with `sudo systemctl start docker`.
- Verify with `docker info`.

## Node.js Too Old

**Symptom**: Setup reports Node.js version below 20, or commands fail with syntax errors.

**Fix**:
- Install via nvm: `nvm install 20 && nvm use 20`.
- Install via nodesource: follow the instructions at [github.com/nodesource/distributions](https://github.com/nodesource/distributions).
- Verify with `node --version`.

## npm Permissions Error

**Symptom**: `EACCES` errors when npm attempts to write to global directories.

**Fix**:
```bash
sudo chown -R $(whoami) ~/.npm
```

Alternatively, configure npm to use a user-writable prefix:
```bash
mkdir -p ~/.npm-global
npm config set prefix '~/.npm-global'
export PATH="$HOME/.npm-global/bin:$PATH"
```

## NVIDIA API Key Rejected

**Symptom**: Agent inference calls return authentication errors or 401 responses.

**Fix**:
1. Verify the key is valid at [build.nvidia.com](https://build.nvidia.com).
2. Check the stored key in `~/.nemoclaw/credentials.json`. Ensure there are no leading/trailing whitespace characters.
3. Re-run `nemoclaw setup --reconfigure` to re-enter the key.
4. Confirm the key has the correct permissions/scopes for the target inference model.

## Sandbox Creation Fails

**Symptom**: `nemoclaw setup` or `openshell sandbox create` exits with an error during container creation.

**Fix**:
- Check Docker logs: `docker logs <container_id>`.
- Ensure sufficient disk space: at least 20 GB free on the root partition.
- Verify the sandbox image was pulled successfully: `docker images | grep nemoclaw`.
- If the image pull failed, check network connectivity and retry.

## OpenShell Gateway Will Not Start

**Symptom**: The OpenShell gateway fails to bind or exits immediately after starting.

**Fix**:
- Check for port conflicts: `lsof -i :8080` (or whichever port OpenShell uses).
- Stop conflicting services or configure OpenShell to use an alternate port.
- Review gateway logs: `openshell logs`.
- On macOS, ensure Docker Desktop or Colima is running before starting the gateway.

## `nemoclaw setup` Hangs

**Symptom**: The setup command appears to stall without producing output.

**Fix**:
- Check network connectivity to nvidia.com and any container registries.
- Try `curl -I https://api.nvidia.com` to verify outbound HTTPS works.
- If behind a corporate proxy, configure the `HTTPS_PROXY` environment variable.
- Cancel with Ctrl+C and re-run with verbose output if available.

## Permission Denied

**Symptom**: Docker or file-system operations fail with "permission denied".

**Fix**:
- Ensure the current user is in the `docker` group:
  ```bash
  sudo usermod -aG docker $(whoami)
  ```
  Log out and back in for group changes to take effect.
- On Linux, verify that `/var/run/docker.sock` is accessible:
  ```bash
  ls -l /var/run/docker.sock
  ```
- Avoid running `nemoclaw setup` with `sudo` unless specifically required. Running as root can create files owned by root in `~/.nemoclaw/`, causing later permission issues.
