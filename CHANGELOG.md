# Changelog

## v1.5.0

- New settings window with a sidebar (or a page inside EllesmereUI when it is installed), with profiles managed in place. Alerts for a wearing-off poison or stone and for ready checks can now play a chosen sound (built-in or LibSharedMedia) on a chosen channel, speak your own text through text-to-speech, or stay silent; the bar font is selectable, and the countdown shows the hand above its time.
- 全新的设置界面（侧边栏导航，装了 EllesmereUI 时放在它的设置面板里），可直接管理配置文件。毒药 / 石头消失和就位确认的提醒可选音效（内置或 LibSharedMedia）及输出声道、朗读自定义文字（TTS）或静音；图标栏字体可选，倒计时改为手名在上、时间在下。

## v1.4.0

- New: main-hand / off-hand poison keybinds that reuse each hand's last poison, a ready-check warning and a wear-off sound for missing or expiring poisons and stones, minutes left per hand on data-broker bars, Flash Powder auto-restock to 20 at vendors, a tooltip hint when a higher rank is craftable, and < > arrows on the reagent buy amounts. Weightstones and Consecrated Sharpening Stones are supported, each stone is only offered for weapons it fits (Elemental now works on maces too), rest areas now keep low-stock icons and only drop the re-apply prompts, and English labels use MH / OH.
- 新增：主手 / 副手涂毒快捷键（沿用该手上次的毒药）、就位确认时和毒药 / 石头消失时的提醒、信息条插件显示每只手剩余分钟数、在商人处自动补充闪光粉到 20 个、可制作更高等级时的鼠标提示，以及购买材料数量的 < > 箭头。支持平衡石和神圣磨刀石，每种石头只对适用的武器提示（元素磨刀石现在也可用于锤），休息区只隐藏补涂提示、保留库存不足提醒，英文界面改用 MH / OH 缩写。

## v1.3.0

- Fixed Crippling Poison, which has no charges, being reported as low on
  charges and keeping the bar up. Poisons and sharpening stones on a weapon
  are now told apart by their enchant, and other weapon enchants (oils,
  weightstones, lures) are ignored.
- 修复致残毒药因没有使用次数被当作次数不足、一直显示提醒的问题。现在按附魔区分武器上的毒药和磨刀石，
  其他武器附魔（油、平衡石、鱼饵）不再干扰判断。

## v1.2.0

- At a poison vendor with the crafting window open, two rows above "Create
  All" buy the reagents for N stacks or N items of the selected poison: only
  what your bags lack, rounded up to the vendor's bundle size, with the total
  cost shown (red "Not enough gold" when you cannot afford it). The poison bar
  no longer shows in rest areas (inns, cities).
- 在毒药商处打开制造界面时，"全部制造"上方新增两行「[N] 组 购买」「[N] 个 购买」，
  一键购买制造所选毒药所需的材料：只买背包里缺的部分，按商人出售单位向上取整，
  并显示总价（金币不足时红字提示）。在休息区域（旅店、主城）不再显示毒药栏。

## v1.1.0

- Added a live countdown (`4:59`) under the bar for each weapon whose poison or
  sharpening stone is about to expire, and Blinding Powder low-stock tracking
  after learning Blind (own toggle and threshold). Poisons and sharpening
  stones are now checked separately, so the bar stays up when a weapon has only
  one of them (WoW Forever allows both at once); stones are only offered for
  bladed weapons, so maces and fist weapons get no stone prompt, click binding
  or hint.
- 武器毒药或磨刀石即将到期时，在图标栏下方显示各武器的实时倒计时（如
  `主手 4:59`），并新增「致盲粉」库存检查（学会致盲后生效，设置中有独立开关和
  数量阈值）。毒药和磨刀石改为分开检查，武器只涂了其中一种时图标栏不再消失
  （WoW Forever 可同时涂两者）；磨刀石只针对利刃武器，锤和拳套不再提示磨刀石，
  也不绑定点击、不显示点击提示。

## v1.0.0

- First public release for Rogues on WoW Forever. A poison and sharpening stone
  bar appears when a weapon's poison is missing, under 10 minutes or under 10
  charges (left-click main hand, right-click off hand); low poisons, stones and
  Flash Powder show their icon with a "Low stock" label. Hidden in combat, with
  a full settings panel and English / 简体中文 / 繁體中文 switchable in game.
- WoW Forever 盗贼专用插件首个公开版本。武器没有毒药、剩余不足 10 分钟或不足 10 次时
  显示毒药与磨刀石栏(左键主手,右键副手);毒药、磨刀石和闪光粉数量不足时显示图标并
  在下方提示"数量不足"。战斗中自动隐藏,提供完整设置界面,可在游戏内切换英文、
  简体中文、繁体中文。
