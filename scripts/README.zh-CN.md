# PostgreSQL 源码调试脚本说明

这个目录现在包含 6 个脚本和 1 个公共配置文件，目标是在仓库内搭建一套可重复的调试环境：

- 调试编译并安装到本地目录
- 生成 `compile_commands.json` 供 clangd/clang 跳转
- 生成独立 PostgreSQL 配置文件
- 可显式控制 `initdb` 和 `start`（拆分流程）
- 使用本地 `psql` 连接
- 停止实例

## 脚本与职责

- `conf.sh`：公共环境变量定义（路径、端口、连接参数）
- `pg_build_debug.sh`：编译 + 安装 + 生成 `compile_commands.json`
- `pg_init.sh`：只初始化数据目录（`initdb`）
- `pg_gen_config.sh`：生成启动用 `postgresql.conf`
- `pg_start.sh`：只启动数据库（不再自动初始化）
- `pg_connect.sh`：连接数据库
- `pg_stop.sh`：停止数据库

## 公共配置（`conf.sh`）

所有脚本都 `source scripts/conf.sh`，因此默认值完全一致。默认路径都在仓库内：

- `ROOT_DIR=$仓库根目录`
- `BUILD_DIR=$ROOT_DIR/build-debug`
- `INSTALL_DIR=$ROOT_DIR/.local/pg-install`
- `DATA_DIR=$ROOT_DIR/.local/pg-data`
- `LOG_DIR=$ROOT_DIR/.local/log`
- `LOG_FILE=$LOG_DIR/postgres.log`
- `PG_CONFIG_DIR=$ROOT_DIR/.local/pg-config`
- `PG_CONFIG_FILE=$PG_CONFIG_DIR/postgresql.conf`
- `PGHOST=127.0.0.1`
- `PGPORT=5433`
- `PGUSER=$USER`
- `PGDATABASE=postgres`

你可以在命令前覆盖任意变量，例如：

```bash
PGPORT=5544 DATA_DIR=$PWD/.local/pg-data-test ./scripts/pg_start.sh
```

## 首次使用（推荐顺序）

在仓库根目录执行：

```bash
./scripts/pg_build_debug.sh
./scripts/pg_init.sh
./scripts/pg_gen_config.sh
./scripts/pg_start.sh
./scripts/pg_connect.sh
./scripts/pg_stop.sh
```

## 脚本详细说明

### 1) `pg_build_debug.sh`

作用：

- 使用 `meson + ninja` 做 `debug` 构建
- 安装到 `.local/pg-install`
- 在仓库根目录创建 `compile_commands.json` 软链

关键点：

- 使用 `-O0 -g3 -fno-omit-frame-pointer`，适合源码调试
- 只保留标准文件名 `compile_commands.json`

常用覆盖：

```bash
JOBS=12 ./scripts/pg_build_debug.sh
BUILD_DIR=$PWD/build-debug-alt INSTALL_DIR=$PWD/.local/pg-dev ./scripts/pg_build_debug.sh
```

### 2) `pg_init.sh`

作用：

- 初始化数据目录（`initdb`）

关键点：

- 若检测到 `PG_VERSION` 已存在会直接报错退出，防止误覆盖旧数据
- 需要重建集群时，先停库并删除 `DATA_DIR` 再重跑

### 3) `pg_start.sh`

作用：

- 启动数据库并打印状态

关键点：

- 不再自动 `initdb`
- 必须先有 `PG_CONFIG_FILE`，否则提示先执行 `./scripts/pg_gen_config.sh`
- 启动命令显式指定 `-c config_file=...`，确保按配置文件生效
- 不再使用 `pg_ctl -l` 指定日志文件，日志完全由 `postgresql.conf` 控制

### 4) `pg_gen_config.sh`

作用：

- 生成独立的 PostgreSQL 配置文件（默认 `.local/pg-config/postgresql.conf`）

关键点：

- 需要先完成 `pg_init.sh`（脚本会检查 `DATA_DIR/PG_VERSION`）
- 你修改 `PGPORT` 等环境变量后，重新执行该脚本即可刷新配置
- 启动脚本会强制读取该文件

### 5) `pg_connect.sh`

作用：

- 使用本地安装的 `psql` 连接实例
- 透传额外参数（例如 `-c`）

示例：

```bash
./scripts/pg_connect.sh
./scripts/pg_connect.sh -c "select version();"
PGDATABASE=template1 ./scripts/pg_connect.sh
```

### 6) `pg_stop.sh`

作用：

- 执行 `pg_ctl stop -m fast` 停库

## clangd 配置建议

构建后仓库根目录会有 `compile_commands.json` 软链，大多数 clangd 会自动识别。

如果 VSCode 没自动识别，可加：

```json
{
  "clangd.arguments": [
    "--compile-commands-dir=${workspaceFolder}"
  ]
}
```

## 常见问题与排查

### 1) `meson not found` / `ninja not found`

本机缺依赖，安装后重跑 `./scripts/pg_build_debug.sh`。

### 2) `data directory is not initialized`

你直接执行了 `pg_start.sh`，但尚未初始化：

```bash
./scripts/pg_init.sh
./scripts/pg_gen_config.sh
./scripts/pg_start.sh
```

### 3) 端口被占用

换端口启动与连接：

```bash
PGPORT=5544 ./scripts/pg_gen_config.sh
PGPORT=5544 ./scripts/pg_start.sh
PGPORT=5544 ./scripts/pg_connect.sh
```

### 4) 想完全重置本地实例

先停库，再删除本地目录（会清空数据）：

```bash
./scripts/pg_stop.sh
rm -rf .local/pg-data .local/pg-install .local/pg-config build-debug compile_commands.json
```

## 建议学习路线

1. 先跑一遍 `build -> init -> gen_config -> start -> connect -> stop` 全流程。  
2. 用 `./scripts/pg_connect.sh -c "select version();"` 验证服务可用。  
3. 在 VSCode 中确认 clangd 能基于 `compile_commands.json` 跳转。  
4. 改动源码后重新 `./scripts/pg_build_debug.sh`，观察增量编译与调试体验。  
