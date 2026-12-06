# fix-missing-particle-textures.ps1
#
# Minecraft 26.1.2 warns "Missing texture references in model <model>: particle" for every model
# whose texture map has no "particle" slot (the particle slot is used for block break particles).
# The vanilla 1.21.1 models that MTR ships do not define it for a few standalone/custom models,
# so 28 of them are patched here by adding `"particle": "<main sprite>"` to their texture map.
#
# The script is idempotent (existing particle entries are kept) and only touches the models that
# are known to miss the slot.
#
# Run from anywhere:
#   powershell -File D:\MTR-26.1.2\gradle262\tools\fix-missing-particle-textures.ps1
param(
	[string]$ModelsDir = 'D:\MTR-26.1.2\neoforge\src\main\resources\assets\mtr\models\block'
)

$ErrorActionPreference = 'Stop'

$particleByModel = @{
	'apg_glass_end_top' = 'mtr:block/apg_glass_single_top'
	'apg_glass_end_bottom' = 'mtr:block/apg_glass_single_bottom'
	'psd_top_left_end' = 'mtr:block/psd_top'
	'psd_top_right_end' = 'mtr:block/psd_top'
	'ceiling_light' = 'mtr:block/white'
}
for ($index = 1; $index -le 4; $index++) {
	$particleByModel["platform_arrow_$index"] = 'mtr:block/platform_arrow'
	$particleByModel["platform_arrow_slab_$index"] = 'mtr:block/platform_arrow'
}
for ($index = 1; $index -le 15; $index++) {
	$particleByModel["rubbish_level_$index"] = 'mtr:block/rubbish'
}

$patched = 0
foreach ($modelName in ($particleByModel.Keys | Sort-Object)) {
	$path = Join-Path $ModelsDir "$modelName.json"
	if (-not (Test-Path -LiteralPath $path)) {
		Write-Host "WARNING: missing model file: $path"
		continue
	}
	$text = [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)
	if ($text -match '"particle"\s*:') {
		continue
	}
	$match = [regex]::Match($text, '"textures"\s*:\s*\{')
	if (-not $match.Success) {
		Write-Host "WARNING: model without textures object: $modelName"
		continue
	}
	$insertAt = $match.Index + $match.Length
	$insert = "`n`t`t`"particle`": `"$($particleByModel[$modelName])`","
	$text = $text.Substring(0, $insertAt) + $insert + $text.Substring($insertAt)
	[System.IO.File]::WriteAllText($path, $text, (New-Object System.Text.UTF8Encoding($false)))
	$patched++
}
Write-Host "particle texture added to $patched model(s)"
