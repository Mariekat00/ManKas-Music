#Requires -Version 5.1
Add-Type -AssemblyName System.Drawing

$outputDir = "E:\ManKas\ManKas Music\mankas_music\assets"

function New-Screenshot($file, $title, $subtitle) {
    $bmp = New-Object System.Drawing.Bitmap(360, 640)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'HighQuality'
    $rect = New-Object System.Drawing.Rectangle(0, 0, 360, 640)
    $brush1 = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect,
        [System.Drawing.Color]::FromArgb(255,26,26,46),
        [System.Drawing.Color]::FromArgb(255,106,27,154), 45.0)
    $g.FillRectangle($brush1, $rect)

    $fontBig   = New-Object System.Drawing.Font('Segoe UI', 22, [System.Drawing.FontStyle]::Bold)
    $fontSmall = New-Object System.Drawing.Font('Segoe UI', 13, [System.Drawing.FontStyle]::Regular)
    $fontTiny  = New-Object System.Drawing.Font('Segoe UI', 9,  [System.Drawing.FontStyle]::Regular)
    $brushW    = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $brushL    = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(200,255,255,255))
    $fmt       = New-Object System.Drawing.StringFormat
    $fmt.Alignment = 'Center'
    $fmt.LineAlignment = 'Center'

    $g.DrawString($title,    $fontBig,   $brushW, 180, 200, $fmt)
    $g.DrawString($subtitle, $fontSmall, $brushL, 180, 270, $fmt)
    $g.DrawString("ManKas Music v2.0 - ManKas Corporation", $fontTiny, $brushL, 180, 580, $fmt)

    $bmp.Save([IO.Path]::GetFullPath($file), [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose(); $bmp.Dispose()
    Write-Host "Cree : $file"
}

$out = $outputDir
New-Screenshot "$out\screenshot_01_bibliotheque.png" "Bibliotheque musicale" "Parcourez vos chansons, albums, artistes et dossiers"
New-Screenshot "$out\screenshot_02_player.png" "Lecteur complet" "Ecouteur, paroles, favoris et minuteur de sommeil"
New-Screenshot "$out\screenshot_03_equalizer.png" "Egaliseur integre" "10 bandes avec presets personnalisables"
