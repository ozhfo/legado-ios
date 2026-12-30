# 书源维护

[final.json](../final.json) 是唯一的书源交付文件。它是 Legado 书源 JSON 数组，可在 App 的「书源管理 → 从文件导入」中使用。

## 收到新网址时

1. 核对站点当前入口和跳转后的地址。对照 `final.json` 的 `bookSourceUrl`，检查同站的旧域名和移动入口。App 用 `bookSourceUrl` 识别书源，修复已有站点时更新原条目。
2. 根据站点实际返回编写规则。用站内确实存在的书作为样本，验证搜索或发现能进入书籍详情、目录和至少一章有效正文。配置了搜索和发现时，分别核对两个入口。
3. 遇到登录、验证或网络限制时，记录卡住的环节。等可用入口验证通过后再并入 `final.json`。
4. 新书源追加到数组末尾，更新已有书源时保留原位置。保留其他条目和现有 JSON 格式。提交前检查 JSON 可解析、`bookSourceUrl` 无重复、差异仅涉及本次维护的书源。运行过 App 导入预检或端到端调试时，记录实测结果。

## 命令行校验

在仓库根目录运行导入校验，使用 App 的导入器检查条目和重复书源。命令读取 `final.json`，无需访问书源站点。

```sh
LEGADO_AUDIT_IMPORT_CHECK="$PWD/final.json" \
  swift test --filter 'BookSourceRemoteProbe/validateImportPack'
```

把待验证的书源保存为单独的 JSON 文件，再运行发现探针。它会访问对应站点，尝试首个可访问分类和首本书，输出发现、详情、目录和正文各阶段的数据量及诊断。样本未取得正文或正文有错误时，命令返回失败。可选的输出路径用于保存 JSON 报告。

```sh
LEGADO_SOURCE_EXPLORE_FILE=/tmp/source.json \
LEGADO_SOURCE_EXPLORE_OUTPUT=/tmp/source-explore-report.json \
  swift test --filter 'BookSourceRemoteProbe/sampleExploreReadingPipelines'
```

## 本地审计资料

原始源包、待复核配置、审计报告和跑批输出可以留在本地 `book-source-audit/`。该目录由 Git 忽略。历史结果对应当时的书源快照，当前书源内容以 `final.json` 为准。
