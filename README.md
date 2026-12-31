# brand-pptx-skill

豆包 / Claude Code / Codex 可用的**品牌化 PPT 技能**（Windows 一键安装）。

核心理念：不靠 AI 猜版式，而是先把公司真实的 `.pptx` 模板「学」成品牌档案（Brand Profile），之后每次生成都从模板的原生骨架出，**字体、配色、版式不会跑偏**。

引擎来自 [ferdinandobons/brand-docs](https://github.com/ferdinandobons/brand-docs)（MIT）。本仓库只提供：

- `install-brand-pptx.ps1`：下载上游引擎 → 组装成豆包技能 → 装依赖 → 自检
- `overlay/SKILL.md`：中文技能描述（含触发条件与中文排版限制）
- `overlay/cli.py`：独立入口，自己解析技能根目录，不依赖固定安装路径

## 在新电脑上安装

前提：Python 3.10–3.13 已安装并在 PATH。

```powershell
cd $env:TEMP
Invoke-WebRequest https://raw.githubusercontent.com/shaoyongjin/brand-pptx-skill/main/install-brand-pptx.ps1 -OutFile install-brand-pptx.ps1
pwsh -File .\install-brand-pptx.ps1
```

装到：`%LOCALAPPDATA%\Doubao\User Data\Default\.doubao\agent_mode\workspace\.user_skills\brand-pptx`

可选参数：

```powershell
# 指定解释器
pwsh -File .\install-brand-pptx.ps1 -Python "C:\Python313\python.exe"
# 指定技能目录
pwsh -File .\install-brand-pptx.ps1 -SkillRoot "D:\somewhere\.user_skills"
```

## 用法

安装后在对话里说：

- 「用我们公司的 PPT 模板做一份年度审核汇报」
- 「这是我司模板，以后所有汇报都按它生成」
- 「不要改字体和配色，只换内容」

底层三条命令：

```powershell
$cli = "$env:LOCALAPPDATA\Doubao\User Data\Default\.doubao\agent_mode\workspace\.user_skills\brand-pptx\scripts\cli.py"
python $cli doctor
python $cli extract  --name my-brand --template "D:\模板\公司模板.pptx" --scope project
python $cli generate --name my-brand --input idoc.json --output out.pptx --qa auto
```

## 中文排版限制（实测）

| 位置 | 上限 |
| --- | --- |
| 标题 | ≤ 10 个汉字 |
| 正文一行 | ≤ 26 字符 |
| 表格单元格 | ≤ 10 字 |

超了会折行并压到正文上，模板字号不可改（那正是它的价值）。

## 依赖

- 必须：Python 3.10–3.13、python-pptx / python-docx / openpyxl / lxml / Pillow
- 可选：LibreOffice + Poppler（视觉 QA）、Tesseract（OCR）、PowerPoint（COM 导 PNG 目视校验）

缺 LibreOffice 时只跑 L0 确定性 QA，版式需人工看 PNG。

## License

技能骨架与引擎：MIT（见上游项目）。本仓库的安装脚本与 overlay 文件同样以 MIT 提供。
