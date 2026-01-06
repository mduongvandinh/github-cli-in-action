# Chương 3: Issues Workflow

<span class="time-badge">⏱️ 25 phút</span> <span class="level-badge level-beginner">🌱 Beginner</span>

---

<div class="learning-objectives">

## 🎯 Learning Objectives

Sau chương này, bạn sẽ có thể:

- [ ] Tạo issue mới với `gh issue create`
- [ ] Liệt kê và lọc issues với `gh issue list`
- [ ] Xem chi tiết issue với `gh issue view`
- [ ] Gán labels, assignees, và milestones
- [ ] Đóng và reopen issues
- [ ] Sử dụng issue templates

</div>

---

<div class="version-compat">

## ⚠️ Version Compatibility

| Tính năng | gh version | Ghi chú |
|-----------|------------|---------|
| `gh issue create` | 1.0+ | Có từ đầu |
| `gh issue list` | 1.0+ | Có từ đầu |
| `gh issue edit` | 2.0+ | Sửa issue |
| `gh issue develop` | 2.22+ | Tạo branch từ issue |
| `gh issue pin` | 2.30+ | Ghim issue |

</div>

---

## Tình huống thực tế

> **Sáng thứ Hai**, bạn mở Slack và thấy 5 tin nhắn về bugs từ QA team. Thay vì mở browser, navigate đến repo, click "New Issue" cho từng cái, bạn có thể tạo tất cả ngay từ terminal trong vài phút.

---

## 1. Tạo Issue mới

### Tạo issue cơ bản

```bash
# Tạo issue với title
gh issue create --title "Fix login button not working"
```

### Tạo issue với đầy đủ thông tin

```bash
gh issue create \
  --title "Bug: Login button not responding" \
  --body "When clicking the login button, nothing happens. Console shows no errors." \
  --label "bug,priority:high" \
  --assignee "@me" \
  --milestone "v1.0"
```

**Giải thích các flags:**

| Flag | Mô tả | Ví dụ |
|------|-------|-------|
| `--title`, `-t` | Tiêu đề issue | `"Fix bug"` |
| `--body`, `-b` | Nội dung chi tiết | `"Description here"` |
| `--label`, `-l` | Gán labels | `"bug,urgent"` |
| `--assignee`, `-a` | Gán người xử lý | `"username"` hoặc `"@me"` |
| `--milestone`, `-m` | Gán milestone | `"v1.0"` |
| `--project`, `-p` | Thêm vào project | `"Sprint 1"` |

### Tạo issue với editor (viết body dài)

```bash
# Mở editor để viết nội dung chi tiết
gh issue create --title "Feature request: Dark mode" --editor
```

> **Tip**: Editor mặc định được cấu hình ở Chương 1 với `gh config set editor`

### Tạo issue từ file template

```bash
# Nếu repo có issue templates
gh issue create --template bug_report.md
```

---

## 2. Liệt kê Issues

### Xem tất cả issues mở

```bash
gh issue list

# Output:
# Showing 10 of 25 issues in owner/repo
#
# #123  Bug: Login not working    bug, priority:high    about 2 hours ago
# #122  Add dark mode             enhancement           about 5 hours ago
# #121  Update documentation      docs                  about 1 day ago
```

### Lọc theo trạng thái

```bash
# Issues đang mở (mặc định)
gh issue list --state open

# Issues đã đóng
gh issue list --state closed

# Tất cả issues
gh issue list --state all
```

### Lọc theo label

```bash
# Issues có label "bug"
gh issue list --label "bug"

# Issues có nhiều labels
gh issue list --label "bug" --label "priority:high"
```

### Lọc theo assignee

```bash
# Issues được gán cho bạn
gh issue list --assignee "@me"

# Issues được gán cho người khác
gh issue list --assignee "teammate-username"
```

### Lọc theo author

```bash
# Issues bạn tạo
gh issue list --author "@me"
```

### Tìm kiếm issues

```bash
# Tìm theo từ khóa
gh issue list --search "login bug"

# Kết hợp với filters
gh issue list --search "authentication" --label "bug" --state open
```

### Output format khác

```bash
# JSON format
gh issue list --json number,title,labels,assignees

# Chỉ lấy số issue
gh issue list --json number -q '.[].number'
```

---

## 3. Xem chi tiết Issue

### Xem trên terminal

```bash
# Xem issue theo số
gh issue view 123

# Output:
# Bug: Login not working #123
# Open • username opened about 2 hours ago • 3 comments
#
# Labels: bug, priority:high
# Assignees: you
# Milestone: v1.0
#
#   When clicking the login button, nothing happens.
#
#   Steps to reproduce:
#   1. Go to /login
#   2. Enter credentials
#   3. Click "Login"
#
#   Expected: Redirect to dashboard
#   Actual: Nothing happens
```

### Xem trên browser

```bash
gh issue view 123 --web
```

### Xem comments

```bash
gh issue view 123 --comments
```

---

## 4. Sửa Issue

### Thêm/xóa labels

```bash
# Thêm label
gh issue edit 123 --add-label "in-progress"

# Xóa label
gh issue edit 123 --remove-label "needs-triage"
```

### Thay đổi assignee

```bash
# Gán cho bạn
gh issue edit 123 --add-assignee "@me"

# Gán cho người khác
gh issue edit 123 --add-assignee "teammate"

# Bỏ assignee
gh issue edit 123 --remove-assignee "teammate"
```

### Sửa title và body

```bash
# Sửa title
gh issue edit 123 --title "New title here"

# Sửa body
gh issue edit 123 --body "Updated description"

# Mở editor để sửa
gh issue edit 123 --editor
```

### Thêm vào milestone/project

```bash
gh issue edit 123 --milestone "v1.0"
gh issue edit 123 --project "Sprint 1"
```

