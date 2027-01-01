# 项目终版归档（v3.0.0 · Final Release）

> **本项目已于 2027-01-01 发布 v3.0.0 后停止更新。**
> 后续全部功能开发移至合并主线仓库：**[borisKP/ImageToSecurePDF](https://github.com/borisKP/ImageToSecurePDF)**。
> 本仓库转为只读维护：Issue 可继续提，但不承诺修复；Releases 与文档永久保留。

本文是最后一版更新留下的完整细节，供未来回溯。路线图类文档见文末「文档地图」。

## 1. 版本时间线（完整）

| 版本 | 日期 | 内容 |
|---|---|---|
| v2.3.1（旧产品线最后一版） | 2026-11-21 | Fully English UI + Task Queue；旧版单文件 Go 结构 |
| 3.0.0-alpha.1 | 2026-11-21 | 合并重构首版：`ImageToPDF_Studio`（Windows/PySide6）与 `image-to-encrypted-pdf`（macOS/AppKit）合并，共享 Go 引擎 `engine/`，JSON Lines 协议 `list/thumb/build/cancel/version` |
| 3.0.0-alpha.2 | 2026-12-31 | 修复 EXIF 方向 7 崩溃、透明 PNG 二次乘 alpha 偏暗、Windows 倒序与旧清单残留；PDF 2.0 + UTF-16BE 中文标题/书签；临时文件原子替换；权限复选框强制恢复修复；详见 [CHANGELOG](../CHANGELOG.md) 与 [REVIEW.md](REVIEW.md) |
| 3.0.0-alpha.3 | 2027-01-01 00:15 | 多图预览体系迭代：勾选多选 + 多图预览布局 |
| 3.0.0-alpha.4 | 2027-01-01 00:16 | 多选保持（旋转/镜像后勾选不丢）、预览立即刷新、多图预览按宽高比自适应布局、紧凑变换按钮移入预览标题栏、版本徽章修正、AppIcon 与 Finder 本地化名称恢复 |
| **v3.0.0（终版）** | **2027-01-01 21:25** | alpha.4 全部能力 + 字典字符串全量加密安全修复 + trailer `/Info` 兼容 + 版本号统一 3.0.0；正式升级文档 [UPGRADE.md](UPGRADE.md) |

## 2. 终版完整功能清单

### macOS 前端（AppKit，`macos/App.swift` 单文件）

- 来源：图片文件 / 文件夹 / ZIP / AES ZIP / 7z / RAR / RAR5（支持压缩包密码）
- 清单：拖拽排序、首列可见勾选框、Cmd/Shift 多选、右键菜单（置顶/上下移/倒序/移除/恢复/复制路径/Finder 显示/旋转）
- 预览：右窗格单图或多图（最多 9 张、按宽高比自适应布局）；双击开独立大图窗口；多图刷新期间保留旧图避免闪白
- 变换：单张/选中/全部 左转 ↶ 右转 ↷ 水平镜像 ⇋ 垂直镜像 ⇅，写入 PDF，预览立即刷新
- 页面模式：`Original size`（原图尺寸/DPI，不强制 A4）/ `Fit image` / `Paper`（A4、A5、Letter、Legal，仅 Paper 模式可选纸）
- 压缩：目标体积（二分重压）/ 预设（屏幕/均衡/印刷/极限）/ 无损嵌入（JPEG 直通）；目标长边、画质滑块
- 安全：AES-256 打开密码、所有者密码、打印/复制/修改/注释权限档位
- 输出：输出路径、进度、日志、任务队列、取消、诊断报告；中英双语、明暗主题
- 中英本地化、版本徽章、AppIcon、Finder 本地化显示名

### 共享引擎（Go 1.27，`engine/`）

- 加密压缩包直读（ZIP/7z/RAR/RAR5）；损坏 JPEG 尾部修复；EXIF 方向修正
- 有界并行 + 取消协议；256 MB 单文件与 1 亿像素上限（防解压炸弹/内存耗尽）
- PDF 2.0 输出；AES-256 R6 加密；**全部字典字符串（标题/书签/Producer/Creator/时间）随内容流加密**；非 ASCII 用 UTF-16BE
- 文件名书签；`/Info` 同时写入 trailer 与 catalog
- 输出临时文件原子替换；输出路径指向已存在文件夹时直接拒绝

### 引擎 CLI 完整参数（`build` 子命令）

```text
--src --archive-pass --pdf-pass --owner-pass --out
--max-edge --target-mb --quality
--compression-mode target-mb|preset|lossless   --preset screen|balanced|print|small
--page fit|image|paper   --paper A4|A5|Letter|Legal
--dpi-source auto|fixed  --default-dpi  --fixed-dpi
--max-long-edge-mm --margin-mm
--security-method aes256  --allow-print --allow-copy --allow-modify --allow-annotate
--bookmarks --title --workers --error-log --lang
--order 1,3,2   --rotations 0,90,180   --mirrors 0,1
```

其他子命令：`list`（清单 JSON Lines）、`thumb`（缩略图）、`version`、`cancel`。密码经 stdin/进程内存传递，不进命令行参数、不写日志。

### Windows / Linux 前端

- PySide6 三栏可调工作区（布局记忆可重置），功能与 macOS 对齐到 1.0.3 审计基线
- `run_desktop.py` 启动；`windows/build.bat` / PyInstaller 打包

## 3. 构建与验证复现手册

依赖：Go 1.27+（本机当时用 `/tmp/gotoolchain`，正式环境装官方 Go 即可）、Xcode Command Line Tools（仅 macOS）。

```bash
# 1. 引擎测试与 vet
cd engine && go test ./... && go vet ./...

# 2. Swift 类型检查（预期仅两类已知弃用警告）
swiftc -module-cache-path /tmp/swift-module-cache \
  -parse-as-library -typecheck macos/App.swift

# 3. 构建 app（build.sh 内部读根目录 VERSION 写入 Info.plist）
./macos/build.sh
codesign --force --deep -s - macos/ImageToSecurePDF.app   # ad-hoc

# 4. 端到端自测（无界面跑完整管线）
IMGTOPDF_SELFTEST_SRC=/path/to/image-folder \
IMGTOPDF_SELFTEST_OUT=/tmp/selftest.pdf \
macos/ImageToSecurePDF.app/Contents/MacOS/ImageToSecurePDF
# 预期输出 SELFTEST PASS，PDF 生成于指定路径

# 5. 加密回读验证（pypdf 6.x + cryptography）
printf '{"source":"...","pdfPass":"...","out":"..."}' 方式或 CLI：
engine 二进制 build --src 目录 --pdf-pass test123 --out /tmp/e.pdf
python3 -c "from pypdf import PdfReader; r=PdfReader('/tmp/e.pdf');
r.decrypt('test123'); print(len(r.pages), r.metadata.title, len(r.outline))"

# 6. 打包
cd macos && ditto -c -k --keepParent ImageToSecurePDF.app ../outputs/ImageToSecurePDF-vX-macos-arm64.zip
git archive --format=zip --prefix=ImageToSecurePDF-vX/ vX -o outputs/...-source.zip
```

CI：`.github/workflows/ci.yml`，push/PR 自动跑 engine 三平台测试 + Python 编译检查。v3.0.0 提交（`5357624`）四 job 全绿。

## 4. 已知限制与遗留问题（终版快照）

1. Swift 编译有已知非阻塞警告：`allowedFileTypes`（macOS 12 起弃用）、显式 `Selector` 构造。
2. macOS 发行包仅 arm64（Apple Silicon）；Intel 需自行 `build.sh` 编译。
3. 多图预览上限 9 张（刻意限制，保证可用性）。
4. PDF 2.0 输出：极少数老旧阅读器可能不识别；微信内置预览等主流阅读器已验证可打开加密 PDF。
5. Windows/Linux PySide6 前端的九列详情视图与完整批量队列未做完（见 STATUS.md 遗留清单），单任务流程已可用。
6. ad-hoc 签名未公证，首次打开需右键 →「打开」。
7. 多选预览刷新无独立加载指示器；缩略图上限不可配置（原 handoff 建议项，未实现即封版）。
8. 历史文档（CONVERSATION/PLAN/REVIEW/selftest.log 等）定格在各自主笔时的状态，不代表终版——以本文和 CHANGELOG 为准。

## 5. 产物清单（终版 Release v3.0.0）

| 文件 | SHA256 |
|---|---|
| `ImageToSecurePDF-3.0.0-macos-arm64.zip` | `4fad5c1a000bedde9442a8cf1703fd25df2191d066d4a13b83151f4fa5f10bcf` |
| `ImageToSecurePDF-3.0.0-source.zip` | `46d2d9889f3d55b0c935e1d7d0dbd59828546f6466484ab3eb1c0a24fdbd894f` |

版本号四处一致：根目录 `VERSION`、`engine/version.go`、`macos/App.swift`（`UIAppVersion`）、app bundle `Info.plist`。**注意：`UIAppVersion` 是硬编码，发版需与 VERSION 手动同步**，build.sh 不会自动写入。

界面截图：`outputs/ImageToSecurePDF-v3.0.0-alpha.4-ui.png`（终版 UI 与 alpha.4 一致）、`docs/preview.png`。

## 6. 隐私与安全声明（终版确认）

- 完全离线：无网络请求、无遥测、不上传图片
- 压缩包密码、PDF 打开密码、所有者密码仅经进程内存/stdin 传递；错误报告只记录"是否设置密码"，不含密码
- 加密输出为 AES-256（PDF 2.0 R6）；权限位写入 `/P`
- 源码 MIT，见 LICENSE

## 7. 文档地图

| 文档 | 内容 |
|---|---|
| `docs/FINAL.md`（本文） | 终版归档：时间线、功能、复现、遗留、产物 |
| `docs/UPGRADE.md` | 2.3.1 → 3.0.0 用户升级指南 |
| `CHANGELOG.md` | 各版本变更记录 |
| `README.md` | 项目总览与运行方式 |
| `docs/PLAN.md` | 合并方案背景（两仓库能力对照） |
| `docs/DECISIONS.md` | 关键决策记录（产品名、Go 引擎等） |
| `docs/REVIEW.md` | alpha.2 代码审查与修复实测 |
| `docs/STATUS.md` | 各阶段状态快照（已定格） |
| `docs/CONVERSATION.md` | alpha.1 开发过程交接 |
| `AI_HANDOFF.md` | 最后一轮 AI 协作交接与验收标准 |
| `docs/第一版说明.html` | alpha.1 发布说明（历史） |

## 8. 后继项目

后续功能、修复与新版本一律在 **[borisKP/ImageToSecurePDF](https://github.com/borisKP/ImageToSecurePDF)**（合并主线）发布。本仓库的 3.0.0 与其 1.0.x 是两条并行产品线：本仓库定位轻量、单机、离线加密 PDF；合并主线统一引擎并持续迭代。两边输出的 PDF 互不依赖，可混用。
