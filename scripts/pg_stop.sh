#!/usr/bin/env bash
# 说明：
# 1) 停止本仓库下本地数据目录对应的 PostgreSQL
# 2) 使用 fast 模式：拒绝新连接并尽快结束当前事务后退出
set -euo pipefail

# 统一读取公共环境变量（路径/端口等）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./conf.sh
source "$SCRIPT_DIR/conf.sh"

# 停止前检查 pg_ctl 是否存在
if [ ! -x "$PG_CTL" ]; then
  echo "Error: pg_ctl not found in $INSTALL_DIR/bin." >&2
  exit 1
fi

# 停止前检查数据目录是否存在
if [ ! -d "$DATA_DIR" ]; then
  echo "Error: data directory not found: $DATA_DIR" >&2
  exit 1
fi

# -m fast：快速关闭（比 smart 更快，通常适合开发环境）
"$PG_CTL" -D "$DATA_DIR" stop -m fast
echo "PostgreSQL stopped."
