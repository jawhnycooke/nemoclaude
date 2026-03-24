# Common Errors

Error patterns frequently encountered when debugging NemoClaw agents. Each row lists the symptom seen in logs or CLI output, the likely cause, and the recommended fix.

| Error Pattern | Cause | Fix |
|---|---|---|
| `sandbox not found` | The sandbox has not been created, or the wrong name was specified. | Create the sandbox with `nemoclaw onboard` or verify with `openshell sandbox list`. |
| `connection refused` | The OpenShell gateway is not running on the host. | Run `openshell gateway start` or `nemoclaw onboard` to start the gateway, then retry. |
| `network policy denied` | The requested endpoint is not listed in the sandbox's `network_policies`. | Add the endpoint to the policy YAML under `network_policies.<policy-name>.endpoints` and apply: `openshell policy set <name> --policy <file> --wait`. Or use `nemoclaw <name> policy-add` to add a preset. |
| `inference timeout` | The NVIDIA API key is invalid, the network path to the provider is blocked, or the provider is experiencing an outage. | Verify the API key with `openshell provider get <provider-name>`. Check the inference config with `openshell inference get`. Test connectivity from inside the sandbox. |
| `blueprint failed` | The blueprint artifact is corrupted or a required dependency was unavailable during bootstrap. | Re-run `nemoclaw onboard` to regenerate the blueprint and re-bootstrap the sandbox. |
| `plugin not found` | The plugin is not installed inside the sandbox. | Connect to the sandbox with `nemoclaw <name> connect` and install it: `openclaw plugins install <plugin-spec>`. |
| `permission denied in sandbox` | The `filesystem_policy.read_write` list does not include the path the agent is trying to access. | Add the required path to `read_write` in the policy YAML and re-apply with `openshell policy set <name> --policy <file> --wait`. |
| `egress blocked` | The `network_policies` section of the active policy is missing the required outbound endpoint. | Add the endpoint under `network_policies.<policy-name>.endpoints` and apply the updated policy. Use `openshell policy get <name>` to confirm the change took effect. |
