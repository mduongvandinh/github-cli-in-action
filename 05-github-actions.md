# Chương 5: GitHub Actions từ CLI

<span class="time-badge">⏱️ 30 phút</span> <span class="level-badge level-intermediate">🚀 Intermediate</span>

---

<div class="learning-objectives">

## 🎯 Learning Objectives

Sau chương này, bạn sẽ có thể:

- [ ] Liệt kê và xem workflow runs với `gh run`
- [ ] Trigger workflows thủ công từ terminal
- [ ] Xem logs và debug failed runs
- [ ] Download artifacts từ workflow
- [ ] Quản lý workflow files với `gh workflow`
- [ ] Tích hợp CI/CD vào daily workflow

</div>

---

<div class="version-compat">

## ⚠️ Version Compatibility

| Tính năng | gh version | Ghi chú |
|-----------|------------|---------|
| `gh run list` | 1.9+ | Liệt kê runs |
| `gh run view` | 1.9+ | Xem chi tiết |
| `gh run watch` | 1.9+ | Watch realtime |
| `gh workflow run` | 1.9+ | Trigger workflow |
| `gh run rerun` | 2.0+ | Rerun failed jobs |
| `gh run cancel` | 2.4+ | Cancel running workflow |
| `gh cache` | 2.32+ | Quản lý cache |

</div>

---

## Tình huống thực tế

> **CI/CD pipeline bị fail** lúc 11h đêm. Thay vì mở browser, navigate qua nhiều trang để xem logs, bạn có thể debug ngay từ terminal, rerun workflow, và đi ngủ trong vòng 5 phút.

---

## 1. Xem Workflow Runs

### Liệt kê runs gần đây

```bash
gh run list

# Output:
# STATUS  TITLE                    WORKFLOW   BRANCH    EVENT  ID          ELAPSED  AGE
# ✓       feat: Add auth           CI         main      push   1234567890  3m45s    2h
# X       fix: Login bug           CI         bugfix    push   1234567889  1m20s    5h
# ✓       Update dependencies      CI         main      push   1234567888  4m12s    1d
# *       WIP: New feature         CI         feature   push   1234567887  running  5m
```

**Ý nghĩa icons:**
- `✓` = Success (xanh)
- `X` = Failed (đỏ)
- `*` = In progress (vàng)
- `-` = Cancelled

### Lọc runs

```bash
# Theo workflow
gh run list --workflow "CI"

# Theo branch
gh run list --branch main

# Theo status
gh run list --status failure

# Theo user
gh run list --user "@me"

# Theo event
gh run list --event pull_request

# Giới hạn số lượng
gh run list --limit 5
```

### Output JSON

```bash
gh run list --json status,name,conclusion,url
```

---

## 2. Xem Chi tiết Run

### Xem thông tin run

```bash
# Xem theo run ID
gh run view 1234567890

# Output:
# ✓ main CI · 1234567890
# Triggered via push about 2 hours ago
#
# JOBS
# ✓ build in 2m30s (ID 12345)
# ✓ test in 3m15s (ID 12346)
# ✓ deploy in 1m45s (ID 12347)
#
# ARTIFACTS
# coverage-report (1.2 MB)
# build-output (45 MB)
```

### Xem logs của run

```bash
# Xem logs
gh run view 1234567890 --log

# Xem logs của job cụ thể
gh run view 1234567890 --job 12345 --log

# Xem failed logs only
gh run view 1234567890 --log-failed
```

### Xem trên browser

```bash
gh run view 1234567890 --web
```

### Watch run realtime

```bash
# Theo dõi run đang chạy
gh run watch 1234567890

# Exit khi hoàn thành
gh run watch 1234567890 --exit-status
```

---

## 3. Trigger Workflows

### Trigger workflow dispatch

```bash
# Trigger workflow bằng tên file
gh workflow run deploy.yml

# Trigger với inputs
gh workflow run deploy.yml \
  --field environment=production \
  --field version=1.2.3

# Trigger với ref cụ thể
gh workflow run deploy.yml --ref feature/new-deploy
```

### Yêu cầu trong workflow file

Workflow cần có `workflow_dispatch` trigger:

```yaml
# .github/workflows/deploy.yml
name: Deploy

on:
  workflow_dispatch:
    inputs:
      environment:
        description: 'Deployment environment'
        required: true
        default: 'staging'
        type: choice
        options:
          - staging
          - production
      version:
        description: 'Version to deploy'
        required: true

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - name: Deploy to ${{ inputs.environment }}
        run: echo "Deploying ${{ inputs.version }} to ${{ inputs.environment }}"
```

