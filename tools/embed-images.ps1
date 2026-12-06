# img/ の図柄PNGを base64 にして index.html の /*IMG-BEGIN*/ ... /*IMG-END*/ の間に埋め込む。
# 使い方（リポジトリのフォルダで）: powershell -ExecutionPolicy Bypass -File tools\embed-images.ps1
$root = Split-Path -Parent $PSScriptRoot
$html = Join-Path $root 'index.html'
# 図柄コード → ファイル名
$map = [ordered]@{ '7' = 'red7.png'; 'S' = 'white7.png'; 'B' = 'bar.png'; 'E' = 'bell.png'; 'P' = 'replay.png'; 'W' = 'watermelon.png'; 'C' = 'cherry.png' }

$parts = @()
foreach ($k in $map.Keys) {
  $f = Join-Path (Join-Path $root 'img') $map[$k]
  # 同じ名前の .webp があればそちらを使う（tools/to-webp.mjs で作る。PNG の約5分の1の大きさ）
  $w = [IO.Path]::ChangeExtension($f, '.webp')
  $mime = 'image/png'
  if (Test-Path $w) { $f = $w; $mime = 'image/webp' }
  if (Test-Path $f) {
    $b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($f))
    $parts += "'$k':'data:$mime;base64,$b64'"
  } else {
    Write-Warning "見つかりません: $f（この図柄はベクター描画のまま）"
  }
}
$block = '/*IMG-BEGIN*/window.IMG_SRC = {' + ($parts -join ',') + '};/*IMG-END*/'

$utf8 = New-Object Text.UTF8Encoding($false)
$text = [IO.File]::ReadAllText($html, $utf8)
$re = [regex]'/\*IMG-BEGIN\*/.*?/\*IMG-END\*/'
if (-not $re.IsMatch($text)) { throw 'index.html に /*IMG-BEGIN*/ ... /*IMG-END*/ がありません' }
$text = $re.Replace($text, { param($m) $block }, 1)
[IO.File]::WriteAllText($html, $text, $utf8)
"埋め込み完了: $($parts.Count) 枚"
