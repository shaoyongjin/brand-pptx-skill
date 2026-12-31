---
name: brand-pptx
description: >-
  品牌化 PPT 引擎（豆包本地版）。当用户要求“用我们公司的 PPT 模板做一份汇报/评审/路演稿”“不要改字体配色”“按模板生成 PPT”“把这套 VI 套到新内容上”时使用。
  工作流：从一张真实 .pptx 模板提取品牌档案（Brand Profile）→ 校验 → 用语义化内容 JSON 生成同风格的新 PPT。
  不处理 Word（brand-docx）、Excel（brand-xlsx）与 PDF；一次性改几页现有幻灯片时不要用它。
---

# brand-pptx（豆包技能版）

把一个公司 `.pptx` 模板“学”成可复用的品牌档案，再用**只含语义、不含样式**的内容 JSON 生成新 PPT。
字体、字号、色值、版式全部由模板决定——这是它相对通用 AI PPT 工具的核心价值。

## 运行方式

技能自带引擎，不依赖外部仓库。装好后用系统 Python 调用：

```powershell
$py  = "python"
$cli = "$env:LOCALAPPDATA\Doubao\User Data\Default\.doubao\agent_mode\workspace\.user_skills\brand-pptx\scripts\cli.py"

& $py $cli doctor
& $py $cli extract  --name <品牌名> --template <模板.pptx> --scope project
& $py $cli generate --name <品牌名> --input <idoc.json> --output <输出.pptx> --qa auto
& $py $cli verify   --name <品牌名> --qa auto
```

## 开工前必做

1. 先跑 `doctor`，把缺失能力如实告诉用户（缺 `soffice` 时视觉 QA 只能跑 L0）。
2. 找模板：用户指定了 `.pptx` 就用它；没有就问，不要凭空造模板。
3. 没有对应 `brand-kit/<品牌名>` 就先 `extract`（同一模板只需一次）。
4. 写内容前先读 `brand-kit/<品牌名>/PROFILE.md`，按**角色表**选块，不要按版式选。

## Brand Profile 存放位置

- 项目级：`<当前工作目录>/brand-kit/<品牌名>/`（`--scope project`）
- 全局级：`~/.claude/brand-kit/<品牌名>/`（`--scope global`）
- 每个档案含 `profile.json`、`PROFILE.md`、`template/shell.pptx`（模板原样副本）。

## 内容 JSON（IntermediateDocument）

```json
{
  "cover": { "title": "…", "subtitle": "…", "fields": { "doc_id": "…", "date": "…" } },
  "blocks": [
    { "type": "heading", "level": 1, "text": "…" },
    { "type": "paragraph", "text": "…" },
    { "type": "list", "items": [{ "text": "…" }] },
    { "type": "table", "columns": ["A","B"], "rows": [["…","…"]] }
  ]
}
```

硬规则：**不写字体、字号、颜色、版式名**。要强调就用调色板角色（`primary`、`text`）或主题槽（`accent1`），绝不写十六进制色值。

## 中文实测限制（本机跑过 3 轮，务必遵守）

1. 标题 ≤ 10 个汉字：模板标题字号常达 40pt+，超了会折行并压到正文。
2. 正文一行 ≤ 26 个字符，宁可拆页，不要缩字号。
3. 表格单元格文字 ≤ 10 字，列宽不自适应。
4. `callout` 块在没有原生形态的模板上会降级成普通条目（`block_degraded`），重要提示改用 paragraph。
5. `component_survival` 的 charts/pictures 数量下降通常是模板示例页被清空，属正常，不是内容丢失。
6. 缺 LibreOffice 时用 PowerPoint COM 导 PNG 自查版式（Windows 已验证可用）：
   `New-Object -ComObject PowerPoint.Application` → `Slides.Export(png,"PNG",1600,900)`。

## 生成后

- 回报输出路径 + QA 摘要，并**如实说明降级项**（缺渲染器、块降级、告警）。
- 再邀请用户给反馈（文字或截图）；把反馈转成 `refinement.json` 用 `refine --accept` 沉淀，只影响**未来**生成。

## 许可

引擎来自 ferdinandobons/brand-docs（MIT），见同目录 `LICENSE`。
