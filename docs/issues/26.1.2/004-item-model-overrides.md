# 004 models/item 的 overrides 在 26.1.2 失效（selected 高亮）

- **归属**：资源 / 渲染
- **优先级**：P3（工具选中状态视觉）
- **状态**：记录，未处理

## 现象

`assets/mtr/models/item/*.json` 里 89 个模型仍带 1.21.1 的 `"overrides"`（例如
`rail_connector_20.json` 用 predicate `mtr:selected` 指向 `rail_connector_20_selected`）。
26.1.2 的物品模型定义已迁移到 `assets/<ns>/items/<id>.json`（我们生成的就是
`{"model":{"type":"minecraft:model","model":"mtr:<item>"}}`），`models/item` 里的 `overrides`
不再被读取（codec 忽略未知字段，不报错），所以：
- 工具/轨道连接器不再显示“选中”皮肤（`*_selected` 模型不会切换）；
- 但物品本体、贴图和手持渲染正常。

## 复现

进世界 `/give @s mtr:rail_connector_20`，右键进入连接状态后观察快捷栏图标不变。

## 建议修复（后续）

- 把 `overrides` 改成 26.1.2 item model definition 的条件模型：
  `minecraft:condition`/`minecraft:select` + 自定义 property，或改用 `minecraft:custom_model_data`；
  MTR 代码里注册 predicate 的逻辑也需要跟着改（现在大概率是 no-op）。
- 不做也不影响启动与基本渲染，仅影响工具选中态视觉。
