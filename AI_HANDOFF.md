# ImageToSecurePDF AI Handoff

## 1. Project identity

- Project: `image-to-encrypted-pdf`
- Repository: https://github.com/borisKP/image-to-encrypted-pdf
- Local workspace: `/Users/liuyingji/Documents/Codex/2026-12-31/https-github-com-boriskp-image-to`
- Product: macOS desktop app that reads images from an archive or folder and creates an encrypted PDF
- Current version: `3.0.0-alpha.4`
- Main UI source: `macos/App.swift`
- Go engine source: `engine/`
- macOS app bundle: `macos/ImageToSecurePDF.app`

## 2. User goal

The user wants a usable macOS application for combining images into an encrypted PDF. The app must work offline, preserve image order, support image transformations, provide useful previews, and generate PDFs with predictable page sizing.

The user wants future AI agents to inspect the existing implementation, find bugs, improve the design, test the software, and provide a rebuilt app.

## 3. Conversation requirements in chronological order

### 3.1 Initial request

- Review the existing GitHub project for improvement opportunities.
- Test the software for bugs.
- Fix problems and provide an updated build.
- Install missing build dependencies when needed.
- Generate an app that the user can inspect.

### 3.2 First feature request

- Improve generation speed.
- Fix the version badge because the displayed version was overflowing or visually wrong.
- Restore the original logo icon.
- Double-clicking an image in the left image list should open a larger image preview.
- Clarify page sizing. The normal mode should use the original image dimensions. A4 should only be used when paper mode is explicitly selected.
- Add per-image rotation controls.
- Add one-click rotation for all images.
- Support selecting multiple images for batch transformations.

### 3.3 Second feature request

- Paper mode was not visible. It must be a visible control in the main UI.
- Keep the right-click menu.
- Add visible checkboxes in the image list for multi-select. Normal macOS Cmd/Shift selection should remain usable.
- When multiple images are selected, the right preview pane should show multiple images.
- Add rotate and mirror buttons in the right preview pane.
- Think through the multi-select design instead of hiding the feature in a context menu.

### 3.4 Latest bug report and redesign request

- Clicking rotate caused the checkboxes or selection to disappear.
- After rotation, the changed image was not shown until the user clicked the image again.
- Multi-image preview looked like a normal rigid grid and left too much black or empty space around images.
- The transformation buttons occupied too much of the preview area.
- The multi-image preview should use a flexible, aspect-ratio-aware layout.
- Transformation buttons should be smaller and moved out of the image display area.

## 4. Current implementation status

### 4.1 UI features already implemented

- Archive or folder source selection.
- Archive password field.
- Image list with drag-to-reorder.
- Visible row checkboxes in the first column.
- Multiple row selection through checkboxes and normal table selection.
- Right-click context menu for reorder, remove, restore, copy path, reveal in Finder, and rotation.
- Double-click opens a large single-image preview window.
- Right preview pane supports single-image preview.
- Right preview pane supports multi-image preview, up to 9 thumbnails.
- Right preview pane has compact transform controls for rotate left, rotate right, horizontal mirror, and vertical mirror.
- Page mode selector in the main form.
- Page modes are `Original size`, `Fit image`, and `Paper`.
- Paper selector includes `A4`, `A5`, `Letter`, and `Legal`.
- Paper selector is enabled when paper mode is selected.
- PDF password field.
- Target size, maximum edge, quality, output path, progress, logs, and queue support.
- English and Chinese UI localization.
- Product icon and localized Finder display names.

### 4.2 Engine features already implemented

- Archive and folder image enumeration.
- JPEG, PNG, GIF, BMP, TIFF, and WebP processing paths where supported by the existing engine.
- EXIF orientation handling.
- Manual rotation values per source image.
- Horizontal and vertical mirror masks per source image.
- `--rotations` and `--mirrors` build arguments.
- Page mode arguments `--page image|fit|paper`.
- Paper argument `--paper A4|A5|Letter|Legal`.
- Faster default worker count, capped for stability.
- JPEG fast path when no transform or resize is required.
- Encrypted PDF output and optional error report.

## 5. Important current code locations

### macOS UI

- `macos/App.swift`
- `ImageItem` stores `rotation` and `mirrorMask`.
- `PreviewGridView` renders multiple thumbnails.
- `AppController` owns table selection, preview processes, transforms, and build arguments.
- `tableView(_:viewFor:row:)` creates the visible checkbox in the `no` column.
- `tableViewSelectionDidChange` refreshes checkbox state and preview.
- `reloadTableKeepingSelection` preserves selected rows when the table reloads.
- `applyPreviewTransform` applies transforms to all selected rows.
- `previewSelected` handles single and multiple preview refreshes.
- `previewMultiple` launches thumbnail helper processes for selected rows.
- `layoutAll` positions the preview toolbar, image area, page mode controls, and output controls.
- `currentBuildArgs` sends page mode, paper, rotations, and mirror masks to the Go helper.

