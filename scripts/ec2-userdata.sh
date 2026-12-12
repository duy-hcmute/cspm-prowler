#!/bin/bash
# User data cho EC2 cspm-prowler-runner (Amazon Linux 2023): cài uv + Prowler cho ec2-user.
dnf install -y git jq
sudo -u ec2-user bash -c 'curl -LsSf https://astral.sh/uv/install.sh | sh && ~/.local/bin/uv tool install --python 3.12 prowler'
echo 'export PATH=$HOME/.local/bin:$PATH' > /tmp/prowler-path.sh
chmod 644 /tmp/prowler-path.sh
