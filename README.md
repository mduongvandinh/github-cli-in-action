# GitHub CLI in Action

> **Học GitHub CLI qua thực hành** - Từ người mới bắt đầu đến Enterprise

Chào mừng bạn đến với **GitHub CLI in Action** - tài liệu hướng dẫn sử dụng GitHub CLI (`gh`) bằng tiếng Việt, theo phong cách học qua thực hành.

## GitHub CLI là gì?

**GitHub CLI** (`gh`) là công cụ command-line chính thức của GitHub, cho phép bạn tương tác với GitHub ngay từ terminal mà không cần mở trình duyệt.

```bash
# Tạo Pull Request trong 5 giây
gh pr create --title "Add login feature" --body "Implement user auth"

# Xem status của PR
gh pr status

# Merge PR
gh pr merge --squash
```

## Tại sao nên học GitHub CLI?

| Thao tác | Trên Web | Với gh CLI |
|----------|----------|------------|
| Tạo Pull Request | 2-3 phút | 10 giây |
| Clone repo | Mở browser, copy URL | `gh repo clone owner/repo` |
| Xem Issues | Nhiều clicks | `gh issue list` |
| Review PR | Chuyển tab liên tục | `gh pr diff`, `gh pr review` |

> **Tiết kiệm 50-80% thời gian** cho các thao tác GitHub hàng ngày

## Chọn Learning Path phù hợp

<div class="path-cards">

<div class="path-card beginner">

### 🌱 Path 1: Complete Beginners

**Dành cho**: Người mới bắt đầu với Git/GitHub

**Bạn sẽ học**:
- Cài đặt và cấu hình gh CLI
- Các lệnh cơ bản: clone, create, list
- Workflow đơn giản với Issues và PRs

**Thời gian**: ~2-3 giờ

[Bắt đầu từ Chương 1 →](01-cai-dat-xac-thuc.md)

</div>

<div class="path-card developer">

### 🚀 Path 2: Developers

**Dành cho**: Lập trình viên muốn tăng tốc workflow

**Bạn sẽ học**:
- Pull Request workflow nâng cao
- Tích hợp GitHub Actions
- Tự động hóa releases

**Thời gian**: ~3-4 giờ

[Bắt đầu từ Chương 4 →](04-pull-requests.md)

</div>

<div class="path-card enterprise">

### 🏢 Path 3: Enterprise

**Dành cho**: Team leads, DevOps, Security

**Bạn sẽ học**:
- GitHub Enterprise Server setup
- Security và compliance
- Scripting quy mô lớn

**Thời gian**: ~4-5 giờ

[Bắt đầu từ Chương 7 →](07-enterprise-setup.md)

</div>

</div>

## Cấu trúc mỗi chương

Mỗi chương được thiết kế theo format nhất quán:

```
🎯 Learning Objectives    - Mục tiêu cần đạt (checkbox)
⏱️ Thời gian ước tính     - Bạn cần bao lâu
⚠️ Version Compatibility  - Yêu cầu phiên bản
📖 Nội dung chính         - Học qua tình huống thực tế
📊 Case Study            - Số liệu từ thực tế
✅ Bài tập thực hành      - Áp dụng ngay
```

## Yêu cầu trước khi bắt đầu

### Cho Beginners (Path 1)
- Máy tính Windows, macOS, hoặc Linux
- Biết mở Terminal/Command Prompt
- Có tài khoản GitHub (miễn phí)

### Cho Developers (Path 2)
- Đã biết Git cơ bản (`git add`, `commit`, `push`)
- Đã sử dụng GitHub trên web
- Hoàn thành Path 1 hoặc tương đương

### Cho Enterprise (Path 3)
- Kinh nghiệm quản lý nhiều repositories
- Hiểu về CI/CD pipelines
- Hoàn thành Path 2 hoặc tương đương

## Quick Start - 5 phút đầu tiên

```bash
# 1. Cài đặt (Windows với winget)
winget install GitHub.cli

# 2. Đăng nhập
gh auth login

# 3. Kiểm tra
gh auth status

# 4. Thử ngay!
gh repo list
```

## Version Information

| Tài liệu này | gh CLI version | Ghi chú |
|--------------|----------------|---------|
| Cập nhật 01/2024 | 2.40+ | Recommended |
| | 2.30+ | Hầu hết tính năng hoạt động |
| | < 2.30 | Một số lệnh có thể khác |

> **Tip**: Kiểm tra version của bạn với `gh --version`

## Đóng góp và Phản hồi

Tài liệu này được tạo để giúp cộng đồng developer Việt Nam làm quen với GitHub CLI. Nếu bạn phát hiện lỗi hoặc muốn đóng góp:

- Tạo Issue trên GitHub repository
- Gửi Pull Request với nội dung cải thiện

---

**Sẵn sàng chưa? [Bắt đầu Chương 1: Cài đặt & Xác thực →](01-cai-dat-xac-thuc.md)**
