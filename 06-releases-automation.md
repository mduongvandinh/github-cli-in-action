# Chương 6: Releases & Automation

<span class="time-badge">⏱️ 25 phút</span> <span class="level-badge level-intermediate">🚀 Intermediate</span>

---

<div class="learning-objectives">

## 🎯 Learning Objectives

Sau chương này, bạn sẽ có thể:

- [ ] Tạo releases với `gh release create`
- [ ] Upload và quản lý release assets
- [ ] Tự động generate release notes
- [ ] Quản lý tags và versions
- [ ] Thiết lập release automation workflow
- [ ] Download releases từ CLI

</div>

---

<div class="version-compat">

## ⚠️ Version Compatibility

| Tính năng | gh version | Ghi chú |
|-----------|------------|---------|
| `gh release create` | 1.0+ | Có từ đầu |
| `--generate-notes` | 2.4+ | Auto changelog |
| `--notes-from-tag` | 2.10+ | Notes từ tag |
| `gh release edit` | 2.5+ | Edit release |
| `--discussion-category` | 2.10+ | Link discussion |

</div>

---

## Tình huống thực tế

> **Đến ngày release** version 2.0 của product. Trước đây bạn phải: tạo tag, viết changelog thủ công, upload build files, publish release. Giờ tất cả có thể tự động trong 1 command!

---

## 1. Tạo Release

### Tạo release cơ bản

```bash
# Tạo release với tag mới
gh release create v1.0.0

# Interactive mode sẽ hỏi:
# ? Title (optional): Version 1.0.0
# ? Release notes: <editor opens>
# ? Is this a prerelease? No
# ? Submit? Publish release
```

### Tạo release với options

```bash
gh release create v1.0.0 \
  --title "Version 1.0.0 - Initial Release" \
  --notes "First stable release with core features" \
  --latest
```

### Tạo release với auto-generated notes

```bash
# Tự động generate changelog từ PRs và commits
gh release create v1.2.0 --generate-notes

# Output notes sẽ bao gồm:
# ## What's Changed
# * feat: Add user authentication by @dev1 in #45
# * fix: Login bug by @dev2 in #46
# * docs: Update README by @dev3 in #47
#
# **Full Changelog**: https://github.com/.../compare/v1.1.0...v1.2.0
```

### Tạo pre-release

```bash
# Alpha release
gh release create v2.0.0-alpha.1 --prerelease --title "v2.0.0 Alpha 1"

# Beta release
gh release create v2.0.0-beta.1 --prerelease --title "v2.0.0 Beta 1"

# Release Candidate
gh release create v2.0.0-rc.1 --prerelease --title "v2.0.0 Release Candidate 1"
```

### Tạo draft release

```bash
# Draft để review trước khi publish
gh release create v1.0.0 --draft --generate-notes
```

### Tạo release với notes từ file

```bash
# Viết release notes trong file
gh release create v1.0.0 --notes-file CHANGELOG.md
```

---

## 2. Upload Release Assets

### Upload khi tạo release

```bash
# Upload files cùng lúc tạo release
gh release create v1.0.0 \
  ./dist/app-linux.tar.gz \
  ./dist/app-macos.tar.gz \
  ./dist/app-windows.zip \
  --title "Version 1.0.0"
```

### Upload với labels

```bash
gh release create v1.0.0 \
  './dist/app-linux.tar.gz#Linux (x64)' \
  './dist/app-macos.tar.gz#macOS (x64)' \
  './dist/app-windows.zip#Windows (x64)' \
  --title "Version 1.0.0"
```

### Upload sau khi tạo release

```bash
# Upload thêm asset vào release đã có
gh release upload v1.0.0 ./dist/checksums.txt
```

### Upload với clobber (overwrite)

```bash
# Ghi đè file đã có
gh release upload v1.0.0 ./dist/app-linux.tar.gz --clobber
```

---

## 3. Liệt kê và Xem Releases

### Liệt kê releases

```bash
gh release list

# Output:
# TITLE            TAG         PUBLISHED      STATUS
# Version 1.2.0    v1.2.0      2 days ago     Latest
# Version 1.1.0    v1.1.0      1 month ago
# Version 1.0.0    v1.0.0      3 months ago
```

### Lọc releases

```bash
# Không bao gồm drafts
gh release list --exclude-drafts

# Không bao gồm pre-releases
gh release list --exclude-pre-releases

# Giới hạn số lượng
gh release list --limit 5
```

### Xem chi tiết release

```bash
gh release view v1.0.0

# Output:
# Version 1.0.0
# dev1 released this 3 months ago
#
# First stable release with core features
#
# Assets
# app-linux.tar.gz   45 MB
# app-macos.tar.gz   42 MB
# app-windows.zip    48 MB
```

### Xem trên browser

```bash
gh release view v1.0.0 --web
```

---

## 4. Download Releases

### Download tất cả assets

```bash
# Download vào thư mục hiện tại
gh release download v1.0.0

# Download vào thư mục cụ thể
gh release download v1.0.0 --dir ./downloads
```

