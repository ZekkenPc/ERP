# ============================================================
# ERP - Fix style inline usuario.component.html
# Ejecutar desde: C:\Users\borut\Downloads\ERP\ERP
# ============================================================

$base = "C:\Users\borut\Downloads\ERP\ERP"
Set-Location $base

$file = "src\app\pages\usuario\usuario.component.html"
$content = Get-Content $file -Raw

$content = $content -replace 'style="flex:1; text-align:center; min-width:120px;"', '[ngStyle]="{flex:''1'', ''text-align'':''center'', ''min-width'':''120px''}"'

Set-Content $file $content -Encoding UTF8
Write-Host "OK $file" -ForegroundColor Green
Write-Host "Ejecuta: ng serve" -ForegroundColor Cyan
