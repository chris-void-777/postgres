#!/usr/bin/env bash
# 说明：
# 1) 使用本地安装目录中的 psql 连接数据库
# 2) 默认连到本机 127.0.0.1:5433，数据库 postgres
# 3) 支持透传额外参数（例如 -c "select version();"）
set -euo pipefail

# 统一读取公共环境变量（路径/端口等）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./conf.sh
source "$SCRIPT_DIR/conf.sh"

# 连接前检查 psql 是否已安装
if [ ! -x "$PSQL_BIN" ]; then
  echo "Error: psql not found in $INSTALL_DIR/bin." >&2
  echo "Run scripts/pg_build_debug.sh first." >&2
  exit 1
fi

# exec 替换当前 shell 进程，退出码会直接反映 psql 执行结果
exec "$PSQL_BIN" -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" "$PGDATABASE" "$@"
