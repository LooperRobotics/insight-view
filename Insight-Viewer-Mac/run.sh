#!/bin/bash
# InsightViewer macOS 启动脚本

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_PATH="$SCRIPT_DIR/InsightViewer.app"
APP_BIN="$APP_PATH/Contents/MacOS/InsightViewer"
FRAMEWORKS_DIR="$APP_PATH/Contents/Frameworks"
MIN_MACOS_MAJOR=11

error() {
    echo "========================================="
    echo "错误: $1"
    [ -n "$2" ] && echo "$2"
    echo "========================================="
    exit 1
}

# 检查操作系统
if [ "$(uname -s)" != "Darwin" ]; then
    error "此脚本仅适用于 macOS"
fi

# 检查系统版本
MACOS_VERSION="$(sw_vers -productVersion)"
if [ "${MACOS_VERSION%%.*}" -lt "$MIN_MACOS_MAJOR" ]; then
    error "需要 macOS $MIN_MACOS_MAJOR.0 或更高版本 (当前: $MACOS_VERSION)"
fi

# 检查 CPU 架构 (程序为 arm64 构建, 仅支持 Apple Silicon)
if [ "$(sysctl -n hw.optional.arm64 2>/dev/null)" != "1" ]; then
    error "程序仅支持 Apple Silicon (M 系列芯片) Mac" "当前机器为 Intel 处理器, 无法运行"
fi

# 检查程序文件
if [ ! -d "$APP_PATH" ]; then
    error "未找到 $APP_PATH"
fi
if [ ! -x "$APP_BIN" ]; then
    chmod +x "$APP_BIN" 2>/dev/null || error "程序不可执行: $APP_BIN"
fi

# 检查内置依赖库
MISSING_LIBS=""
for lib in libSDL2-2.0.0.dylib libSDL3.dylib libturbojpeg.0.dylib libusb-1.0.0.dylib; do
    if [ ! -f "$FRAMEWORKS_DIR/$lib" ]; then
        echo "Warning: $lib not found"
        MISSING_LIBS="$MISSING_LIBS $lib"
    fi
done
if [ -n "$MISSING_LIBS" ]; then
    error "缺少以下内置库:$MISSING_LIBS" "请重新下载完整的 Insight-Viewer-Mac 程序包"
fi

# 移除下载产生的隔离属性, 避免 Gatekeeper 提示 "已损坏" 或 "无法验证开发者"
if xattr -r "$APP_PATH" 2>/dev/null | grep -q "com.apple.quarantine"; then
    echo "正在移除隔离属性 (com.apple.quarantine)..."
    xattr -dr com.apple.quarantine "$APP_PATH" 2>/dev/null \
        || sudo xattr -dr com.apple.quarantine "$APP_PATH"
fi

# 检查签名, Apple Silicon 要求程序至少有 ad-hoc 签名
if ! codesign --verify --deep "$APP_PATH" >/dev/null 2>&1; then
    echo "签名校验失败, 正在进行本地 ad-hoc 重新签名..."
    codesign --force --deep --sign - "$APP_PATH" \
        || error "重新签名失败" "请手动执行: codesign --force --deep --sign - \"$APP_PATH\""
fi

# 配置文件参数转为绝对路径, 以便切换工作目录后仍能找到
ARGS=()
for arg in "$@"; do
    if [ -f "$arg" ]; then
        arg="$(cd "$(dirname "$arg")" && pwd)/$(basename "$arg")"
    fi
    ARGS+=("$arg")
done

# 在脚本目录下运行, 程序默认从当前目录加载 configs/default.json
cd "$SCRIPT_DIR" || exit 1

# 运行程序
exec "$APP_BIN" "${ARGS[@]}"
