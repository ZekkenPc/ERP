# ERP - Fix encoding
# Autor: emmarher
# Ejecutar desde: C:\Users\borut\Downloads\ERP\ERP

$base = "C:\Users\borut\Downloads\ERP\ERP"
Set-Location $base

function Fix-File($path) {
    if (!(Test-Path $path)) { Write-Host "SKIP $path" -ForegroundColor Yellow; return }
    $content = [System.IO.File]::ReadAllText((Resolve-Path $path), [System.Text.Encoding]::UTF8)

    $content = $content -replace 'Cerrar Sesi.n', 'Cerrar Sesion'
    $content = $content -replace 'Cerrar sesi.n', 'Cerrar sesion'
    $content = $content -replace 'sesi.n', 'sesion'
    $content = $content -replace 'Sesi.n', 'Sesion'
    $content = $content -replace 'contrase.a', 'contrasena'
    $content = $content -replace 'Contrase.a', 'Contrasena'
    $content = $content -replace 'eliminaci.n', 'eliminacion'
    $content = $content -replace 'creaci.n', 'creacion'
    $content = $content -replace 'gesti.n', 'gestion'
    $content = $content -replace 'informaci.n', 'informacion'
    $content = $content -replace 'configuraci.n', 'configuracion'
    $content = $content -replace 'acci.n', 'accion'
    $content = $content -replace 'versi.n', 'version'
    $content = $content -replace 'descripci.n', 'descripcion'
    $content = $content -replace 'tel.fono', 'telefono'
    $content = $content -replace 'n.mero', 'numero'
    $content = $content -replace 'c.digo', 'codigo'

    [System.IO.File]::WriteAllText((Resolve-Path $path), $content, (New-Object System.Text.UTF8Encoding $false))
    Write-Host "OK $path" -ForegroundColor Green
}

$files = @(
    "src\app\shared\components\sidebar\sidebar.component.ts",
    "src\app\shared\components\sidebar\sidebar.component.html",
    "src\app\pages\login\login.component.ts",
    "src\app\pages\login\login.component.html",
    "src\app\pages\principal\principal.component.ts",
    "src\app\pages\principal\principal.component.html",
    "src\app\pages\dashboard\dashboard.component.ts",
    "src\app\pages\dashboard\dashboard.component.html",
    "src\app\pages\kanban\kanban.component.ts",
    "src\app\pages\kanban\kanban.component.html",
    "src\app\pages\ticket-list\ticket-list.component.ts",
    "src\app\pages\ticket-list\ticket-list.component.html",
    "src\app\pages\ticket-detail\ticket-detail.component.ts",
    "src\app\pages\ticket-detail\ticket-detail.component.html",
    "src\app\pages\usuario\usuario.component.ts",
    "src\app\pages\usuario\usuario.component.html",
    "src\app\pages\grupo\grupo.component.ts",
    "src\app\pages\grupo\grupo.component.html",
    "src\app\pages\super-admin\super-admin.component.ts",
    "src\app\pages\super-admin\super-admin.component.html"
)

foreach ($f in $files) { Fix-File $f }

Write-Host ""
Write-Host "Fix encoding listo. Ejecuta: ng serve" -ForegroundColor Cyan
