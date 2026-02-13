#!/usr/bin/env bash
# 说明：
# 1) 启动本仓库下本地安装的 PostgreSQL
# 2) 仅负责启动；初始化请使用 pg_init.sh
# 3) 启动时强制使用外部配置文件（config_file）
set -euo pipefail

# 统一读取公共环境变量（路径/端口等）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./conf.sh
source "$SCRIPT_DIR/conf.sh"

# 启动前先检查二进制是否存在
if [ ! -x "$PG_CTL" ]; then
  echo "Error: pg_ctl not found in $INSTALL_DIR/bin." >&2
  echo "Run scripts/pg_build_debug.sh first." >&2
  exit 1
fi

# 创建数据目录和日志目录
mkdir -p "$LOG_DIR"

# PG_VERSION 不存在说明尚未初始化数据库集群
if [ ! -f "$DATA_DIR/PG_VERSION" ]; then
  echo "Error: data directory is not initialized: $DATA_DIR" >&2
  echo "Run scripts/pg_init.sh first." >&2
  exit 1
fi

# 配置文件不存在时拒绝启动，避免和预期配置不一致
if [ ! -f "$PG_CONFIG_FILE" ]; then
  echo "Error: config file not found: $PG_CONFIG_FILE" >&2
  echo "Run scripts/pg_gen_config.sh first." >&2
  exit 1
fi

# 按配置文件启动数据库
"$PG_CTL" -D "$DATA_DIR" -o "-c config_file=$PG_CONFIG_FILE" start
# 启动后立即检查状态，便于快速发现失败
"$PG_CTL" -D "$DATA_DIR" status

echo "PostgreSQL started with config: $PG_CONFIG_FILE"
echo "Logs are controlled by postgresql.conf"
