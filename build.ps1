# Builds zilloris.com into docs/ - the folder GitHub Pages serves.
#
#   apps.json         which apps appear, and what each card says
#   src/index.html    the page, with <!--APPS--> and friends filled in here
#   src/home.css      the home page: dark studio, each app on the shelf in its own colours
#   src/site.css      the studio look of the 404 page (shared with the Shelf and the covers)
#   content/<id>/     each app's About, Privacy and Terms (src/app-page.html + src/themes/)
#
# Icons come straight from each app's own repo, resized to 192px so the page
# stays light; the fonts from the apps' own res/font. Nothing is fetched from
# the internet, and nothing here costs money to host.
#
# docs/ is rebuilt from scratch every run: edit src/ and apps.json, never docs/.
#
# Usage: powershell -ExecutionPolicy Bypass -File build.ps1
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $here                 # C:\my\Claude
$docs = Join-Path $here 'docs'
$utf8 = New-Object System.Text.UTF8Encoding $false
function Write-Text($path, $text) { [System.IO.File]::WriteAllText($path, $text, $utf8) }
function Esc($s) { [System.Net.WebUtility]::HtmlEncode([string]$s) }

# ---- fresh output ---------------------------------------------------------
if (Test-Path $docs) { Remove-Item -Recurse -Force $docs }
foreach ($d in 'docs', 'docs\assets\fonts', 'docs\assets\icons') {
  New-Item -ItemType Directory -Force (Join-Path $here $d) | Out-Null
}

Copy-Item (Join-Path $here 'src\site.css')    $docs
Copy-Item (Join-Path $here 'src\home.css')    $docs
Copy-Item (Join-Path $here 'src\404.html')    $docs
Copy-Item (Join-Path $here 'src\favicon.svg') $docs
Copy-Item (Join-Path $here 'src\logo*.svg')    $docs
Copy-Item (Join-Path $here 'src\wall.svg')     $docs
Copy-Item (Join-Path $here 'src\app-base.css') (Join-Path $docs 'assets\app-base.css')
New-Item -ItemType Directory -Force (Join-Path $docs 'assets\themes') | Out-Null
Copy-Item (Join-Path $here 'src\themes\*.css') (Join-Path $docs 'assets\themes')

# GitHub Pages: the custom domain, and no Jekyll (it would hide .well-known/).
Write-Text (Join-Path $docs 'CNAME') "zilloris.com`n"
Write-Text (Join-Path $docs '.nojekyll') ''
Write-Text (Join-Path $docs 'robots.txt') "User-agent: *`nAllow: /`n"

# ---- fonts ------------------------------------------------------------------
# Each app's pages use that app's own fonts, copied from its repo.
$fonts = @{
  'one-page\app\src\main\res\font\bricolage_grotesque_800.ttf'    = 'bricolage-grotesque-800.ttf'
  'one-page\app\src\main\res\font\instrument_sans_400.ttf'        = 'instrument-sans-400.ttf'
  'one-page\app\src\main\res\font\instrument_sans_600.ttf'        = 'instrument-sans-600.ttf'
  'one-page\app\src\main\res\font\geist_mono_400.ttf'             = 'geist-mono-400.ttf'
  'note-taking\app\src\main\res\font\inter_regular.ttf'           = 'inter-400.ttf'
  'note-taking\app\src\main\res\font\inter_semibold.ttf'          = 'inter-600.ttf'
  'arkiv\app\src\main\res\font\rubik_regular.ttf'                 = 'rubik-400.ttf'
  'arkiv\app\src\main\res\font\rubik_semibold.ttf'                = 'rubik-600.ttf'
  'potino\app\src\main\res\font\gabarito_extrabold.ttf'          = 'gabarito-800.ttf'
  'pontil\app\src\main\res\font\newsreader_italic.ttf'            = 'newsreader-italic.ttf'
  'pontil\app\src\main\res\font\manrope.ttf'                      = 'manrope.ttf'
  'mother-tongue\app\src\main\assets\fonts\baloo2.ttf'            = 'baloo2.ttf'
  'mother-tongue\app\src\main\assets\fonts\mukta_regular.ttf'     = 'mukta-400.ttf'
  'mother-tongue\app\src\main\assets\fonts\mukta_bold.ttf'        = 'mukta-700.ttf'
  'kasrat\app\src\main\res\font\mona_sans.ttf'                    = 'mona-sans.ttf'
  'kasrat\app\src\main\res\font\hanken_grotesk.ttf'               = 'hanken-grotesk.ttf'
}
foreach ($f in $fonts.Keys) {
  Copy-Item (Join-Path $root $f) (Join-Path $docs "assets\fonts\$($fonts[$f])")
}
# Sabr's pages use two variable fonts (Cormorant Garamond Italic, Karla). On 16 Nov 2026 the app's own repo moved
# to one static file per weight (variable fonts break on Android 16), so those two are no longer there to copy:
# the site keeps its own copies in src/fonts, and Sabr's pages look as they always have.
Copy-Item (Join-Path $here 'src\fonts\*.ttf') (Join-Path $docs 'assets\fonts')
# The Open Font License lets these be shared freely, on condition its text
# travels with them. Add a font above and its copyright line goes in this file.
Copy-Item (Join-Path $here 'src\fonts-OFL.txt') (Join-Path $docs 'assets\fonts\OFL.txt')

