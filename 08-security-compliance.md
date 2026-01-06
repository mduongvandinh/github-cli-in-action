# Chương 8: Security & Compliance

<span class="time-badge">⏱️ 30 phút</span> <span class="level-badge level-advanced">🏢 Advanced</span>

---

<div class="learning-objectives">

## 🎯 Learning Objectives

Sau chương này, bạn sẽ có thể:

- [ ] Quản lý secrets an toàn với gh CLI
- [ ] Audit authentication và token permissions
- [ ] Tích hợp với secret scanning và Dependabot
- [ ] Tạo compliance reports tự động
- [ ] Implement security best practices cho team

</div>

---

<div class="version-compat">

## ⚠️ Version Compatibility

| Tính năng | gh version | Ghi chú |
|-----------|------------|---------|
| `gh secret` | 1.4+ | Manage secrets |
| `gh api` security endpoints | 2.0+ | Full API access |
| `gh attestation` | 2.49+ | Artifact attestation |
| Code scanning API | 2.10+ | Security alerts |

> **Note**: Một số tính năng security yêu cầu GitHub Advanced Security license.

</div>

---

## Tình huống thực tế

> **Security audit hàng quý** đang đến. Bạn cần review tất cả secrets, kiểm tra Dependabot alerts, và tạo compliance report cho 50+ repositories trong organization. Làm thủ công mất 2 ngày, với gh CLI chỉ cần 2 giờ.

---

## 1. Quản lý Secrets

### Repository Secrets

```bash
# Liệt kê secrets
gh secret list

# Output:
# NAME            UPDATED
# API_KEY         about 2 hours ago
# DATABASE_URL    about 1 month ago
# AWS_ACCESS_KEY  about 3 months ago
```

### Tạo/Update Secret

```bash
# Set secret (interactive - nhập giá trị)
gh secret set API_KEY

# Set từ stdin
echo "my-api-key-value" | gh secret set API_KEY

# Set từ file
gh secret set DATABASE_URL < db-credentials.txt

# Set từ environment variable
gh secret set AWS_ACCESS_KEY --body "$AWS_ACCESS_KEY"
```

### Xóa Secret

```bash
gh secret delete API_KEY
```

### Organization Secrets

```bash
# List org secrets
gh secret list --org mycompany

# Set org secret (visible to all repos)
gh secret set ORG_API_KEY --org mycompany

# Set org secret (visible to specific repos)
gh secret set ORG_API_KEY --org mycompany --repos "repo1,repo2,repo3"

# Set org secret (visible to private repos only)
gh secret set ORG_API_KEY --org mycompany --visibility private
```

### Environment Secrets

```bash
# List environment secrets
gh secret list --env production

# Set environment secret
gh secret set PROD_DATABASE_URL --env production
```

---

## 2. Audit Token Permissions

### Xem current token

```bash
gh auth status

# Output chi tiết scopes:
# ✓ Token scopes: gist, read:org, repo, workflow
```

### Refresh với scopes mới

```bash
# Thêm scopes
gh auth refresh --scopes "admin:org,delete_repo"

# Kiểm tra lại
gh auth status
```

### Token security checklist

```bash
#!/bin/bash
# token-audit.sh - Audit gh CLI tokens

echo "🔐 GitHub CLI Token Audit"
echo "========================="

# Check each host
for host in $(gh auth status 2>&1 | grep -oP '^\S+(?=:$)'); do
  echo ""
  echo "Host: $host"
  echo "---"

  # Get token info
  gh auth status --hostname "$host" 2>&1 | grep -E "(Logged in|Token scopes|Token:)"

  # Check token expiry (if applicable)
  gh api /user --hostname "$host" 2>/dev/null && echo "✅ Token valid" || echo "❌ Token invalid/expired"
done
```

---

## 3. Secret Scanning

### Xem secret scanning alerts

```bash
# List secret scanning alerts
gh api /repos/owner/repo/secret-scanning/alerts

# Formatted output
gh api /repos/owner/repo/secret-scanning/alerts \
  --jq '.[] | {number, state, secret_type, created_at}'
```

### Script audit secrets cho org

