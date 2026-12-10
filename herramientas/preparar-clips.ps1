# Convierte tus clips para la web.
# 1. Exporta de 5 a 10 segundos de cada video (sin importar el formato o la resolución).
# 2. Nombra cada archivo con el ID del video, por ejemplo ZGkUtupPINY.mp4 (los IDs están en ids.txt).
# 3. Ponlos en herramientas\entrada y ejecuta preparar-clips.bat.
# Salen en media\clips: MP4 H.264 sin audio, máximo 1280 px por lado, 8 s, más una imagen de portada.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$in   = Join-Path $PSScriptRoot 'entrada'
$out  = Join-Path $root 'media\clips'
New-Item -ItemType Directory -Force $in, $out | Out-Null
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
  Write-Host 'No encontré ffmpeg. Instálalo una vez con este comando y vuelve a ejecutar:' -ForegroundColor Yellow
  Write-Host '  winget install --id Gyan.FFmpeg'
  exit 1
}
$files = Get-ChildItem -Path (Join-Path $in '*') -File -Include *.mp4, *.mov, *.mkv, *.webm, *.m4v
if (-not $files) { Write-Host "No hay videos en $in"; exit 0 }
foreach ($f in $files) {
  $id = $f.BaseName
  if ($id -notmatch '^[A-Za-z0-9_-]{11}$') { Write-Host "  Salto $($f.Name): el nombre debe ser el ID del video (11 caracteres)." -ForegroundColor Yellow; continue }
  $mp4 = Join-Path $out "$id.mp4"
  $jpg = Join-Path $out "$id.jpg"
  & ffmpeg -y -loglevel error -i $f.FullName -t 8 -an -vf "scale=1280:1280:force_original_aspect_ratio=decrease:force_divisible_by=2,fps=30" -c:v libx264 -preset slow -crf 27 -pix_fmt yuv420p -movflags +faststart $mp4
  if ($LASTEXITCODE -ne 0) { Write-Host "  Error con $($f.Name)" -ForegroundColor Red; continue }
  & ffmpeg -y -loglevel error -ss 0.5 -i $mp4 -frames:v 1 -q:v 4 $jpg
  $mb = [math]::Round((Get-Item $mp4).Length / 1MB, 2)
  Write-Host "  $id.mp4  $mb MB"
}
& (Join-Path $PSScriptRoot 'actualizar-medios.ps1')
Write-Host ''
Write-Host 'Listo. Sube los cambios a GitHub (carpeta media) para verlos en el sitio.' -ForegroundColor Green
