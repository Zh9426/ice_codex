# 自研 ICE 探头分阶段研发需求

新线程从 [阶段 01](01_principles/README.md) 开始。先读 [仓库规则](../AGENTS.md)、[最新交接](../handoff.md) 和 [总体设计任务书](../docs/ice_probe_design.md)。进展以交接和阶段实际成果为准，目录存在仅表示已规划。

## 目标与边界

为成像引导固化设计导管式探头及配套系统。现有 64 元探头的打印试验独立开展，其成败不影响本项目启动。双矩阵各 96 元是候选，声窗方向、材料、频率、阵元数和结构均待论证。[旧双阵列配置](../config/synthetic_dual_96_config.m) 仅作 synthetic 对照。总体任务书中的静态体模验证是系统目标，本目录从单阵元原理开始安排研发顺序。

## 阶段导航

| 阶段 | 核心问题 |
|---|---|
| [01 需求与压电换能器原理](01_principles/README.md) | 从目标和导管尺寸反推单阵元需要满足的条件，讲清一块压电片如何成为可收发的换能器。 |
| [02 单阵元机电声仿真](02_single_element/README.md) | 分别建立成像和固化阵元的模型，确认结构参数如何影响性能。 |
| [03 小阵列与串扰](03_subarray/README.md) | 判断孤立阵元模型能否代表阵列中的阵元。 |
| [04 完整矩阵与声场](04_matrix/README.md) | 在相同外形和资源约束下筛选成像与固化阵列。 |
| [05 双矩阵、封装与接口](05_integration/README.md) | 确定两个声窗能否装入同一头端并访问同一目标。 |
| [06 样件与台架验证](06_prototype/README.md) | 用样件数据检验模型，区分阵元、电气、封装及测量偏差。 |
| [07 成像引导与反馈](07_guidance/README.md) | 验证图像选点、声焦点和材料变化能否在统一坐标系中对应。 |

## 每个新线程的工作方式

- 默认一次推进一个指定阶段，先接续已完成内容。按阶段 README 交付实际文件，在阶段内按需建立 scripts、models、results 和 figures。跨阶段引用已有文件，若下游结果推翻上游假设，记录修订及影响范围。
- 中文撰写，先解释物理原理，再说明参数怎样影响设计和测量。引用优先原始论文、厂家数据表和手册，标明 DOI 或链接及页码、表号或章节。假设区分 synthetic、assumed、unknown。实测数据保留来源、单位和条件。
- 涉及 Vantage NXT 时按仓库规则先查相关手册并注明版本。软件、许可、手册和大型原始数据可能仅在一台电脑上可用，交接写清缺项与重建方式。硬件操作需另有授权。
- 结束时列出已完成、待验证、受阻事项及下一步。缺少数据时先完成可独立开展的工作，保留未知项。不得把声压、超阈值暴露或回声变化直接解释为固化或安全结论。

## 两台电脑间同步

1. 开始先运行 `git status -sb`、`git branch -vv`、`git fetch origin`。仅在 `codex/ice-probe-design` 工作。另一台电脑首次检出可用 `git switch --track origin/codex/ice-probe-design`，已有分支用 `git switch codex/ice-probe-design`。先保护已有改动，不在 main 上写入。
2. 确认当前分支后，能安全快进时运行 `git merge --ff-only origin/codex/ice-probe-design`。遇到分叉、冲突或本地改动可能被覆盖，保留现场并说明差异，不强推。
3. 每完成一项可独立交付的工作，更新根目录 handoff.md，注明日期、相对路径、验证与下一步。改变功能、模型假设或指标口径时同步更新 CHANGELOG.md。仅暂存本轮相关文件，检查 `git diff --cached --stat`、`git diff --cached --check` 及实际结果。提交标题注明阶段和具体成果，正文说明目的、验证结果及限制。
4. 推送前再次获取远端变化，确认可安全同步后执行 `git push origin codex/ice-probe-design`。核对 `git rev-list --left-right --count HEAD...origin/codex/ice-probe-design` 为 `0 0`，汇报提交号及分支。无法推送时明确标记未同步。