```bash
#!/bin/bash
# secret-scan-audit.sh

ORG="mycompany"
OUTPUT="secret-scan-report.csv"

echo "repo,alert_number,secret_type,state,created_at" > "$OUTPUT"

gh repo list "$ORG" --json name -q '.[].name' | while read repo; do
  gh api "/repos/$ORG/$repo/secret-scanning/alerts" 2>/dev/null | \
    jq -r --arg repo "$repo" '.[] | [$repo, .number, .secret_type, .state, .created_at] | @csv' >> "$OUTPUT"
done

echo "✅ Report saved to $OUTPUT"
echo "📊 Summary:"
echo "  Total alerts: $(tail -n +2 $OUTPUT | wc -l)"
echo "  Open alerts: $(grep -c ',open,' $OUTPUT)"
```

---

## 4. Dependabot Alerts

### Xem Dependabot alerts

```bash
# List alerts
gh api /repos/owner/repo/dependabot/alerts \
  --jq '.[] | {number, state, severity, package: .dependency.package.name}'
```

### Filter by severity

```bash
# Critical và High only
gh api /repos/owner/repo/dependabot/alerts \
  --jq '[.[] | select(.severity == "critical" or .severity == "high")]'
```

### Dismiss alert

```bash
# Dismiss với reason
gh api -X PATCH /repos/owner/repo/dependabot/alerts/123 \
  -f state=dismissed \
  -f dismissed_reason="tolerable_risk" \
  -f dismissed_comment="Risk accepted - internal tool only"
```

### Org-wide Dependabot report

```bash
#!/bin/bash
# dependabot-report.sh

ORG="mycompany"
echo "📊 Dependabot Security Report - $ORG"
echo "Generated: $(date)"
echo "=================================="

TOTAL_CRITICAL=0
TOTAL_HIGH=0
TOTAL_MEDIUM=0
TOTAL_LOW=0

gh repo list "$ORG" --limit 100 --json name -q '.[].name' | while read repo; do
  ALERTS=$(gh api "/repos/$ORG/$repo/dependabot/alerts" 2>/dev/null)

  if [ -n "$ALERTS" ] && [ "$ALERTS" != "[]" ]; then
    CRITICAL=$(echo "$ALERTS" | jq '[.[] | select(.state=="open" and .severity=="critical")] | length')
    HIGH=$(echo "$ALERTS" | jq '[.[] | select(.state=="open" and .severity=="high")] | length')

    if [ "$CRITICAL" -gt 0 ] || [ "$HIGH" -gt 0 ]; then
      echo ""
      echo "🔴 $repo"
      echo "   Critical: $CRITICAL | High: $HIGH"
    fi
  fi
done
```

---

## 5. Code Scanning (CodeQL)

### Xem code scanning alerts

```bash
# List alerts
gh api /repos/owner/repo/code-scanning/alerts \
  --jq '.[] | {number, state, severity, rule: .rule.id}'
```

### Filter open alerts

```bash
gh api /repos/owner/repo/code-scanning/alerts?state=open \
  --jq '.[] | {number, severity, rule: .rule.description}'
```

### Get alert details

```bash
gh api /repos/owner/repo/code-scanning/alerts/123
```

---

## 6. Compliance Reports

### Tạo Security Overview Report

```bash
#!/bin/bash
# security-report.sh - Comprehensive security report

ORG="mycompany"
DATE=$(date +%Y-%m-%d)
REPORT="security-report-$DATE.md"

cat > "$REPORT" << EOF
# Security Report - $ORG
**Generated:** $DATE

## Summary

EOF

# Count repos
REPO_COUNT=$(gh repo list "$ORG" --limit 1000 --json name -q 'length')
echo "- **Total Repositories:** $REPO_COUNT" >> "$REPORT"

# Count alerts
echo "" >> "$REPORT"
echo "## Dependabot Alerts" >> "$REPORT"
echo "" >> "$REPORT"
echo "| Repository | Critical | High | Medium | Low |" >> "$REPORT"
echo "|------------|----------|------|--------|-----|" >> "$REPORT"

gh repo list "$ORG" --limit 100 --json name -q '.[].name' | while read repo; do
  ALERTS=$(gh api "/repos/$ORG/$repo/dependabot/alerts" 2>/dev/null || echo "[]")

  CRITICAL=$(echo "$ALERTS" | jq '[.[] | select(.state=="open" and .severity=="critical")] | length')
  HIGH=$(echo "$ALERTS" | jq '[.[] | select(.state=="open" and .severity=="high")] | length')
  MEDIUM=$(echo "$ALERTS" | jq '[.[] | select(.state=="open" and .severity=="medium")] | length')
  LOW=$(echo "$ALERTS" | jq '[.[] | select(.state=="open" and .severity=="low")] | length')

  if [ "$CRITICAL" -gt 0 ] || [ "$HIGH" -gt 0 ] || [ "$MEDIUM" -gt 0 ]; then
    echo "| $repo | $CRITICAL | $HIGH | $MEDIUM | $LOW |" >> "$REPORT"
  fi
done

echo "" >> "$REPORT"
echo "## Secret Scanning" >> "$REPORT"
# ... thêm các sections khác

echo "✅ Report generated: $REPORT"
```

