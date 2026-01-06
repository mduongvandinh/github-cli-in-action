# Chương 10: Tips & Troubleshooting

<span class="time-badge">⏱️ 20 phút</span> <span class="level-badge level-advanced">🏢 Advanced</span>

---

<div class="learning-objectives">

## 🎯 Learning Objectives

Sau chương này, bạn sẽ có thể:

- [ ] Áp dụng 20 aliases và tips phổ biến nhất
- [ ] Debug và fix các lỗi thường gặp
- [ ] Optimize performance của gh CLI
- [ ] Tùy chỉnh gh theo workflow của bạn

</div>

---

## 1. Top 20 Aliases Phổ Biến Nhất

### Cài đặt tất cả aliases

```bash
#!/bin/bash
# install-aliases.sh

# PR shortcuts
gh alias set prs 'pr list --author "@me"'
gh alias set prw 'pr list --search "review-requested:@me"'
gh alias set prm 'pr merge --squash --delete-branch'
gh alias set prc 'pr create --fill'
gh alias set prv 'pr view --web'
gh alias set prd 'pr diff'
gh alias set prco 'pr checkout'

# Issue shortcuts
gh alias set issues 'issue list --assignee "@me"'
gh alias set bugs 'issue list --label "bug"'
gh alias set ic 'issue create'
gh alias set iv 'issue view'

# Repo shortcuts
gh alias set repos 'repo list --limit 20'
gh alias set rv 'repo view --web'
gh alias set rc 'repo clone'

# CI/CD shortcuts
gh alias set ci 'run list --limit 5'
gh alias set ciw 'run watch'
gh alias set cir 'run rerun --failed'

# Utility
gh alias set --shell whoami 'gh api /user --jq .login'
gh alias set --shell stats 'gh api /repos/{owner}/{repo} --jq "{stars: .stargazers_count, forks: .forks_count, issues: .open_issues_count}"'

echo "✅ All aliases installed!"
echo "Run 'gh alias list' to see them."
```

### Bảng aliases tham khảo

| Alias | Command | Mô tả |
|-------|---------|-------|
| `prs` | `pr list --author "@me"` | PRs của tôi |
| `prw` | `pr list --search "review-requested:@me"` | PRs cần review |
| `prm` | `pr merge --squash --delete-branch` | Merge và xóa branch |
| `prc` | `pr create --fill` | Tạo PR nhanh |
| `prv` | `pr view --web` | Mở PR trên browser |
| `prd` | `pr diff` | Xem diff |
| `prco` | `pr checkout` | Checkout PR |
| `issues` | `issue list --assignee "@me"` | Issues của tôi |
| `bugs` | `issue list --label "bug"` | Issues có label bug |
| `ci` | `run list --limit 5` | CI runs gần đây |
| `ciw` | `run watch` | Watch CI |
| `cir` | `run rerun --failed` | Rerun failed CI |

---

## 2. Troubleshooting Guide

### Lỗi 1: "command not found: gh"

**Nguyên nhân**: gh chưa được thêm vào PATH

**Giải pháp**:

```bash
# Windows (PowerShell)
$env:Path += ";C:\Program Files\GitHub CLI"

# macOS/Linux
export PATH="$PATH:/usr/local/bin"

# Hoặc restart terminal
```

### Lỗi 2: "authentication required" / "Bad credentials"

**Nguyên nhân**: Token hết hạn hoặc không hợp lệ

**Giải pháp**:

```bash
# Kiểm tra status
gh auth status

# Đăng nhập lại
gh auth logout
gh auth login

# Hoặc refresh token
gh auth refresh
```

### Lỗi 3: "HTTP 403: rate limit exceeded"

**Nguyên nhân**: Vượt quá API rate limit

**Giải pháp**:

```bash
# Kiểm tra rate limit
gh api /rate_limit

# Output:
# {
#   "rate": {
#     "limit": 5000,
#     "remaining": 0,
#     "reset": 1234567890
#   }
# }

# Đợi đến thời gian reset
# Hoặc authenticate để tăng limit (60 → 5000/hour)
gh auth login
```

### Lỗi 4: "permission denied" / "Resource not accessible"

**Nguyên nhân**: Token không có đủ scopes

**Giải pháp**:

```bash
# Xem current scopes
gh auth status

# Thêm scopes
gh auth refresh --scopes "repo,workflow,admin:org"
```

### Lỗi 5: "SSL certificate problem"

**Nguyên nhân**: Corporate proxy hoặc custom CA

**Giải pháp**:

