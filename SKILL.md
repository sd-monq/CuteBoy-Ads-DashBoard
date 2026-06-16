---
name: cuteboy-meta-ads-analysis
description: Analyze CuteBoy Meta Ads performance, identify winners/losers, and build live dashboards. Use when the user asks about ad performance, ROAS, budget waste, ad set/campaign analysis, audience creation, or wants a performance dashboard. Triggers on phrases like "วิเคราะห์โฆษณา", "ad set ไหนดี", "campaign ไหนเสียเงิน", "สร้าง dashboard", "เจาะลึก campaign", "retargeting audience".
---

# CuteBoy Meta Ads Analysis Skill

Reusable patterns and learnings from building a live Meta Ads dashboard for CuteBoy MKT. Use this skill when analyzing ad performance, building dashboards, or creating audiences.

## 🎯 Account Context

**Primary account:** CuteBoy Ads (`235336086497822`)
- Currency: THB (Thai Baht)
- Country: Thailand
- Avg account ROAS baseline: ~5-6x
- Avg CPR baseline: ~฿400

**Other accounts:**
- CuteBoy Shopee (`922488280056920`)
- MKT12 วาฬ 2 (`387586869139046`)

**Naming conventions observed:**
- Campaigns: `Meta_[objective]_[product-code]_[creative-type]` (e.g., `Meta_conversion_CC26-RGNR-JSBR_Text/Image`)
- Ad Sets: `CB_[campaign-tag]_[audience]` (e.g., `CB_CBRO_MMORPG`, `CB_ESPORTSMIDYEAR_FPS`)
- Live ad sets often named: `New Engagement Ad Set` or `Meta_awereness_Live_DD/MM/YYYY`

## 📊 Performance Thresholds

Use these thresholds when classifying ad performance:

| Tier | ROAS | Action |
|---|---|---|
| 🌟 Hero | ≥ 5x | Scale +50%, duplicate to test |
| ✓ Good | 2-5x | Hold, monitor weekly |
| ⚠ Mid | 1-2x | Optimize creative or audience |
| 🚩 Drag | < 1x | Pause within 3 days |

**Other key thresholds:**
- CTR < 0.5% = creative problem
- CTR 1-2% = baseline OK
- CTR > 3% = excellent creative
- Frequency > 4 = audience fatigue
- CPM > ฿40 = expensive (target ฿20-32)
- Landing page conversion < 5% = LP problem (not ad problem)

## 🛠 MCP Tool Patterns

### Get Ad Entities (most-used pattern)

```javascript
mcp__77decfdd-..._ads_get_ad_entities({
  ad_account_id: "235336086497822",  // String, not number
  level: "campaign" | "adset" | "ad",
  date_preset: "last_30d",  // OR use time_range
  fields: [
    "id", "name", "amount_spent", "impressions", "clicks",
    "ctr", "cpc", "cpm", "frequency", "reach",
    "results", "cost_per_result", "purchase_roas"
  ],
  filtering: [{
    field: "campaign.amount_spent",  // Must be "{level}.{field}"
    operator: "GREATER_THAN",
    value: ["0"]
  }],
  sort: "amount_spent_descending",
  limit: 50  // Higher = more timeout risk
})
```

### Valid date_preset values (Meta-native only)
`today, yesterday, this_month, last_month, this_quarter, last_3d, last_7d, last_14d, last_30d, last_90d, last_week_sun_sat, last_quarter, last_year, this_week_sun_today, this_year, maximum`

**For 60d, 120d, custom ranges** → use `time_range: JSON.stringify({since: "2026-01-01", until: "2026-05-11"})`

### Filter by Campaign/Ad Set

```javascript
filtering: [{
  field: "campaign.id",  // or "adset.id", "campaign.name"
  operator: "IN" | "CONTAIN" | "EQUAL",
  value: ["6964954366103"]
}]
```

### Unsupported fields (don't include in fields[])
- `campaign_name`, `effective_status`, `spend`, `adset_id`
- `actions:purchase`, `actions:offsite_conversion.fb_pixel_purchase`
- `cost_per_action_type:purchase`
- Use `results`, `cost_per_result`, `actions:omni_purchase` instead

## 🔍 Analysis Workflow

### Quick "Where is budget being wasted?"

