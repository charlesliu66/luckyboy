# 原创方向：更爽的老虎机构筑 Roguelite

日期：2026-05-15

## 参考结论

《Luck be a Landlord》的官方 Steam 页面把核心卖点说得很直接：每局可加入老虎机的符号不同，符号有不同效果和互动，物品也会变化，从而形成不同构筑策略。它的完整版本发布于 2023-01-06，Early Access 是 2021-01-08。

同赛道近年的几个信号：

- 《Balatro》把“熟悉规则 + 极强 combo + 肉鸽构筑”做成了巨大成功案例。官方页面强调 powerful synergies、outrageous combos、150 Jokers、多种 Deck 和 run 内成长。
- 《RACCOIN: Coin Pusher Roguelike》把老虎机换成推币机，说明“街机随机装置 + roguelike 构筑”仍有新空间。
- 《Dungeon Clawler》把随机装置换成爪机，说明核心可以不是“牌”，而是“玩家能改造随机机器”。

推论：我们不应该做《幸运房东》的换皮版。我们应该做“玩家改造一台会爆连锁收益的机器”的原创游戏。

## 法律与原创边界

可以借鉴：

- 回合制随机机器。
- 每轮目标分数或目标金币。
- 三选一奖励。
- 符号/遗物/升级之间的 combo。
- 难度逐步上升和局外解锁。

不要照搬：

- 《Luck be a Landlord》的游戏名、房东/租金/资本主义叙事。
- 具体符号列表、图标、文案和效果组合。
- UI 布局、像素资产、音效、商店表现。
- 它的完整数值曲线和特殊事件。

## 我们的原创主题提案

暂定名：`Jackpot Alchemy`

一句话：你经营一台炼金老虎机，把普通材料转化成金币、宝石、闪电和连锁爆炸，在每个夜晚结束前喂饱越来越贪婪的炼金炉。

为什么这个方向适合“更爽”：

- 视觉反馈天然强：金币喷射、宝石爆裂、火花连锁、炼金炉升温。
- 符号关系直觉强：火点燃木头，水冷却熔炉，矿石变金币，宝石复制收益。
- 可以做大数字：倍率、连击、暴击、过载、爆炉奖励。
- 不依赖赌博现实包装，Steam/移动平台风险更低。

## 核心循环

1. Spin：转动 5x4 格机器。
2. Resolve：逐个结算符号收益。
3. Combo：相邻关系、同类数量、遗物效果触发连锁。
4. Payout：金币、热量、连击值、特效一起爆。
5. Choose：三选一新符号，偶尔三选一遗物。
6. Shop：花金币升级、删除弱符号、买一次性药剂。
7. Deadline：每 6 次 spin 需要达到目标，否则失败。

## 爽感增强设计

### 短反馈

- 每个符号跳动、弹数字、播放音效。
- 连锁触发时有短暂停顿，让玩家看清“为什么赚了”。
- 高价值触发加屏幕震动、粒子、色彩闪白。

### 中反馈

- Combo 计数器：x2、x3、x5 连续爬升。
- Big Win 阈值：单 spin 超过目标 50% 时进入 jackpot 表现。
- Overkill 奖励：超过目标越多，下轮奖励越好。

### 长反馈

- 局内解锁稀有符号池。
- 每个角色/机器有不同初始规则。
- 难度层级改变目标、禁用符号或加入诅咒。

## 第一版 MVP

Godot 第一版只做这些：

- 5x4 格老虎机。
- 点击 Spin 后随机填格。
- 10 个基础符号。
- 8 个遗物。
- 每轮目标金币。
- 三选一奖励。
- 基础动画和数字弹出。

不做：

- 存档。
- 复杂美术。
- 音效生成。
- 局外成长。
- Steam 成就。

## 第一批符号

- Copper：+1 金币。
- Ember：+1 金币；相邻 Wood 时额外 +2。
- Wood：+1 金币；被 Ember 点燃后变成 Charcoal。
- Charcoal：本次无收益；相邻 Ore 时使 Ore +3。
- Ore：+2 金币。
- Gem：+4 金币；每个相邻 Gem 额外 +2。
- Flask：复制一个相邻符号的基础收益。
- Magnet：吸收同列 Copper，每个 +1。
- Spark：本次 combo +1。
- Bomb：摧毁相邻 Copper/Ore，并获得它们双倍收益。

## 第一批遗物

- Hot Furnace：每次 Ember 触发额外 +1。
- Polished Lens：Gem 的相邻判定范围 +1。
- Alchemist Gloves：每 3 次 spin 可以免费 reroll 奖励。
- Copper Bell：每出现 5 个 Copper，额外 +8。
- Stable Core：Bomb 不再摧毁 Gem。
- Lucky Valve：每次 spin 第一个 Spark 额外 +2 combo。
- Heavy Magnet：Magnet 同时影响相邻列。
- Overflow Cup：超过目标的 20% 转化为下轮起始金币。

## 资料来源

- Luck be a Landlord Steam: https://store.steampowered.com/app/1404850/Luck_be_a_Landlord/
- TrampolineTales presskit: https://trampolinetales.com/presskit
- Balatro Steam: https://store.steampowered.com/app/2379780/Balatro/
- RACCOIN Steam: https://store.steampowered.com/app/3784030/RACCOIN_Coin_Pusher_Roguelike/
- Dungeon Clawler Steam: https://store.steampowered.com/app/2356780/Dungeon_Clawler/
- GDC Vault, Juice It or Lose It: https://www.gdcvault.com/play/1016487/Juice-It-or-Lose
