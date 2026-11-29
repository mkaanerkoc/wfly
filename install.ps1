# Install or update wfly (Windows). Needs Docker Desktop running.
#   irm https://raw.githubusercontent.com/mkaanerkoc/wfly/main/install.ps1 | iex
# Installs into %USERPROFILE%\wfly (override with $env:WFLY_DIR). Running it again updates wfly; your data volume stays.
& {
  $ProgressPreference = 'SilentlyContinue'   # Invoke-WebRequest is very slow with its progress bar on
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  $Repo = 'mkaanerkoc/wfly'
  $Base = "https://github.com/$Repo/releases/latest/download"
  $Dir = if ($env:WFLY_DIR) { $env:WFLY_DIR } else { Join-Path $HOME 'wfly' }
  $Arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'amd64' }
  $Img = "wfly-image-$Arch.tar.gz"
  $Pushed = $false
  try {
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
      throw "Docker isn't installed: get Docker Desktop from https://www.docker.com/products/docker-desktop/" }
    $null = docker info 2>&1
    if ($LASTEXITCODE -ne 0) { throw "Docker isn't running: start Docker Desktop, wait until it says it is running, then run this again" }
    $null = docker compose version 2>&1
    if ($LASTEXITCODE -ne 0) { throw "'docker compose' is missing: update Docker Desktop" }

    New-Item -ItemType Directory -Force -Path $Dir -ErrorAction Stop | Out-Null
    Push-Location $Dir; $Pushed = $true

    Write-Host "Downloading the wfly image for $Arch (about 40 MB)..."
    Invoke-WebRequest -UseBasicParsing "$Base/$Img" -OutFile $Img -ErrorAction Stop
    Invoke-WebRequest -UseBasicParsing "$Base/SHA256SUMS" -OutFile SHA256SUMS -ErrorAction Stop
    $Line = Select-String -Path SHA256SUMS -Pattern (' ' + [regex]::Escape($Img) + '$') | Select-Object -First 1
    $Want = if ($Line) { $Line.Line.Split(' ')[0] } else { '' }
    $Got = (Get-FileHash $Img -Algorithm SHA256).Hash.ToLower()
    if (-not $Want -or $Want -ne $Got) {
      Remove-Item $Img -Force -ErrorAction SilentlyContinue
      throw "checksum mismatch: the download is damaged, run the command again" }
    # keep a compose.yml you have edited (for example for phone access)
    if (-not (Test-Path compose.yml)) { Invoke-WebRequest -UseBasicParsing "$Base/compose.yml" -OutFile compose.yml -ErrorAction Stop }

    Write-Host "Loading it into Docker..."
    docker load -i $Img
    if ($LASTEXITCODE -ne 0) { throw "docker load failed (see above)" }
    Remove-Item $Img -Force -ErrorAction SilentlyContinue
    Write-Host "Starting wfly..."
    docker compose up -d
    if ($LASTEXITCODE -ne 0) { throw "docker compose up failed (see above)" }

    Write-Host "wfly is running: open http://localhost:8095" -ForegroundColor Green
    Write-Host "Files: $Dir   (stop: cd `"$Dir`"; docker compose stop)"
    Start-Process 'http://localhost:8095'
  } catch {
    Write-Host "wfly install: $($_.Exception.Message)" -ForegroundColor Red
  } finally {
    if ($Pushed) { Pop-Location }
  }
}
