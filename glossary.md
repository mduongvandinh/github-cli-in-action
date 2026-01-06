# Glossary - Thuật ngữ

> Giải thích các thuật ngữ quan trọng trong GitHub CLI và GitHub

---

## A

### API (Application Programming Interface)
Giao diện lập trình ứng dụng - cách để các phần mềm giao tiếp với nhau. GitHub API cho phép gh CLI tương tác với GitHub.

### Artifact
File được tạo ra bởi GitHub Actions workflow, có thể download sau khi workflow chạy xong.

### Authentication (Xác thực)
Quá trình chứng minh danh tính của bạn với GitHub thông qua token hoặc SSH key.

---

## B

### Base branch
Branch mà Pull Request sẽ được merge vào (thường là `main` hoặc `develop`).

### Branch
Nhánh code - một phiên bản song song của repository cho phép phát triển độc lập.

### Branch protection
Quy tắc bảo vệ branch, ví dụ yêu cầu review trước khi merge.

---

## C

### CI/CD (Continuous Integration/Continuous Deployment)
Quy trình tự động build, test, và deploy code.

### Clone
Tạo bản copy của repository về máy local.

### Commit
Snapshot của code tại một thời điểm cụ thể.

### Conflict
Khi hai thay đổi mâu thuẫn với nhau và cần được giải quyết thủ công.

---

## D

### Dependabot
Bot của GitHub tự động tạo PRs để update dependencies có vulnerabilities.

### Draft PR
Pull Request đang trong quá trình phát triển, chưa sẵn sàng để review.

---

## E

### Enterprise Server
Phiên bản self-hosted của GitHub cho doanh nghiệp.

### Extension
Plugin mở rộng chức năng cho gh CLI.

---

## F

### Fork
Tạo bản copy của repository dưới account của bạn.

### Flag
Tham số command line, ví dụ `--draft`, `--squash`.

---

## G

### Git
Hệ thống version control phân tán.

### GitHub
Platform hosting cho Git repositories.

### GitHub Actions
CI/CD service của GitHub.

### GitHub CLI (gh)
Công cụ command line chính thức của GitHub.

### GraphQL
Ngôn ngữ query cho API, cho phép lấy chính xác data cần thiết.

---

## H

### Head branch
Branch chứa thay đổi trong Pull Request (branch nguồn).

### HTTPS
Protocol bảo mật để giao tiếp với GitHub.

---

## I

### Issue
Công cụ theo dõi bugs, features, và tasks.

---

## J

### JQ
Công cụ xử lý JSON trong command line, được tích hợp trong gh CLI.

### JSON (JavaScript Object Notation)
Định dạng dữ liệu phổ biến cho API responses.

---

## L

### Label
Tag để phân loại issues và PRs (ví dụ: bug, enhancement, docs).

---

## M

### Merge
Kết hợp thay đổi từ một branch vào branch khác.

### Merge commit
Commit đặc biệt kết hợp hai branches.

### Milestone
Nhóm issues/PRs theo một mục tiêu cụ thể (ví dụ: v1.0 release).

---

## O

### OAuth
Chuẩn xác thực cho phép gh CLI truy cập GitHub thay mặt bạn.

### Organization
Tài khoản nhóm trên GitHub cho teams và companies.

---

## P

### PAT (Personal Access Token)
Token xác thực cho phép truy cập GitHub API.

### Pagination
Chia kết quả API thành nhiều trang để xử lý data lớn.

### Pre-release
Phiên bản release chưa ổn định (alpha, beta, RC).

### Pull Request (PR)
Yêu cầu merge code từ branch này vào branch khác.

### Push
Đẩy commits từ local lên remote repository.

---

## R

### Rate limit
Giới hạn số lượng API requests trong một khoảng thời gian.

### Rebase
Áp dụng commits từ branch này lên branch khác theo thứ tự.

### Release
Phiên bản phát hành chính thức của phần mềm.

### Remote
Repository trên server (GitHub).

### Repository (Repo)
Nơi lưu trữ code và lịch sử thay đổi.

### REST API
Kiểu API phổ biến sử dụng HTTP methods (GET, POST, PUT, DELETE).

### Review
Quá trình kiểm tra code trước khi merge.

### Reviewer
Người được yêu cầu review Pull Request.

---

## S

### SAML SSO
Single Sign-On protocol cho enterprise authentication.

### Scope
Quyền của token (ví dụ: repo, workflow, admin:org).

### Secret
Thông tin nhạy cảm (API keys, passwords) được mã hóa trong GitHub.

### Secret scanning
Tính năng phát hiện credentials bị commit vào code.

### SHA
Mã hash duy nhất xác định một commit.

### Squash
Gộp nhiều commits thành một commit khi merge.

### SSH
Protocol bảo mật để xác thực và giao tiếp với GitHub.

### Staging
Vùng đệm chứa changes sẵn sàng để commit.

---

## T

### Tag
Đánh dấu một commit cụ thể, thường dùng cho releases.

### Template
File mẫu cho issues hoặc PRs.

### Token
Chuỗi ký tự dùng để xác thực (PAT, OAuth token).

---

## U

### Upstream
Repository gốc mà bạn đã fork.

---

## V

### Variable
Giá trị cấu hình cho GitHub Actions workflows.

---

## W

### Webhook
Cơ chế thông báo khi có sự kiện xảy ra trên GitHub.

### Workflow
Quy trình tự động trong GitHub Actions.

### Workflow dispatch
Trigger cho phép chạy workflow thủ công.

---

## Acronyms

| Acronym | Full form | Nghĩa |
|---------|-----------|-------|
| API | Application Programming Interface | Giao diện lập trình ứng dụng |
| CI | Continuous Integration | Tích hợp liên tục |
| CD | Continuous Deployment | Triển khai liên tục |
| CLI | Command Line Interface | Giao diện dòng lệnh |
| GHES | GitHub Enterprise Server | GitHub Enterprise Server |
| HTTPS | Hypertext Transfer Protocol Secure | Giao thức truyền tải bảo mật |
| JSON | JavaScript Object Notation | Định dạng dữ liệu JSON |
| PAT | Personal Access Token | Token truy cập cá nhân |
| PR | Pull Request | Yêu cầu merge code |
| REST | Representational State Transfer | Kiểu kiến trúc API |
| SAML | Security Assertion Markup Language | Ngôn ngữ xác thực |
| SHA | Secure Hash Algorithm | Thuật toán băm |
| SSH | Secure Shell | Giao thức bảo mật |
| SSO | Single Sign-On | Đăng nhập một lần |

---

**[← Bảng tham chiếu nhanh](quick-reference.md) | [Về trang chủ →](/)**
