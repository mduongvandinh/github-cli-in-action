# Chương 9: Scripting quy mô lớn

<span class="time-badge">⏱️ 35 phút</span> <span class="level-badge level-advanced">🏢 Advanced</span>

---

<div class="learning-objectives">

## 🎯 Learning Objectives

Sau chương này, bạn sẽ có thể:

- [ ] Viết scripts batch operations cho nhiều repos
- [ ] Sử dụng gh api hiệu quả với pagination
- [ ] Tạo custom aliases và extensions
- [ ] Handle errors và retry logic
- [ ] Tích hợp gh CLI với CI/CD pipelines
- [ ] Optimize performance cho large-scale operations

</div>

---

<div class="version-compat">

## ⚠️ Version Compatibility

| Tính năng | gh version | Ghi chú |
|-----------|------------|---------|
| `gh api --paginate` | 1.4+ | Auto pagination |
| `gh alias set` | 1.0+ | Custom aliases |
| `gh extension` | 2.0+ | Extensions system |
| `--jq` filtering | 1.9+ | JQ integration |
| `--template` | 1.9+ | Go templates |

</div>

---

## Tình huống thực tế

> **DevOps task**: Cập nhật GitHub Actions workflow cho 100+ repositories trong organization. Làm thủ công mất 1 tuần. Với scripting, xong trong 1 giờ.

---

## 1. gh api - Foundation cho Scripting

### Basic API calls

```bash
# GET request
gh api /user

# POST request
gh api /repos/owner/repo/issues -f title="New issue" -f body="Description"

# PATCH request
gh api -X PATCH /repos/owner/repo -f description="Updated description"

# DELETE request
gh api -X DELETE /repos/owner/repo/issues/123/labels/bug
```

### JSON output và filtering

```bash
# Raw JSON output
gh api /repos/owner/repo

# Filter với --jq
gh api /repos/owner/repo --jq '.full_name, .stargazers_count'

# Multiple fields
gh api /user/repos --jq '.[] | {name, stars: .stargazers_count}'
```

### Pagination

```bash
# Auto paginate (lấy tất cả results)
gh api /orgs/myorg/repos --paginate

# Paginate với processing
gh api /orgs/myorg/repos --paginate --jq '.[].name'

# Manual pagination
gh api '/orgs/myorg/repos?per_page=100&page=1'
gh api '/orgs/myorg/repos?per_page=100&page=2'
```

### Custom headers

```bash
# Specify API version
gh api /repos/owner/repo \
  -H "X-GitHub-Api-Version: 2022-11-28"

# Accept different media types
gh api /repos/owner/repo/readme \
  -H "Accept: application/vnd.github.raw"
```

---

## 2. Batch Operations

### Update nhiều repos

```bash
#!/bin/bash
# update-all-repos.sh - Update description cho tất cả repos

ORG="mycompany"
NEW_DESCRIPTION="Updated by automation script"

gh repo list "$ORG" --json name -q '.[].name' | while read repo; do
  echo "Updating $ORG/$repo..."
  gh api -X PATCH "/repos/$ORG/$repo" \
    -f description="$NEW_DESCRIPTION" \
    --silent
done

echo "✅ Done!"
```

### Add collaborator cho nhiều repos

```bash
#!/bin/bash
# add-collaborator.sh

ORG="mycompany"
USER="new-developer"
PERMISSION="push"

for repo in repo1 repo2 repo3; do
  echo "Adding $USER to $repo..."
  gh api -X PUT "/repos/$ORG/$repo/collaborators/$USER" \
    -f permission="$PERMISSION"
done
```

### Create issues across repos

```bash
#!/bin/bash
# create-tracking-issues.sh

ORG="mycompany"
TITLE="[Action Required] Update to Node 20"
BODY="Please update your project to Node 20 by end of Q1."
LABELS="maintenance,priority:high"

gh repo list "$ORG" --json name,primaryLanguage \
  --jq '.[] | select(.primaryLanguage.name == "JavaScript") | .name' | \
while read repo; do
  echo "Creating issue in $repo..."
  gh issue create \
    --repo "$ORG/$repo" \
    --title "$TITLE" \
    --body "$BODY" \
    --label "$LABELS"
done
```

### Bulk PR merge

