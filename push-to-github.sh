#!/bin/bash
# CuteBoy Ads Dashboard — Push to GitHub (v2)
# วิธีใช้: เปิด Terminal → cd ไปที่โฟลเดอร์นี้ → bash push-to-github.sh
# หรือดับเบิลคลิก: chmod +x push-to-github.sh แล้วดับเบิลคลิกใน Finder

set -e

cd "$(dirname "$0")"

echo "🎯 CuteBoy Ads Dashboard — Push to GitHub"
echo "Repository: https://github.com/sd-monq/CuteBoy-Ads-DashBoard"
echo "Date: $(date '+%Y-%m-%d %H:%M')"
echo ""

# 1. Clean up any leftover lock files
echo "🧹 Cleaning lock files..."
rm -f .git/index.lock 2>/dev/null || true

# 2. Set git author (if not set)
git config user.email "mamoninted@gmail.com"
git config user.name "Mon (CuteBoy MKT)"

# 3. Show current status
echo ""
echo "📋 Current status:"
git status --short

# 4. Stage all files (including new ones)
echo ""
echo "📦 Staging all files..."
git add -A

# 5. Check if anything to commit
if git diff --cached --quiet; then
  echo ""
  echo "ℹ️  Nothing new to commit — already up to date"
  exit 0
fi

# 6. Show what will be committed
echo ""
echo "✅ Files to be committed:"
git status --short

# 7. Commit with today's date in message
COMMIT_DATE=$(date '+%Y-%m-%d')
echo ""
echo "💾 Committing..."
git commit -m "Update dashboard $COMMIT_DATE — daily refresh

Auto-generated daily push from CuteBoy MKT.
- Latest Meta Ads data refresh
- Performance snapshots
- Updated playbook + audience targeting"

# 8. Push to GitHub
echo ""
echo "🚀 Pushing to GitHub..."
git push origin main

echo ""
echo "✅ Done! View your repo at:"
echo "   https://github.com/sd-monq/CuteBoy-Ads-DashBoard"
echo ""
echo "💡 Public team URL (after enabling GitHub Pages):"
echo "   https://sd-monq.github.io/CuteBoy-Ads-DashBoard/CuteBoy_Ads_Dashboard_Team.html"
echo "   https://sd-monq.github.io/CuteBoy-Ads-DashBoard/CuteBoy_Winning_Playbook_Jun2026.html"
