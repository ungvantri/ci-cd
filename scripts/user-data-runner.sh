#!/bin/bash

set -euxo pipefail

dnf install -y docker git jq libicu
systemctl enable --now docker

useradd -m -s /bin/bash runner
usermod -aG docker runner
