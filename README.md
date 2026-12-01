# wanxiang-mini

[![License: CC BY 4.0](https://img.shields.io/badge/License-CC%20BY%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/)

**wanxiang-mini** 是基于 [amzxyz/rime-wanxiang](https://github.com/amzxyz/rime-wanxiang) 精简整理的 Rime 中文输入方案。

本项目保留万象拼音核心的带调词库、语言模型（语法模型）能力以及少量高频实用的 Lua 脚本，去除了辅助码与重型扩展，将全拼、7 种常见双拼与移动端九键/十四键/十八键整合为一套结构清晰、开箱即用的轻量方案。

---

## 特性概览

- **精简轻量**：移除了辅助码体系、多发行版分支及复杂 Lua 扩展，仅保留日期时间、数字金额大写、计算器 3 个实用 Lua 脚本。
- **多布局开箱即用**：内置中文全拼、7 种主流双拼以及九键（T9）、十四键（T14）、十八键（T18），兼顾桌面端与移动端。
- **完整核心体验**：保留万象带调词库、英文与中英混输、部件拆字/笔画反查、OpenCC 简繁转换（通繁/港繁/臺繁）与 Emoji 表情。

---

## 内置方案

主方案入口定义在 `default.yaml` 中，可按需删除或注释不需要的方案：

| Schema ID | 方案名称 | 说明 |
| :--- | :--- | :--- |
| `wanxiang` | 中文全拼 | 带调全拼主方案 |
| `t9` | 中文九键 | 适配仓输入法 & 元书输入法九宫格布局 |
| `t14` | 中文十四键 | 基于全拼追加 14 键合并规则 |
| `t18` | 中文十八键 | 基于全拼追加 18 键合并规则 |
| `double_pinyin` | 自然码双拼 | 自然码双拼方案 |
| `double_pinyin_abc` | 智能 ABC 双拼 | 智能 ABC 双拼方案 |
| `double_pinyin_mspy` | 微软双拼 | 微软双拼方案 |
| `double_pinyin_sogou` | 搜狗双拼 | 搜狗双拼方案 |
| `double_pinyin_flypy` | 小鹤双拼 | 小鹤双拼方案 |
| `double_pinyin_ziguang` | 紫光双拼 | 紫光双拼方案 |
| `double_pinyin_jiajia` | 拼音加加双拼 | 拼音加加双拼方案 |

附属依赖方案（由主方案自动挂载）：

- `wanxiang_english`：英文词库次翻译器
- `wanxiang_mixedcode`：中英混合编码次翻译器
- `wanxiang_reverse`：部件拆字与笔画反查

---

## 常用功能与引导键

| 功能 | 触发方式 | 说明 |
| :--- | :--- | :--- |
| **方案选单 / 开关** | `F4` / `` Control+` `` | 切换方案、简繁（简体/通繁/港繁/臺繁）、Emoji、全半角等 |
| **快捷开关** | `Control+Shift+3` / `Control+Shift+4` | 切换中英标点 / 简繁转换 |
| **拆字与笔画反查** | `` ` `` 引导（如 `` `yuepi ``） | 适用于全拼与 7 种双拼方案 |
| **日期与时间** | `/` 或 `o` 引导（`shijian.lua`） | 如 `/rq` 日期、`/sj` 时间、`/nl` 农历、`/xq` 星期、`/jq` 节气、`/jr` 节日、`/rc3+` 日期偏移；也支持 `N0510`、`N20261201` 日期查询 |
| **数字与金额大写** | `R` 引导（`number_conversion.lua`） | 如 `R1234.56` |
| **计算器** | `V` 引导 / 九键 `=` 引导（`super_calculator.lua`） | 如 `V1+2*3`（`t9` 中为 `=1+2*3`） |
| **特殊符号** | `/` 引导 | 符号表见 `wanxiang_symbols.yaml` |

---

## 安装说明

1. **下载方案包**：前往 [Releases](https://github.com/imfuxiao/wanxiang-mini/releases) 下载 `wanxiang-mini.zip`（已内置编译好的 OpenCC `.ocd2` 词典），解压到 Rime 用户目录。
2. **下载语法模型（必装）**：从 [RIME-LMDG](https://github.com/amzxyz/RIME-LMDG/releases/download/LTS/wanxiang-lts-zh-hans.gram) 下载 `wanxiang-lts-zh-hans.gram`，放入 Rime 用户目录根目录（与 `default.yaml` 同级）。
3. **重新部署**：在 Rime 前端执行重新部署即可生效。

---

## 本地构建与打包

本地打包与 GitHub Actions 复用同一套构建脚本（`Makefile` + `scripts/build.sh`），会在打包阶段自动将 `opencc/wanxiang/*.txt` 编译为 `.ocd2`，不修改仓库源文件。

前置依赖：`make`、`rsync`、`zip`、`opencc`（提供 `opencc_dict`）。

```bash
# macOS 安装 opencc
brew install opencc

# Ubuntu / Debian 安装依赖
sudo apt-get install -y make opencc rsync zip

# 构建方案包，产物输出至 dist/wanxiang-mini.zip
make build

# 如需指定自定义 opencc_dict 路径
make build OPENCC_DICT=/path/to/opencc_dict

# 清理构建产物
make clean
```

GitHub Actions（`.github/workflows/release-build.yml`）支持手动触发以及在推送任意标签时自动运行 `make build`、上传 Actions Artifact 并创建对应 GitHub Release。

---

## 上游来源与修改说明

本项目衍生自以下上游开源项目：

- **上游主仓库**：[amzxyz/rime-wanxiang](https://github.com/amzxyz/rime-wanxiang)（万象拼音输入方案）
- **上游词库仓库**：[amzxyz/rime-wanxiang-data](https://github.com/amzxyz/rime-wanxiang-data)
- **配套语法模型**：[amzxyz/RIME-LMDG](https://github.com/amzxyz/RIME-LMDG)

相对于上游 `amzxyz/rime-wanxiang`，**wanxiang-mini** 所作的主要修改包括：

- 精简原 Base / Pro / Lite / Pure 多分支体系与重型 Lua 模块，仅保留 `shijian.lua`、`number_conversion.lua`、`super_calculator.lua`。
- 独立整理全拼、7 种双拼方案以及移动端九键（`t9`）、十四键（`t14`）、十八键（`t18`）配置，并修复多处双拼预编辑、模糊音及日期正则问题。
- 重构本地 `Makefile` / `scripts/build.sh` 与 GitHub Actions，仅保留单一整合方案的编译打包与发布流程。

---

## 版权所属与许可协议

- **上游原始版权**：本仓库中源自万象拼音的核心词库、拼音转写规则、符号配置、OpenCC 词表及保留的 Lua 脚本，其版权归原作者 **[amzxyz](https://github.com/amzxyz)** 及上游项目 [amzxyz/rime-wanxiang](https://github.com/amzxyz/rime-wanxiang) 贡献者所有（其中 `lua/wanxiang/shijian.lua` 包含 98wubi Group 原始贡献）。
- **本项目修改与新增版权**：**wanxiang-mini** 中新增及修改的方案配置、移动端适配与构建脚本，其版权归 **[imfuxiao](https://github.com/imfuxiao)** 及本项目贡献者所有。
- **许可协议**：本项目沿用上游协议，采用 **[Creative Commons Attribution 4.0 International (CC BY 4.0)](./LICENSE)**（[协议全文](https://creativecommons.org/licenses/by/4.0/)）发布。分发、转载或基于本项目二次修改时，请保留原作者署名、上游来源链接、修改说明及本许可协议。
- **免责声明**：本方案按“现状（AS-IS）”提供，不提供任何明示或暗示的担保，详见 [LICENSE](./LICENSE) 第 5 节。
