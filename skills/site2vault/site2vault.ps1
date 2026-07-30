<#
.SYNOPSIS
  Holt die Sitemap einer Kundenseite, filtert sie und schreibt jede Seite als
  sauberes Markdown mit YAML-Frontmatter in einen Ordner.

.EXAMPLE
  .\site2vault.ps1 https://kunde.de kunde-mueller list
  .\site2vault.ps1 https://kunde.de kunde-mueller use
  .\site2vault.ps1 https://kunde.de kunde-mueller obscura
  .\site2vault.ps1 -Site https://kunde.de -Out .\kunde -Include '/leistungen'

  Wichtig: der Punkt-Backslash am Anfang ist Pflicht, PowerShell sucht
  Skripte nicht im aktuellen Verzeichnis.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Site,

    [Parameter(Mandatory = $true, Position = 1)]
    [string]$Out,

    # Kurzform wie im cmd-Wrapper: list | use | obscura | use-obscura
    [Parameter(Position = 2)]
    [ValidateSet('', 'list', 'use', 'obscura', 'use-obscura')]
    [string]$Mode = '',

    [ValidateSet('defuddle', 'obscura')]
    [string]$Engine = 'defuddle',

    # Nur die URL-Liste erzeugen, noch nichts crawlen
    [switch]$ListOnly,

    # Vorhandene urls.txt verwenden statt Sitemap neu zu holen
    [switch]$UseUrlFile,

    [int]$Limit = 60,
    [int]$DelayMs = 800,

    # Regex: nur URLs die passen (leer = alle)
    [string]$Include = '',

    # Regex: URLs die rausfliegen
    [string]$Exclude = '/(impressum|datenschutz|agb|cookie|kontakt-danke|tag|tags|autor|author|page/\d+|feed|wp-json|\?)'
)

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# Umlaute: externe Programme (npx/defuddle/obscura) liefern UTF-8.
# Ohne diese Zeilen liest PowerShell 5.1 den Output als CP850 und macht Muell daraus.
try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    [Console]::InputEncoding  = [System.Text.Encoding]::UTF8
} catch { }
$OutputEncoding = [System.Text.Encoding]::UTF8
$env:PYTHONIOENCODING = 'utf-8'

switch ($Mode) {
    'list'        { $ListOnly = $true }
    'use'         { $UseUrlFile = $true }
    'obscura'     { $Engine = 'obscura' }
    'use-obscura' { $UseUrlFile = $true; $Engine = 'obscura' }
}

$UA = 'Mozilla/5.0 (compatible; site2vault/1.0; Konzeptrecherche)'

function Write-Utf8($Path, $Text) {
    $enc = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Text, $enc)
}

function Get-Body($Url) {
    try {
        (Invoke-WebRequest -Uri $Url -UseBasicParsing -Headers @{ 'User-Agent' = $UA } -TimeoutSec 25).Content
    } catch {
        $null
    }
}

function Get-SitemapUrls($Base, $Depth = 0) {
    if ($Depth -gt 3) { return @() }
    $urls = New-Object System.Collections.Generic.List[string]

    $candidates = @()
    if ($Depth -eq 0) {
        # robots.txt liegt immer an der Domain-Root, auch wenn -Site einen
        # Unterpfad wie /de enthaelt.
        $uri = [uri]$Base
        $root = "$($uri.Scheme)://$($uri.Host)"
        $robots = Get-Body "$root/robots.txt"
        if ($robots) {
            foreach ($line in $robots -split "`n") {
                if ($line -match '(?i)^\s*sitemap:\s*(\S+)') { $candidates += $Matches[1].Trim() }
            }
        }
        if (-not $candidates) {
            $candidates = @("$root/sitemap.xml", "$root/sitemap_index.xml", "$root/sitemap-index.xml")
            if ($Base -ne $root) {
                $candidates += @("$Base/sitemap.xml", "$Base/sitemap_index.xml", "$Base/sitemap-index.xml")
            }
        }
    } else {
        $candidates = @($Base)
    }

    foreach ($c in $candidates) {
        $raw = Get-Body $c
        if (-not $raw) { continue }
        try { $xml = [xml]$raw } catch { continue }

        if ($xml.sitemapindex) {
            foreach ($sm in $xml.sitemapindex.sitemap) {
                Get-SitemapUrls $sm.loc ($Depth + 1) | ForEach-Object { $urls.Add($_) }
            }
        }
        if ($xml.urlset) {
            foreach ($u in $xml.urlset.url) { $urls.Add([string]$u.loc) }
        }
        if ($urls.Count -gt 0 -and $Depth -eq 0) { break }
    }
    return $urls | Where-Object { $_ } | Select-Object -Unique
}

function ConvertTo-Slug($Url) {
    $p = ([uri]$Url).AbsolutePath.Trim('/')
    if (-not $p) { $p = 'startseite' }
    $s = $p -replace '\.(html?|php|aspx)$', ''
    $s = $s -replace '[^a-zA-Z0-9\-_/]', '-'
    $s = $s -replace '/', '_'
    $s = $s -replace '-{2,}', '-'
    if ($s.Length -gt 70) { $s = $s.Substring(0, 70) }
    return $s.ToLower()
}

function Get-NavPath($Url) {
    $p = ([uri]$Url).AbsolutePath.Trim('/')
    if (-not $p) { return 'Startseite' }
    ($p -split '/' | ForEach-Object {
        ($_ -replace '\.(html?|php|aspx)$', '') -replace '-', ' '
    }) -join ' > '
}

