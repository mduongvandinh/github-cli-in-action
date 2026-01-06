# Chương 1: Cài đặt & Xác thực

<span class="time-badge">⏱️ 20 phút</span> <span class="level-badge level-beginner">🌱 Beginner</span>

---

<div class="learning-objectives">

## 🎯 Learning Objectives

Sau chương này, bạn sẽ có thể:

- [ ] Cài đặt GitHub CLI trên hệ điều hành của mình
- [ ] Hiểu sự khác biệt giữa xác thực HTTPS và SSH
- [ ] Hoàn thành đăng nhập với `gh auth login`
- [ ] Kiểm tra trạng thái kết nối với `gh auth status`
- [ ] Cấu hình editor và protocol mặc định

</div>

---

<div class="version-compat">

## ⚠️ Version Compatibility

| Hệ điều hành | Phiên bản gh | Cách cài đặt | Ghi chú |
|--------------|--------------|--------------|---------|
| Windows 10/11 | 2.40+ | winget, scoop, choco | Khuyến nghị winget |
| macOS 12+ | 2.40+ | Homebrew | `brew install gh` |
| Ubuntu 20.04+ | 2.40+ | apt (official repo) | Xem hướng dẫn bên dưới |
| Debian 11+ | 2.40+ | apt | Tương tự Ubuntu |

</div>

---

## Tình huống thực tế

> **Bạn là một developer mới** vừa nhận laptop công ty. Nhiệm vụ đầu tiên: cài đặt các công cụ cần thiết để làm việc với GitHub. IT đã cài sẵn Git, nhưng bạn muốn có thể làm việc nhanh hơn với GitHub CLI.

---

## Bước 1: Cài đặt GitHub CLI

<!-- tabs:start -->

### **Windows**

**Cách 1: Dùng winget (Khuyến nghị)**

```powershell
# Mở PowerShell hoặc Terminal
winget install GitHub.cli
```

**Cách 2: Dùng Scoop**

```powershell
scoop install gh
```

**Cách 3: Dùng Chocolatey**

```powershell
choco install gh
```

**Cách 4: Download trực tiếp**

