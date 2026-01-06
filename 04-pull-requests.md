# Chương 4: Pull Requests Mastery

<span class="time-badge">⏱️ 30 phút</span> <span class="level-badge level-intermediate">🚀 Intermediate</span>

---

<div class="learning-objectives">

## 🎯 Learning Objectives

Sau chương này, bạn sẽ có thể:

- [ ] Tạo Pull Request từ terminal với nhiều options
- [ ] Sử dụng PR templates hiệu quả
- [ ] Review và approve PRs từ CLI
- [ ] Hiểu và áp dụng các merge strategies
- [ ] Xử lý conflicts và cập nhật PRs
- [ ] Tự động hóa PR workflow

</div>

---

<div class="version-compat">

## ⚠️ Version Compatibility

| Tính năng | gh version | Ghi chú |
|-----------|------------|---------|
| `gh pr create` | 1.0+ | Có từ đầu |
| `gh pr merge --auto` | 2.0+ | Auto-merge khi checks pass |
| `gh pr ready` | 2.5+ | Mark as ready for review |
| `gh pr checks` | 2.0+ | Xem CI/CD status |
| `gh pr comment --edit-last` | 2.35+ | Edit comment cuối |

</div>

---

## Tình huống thực tế

> **Bạn vừa hoàn thành feature** "User Authentication" trên branch `feature/auth`. Bây giờ cần tạo PR, request review từ 2 teammates, đợi CI pass, rồi merge. Tất cả có thể làm trong terminal!

---

## 1. Tạo Pull Request

### Tạo PR cơ bản

```bash
# Từ branch hiện tại, tạo PR vào main
gh pr create

# Interactive mode sẽ hỏi:
# ? Title: Add user authentication
# ? Body: <editor opens>
# ? What's next? Submit
```

### Tạo PR với options đầy đủ

```bash
gh pr create \
  --title "feat: Add user authentication" \
  --body "Implements login, logout, and session management" \
  --base main \
  --head feature/auth \
  --reviewer "teammate1,teammate2" \
  --assignee "@me" \
  --label "feature,auth" \
  --milestone "v1.0"
```

**Giải thích các flags:**

| Flag | Mô tả | Ví dụ |
|------|-------|-------|
| `--title`, `-t` | Tiêu đề PR | `"feat: Add auth"` |
| `--body`, `-b` | Nội dung mô tả | `"Description"` |
| `--base`, `-B` | Branch đích | `main`, `develop` |
| `--head`, `-H` | Branch nguồn | `feature/auth` |
| `--reviewer`, `-r` | Request reviewers | `"user1,user2"` |
| `--assignee`, `-a` | Gán người phụ trách | `"@me"` |
| `--label`, `-l` | Thêm labels | `"bug,urgent"` |
| `--draft`, `-d` | Tạo draft PR | |
| `--fill` | Tự động điền từ commits | |

### Tạo Draft PR

```bash
# Draft PR - chưa sẵn sàng review
gh pr create --draft --title "WIP: New feature"
```

### Tự động điền từ commit messages

```bash
# --fill sẽ lấy title từ commit đầu, body từ các commit messages
gh pr create --fill
```

### Tạo PR với template

```bash
# Nếu repo có PR templates
gh pr create --template feature_request.md
```

### Tạo PR với body từ file

```bash
# Viết description trong file
gh pr create --title "Big feature" --body-file ./pr-description.md
```

---

## 2. Liệt kê và Tìm PRs

### Xem danh sách PRs

```bash
# PRs đang mở
gh pr list

# Output:
# Showing 5 of 12 pull requests in owner/repo
#
# #45  feat: Add authentication    feature/auth    OPEN   2h ago
# #44  fix: Login bug              bugfix/login    OPEN   5h ago
# #43  docs: Update README         docs/readme     DRAFT  1d ago
```

### Lọc PRs

```bash
# PRs của bạn
gh pr list --author "@me"

# PRs cần bạn review
gh pr list --search "review-requested:@me"

# PRs đã merged
gh pr list --state merged

# PRs theo label
gh pr list --label "bug"

# PRs theo base branch
gh pr list --base develop
```

### Xem status tổng quan