# ---- icons ------------------------------------------------------------------
$ffmpeg = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Recurse -Filter ffmpeg.exe -ErrorAction SilentlyContinue |
          Select-Object -First 1 -ExpandProperty FullName
$data = Get-Content (Join-Path $here 'apps.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$warnings = @()
# Each icon's address carries a short fingerprint of the file (?v=...), so a
# new icon reaches every browser at once instead of after its saved copy
# expires (the plum One Page icon lingered after the opal one went up, 22 Dec 2026).
$iconV = @{}

# Only apps with a build on Google Play appear on the home page (owner's rule,
# 22 Sep 2026). Their documents are a separate question: Play asks for a live
# privacy policy address while an app is still private, so any app with
# pages=true gets its three pages built and reachable by link, listed or not.
$paged = @($data.apps | Where-Object { $_.pages })
$hidden = @($data.apps | Where-Object { -not $_.onPlay } | ForEach-Object { $_.name })
$data.apps = @($data.apps | Where-Object { $_.onPlay })
if ($hidden.Count) { $warnings += "Not on Play yet, so off the home page: $($hidden -join ', ')" }

foreach ($a in @($data.apps) + @($paged | Where-Object { -not $_.onPlay })) {
  if (-not $a.icon) { $warnings += "$($a.name): no icon file yet - shown as a letter"; continue }
  $src = Join-Path $root $a.icon
  if (-not (Test-Path $src)) { throw "Icon for $($a.name) not found: $src" }
  $dst = Join-Path $docs "assets\icons\$($a.id).png"
  if ($ffmpeg) { & $ffmpeg -y -loglevel error -i $src -vf 'scale=192:192:flags=lanczos' $dst }
  else         { Copy-Item $src $dst; $warnings += "ffmpeg not found - $($a.name)'s icon copied at full size" }
  $iconV[$a.id] = (Get-FileHash $dst -Algorithm SHA256).Hash.Substring(0, 8).ToLower()
}

# ---- QR codes and the shelf's cut-down fonts (tools/home-assets.py) -------
& python (Join-Path $here 'tools\home-assets.py') $docs (Join-Path $here 'apps.json')
if ($LASTEXITCODE) { throw 'tools/home-assets.py failed (needs Python with segno and fontTools)' }

# ---- the shelf: each app in its own colours and type ------------------------
$playUrl = { param($a) "https://play.google.com/store/apps/details?id=$($a.package)" }
$fontFaces = @{}
$shelf = foreach ($a in $data.apps) {
  $t = $a.tile
  $style = "--accent:$(Esc $a.accent)"
  if ($t) {
    $style += ";--g:$(Esc $t.ground);--i:$(Esc $t.ink);--on:$(Esc $t.onAccent);--f:'$(Esc $t.font)';--w:$($t.weight)"
    if ($t.italic) { $style += ';--fs:italic' }
    $fontFaces[$t.font] = $t
  }
  $icon = if ($a.icon) { "<img class=""icon"" src=""/assets/icons/$($a.id).png?v=$($iconV[$a.id])"" alt="""" width=""72"" height=""72"">" }
          else { "<span class=""icon mark"" aria-hidden=""true"">$(Esc $a.name.Substring(0,1))</span>" }
  $get = ''; $qr = ''
  if ($a.package) {
    $u = & $playUrl $a
    $get = "<a class=""get"" href=""$u"">$(Esc $a.statusText)<span class=""arrow"" aria-hidden=""true""> &#8594;</span></a>"
    $qr  = "<img class=""qr"" src=""/assets/qr/$($a.id).svg"" alt=""QR code: $(Esc $a.name) on Google Play"" width=""92"" height=""92"" loading=""lazy"">"
  }
  $more = if ($a.pages) { "<nav class=""more"" aria-label=""$(Esc $a.name)""><a href=""/$($a.id)/"">About</a><a href=""/$($a.id)/privacy/"">Privacy</a><a href=""/$($a.id)/terms/"">Terms</a></nav>" } else { '' }
@"
        <li class="tile" style="$style">
          $icon
          <h3 class="name">$(Esc $a.name)</h3>
          <p class="line">$(Esc $a.line)</p>
          <div class="install">$get$qr</div>
          $more
        </li>
"@
}
$faceFile = @{ 'Bricolage Grotesque' = 'bricolage-grotesque-800.ttf'; 'Instrument Sans' = 'instrument-sans-600.ttf';
               'Inter' = 'inter-600.ttf'; 'Cormorant Garamond' = 'cormorant-garamond-italic.ttf'; 'Rubik' = 'rubik-600.ttf' }
$faces = ($fontFaces.Keys | Sort-Object | ForEach-Object {
  $t = $fontFaces[$_]
  $style = if ($t.italic) { 'font-style:italic;' } else { '' }
  "@font-face{font-family:'$_';${style}font-weight:$($t.weight);font-display:swap;src:url(/assets/fonts/home-$($faceFile[$_])) format('truetype')}"
}) -join "`n"

# ---- the studio's link preview and home-screen icon, if they have been rendered ----
# Logo chosen 13 Dec 2026; made by src/final_dot.py and src/social.py in review/brand/zilloris/2026-12
$brand = Join-Path $root 'review\brand\zilloris'
$og    = Join-Path $brand 'accounts\pictures\link-preview.png'
$touch = Join-Path $brand '2026-12\final-dot\web\apple-touch-icon.png'
$ogTag = ''; $touchTag = ''
if (Test-Path $og) {
  Copy-Item $og (Join-Path $docs 'assets\og.png')
  $ogTag = '<meta property="og:image" content="https://zilloris.com/assets/og.png">' + "`n" +
           '<meta property="og:image:width" content="1200"><meta property="og:image:height" content="630">'
} else { $warnings += 'No studio og-image rendered: link previews will have no picture' }
if (Test-Path $touch) {
  Copy-Item $touch (Join-Path $docs 'apple-touch-icon.png')
  $touchTag = '<link rel="apple-touch-icon" href="/apple-touch-icon.png">'
}

$n = @($data.apps).Count
$page = [System.IO.File]::ReadAllText((Join-Path $here 'src\index.html'), $utf8)
$page = $page.Replace('<!--SHELF-->', ($shelf -join "`n")).Replace('/*FONT_FACES*/', $faces).
              Replace('<!--COUNT-->', "$n").
              Replace('<!--YEAR-->', (Get-Date).Year.ToString()).
              Replace('<!--OG_IMAGE-->', $ogTag).
              Replace('<!--TOUCH_ICON-->', $touchTag)
Write-Text (Join-Path $docs 'index.html') $page

# ---- each app's own pages: About, Privacy, Terms ---------------------------
# content/<id>/*.html is the source (the policies were imported word for word
# from Blogger; see tools/import-blogger.ps1). This only dresses it.
$dash = [char]0x2014
$tpl  = [System.IO.File]::ReadAllText((Join-Path $here 'src\app-page.html'), $utf8)
$docsList = @(
  @{ doc = 'about';   file = 'about.html';   path = '';         label = 'About' },
  @{ doc = 'privacy'; file = 'privacy.html'; path = 'privacy/'; label = 'Privacy' },
  @{ doc = 'terms';   file = 'terms.html';   path = 'terms/';   label = 'Terms' }
)
function PlainText([string]$s) { ([System.Net.WebUtility]::HtmlDecode(($s -replace '<[^>]+>', '')) -replace '\s+', ' ').Trim().ToLower() }
$pageCount = 0
foreach ($a in $paged) {
  # An app with accounts also has "Delete account" (Google Play asks for a web page that says how):
  # content/<id>/delete-account.html, only where it exists
  $appDocs = @($docsList)
  # legalOnly=true: privacy and terms only, no About page yet (Memi, 31 Dec 2026)
  if ($a.legalOnly) { $appDocs = @($docsList | Where-Object { $_.doc -ne 'about' }) }
  # An app may also publish its licences and credits (the list its Settings show): content/<id>/licences.html,
  # only where it exists
  if (Test-Path (Join-Path $here "content\$($a.id)\licences.html")) {
    $appDocs += @{ doc = 'licences'; file = 'licences.html'; path = 'licences/'; label = 'Licences' }
  }
  if (Test-Path (Join-Path $here "content\$($a.id)\delete-account.html")) {
    $appDocs += @{ doc = 'delete-account'; file = 'delete-account.html'; path = 'delete-account/'; label = 'Delete account' }
  }
  foreach ($d in $appDocs) {
    $src = Join-Path $here "content\$($a.id)\$($d.file)"
    if (-not (Test-Path $src)) { throw "Missing $src - every app with pages=true needs about, privacy and terms" }
    $raw   = [System.IO.File]::ReadAllText($src, $utf8)
    $title = if ($raw -match '<!-- title: (.*?) -->') { $Matches[1].Trim() } else { $a.name }
    $body  = ([regex]::Replace($raw, '(?s)<!--.*?-->', '')).Trim()

    if ($d.doc -eq 'about') {
      $h1 = $a.name
      $pageTitle = "$($a.name) $dash $($a.line.TrimEnd('.'))"
      $status = if ($a.package) {
        "  <p class=""status"">$(Esc $a.statusText) $([char]0x2014) <a href=""https://play.google.com/store/apps/details?id=$($a.package)"">get $(Esc $a.name)</a></p>"
      } else {
        "  <p class=""status"">$(Esc $a.statusText)</p>"
      }
    } else {
      # "One Page - Privacy Policy" -> heading "Privacy Policy"; the app name is in the header already
      $h1 = ($title -split '\s+[\u2014\u2013-]\s+', 2)[-1]
      $pageTitle = "$h1 $dash $($a.name)"
      $status = ''
      # Drop leading lines that only repeat the title ("Manuscript", "Privacy Policy",
      # "Manuscript, by Zilloris"): the page heading and header already say them.
      $repeat = @($title, "$($a.name) $([char]0x00B7) by Zilloris") + ($title -split '\s+[\u2014\u2013-]\s+') | ForEach-Object { PlainText $_ }
      while ($body -match '^\s*<(p|h2|h3)\b[^>]*>(.*?)</\1>\s*') {
        if ($repeat -contains (PlainText $Matches[2])) { $body = $body.Substring($Matches[0].Length) } else { break }
      }
    }

    $nav = ($appDocs | ForEach-Object {
      $cur = if ($_.doc -eq $d.doc) { ' aria-current="page"' } else { '' }
      "<a href=""/$($a.id)/$($_.path)""$cur>$($_.label)</a>"
    }) -join ''

    $html = $tpl.Replace('{{PAGE_TITLE}}', (Esc $pageTitle)).
                 Replace('{{DESCRIPTION}}', (Esc "$h1 for $($a.name), an Android app by Zilloris.")).
                 Replace('{{CANONICAL}}', "https://zilloris.com/$($a.id)/$($d.path)").
                 Replace('{{BRAND_ICON}}', $(if ($a.icon) {
                   "<img class=""brand-icon"" src=""/assets/icons/$($a.id).png?v=$($iconV[$a.id])"" alt="""" width=""48"" height=""48"">"
                 } else { '' })).
                 Replace('{{ICONV}}', $(if ($iconV[$a.id]) { $iconV[$a.id] } else { '0' })).Replace('{{ID}}', $a.id).Replace('{{DOC}}', $d.doc).
                 Replace('{{NAME}}', (Esc $a.name)).Replace('{{NAV}}', $nav).
                 Replace('{{H1}}', (Esc $h1)).Replace('{{STATUS}}', $status).
                 Replace('{{CONTENT}}', $body)
    # Without an About page the header's name leads to the privacy page, not to an address that does not exist
    if ($a.legalOnly) { $html = $html.Replace("class=""brand"" href=""/$($a.id)/""", "class=""brand"" href=""/$($a.id)/privacy/""") }
    $dir = Join-Path $docs "$($a.id)\$($d.path)"
    New-Item -ItemType Directory -Force $dir | Out-Null
    Write-Text (Join-Path $dir 'index.html') $html
    $pageCount++

  }
}


# ---- report -----------------------------------------------------------------
$kb = [math]::Round(((Get-ChildItem $docs -Recurse -File | Measure-Object Length -Sum).Sum) / 1KB)
"Built docs/: $n apps on the home page, $pageCount app pages, $kb KB in total."
$warnings | ForEach-Object { "  note: $_" }
