# 中国信源 · 独立复算（README）

本目录让**第三者**照公开说明，自己把中国信源的公开数字重新数一遍。数不平就报错退出，不静默通过。

- `index.html` — 说明页（访客入口）
- `verify.sh` — 复算脚本（可下载直接跑）
- `README.md` — 本文件

## 怎么跑

```bash
bash verify.sh                      # 默认打 https://qianyuan.ltd/china-source
bash verify.sh https://qianyuan.ltd/china-source
bash verify.sh ./china-source       # 本地目录，离线复算
```

只依赖 `bash`、`curl`、`grep`。远程模式逐文件 GET；本地模式直接读文件。脚本只认公开 URL 与相对路径，不含内部路径、主机名、端口、凭据。

## 复算什么

只读**公开面**能拿到的东西（不读未上线的内部计数文件）：

| # | 项 | 计数口径（可逐字复核） |
|---|---|---|
| 1 | `cn/llms.txt` 实体条目数 | 匹配 `^[[:space:]]*\|.*\.jsonld` 的行数 |
| 2 | `en/llms.txt` 实体条目数 | 同上 |
| 3 | `sitemap.xml` 的 `<loc>` 条数 | `<loc>` 出现次数 |
| 4 | `index.html` 自称实体数 | 文本「共 N 条实体」里的 N |

判定：四项各自与下表期望值比对。**全对 ⇒ 末行 `DIFF=0`，退出码 0；任一不符 ⇒ 打印逐项 `FAIL`，退出码 1。**

### 期望值表

> 口径：以下数值于 **2026-10-17** 从**公开面文件**数出。数字变了就是变化信号，先按下面的「差异怎么读」判定。

| 项 | 期望值 | 取自哪天 | 哪个文件 | 哪个命令数出来的 |
|---|---|---|---|---|
| `cn/llms.txt` 实体条目 | **461** | 2026-10-17 | `china-source/cn/llms.txt` | `grep -cE '^\|.*\.jsonld' cn/llms.txt` |
| `en/llms.txt` 实体条目 | **461** | 2026-10-17 | `china-source/en/llms.txt` | `grep -cE '^\|.*\.jsonld' en/llms.txt` |
| `sitemap.xml` 的 `<loc>` | **926** | 2026-10-17 | `china-source/sitemap.xml` | `grep -c '<loc>' sitemap.xml` |
| `index.html` 自称实体数 | **922** | 2026-10-17 | `china-source/index.html` | 读文本「共 922 条实体」 |

`index.html` 里写的具体条数与上表**同源同值**（461 / 461 / 926 / 922）。脚本里的 `EXPECT_*` 与上表同值，改表要同时改脚本与 `index.html`。

## 差异怎么读

1. **差异 ≠ 造假，先看是不是版本滞后。** `llms.txt`、`sitemap.xml`、`index.html` 由不同生成步骤产出，更新节奏可以差一版。先比对各文件的 `Last-Modified`／本地 mtime，再判断。
2. 如果是**数字比期望值多**：通常是我们加了实体但这里没同步；按第 1 条查时间，确认后更新本表与 `verify.sh`。
3. 如果是**数字比期望值少**：可能是发布/同步缺口，先确认公开面是否真的少了，再查生成链。
4. 确认不是滞后、也不是发布缺口，才是内容问题。
5. 退出码不是 0/1 时：`2`=拿不到（网络失败／目标无法识别／缺 curl）；`3`=HTTP 非 200 或文件不存在（含 404）；`4`=内容解析不出条目（拿到错误页或格式变更）。这三种都是**红**，说明复算没跑完，不能当通过。

### 公开面内部一致性（2026-10-17 已收口）

- `sitemap.xml` 共 926 个 `<loc>` = **922 条实体 URL**（cn 461 + en 461）+ **4 条 trust 页**（`trust/{about,methodology,corrections,changelog}.jsonld`）。
- `llms.txt` 列 **922 条**（cn 461 + en 461），与 sitemap 的实体部分**一致**。
- 此前 `sitemap` 落后 `llms` 的 **24 条**（cn 12 + en 12，均为 `apec/*`）已于 **2026-10-17**（工单 CS-WO-20261017-02 格1）补齐，上表期望值同步 902 → **926**。
- `index.html` 自称 922 = cn 461 + en 461，与 `llms.txt` 一致。

## 失败分支（都红，都不许静默返回 0）

- 网络拿不到 / DNS 失败 / 超时 ⇒ `ERROR: 网络获取失败: <url> …`，退出码 2。
- 文件 404 / 非 200 ⇒ `ERROR: HTTP 404: <url>（文件不存在或不可读）`，退出码 3。
- 解析不出条目（拿到错误页、格式变更）⇒ `ERROR: 解析不出条目: <file> …`，退出码 4。

## 不检验什么

`DIFF=0` 只说明这四个数对得上，**不检验内容真假**。内容真伪看每条实体自带的来源字段与核验日期。
