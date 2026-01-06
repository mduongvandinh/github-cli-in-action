# Chương 2: Repository cơ bản

<span class="time-badge">⏱️ 25 phút</span> <span class="level-badge level-beginner">🌱 Beginner</span>

---

<div class="learning-objectives">

## 🎯 Learning Objectives

Sau chương này, bạn sẽ có thể:

- [ ] Tạo repository mới từ terminal với `gh repo create`
- [ ] Clone repository về máy với `gh repo clone`
- [ ] Fork repository và đồng bộ với upstream
- [ ] Xem danh sách repositories với `gh repo list`
- [ ] Mở repository trên browser với `gh repo view`

</div>

---

<div class="version-compat">

## ⚠️ Version Compatibility

| Tính năng | gh version | Ghi chú |
|-----------|------------|---------|
| `gh repo create` | 1.0+ | Có từ đầu |
| `gh repo clone` | 1.0+ | Có từ đầu |
| `gh repo fork --clone` | 2.0+ | Tự động clone sau fork |
| `gh repo sync` | 2.24+ | Sync fork với upstream |
| `gh repo archive` | 2.4+ | Archive repo |

</div>

---

## Tình huống thực tế

> **Ngày đầu tiên ở công ty**, team lead giao cho bạn 3 việc:
> 1. Tạo một repo mới cho project cá nhân
> 2. Clone các repo hiện có của team
> 3. Fork một open source library để contribute
>
> Trước đây bạn phải mở browser, click nhiều lần. Giờ thì không cần nữa!

---

## 1. Tạo Repository mới

### Tạo repo công khai

```bash
# Tạo repo với tên, từ thư mục hiện tại
gh repo create my-awesome-project --public

# Output:
# ✓ Created repository your-username/my-awesome-project on GitHub
# ? Clone the new repository locally? (Y/n)
```

### Tạo repo riêng tư

```bash
gh repo create my-private-project --private
```

### Tạo repo với đầy đủ options

```bash
gh repo create my-project \
  --public \
  --description "My awesome project" \
  --license mit \
  --gitignore Node \
  --clone
```

**Giải thích các flags:**

| Flag | Mô tả | Ví dụ |
|------|-------|-------|
| `--public` | Repo công khai | |
| `--private` | Repo riêng tư | |
| `--description` | Mô tả ngắn | `"My project"` |
| `--license` | Thêm license | `mit`, `apache-2.0`, `gpl-3.0` |
| `--gitignore` | Thêm .gitignore | `Node`, `Python`, `Go` |
| `--clone` | Clone về máy ngay | |
| `--source` | Từ thư mục có sẵn | `--source .` |

### Tạo repo từ thư mục code có sẵn

```bash
# Bạn đã có code trong thư mục local
cd my-existing-project

# Tạo repo và push code lên
gh repo create --source . --public --push
```

> **Tip**: Flag `--push` sẽ tự động push code hiện tại lên repo mới.

---

## 2. Clone Repository

### Clone repo của bạn

```bash
# Clone bằng tên repo (gh tự thêm username)
gh repo clone my-project

# Clone với đường dẫn đầy đủ
gh repo clone your-username/my-project
```

### Clone repo của người khác

```bash
# Clone repo public
gh repo clone facebook/react

# Clone vào thư mục cụ thể
gh repo clone facebook/react ./my-react-folder
```

### So sánh với git clone

| Cách | Command |
|------|---------|
| **git clone** | `git clone https://github.com/owner/repo.git` |
| **gh repo clone** | `gh repo clone owner/repo` |

> **Lợi ích của gh**: Không cần nhớ URL đầy đủ, tự động dùng protocol đã cấu hình (HTTPS/SSH)

---

## 3. Fork Repository

### Fork và clone trong một lệnh

```bash
# Fork repo về account của bạn và clone về máy
gh repo fork facebook/react --clone
```

**Output:**

```
✓ Created fork your-username/react
✓ Cloned fork
```

### Chỉ fork, không clone

```bash
gh repo fork facebook/react
```

### Đồng bộ fork với upstream

```bash
# Vào thư mục repo đã fork
cd react

# Sync với repo gốc
gh repo sync

# Output:
# ✓ Synced the "main" branch from facebook/react to local repository
```

> **Quan trọng**: `gh repo sync` giúp bạn cập nhật fork mà không cần nhớ các lệnh git phức tạp như `git fetch upstream && git merge upstream/main`

---

## 4. Xem danh sách Repositories

### Xem repos của bạn

```bash
# Liệt kê tất cả repos
gh repo list

# Output:
# your-username/project-a    My first project        public   1h
# your-username/project-b    Backend service         private  2d
# your-username/project-c                            public   1w
```

### Xem repos của organization

```bash
gh repo list my-company
```

### Lọc và giới hạn kết quả