1. Fetch ad sets `level=adset`, `last_30d`, filter `amount_spent > 0`
2. Identify drag tier (ROAS < 2 + spend > ฿1000)
3. Sum wasted spend = spend - revenue for those
4. Recommend pause + reallocation to heroes

### Deep dive into a single campaign

1. Find campaign: `level=campaign`, filter `campaign.name CONTAIN "<keyword>"`
2. Get its ad sets: `level=adset`, filter `campaign.id IN [<id>]`
3. Get its ads: `level=ad`, filter `campaign.id IN [<id>]`
4. Look at funnel from `all_conversion_types` (campaign-level only):
   - Impressions → Link clicks → LPV → ViewContent → ATC → IC → Purchase
   - Identify biggest drop %

### Find ad set heroes vs drags within an ad set

For each ad within target ad set, compare:
- Spend %, CTR, Frequency, CPR, ROAS
- Hero pattern: CTR > 2%, ROAS > 8x, Freq < 3
- Drag pattern: CPR > 2x account avg, ROAS < account avg

## 🎨 Dashboard Building Patterns

### Cowork Artifact Setup

```javascript
// HTML uses window.cowork.callMcpTool() for live data
const res = await window.cowork.callMcpTool(
  'mcp__77decfdd-4050-4738-869c-54d09d15b9b2__ads_get_ad_entities',
  params
);
```

### Response Parser (handles all MCP wrappers)

The MCP response can come in multiple shapes — use recursive parser:

```javascript
function deepExtractEntities(res, depth = 0) {
  if (depth > 5 || res == null) return null;
  if (typeof res === 'object') {
    if (Array.isArray(res.ad_entities)) return res.ad_entities;
    if (typeof res.ad_entities === 'string') {
      const inner = JSON.parse(res.ad_entities);  // double-encoded JSON
      if (Array.isArray(inner)) return inner;
    }
    if (Array.isArray(res.content)) {
      for (const c of res.content) {
        if (c?.text) {
          const parsed = JSON.parse(c.text);
          const result = deepExtractEntities(parsed, depth + 1);
          if (result) return result;
        }
      }
    }
  }
  // ... handle string responses
}
```

### Common Pitfalls

| Issue | Cause | Fix |
|---|---|---|
| "Unexpected token 'T', 'The connec'..." | MCP timeout, response is error text | Wrap JSON.parse in try/catch, show preview of raw response |
| "Cannot read 'callMcpTool'" | Opened HTML outside Cowork sidebar | Check `window.cowork` exists, show clear error |
| Parallel calls fail | Meta API rate limit | Fetch sequentially with 1.5s retry |
| Response has nested JSON | MCP wraps in content[].text | Use recursive deep extractor |

### Allowed CDN Libraries (only these, with exact integrity hashes)

```html
<!-- Chart.js v4 -->
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.5.0/dist/chart.umd.js"
  integrity="sha384-iU8HYtnGQ8Cy4zl7gbNMOhsDTTKX02BTXptVP/vqAWIaTfM7isw76iyZCsjL2eVi"
  crossorigin="anonymous"></script>

<!-- Grid.js v5 (sortable tables) -->
<script src="https://cdn.jsdelivr.net/npm/gridjs@5.0.2/dist/gridjs.umd.js"
  integrity="sha384-/XXDzxe4FsGiAe50i/u9pY/Vy/uX654MHB1xoc1BJNnH1WXHhqHga9g3q5tF4gj7"
  crossorigin="anonymous"></script>

<link rel="stylesheet"
  href="https://cdn.jsdelivr.net/npm/gridjs@5.0.2/dist/theme/mermaid.min.css"
  integrity="sha384-jZvDSsmGB9oGGT/4l9bHXGoAv1OxvG/cFmSo0dZaSqmBgvQTKDBFAMftlXTmMbNW"
  crossorigin="anonymous">
```

## 🎯 Audience Strategy Templates

### Custom Audiences (12 standard)
See `CuteBoy_Audience_Playbook.xlsx` Tab: 🔥 Custom Audiences

**Hot tier:**
- CB_HOT_ATC_NoPurchase_14d
- CB_HOT_IC_NoPurchase_14d
- CB_HOT_API_NoPurchase_7d
- CB_HOT_MSG_3plus_30d