### Go engine

- `engine/engine.go`
- `engine/bridge.go`
- `engine/archive.go`
- `engine/image.go`
- `engine/util.go`
- `engine/pdf.go`
- `engine/engine_test.go`

## 6. Latest fixes already made

### Selection persistence

`NSTableView.reloadData()` clears selection. The transform path now captures the selected row indexes and restores them through `reloadTableKeepingSelection` after reload. This is used for selected-image rotation, mirror transforms, and rotate-all operations.

### Immediate preview refresh

Transform actions call `previewSelected()` immediately after updating the model. The preview process receives the new rotation and mirror values without requiring the user to click the row again.

The current preview image is retained while a transformed thumbnail is being regenerated when the selected row set is unchanged. This avoids a blank preview during the refresh.

### Flexible multi-image layout

`PreviewGridView` now records each image aspect ratio and calculates row heights and widths from those ratios. The layout uses compact gaps and centers rows while preserving image proportions. It avoids forcing every thumbnail into identical square-like boxes.

### Compact transform controls

The four transform controls were moved into the preview header and changed to compact symbols.

- `↶` rotate left
- `↷` rotate right
- `⇋` horizontal mirror
- `⇅` vertical mirror

Tooltips retain localized descriptions.

## 7. Current build and test commands

Run from the project root.

### Go tests

```bash
cd engine
GOCACHE=/tmp/gocache GOPATH=/tmp/gopath \
  /tmp/gotoolchain/go/bin/go test ./...
```

### Swift type check

```bash
swiftc -module-cache-path /tmp/swift-module-cache-new \
  -parse-as-library -typecheck macos/App.swift
```

### Build the app

```bash
GO=/tmp/gotoolchain/go/bin/go \
GOCACHE=/tmp/gocache GOPATH=/tmp/gopath \
GOPROXY=https://goproxy.cn,direct \
./macos/build.sh
```

### End-to-end self-test

The app supports a self-test source directory through environment variables.

```bash
IMGTOPDF_SELFTEST_SRC=/path/to/image-folder \
IMGTOPDF_SELFTEST_OUT=/tmp/selftest.pdf \
macos/ImageToSecurePDF.app/Contents/MacOS/ImageToSecurePDF
```

Expected output contains `SELFTEST PASS` and the generated PDF exists at the requested output path.

## 8. Current output artifacts

- App package: `outputs/ImageToSecurePDF-3.0.0-alpha.4-macos-arm64.zip`
- Source package: `outputs/ImageToSecurePDF-3.0.0-alpha.4-source.zip`
- UI screenshot: `outputs/ImageToSecurePDF-v3.0.0-alpha.4-ui.png`

## 9. Acceptance criteria for the next AI

1. Select several rows with checkboxes. Click rotate or mirror. All selected checkboxes remain selected.
2. After clicking a transform button, the right preview refreshes without clicking a row again.
3. The transformed preview visibly reflects rotation or mirroring.
4. Multi-image preview uses the available preview area efficiently and preserves image aspect ratios.
5. Transform buttons do not cover or consume a large portion of the image area.
6. Selecting a different set of rows clears stale previews and shows only the newly selected set.
7. Right-click operations continue to work.
8. Single-image double-click still opens the larger preview window.
9. Original-size page mode does not silently force A4.
10. Paper mode visibly enables the paper selector and produces the selected paper size.
11. `go test ./...` passes in `engine`.
12. Swift type checking succeeds with only the known existing warnings.
13. The built app opens on macOS and the product icon is present.

## 10. Known caveats and decisions

- Multi-image preview is capped at 9 images to keep the preview usable.
- Preview thumbnails are generated asynchronously by the Go helper. The UI keeps the previous image visible while a same-selection refresh is in progress.
- Existing Swift warnings concern explicit `Selector` construction and deprecated `allowedFileTypes`. They do not currently block the build.
- The app is currently built for Apple Silicon arm64.
- The app is intentionally offline. It does not upload source images.

## 11. Suggested next investigations

- Add an automated UI test that selects multiple rows, rotates them, and asserts selection persistence.
- Add a UI test that compares preview pixel dimensions before and after a 90-degree rotation.
- Consider adding a small loading indicator or per-thumbnail progress state during asynchronous multi-preview refresh.
- Consider exposing a user preference for the maximum number of multi-preview thumbnails.
- Review the visual contrast and accessibility labels for the compact symbol buttons.
