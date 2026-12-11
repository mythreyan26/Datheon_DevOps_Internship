#!/usr/bin/env bash
# Scans the optimized image with Trivy (needs Trivy installed: https://trivy.dev)
set -euo pipefail
trivy image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 datheon-api:optimized
