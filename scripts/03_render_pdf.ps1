param(
  [Parameter(Mandatory = $true)]
  [string]$InputMd,

  [Parameter(Mandatory = $true)]
  [string]$OutputPdf,

  [string]$Title = "CDS6224 Assignment 1"
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$cssPath = Join-Path $scriptDir "report_style.css"

$resolvedMd = (Resolve-Path $InputMd).Path
$outFull = [System.IO.Path]::GetFullPath($OutputPdf)
$outDir = Split-Path -Parent $outFull
if (-not (Test-Path $outDir)) {
  New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}

$mdDir = Split-Path -Parent $resolvedMd
$tmpHtml = Join-Path $mdDir ([System.IO.Path]::GetFileNameWithoutExtension($resolvedMd) + "_render_tmp.html")
$tmpProf = Join-Path $env:TEMP ("chrome_pdf_prof_" + [Guid]::NewGuid().ToString("N"))

try {
  $cssContent = Get-Content -Path $cssPath -Raw -Encoding UTF8
  $rCode = @"
md_txt <- paste(readLines('$($resolvedMd -replace '\\','/')', encoding = 'UTF-8', warn = FALSE), collapse = '\n')
body_html <- commonmark::markdown_html(md_txt, extensions = TRUE)
cat(body_html)
"@
  $bodyHtml = (& Rscript -e $rCode) -join "`n"
  if ($LASTEXITCODE -ne 0) {
    throw "Rscript commonmark conversion failed."
  }

  $fullHtml = @"
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8" />
<title>$Title</title>
<style>
$cssContent
</style>
</head>
<body>
$bodyHtml
</body>
</html>
"@
  Set-Content -Path $tmpHtml -Value $fullHtml -Encoding UTF8

  $chrome = "C:\Program Files\Google\Chrome\Application\chrome.exe"
  if (-not (Test-Path $chrome)) {
    $chrome = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
  }
  if (-not (Test-Path $chrome)) {
    throw "Neither Google Chrome nor Microsoft Edge found for headless PDF export."
  }

  $htmlUri = ([System.Uri]$tmpHtml).AbsoluteUri
  $proc = Start-Process -FilePath $chrome -ArgumentList @(
    "--headless",
    "--disable-gpu",
    "--no-first-run",
    "--no-pdf-header-footer",
    "--user-data-dir=`"$tmpProf`"",
    "--print-to-pdf=`"$outFull`"",
    $htmlUri
  ) -Wait -PassThru -NoNewWindow

  if ($proc.ExitCode -ne 0 -or -not (Test-Path $outFull)) {
    throw "Headless browser PDF export failed (ExitCode=$($proc.ExitCode))."
  }
  Write-Output "Rendered PDF: $outFull ($((Get-Item $outFull).Length) bytes)"
}
finally {
  Remove-Item -Force -ErrorAction SilentlyContinue $tmpHtml
  Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $tmpProf
}