```bash
# Xem PRs liên quan đến bạn
gh pr status

# Output:
# Relevant pull requests in owner/repo
#
# Current branch
#   #45  feat: Add authentication [feature/auth]
#        - Checks passing
#        - Approved by teammate1
#
# Created by you
#   #45  feat: Add authentication [feature/auth]
#
# Requesting a code review from you
#   #44  fix: Login bug [bugfix/login]
```

---

## 3. Xem chi tiết PR

### Xem trên terminal

```bash
# Xem PR theo số
gh pr view 45

# Xem PR của branch hiện tại
gh pr view
```

### Xem diff

```bash
# Xem diff của PR
gh pr diff 45

# Xem diff với context
gh pr diff 45 --patch
```

### Xem trên browser

```bash
gh pr view 45 --web
```

### Xem CI/CD checks

```bash
gh pr checks 45

# Output:
# Some checks were not successful
# 0 cancelled, 0 failing, 1 pending, 3 successful, 0 skipped
#
# ✓  build          2m30s  https://github.com/...
# ✓  lint           45s    https://github.com/...
# ✓  test           3m15s  https://github.com/...
# *  deploy-preview pending
```

### Đợi checks hoàn thành

```bash
# Chờ tất cả checks pass (blocking)
gh pr checks 45 --watch

# Chờ và chỉ báo fail nếu check fail
gh pr checks 45 --watch --fail-fast
```

---

## 4. Review Pull Request

### Approve PR

```bash
# Approve PR
gh pr review 45 --approve

# Approve với comment
gh pr review 45 --approve --body "LGTM! Great work on the error handling."
```

### Request changes

```bash
gh pr review 45 --request-changes --body "Please add unit tests for the auth module."
```

### Comment (không approve/request changes)

```bash
gh pr review 45 --comment --body "Nice approach! Have you considered using JWT?"
```

### Review với checklist

```bash
gh pr review 45 --approve --body "
## Review Checklist
- [x] Code follows style guide
- [x] Tests added/updated
- [x] Documentation updated
- [x] No security issues

LGTM! 🚀
"
```

---

## 5. Merge Pull Request

### Merge strategies

```bash
# Merge commit (default)
gh pr merge 45

# Squash merge - gộp tất cả commits thành 1
gh pr merge 45 --squash

# Rebase merge - giữ nguyên commits, rebase lên base
gh pr merge 45 --rebase
```

### So sánh merge strategies

| Strategy | Khi nào dùng | History |
|----------|--------------|---------|
| **Merge** | Muốn giữ nguyên commit history | Có merge commit |
| **Squash** | Nhiều commits nhỏ, muốn gọn | 1 commit |
| **Rebase** | Muốn history linear | Không có merge commit |

### Merge với options

```bash
# Merge và xóa branch
gh pr merge 45 --squash --delete-branch

# Merge với commit message custom
gh pr merge 45 --squash --subject "feat: Add authentication (#45)"

# Auto-merge khi checks pass
gh pr merge 45 --auto --squash
```

### Disable auto-merge

```bash
gh pr merge 45 --disable-auto
```

---

## 6. Cập nhật và Quản lý PR

### Edit PR

```bash
# Sửa title
gh pr edit 45 --title "New title"

# Sửa body
gh pr edit 45 --body "Updated description"

# Thêm reviewers
gh pr edit 45 --add-reviewer "reviewer3"

# Thêm labels
gh pr edit 45 --add-label "needs-testing"
```

### Mark ready for review

```bash
# Convert draft → ready
gh pr ready 45

# Convert ready → draft
gh pr ready 45 --undo
```

### Reopen closed PR

```bash
gh pr reopen 45
```

### Comment trên PR

```bash
# Thêm comment
gh pr comment 45 --body "Updated based on review feedback"

# Edit comment cuối cùng (gh 2.35+)
gh pr comment 45 --edit-last --body "Updated comment"
```

---

## 7. Checkout PR để test local

```bash
# Checkout PR về local
gh pr checkout 45

# Sau khi test, quay lại branch cũ
git checkout -
```

---

## 8. Workflow tự động hóa

### Script tạo PR chuẩn

```bash
#!/bin/bash
# create-pr.sh - Tạo PR với workflow chuẩn

# Lấy branch name
BRANCH=$(git branch --show-current)

# Tạo PR
gh pr create \
  --fill \
  --reviewer "tech-lead,senior-dev" \
  --assignee "@me" \
  --label "needs-review"

# Hiển thị status
gh pr status
```

### Alias hữu ích