```bash
# Thêm custom CA cert
export GH_SSL_CERT=/path/to/ca-cert.crt

# Hoặc (không khuyến khích)
export GIT_SSL_NO_VERIFY=1
```

### Lỗi 6: "gh pr create" không tìm thấy repo

**Nguyên nhân**: Không trong git repo hoặc remote không đúng

**Giải pháp**:

```bash
# Kiểm tra git remote
git remote -v

# Đảm bảo remote là GitHub
git remote set-url origin https://github.com/owner/repo.git

# Hoặc chỉ định repo explicitly
gh pr create --repo owner/repo
```

### Lỗi 7: JSON parsing errors

**Nguyên nhân**: Output không phải JSON valid

**Giải pháp**:

```bash
# Debug API response
gh api /endpoint 2>&1 | head -20

# Check for errors
gh api /endpoint --include

# Use proper quoting for jq
gh api /repos --jq '.[] | .name'  # Đúng
gh api /repos --jq ".[] | .name"  # Có thể lỗi trên Windows
```

---

## 3. Debug Mode

### Enable debug output

```bash
# Set debug environment variable
export GH_DEBUG=1

# Hoặc inline
GH_DEBUG=1 gh pr list

# Output sẽ show HTTP requests/responses
```

### Verbose API calls

```bash
# Include response headers
gh api /user --include

# Log toàn bộ request/response
GH_DEBUG=api gh api /user
```

---

## 4. Performance Tips

### Tip 1: Sử dụng `--json` để giảm data transfer

```bash
# Slow - lấy tất cả fields
gh pr list

# Fast - chỉ lấy fields cần thiết
gh pr list --json number,title
```

### Tip 2: Limit results

```bash
# Slow - lấy tất cả
gh repo list

# Fast - limit
gh repo list --limit 10
```

### Tip 3: Parallel operations

```bash
# Sequential (slow)
for repo in repo1 repo2 repo3; do
  gh api "/repos/org/$repo"
done

# Parallel (fast)
echo "repo1\nrepo2\nrepo3" | xargs -P 5 -I {} gh api "/repos/org/{}"
```

### Tip 4: Cache frequent queries

```bash
# Cache results locally
gh repo list myorg --json name > /tmp/repos-cache.json

# Reuse cache
cat /tmp/repos-cache.json | jq '.[].name'
```

### Tip 5: Use GraphQL for complex queries

```bash
# REST: Multiple API calls
gh api /repos/owner/repo
gh api /repos/owner/repo/issues
gh api /repos/owner/repo/pulls

# GraphQL: Single call
gh api graphql -f query='
  query {
    repository(owner: "owner", name: "repo") {
      name
      issues(first: 10) { nodes { title } }
      pullRequests(first: 10) { nodes { title } }
    }
  }
'
```

---

## 5. Configuration Tips

### Config file locations

```bash
# View config
gh config list

# Config file locations:
# - Linux/macOS: ~/.config/gh/config.yml
# - Windows: %APPDATA%\GitHub CLI\config.yml

# Hosts file (tokens):
# - Linux/macOS: ~/.config/gh/hosts.yml
# - Windows: %APPDATA%\GitHub CLI\hosts.yml
```

### Useful configs

```yaml
# ~/.config/gh/config.yml

# Editor for PR/issue bodies
editor: code --wait

# Default git protocol
git_protocol: https

# Browser for --web commands
browser: firefox

# Prompt style
prompt: enabled

# Pager for long output
pager: less
```

### Environment variables

| Variable | Mô tả | Ví dụ |
|----------|-------|-------|
| `GH_TOKEN` | Auth token | `ghp_xxx` |
| `GH_HOST` | Default host | `github.mycompany.com` |
| `GH_REPO` | Default repo | `owner/repo` |
| `GH_EDITOR` | Editor | `vim` |
| `GH_BROWSER` | Browser | `firefox` |
| `GH_PAGER` | Pager | `less` |
| `GH_DEBUG` | Debug mode | `1` |
| `NO_COLOR` | Disable colors | `1` |

---

## 6. Shell Completions

### Bash

```bash
# Add to ~/.bashrc
eval "$(gh completion -s bash)"
```

### Zsh

```bash
# Add to ~/.zshrc
eval "$(gh completion -s zsh)"
```

### Fish

```bash
# Run once
gh completion -s fish > ~/.config/fish/completions/gh.fish
```

### PowerShell

```powershell
# Add to $PROFILE
Invoke-Expression -Command $(gh completion -s powershell | Out-String)
```

---

## 7. Keyboard Shortcuts trong Interactive Mode

Khi dùng interactive mode (`gh pr create`, `gh issue create`):

