#!/usr/bin/env bash
set -euo pipefail
# Manager 4.12.0. No agent enrollment, external traffic or exposed ports.
docker run --rm --network none --entrypoint /bin/bash \
  -v "$PWD/wazuh.xml:/tmp/lab_rules.xml:ro" \
  wazuh/wazuh-manager:4.12.0@sha256:dea2fa1e6d5062147b6a85b241f5f501c5f1ba4b817d12bda06f7870a89ad561 -ec '
    # The Docker entrypoint normally restores internal_options.conf and other defaults.
    bash /etc/cont-init.d/0-wazuh-init >/dev/null
    test -s /var/ossec/etc/internal_options.conf
    install -m 640 -o root -g wazuh /tmp/lab_rules.xml /var/ossec/etc/rules/lab_rules.xml
    /var/ossec/bin/wazuh-control start >/dev/null
    test_event() {
      printf "%s\n" "{\"lab_kind\":\"$1\"}" | /var/ossec/bin/wazuh-logtest -U 100510:3:json
    }
    test_event UnexpectedShutdown
    echo "Fixture matched local rule 100510"
    if test_event Routine; then echo "Unexpected match"; exit 1; fi
    test_event UnexpectedShutdown
    echo "Positive, control and repeat tests passed"
  '