Tải file `.msi` từ [github.com/cli/cli/releases](https://github.com/cli/cli/releases)

### **macOS**

**Dùng Homebrew (Khuyến nghị)**

```bash
brew install gh
```

**Hoặc dùng MacPorts**

```bash
sudo port install gh
```

### **Linux (Ubuntu/Debian)**

```bash
# Thêm repository chính thức
type -p curl >/dev/null || sudo apt install curl -y
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
sudo chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null

# Cài đặt
sudo apt update
sudo apt install gh
```

### **Linux (Fedora/RHEL)**

```bash
sudo dnf install gh
```

<!-- tabs:end -->

**Kiểm tra cài đặt thành công:**

```bash
gh --version
# Output: gh version 2.40.0 (2024-01-xx)
```

> **Tip**: Nếu lệnh `gh` không được nhận, hãy mở lại terminal hoặc restart máy.

---

## Bước 2: Đăng nhập GitHub

### Hiểu về các phương thức xác thực

| Phương thức | Ưu điểm | Nhược điểm | Khi nào dùng |
|-------------|---------|------------|--------------|
| **HTTPS** | Đơn giản, hoạt động qua firewall | Cần token | Máy cá nhân, môi trường đơn giản |
| **SSH** | Bảo mật cao, không cần nhập password | Cần tạo SSH key | Server, CI/CD, nhiều repo |

### Thực hành: Đăng nhập với HTTPS

```bash
gh auth login
```

Bạn sẽ thấy các câu hỏi sau:

```
? What account do you want to log into?
> GitHub.com
  GitHub Enterprise Server

? What is your preferred protocol for Git operations?
> HTTPS
  SSH

? Authenticate Git with your GitHub credentials? (Y/n)
> Y

? How would you like to authenticate GitHub CLI?
> Login with a web browser
  Paste an authentication token
```

**Chọn "Login with a web browser":**

```
! First copy your one-time code: XXXX-XXXX
Press Enter to open github.com in your browser...
```

1. Copy mã one-time code
2. Nhấn Enter để mở trình duyệt
3. Paste mã vào và xác nhận
4. Quay lại terminal - đã xong!

```
✓ Authentication complete.
- gh config set -h github.com git_protocol https
✓ Configured git protocol
✓ Logged in as your-username
```

---

## Bước 3: Kiểm tra trạng thái

```bash
gh auth status
```

**Output thành công:**

```
github.com
  ✓ Logged in to github.com as your-username (oauth_token)
  ✓ Git operations for github.com configured to use https protocol.
  ✓ Token: gho_xxxxxxxxxxxxxxxxxxxx
  ✓ Token scopes: gist, read:org, repo, workflow
```

### Giải thích Token Scopes

| Scope | Ý nghĩa | Dùng cho |
|-------|---------|----------|
| `repo` | Full access to repositories | Clone, push, PR, issues |
| `workflow` | Update GitHub Actions workflows | Trigger workflows |
| `read:org` | Read org membership | Xem teams, org info |
| `gist` | Create and manage gists | `gh gist` commands |

---

## Bước 4: Cấu hình cơ bản

### Đặt editor mặc định

```bash
# Dùng VS Code
gh config set editor "code --wait"

# Dùng Vim
gh config set editor vim

# Dùng Nano
gh config set editor nano

# Dùng Notepad++ (Windows)
gh config set editor "notepad++"
```

### Đặt browser mặc định

```bash
# Mặc định sẽ dùng browser hệ thống
# Nếu muốn chỉ định cụ thể:
gh config set browser "firefox"
```

### Xem tất cả cấu hình

```bash
gh config list
```

**Output:**

```
git_protocol=https
editor=code --wait
browser=
```

---

## Xử lý lỗi thường gặp

### Lỗi 1: "command not found: gh"

**Nguyên nhân**: PATH chưa được cập nhật

**Giải pháp**:
```bash
# Windows: Restart terminal hoặc
# Thêm vào PATH thủ công

# macOS/Linux
source ~/.bashrc
# hoặc
source ~/.zshrc
```

### Lỗi 2: "authentication required"

**Nguyên nhân**: Token hết hạn hoặc bị revoke

**Giải pháp**:
```bash
# Đăng xuất và đăng nhập lại
gh auth logout
gh auth login
```

### Lỗi 3: "permission denied"

**Nguyên nhân**: Token không có đủ scopes

**Giải pháp**:
```bash
# Refresh token với scopes mới
gh auth refresh -s repo,workflow,read:org
```

---

<div class="case-study">

## 📊 Case Study: Startup ABC Onboarding

**Tình huống**: Startup ABC có 15 developer mới cần onboard trong 1 tuần.

**Trước đây** (không có gh CLI):
- Mỗi người mất 30-45 phút setup Git credentials
- IT support phải hỗ trợ từng người
- Hay gặp lỗi SSH key, token

**Sau khi dùng gh CLI**:
- Onboarding time: 45 phút → 10 phút (**-78%**)
- IT support tickets: 12 → 2 (**-83%**)
- Developer satisfaction: 6.5 → 9.0/10

**Script onboarding tự động:**

```bash
#!/bin/bash
# onboard.sh - Run on new developer machines

# Install gh
brew install gh || winget install GitHub.cli

# Login
gh auth login --web

# Verify
gh auth status

# Clone all team repos
gh repo list our-org --limit 100 | while read -r repo _; do
  gh repo clone "$repo"
done

echo "✅ Onboarding complete!"
```

</div>

---

<div class="exercise">

## ✅ Bài tập thực hành

Hoàn thành các task sau để củng cố kiến thức:

### Task 1: Cài đặt và xác thực
- [ ] Cài đặt gh CLI trên máy của bạn
- [ ] Chạy `gh --version` và ghi lại version
- [ ] Đăng nhập với `gh auth login`
- [ ] Chạy `gh auth status` để verify

### Task 2: Cấu hình
- [ ] Đặt editor yêu thích với `gh config set editor`
- [ ] Chạy `gh config list` để xem cấu hình

### Task 3: Khám phá
- [ ] Chạy `gh help` để xem danh sách commands
- [ ] Thử `gh repo list` để xem repositories của bạn

</div>

---

## Tóm tắt

| Lệnh | Mô tả |
|------|-------|
| `gh --version` | Kiểm tra version |
| `gh auth login` | Đăng nhập GitHub |
| `gh auth status` | Xem trạng thái xác thực |
| `gh auth logout` | Đăng xuất |
| `gh auth refresh -s SCOPES` | Refresh token với scopes mới |
| `gh config set KEY VALUE` | Cấu hình |
| `gh config list` | Xem cấu hình |

---

**Tiếp theo: [Chương 2: Repository cơ bản →](02-repository-co-ban.md)**