---

## 5. Đóng và Reopen Issue

### Đóng issue

```bash
# Đóng với comment
gh issue close 123 --comment "Fixed in PR #456"

# Đóng không comment
gh issue close 123
```

### Reopen issue

```bash
gh issue reopen 123

# Reopen với comment
gh issue reopen 123 --comment "Need to revisit this"
```

---

## 6. Comment trên Issue

### Thêm comment

```bash
# Comment ngắn
gh issue comment 123 --body "I'm looking into this"

# Comment với editor
gh issue comment 123 --editor
```

### Workflow phổ biến

```bash
# 1. Nhận issue
gh issue edit 123 --add-assignee "@me" --add-label "in-progress"

# 2. Comment cập nhật
gh issue comment 123 --body "Started working on this. ETA: 2 hours"

# 3. Đóng khi xong
gh issue close 123 --comment "Fixed in commit abc123"
```

---

## 7. Tạo Branch từ Issue

```bash
# Tạo branch liên kết với issue
gh issue develop 123

# Tạo với tên branch custom
gh issue develop 123 --name "fix-login-bug"

# Tạo và checkout luôn
gh issue develop 123 --checkout
```

> **Lợi ích**: Branch được liên kết với issue, PR tạo từ branch này sẽ tự động reference issue.

---

## 8. Ghim Issue quan trọng

```bash
# Ghim issue (hiển thị đầu danh sách)
gh issue pin 123

# Bỏ ghim
gh issue unpin 123
```

---

<div class="case-study">

## 📊 Case Study: Team Backend - Quản lý Bug Reports

**Tình huống**: Team Backend 8 người nhận trung bình 20 bug reports/ngày từ QA và Customer Support.

**Quy trình cũ** (Web-based):
1. Mở email/Slack → Đọc bug report
2. Mở browser → Navigate đến repo
3. Click "New Issue" → Điền form
4. Copy paste thông tin từ email
5. Gán labels, assignee thủ công

**Thời gian trung bình**: 5-7 phút/issue

**Quy trình mới** (gh CLI):

```bash
#!/bin/bash
# create-bug.sh - Script tạo bug nhanh

read -p "Bug title: " title
read -p "Severity (low/medium/high/critical): " severity
read -p "Assignee (username): " assignee

gh issue create \
  --title "Bug: $title" \
  --label "bug,severity:$severity" \
  --assignee "$assignee" \
  --editor

echo "✅ Issue created!"
```

**Thời gian mới**: 1-2 phút/issue

**Kết quả sau 1 tháng**:

| Metric | Trước | Sau | Cải thiện |
|--------|-------|-----|-----------|
| Thời gian tạo issue | 5-7 phút | 1-2 phút | **-71%** |
| Issues tạo/ngày | 20 | 20 | - |
| Thời gian tiết kiệm/ngày | - | 80-100 phút | **🎉** |
| Issues bị thiếu thông tin | 30% | 5% | **-83%** |

**Bonus**: Team tạo thêm alias

```bash
# Thêm vào ~/.bashrc hoặc ~/.zshrc
alias bug='gh issue create --label "bug" --assignee "@me" --editor'
alias mytasks='gh issue list --assignee "@me" --state open'
```

</div>

---

<div class="exercise">

## ✅ Bài tập thực hành

### Task 1: Tạo issues
Vào repo `gh-cli-practice` bạn tạo ở Chương 2:

- [ ] Tạo issue "Setup project structure" với label `enhancement`
- [ ] Tạo issue "Add README documentation" với label `docs`, gán cho `@me`
- [ ] Tạo issue "Bug: Sample bug for testing" với labels `bug,priority:low`

```bash
# Gợi ý
cd gh-cli-practice
gh issue create -t "Setup project structure" -l "enhancement"
gh issue create -t "Add README documentation" -l "docs" -a "@me"
gh issue create -t "Bug: Sample bug for testing" -l "bug,priority:low"
```

### Task 2: Quản lý issues
- [ ] Liệt kê tất cả issues
- [ ] Xem chi tiết issue #1
- [ ] Thêm comment vào issue #1
- [ ] Thêm label `in-progress` vào issue #1

```bash
gh issue list
gh issue view 1
gh issue comment 1 --body "Starting to work on this"
gh issue edit 1 --add-label "in-progress"
```

### Task 3: Đóng issues
- [ ] Đóng issue #3 với comment "Won't fix - test issue"
- [ ] Liệt kê issues đã đóng để verify

```bash
gh issue close 3 --comment "Won't fix - test issue"
gh issue list --state closed
```

</div>

---

## Bảng tham chiếu nhanh

| Lệnh | Mô tả |
|------|-------|
| `gh issue create` | Tạo issue mới |
| `gh issue list` | Liệt kê issues |
| `gh issue view NUMBER` | Xem chi tiết |
| `gh issue view NUMBER -w` | Mở trên browser |
| `gh issue edit NUMBER` | Sửa issue |
| `gh issue close NUMBER` | Đóng issue |
| `gh issue reopen NUMBER` | Mở lại issue |
| `gh issue comment NUMBER` | Thêm comment |
| `gh issue develop NUMBER` | Tạo branch từ issue |
| `gh issue pin NUMBER` | Ghim issue |

### Filters phổ biến

| Filter | Ví dụ |
|--------|-------|
| `--state` | `open`, `closed`, `all` |
| `--label` | `"bug"`, `"priority:high"` |
| `--assignee` | `"@me"`, `"username"` |
| `--author` | `"@me"` |
| `--search` | `"keyword"` |
| `--milestone` | `"v1.0"` |

---

**Chúc mừng!** Bạn đã hoàn thành **Phần 1: Nền tảng**.

**Tiếp theo: [Chương 4: Pull Requests mastery →](04-pull-requests.md)**
