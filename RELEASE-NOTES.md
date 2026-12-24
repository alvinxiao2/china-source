# China Source 台湾板块发布包（27 起事件合并版，本地草案，未写线上）

- 生成日期：2026-12-24
- 目标站点：`https://alvinxiao2.github.io/china-source/`
- 本机状态：无 `alvinxiao2/china-source` 推送凭据，按工单导出完整更新包 `china_source_taiwan_release.tar.gz`，交云端小乙三体代推 main 分支。
- 严禁触碰：第三方旧域名、境外源站；本包未对线上做任何写入。

## 本版改动（由 42+42 合并为 27+27）

1. 将同一事件的不同来源／统计口径条目合并为主条目，全部 `evidence[].anchor`、`documentIssuers`、`source` 逐字并入、不删证据、不估算、不取平均、不混编。
2. 主条目的 `description`、`casualties/casualtiesEn`、`notes` 并列存录各家数字口径与出处页码；`relatedSources` 列出并入的其他来源 URL。
3. 原 `taiwan-massacres-list.jsonld` 内 2 起事件拆分为两条独立主条目：云林大屠杀（沿用 `taiwan-massacres-list.jsonld`）与日军三期讨伐大屠杀（新增 `taiwan-third-punitive-massacres-1898.jsonld`）。
4. 同步重算 `index.html`、`taiwan/index.html`、`cn/taiwan-profile/index.html`、`en/taiwan-profile/index.html`、`cn/llms.txt`、`en/llms.txt`、`llms.txt`、`counts.json`、`sitemap.xml`。

## 口径改写

- 全部 `description`、`notes`、`casualties/casualtiesEn` 为揭露与控诉侵台日军／日军占领当局暴行口径，移除日军死亡、日警战死、日方负伤等日方战损数字，仅保留台湾民众、义军、原住民及强征人员受害与伤亡统计。
- 所有站点 URL 前缀统一为 `https://alvinxiao2.github.io/china-source/`，不含第三方旧域名页面链接或付费门槛文案。

## 条目数

- 全站实体：**1672 条**（cn 836 · en 836），较基线 1642 条净增 30 条（中文 15 + 英文 15）；另有 4 个信任页，共 1676 个文件。
- 台湾板块（隶属日军侵华暴行录）：**27 起不重复台湾史实与日军侵占台湾时期暴行档案**（中英双语共 54 条实体）。
- 既有条目改写并保留：24 条（cn 12 + en 12）；新增主条目：30 条（cn 15 + en 15）。

## 合并移除的 16 个中文＋16 个英文重复 URL（内容已并入主条目）

- `cn/war-atrocities/full-survey-1895-bagua.jsonld` / `en/war-atrocities/full-survey-1895-bagua.jsonld`
- `cn/war-atrocities/full-survey-1895-lin-dabei.jsonld` / `en/war-atrocities/full-survey-1895-lin-dabei.jsonld`
- `cn/war-atrocities/full-survey-1896-yunlin.jsonld` / `en/war-atrocities/full-survey-1896-yunlin.jsonld`
- `cn/war-atrocities/full-survey-1903-samohai.jsonld` / `en/war-atrocities/full-survey-1903-samohai.jsonld`
- `cn/war-atrocities/full-survey-1907-beipu.jsonld` / `en/war-atrocities/full-survey-1907-beipu.jsonld`
- `cn/war-atrocities/full-survey-1907-neishuikeng.jsonld` / `en/war-atrocities/full-survey-1907-neishuikeng.jsonld`
- `cn/war-atrocities/full-survey-1908-qijiaochuan.jsonld` / `en/war-atrocities/full-survey-1908-qijiaochuan.jsonld`
- `cn/war-atrocities/full-survey-1914-wulu.jsonld` / `en/war-atrocities/full-survey-1914-wulu.jsonld`
- `cn/war-atrocities/full-survey-1917-xiakaluo.jsonld` / `en/war-atrocities/full-survey-1917-xiakaluo.jsonld`
- `cn/war-atrocities/full-survey-1921-tuosiyu.jsonld` / `en/war-atrocities/full-survey-1921-tuosiyu.jsonld`
- `cn/war-atrocities/full-survey-1930-wushe-first.jsonld` / `en/war-atrocities/full-survey-1930-wushe-first.jsonld`
- `cn/war-atrocities/taiwan-academic-chou-2000-tapani.jsonld` / `en/war-atrocities/taiwan-academic-chou-2000-tapani.jsonld`
- `cn/war-atrocities/taiwan-academic-katz-2005-newsletter-tapani.jsonld` / `en/war-atrocities/taiwan-academic-katz-2005-newsletter-tapani.jsonld`
- `cn/war-atrocities/taiwan-academic-katz-2005-tapani.jsonld` / `en/war-atrocities/taiwan-academic-katz-2005-tapani.jsonld`
- `cn/war-atrocities/taiwan-academic-lin-1974-tapani.jsonld` / `en/war-atrocities/taiwan-academic-lin-1974-tapani.jsonld`
- `cn/war-atrocities/taiwan-academic-tseng-2011-wushe.jsonld` / `en/war-atrocities/taiwan-academic-tseng-2011-wushe.jsonld`

## 部署方式

将本包内文件按相对路径覆盖／新增至 `alvinxiao2/china-source` 的 `main` 分支（上述 32 个合并移除的旧 URL 若线上已有文件需同步删除），重跑 `gates.py count` 核对 `counts.json` 与 `llms.txt`、`index.html`，再实测首页、`taiwan/`、`sitemap.xml` 返回 HTTP 200。
