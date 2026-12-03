# Bouwt de installeerbare telefoon-app (map "docs", die GitHub Pages online zet) uit boodschappenroute.html.
# Draai dit na elke wijziging aan boodschappenroute.html, en zet daarna de wijziging op GitHub.
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$out = Join-Path $root "docs"
New-Item -ItemType Directory -Force $out | Out-Null
$utf8 = New-Object Text.UTF8Encoding $false

# 1. index.html: de pagina met een volledige <head> voor een installeerbare app
$page = [IO.File]::ReadAllText((Join-Path $root "boodschappenroute.html"), [Text.Encoding]::UTF8)
$page = $page -replace '<meta charset="utf-8">\s*', ''
$head = @'
<!doctype html>
<html lang="nl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<meta name="theme-color" content="#FFD000">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-title" content="Boodschappen">
<meta name="apple-mobile-web-app-status-bar-style" content="default">
<link rel="manifest" href="manifest.webmanifest">
<link rel="icon" type="image/png" sizes="192x192" href="icon-192.png">
<link rel="apple-touch-icon" href="apple-touch-icon.png">
<style>:root{padding-top:env(safe-area-inset-top,0px);padding-bottom:env(safe-area-inset-bottom,0px)}body{margin:0}img{max-width:100%}</style>
</head>
<body>
'@
$tail = @'
<script>
if ("serviceWorker" in navigator) {
  window.addEventListener("load", () => {
    navigator.serviceWorker.register("sw.js").then(reg => reg.update()).catch(() => {});
  });
  // Nieuwe versie actief geworden: één keer herladen zodat je meteen de nieuwste app ziet
  let reloaded = false;
  navigator.serviceWorker.addEventListener("controllerchange", () => { if (!reloaded) { reloaded = true; location.reload(); } });
}
</script>
</body>
</html>
'@
[IO.File]::WriteAllText((Join-Path $out "index.html"), $head + $page + "`n" + $tail, $utf8)

# 2. sw.js met een nieuw versienummer, zodat telefoons de update oppikken
$version = Get-Date -Format "yyyyMMddHHmmss"
$sw = [IO.File]::ReadAllText((Join-Path $root "sw-bron.js"), [Text.Encoding]::UTF8).Replace("__VERSIE__", $version)
[IO.File]::WriteAllText((Join-Path $out "sw.js"), $sw, $utf8)

# 3. manifest
Copy-Item (Join-Path $root "manifest.webmanifest") $out -Force

# 4. iconen (alleen maken als ze er nog niet zijn)
Add-Type -AssemblyName System.Drawing
function New-AppIcon([int]$size, [string]$path) {
  $bmp = New-Object Drawing.Bitmap $size, $size
  $g = [Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = "AntiAlias"
  $g.Clear([Drawing.Color]::FromArgb(255, 255, 208, 0))
  $ink = [Drawing.Color]::FromArgb(255, 26, 26, 23)
  $s = $size / 100.0
  # Route: een slingerende lijn met drie haltes
  $pen = New-Object Drawing.Pen $ink, (7 * $s)
  $pen.StartCap = "Round"; $pen.EndCap = "Round"; $pen.LineJoin = "Round"
  $pts = @(
    (New-Object Drawing.PointF (32*$s), (28*$s)), (New-Object Drawing.PointF (68*$s), (28*$s)),
    (New-Object Drawing.PointF (68*$s), (50*$s)), (New-Object Drawing.PointF (32*$s), (50*$s)),
    (New-Object Drawing.PointF (32*$s), (72*$s)), (New-Object Drawing.PointF (68*$s), (72*$s))
  )
  $g.DrawLines($pen, [Drawing.PointF[]]$pts)
  $brush = New-Object Drawing.SolidBrush $ink
  $white = New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(255, 255, 208, 0))
  foreach ($p in @(@(32, 28), @(68, 50), @(68, 72))) {
    $r = 9 * $s
    $g.FillEllipse($brush, ($p[0]*$s) - $r, ($p[1]*$s) - $r, 2*$r, 2*$r)
    $r2 = 4 * $s
    $g.FillEllipse($white, ($p[0]*$s) - $r2, ($p[1]*$s) - $r2, 2*$r2, 2*$r2)
  }
  $g.Dispose()
  $bmp.Save($path, [Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
}
foreach ($i in @(@(192, "icon-192.png"), @(512, "icon-512.png"), @(180, "apple-touch-icon.png"))) {
  $p = Join-Path $out $i[1]
  if (-not (Test-Path $p)) { New-AppIcon $i[0] $p }
}
"App gebouwd in $out (versie $version)"
