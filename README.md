# CuteBoy Ads — Performance Dashboard

Live performance dashboard for CuteBoy Meta Ads accounts. Built with Claude Cowork + Meta Ads MCP integration.

![Status](https://img.shields.io/badge/status-active-success)
![Version](https://img.shields.io/badge/version-v4-blue)
![Platform](https://img.shields.io/badge/platform-Claude%20Cowork-purple)

## 📊 Overview

Real-time dashboard pulling data from Meta Ads API via Claude Cowork's MCP integration. Designed for the CuteBoy MKT team to track ad performance, identify winners/losers, and make data-driven optimization decisions.

### Connected Ad Accounts
- **CuteBoy Ads** (`235336086497822`)
- **CuteBoy Shopee** (`922488280056920`)
- **MKT12 วาฬ 2** (`387586869139046`)

## ✨ Features

### 📅 Time Range Selection
- Preset ranges: 3d, 7d, 14d, 30d, 60d, 90d, 120d
- This month / Last month
- Year-to-date 2026 (since Jan 1, 2026)
- **Custom date picker** — any range from 2026-01-01 to yesterday

### 📊 KPIs (3 Categories, 18 metrics)

**💵 Financial Performance**
- Revenue (ยอดขาย) with profit/loss indicator
- Total Spend + daily burn rate
- Account ROAS + profit margin %
- Purchases + daily rate
- Average CPR (Cost Per Result)
- AOV (Average Order Value)

**📣 Reach & Engagement**
- Impressions
- Reach (unique users)
- Frequency + health status (✓ Healthy / ⚠ Fatigue)
- CPM (Cost per 1000 impressions)
- CPC (Cost per click)
- Average CTR

**🎯 Portfolio Health**
- 🌟 Heroes count + spend (ROAS ≥ 5)
- ⚠ Mid count + spend (ROAS 2-5)
- 🚩 Drag count + spend (ROAS < 2)
- Hero Spend Share %
- Days tracked
- Active Campaigns count

### 🏆 Tables
- **Campaigns** — sorted by Revenue
- **Ad Sets** — sorted by Revenue, with status tags
- **Top 15 Ads** — drill-down view

### 📈 Charts
- ROAS by Ad Set (horizontal bar, color-coded by performance tier)
- Revenue vs Spend comparison (grouped bar chart)

### 💡 Auto Insights
Automatically generated insights:
- 🌟 Top Revenue Generator
- 🚩 Drag Alert (ROAS < 2 ad sets)
- ⏰ Fatigue Warning (frequency ≥ 4)
- 💸 Wasted Spend (0-purchase ad sets)
- 🎯 Best Ad Creative

## 🔧 Tech Stack

- **HTML/CSS/JS** — self-contained single file
- **Chart.js 4.5** — visualizations
- **Grid.js 5.0** — sortable/searchable tables
- **Claude Cowork** — runtime environment, MCP bridge
- **Meta Ads MCP** — live data source

## 🚀 How to Use

### Open Dashboard
1. In Claude Cowork sidebar, find artifact: `cuteboy-ads-dashboard`
2. Click to open in the right panel
3. Dashboard auto-loads with last selected filters

### Refresh Data
- Click **↻ Reload** button in header
- Or change Account/Time/View to trigger auto-reload

### Custom Date Range
1. Select **🎯 Custom Range...** in Time dropdown
2. Pick From/To dates (min: 2026-01-01)
3. Data loads automatically

## 📋 Key Findings (as of May 12, 2026)

### Top Performers (30-day)
| Campaign | Spend | ROAS | Revenue |
|---|---|---|---|
| Meta_conversion_CC26-RGNR-JSBR | ฿14,964 | 9.75x | ฿145,899 |
| Meta_conversion_MI26-MISM-JSBL | ฿20,201 | 4.07x | ฿82,217 |
| Meta_conversion_BT26-SM26-JSPK | ฿10,215 | 3.56x | ฿36,365 |

### Drag Campaigns (Pause Recommended)
- 4 Live awareness campaigns with ROAS < 1.0x — wasting ฿12,000/30 days

### Action Plan
1. Pause drag campaigns → save ฿12,000/month
2. Scale CC26-RGNR-JSBR +50% → +฿70k revenue/month projected
3. Fix landing page on ESPORTSMIDYEAR (95% drop View Content → ATC)
4. Build retargeting + lookalike audiences (see playbook)

## 📂 Related Files

- `cuteboy-ads-dashboard.html` — Dashboard source (in Cowork artifacts)
- `CuteBoy_Audience_Playbook.xlsx` — 12 custom audiences + 8 lookalikes
- `CuteBoy_Ads_Report_2026-05-11.html` — Static snapshot report
- `SKILL.md` — Reusable patterns for Meta Ads analysis

## 🔒 Privacy

Dashboard runs entirely in Cowork sandbox. Data fetched via authenticated MCP — no credentials exposed in code. Static reports can be safely shared via Google Drive with team.

## 📜 Version History

- **v4** (May 12, 2026) — Custom date range + 11 new KPIs (CPM/CPC/Frequency/Reach/Portfolio Health)
- **v3** (May 12, 2026) — Campaign-level view + period display + last refreshed timestamp
- **v2** (May 11, 2026) — Resilient parser, retry logic, partial render
- **v1** (May 11, 2026) — Initial release with KPIs + tables + insights

---

Built by CuteBoy MKT Team · Powered by Claude Cowork + Meta Ads MCP
