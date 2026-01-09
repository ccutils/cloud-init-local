#!/bin/bash
# 这是一个在 WSL 中为 Hyper-V (cloud-init) 创建 cidata.iso 的脚本

# 默认值
DEFAULT_SOURCE_DIR="cidata"
DEFAULT_OUTPUT_ISO="cidata.iso"
SOURCE_DIR="$DEFAULT_SOURCE_DIR"
OUTPUT_ISO="$DEFAULT_OUTPUT_ISO"
VOLUME_LABEL="cidata" # 卷标必须是 'cidata'

# 显示帮助信息的函数
show_help() {
  echo "用法: $(basename "$0") [选项]"
  echo
  echo "选项:"
  echo "  -i, --input DIR     指定包含 user-data 和 meta-data 文件的目录."
  echo "                      (默认: $DEFAULT_SOURCE_DIR)"
  echo "  -o, --output FILE   指定输出的 ISO 文件名."
  echo "                      (默认: $DEFAULT_OUTPUT_ISO)"
  echo "  -h, --help          显示此帮助信息并退出."
  echo
}

# 解析命令行参数
while [[ $# -gt 0 ]]; do
  key="$1"
  case $key in
    -h|--help)
      show_help
      exit 0
      ;;
    -i|--input)
      SOURCE_DIR="$2"
      shift # past argument
      shift # past value
      ;;
    -o|--output)
      OUTPUT_ISO="$2"
      shift # past argument
      shift # past value
      ;;
    *)    # 未知选项
      echo "未知选项: $1"
      show_help
      exit 1
      ;;
  esac
done

# 如果输出文件名没有 .iso 后缀，则添加
if [[ ! "$OUTPUT_ISO" == *.iso ]]; then
  OUTPUT_ISO="${OUTPUT_ISO}.iso"
fi

# 检查 genisoimage (或 mkisofs) 是否已安装
if ! command -v genisoimage &> /dev/null; then
    echo "错误： 'genisoimage' 未找到。"
    echo "请先安装它："
    echo "  - Ubuntu/Debian: sudo apt update && sudo apt install genisoimage"
    echo "  - RHEL/Alma/Fedora: sudo dnf install genisoimage"
    exit 1
fi

# 检查源目录是否存在
if [ ! -d "$SOURCE_DIR" ]; then
    echo "错误：目录 '$SOURCE_DIR' 未找到。"
    echo "请确保 'user-data' 和 'meta-data' 文件在该目录中。"
    exit 1
fi

# 检查源文件是否存在
if [ ! -f "$SOURCE_DIR/user-data" ] || [ ! -f "$SOURCE_DIR/meta-data" ]; then
    echo "警告：'user-data' 或 'meta-data' 在 '$SOURCE_DIR' 中未找到。"
fi

echo "正在创建 '$OUTPUT_ISO' 从目录 '$SOURCE_DIR'..."

# 使用 genisoimage 创建 ISO
# -o : 输出文件名
# -V : 卷标 (Volume Label) - 必须是 'cidata'
# -r : 生成 Rock Ridge 属性 (支持长文件名和权限)
# -J : 生成 Joliet 目录信息 (Windows 兼容)
genisoimage -o "$OUTPUT_ISO" -V "$VOLUME_LABEL" -r -J "$SOURCE_DIR"

echo "-----------------------------------"
echo "完成！"
echo "ISO 文件已创建于: $(pwd)/$OUTPUT_ISO"
echo "请在 Hyper-V 虚拟机的 DVD 驱动器中附加此文件。"