function Invoke-Defuddle($Url) {
    $npx = Get-Command npx.cmd -ErrorAction SilentlyContinue
    if (-not $npx) { $npx = Get-Command npx -ErrorAction SilentlyContinue }
    if (-not $npx) { throw 'npx nicht gefunden. Node.js installieren: winget install OpenJS.NodeJS.LTS' }
    $out = & $npx.Source --yes defuddle parse $Url --md 2>$null
    return ($out -join "`n")
}

function Invoke-Obscura($Url) {
    $ob = Get-Command obscura.exe -ErrorAction SilentlyContinue
    if (-not $ob) { $ob = Get-Command obscura -ErrorAction SilentlyContinue }
    if (-not $ob) { throw 'obscura nicht gefunden. Binary von github.com/h4ckf0r0day/obscura/releases in den PATH legen.' }
    $out = & $ob.Source fetch $Url --dump markdown --quiet 2>$null
    return ($out -join "`n")
}

# ---------- Ablauf ----------

$Site = $Site.TrimEnd('/')
$pagesDir = Join-Path $Out 'pages'
New-Item -ItemType Directory -Force -Path $pagesDir | Out-Null
$urlFile = Join-Path $Out 'urls.txt'

if ($UseUrlFile -and (Test-Path $urlFile)) {
    Write-Host "Verwende vorhandene $urlFile"
    $urls = Get-Content $urlFile | Where-Object { $_ -and -not $_.StartsWith('#') }
} else {
    Write-Host "Suche Sitemap fuer $Site ..."
    $all = Get-SitemapUrls $Site
    Write-Host ("  gefunden: {0} URLs" -f $all.Count)

    $urls = $all
    if ($Include) { $urls = $urls | Where-Object { $_ -match $Include } }
    if ($Exclude) { $urls = $urls | Where-Object { $_ -notmatch $Exclude } }
    $urls = $urls | Select-Object -Unique | Select-Object -First $Limit

    $header = @(
        "# URL-Auswahl fuer $Site",
        "# Zeilen mit # werden ignoriert. Streiche oder ergaenze frei,",
        "# dann erneut starten mit -UseUrlFile",
        ''
    )
    Write-Utf8 $urlFile (($header + $urls) -join "`r`n")
    Write-Host ("  nach Filter: {0} URLs -> {1}" -f $urls.Count, $urlFile)
}

if ($ListOnly) {
    Write-Host "`nFertig (ListOnly). Liste pruefen, dann mit -UseUrlFile crawlen."
    return
}

$rows = New-Object System.Collections.Generic.List[psobject]
$i = 0
foreach ($url in $urls) {
    $i++
    $slug = ConvertTo-Slug $url
    $file = Join-Path $pagesDir "$slug.md"
    Write-Host ("[{0}/{1}] {2}" -f $i, $urls.Count, $url)

    try {
        $md = if ($Engine -eq 'obscura') { Invoke-Obscura $url } else { Invoke-Defuddle $url }
    } catch {
        Write-Warning "  Fehler: $($_.Exception.Message)"
        continue
    }

    $md = ($md -replace "`r`n", "`n").Trim()
    if ($md.Length -lt 200) {
        Write-Warning "  zu wenig Inhalt ($($md.Length) Zeichen), uebersprungen. Ggf. -Engine obscura versuchen."
        continue
    }

    $title = if ($md -match '(?m)^#\s+(.+)$') { $Matches[1].Trim() } else { $slug }
    $words = ($md -split '\s+').Count

    $fm = @(
        '---',
        "url: $url",
        "title: `"$($title -replace '"', "'")`"",
        "nav_path: `"$(Get-NavPath $url)`"",
        "crawled: $(Get-Date -Format 'yyyy-MM-dd')",
        "engine: $Engine",
        "words: $words",
        'relevanz: ',
        'notiz: ',
        '---',
        ''
    ) -join "`n"

    Write-Utf8 $file ($fm + $md + "`n")
    $rows.Add([pscustomobject]@{ Slug = $slug; Title = $title; Url = $url; Words = $words })
    Start-Sleep -Milliseconds $DelayMs
}

# ---------- Steuerdateien ----------

$idx = New-Object System.Collections.Generic.List[string]
$idx.Add("## Quellen $Site")
$idx.Add('')
$idx.Add("Gecrawlt am $(Get-Date -Format 'yyyy-MM-dd'), $($rows.Count) Seiten, Engine $Engine.")
$idx.Add('Spalte Einordnung bitte ausfuellen: was faellt dir auf, was fehlt, was soll weg.')
$idx.Add('')
$idx.Add('| Seite | Woerter | Datei | Einordnung |')
$idx.Add('|---|---|---|---|')
foreach ($r in $rows) {
    $idx.Add("| $($r.Title) | $($r.Words) | ``pages/$($r.Slug).md`` |  |")
}
Write-Utf8 (Join-Path $Out '01_quellen.md') (($idx -join "`r`n") + "`r`n")

$briefingPath = Join-Path $Out '00_briefing.md'
if (-not (Test-Path $briefingPath)) {
    $briefing = @'
## Briefing

### Kunde
Name:
Website:
Ansprechpartner:

### Ziel des Projekts

### Grobkonzept
(hier dein Entwurf, ruhig stichpunktartig)

### Bekannte Luecken
(was du noch nicht weisst und aus der Seite gefuellt werden soll)

### Tonalitaet und Rahmen
(Sprache, Zielgruppe, No-Gos, Budget, Timing)
'@
    Write-Utf8 $briefingPath $briefing
}

Write-Host "`nFertig: $($rows.Count) Seiten in $pagesDir"
Write-Host "Naechster Schritt: 01_quellen.md ausfuellen, dann Claude Code im Ordner starten."
