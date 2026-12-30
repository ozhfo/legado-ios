# 失效书源复测清单（final.json 204 条）

- 2026-12-25 复测原清单的 30 条失效源，并以 166 晋江 wap 作对照。改动 4 条书源，10 条转为部分可用，20 条仍未验证到作品正文。
- 序号为 `final.json` 的零基下标。历史交接写了 26 条已修复，原表可核对的明细为 25 条，按明细计数。
- `importVerifiedPack` 通过，204 条可唯一导入。11:40 的 `report.md` 和 `sources.json` 是 203 条的历史基线。

## 一、此前已修复并复测通过（25 条有明细）

| 序号 | 名称 | 修复要点 |
|---:|---|---|
| 0 | 速读谷 | 域名迁至 sudugu.cc，搜索/目录/正文规则重写 |
| 18 | 爱看小说 | 迁至 m.2kk.la（301） |
| 19 | 福书网 | 搜索改为直接 POST `/e/search/index.php`，去掉 `java.connect().raw()` |
| 23 | 小说旗 | 迁至 www.ixs7.com，POST `/search.html` 搜索、`id.alistbox` 解析、`div#list dl` 目录 |
| 29 | 丫丫小说网 | 迁至 xiangshu100.cc，搜索/目录/正文重写 |
| 32 | 御宅屋 | 迁至 blnovel.cc |
| 37 | 小说旗(m.ixs7.com) | 迁至 m.ixs7.com，规则按手机站重写 |
| 40 | 爱下书网 | 迁至 aixiashu.la |
| 50 | 优四小说网 | 迁至 8xiaoshuo.net，仅换域名 |
| 62 | 笔趣阁(m.aibqu.com) | 迁至 m.aibqu.com |
| 75 | 得间·男生 | 搜索改用 m.idejian.com/search/do（原 www 搜索页被挑战页拦截） |
| 91 | 笔趣阁(xinbqg.com) | 迁至 iinbqg.com |
| 99 | 天下书盟 | 迁至 m.fbook.net，搜索改 GET `/Content/Search?k=&q=0`，正文用 class.chapter-text；自版权书，18 本探针搜不到属正常 |
| 103 | 全本小说网 | 搜索可用，但缺桌面 UA 时返回空；补齐 UA/Referer 后通过 |
| 105 | 沙漠小说 | 搜索选项原为单引号导致引擎按 GET 发送；改标准 JSON 双引号后通过 |
| 117 | 掌阅小说 | 搜索改 https `?keyWord=`，搜索/详情/目录/正文选择器更新（class.read_c） |
| 118 | 得间 | 规则本身正常；馆藏无斗破/诡秘（用站内书复测通过） |
| 119 | 得间·女生 | 同 75，搜索改 m.idejian.com/search/do |
| 130 | 若初文学 | search.ruochu.com/web/search 正常，通过 |
| 134 | 笔趣阁(yuanzunxs.cc) | 迁至 yuanzunxs8.com |
| 146 | 漫漫漫画 | 搜索改 `/search/index.html?keyword=`，旧 `/search/word-*.html` 404 |
| 160 | 得间·出版 | 同 75，搜索改 m.idejian.com/search/do |
| 166 | 晋江(wap.jjwxc.net) | wap 版搜索/详情/目录/正文通过（替代旧 APP 接口） |
| 169 | 必读居 | 迁至 biduju2.com |
| 186 | 天天小说 | 补齐桌面 UA/Referer 后通过 |

## 二、部分可用（18 条，其中本轮新增 10 条，末尾新增 200 阿里书屋、201 读者吧、202 悠悠书盟与 203 木子中文）