```bash
#!/bin/bash
# merge-dependabot-prs.sh - Auto-merge Dependabot PRs

ORG="mycompany"

gh repo list "$ORG" --json name -q '.[].name' | while read repo; do
  # List Dependabot PRs
  gh pr list --repo "$ORG/$repo" --author "dependabot[bot]" --json number -q '.[].number' | \
  while read pr_num; do
    echo "Merging PR #$pr_num in $repo..."

    # Check if approved and CI passed
    STATUS=$(gh pr view "$pr_num" --repo "$ORG/$repo" --json reviewDecision,statusCheckRollup \
      -q 'if .reviewDecision == "APPROVED" and ([.statusCheckRollup[].conclusion] | all(. == "SUCCESS")) then "ready" else "not_ready" end')

    if [ "$STATUS" == "ready" ]; then
      gh pr merge "$pr_num" --repo "$ORG/$repo" --squash --delete-branch
      echo "  ✅ Merged"
    else
      echo "  ⏳ Not ready yet"
    fi
  done
done
```

---

## 3. Error Handling và Retry

### Basic error handling

```bash
#!/bin/bash
# safe-operation.sh

set -e  # Exit on error

# Trap errors
trap 'echo "❌ Error on line $LINENO"; exit 1' ERR

# Function with error handling
update_repo() {
  local repo=$1

  if ! gh api "/repos/$repo" &>/dev/null; then
    echo "⚠️ Repo $repo not found, skipping..."
    return 1
  fi

  gh api -X PATCH "/repos/$repo" -f description="Updated"
  echo "✅ $repo updated"
}

# Main
for repo in repo1 repo2 repo3; do
  update_repo "myorg/$repo" || continue
done
```

### Retry logic

```bash
#!/bin/bash
# with-retry.sh

MAX_RETRIES=3
RETRY_DELAY=5

retry() {
  local cmd="$@"
  local retries=0

  while [ $retries -lt $MAX_RETRIES ]; do
    if eval "$cmd"; then
      return 0
    fi

    retries=$((retries + 1))
    echo "⚠️ Attempt $retries failed, retrying in ${RETRY_DELAY}s..."
    sleep $RETRY_DELAY
  done

  echo "❌ Failed after $MAX_RETRIES attempts"
  return 1
}

# Usage
retry "gh api /repos/myorg/myrepo"
```

### Rate limit handling

```bash
#!/bin/bash
# rate-limit-aware.sh

check_rate_limit() {
  local remaining=$(gh api /rate_limit --jq '.rate.remaining')
  local reset=$(gh api /rate_limit --jq '.rate.reset')

  if [ "$remaining" -lt 10 ]; then
    local wait_time=$((reset - $(date +%s)))
    echo "⚠️ Rate limit low ($remaining remaining). Waiting ${wait_time}s..."
    sleep "$wait_time"
  fi
}

# Usage in loop
gh repo list myorg --json name -q '.[].name' | while read repo; do
  check_rate_limit
  gh api "/repos/myorg/$repo"
done
```

---

## 4. Custom Aliases

### Tạo alias

```bash
# Simple alias
gh alias set prs 'pr list --author "@me"'

# Alias với arguments
gh alias set clone-org 'repo list $1 --json name -q ".[].name" | xargs -I {} gh repo clone $1/{}'

# Complex alias với shell
gh alias set --shell recent-prs 'gh pr list --json number,title,updatedAt --jq "sort_by(.updatedAt) | reverse | .[0:5]"'
```

### Xem và quản lý aliases

```bash
# List aliases
gh alias list

# Delete alias
gh alias delete prs

# Import aliases từ file
cat aliases.yml | gh alias import
```

### Alias file mẫu

```yaml
# ~/.config/gh/aliases.yml

# PR shortcuts
prs: pr list --author "@me"
prw: pr list --search "review-requested:@me"
prm: pr merge --squash --delete-branch

# Issue shortcuts
myissues: issue list --assignee "@me"
bugs: issue list --label "bug"

# Repo shortcuts
repos: repo list --limit 20

# CI shortcuts
ci: run list --limit 5
ciw: run watch

# Complex operations
sync-fork: |
  !gh repo sync && git pull
```

---

## 5. gh Extensions

### Tìm và cài extensions

```bash
# Search extensions
gh extension search

# Install extension
gh extension install github/gh-copilot
gh extension install dlvhdr/gh-dash

# List installed
gh extension list

# Upgrade all
gh extension upgrade --all

# Remove extension
gh extension remove gh-dash
```

### Tạo custom extension

