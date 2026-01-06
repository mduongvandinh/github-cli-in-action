# Chương 7: Enterprise Setup

<span class="time-badge">⏱️ 35 phút</span> <span class="level-badge level-advanced">🏢 Advanced</span>

---

<div class="learning-objectives">

## 🎯 Learning Objectives

Sau chương này, bạn sẽ có thể:

- [ ] Cấu hình gh CLI với GitHub Enterprise Server
- [ ] Quản lý nhiều accounts (personal + enterprise)
- [ ] Thiết lập proxy và firewall configuration
- [ ] Triển khai gh CLI cho toàn team/organization
- [ ] Tích hợp với SSO/SAML authentication

</div>

---

<div class="version-compat">

## ⚠️ Version Compatibility

| GitHub Enterprise Server | gh CLI version | Ghi chú |
|--------------------------|----------------|---------|
| 3.10+ | 2.40+ | Full feature support |
| 3.8 - 3.9 | 2.35+ | Hầu hết tính năng |
| 3.4 - 3.7 | 2.20+ | Limited Actions API |
| 3.0 - 3.3 | 2.10+ | Basic features |
| < 3.0 | 1.x | Legacy support |

> **Note**: GitHub Enterprise Cloud sử dụng cùng API với GitHub.com, không cần cấu hình đặc biệt.

</div>

---

## Tình huống thực tế

> **Công ty bạn vừa mua GitHub Enterprise Server**. Bạn là DevOps lead, cần triển khai gh CLI cho 200+ developers, đảm bảo họ có thể dùng cả personal GitHub và corporate GHES.

---

## 1. Kết nối GitHub Enterprise Server

### Đăng nhập GHES

```bash
# Đăng nhập GitHub Enterprise Server
gh auth login --hostname github.mycompany.com

# Interactive mode:
# ? What is your preferred protocol for Git operations? HTTPS
# ? Authenticate Git with your GitHub credentials? Yes
# ? How would you like to authenticate? Login with a web browser
```

### Verify kết nối

```bash
gh auth status --hostname github.mycompany.com

# Output:
# github.mycompany.com
#   ✓ Logged in to github.mycompany.com as your-username (oauth_token)
#   ✓ Git operations for github.mycompany.com configured to use https protocol.
#   ✓ Token: gho_xxxxxxxxxxxx
#   ✓ Token scopes: gist, read:org, repo, workflow
```

### Đăng nhập bằng token

```bash
# Dùng Personal Access Token
gh auth login --hostname github.mycompany.com --with-token < token.txt

# Hoặc từ environment variable
echo $GHES_TOKEN | gh auth login --hostname github.mycompany.com --with-token
```

---

## 2. Quản lý Multiple Accounts

### Xem tất cả accounts

```bash
gh auth status

# Output:
# github.com
#   ✓ Logged in to github.com as personal-user
#
# github.mycompany.com
#   ✓ Logged in to github.mycompany.com as corp-user
```

### Chuyển đổi giữa các hosts

```bash
# Mặc định gh sẽ detect từ git remote
# Nhưng có thể chỉ định explicit:

# Clone từ GHES
gh repo clone owner/repo --hostname github.mycompany.com

# List repos từ GHES
gh repo list --hostname github.mycompany.com

# Tạo issue trên GHES
gh issue create --hostname github.mycompany.com
```

### Đặt default host

```bash
# Trong repo cụ thể, remote URL sẽ determine host
# Hoặc dùng environment variable
export GH_HOST=github.mycompany.com
```

### Switch active account

```bash
# Đăng xuất khỏi một host
gh auth logout --hostname github.com

# Refresh token cho host
gh auth refresh --hostname github.mycompany.com
```

---

## 3. Proxy và Firewall Configuration

### HTTP Proxy

```bash
# Set proxy qua environment
export HTTP_PROXY=http://proxy.mycompany.com:8080
export HTTPS_PROXY=http://proxy.mycompany.com:8080

# Hoặc với authentication
export HTTPS_PROXY=http://user:password@proxy.mycompany.com:8080

# Exclude internal hosts
export NO_PROXY=github.mycompany.com,internal.mycompany.com
```

### Corporate SSL Certificates