### Trigger và watch

```bash
# Trigger và đợi kết quả
gh workflow run deploy.yml --field environment=staging && \
gh run watch $(gh run list --workflow deploy.yml --limit 1 --json databaseId -q '.[0].databaseId')
```

---

## 4. Rerun và Cancel

### Rerun failed run

```bash
# Rerun toàn bộ workflow
gh run rerun 1234567890

# Chỉ rerun failed jobs
gh run rerun 1234567890 --failed

# Rerun job cụ thể
gh run rerun 1234567890 --job 12345
```

### Rerun với debug logging

```bash
gh run rerun 1234567890 --debug
```

### Cancel running workflow

```bash
gh run cancel 1234567890
```

---

## 5. Download Artifacts

### Liệt kê artifacts

```bash
gh run view 1234567890

# Trong output sẽ có phần ARTIFACTS
```

### Download artifacts

```bash
# Download tất cả artifacts
gh run download 1234567890

# Download artifact cụ thể
gh run download 1234567890 --name coverage-report

# Download vào thư mục cụ thể
gh run download 1234567890 --dir ./artifacts
```

### Script download artifacts tự động

```bash
#!/bin/bash
# download-latest-artifacts.sh

RUN_ID=$(gh run list --workflow "CI" --status success --limit 1 --json databaseId -q '.[0].databaseId')

echo "Downloading artifacts from run $RUN_ID..."
gh run download "$RUN_ID" --dir ./latest-artifacts

echo "✅ Done! Artifacts saved to ./latest-artifacts"
```

---

## 6. Quản lý Workflows

### Liệt kê workflows

```bash
gh workflow list

# Output:
# NAME                STATE    ID
# CI                  active   12345678
# Deploy              active   12345679
# Release             disabled 12345680
```

### Enable/Disable workflow

```bash
# Disable workflow
gh workflow disable "Release"

# Enable workflow
gh workflow enable "Release"
```

### Xem workflow file

```bash
gh workflow view "CI"

# Xem trên browser
gh workflow view "CI" --web
```

---

## 7. Quản lý Cache (gh 2.32+)

### Liệt kê cache

```bash
gh cache list

# Output:
# ID        KEY                        SIZE    CREATED
# 12345     npm-Linux-abc123           150 MB  2h ago
# 12346     pip-Linux-def456           45 MB   1d ago
```

### Xóa cache

```bash
# Xóa cache cụ thể
gh cache delete 12345

# Xóa tất cả cache
gh cache delete --all
```

---

## 8. Quản lý Variables & Secrets

### Variables

```bash
# Liệt kê variables
gh variable list

# Tạo variable
gh variable set MY_VAR --body "my value"

# Tạo từ file
gh variable set CONFIG --body "$(cat config.json)"

# Xóa variable
gh variable delete MY_VAR
```

### Secrets

```bash
# Liệt kê secrets (chỉ thấy tên, không thấy giá trị)
gh secret list

# Tạo secret
gh secret set API_KEY

# Tạo từ file
gh secret set CREDENTIALS < credentials.json

# Xóa secret
gh secret delete API_KEY
```

---

## 9. Workflow thực tế

### Script CI/CD helper

```bash
#!/bin/bash
# ci-helper.sh - CI/CD commands

case "$1" in
  "status")
    echo "📊 Recent CI runs:"
    gh run list --limit 5
    ;;
  "watch")
    echo "👀 Watching latest run..."
    gh run watch $(gh run list --limit 1 --json databaseId -q '.[0].databaseId')
    ;;
  "logs")
    echo "📜 Latest run logs:"
    gh run view --log
    ;;
  "failed")
    echo "❌ Failed runs:"
    gh run list --status failure --limit 5
    ;;
  "rerun")
    echo "🔄 Rerunning latest failed..."
    gh run rerun $(gh run list --status failure --limit 1 --json databaseId -q '.[0].databaseId') --failed
    ;;
  "deploy")
    echo "🚀 Triggering deploy to $2..."
    gh workflow run deploy.yml --field environment="$2"
    ;;
  *)
    echo "Usage: ci-helper.sh [status|watch|logs|failed|rerun|deploy ENV]"
    ;;
esac
```

### Aliases hữu ích

```bash
# Thêm vào ~/.bashrc hoặc ~/.zshrc

# Xem CI status
alias ci='gh run list --limit 5'

# Watch CI
alias ciw='gh run watch'

# Xem logs
alias cil='gh run view --log'

# Rerun failed
alias cir='gh run rerun --failed'

# Deploy staging
alias deploy-stg='gh workflow run deploy.yml --field environment=staging'

# Deploy production
alias deploy-prod='gh workflow run deploy.yml --field environment=production'
```

