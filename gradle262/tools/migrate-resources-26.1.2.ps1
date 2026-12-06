# migrate-resources-26.1.2.ps1
#
# One-shot/idempotent migration of the MTR NeoForge resources from 1.21.1/NeoForge 21.1
# layouts to Minecraft 26.1.2 / NeoForge 26.1.2 layouts.
#
# It performs, in order:
#   1. copy build-generated resources (font definition, translations, custom resources,
#      block loot tables) from a reference 1.21.1 build tree into this worktree
#      (only files that are missing; the generated files are .gitignore'd in the repo)
#   2. rename data-pack directories to the 26.1.2 singular names
#      (recipes->recipe, loot_tables->loot_table, tags/blocks->tags/block, tags/items->tags/item)
#   3. convert recipe JSON to the 26.1.2 schema
#      (result.item -> result.id; {item:..}/{tag:..} ingredients -> "ns:id"/"#tag")
#   4. generate assets/<ns>/items/<id>.json client item model definitions for every
#      registered item (items are parsed from Items.java / Blocks.java)
#   5. convert the block models of the blocks that were RenderLayer.getTranslucent() in
#      1.21.1 to 26.1.2 `force_translucent` texture objects (render types are now baked
#      into the model, `render_type` no longer exists)
#   6. write the 26.1.2 pack.mcmeta (min_format/max_format)
#
# Run from anywhere:
#   pwsh -File D:\MTR-26.1.2\gradle262\tools\migrate-resources-26.1.2.ps1
#
param(
	[string]$Root = 'D:\MTR-26.1.2',
	[string]$ReferenceResources = 'D:\Minecraft-Transit-Railway-4.0.6\neoforge\src\main\resources'
)

$ErrorActionPreference = 'Stop'
$resources = Join-Path $Root 'neoforge\src\main\resources'
$javaRoot = Join-Path $Root 'neoforge\src\main\java'
$log = New-Object System.Collections.Generic.List[string]
function Log([string]$message) {
	$log.Add($message)
	Write-Host $message
}
function Ensure-Directory([string]$path) {
	if (-not (Test-Path -LiteralPath $path)) { New-Item -ItemType Directory -Force -Path $path | Out-Null }
}
function Ensure-TextFileUnchanged {
	param([string]$path, [string]$content)
	if ((Test-Path -LiteralPath $path) -and ((Get-Content -LiteralPath $path -Raw) -eq $content)) { return $false }
	Ensure-Directory (Split-Path -Parent $path)
	[System.IO.File]::WriteAllText($path, $content, (New-Object System.Text.UTF8Encoding($false)))
	return $true
}

if (-not (Test-Path -LiteralPath $resources)) { throw "Missing resources directory: $resources" }

