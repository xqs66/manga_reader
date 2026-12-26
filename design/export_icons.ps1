$ErrorActionPreference = 'Stop'
$outDir = Join-Path (Split-Path $PSScriptRoot -Parent) 'assets\icons'
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir | Out-Null }

function Write-Icon([string]$name, [string]$body) {
  $svg = @"
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000000" stroke-width="1.6">
$body
</svg>
"@
  Set-Content -Path (Join-Path $outDir "$name.svg") -Value $svg -Encoding utf8
}

Write-Icon 'back' '  <path d="M15 5 8 12l7 7"/>'
Write-Icon 'search' "  <circle cx=`"11`" cy=`"11`" r=`"6`"/>`n  <path d=`"m16 16 4 4`"/>"
Write-Icon 'sort' '  <path d="M8 6h12M8 12h8M8 18h4M4 6v12"/>'
Write-Icon 'more' "  <circle cx=`"12`" cy=`"6`" r=`"1.3`" fill=`"#000000`" stroke=`"none`"/>`n  <circle cx=`"12`" cy=`"12`" r=`"1.3`" fill=`"#000000`" stroke=`"none`"/>`n  <circle cx=`"12`" cy=`"18`" r=`"1.3`" fill=`"#000000`" stroke=`"none`"/>"
Write-Icon 'more_horiz' "  <circle cx=`"6`" cy=`"12`" r=`"1.3`" fill=`"#000000`" stroke=`"none`"/>`n  <circle cx=`"12`" cy=`"12`" r=`"1.3`" fill=`"#000000`" stroke=`"none`"/>`n  <circle cx=`"18`" cy=`"12`" r=`"1.3`" fill=`"#000000`" stroke=`"none`"/>"
Write-Icon 'close' '  <path d="M6 6l12 12M18 6 6 18"/>'
Write-Icon 'check' '  <path d="M5 12.5 9 16.5 19 6.5"/>'
Write-Icon 'pencil' "  <path d=`"M4 20h4l10-10-4-4L4 16v4Z`"/>`n  <path d=`"m13 7 4 4`"/>"
Write-Icon 'books' '  <path d="M5 5h6v14H5zM13 5h6v14h-6z"/>'
Write-Icon 'merge' "  <path d=`"M8 7h11v11H8z`"/>`n  <path d=`"M5 4h11v11`"/>"
Write-Icon 'archive' "  <path d=`"M4 8h16v11H4z`"/>`n  <path d=`"M8 8V6h8v2`"/>"
Write-Icon 'folder' '  <path d="M4 7.5A2.5 2.5 0 0 1 6.5 5H10l2 2h5.5A2.5 2.5 0 0 1 20 9.5v7A2.5 2.5 0 0 1 17.5 19h-11A2.5 2.5 0 0 1 4 16.5v-9Z"/>'
Write-Icon 'grid' "  <rect x=`"4`" y=`"4`" width=`"7`" height=`"7`"/>`n  <rect x=`"13`" y=`"4`" width=`"7`" height=`"7`"/>`n  <rect x=`"4`" y=`"13`" width=`"7`" height=`"7`"/>`n  <rect x=`"13`" y=`"13`" width=`"7`" height=`"7`"/>"
Write-Icon 'trash' '  <path d="M5 7h14M9 7V5h6v2M8 7l1 12h6l1-12"/>'
Write-Icon 'history' "  <circle cx=`"12`" cy=`"12`" r=`"8`"/>`n  <path d=`"M12 8v5l3 2`"/>"
Write-Icon 'chart' '  <path d="M5 19V9M12 19V5M19 19v-7"/>'
Write-Icon 'settings' "  <circle cx=`"12`" cy=`"12`" r=`"3`"/>`n  <path d=`"M12 4v2M12 18v2M4 12h2M18 12h2M6.3 6.3l1.4 1.4M16.3 16.3l1.4 1.4M17.7 6.3l-1.4 1.4M7.7 16.3l-1.4 1.4`"/>"
Write-Icon 'sun' "  <circle cx=`"12`" cy=`"12`" r=`"4`"/>`n  <path d=`"M12 3v2M12 19v2M4 12h2M18 12h2`"/>"
Write-Icon 'book' "  <path d=`"M5 5h9a3 3 0 0 1 3 3v11H8a3 3 0 0 0-3 3V5Z`"/>`n  <path d=`"M8 19h11`"/>"
Write-Icon 'computer' "  <rect x=`"4`" y=`"5`" width=`"16`" height=`"11`" rx=`"1.5`"/>`n  <path d=`"M8 19h8M12 16v3`"/>"
Write-Icon 'info' "  <circle cx=`"12`" cy=`"12`" r=`"8`"/>`n  <path d=`"M12 11v5`"/>`n  <circle cx=`"12`" cy=`"8`" r=`"0.6`" fill=`"#000000`" stroke=`"none`"/>"
Write-Icon 'sliders' "  <path d=`"M5 8h14M5 12h14M5 16h14`"/>`n  <circle cx=`"9`" cy=`"8`" r=`"1.4`" fill=`"#000000`" stroke=`"none`"/>`n  <circle cx=`"15`" cy=`"12`" r=`"1.4`" fill=`"#000000`" stroke=`"none`"/>`n  <circle cx=`"11`" cy=`"16`" r=`"1.4`" fill=`"#000000`" stroke=`"none`"/>"
Write-Icon 'list' "  <path d=`"M8 7h12M8 12h12M8 17h12`"/>`n  <circle cx=`"4.5`" cy=`"7`" r=`"1.1`" fill=`"#000000`" stroke=`"none`"/>`n  <circle cx=`"4.5`" cy=`"12`" r=`"1.1`" fill=`"#000000`" stroke=`"none`"/>`n  <circle cx=`"4.5`" cy=`"17`" r=`"1.1`" fill=`"#000000`" stroke=`"none`"/>"
Write-Icon 'wifi' "  <path d=`"M5 10.5c3.8-3.4 10.2-3.4 14 0`"/>`n  <path d=`"M8 13.5c2.2-2 5.8-2 8 0`"/>`n  <circle cx=`"12`" cy=`"17`" r=`"1.1`" fill=`"#000000`" stroke=`"none`"/>"
Write-Icon 'share' "  <circle cx=`"6`" cy=`"12`" r=`"2.2`"/>`n  <circle cx=`"17`" cy=`"7`" r=`"2.2`"/>`n  <circle cx=`"17`" cy=`"17`" r=`"2.2`"/>`n  <path d=`"M8 11.2 15 8.2M8 12.8 15 15.8`"/>"

Write-Output "exported icons to $outDir"
