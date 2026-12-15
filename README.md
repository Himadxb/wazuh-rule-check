# Wazuh rule check

An isolated regression example for one custom JSON rule. It checks that a benign example matches the intended rule and that a routine control does not. Running the positive case again catches a test service that stops during the control.

## Run the example

Use a Linux host with Bash and Docker, from this repository's root. Docker fetches the pinned Wazuh manager image on the first run.

```sh
bash wazuh.sh
```

Expected final output: **Positive, control and repeat tests passed**. The script exits nonzero on an unexpected match or a failed positive assertion.

| Input field lab_kind | Expected condition |
|---|---|
| UnexpectedShutdown | Rule 100510, level 3, JSON decoder |
| Routine | No match for that combination |
| UnexpectedShutdown | Same result as the first check |

## Why the initialization step matters

The test uses an ephemeral 4.12.0 manager container. Directly starting the manager in that image can fail when internal_options.conf has not been restored. This example calls the image's own initialization script before installing the test rule. The script checks for the configuration file before starting the manager.

One read-only XML mount, no published ports, no host log directory, no persistent agent. The image layout and digest are version specific. Run on a disposable test worker. Review the upstream image initialization before changing versions.

## Test boundaries

- Exercises normalized JSON. It does not exercise live Windows event-channel ingestion.
- A negative exit alone can reflect an operational failure. The second positive test reduces this ambiguity. Inspect manager output for unexpected errors.
- No service writes, monitoring or configuration changes on the host beyond ordinary Docker operation.
- Independent, AI-assisted teaching example. No Wazuh endorsement or upstream merge is implied.

[Official rule testing guide](https://documentation.wazuh.com/current/user-manual/ruleset/testing.html) · [Image source](https://github.com/wazuh/wazuh-docker/tree/v4.12.0/build-docker-images/wazuh-manager)