### Download asset cụ thể

```bash
# Download theo tên file
gh release download v1.0.0 --pattern "*.tar.gz"

# Download file cụ thể
gh release download v1.0.0 --pattern "app-linux.tar.gz"
```

### Download latest release

```bash
gh release download --pattern "*.tar.gz"
```

### Download và extract

```bash
# Download và giải nén
gh release download v1.0.0 --pattern "*.tar.gz" --dir /tmp && \
tar -xzf /tmp/*.tar.gz -C ./
```

---

## 5. Edit và Delete Releases

### Edit release

```bash
# Sửa title
gh release edit v1.0.0 --title "New Title"

# Sửa notes
gh release edit v1.0.0 --notes "Updated release notes"

# Đánh dấu là latest
gh release edit v1.0.0 --latest

# Bỏ latest
gh release edit v1.0.0 --latest=false

# Convert draft → published
gh release edit v1.0.0 --draft=false

# Convert published → draft
gh release edit v1.0.0 --draft
```

### Delete release

```bash
# Xóa release (giữ lại tag)
gh release delete v1.0.0

# Xóa release và tag
gh release delete v1.0.0 --cleanup-tag

# Xóa không hỏi confirm
gh release delete v1.0.0 --yes
```

### Delete asset

```bash
gh release delete-asset v1.0.0 app-linux.tar.gz
```

---

## 6. Semantic Versioning Workflow

### Versioning convention

```
MAJOR.MINOR.PATCH[-PRERELEASE]

v1.0.0        - Initial release
v1.0.1        - Bug fixes
v1.1.0        - New features, backward compatible
v2.0.0        - Breaking changes
v2.0.0-alpha.1 - Alpha release
v2.0.0-beta.1  - Beta release
v2.0.0-rc.1    - Release candidate
```

### Script tự động version bump

```bash
#!/bin/bash
# bump-version.sh - Semantic version bumping

CURRENT=$(gh release list --limit 1 --json tagName -q '.[0].tagName')
echo "Current version: $CURRENT"

# Parse version
MAJOR=$(echo $CURRENT | cut -d. -f1 | tr -d 'v')
MINOR=$(echo $CURRENT | cut -d. -f2)
PATCH=$(echo $CURRENT | cut -d. -f3)

case "$1" in
  "major")
    NEW="v$((MAJOR + 1)).0.0"
    ;;
  "minor")
    NEW="v${MAJOR}.$((MINOR + 1)).0"
    ;;
  "patch")
    NEW="v${MAJOR}.${MINOR}.$((PATCH + 1))"
    ;;
  *)
    echo "Usage: bump-version.sh [major|minor|patch]"
    exit 1
    ;;
esac

echo "New version: $NEW"
read -p "Create release $NEW? (y/n) " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
  gh release create "$NEW" --generate-notes
  echo "✅ Released $NEW"
fi
```

---

## 7. Release Automation Pipeline

### GitHub Actions workflow

```yaml
# .github/workflows/release.yml
name: Release

on:
  push:
    tags:
      - 'v*'

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Build
        run: |
          npm ci
          npm run build
          tar -czf dist-linux.tar.gz dist/

      - name: Create Release
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        run: |
          gh release create ${{ github.ref_name }} \
            ./dist-linux.tar.gz \
            --generate-notes
```

### Multi-platform build và release

```yaml
# .github/workflows/release-multi.yml
name: Multi-Platform Release

on:
  push:
    tags:
      - 'v*'

jobs:
  build:
    strategy:
      matrix:
        os: [ubuntu-latest, macos-latest, windows-latest]
        include:
          - os: ubuntu-latest
            artifact: dist-linux.tar.gz
          - os: macos-latest
            artifact: dist-macos.tar.gz
          - os: windows-latest
            artifact: dist-windows.zip

    runs-on: ${{ matrix.os }}
    steps:
      - uses: actions/checkout@v4

      - name: Build
        run: npm ci && npm run build

      - name: Package (Unix)
        if: runner.os != 'Windows'
        run: tar -czf ${{ matrix.artifact }} dist/

      - name: Package (Windows)
        if: runner.os == 'Windows'
        run: Compress-Archive -Path dist/* -DestinationPath ${{ matrix.artifact }}

      - name: Upload artifact
        uses: actions/upload-artifact@v4
        with:
          name: ${{ matrix.artifact }}
          path: ${{ matrix.artifact }}

  release:
    needs: build
    runs-on: ubuntu-latest
    steps:
      - name: Download artifacts
        uses: actions/download-artifact@v4

      - name: Create Release
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        run: |
          gh release create ${{ github.ref_name }} \
            ./dist-linux.tar.gz/dist-linux.tar.gz \
            ./dist-macos.tar.gz/dist-macos.tar.gz \
            ./dist-windows.zip/dist-windows.zip \
            --generate-notes \
            --repo ${{ github.repository }}
```

---

## 8. Release Script hoàn chỉnh