### Export to CSV for compliance

```bash
#!/bin/bash
# compliance-export.sh

ORG="mycompany"

# Export Dependabot alerts
echo "repo,alert_id,package,severity,state,created_at" > dependabot-alerts.csv
gh repo list "$ORG" --json name -q '.[].name' | while read repo; do
  gh api "/repos/$ORG/$repo/dependabot/alerts" 2>/dev/null | \
    jq -r --arg repo "$repo" \
    '.[] | [$repo, .number, .dependency.package.name, .severity, .state, .created_at] | @csv' \
    >> dependabot-alerts.csv
done

# Export code scanning alerts
echo "repo,alert_id,rule,severity,state" > code-scanning-alerts.csv
gh repo list "$ORG" --json name -q '.[].name' | while read repo; do
  gh api "/repos/$ORG/$repo/code-scanning/alerts" 2>/dev/null | \
    jq -r --arg repo "$repo" \
    '.[] | [$repo, .number, .rule.id, .rule.severity, .state] | @csv' \
    >> code-scanning-alerts.csv
done

echo "✅ Exported: dependabot-alerts.csv, code-scanning-alerts.csv"
```

---

## 7. Security Best Practices

### Token rotation script

```bash
#!/bin/bash
# rotate-secrets.sh - Rotate org secrets

ORG="mycompany"
SECRET_NAME="API_KEY"

# Generate new key (example)
NEW_KEY=$(openssl rand -hex 32)

# Update secret
echo "$NEW_KEY" | gh secret set "$SECRET_NAME" --org "$ORG"

# Log rotation
echo "$(date): Rotated $SECRET_NAME" >> secret-rotation.log

echo "✅ Secret rotated. Remember to update dependent services."
```

### Branch protection audit

```bash
#!/bin/bash
# branch-protection-audit.sh

ORG="mycompany"

echo "Branch Protection Audit"
echo "======================"

gh repo list "$ORG" --json name -q '.[].name' | while read repo; do
  PROTECTION=$(gh api "/repos/$ORG/$repo/branches/main/protection" 2>/dev/null)

  if [ -z "$PROTECTION" ] || [ "$PROTECTION" == "null" ]; then
    echo "❌ $repo - main branch NOT protected"
  else
    REVIEWS=$(echo "$PROTECTION" | jq '.required_pull_request_reviews.required_approving_review_count // 0')
    CHECKS=$(echo "$PROTECTION" | jq '.required_status_checks.strict // false')
    echo "✅ $repo - Reviews: $REVIEWS, Strict checks: $CHECKS"
  fi
done
```

---

<div class="case-study">

## 📊 Case Study: FinTech Corp - Security Compliance

**Tình huống**: FinTech Corp cần đáp ứng SOC 2 và PCI-DSS compliance. Yêu cầu audit hàng tháng cho 80+ repositories.

**Quy trình cũ** (thủ công):
- 2 security engineers, 3 ngày/tháng
- Manual review từng repo trên web
- Export data bằng tay vào Excel
- Hay thiếu sót repos mới

**Quy trình mới** (automated với gh CLI):

