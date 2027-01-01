# ImageToSecurePDF

> **📢 本仓库已停止更新（EOL）。** 最终版本 **v3.0.0**（2027-01-01）为终版，Releases 与文档永久保留。
> 后续全部更新请移步合并主线：**[borisKP/ImageToSecurePDF](https://github.com/borisKP/ImageToSecurePDF)**。
> 终版完整归档（版本时间线、构建复现、遗留问题、产物清单）见 **[docs/FINAL.md](docs/FINAL.md)**。

把图片、文件夹或加密压缩包里的图片合成为一个轻量 PDF，可选 AES-256 打开密码。
这是 `ImageToPDF_Studio` 与 `image-to-encrypted-pdf` 的合并版，采用一个共享 Go 引擎和两个桌面入口。

本轮代码审查、修复清单和实测结果见 [docs/REVIEW.md](docs/REVIEW.md)。

![license](https://img.shields.io/badge/license-MIT-green)
![offline](https://img.shields.io/badge/network-none-success)
![release](https://img.shields.io/badge/release-v3.0.0-blue)
![platform](https://img.shields.io/badge/platform-Windows%20%7C%20macOS%20%7C%20Linux-lightgrey)

## v3.0.0 新版特性（2027-01-01）

当前稳定版 **v3.0.0**（自 2.3.1 起的重构版）：

- 全新多选交互：清单勾选框 + 多图比例自适应预览 + 紧凑旋转/镜像控制，转换后立即刷新
- 页面模式体系：原图尺寸 / 适应图片 / 纸张（A4、A5、Letter、Legal），Original size 不再强制 A4
- 引擎提速：更高默认并行度，满足限制的 JPEG 免重编码直通
- 安全修复：加密 PDF 的文档标题与书签标题不再保持明文，字典字符串全部随 AES-256 加密
- 完整清单见 [CHANGELOG.md](CHANGELOG.md)；从 2.3.1 升级请读 [docs/UPGRADE.md](docs/UPGRADE.md)
- 下载：[Releases](https://github.com/borisKP/image-to-encrypted-pdf/releases/tag/v3.0.0)（macOS Apple Silicon ZIP + 源码包）

## 这一版已经能做什么

- 直接读取图片文件、图片文件夹、ZIP、AES ZIP、7z、RAR/RAR5
- 保留图片顺序，支持拖拽排序、置顶、上下移动、倒序和移除
- 目标体积驱动的 JPEG 压缩、屏幕/均衡/印刷/极限预设、无损嵌入
- 每页按图像比例生成，或使用图片 DPI、A4/A3/A5/B5/Letter/Legal 纸张
- AES-256 PDF 打开密码、所有者密码、打印/复制/修改/注释权限
- 文件名书签、EXIF 方向修正、DPI 读取、损坏 JPEG 尾部修复
- macOS 清单双击大图预览、当前/全部图片 90° 旋转、按原图 DPI 页面输出
- 有界并行处理、取消、进度、坏图跳过和诊断报告
- 无网络、无遥测、密码不写入日志或错误报告
- 引擎只写一份 Go 代码，Windows/Linux 使用 PySide6 前端，macOS 使用 AppKit 前端

## 从源码运行

### 直接用引擎命令行

需要 Go 1.27+。

```bash
cd engine
go test ./...
go build -trimpath -ldflags="-s -w" -o ../imgtopdf-helper .
cd ..

./imgtopdf-helper build \
  --src ./photos.zip --archive-pass '压缩包密码' \
  --out ./photos.pdf --pdf-pass 'PDF密码' \
  --target-mb 20 --max-edge 1600 --page fit
```

### Windows / Linux PySide6 界面

```bash
python -m pip install -r windows/requirements.txt
python run_desktop.py
```

界面会优先寻找同目录的 `imgtopdf-helper`，也可以设置环境变量 `IMGTOPDF_HELPER` 指向引擎。
Windows 打包使用 `windows/build.bat`。Linux 可直接运行同一个 `run_desktop.py`。

### macOS 原生 App

需要 macOS、Xcode Command Line Tools 和 Go。

```bash
./macos/build.sh
codesign --force --deep -s - macos/ImageToSecurePDF.app
open macos/ImageToSecurePDF.app
```

## 目录结构

```text
engine/                 共享 Go 引擎和单元测试
windows/                PySide6 前端、引擎客户端和打包脚本
macos/                  Swift/AppKit 前端和 macOS 构建脚本
shared/                 JSON 配置契约和消息表
scripts/                跨平台引擎构建脚本
tests/                  可重复生成测试图片的脚本
```

## 隐私与安全

所有处理均在本机完成。密码只通过进程内存传给引擎，错误报告只记录是否设置密码。
PDF 加密默认使用 AES-256。微信或其他阅读器对加密 PDF 的支持取决于阅读器本身。

## 许可证

MIT © borisKP