```bash
# Tạo extension mới
gh extension create my-extension
cd gh-my-extension

# Structure:
# gh-my-extension/
# ├── gh-my-extension (executable script)
# └── README.md
```

**Ví dụ extension script:**

```bash
#!/bin/bash
# gh-my-extension - Custom extension

case "$1" in
  "stats")
    echo "📊 Repository Statistics"
    gh api /repos/{owner}/{repo} --jq '{
      stars: .stargazers_count,
      forks: .forks_count,
      issues: .open_issues_count
    }'
    ;;
  "cleanup")
    echo "🧹 Cleaning up merged branches..."
    git branch --merged | grep -v "main\|master" | xargs -r git branch -d
    ;;
  *)
    echo "Usage: gh my-extension [stats|cleanup]"
    ;;
esac
```

### Install local extension

```bash
# Install từ local directory
gh extension install .

# Test
gh my-extension stats
```

---

## 6. CI/CD Integration

### GitHub Actions với gh

```yaml
# .github/workflows/automation.yml
name: Automated Tasks

on:
  schedule:
    - cron: '0 9 * * 1'  # Monday 9am

jobs:
  weekly-report:
    runs-on: ubuntu-latest
    steps:
      - name: Generate PR report
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        run: |
          echo "# Weekly PR Report" > report.md
          echo "" >> report.md
          echo "## Open PRs" >> report.md
          gh pr list --state open --json number,title,author \
            --template '{{range .}}- #{{.number}} {{.title}} by @{{.author.login}}{{"\n"}}{{end}}' >> report.md

      - name: Post to Slack
        # ... send report to Slack
```

### Jenkins integration

```groovy
// Jenkinsfile
pipeline {
  agent any

  environment {
    GH_TOKEN = credentials('github-token')
  }

  stages {
    stage('Create Release') {
      steps {
        sh '''
          gh release create v${BUILD_NUMBER} \
            --title "Build ${BUILD_NUMBER}" \
            --generate-notes
        '''
      }
    }
  }
}
```

### GitLab CI integration

```yaml
# .gitlab-ci.yml
sync-to-github:
  script:
    - |
      # Install gh
      curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
      apt update && apt install gh -y

      # Authenticate
      echo "$GH_TOKEN" | gh auth login --with-token

      # Create mirror PR
      gh pr create --repo github-org/repo \
        --title "Sync from GitLab" \
        --body "Automated sync"
```

---

## 7. Performance Optimization

### Parallel execution

```bash
#!/bin/bash
# parallel-update.sh - Update repos in parallel

ORG="mycompany"
MAX_PARALLEL=10

update_repo() {
  local repo=$1
  gh api -X PATCH "/repos/$ORG/$repo" -f description="Updated" --silent
  echo "✅ $repo"
}

export -f update_repo
export ORG

gh repo list "$ORG" --json name -q '.[].name' | \
  xargs -P "$MAX_PARALLEL" -I {} bash -c 'update_repo "{}"'
```

### Caching results

```bash
#!/bin/bash
# cached-operation.sh

CACHE_DIR="$HOME/.cache/gh-scripts"
CACHE_TTL=3600  # 1 hour

mkdir -p "$CACHE_DIR"

get_repos() {
  local org=$1
  local cache_file="$CACHE_DIR/${org}-repos.json"

  # Check cache
  if [ -f "$cache_file" ]; then
    local age=$(($(date +%s) - $(stat -f %m "$cache_file" 2>/dev/null || stat -c %Y "$cache_file")))
    if [ "$age" -lt "$CACHE_TTL" ]; then
      cat "$cache_file"
      return
    fi
  fi

  # Fetch and cache
  gh repo list "$org" --json name,url --limit 1000 > "$cache_file"
  cat "$cache_file"
}

# Usage
get_repos "mycompany" | jq '.[].name'
```

### Batch API requests

```bash
#!/bin/bash
# batch-api.sh - Use GraphQL for batch operations

gh api graphql -f query='
  query {
    repository(owner: "owner", name: "repo") {
      issues(first: 100, states: OPEN) {
        nodes {
          number
          title
          labels(first: 10) {
            nodes { name }
          }
        }
      }
      pullRequests(first: 100, states: OPEN) {
        nodes {
          number
          title
          reviewDecision
        }
      }
    }
  }
'
```

---

<div class="case-study">

## 📊 Case Study: Tech Corp - Migration Project

**Tình huống**: Tech Corp cần migrate 200+ repos từ GitHub Enterprise Server 3.4 lên 3.10, đồng thời update tất cả GitHub Actions workflows.

