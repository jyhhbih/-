#!/bin/bash

# 确保安装了ImageMagick
if ! command -v convert &> /dev/null; then
    echo "请安装ImageMagick: brew install imagemagick"
    exit 1
fi

# 创建图标目录
ICON_DIR="interfa/Assets.xcassets/AppIcon.solidimagestack"
FRONT_DIR="$ICON_DIR/Front.solidimagestacklayer/Content.imageset"
MIDDLE_DIR="$ICON_DIR/Middle.solidimagestacklayer/Content.imageset"
BACK_DIR="$ICON_DIR/Back.solidimagestacklayer/Content.imageset"

# 图标尺寸 - 修改为512x512
SIZE=512

# 创建背景层 - 宇宙背景
convert -size ${SIZE}x${SIZE} -depth 8 \
        gradient:'#0B0B61-#08088A-#0404B4' \
        -seed 1000 \
        -attenuate 0.3 \
        +noise Gaussian \
        -fill '#FFFFFF20' \
        -draw "circle $((SIZE/2)),$((SIZE/2)) $((SIZE/2)),$((SIZE/4*3))" \
        -blur 0x25 \
        "$BACK_DIR/icon_back.png"

# 创建中间层 - 紫色和蓝色渐变圆形
convert -size ${SIZE}x${SIZE} xc:none \
        -fill 'radial-gradient:rgba(75,0,130,0.7)-rgba(0,0,255,0.3)' \
        -draw "circle $((SIZE/2)),$((SIZE/2)) $((SIZE/2)),$((SIZE/2-50))" \
        -blur 0x10 \
        "$MIDDLE_DIR/icon_middle.png"

# 创建前景层 - 心形图案
convert -size ${SIZE}x${SIZE} xc:none \
        -fill 'white' \
        -draw "circle $((SIZE/2-75)),$((SIZE/2-25)) $((SIZE/2-75)),$((SIZE/2-75))" \
        -draw "circle $((SIZE/2+75)),$((SIZE/2-25)) $((SIZE/2+75)),$((SIZE/2-75))" \
        -draw "path 'M $((SIZE/2-150)),$((SIZE/2)) C $((SIZE/2-150)),$((SIZE/2+150)) $((SIZE/2+150)),$((SIZE/2+150)) $((SIZE/2+150)),$((SIZE/2))'" \
        -blur 0x3 \
        -transparent black \
        "$FRONT_DIR/icon_front.png"

echo "图标生成完成!" 