| 序号 | 名称 | 现状 |
|---:|---|---|
| 10 | 米国度 | 搜索/详情/目录已通（去掉 `source.getLoginHeaderMap` 依赖）；正文 `/chapters/*` 302 跳登录，匿名不可读 |
| 12 | 无锡图书馆 | URL 修正为 es.bookan.com.cn；搜索接口正常（用「三体」可搜到 5 条）；详情 getHash 已改 https 可返回 hash；epub 目录请求 404/424，需机构授权，正文不可读 |
| 30 | 格格党 | 域名迁至 rdqsdy.cc，发现页可用；站点弹窗「禁止搜索」，搜索不可用 |
| 136 | 版主111bz-δ | 搜索/详情/目录/正文均可用；正文按 `_2/_3...` 分页很长，审计默认 3 页上限会报 page_limit（App 默认 20 页，长章节仍可能截断） |
| 203 | 木子中文 | 发现/详情/目录可用（书库 99 本、排行榜 12 本、完本 100 本、9 个分类各 12 本；详情页 og:novel 齐全，目录页 `/muzi/{id}/list.html` 含全量目录，实测 466 章、最长 3276 章）；同族模板：搜索 `POST /sscc/` 被 c2+MD5 JS 挑战拦截，正文 `/muziz/{id}/{cid}.html` 需 4 位图形验证码，审计 `content.empty` |
| 202 | 悠悠书盟 | 发现/详情/目录可用（书库 99 本、排行榜 12 本、完本 50 本、9 个分类各 12 本；详情页 og:novel 齐全，目录页 `/long/{id}/list.html` 含全量目录，实测 466 章）；同族模板：搜索 `POST /sscc/` 被 c2+MD5 JS 挑战拦截，正文 `/longm/{id}/{cid}.html` 需 4 位图形验证码，审计 `content.empty` |
| 201 | 读者吧 | 发现/详情/目录可用（书库 99 本、排行榜 12 本、完本 100 本、9 个分类各 12 本；详情页 og:novel 齐全，目录页 `/dzb-{id}-{bid}/list/` 或详情页 `ul.MLlist` 含全量目录，实测 1641/3184 章）；与阿里书屋同模板：搜索 `POST /sscc/` 被 c2+MD5 JS 挑战拦截，正文需 4 位图形验证码（`/member/getcode.asp`），审计 `content.empty` |
| 200 | 阿里书屋 | 发现/详情/目录可用（书库 99 本、排行榜/分类/完本均可，详情页含全量目录，最多 2160 章）；搜索 `/sscc/` 被站点 c2+MD5 JS 挑战拦截，正文 `/alisw/` 需 4 位图形验证码，审计 `content.empty` |
| 2 | 企鹅听书 | `/search/result` HTTP 200，探针及站内书「神级武当弟子」零命中。发现、详情、目录、文字正文通过，音频未验证 |
| 14 | 爱奇文学 | 新增首页更新发现入口，实测 11 本、样本目录 717 章且正文可读。旧搜索 HTTP 404，部分旧榜单 HTTP 403 |
| 60 | 若初 | `/search.html` HTTP 200，站内书「婚宠难戒」仍零命中。发现可进入该书，目录 569 章、正文可读 |
| 70 | 花生小说 | `/search/getList` HTTP 200，站内书「女神的上门豪婿」仍零命中。发现可进入该书并读取正文 |
| 80 | 经典书库 | `/search/` HTTP 200，搜「飞狐外传」仍零命中。武侠分类可进入该书并读取正文 |
| 131 | 盗墓笔记 | 改用 HTTPS，按首页分卷链接解析发现和目录，实测发现 11 项，首卷目录 75 章、正文可读。清除了发往 `/-` 的占位搜索 |
| 141 | 多多书院 | 改用 HTTPS、标准 POST 和当前列表及目录规则。搜索与日榜均读到正文。审计走完 3 页得到 150 章后报 `toc.page_limit`，「蛊真人」站点目录共 47 页，超出 App 默认 20 页 |
| 145 | 17K小说 | `/search.xhtml` HTTP 200，搜索解析报 `result.toArray is not a function`。发现可打开样本并读取正文，目录的 VIP 解析仍报 `result.select` 错误 |
| 157 | 175看书 | 原域名证书校验失败，更新到发现请求实际跳转的 `https://m.175book1.info`。公开分类可读正文，搜索 HTTP 403，样本长目录触及审计页数上限 |
| 195 | 范文小说 | 当前包没有搜索入口。首页 HTTP 403，`/sort/1/1/` 为 HTTP 200，能进入作品读取正文；样本目录触及审计页数上限 |

## 三、仍失效（20 条）

### 当前入口连接失败（9 条）

下表是入口 GET 的结果。代理为 `http://127.0.0.1:49489`。

| 序号 | 名称 | URL | 直连 | 代理 |
|---:|---|---|---|---|
| 9 | POPO | https://www.popo.tw | 连接超时 | CONNECT 502 |
| 17 | 笔趣阁qu-la | https://www.qu-la.com | 连接重置 | TLS 握手失败 |
| 22 | 台湾小说网 | https://m.xsw.tw | 443 连接失败 | CONNECT 502，引擎搜索另报 `java.s2t` 不可用 |
| 45 | POPO(m.popofree.com) | https://m.popofree.com | TLS `unrecognized name` | 同左 |
| 81 | 免费小说阅读网 | https://www.mianfeixiaoshuoyueduwang.com/ | 443 连接失败 | CONNECT 502 |
| 104 | 中华典藏 | https://www.zhonghuadiancang.com | 连接重置 | TLS 握手失败 |
| 109 | 精品小说 | https://jpxs123.cc | 443 连接失败 | CONNECT 502 |
| 153 | 笔趣阁[读书族小说网] | https://pck.tvguaa.com | 连接超时 | 连接超时，搜索和发现均未取到响应 |
| 181 | 思路客 | http://m.isiluke.net/ | DNS 解析失败 | 首页 HTTP 502，审计旧搜索和发现路径 HTTP 404 |

### 搜索、发现或正文受限（7 条）

