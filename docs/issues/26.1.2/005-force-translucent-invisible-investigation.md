# 005 force_translucent 对象让 MTR 玻璃模型不可见（需定位机理并定最终透明方案）

- **归属**：渲染/映射层（26.1.2 新模型透明度机制）
- **优先级**：P0（用户反馈的「nonOpaque 有问题」核心）
- **状态**：已定位现象并临时规避（保持普通 sprite 字符串），机理待查

## 背景

26.1.2 没有 block model 的 `render_type`，也没有代码注册 render layer；透明度由模型/贴图决定。
原计划对 1.21.1 里 `RenderLayer.getTranslucent()` 的方块（`InitClient.java` 中：

- `GLASS_FENCE_CIO/CKT/HEO/MOS/PLAIN/SHM/STAINED/STW/TSH/WKS`
- `STATION_COLOR_STAINED_GLASS`、`STATION_COLOR_STAINED_GLASS_SLAB`

）的模型贴图改成 26.1.2 的对象形式 `{"sprite": "...", "force_translucent": true}`（共 118 个模型、121 个纹理值）。

## 现象（实测）

改完后进世界：

- `mtr:station_color_stained_glass`：**完全不可见**（截图 `run/screenshots/2026-12-06_16.25.04.png`）；
- `mtr:glass_fence_plain`：只剩金属框，**玻璃面不可见**；
- 同一位置对照的原版 `minecraft:glass`、`minecraft:white_stained_glass` 渲染完全正常
  （`16.25.07.png`、`16.25.37.png`），说明不是 26.1.2 的 translucent 通道问题。

A/B：把 `station_color_stained_glass.json` 改回普通字符串（`"all": "block/white_stained_glass"`）后，
方块恢复可见、半透明白色、背后的金块墙可透出（`16.29.22.png`）。

## 证据

- 截图：`gradle262/run/screenshots/2026-12-06_16.25.04.png`（对象形式，不可见）、
  `16.25.07.png`（同位置 vanilla glass，正常）、`16.25.37.png`（vanilla white_stained_glass，正常）、
  `16.29.22.png`（改回字符串后 MTR 玻璃可见）。
- 日志：这些模型没有 "Missing texture" / "Unable to load model" 报错；资源包加载正常。

## 当前处理（本分支已做）

- 118 个模型全部回退为普通字符串（最终 git diff 中模型文件零改动）；
- 迁移脚本 `gradle262/tools/migrate-resources-26.1.2.ps1`第 5 步改为
  “模型保持原样”，注释说明原因；
- 结论依据：26.1.2 会根据 sprite 的 alpha 内容自动计算每面透明度，MTR 的玻璃贴图本身带 alpha，
  因此普通字符串即可得到透明效果。

## 待查（需要渲染/映射层同学）

为什么 MTR 模型用对象形式会不可见，而 vanilla `cube_all` 结构不会？怀疑方向：

1. MTR 模型的纹理引用结构（父模型 elements 引用 `#particle`/`#all`，子模型定义对象 Material）
   在 26.1.2 的 `TextureSlots.Data` 合并解析里对对象 Material 的处理有差异；
2. `tintindex: 0` + `force_translucent` 的组合；
3. MTR 自定义渲染路径（MainRenderer / occlusion-culling）对 translucent 模型可见性判定。

## 验收

- 目标方块（玻璃栅栏 10 种、station_color_stained_glass、其 slab）在游戏内透明、可透出背景、
  与 vanilla 玻璃观感一致，并且没有面缺失。
- 若最终确认需要 `force_translucent`，必须找到让 MTR 模型正确渲染的写法（可能需要改模型结构或映射层）。
