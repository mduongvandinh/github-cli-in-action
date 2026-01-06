# Bảng Tham Chiếu Nhanh

> Tất cả commands quan trọng của GitHub CLI trong một trang

---

## Authentication

```bash
gh auth login                    # Đăng nhập
gh auth logout                   # Đăng xuất
gh auth status                   # Xem trạng thái
gh auth refresh --scopes SCOPES  # Refresh với scopes mới
gh auth token                    # In ra token
```

---

## Repository

```bash
gh repo create NAME              # Tạo repo mới
gh repo clone REPO               # Clone repo
gh repo fork REPO                # Fork repo
gh repo sync                     # Sync fork với upstream
gh repo list                     # Liệt kê repos
gh repo view                     # Xem thông tin repo
gh repo view --web               # Mở trên browser
gh repo edit                     # Sửa settings
gh repo delete                   # Xóa repo
```

**Flags phổ biến:**
- `--public` / `--private`: Visibility
- `--clone`: Clone sau khi tạo
- `--description`: Mô tả
- `--license`: License (mit, apache-2.0, gpl-3.0)

---

## Issues

```bash
gh issue create                  # Tạo issue
gh issue list                    # Liệt kê issues
gh issue view NUMBER             # Xem chi tiết
gh issue view NUMBER --web       # Mở trên browser
gh issue edit NUMBER             # Sửa issue
gh issue close NUMBER            # Đóng issue
gh issue reopen NUMBER           # Mở lại issue
gh issue comment NUMBER          # Comment
gh issue develop NUMBER          # Tạo branch từ issue
```

**Filters:**
- `--state open|closed|all`
- `--label "bug"`
- `--assignee "@me"`
- `--author "@me"`
- `--search "keyword"`

---

## Pull Requests

```bash
gh pr create                     # Tạo PR
gh pr list                       # Liệt kê PRs
gh pr view NUMBER                # Xem chi tiết
gh pr view --web                 # Mở trên browser
gh pr diff NUMBER                # Xem diff
gh pr checks NUMBER              # Xem CI status
gh pr checkout NUMBER            # Checkout PR về local
gh pr review NUMBER              # Review PR
gh pr merge NUMBER               # Merge PR
gh pr close NUMBER               # Đóng PR
gh pr ready NUMBER               # Mark ready for review
gh pr edit NUMBER                # Sửa PR
```

**Create flags:**
- `--title`, `-t`: Tiêu đề
- `--body`, `-b`: Nội dung
- `--base`, `-B`: Branch đích
- `--head`, `-H`: Branch nguồn
- `--draft`, `-d`: Draft PR
- `--fill`: Auto-fill từ commits
- `--reviewer`: Request reviewers

**Review flags:**
- `--approve`: Approve PR
- `--request-changes`: Request changes
- `--comment`: Comment only

**Merge flags:**
- `--merge`: Merge commit (default)
- `--squash`: Squash merge
- `--rebase`: Rebase merge
- `--delete-branch`: Xóa branch sau merge
- `--auto`: Auto-merge khi CI pass

---

## GitHub Actions / Workflows

```bash
gh run list                      # Liệt kê runs
gh run view RUN_ID               # Xem chi tiết
gh run view --log                # Xem logs
gh run view --log-failed         # Chỉ xem failed logs
gh run watch RUN_ID              # Watch realtime
gh run rerun RUN_ID              # Rerun workflow
gh run rerun --failed            # Chỉ rerun failed jobs
gh run cancel RUN_ID             # Cancel workflow
gh run download RUN_ID           # Download artifacts

gh workflow list                 # Liệt kê workflows
gh workflow run NAME.yml         # Trigger workflow
gh workflow enable NAME          # Enable workflow
gh workflow disable NAME         # Disable workflow
```

---

## Releases