| 序号 | 名称 | 本次证据 |
|---:|---|---|
| 11 | 百合会论坛 | 搜索 `/search.php` 和文学区 `/forum.php?mod=forumdisplay&fid=49&mobile=2` 都跳 `/member.php`。公开版块的审计命中是账号说明置顶图，未验证文学正文 |
| 36 | 阅听小说 | 配置域名 `api.cdyt.com` 直连 DNS 失败，代理首页 HTTP 502。`api.zonboapp.com/BestNovel/searchNovel2.php` HTTP 200、零命中；发现样本返回 100 章，正文 `getChapterContent31.php` 返回 403/404 |
| 101 | 腐小说 | 首页 HTTP 403，审计 `/e/search/index.php`、`/xiandai/` 和 `/gudai/` 均 HTTP 404 |
| 129 | 大魔兔 | 首页 HTTP 403，审计 `/list-1-k<关键词>.htm`、`/list-1-1.htm` 和 `/list-2-1.htm` 均 HTTP 404 |
| 150 | 香网 | 旧 POST `/search.php` 和所测发现分类 HTTP 404。按网页表单做 HTTP GET 返回 200，已有结果页证据显示零匹配。HTTPS 搜索证书过期 |
| 173 | 求书网 | 首页 HTTP 403，审计 `/ar.php`、`/ph/` 和 `/collect/` 均 HTTP 404 |
| 192 | 爱看小说(antiquessd.com) | 无搜索配置。首页 HTTP 200 仅 39 字节，发现 `/fenlei/1/1.html` 和 `/fenlei/2/1.html` 无列表 |

### 晋江旧接口（4 条，建议删除）

166 晋江 wap 已复测搜索、详情、目录、正文。下面四条待用户确认后再删除。52 和 59 的标识 URL 有附加路径或标签污染，73 和 94 的首页已跳晋江 wap。

| 序号 | 名称 | URL | 本次证据 |
|---:|---|---|---|
| 52 | 晋江文学城 | http://android.jjwxc.net/晋江 | `/androidapi/search` HTTP 200、零命中。发现列表有结果，`/androidapi/novelbasicinfo` HTTP 404，目录为空 |
| 59 | 晋江 | http://晋江纯爱/无cp标签 | `www.jjwxc.net/bookbase.php` 有搜索结果，`app-cdn.jjwxc.net/androidapi/novelbasicinfo` HTTP 404，目录为空 |
| 73 | 晋江文学 | http://android.jjwxc.net | 首页跳 `https://wap.jjwxc.net/`，`/androidapi/search` HTTP 404 |
| 94 | 晋江(app.jjwxc.org) | http://app.jjwxc.org | 首页跳 `https://wap.jjwxc.net/`，`/androidapi/search` HTTP 404 |

## 四、复现命令

在仓库根目录执行。审计会跳过已有结果文件，复跑时请使用新的输出目录。下面两条 `curl` 示例验证的是首页，替换 URL 即可测上表其他入口。

```sh
curl --noproxy '*' -LsS --max-time 12 -o /dev/null -w '%{http_code} %{url_effective} %{size_download}\n' https://www.popo.tw
curl --noproxy '' -x http://127.0.0.1:49489 -LsS --max-time 12 -o /dev/null -w '%{http_code} %{url_effective} %{size_download}\n' https://www.popo.tw

audit_out=$(mktemp -d /tmp/fix48/recheck.XXXXXX)
python3 /tmp/fix48/audit.py --out "$audit_out" --kw 斗破苍穹,诡秘之主,红楼梦 \
  --sample 2 --explore 2 --timeout 12 --proxy http://127.0.0.1:49489 \
  2 9 11 14 17 22 36 45 52 59 60 70 73 80 81 94 101 104 109 129 131 141 145 150 153 157 166 173 181 192 195

LEGADO_AUDIT_IMPORT_CHECK="$PWD/final.json" swift test --disable-sandbox --filter BookSourceBatchAudit/importVerifiedPack
```

逐源 JSON 的 `steps`、`requests` 和 `sample` 用于判读。测试用例通过表示审计已完成。单源 `passed` 也可能来自发现、公告或截断目录。原始记录在 `/tmp/fix48/recheck.UdHMCv/`，写回后复测在其 `final/` 子目录。

## 附：未列入上表但值得留意

- **86 得间小说api w列表**（https://wechat.idejian.com）：搜索有 JS 报错，详情/目录 403；属微信 API 源，不适配当前接口。
- **环境限制/待复测 17 条**：笔趣阁(xinbqg.org)、种田小说、烈火中文网、PO18(m.po18yu.com)、笔趣阁(biquge7.xyz)、五二书库、鲲弩小说、全本同人小说网、手机看书、五六小说、梦阮读书、笔趣阁(biquge7.top)、书包小说网、笔趣阁移动版、轩辕热门小说、ABC小说、糯米书库。
- **仅发现、无搜索 7 条**：夺锋-（发现）、古龙全集、VISTA看天下、rua肉肉、阿婆小说网、全本小说网(qbxs5.com)、参禅小说。
- **搜索正常但站点没这 18 本 14 条**：灯读文学、漫客栈、英文小说、龙腾小说城、鲸云轻小说、肉书屋(m.roushuwu7.com)、PO18(m.po18xs.com)、御书屋、英文小说(novel.tingroom.com)、超星网站、新漫画、疯情书库、临高启明、千千小说网。
