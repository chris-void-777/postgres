#!/usr/bin/env bash
# 公共配置：
# 所有脚本都从这里读取默认路径和连接参数。
# 你可以在执行脚本前通过环境变量覆盖任意默认值。

# shellcheck disable=SC2034
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 仓库根目录
ROOT_DIR="${ROOT_DIR:-$(cd "$SCRIPT_DIR/.." && pwd)}"

# 构建与安装相关目录
BUILD_DIR="${BUILD_DIR:-$ROOT_DIR/build-debug}"
INSTALL_DIR="${INSTALL_DIR:-$ROOT_DIR/.local/pg-install}"

# 数据与日志目录
DATA_DIR="${DATA_DIR:-$ROOT_DIR/.local/pg-data}"
LOG_DIR="${LOG_DIR:-$ROOT_DIR/.local/log}"
LOG_FILE="${LOG_FILE:-$LOG_DIR/postgres.log}"

# PostgreSQL 配置文件目录与文件
PG_CONFIG_DIR="${PG_CONFIG_DIR:-$ROOT_DIR/.local/pg-config}"
PG_CONFIG_FILE="${PG_CONFIG_FILE:-$PG_CONFIG_DIR/postgresql.conf}"

# 数据库默认连接参数
PGHOST="${PGHOST:-127.0.0.1}"
PGPORT="${PGPORT:-5433}"
PGUSER="${PGUSER:-$USER}"
PGDATABASE="${PGDATABASE:-postgres}"

# 二进制路径（来自本地安装目录）
PG_CTL="${PG_CTL:-$INSTALL_DIR/bin/pg_ctl}"
INITDB="${INITDB:-$INSTALL_DIR/bin/initdb}"
PSQL_BIN="${PSQL_BIN:-$INSTALL_DIR/bin/psql}"