```bash
#!/bin/bash
# release.sh - Complete release workflow

set -e

VERSION=$1

if [ -z "$VERSION" ]; then
  echo "Usage: release.sh v1.2.3"
  exit 1
fi

echo "🚀 Starting release $VERSION..."

# 1. Ensure on main branch
BRANCH=$(git branch --show-current)
if [ "$BRANCH" != "main" ]; then
  echo "❌ Must be on main branch"
  exit 1
fi

# 2. Pull latest
echo "📥 Pulling latest changes..."
git pull origin main

# 3. Run tests
echo "🧪 Running tests..."
npm test

# 4. Build
echo "🔨 Building..."
npm run build

# 5. Create tag
echo "🏷️ Creating tag $VERSION..."
git tag -a "$VERSION" -m "Release $VERSION"
git push origin "$VERSION"

# 6. Create release with auto-generated notes
echo "📦 Creating release..."
gh release create "$VERSION" \
  ./dist/*.tar.gz \
  --generate-notes \
  --title "Release $VERSION"

echo "✅ Release $VERSION complete!"
echo "🔗 View: $(gh release view $VERSION --json url -q '.url')"
```

---

<div class="case-study">

## 📊 Case Study: Open Source Library - Release Process

**Tình huống**: Thư viện open source với 5k+ GitHub stars, release hàng tháng. Maintainer team 3 người, ở 3 timezone khác nhau.

**Quy trình cũ** (thủ công):
1. Viết CHANGELOG thủ công (2-3 giờ)
2. Merge tất cả PRs
3. Tạo tag locally, push lên
4. Vào GitHub web tạo release
5. Upload build artifacts
6. Announce trên Discord/Twitter

**Quy trình mới** (tự động với gh CLI):

```bash
#!/bin/bash
# release-oss.sh

VERSION=$1

# Generate changelog từ PRs
CHANGELOG=$(gh pr list \
  --state merged \
  --search "merged:>$(gh release view --json publishedAt -q '.publishedAt')" \
  --json title,number,author \
  --template '{{range .}}* {{.title}} (#{{.number}}) by @{{.author.login}}{{"\n"}}{{end}}')

# Create release
gh release create "$VERSION" \
  --title "$VERSION" \
  --notes "## What's Changed
$CHANGELOG

**Full Changelog**: $(gh release view --json url -q '.url')...$VERSION"

# Trigger announcement workflow
gh workflow run announce.yml --field version="$VERSION"

echo "✅ Release $VERSION published and announced!"
```

**Kết quả**:

| Metric | Trước | Sau | Cải thiện |
|--------|-------|-----|-----------|
| Thời gian release | 4-5 giờ | 15 phút | **-95%** |
| Lỗi release (thiếu file, sai notes) | 1-2/release | 0 | **-100%** |
| Releases/tháng | 1 | 2-3 | **+150%** |
| Contributor satisfaction | 7/10 | 9.5/10 | **+36%** |

</div>

---

<div class="exercise">

## ✅ Bài tập thực hành

### Task 1: Tạo release đầu tiên
Dùng repo `gh-cli-practice`:

- [ ] Tạo release v0.1.0 với title và notes
- [ ] Dùng `--generate-notes` để xem changelog tự động

```bash
cd gh-cli-practice
gh release create v0.1.0 \
  --title "v0.1.0 - First Release" \
  --generate-notes
```

### Task 2: Upload assets
- [ ] Tạo file README.txt
- [ ] Upload làm release asset
- [ ] Verify asset đã upload

```bash
echo "This is a test release" > README.txt
gh release upload v0.1.0 README.txt
gh release view v0.1.0
```

### Task 3: Tạo pre-release
- [ ] Tạo pre-release v0.2.0-beta.1
- [ ] Verify nó được đánh dấu prerelease

```bash
gh release create v0.2.0-beta.1 \
  --prerelease \
  --title "v0.2.0 Beta 1" \
  --notes "Testing pre-release feature"

gh release list
```

### Task 4: Download release
- [ ] Download release v0.1.0 vào thư mục ./downloads

```bash
mkdir -p downloads
gh release download v0.1.0 --dir ./downloads
ls downloads/
```

</div>

---

## Bảng tham chiếu nhanh

| Lệnh | Mô tả |
|------|-------|
| `gh release create TAG` | Tạo release |
| `gh release create TAG FILE...` | Tạo với assets |
| `gh release create --generate-notes` | Auto changelog |
| `gh release create --draft` | Tạo draft |
| `gh release create --prerelease` | Tạo prerelease |
| `gh release list` | Liệt kê releases |
| `gh release view TAG` | Xem chi tiết |
| `gh release download` | Download assets |
| `gh release upload TAG FILE` | Upload asset |
| `gh release edit TAG` | Sửa release |
| `gh release delete TAG` | Xóa release |

---

**Chúc mừng!** Bạn đã hoàn thành **Phần 2: Intermediate**.

**Tiếp theo: [Chương 7: Enterprise Setup →](07-enterprise-setup.md)**
