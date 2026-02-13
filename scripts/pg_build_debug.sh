#!/usr/bin/env bash
# 说明：
# 1) 使用 Meson + Ninja 进行 PostgreSQL 调试构建
# 2) 安装到仓库内的本地目录，避免污染系统环境
# 3) 生成 compile_commands.json 供 clangd/clang 工具链使用
set -euo pipefail

# 统一读取公共环境变量（路径/端口等）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./conf.sh
source "$SCRIPT_DIR/conf.sh"

# JOBS：并行编译线程数，优先自动探测 CPU 核心数
JOBS="${JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 8)}"

# 依赖检查：Meson 是 PostgreSQL 新构建系统之一
if ! command -v meson >/dev/null 2>&1; then
  echo "Error: meson not found. Please install meson first." >&2
  exit 1
fi

# 依赖检查：Meson 默认调用 Ninja 执行实际编译
if ! command -v ninja >/dev/null 2>&1; then
  echo "Error: ninja not found. Please install ninja first." >&2
  exit 1
fi

# 预创建安装目录，避免 install 阶段失败
mkdir -p "$INSTALL_DIR"

# 已存在构建元数据就重配置；否则首次初始化构建目录
if [ -f "$BUILD_DIR/meson-private/coredata.dat" ]; then
  meson setup "$BUILD_DIR" \
    --reconfigure \
    --prefix "$INSTALL_DIR" \
    --buildtype=debug \
    -Dc_args="-O0 -g3 -fno-omit-frame-pointer"
else
  meson setup "$BUILD_DIR" \
    --prefix "$INSTALL_DIR" \
    --buildtype=debug \
    -Dc_args="-O0 -g3 -fno-omit-frame-pointer"
fi

# 编译与安装：
# -O0 + -g3：更适合源码级调试
# -fno-omit-frame-pointer：便于栈回溯与分析
meson compile -C "$BUILD_DIR" -j "$JOBS"
meson install -C "$BUILD_DIR"

# Meson 会在构建目录下生成 compile_commands.json
if [ ! -f "$BUILD_DIR/compile_commands.json" ]; then
  echo "Error: $BUILD_DIR/compile_commands.json was not generated." >&2
  exit 1
fi

# 在仓库根目录建立软链，方便 clangd 自动发现
ln -sfn "$BUILD_DIR/compile_commands.json" "$ROOT_DIR/compile_commands.json"

echo "Build complete."
echo "Install dir: $INSTALL_DIR"
echo "Compilation DB: $ROOT_DIR/compile_commands.json"