```bash
#!/bin/bash
# monthly-security-audit.sh

ORG="fintechcorp"
MONTH=$(date +%Y-%m)
REPORT_DIR="./reports/$MONTH"
mkdir -p "$REPORT_DIR"

echo "🔒 FinTech Corp Monthly Security Audit"
echo "Month: $MONTH"
echo "======================================"

# 1. Secret scanning
echo "📍 Running secret scanning audit..."
./secret-scan-audit.sh > "$REPORT_DIR/secrets.csv"

# 2. Dependabot alerts
echo "📍 Running Dependabot audit..."
./dependabot-report.sh > "$REPORT_DIR/dependabot.csv"

# 3. Code scanning
echo "📍 Running code scanning audit..."
./code-scan-report.sh > "$REPORT_DIR/code-scanning.csv"

# 4. Branch protection
echo "📍 Checking branch protection..."
./branch-protection-audit.sh > "$REPORT_DIR/branch-protection.txt"

# 5. Generate summary
echo "📍 Generating summary..."
cat > "$REPORT_DIR/SUMMARY.md" << EOF
# Security Audit Summary - $MONTH

## Metrics
- Repositories scanned: $(gh repo list $ORG --json name -q 'length')
- Critical Dependabot alerts: $(grep -c 'critical' "$REPORT_DIR/dependabot.csv")
- Open secret scanning alerts: $(grep -c 'open' "$REPORT_DIR/secrets.csv")
- Unprotected branches: $(grep -c '❌' "$REPORT_DIR/branch-protection.txt")

## Action Items
$(grep '❌\|critical' "$REPORT_DIR"/*.* | head -20)

## Sign-off
- [ ] Security Team Lead
- [ ] CISO
EOF

echo "✅ Audit complete! Reports in $REPORT_DIR"
```

**Kết quả**:

| Metric | Trước | Sau | Cải thiện |
|--------|-------|-----|-----------|
| Audit time | 3 ngày | 2 giờ | **-97%** |
| Coverage | ~85% | 100% | **+18%** |
| Missed vulnerabilities | 5-10/month | 0 | **-100%** |
| Compliance score | 78% | 96% | **+23%** |

**Automation schedule**:
```yaml
# .github/workflows/security-audit.yml
name: Monthly Security Audit
on:
  schedule:
    - cron: '0 0 1 * *'  # First day of month

jobs:
  audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Run audit
        env:
          GH_TOKEN: ${{ secrets.AUDIT_TOKEN }}
        run: ./monthly-security-audit.sh
      - name: Upload reports
        uses: actions/upload-artifact@v4
        with:
          name: security-reports
          path: ./reports/
```

</div>

---

<div class="exercise">

## ✅ Bài tập thực hành

### Task 1: Secret management
- [ ] Liệt kê secrets trong repo của bạn
- [ ] Tạo một test secret
- [ ] Xóa test secret

```bash
gh secret list
gh secret set TEST_SECRET --body "test-value"
gh secret delete TEST_SECRET
```

### Task 2: Security audit
- [ ] Xem Dependabot alerts (nếu có)
- [ ] Tạo script đơn giản để count alerts

```bash
# Xem alerts
gh api /repos/YOUR-USERNAME/YOUR-REPO/dependabot/alerts 2>/dev/null || echo "No alerts or feature not enabled"

# Count script
gh api /repos/YOUR-USERNAME/YOUR-REPO/dependabot/alerts 2>/dev/null | jq 'length'
```

### Task 3: Token audit
- [ ] Kiểm tra token scopes hiện tại
- [ ] Verify token vẫn valid

```bash
gh auth status
gh api /user
```

</div>

---

## Bảng tham chiếu nhanh

| Lệnh | Mô tả |
|------|-------|
| `gh secret list` | List secrets |
| `gh secret set NAME` | Create/update secret |
| `gh secret delete NAME` | Delete secret |
| `gh auth status` | Check token info |
| `gh auth refresh --scopes` | Update token scopes |
| `gh api /repos/.../dependabot/alerts` | Get Dependabot alerts |
| `gh api /repos/.../secret-scanning/alerts` | Get secret scanning alerts |
| `gh api /repos/.../code-scanning/alerts` | Get code scanning alerts |

---

**Tiếp theo: [Chương 9: Scripting quy mô lớn →](09-scripting-quy-mo.md)**
