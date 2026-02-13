#!/usr/bin/env bash
# 说明：
# 1) 初始化 PostgreSQL 数据目录（initdb）
# 2) 仅做初始化，不负责启动
# 3) 如果目录已初始化，默认直接报错，避免误覆盖
set -euo pipefail

# 统一读取公共环境变量（路径/端口等）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./conf.sh
source "$SCRIPT_DIR/conf.sh"

# 检查 initdb 是否存在
if [ ! -x "$INITDB" ]; then
  echo "Error: initdb not found in $INSTALL_DIR/bin." >&2
  echo "Run scripts/pg_build_debug.sh first." >&2
  exit 1
fi

mkdir -p "$DATA_DIR"

# 已初始化则退出，避免无意覆盖旧数据
if [ -f "$DATA_DIR/PG_VERSION" ]; then
  echo "Error: data directory already initialized: $DATA_DIR" >&2
  echo "If you want a clean cluster, remove DATA_DIR and run again." >&2
  exit 1
fi

echo "Initializing new data directory: $DATA_DIR"
"$INITDB" -D "$DATA_DIR"
echo "Init complete."