---

<div class="case-study">

## 📊 Case Study: E-commerce Platform - CI/CD Optimization

**Tình huống**: E-commerce platform với 20 developers, CI/CD chạy 50-100 lần/ngày. Việc monitor và debug CI trên web tốn nhiều thời gian.

**Vấn đề cũ**:
- Check CI status: Mở browser, vào repo, click Actions
- Debug failed: Click vào run, scroll tìm error
- Rerun: Refresh trang, click rerun, đợi
- Deploy: Mở GitHub, trigger workflow, đợi

**Workflow mới với gh CLI**:

```bash
# Morning routine - check overnight failures
gh run list --status failure --limit 10

# Quick debug
gh run view --log-failed

# Rerun nếu là flaky test
gh run rerun --failed

# Deploy sau khi fix
gh workflow run deploy.yml --field environment=staging
gh run watch

# Verify on production
gh workflow run deploy.yml --field environment=production
```

**Dashboard script**:

```bash
#!/bin/bash
# ci-dashboard.sh - Morning CI dashboard

echo "═══════════════════════════════════════"
echo "   CI/CD Dashboard - $(date '+%Y-%m-%d %H:%M')"
echo "═══════════════════════════════════════"

echo ""
echo "📊 Last 24h Summary:"
echo "-------------------"
SUCCESS=$(gh run list --limit 100 --json conclusion -q '[.[] | select(.conclusion=="success")] | length')
FAILED=$(gh run list --limit 100 --json conclusion -q '[.[] | select(.conclusion=="failure")] | length')
echo "✅ Success: $SUCCESS"
echo "❌ Failed: $FAILED"

echo ""
echo "❌ Recent Failures:"
echo "-------------------"
gh run list --status failure --limit 5

echo ""
echo "⏳ Currently Running:"
echo "-------------------"
gh run list --status in_progress

echo ""
echo "═══════════════════════════════════════"
```

**Kết quả sau 3 tháng**:

| Metric | Trước | Sau | Cải thiện |
|--------|-------|-----|-----------|
| Thời gian check CI | 2-3 phút | 10 giây | **-94%** |
| Thời gian debug | 10-15 phút | 2-3 phút | **-80%** |
| MTTR (Mean Time to Recovery) | 45 phút | 15 phút | **-67%** |
| Context switches/ngày | 50+ | 15 | **-70%** |

</div>

---

<div class="exercise">

## ✅ Bài tập thực hành

### Task 1: Xem workflow runs
- [ ] Liệt kê 5 runs gần nhất với `gh run list --limit 5`
- [ ] Xem chi tiết run mới nhất
- [ ] Xem logs của run đó

```bash
gh run list --limit 5
gh run view
gh run view --log
```

### Task 2: Tạo workflow và trigger
Tạo file `.github/workflows/hello.yml`:

```yaml
name: Hello World

on:
  workflow_dispatch:
    inputs:
      name:
        description: 'Your name'
        required: true
        default: 'World'

jobs:
  greet:
    runs-on: ubuntu-latest
    steps:
      - name: Greet
        run: echo "Hello, ${{ inputs.name }}!"
```

- [ ] Commit và push workflow file
- [ ] Trigger workflow với input
- [ ] Watch run hoàn thành

```bash
git add .github/workflows/hello.yml
git commit -m "Add hello workflow"
git push

gh workflow run hello.yml --field name="GitHub CLI"
gh run watch
```

### Task 3: Debug workflow
- [ ] Tìm failed runs (nếu có)
- [ ] Xem failed logs
- [ ] Thử rerun

```bash
gh run list --status failure
gh run view --log-failed
gh run rerun --failed
```

</div>

---

## Bảng tham chiếu nhanh

| Lệnh | Mô tả |
|------|-------|
| `gh run list` | Liệt kê runs |
| `gh run view` | Xem chi tiết |
| `gh run view --log` | Xem logs |
| `gh run watch` | Watch realtime |
| `gh run rerun` | Rerun workflow |
| `gh run cancel` | Cancel workflow |
| `gh run download` | Download artifacts |
| `gh workflow list` | Liệt kê workflows |
| `gh workflow run` | Trigger workflow |
| `gh workflow enable/disable` | Enable/disable workflow |
| `gh secret list/set` | Quản lý secrets |
| `gh variable list/set` | Quản lý variables |

---

**Tiếp theo: [Chương 6: Releases & Automation →](06-releases-automation.md)**
