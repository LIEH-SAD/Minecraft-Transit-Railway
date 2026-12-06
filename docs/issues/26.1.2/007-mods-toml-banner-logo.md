# 007 mods.toml logoFile / banner 资源废弃警告

- **归属**：资源（`neoforge/src/main/resources/META-INF/neoforge.mods.toml`、`icon.png`）
- **优先级**：P3（外观）
- **状态**：待清理

## 现象

mod 加载时：

```
[LogoFileWarningsHandler]: Mod mtr uses the deprecated `logoFile` property; change to `bannerFile` and/or (for square icons) `iconFile`
```

打开 Mods 列表时（NeoForge 26.1.2 新 UI）：

```
[ModListScreen]: Failed to find banner resource mod/mtr[icon.png] for mod ID mtr as it did not exist
```

## 建议修复

- `neoforge.mods.toml` 里把 `logoFile = "icon.png"` 改为 26.1.2 的 `bannerFile` / `iconFile` 写法；
- 新增/准备 banner 图（例如 `assets/mtr/banner.png` 或根目录对应文件），确保 mod 列表能显示。
- 仅外观问题，不影响启动。