```bash
# Thêm vào ~/.bashrc hoặc ~/.zshrc

# Tạo PR nhanh
alias prc='gh pr create --fill'

# Xem PRs cần review
alias prr='gh pr list --search "review-requested:@me"'

# Merge PR hiện tại
alias prm='gh pr merge --squash --delete-branch'

# Checkout PR
alias prco='gh pr checkout'

# Xem checks
alias prc='gh pr checks --watch'
```

---

<div class="case-study">

## 📊 Case Study: Startup TechVN - Tăng tốc PR Workflow

**Tình huống**: Startup TechVN có team 12 developers, trung bình 15-20 PRs/ngày. PR workflow trên web tốn nhiều thời gian.

**Vấn đề cũ**:
- Tạo PR: Mở browser, điền form, copy paste
- Review: Chuyển tab liên tục giữa IDE và browser
- Merge: Đợi CI, refresh trang, click merge

**Quy trình mới với gh CLI**:

```bash
# 1. Hoàn thành code
git add . && git commit -m "feat: Add feature X"
git push -u origin feature/x

# 2. Tạo PR (10 giây)
gh pr create --fill --reviewer "tech-lead" --label "feature"

# 3. Xem diff để tự review trước
gh pr diff

# 4. Đợi CI pass
gh pr checks --watch

# 5. Merge khi approved
gh pr merge --squash --delete-branch
```

**Kết quả sau 2 tháng**:

| Metric | Trước | Sau | Cải thiện |
|--------|-------|-----|-----------|
| Thời gian tạo PR | 3-5 phút | 30 giây | **-88%** |
| Thời gian merge | 2-3 phút | 20 giây | **-87%** |
| PRs merged/ngày | 15 | 25 | **+67%** |
| Context switches | Nhiều | Ít | ⬇️ |
| Developer satisfaction | 6.8/10 | 8.9/10 | **+31%** |

**Bonus - Automation script**:

```bash
#!/bin/bash
# quick-pr.sh - One command PR workflow

set -e

BRANCH=$(git branch --show-current)

echo "🚀 Creating PR from $BRANCH..."

# Push changes
git push -u origin "$BRANCH"

# Create PR
PR_URL=$(gh pr create --fill --reviewer "tech-lead" 2>&1 | tail -1)

echo "✅ PR created: $PR_URL"

# Watch checks
echo "👀 Watching CI checks..."
gh pr checks --watch

echo "🎉 Ready for review!"
```

</div>

---

<div class="exercise">

## ✅ Bài tập thực hành

### Task 1: Tạo và submit PR
Dùng repo `gh-cli-practice`:

```bash
# 1. Tạo branch mới
git checkout -b feature/practice-pr

# 2. Tạo file mới
echo "# Practice" > practice.md
git add . && git commit -m "Add practice file"

# 3. Push và tạo PR
git push -u origin feature/practice-pr
gh pr create --title "Add practice file" --body "Testing PR workflow"
```

- [ ] Tạo branch `feature/practice-pr`
- [ ] Commit một file mới
- [ ] Tạo PR với title và body

### Task 2: Xem và quản lý PR
- [ ] Liệt kê PRs với `gh pr list`
- [ ] Xem chi tiết PR vừa tạo
- [ ] Xem diff của PR
- [ ] Thêm label vào PR

```bash
gh pr list
gh pr view
gh pr diff
gh pr edit --add-label "documentation"
```

### Task 3: Review workflow
- [ ] Xem checks status
- [ ] Comment trên PR
- [ ] Merge PR với squash

```bash
gh pr checks
gh pr comment --body "Self-review passed"
gh pr merge --squash --delete-branch
```

</div>

---

## Bảng tham chiếu nhanh

| Lệnh | Mô tả |
|------|-------|
| `gh pr create` | Tạo PR |
| `gh pr list` | Liệt kê PRs |
| `gh pr view` | Xem chi tiết |
| `gh pr diff` | Xem diff |
| `gh pr checks` | Xem CI status |
| `gh pr review --approve` | Approve PR |
| `gh pr merge --squash` | Squash merge |
| `gh pr checkout` | Checkout PR về local |
| `gh pr edit` | Sửa PR |
| `gh pr ready` | Mark ready for review |

---

**Tiếp theo: [Chương 5: GitHub Actions từ CLI →](05-github-actions.md)**