| Key | Action |
|-----|--------|
| `↑` / `↓` | Navigate options |
| `Enter` | Select option |
| `Space` | Toggle checkbox |
| `Ctrl+C` | Cancel |
| `Esc` | Go back |
| `?` | Show help |

---

## 8. Quick Reference Card

### Daily Workflow

```bash
# Sáng: Check tasks
gh issue list --assignee "@me"
gh pr list --search "review-requested:@me"
gh run list --status failure

# Làm việc: Feature branch
git checkout -b feature/new-thing
# ... code ...
git add . && git commit -m "feat: Add thing"
gh pr create --fill

# Review
gh pr checkout 123
gh pr review 123 --approve

# Merge
gh pr merge --squash --delete-branch

# Chiều: Check CI
gh run watch
```

### Emergency Commands

```bash
# CI bị fail
gh run view --log-failed
gh run rerun --failed

# PR có conflict
gh pr checkout 123
git fetch origin main
git rebase origin/main
git push --force-with-lease

# Rollback release
gh release delete v1.0.0 --yes
git tag -d v1.0.0
git push origin :v1.0.0
```

---

<div class="case-study">

## 📊 Summary: ROI của việc học gh CLI

**Tổng kết từ các Case Studies trong khóa học:**

| Chapter | Company | Thời gian tiết kiệm | ROI |
|---------|---------|---------------------|-----|
| 1 | Startup ABC | 78% onboarding time | High |
| 2 | Agency XYZ | 90% setup time | High |
| 3 | Team Backend | 71% issue creation | Medium |
| 4 | TechVN | 88% PR workflow | Very High |
| 5 | E-commerce | 80% debug time | High |
| 6 | OSS Library | 95% release time | Very High |
| 7 | Bank XYZ | $2.7M/year | Exceptional |
| 8 | FinTech | 97% audit time | Very High |
| 9 | Tech Corp | 85% migration time | High |

**Average ROI**: Tiết kiệm 70-90% thời gian cho các tasks GitHub

**Recommendation**:
1. Bắt đầu với aliases cơ bản (5 phút setup)
2. Áp dụng cho daily workflow (1 tuần làm quen)
3. Tự động hóa repetitive tasks (1 tháng)
4. Scale lên org-wide scripts (ongoing)

</div>

---

<div class="exercise">

## ✅ Bài tập tổng kết

### Task 1: Setup hoàn chỉnh
- [ ] Cài đặt tất cả aliases từ script
- [ ] Setup shell completion
- [ ] Cấu hình editor và browser

```bash
# Run alias script
./install-aliases.sh

# Setup completion (bash)
echo 'eval "$(gh completion -s bash)"' >> ~/.bashrc
source ~/.bashrc

# Configure
gh config set editor "code --wait"
gh config set browser ""
```

### Task 2: Test workflow
- [ ] Dùng aliases để list PRs và issues
- [ ] Check CI status
- [ ] View repo stats

```bash
gh prs
gh issues
gh ci
gh stats
```

### Task 3: Debug practice
- [ ] Enable debug mode
- [ ] Check rate limit
- [ ] Verify auth status

```bash
GH_DEBUG=1 gh api /user
gh api /rate_limit --jq '.rate'
gh auth status
```

</div>

---

## Bảng tham chiếu cuối khóa

### Essential Commands

| Category | Command | Shortcut |
|----------|---------|----------|
| Auth | `gh auth login` | - |
| Repos | `gh repo clone` | `rc` |
| Issues | `gh issue list` | `issues` |
| PRs | `gh pr create` | `prc` |
| PRs | `gh pr merge --squash` | `prm` |
| CI | `gh run watch` | `ciw` |
| Release | `gh release create` | - |

### Debug Commands

| Command | Purpose |
|---------|---------|
| `gh auth status` | Check authentication |
| `gh api /rate_limit` | Check rate limits |
| `GH_DEBUG=1 gh ...` | Enable debug output |
| `gh config list` | View configuration |

---

## 🎉 Chúc mừng!

Bạn đã hoàn thành **GitHub CLI in Action**!

**Tiếp theo:**
- Áp dụng vào công việc hàng ngày
- Tự động hóa các tasks repetitive
- Chia sẻ kiến thức với team

**Tài nguyên bổ sung:**
- [GitHub CLI Official Docs](https://cli.github.com/manual/)
- [gh Repository](https://github.com/cli/cli)
- [GitHub API Docs](https://docs.github.com/en/rest)

---

**[← Về trang chủ](/) | [Bảng tham chiếu nhanh →](quick-reference.md)**