```bash
# Chỉ xem public repos
gh repo list --public

# Chỉ xem private repos
gh repo list --private

# Giới hạn số lượng
gh repo list --limit 10

# Sắp xếp theo stars
gh repo list --sort stars

# Lọc theo ngôn ngữ
gh repo list --language javascript
```

### Output format khác

```bash
# JSON format (hữu ích cho scripting)
gh repo list --json name,description,isPrivate

# Output:
# [
#   {"name": "project-a", "description": "My first project", "isPrivate": false},
#   {"name": "project-b", "description": "Backend service", "isPrivate": true}
# ]
```

---

## 5. Xem thông tin Repository

### Xem trên terminal

```bash
# Xem repo hiện tại
gh repo view

# Xem repo cụ thể
gh repo view facebook/react
```

**Output:**

```
facebook/react
The library for web and native user interfaces

  React is a JavaScript library for building user interfaces.

  - https://react.dev/

  Stars: 220,000
  Forks: 45,000
  Open issues: 1,200

  View this repository on GitHub: https://github.com/facebook/react
```

### Mở trên browser

```bash
# Mở repo hiện tại trên browser
gh repo view --web

# Hoặc viết tắt
gh repo view -w
```

### Xem README

```bash
gh repo view facebook/react --readme
```

---

## 6. Các thao tác khác

### Rename repository

```bash
gh repo rename new-name
```

### Archive repository

```bash
gh repo archive my-old-project
```

### Delete repository

```bash
# Cẩn thận! Không thể hoàn tác
gh repo delete my-project --yes
```

### Edit repository settings

```bash
# Thay đổi visibility
gh repo edit --visibility private

# Thêm topics
gh repo edit --add-topic javascript,react,frontend

# Thay đổi description
gh repo edit --description "New description here"
```

---

<div class="case-study">

## 📊 Case Study: Agency XYZ - Quản lý 50+ client repos

**Tình huống**: Agency XYZ quản lý 50+ repositories cho các client khác nhau. Mỗi khi có developer mới, họ mất cả ngày để clone tất cả repos cần thiết.

**Vấn đề cũ**:
- Mở browser, tìm từng repo, copy URL
- Clone từng cái một
- Thường xuyên quên repo nào đó
- Thời gian: 2-3 giờ cho developer mới

**Giải pháp với gh CLI**:

```bash
#!/bin/bash
# setup-repos.sh

ORG="agency-xyz"

echo "🔄 Đang clone tất cả repos của $ORG..."

# Clone tất cả repos
gh repo list $ORG --limit 100 --json name -q '.[].name' | while read repo; do
  if [ ! -d "$repo" ]; then
    echo "📦 Cloning $repo..."
    gh repo clone "$ORG/$repo"
  else
    echo "✅ $repo đã tồn tại"
  fi
done

echo "🎉 Hoàn tất!"
```

**Kết quả**:

| Metric | Trước | Sau | Cải thiện |
|--------|-------|-----|-----------|
| Setup time | 2-3 giờ | 15 phút | **-90%** |
| Repos bị bỏ sót | 3-5 repos | 0 | **-100%** |
| Developer frustration | Cao | Thấp | ⬇️ |

</div>

---

<div class="exercise">

## ✅ Bài tập thực hành

### Task 1: Tạo repository mới
- [ ] Tạo một repo public tên `gh-cli-practice`
- [ ] Thêm description: "Learning GitHub CLI"
- [ ] Thêm license MIT và .gitignore cho Node
- [ ] Clone về máy

```bash
# Gợi ý
gh repo create gh-cli-practice --public --description "Learning GitHub CLI" --license mit --gitignore Node --clone
```

### Task 2: Fork một repo
- [ ] Fork repo `octocat/Hello-World`
- [ ] Clone fork về máy
- [ ] Sync với upstream

```bash
# Gợi ý
gh repo fork octocat/Hello-World --clone
cd Hello-World
gh repo sync
```

### Task 3: Khám phá repos
- [ ] Liệt kê 5 repos gần đây của bạn
- [ ] Xem thông tin chi tiết của một repo
- [ ] Mở repo trên browser

```bash
# Gợi ý
gh repo list --limit 5
gh repo view your-username/gh-cli-practice
gh repo view -w
```

</div>

---

## Bảng tham chiếu nhanh

| Lệnh | Mô tả |
|------|-------|
| `gh repo create NAME` | Tạo repo mới |
| `gh repo clone REPO` | Clone repo |
| `gh repo fork REPO` | Fork repo |
| `gh repo sync` | Sync fork với upstream |
| `gh repo list` | Liệt kê repos |
| `gh repo view` | Xem thông tin repo |
| `gh repo view -w` | Mở trên browser |
| `gh repo edit` | Sửa settings |
| `gh repo delete` | Xóa repo |

---

**Tiếp theo: [Chương 3: Issues workflow →](03-issues-workflow.md)**
