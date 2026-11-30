# Renders the original MiniDesk icon (2x2 glowing modular tiles) as a multi-size .ico.
Add-Type -AssemblyName System.Drawing
$outDir = Join-Path $PSScriptRoot '..\agent\PhoneBox.Agent'
$out = Join-Path (Resolve-Path -LiteralPath $outDir).Path 'minidesk.ico'

function New-RoundRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = [Math]::Max(1.0, $r * 2)
    $p.AddArc($x, $y, $d, $d, 180, 90); $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90); $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure()
    return $p
}

function New-Brush([string]$hex, [int]$alpha = 255) {
    $c = [System.Drawing.ColorTranslator]::FromHtml($hex)
    New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb($alpha, $c.R, $c.G, $c.B))
}

function New-IconPng([int]$size) {
    $bmp = New-Object System.Drawing.Bitmap $size, $size
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'
    $g.Clear([System.Drawing.Color]::Transparent)
    $s = $size / 256.0

    # Deep midnight squircle background
    $bgPath = New-RoundRect 0 0 ($size - 1) ($size - 1) (58 * $s)
    $g.FillPath((New-Brush '#090D1A'), $bgPath)

    # Subtle translucent glass frame
    $frame = New-RoundRect (24 * $s) (24 * $s) (208 * $s) (208 * $s) (40 * $s)
    $g.FillPath((New-Brush '#FFFFFF' 22), $frame)
    $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(72, 255, 255, 255)), ([Math]::Max(1.0, 5 * $s))
    $g.DrawPath($pen, $frame)

    # 2x2 glowing modular tiles (Cyan, Violet, Emerald, Rose)
    $tR = [Math]::Max(2.0, 18 * $s)
    $g.FillPath((New-Brush '#22D3EE'), (New-RoundRect (44 * $s) (44 * $s) (74 * $s) (74 * $s) $tR))
    $g.FillPath((New-Brush '#818CF8'), (New-RoundRect (138 * $s) (44 * $s) (74 * $s) (74 * $s) $tR))
    $g.FillPath((New-Brush '#34D399'), (New-RoundRect (44 * $s) (138 * $s) (74 * $s) (74 * $s) $tR))
    $g.FillPath((New-Brush '#F472B6'), (New-RoundRect (138 * $s) (138 * $s) (74 * $s) (74 * $s) $tR))

    # Crisp glass highlights on tiles (visible on >= 32px)
    if ($size -ge 32) {
        $g.FillPath((New-Brush '#FFFFFF' 110), (New-RoundRect (58 * $s) (58 * $s) (46 * $s) (12 * $s) (6 * $s)))
        $g.FillEllipse((New-Brush '#FFFFFF' 140), (160 * $s), (66 * $s), (30 * $s), (30 * $s))
        $g.FillPath((New-Brush '#FFFFFF' 130), (New-RoundRect (62 * $s) (168 * $s) (38 * $s) (14 * $s) (7 * $s)))
    }

    $g.Dispose()
    $ms = New-Object System.IO.MemoryStream
    $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    return , $ms.ToArray()
}

$sizes = 16, 24, 32, 48, 64, 128, 256
$images = foreach ($sz in $sizes) { , (New-IconPng $sz) }

$fs = [System.IO.File]::Create($out)
$bw = New-Object System.IO.BinaryWriter $fs
$bw.Write([uint16]0); $bw.Write([uint16]1); $bw.Write([uint16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) {
    $sz = $sizes[$i]; $len = $images[$i].Length
    $dim = if ($sz -ge 256) { 0 } else { $sz }
    $bw.Write([byte]$dim); $bw.Write([byte]$dim)
    $bw.Write([byte]0); $bw.Write([byte]0); $bw.Write([uint16]1); $bw.Write([uint16]32)
    $bw.Write([uint32]$len); $bw.Write([uint32]$offset)
    $offset += $len
}
foreach ($img in $images) { $bw.Write([byte[]]$img) }
$bw.Close()
"icon written: $out ($((Get-Item $out).Length) bytes)"
