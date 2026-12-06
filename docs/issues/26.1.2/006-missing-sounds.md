# 006 缺失 minecart 循环音效文件

- **归属**：资源
- **优先级**：P3
- **状态**：记录（仓库原本就缺这些 ogg）

## 现象

资源加载时警告：

```
[SoundManager]: File mtr:sounds/minecart/loop.ogg does not exist, cannot add it to event mtr:minecart_loop
[SoundManager]: File mtr:sounds/minecart/motor4.ogg does not exist, cannot add it to event mtr:minecart_motor4
[SoundManager]: File mtr:sounds/minecart/motor3.ogg does not exist, cannot add it to event mtr:minecart_motor3
```

`sounds.json` 里引用了这 3 个文件，但 `assets/mtr/sounds/minecart/` 下没有对应 ogg。

## 复现

任何一次客户端资源加载（`gradle262/run/logs/latest.log`）。

## 建议修复

从上游/授权音效源补齐 3 个 ogg，或临时从 `sounds.json` 移除对应事件（会改变矿车音效行为，建议补文件）。
