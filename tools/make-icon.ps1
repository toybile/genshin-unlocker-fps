# Builds the app icon: a purple square with a golden lightning bolt.
#   src/app.ico         regular icon (shortcut, tray, window)
#   src/app-pronto.ico  same icon with a green dot (update finished)
#   src/app.png         256 px, for the WPF window
Add-Type -AssemblyName System.Drawing
$src = Join-Path (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)) 'src'

function Desenhar([int]$t, [bool]$pronto) {
    $bmp = New-Object Drawing.Bitmap $t, $t
    $g = [Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'; $g.Clear([Drawing.Color]::Transparent)
    $k = $t / 256.0
    # background: rounded purple square
    $r = 56 * $k; $m = 8 * $k; $w = $t - 2 * $m
    $p = New-Object Drawing.Drawing2D.GraphicsPath
    $p.AddArc($m, $m, $r, $r, 180, 90); $p.AddArc($m + $w - $r, $m, $r, $r, 270, 90)
    $p.AddArc($m + $w - $r, $m + $w - $r, $r, $r, 0, 90); $p.AddArc($m, $m + $w - $r, $r, $r, 90, 90); $p.CloseFigure()
    $fundo = New-Object Drawing.Drawing2D.LinearGradientBrush ([Drawing.PointF]::new(0, 0)), ([Drawing.PointF]::new($t, $t)), ([Drawing.Color]::FromArgb(74, 52, 160)), ([Drawing.Color]::FromArgb(28, 20, 64))
    $g.FillPath($fundo, $p)
    # golden bolt
    $pts = @(@(150, 30), @(66, 142), @(120, 142), @(100, 228), @(192, 108), @(136, 108), @(166, 30)) | ForEach-Object { [Drawing.PointF]::new($_[0] * $k, $_[1] * $k) }
    $ouro = New-Object Drawing.Drawing2D.LinearGradientBrush ([Drawing.PointF]::new(0, 30 * $k)), ([Drawing.PointF]::new(0, 228 * $k)), ([Drawing.Color]::FromArgb(255, 226, 160)), ([Drawing.Color]::FromArgb(214, 160, 70))
    $g.FillPolygon($ouro, $pts)
    if ($pronto) {
        $d = 96 * $k; $x = $t - $d - 2 * $k
        $g.FillEllipse((New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(28, 20, 64))), $x - 6 * $k, 2 * $k - 6 * $k + 6 * $k, $d + 12 * $k, $d + 12 * $k)
        $g.FillEllipse((New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(110, 220, 150))), $x, 8 * $k, $d, $d)
    }
    $g.Dispose(); $bmp
}

function Salvar-Ico($caminho, [bool]$pronto) {
    $tamanhos = 16, 24, 32, 48, 64, 256
    # 256 px is stored as PNG; smaller sizes as 32-bit BMP, which System.Drawing (tray) reads without errors
    $pngs = foreach ($t in $tamanhos) {
        $bmp = Desenhar $t $pronto; $ms = New-Object IO.MemoryStream
        if ($t -ge 256) { $bmp.Save($ms, 'Png') } else {
            $w = New-Object IO.BinaryWriter $ms
            $w.Write([uint32]40); $w.Write([int32]$t); $w.Write([int32]($t * 2)); $w.Write([uint16]1); $w.Write([uint16]32)
            $w.Write([uint32]0); $w.Write([uint32]0); $w.Write([int32]0); $w.Write([int32]0); $w.Write([uint32]0); $w.Write([uint32]0)
            for ($y = $t - 1; $y -ge 0; $y--) { for ($x = 0; $x -lt $t; $x++) { $c = $bmp.GetPixel($x, $y); $w.Write([byte]$c.B); $w.Write([byte]$c.G); $w.Write([byte]$c.R); $w.Write([byte]$c.A) } }
            $linha = [int]([math]::Ceiling($t / 32.0) * 4); $w.Write((New-Object byte[] ($linha * $t)))
            $w.Flush()
        }
        , $ms.ToArray()
    }
    $fs = [IO.File]::Create($caminho); $bw = New-Object IO.BinaryWriter $fs
    $bw.Write([uint16]0); $bw.Write([uint16]1); $bw.Write([uint16]$tamanhos.Count)
    $off = 6 + 16 * $tamanhos.Count
    for ($i = 0; $i -lt $tamanhos.Count; $i++) {
        $t = $tamanhos[$i]; $b = if ($t -ge 256) { 0 } else { $t }
        $bw.Write([byte]$b); $bw.Write([byte]$b); $bw.Write([byte]0); $bw.Write([byte]0)
        $bw.Write([uint16]1); $bw.Write([uint16]32); $bw.Write([uint32]$pngs[$i].Length); $bw.Write([uint32]$off)
        $off += $pngs[$i].Length
    }
    foreach ($png in $pngs) { $bw.Write($png) }
    $bw.Close()
}

Salvar-Ico (Join-Path $src 'app.ico') $false
Salvar-Ico (Join-Path $src 'app-pronto.ico') $true
(Desenhar 256 $false).Save((Join-Path $src 'app.png'), 'Png')
Write-Host "Icons written to $src"
