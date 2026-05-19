# 王者荣耀：峡谷轮盘 MVP

这是一个基于 Godot 4 的 2D 老虎机构筑 roguelite 原型。当前开发方向按 `docs/honor-of-kings-licensed-design.md` 执行：把原来的炼金老虎机包装替换为《王者荣耀》授权主题，用英雄、兵线、BUFF、暴君、装备和铭文来构筑一局越来越夸张的“荣耀轮盘”。

本仓库默认以前述授权为前提；实际公开发布前仍需对照授权合同确认名称、英雄、装备、音效、字体、素材和商标声明的可用范围。

## 当前 MVP 目标

1. 点击交锋按钮，转动 5x4 荣耀轮盘。
2. 每个英雄或资源符号结算荣耀值、推进值或连携倍率。
3. 每次交锋后从三张奖励里选择新符号，也可以跳过奖励获得荣耀值。
4. 在剩余交锋次数用完前达成推进目标。
5. 每隔数轮获得装备或铭文遗物，让构筑产生更大的爆发。

当前主场景已经切到王者授权版文本和符号池。测试输出里仍会出现 `gold`、`spins_left`、`bag` 等历史变量名，它们在 MVP 里分别对应荣耀值、剩余交锋次数和符号池数量：

| 原型文本 | 授权版含义 |
|---|---|
| Gold | 荣耀值 |
| Target | 推进目标 |
| Spin | 一波交锋 |
| Symbol | 英雄 / 资源符号 |
| Relic | 装备 / 铭文 |
| Big Win | 团战优势 |
| Jackpot | 五连绝世 / 一波推平 |

## 运行

1. 下载并解压 Godot 4.x 标准版。
2. 打开 Godot Project Manager。
3. 选择 `Import`，指向本文件夹里的 `project.godot`。
4. 打开项目后按 `F5` 运行。

本地已经包含 Godot console 版时，也可以直接运行：

```powershell
& '.\Godot_v4.6.2-stable_win64.exe\Godot_v4.6.2-stable_win64_console.exe' --path '.'
```

## Headless Smoke Tests

最小交锋检查：

```powershell
& '.\Godot_v4.6.2-stable_win64.exe\Godot_v4.6.2-stable_win64_console.exe' --headless --path '.' --script 'res://tests/smoke_spin.gd'
```

MVP 流程检查，覆盖主场景加载、一次交锋后剩余交锋次数递减、选择奖励后符号背包增加、跳过奖励后荣耀值增加：

```powershell
& '.\Godot_v4.6.2-stable_win64.exe\Godot_v4.6.2-stable_win64_console.exe' --headless --path '.' --script 'res://tests/smoke_mvp_flow.gd'
```

确定性规则检查，覆盖固定棋盘的英雄、资源、连携和破军结算：

```powershell
& '.\Godot_v4.6.2-stable_win64.exe\Godot_v4.6.2-stable_win64_console.exe' --headless --path '.' --script 'res://tests/smoke_rules.gd'
```

看到 `SMOKE_OK`、`SMOKE_MVP_OK` 或 `SMOKE_RULES_OK` 就代表对应检查通过。

## 重要文档

- `docs/honor-of-kings-licensed-design.md`：王者荣耀授权版策划案。
- `docs/research-and-direction.md`：原始调研结论、原创边界和核心设计方向。
- `docs/roadmap.md`：MVP 到可发布 Demo 的开发路线。