# ---------------------------------------------------------------------------------------
# 1. copy generated resources from a reference 1.21.1 build tree
# ---------------------------------------------------------------------------------------
$generated = @(
	'assets/mtr/font/mtr.json',
	'assets/mtr/mtr_custom_resources.json'
)
$generatedDirs = @(
	'assets/mtr/lang',
	'data/mtr/loot_tables',
	'data/mtrsteamloco/loot_tables'
)
$copied = 0
if (Test-Path -LiteralPath $ReferenceResources) {
	$generatedRoots = @()
	foreach ($rel in $generated) {
		$source = Join-Path $ReferenceResources ($rel -replace '/', '\')
		if (Test-Path -LiteralPath $source) { $generatedRoots += ,@($source, $rel) }
	}
	foreach ($relDir in $generatedDirs) {
		$sourceDir = Join-Path $ReferenceResources ($relDir -replace '/', '\')
		if (Test-Path -LiteralPath $sourceDir) {
			foreach ($file in Get-ChildItem -LiteralPath $sourceDir -Recurse -File) {
				$rel = $file.FullName.Substring($ReferenceResources.Length).TrimStart('\') -replace '\\', '/'
				# the reference tree still uses the 1.21.1 directory names, write directly into
				# the 26.1.2 layout so that re-running the script is a no-op
				$rel = $rel -replace '^data/mtr/loot_tables/', 'data/mtr/loot_table/'
				$rel = $rel -replace '^data/mtrsteamloco/loot_tables/', 'data/mtrsteamloco/loot_table/'
				$rel = $rel -replace '^data/mtr/recipes/', 'data/mtr/recipe/'
				$rel = $rel -replace '^data/mtrsteamloco/recipes/', 'data/mtrsteamloco/recipe/'
				$rel = $rel -replace '^data/minecraft/tags/blocks/', 'data/minecraft/tags/block/'
				$rel = $rel -replace '^data/c/tags/items/', 'data/c/tags/item/'
				$generatedRoots += ,@($file.FullName, $rel)
			}
		}
	}
	foreach ($entry in $generatedRoots) {
		$source = $entry[0]
		$rel = $entry[1]
		$target = Join-Path $resources ($rel -replace '/', '\')
		if (-not (Test-Path -LiteralPath $target)) {
			Ensure-Directory (Split-Path -Parent $target)
			Copy-Item -LiteralPath $source -Destination $target
			$copied++
		}
	}
	Log "generated resources copied from reference tree: $copied file(s)"
} else {
	Log "WARNING: reference resources tree not found, skipped generated resource copy: $ReferenceResources"
}

# ---------------------------------------------------------------------------------------
# 2. data pack directories: 1.21.1 -> 26.1.2 singular names
# ---------------------------------------------------------------------------------------
$renames = @(
	@('data/mtr/recipes', 'data/mtr/recipe'),
	@('data/mtrsteamloco/recipes', 'data/mtrsteamloco/recipe'),
	@('data/mtr/loot_tables', 'data/mtr/loot_table'),
	@('data/mtrsteamloco/loot_tables', 'data/mtrsteamloco/loot_table'),
	@('data/minecraft/tags/blocks', 'data/minecraft/tags/block'),
	@('data/c/tags/items', 'data/c/tags/item')
)
foreach ($rename in $renames) {
	$source = Join-Path $resources ($rename[0] -replace '/', '\')
	$target = Join-Path $resources ($rename[1] -replace '/', '\')
	if (Test-Path -LiteralPath $source) {
		Ensure-Directory (Split-Path -Parent $target)
		if (Test-Path -LiteralPath $target) {
			# merge into the already-migrated directory (idempotent re-run)
			foreach ($file in Get-ChildItem -LiteralPath $source -Recurse -File) {
				$inner = $file.FullName.Substring($source.Length).TrimStart('\')
				$dest = Join-Path $target $inner
				Ensure-Directory (Split-Path -Parent $dest)
				Move-Item -LiteralPath $file.FullName -Destination $dest -Force
			}
			Get-ChildItem -LiteralPath $source -Recurse -Directory | Sort-Object { $_.FullName.Length } -Descending | Remove-Item -Force
			Remove-Item -LiteralPath $source -Force
		} else {
			Move-Item -LiteralPath $source -Destination $target
		}
		Log "renamed data directory: $($rename[0]) -> $($rename[1])"
	}
}

# ---------------------------------------------------------------------------------------
# 3. recipes: 1.21.1 schema -> 26.1.2 schema
# ---------------------------------------------------------------------------------------
$recipeDirs = @(
	(Join-Path $resources 'data\mtr\recipe'),
	(Join-Path $resources 'data\mtrsteamloco\recipe')
)
$recipesConverted = 0
foreach ($recipeDir in $recipeDirs) {
	if (-not (Test-Path -LiteralPath $recipeDir)) { continue }
	foreach ($file in Get-ChildItem -LiteralPath $recipeDir -File -Filter '*.json') {
		$text = Get-Content -LiteralPath $file.FullName -Raw
		if ($text -match '"id"\s*:' -and $text -notmatch '"item"\s*:' -and $text -notmatch '"tag"\s*:') {
			continue # already converted
		}
		$original = $text
		# result: {"item": "ns:id", ...} -> {"id": "ns:id", ...}
		$text = [regex]::Replace($text, '(?s)("result"\s*:\s*\{[^{}]*?)"item"\s*:', '$1"id":')
		# ingredient object {"item": "ns:id"} -> "ns:id"
		$text = [regex]::Replace($text, '(?s)\{\s*"item"\s*:\s*"([^"]+)"\s*\}', '"$1"')
		# ingredient object {"tag": "c:tag"} -> "#c:tag"
		$text = [regex]::Replace($text, '(?s)\{\s*"tag"\s*:\s*"([^"]+)"\s*\}', '"#$1"')
		if ($text -ne $original) {
			[System.IO.File]::WriteAllText($file.FullName, $text, (New-Object System.Text.UTF8Encoding($false)))
			$recipesConverted++
		}
		try {
			$null = Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json
		} catch {
			throw "recipe conversion produced invalid JSON: $($file.FullName): $($_.Exception.Message)"
		}
	}
}
Log "recipes converted to 26.1.2 schema: $recipesConverted file(s)"

# ---------------------------------------------------------------------------------------
# 4. assets/<ns>/items/<id>.json client item model definitions
# ---------------------------------------------------------------------------------------
function Get-RegisteredItems {
	$result = @()
	$itemsJava = Join-Path $javaRoot 'org\mtr\mod\Items.java'
	$blocksJava = Join-Path $javaRoot 'org\mtr\mod\Blocks.java'
	if (Test-Path -LiteralPath $itemsJava) {
		foreach ($line in Get-Content -LiteralPath $itemsJava) {
			if ($line -match '^\s*([A-Z0-9_]+)\s*=\s*Init\.REGISTRY\.registerItem\(new Identifier\(Init\.(MOD_ID|MOD_ID_NTE), "([^"]+)"\)') {
				$namespace = if ($matches[2] -eq 'MOD_ID_NTE') { 'mtrsteamloco' } else { 'mtr' }
				$result += [pscustomobject]@{ Namespace = $namespace; Id = $matches[3] }
			}
		}
	}
	if (Test-Path -LiteralPath $blocksJava) {
		foreach ($line in Get-Content -LiteralPath $blocksJava) {
			if ($line -match '^\s*([A-Z0-9_]+)\s*=\s*registerBlockWithBlockItem\(new Identifier\(Init\.(MOD_ID|MOD_ID_NTE), "([^"]+)"\)') {
				$namespace = if ($matches[2] -eq 'MOD_ID_NTE') { 'mtrsteamloco' } else { 'mtr' }
				$result += [pscustomobject]@{ Namespace = $namespace; Id = $matches[3] }
			}
		}
	}
	return $result | Sort-Object Namespace, Id -Unique
}

function Resolve-ItemModel([string]$namespace, [string]$id) {
	$itemModel = Join-Path $resources ("assets\{0}\models\item\{1}.json" -f $namespace, $id)
	if (Test-Path -LiteralPath $itemModel) { return "${namespace}:item/$id" }
	$blockModel = Join-Path $resources ("assets\{0}\models\block\{1}.json" -f $namespace, $id)
	if (Test-Path -LiteralPath $blockModel) { return "${namespace}:block/$id" }
	$blockstate = Join-Path $resources ("assets\{0}\blockstates\{1}.json" -f $namespace, $id)
	if (Test-Path -LiteralPath $blockstate) {
		$stateText = Get-Content -LiteralPath $blockstate -Raw
		$modelMatch = [regex]::Match($stateText, '"model"\s*:\s*"([^"]+)"')
		if ($modelMatch.Success) { return $modelMatch.Groups[1].Value }
	}
	return $null
}

$registeredItems = @(Get-RegisteredItems)
$missingItemModels = @()
$itemDefinitions = 0
foreach ($item in $registeredItems) {
	$model = Resolve-ItemModel $item.Namespace $item.Id
	if (-not $model) {
		$missingItemModels += ("{0}:{1}" -f $item.Namespace, $item.Id)
		$model = "{0}:item/{1}" -f $item.Namespace, $item.Id
	}
	$json = "{`n`t`"model`": {`n`t`t`"type`": `"minecraft:model`",`n`t`t`"model`": `"$model`"`n`t}`n}`n"
	$target = Join-Path $resources ("assets\{0}\items\{1}.json" -f $item.Namespace, $item.Id)
	if (Ensure-TextFileUnchanged $target $json) { $itemDefinitions++ }
}
Log ("client item model definitions generated: {0} written, {1} registered item(s) total" -f $itemDefinitions, $registeredItems.Count)
if ($missingItemModels.Count -gt 0) {
	Log ("WARNING: registered item(s) without any model: {0}" -f ($missingItemModels -join ', '))
}
$itemDefinitionFiles = @()
foreach ($namespace in ($registeredItems | Select-Object -ExpandProperty Namespace -Unique)) {
	$dir = Join-Path $resources ("assets\{0}\items" -f $namespace)
	if (Test-Path -LiteralPath $dir) { $itemDefinitionFiles += @(Get-ChildItem -LiteralPath $dir -File -Filter '*.json') }
}
$registeredKeys = $registeredItems | ForEach-Object { "{0}:{1}" -f $_.Namespace, $_.Id }
$extraItemDefinitions = @($itemDefinitionFiles | ForEach-Object { '{0}:{1}' -f $_.Directory.Parent.Name, $_.BaseName } | Where-Object { $registeredKeys -notcontains $_ })
if ($extraItemDefinitions.Count -gt 0) {
	Log ("WARNING: item definition(s) without registered item: {0}" -f ($extraItemDefinitions -join ', '))
}

# ---------------------------------------------------------------------------------------
# 5. translucent block models
#
# The 1.21.1 code registered RenderLayer.getTranslucent() for the blocks listed in InitClient.java,
# and 26.1.2 has no render_type in block models. The first migration attempt therefore rewrote the
# glass textures of those models to the 26.1.2 texture-object form
# `{"sprite": "...", "force_translucent": true}`.
#
# In-world verification showed that this object form makes the affected MTR models render INVISIBLE
# (mtr:station_color_stained_glass rendered nothing at all, the glass panes of mtr:glass_fence_* were
# missing while their metal frames rendered), while vanilla minecraft:glass / minecraft:white_stained_glass
# at the same positions rendered correctly. With plain sprite strings the blocks render again: 26.1.2
# computes the transparency per face from the sprite contents, and the MTR glass textures have alpha.
# The conversion is therefore intentionally NOT applied; the original model files are kept.
$translucentBlocks = @(Get-TranslucentBlockIds)
Log ("translucent block models left untouched (26.1.2 auto-detects sprite transparency; force_translucent object form renders invisible for MTR models): {0} block(s)" -f $translucentBlocks.Count)
# 6. pack.mcmeta: 26.1.2 uses min_format/max_format (resource 84.0 / data 101.1)
# ---------------------------------------------------------------------------------------
$packMcmeta = @'
{
	"pack": {
		"description": "Minecraft Transit Railway",
		"min_format": [84, 0],
		"max_format": [101, 1]
	}
}
'@
$null = Ensure-TextFileUnchanged (Join-Path $resources 'pack.mcmeta') $packMcmeta
Log 'pack.mcmeta written with min_format [84,0] / max_format [101,1]'

Write-Host ''
Write-Host '================ migration summary ================'
$log | ForEach-Object { Write-Host $_ }
