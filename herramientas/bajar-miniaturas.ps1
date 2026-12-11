# Descarga las miniaturas de tus videos (los IDs de ids.txt) a media\thumbs.
# Así el sitio no depende de YouTube para las imágenes y el efecto WebGL funciona siempre.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$root = Split-Path -Parent $PSScriptRoot
$out  = Join-Path $root 'media\thumbs'
New-Item -ItemType Directory -Force $out | Out-Null
$ids = Get-Content (Join-Path $PSScriptRoot 'ids.txt') -Encoding UTF8 | Where-Object { $_ -and -not $_.TrimStart().StartsWith('#') } | ForEach-Object { ($_.Trim() -split '\s+')[0] }
foreach ($id in $ids) {
  $ok = $false
  # oardefault es la miniatura vertical de los Shorts; si no existe, se usa la horizontal.
  foreach ($name in 'oardefault', 'maxresdefault', 'hqdefault') {
    try {
      Invoke-WebRequest -Uri "https://i.ytimg.com/vi/$id/$name.jpg" -OutFile (Join-Path $out "$id.jpg") -UseBasicParsing
      Write-Host "  $id  <- $name"
      $ok = $true; break
    } catch { }
  }
  if (-not $ok) { Write-Host "  $id  no se pudo descargar (revisa el ID en ids.txt)" -ForegroundColor Yellow }
}
& (Join-Path $PSScriptRoot 'actualizar-medios.ps1')
Write-Host ''
Write-Host 'Listo. Sube los cambios a GitHub (carpeta media) para verlos en el sitio.' -ForegroundColor Green