```bash
gh release create TAG            # Tạo release
gh release create TAG FILES...   # Tạo với assets
gh release list                  # Liệt kê releases
gh release view TAG              # Xem chi tiết
gh release download TAG          # Download assets
gh release upload TAG FILE       # Upload asset
gh release edit TAG              # Sửa release
gh release delete TAG            # Xóa release
```

**Flags:**
- `--title`: Tiêu đề
- `--notes`: Release notes
- `--notes-file`: Notes từ file
- `--generate-notes`: Auto-generate từ PRs
- `--draft`: Draft release
- `--prerelease`: Pre-release
- `--latest`: Mark as latest

---

## Secrets & Variables

```bash
gh secret list                   # Liệt kê secrets
gh secret set NAME               # Tạo/update secret
gh secret delete NAME            # Xóa secret

gh variable list                 # Liệt kê variables
gh variable set NAME             # Tạo/update variable
gh variable delete NAME          # Xóa variable
```

**Flags:**
- `--org ORG`: Organization scope
- `--env ENV`: Environment scope
- `--body VALUE`: Giá trị

---

## API

```bash
gh api ENDPOINT                  # GET request
gh api -X POST ENDPOINT          # POST request
gh api -X PATCH ENDPOINT         # PATCH request
gh api -X DELETE ENDPOINT        # DELETE request
gh api --paginate ENDPOINT       # Auto-paginate
gh api --jq 'FILTER' ENDPOINT    # JQ filtering
gh api graphql -f query='...'    # GraphQL query
```

---

## Configuration

```bash
gh config list                   # Xem tất cả config
gh config get KEY                # Xem config cụ thể
gh config set KEY VALUE          # Set config
```

**Common configs:**
- `editor`: Editor mặc định
- `browser`: Browser mặc định
- `git_protocol`: https hoặc ssh
- `pager`: Pager program

---

## Aliases

```bash
gh alias list                    # Liệt kê aliases
gh alias set NAME 'COMMAND'      # Tạo alias
gh alias delete NAME             # Xóa alias
gh alias import                  # Import từ file
```

---

## Extensions

```bash
gh extension list                # Liệt kê extensions
gh extension install REPO        # Cài extension
gh extension upgrade             # Upgrade extensions
gh extension remove NAME         # Xóa extension
gh extension create NAME         # Tạo extension mới
```

---

## Environment Variables

| Variable | Mô tả |
|----------|-------|
| `GH_TOKEN` | Authentication token |
| `GH_HOST` | Default GitHub host |
| `GH_REPO` | Default repository (owner/repo) |
| `GH_EDITOR` | Editor for gh |
| `GH_BROWSER` | Browser for --web |
| `GH_DEBUG` | Enable debug output (1) |
| `GH_PAGER` | Pager program |
| `NO_COLOR` | Disable colored output |
| `HTTPS_PROXY` | HTTP proxy |

---

## Recommended Aliases

```bash
# PRs
gh alias set prs 'pr list --author "@me"'
gh alias set prw 'pr list --search "review-requested:@me"'
gh alias set prm 'pr merge --squash --delete-branch'
gh alias set prc 'pr create --fill'

# Issues
gh alias set issues 'issue list --assignee "@me"'
gh alias set bugs 'issue list --label "bug"'

# CI
gh alias set ci 'run list --limit 5'
gh alias set ciw 'run watch'
gh alias set cir 'run rerun --failed'
```

---

## Common Patterns

### Tạo PR nhanh

```bash
git add . && git commit -m "message"
git push -u origin $(git branch --show-current)
gh pr create --fill
```

### Review và Merge

```bash
gh pr checkout 123
# ... test locally ...
gh pr review 123 --approve
gh pr merge 123 --squash --delete-branch
```

### Debug CI

```bash
gh run list --status failure --limit 5
gh run view --log-failed
gh run rerun --failed
```

### Tạo Release

```bash
gh release create v1.0.0 \
  ./dist/*.tar.gz \
  --generate-notes \
  --title "v1.0.0"
```

---

**[← Về trang chủ](/) | [Glossary →](glossary.md)**
