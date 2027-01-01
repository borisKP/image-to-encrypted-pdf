# Changelog

## [3.0.0] - 2027-01-01

自 2.3.1 起的重构版正式发布：全新多选预览交互、页面模式体系与并行加速。

### Fixed

- 修复加密 PDF 中文档标题与书签标题保持明文的问题：字典字符串扫描遇到 `<<` 分隔符时会把第一个字符串整段跳过，现在所有字典字符串（标题、书签、Producer/Creator、创建时间）都与内容流一起使用 AES-256 加密。
- 修复 pypdf 等读取器无法显示文档标题的问题：`/Info` 引用同时写入 trailer 与 catalog。
- 引擎版本常量与 `VERSION`、App bundle 版本统一为 3.0.0。
- 回归测试加强：新增 UTF-16BE 标题明文与书签明文两项泄漏断言。

### Improved

- 提升默认并行度，并对已经满足长边和体积限制的 JPEG 免重编码，加快批量生成。
- 修正 macOS 版本徽标宽度，恢复 AppIcon 与 Finder 本地化名称。
- 图片清单支持双击打开独立大图预览。
- 增加当前图片和全部图片左转/右转 90°，旋转结果会写入 PDF。
- macOS 默认页面模式改为按原图 DPI/尺寸生成，不再默认跟随压缩后的像素尺寸。

### Verification

- `go test ./...`、`go vet ./...` 全部通过；Swift 类型检查通过（仅已知弃用警告）。
- 端到端自测 `SELFTEST PASS`；pypdf 独立回读：错误密码拒绝，正确密码可读 4 页、标题「加密测试」与 4 条书签。

## [3.0.0-alpha.2] - 2026-12-31

### Fixed

- 修复 EXIF 方向 7 在非正方形图片上坐标错误并可能崩溃的问题。
- 修复透明 PNG 合成时颜色被重复乘 alpha 的问题，统一以白底输出。
- 修复 Windows 前端倒序实际按文本排序、切换来源后仍显示旧清单的问题。
- 修复缩略图收到非正长边参数时的异常路径。
- PDF 改为 PDF 2.0，中文标题和文件名书签使用 UTF-16BE，密码保护时元数据与书签也会加密。
- 输出文件改为临时文件写完后原子替换，避免失败任务留下半个 PDF。
- 权限复选框全部关闭时不再被引擎强制恢复为全部允许。

### Verification

- `go test ./...` 全部通过。
- 端到端验证加密 ZIP → AES-256 PDF，`pdfinfo` 可用正确密码打开并识别 6 页、PDF 2.0 和 AES-256，错误密码被拒绝。

## [3.0.0-alpha.1] - 2026-11-21

### Added

- 新项目骨架：共享 Go 引擎、macOS SwiftUI 原型、Windows PySide6 前端骨架、统一配置契约与消息表。
- 引擎合入 DPI/纸张页面模式、文件名书签、PDF 元数据、所有者密码与权限位、无损嵌入模式、取消协议。
- 统一 JSON 行协议新增 `cancel` 与 `version`。
- macOS 原型可直接打开加密 ZIP / 7z / RAR，设置目标体积与 PDF 密码并生成 PDF。

### First usable desktop revision

- Windows/Linux PySide6 前端升级为可用界面，支持来源选择、预览、拖拽排序、页面/压缩/权限设置、诊断报告、明暗主题和中英切换。
- `engine_client.py` 支持内置 helper、`IMGTOPDF_HELPER` 和 PATH 查找，取消与 JSON 行协议保持和 macOS 一致。
- 增加 Windows PyInstaller spec、PowerShell/BAT 打包脚本、跨平台 helper 构建脚本和 GitHub Actions 基础工作流。
- 引擎支持单张图片作为输入，不再要求先建立临时文件夹。

### Notes

- 第一版仅支持 AES-256；RC4/AES-128 暂不提供。
- Windows 前端尚未打包 EXE。
- 加密 PDF 在微信内置预览中的兼容性仍需真实场景回归。