```bash
# Nếu có custom CA certificate
export GH_SSL_CERT=/path/to/corporate-ca.crt

# Hoặc disable SSL verification (không khuyến khích)
export GH_HOST_INSECURE=github.mycompany.com
```

### Git config cho proxy

```bash
# Global git proxy config
git config --global http.proxy http://proxy.mycompany.com:8080
git config --global https.proxy http://proxy.mycompany.com:8080

# Chỉ cho GitHub Enterprise
git config --global http.https://github.mycompany.com.proxy http://proxy.mycompany.com:8080
```

---

## 4. SSO/SAML Authentication

### Đăng nhập với SAML SSO

```bash
# gh sẽ tự redirect đến SAML IdP
gh auth login --hostname github.mycompany.com --web

# Sau khi authenticate với IdP (Okta, Azure AD, etc.)
# Token sẽ được cấp và lưu
```

### Authorize token cho SSO

```bash
# Nếu token chưa được authorize cho SSO
gh auth refresh --hostname github.mycompany.com --scopes "read:org"
```

### Personal Access Token với SSO

Khi tạo PAT trên GHES có SAML SSO:

1. Vào Settings → Developer settings → Personal access tokens
2. Generate token với scopes cần thiết
3. Click "Configure SSO" → Authorize cho organization
4. Dùng token để login gh CLI

---

## 5. Team Deployment

### Script onboarding cho developers

```bash
#!/bin/bash
# enterprise-onboard.sh - Setup gh CLI for new employees

GHES_HOST="github.mycompany.com"
ORG="mycompany"

echo "🚀 Setting up GitHub CLI for Enterprise..."

# 1. Install gh (if not present)
if ! command -v gh &> /dev/null; then
    echo "📦 Installing gh CLI..."
    # Windows
    winget install GitHub.cli
    # macOS: brew install gh
    # Linux: see docs
fi

# 2. Login to GHES
echo "🔐 Logging into $GHES_HOST..."
gh auth login --hostname "$GHES_HOST" --web

# 3. Verify
echo "✅ Verifying connection..."
gh auth status --hostname "$GHES_HOST"

# 4. Set default configs
gh config set editor "code --wait"
gh config set git_protocol https

# 5. Clone team repos
echo "📂 Cloning team repositories..."
gh repo list "$ORG" --limit 50 --hostname "$GHES_HOST" | while read -r repo _; do
    echo "  Cloning $repo..."
    gh repo clone "$repo" --hostname "$GHES_HOST" 2>/dev/null || true
done

echo ""
echo "🎉 Setup complete!"
echo "Run 'gh auth status' to verify your connection."
```

### Ansible playbook

```yaml
# ghcli-setup.yml
---
- name: Setup GitHub CLI for Enterprise
  hosts: developer_machines
  vars:
    ghes_host: github.mycompany.com
    gh_version: "2.40.0"

  tasks:
    - name: Install gh CLI (Windows)
      win_chocolatey:
        name: gh
        state: present
      when: ansible_os_family == "Windows"

    - name: Install gh CLI (macOS)
      homebrew:
        name: gh
        state: present
      when: ansible_os_family == "Darwin"

    - name: Install gh CLI (Linux)
      apt:
        name: gh
        state: present
      when: ansible_os_family == "Debian"

    - name: Configure gh CLI
      shell: |
        gh config set editor "code --wait"
        gh config set git_protocol https
      environment:
        GH_HOST: "{{ ghes_host }}"
```

### Group Policy for Windows

```powershell
# deploy-ghcli.ps1 - Deploy via Group Policy

# Install gh CLI
winget install GitHub.cli --silent

# Set environment variables
[Environment]::SetEnvironmentVariable("GH_HOST", "github.mycompany.com", "Machine")
[Environment]::SetEnvironmentVariable("HTTPS_PROXY", "http://proxy.mycompany.com:8080", "Machine")

# Pre-configure gh
$configDir = "$env:APPDATA\GitHub CLI"
New-Item -ItemType Directory -Force -Path $configDir

@"
git_protocol: https
editor: code --wait
"@ | Out-File -FilePath "$configDir\config.yml" -Encoding UTF8
```

---

## 6. Enterprise-specific Commands

### Organization management

```bash
# List org members
gh api orgs/mycompany/members --hostname github.mycompany.com

# List teams
gh api orgs/mycompany/teams --hostname github.mycompany.com

# List repos in org
gh repo list mycompany --hostname github.mycompany.com --limit 100
```

