#!/usr/bin/env bash
# Cài Prowler trong CloudShell (chạy lại mỗi phiên lab mới).
# Cài vào /tmp vì thư mục home của CloudShell chỉ có 1 GB.
set -e
PY=$(command -v python3.12 || command -v python3.11 || command -v python3)
VER=$($PY -c 'import sys;print(sys.version_info[0]*100+sys.version_info[1])')
if [ "$VER" -ge 310 ] && [ "$VER" -lt 314 ]; then
  echo "Dùng $($PY --version) có sẵn, cài bằng pip vào /tmp/prowler-venv"
  $PY -m venv /tmp/prowler-venv
  /tmp/prowler-venv/bin/pip install -q --upgrade pip
  /tmp/prowler-venv/bin/pip install -q "prowler==5.54.0"
  echo 'export PATH=/tmp/prowler-venv/bin:$PATH' > /tmp/prowler-path.sh
else
  echo "Python ngoài 3.10-3.13, cài qua uv (uv tự tải Python 3.12)"
  export UV_TOOL_DIR=/tmp/uv-tools UV_TOOL_BIN_DIR=/tmp/uv-bin UV_PYTHON_INSTALL_DIR=/tmp/uv-python
  curl -LsSf https://astral.sh/uv/install.sh | sh
  source $HOME/.local/bin/env
  uv tool install --python 3.12 "prowler==5.54.0"
  echo "export PATH=/tmp/uv-bin:\$PATH" > /tmp/prowler-path.sh
fi
source /tmp/prowler-path.sh
prowler -v
echo "Xong. Ở cửa sổ CloudShell hiện tại, chạy: source /tmp/prowler-path.sh"