**Scope**:
- 200 repositories
- 500+ workflow files
- 150 developers affected
- Deadline: 2 weeks

**Script chính**:

```bash
#!/bin/bash
# migration-script.sh

ORG="techcorp"
OLD_RUNNER="ubuntu-20.04"
NEW_RUNNER="ubuntu-22.04"
LOG_FILE="migration-$(date +%Y%m%d).log"

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

update_workflows() {
  local repo=$1
  log "Processing $repo..."

  # Clone repo
  gh repo clone "$ORG/$repo" "/tmp/$repo" -- --depth 1

  # Find and update workflow files
  find "/tmp/$repo/.github/workflows" -name "*.yml" -o -name "*.yaml" 2>/dev/null | while read file; do
    if grep -q "$OLD_RUNNER" "$file"; then
      sed -i "s/$OLD_RUNNER/$NEW_RUNNER/g" "$file"
      log "  Updated: $file"
    fi
  done

  # Create PR if changes
  cd "/tmp/$repo"
  if [ -n "$(git status --porcelain)" ]; then
    git checkout -b "automation/update-runners"
    git add .
    git commit -m "chore: Update GitHub Actions runners to $NEW_RUNNER"
    git push -u origin "automation/update-runners"

    gh pr create \
      --title "chore: Update GitHub Actions runners" \
      --body "Automated update from $OLD_RUNNER to $NEW_RUNNER" \
      --label "automation"

    log "  ✅ PR created for $repo"
  else
    log "  ℹ️ No changes needed for $repo"
  fi

  # Cleanup
  rm -rf "/tmp/$repo"
}

export -f update_workflows log
export ORG OLD_RUNNER NEW_RUNNER LOG_FILE

# Run in parallel
log "Starting migration..."
gh repo list "$ORG" --json name -q '.[].name' | \
  xargs -P 5 -I {} bash -c 'update_workflows "{}"'

log "Migration complete!"
log "Summary: $(grep -c '✅' $LOG_FILE) PRs created"
```

**Kết quả**:

| Metric | Estimate | Actual |
|--------|----------|--------|
| Time to complete | 2 weeks | 3 days |
| Manual work | 200+ hours | 4 hours |
| Errors | Expected 10-20 | 2 |
| PRs created | 200 | 187 (13 repos không cần update) |

**Lessons Learned**:
1. Always test trên 5-10 repos trước
2. Parallel execution giảm thời gian 80%
3. Logging chi tiết giúp debug nhanh
4. Rate limiting cần được handle

</div>

---

<div class="exercise">

## ✅ Bài tập thực hành

### Task 1: Basic scripting
- [ ] Viết script liệt kê tất cả repos của bạn với star count

```bash
#!/bin/bash
# my-repos-stats.sh
gh api /user/repos --jq '.[] | "\(.name): \(.stargazers_count) stars"'
```

### Task 2: Create aliases
- [ ] Tạo alias `mypr` để list PRs của bạn
- [ ] Tạo alias `review` để list PRs cần review

```bash
gh alias set mypr 'pr list --author "@me"'
gh alias set review 'pr list --search "review-requested:@me"'

# Test
gh mypr
gh review
```

### Task 3: Error handling
- [ ] Viết script với retry logic

```bash
#!/bin/bash
# retry-demo.sh

retry() {
  local n=0
  local max=3
  until [ $n -ge $max ]; do
    "$@" && return 0
    n=$((n+1))
    echo "Retry $n/$max..."
    sleep 2
  done
  return 1
}

retry gh api /user
```

</div>

---

## Bảng tham chiếu nhanh

| Lệnh | Mô tả |
|------|-------|
| `gh api ENDPOINT` | Make API request |
| `gh api --paginate` | Auto-paginate results |
| `gh api --jq 'FILTER'` | Filter JSON output |
| `gh alias set NAME CMD` | Create alias |
| `gh alias list` | List aliases |
| `gh extension install` | Install extension |
| `gh extension create` | Create new extension |

### Useful jq filters

| Filter | Mô tả |
|--------|-------|
| `.[]` | Iterate array |
| `.name` | Get field |
| `select(.x == "y")` | Filter |
| `sort_by(.field)` | Sort |
| `[limit(10; .[])]` | Limit results |

---

**Tiếp theo: [Chương 10: Tips & Troubleshooting →](10-tips-troubleshooting.md)**