### Audit và compliance

```bash
# Get audit log (Enterprise only)
gh api /enterprises/mycompany/audit-log \
  --hostname github.mycompany.com \
  --paginate

# Export to file
gh api /enterprises/mycompany/audit-log \
  --hostname github.mycompany.com \
  --paginate > audit-log.json
```

### User management

```bash
# Get user info
gh api users/username --hostname github.mycompany.com

# List user's repos
gh repo list username --hostname github.mycompany.com
```

---

<div class="case-study">

## 📊 Case Study: Bank XYZ - Enterprise Migration

**Tình huống**: Bank XYZ (500+ developers) migrate từ on-prem GitLab sang GitHub Enterprise Server. Cần setup gh CLI cho toàn bộ workforce trong 2 tuần.

**Thách thức**:
- Corporate proxy và firewall
- SAML SSO với Azure AD
- Strict security policies
- Multiple teams với workflows khác nhau

**Giải pháp**:

1. **Infrastructure setup**:
```bash
# Corporate proxy config
export HTTPS_PROXY=http://proxy.bankxyz.com:8080
export NO_PROXY=ghes.bankxyz.com

# SSL cert
export GH_SSL_CERT=/etc/ssl/certs/bankxyz-ca.crt
```

2. **Automated deployment**:
```powershell
# SCCM deployment script
$params = @{
    GH_HOST = "ghes.bankxyz.com"
    HTTPS_PROXY = "http://proxy.bankxyz.com:8080"
}
# Deploy via System Center
```

3. **SSO integration**:
```bash
# Login flow redirects to Azure AD
gh auth login --hostname ghes.bankxyz.com --web
# Token auto-authorized via SAML assertion
```

**Kết quả sau 1 tháng**:

| Metric | Target | Actual |
|--------|--------|--------|
| Developers onboarded | 500 | 520 |
| Setup time/developer | < 30 min | 15 min |
| Support tickets | < 50 | 23 |
| Adoption rate | 80% | 94% |

**ROI Analysis**:

| Item | Giá trị |
|------|---------|
| Thời gian tiết kiệm/developer/ngày | 25 phút |
| Số developers | 500 |
| Tổng tiết kiệm/ngày | 208 giờ |
| Quy đổi tiền/năm (@ $50/hr) | **$2.7M** |

</div>

---

<div class="exercise">

## ✅ Bài tập thực hành

> **Note**: Các bài tập này yêu cầu access vào GitHub Enterprise Server. Nếu không có, bạn có thể practice với GitHub.com bằng cách tạo organization.

### Task 1: Multi-account setup
- [ ] Đăng nhập vào GitHub.com (nếu chưa)
- [ ] Xem auth status với `gh auth status`
- [ ] Thử các commands với `--hostname` flag

```bash
gh auth status
gh repo list --hostname github.com
```

### Task 2: Environment configuration
- [ ] Tạo file script setup proxy (giả lập)
- [ ] Test các environment variables

```bash
# test-env.sh
export HTTPS_PROXY=http://localhost:8080
export NO_PROXY=localhost
gh auth status
```

### Task 3: Organization operations
- [ ] Tạo organization (nếu chưa có)
- [ ] List repos trong org
- [ ] Dùng gh api để get org info

```bash
gh repo list YOUR-ORG
gh api orgs/YOUR-ORG
```

</div>

---

## Bảng tham chiếu nhanh

| Lệnh | Mô tả |
|------|-------|
| `gh auth login --hostname HOST` | Login GHES |
| `gh auth status` | Xem tất cả accounts |
| `gh auth logout --hostname HOST` | Logout khỏi host |
| `gh repo list --hostname HOST` | List repos trên host |
| `gh api ENDPOINT --hostname HOST` | API call đến host |

### Environment Variables

| Variable | Mô tả |
|----------|-------|
| `GH_HOST` | Default host |
| `GH_TOKEN` | Auth token |
| `HTTPS_PROXY` | HTTP proxy |
| `NO_PROXY` | Proxy exclusions |
| `GH_SSL_CERT` | Custom CA cert |

---

**Tiếp theo: [Chương 8: Security & Compliance →](08-security-compliance.md)**