**Warm tier:**
- CB_WARM_VC_NoATC_30d
- CB_WARM_LPV_NoVC_30d
- CB_WARM_VideoViewers_75pct_60d
- CB_WARM_PageEngagers_60d

**VIP tier:**
- CB_VIP_Purchasers_180d
- CB_VIP_Purchasers_All
- CB_VIP_MSG_Started_90d
- CB_VIP_VideoViewers_50pct_90d

### Lookalike Audiences (8 standard)
Always seeded with ≥100 TH users. Default size 1%, scale to 1-3%.

### Audience Stacks (3 ready-to-use recipes)
1. **Retargeting:** Hot/Warm in + Past Purchasers excluded
2. **Prospecting:** LAL 1% in + all Hot/Warm/VIP excluded (no overlap)
3. **Live Commerce:** Video viewers + Messaging + LAL_MSG_Buyers — optimize ThruPlay/Messaging (NOT Purchase for 4hr live)

## 🔴 Live Commerce Rules (Critical!)

**Don't:** Optimize 4-hour live ads for `Purchase` event → Meta can't get enough signal in 4 hours

**Do:**
- Optimization = `ThruPlay` or `Messaging` (Click to Message)
- Bid = Highest Volume
- 3-tier structure:
  - Pre-live (T-30min): 15% budget, reminder to past viewers
  - Live (0-4hr): 70% budget, ThruPlay/Messaging optimization
  - Post-live (T+24hr): 15% budget, retarget viewers
- Frequency cap: 3/day via Reach & Frequency campaign

## 💰 Budget Reallocation Heuristic

Quick rule: profit increases when budget shifts from drag → hero ads.

```
For each ad set:
  if ROAS >= 5 AND spend < 50% of max budget:
    increase budget +30-50%
  if ROAS < 2 AND spend > ฿1000:
    pause within 3 days
  if 2 <= ROAS < 5:
    monitor weekly, test creative variants
```

**Scale safely:** never increase by >50% in single step (breaks learning phase). Wait 3 days between scales.

## 📐 Key Calculations

```
Revenue        = Spend × ROAS
Profit         = Revenue - Spend
Profit Margin  = Profit / Revenue × 100%
CPR (Purchase) = Spend / Purchases
AOV            = Revenue / Purchases
Daily Spend    = Spend / Days in period
Hero Spend %   = Σ(spend of hero ad sets) / Total Spend × 100%
LP CVR         = Purchases / LandingPageViews × 100%
ATC CVR        = AddToCart / ViewContent × 100%
```

## 🚫 Things to Avoid

- ❌ Optimizing for "Onsite Conversion: Purchase" when sales close via DM/CF (use Messaging instead)
- ❌ Running 1 ad per ad set (always have ≥3 creatives for A/B test)
- ❌ Pausing ad sets without checking if they're warm/retargeting (low CTR + high ROAS = good retargeting)
- ❌ Scaling beyond 50% in one step (kills learning phase)
- ❌ Mixing Hot/Warm/VIP audiences in one ad set without exclusions (causes overlap)
- ❌ Using day_preset like "last_60d" or "last_120d" (Meta doesn't support — use time_range)

## 📦 Reusable Files

In workspace folder:
- `cuteboy-ads-dashboard.html` — Live dashboard (Cowork artifact)
- `CuteBoy_Audience_Playbook.xlsx` — Audience creation guide for team
- `CuteBoy_Ads_Report_2026-05-11.html` — Static snapshot template
- `README.md` — Project documentation
- `SKILL.md` — This file

## 🔄 Workflow Cheatsheet

**Daily check (5 min):**
1. Open dashboard artifact in Cowork sidebar
2. Click Reload
3. Look for Drag tier > 0 → pause if any
4. Check Fatigue (Freq ≥ 4) → swap creative

**Weekly review (30 min):**
1. Set date range to "Last 7 days"
2. Compare Heroes vs previous week
3. Reallocate budget from Mid to Heroes (+30%)
4. Check funnel drops in top campaigns

**Monthly planning (2 hours):**
1. Set date range to "Last month"
2. Export top performers as static report (HTML)
3. Update audience list (refresh customer list upload)
4. Review naming conventions, retire old audiences

---

**Last updated:** May 12, 2026
**Maintained by:** CuteBoy MKT Team
