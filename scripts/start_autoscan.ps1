<#
  Démarre AutoScan en local : backend FastAPI (127.0.0.1:8000) + app web
  (http://localhost:8765), puis ouvre le navigateur.

  - Ne lance rien en double : si un port est déjà occupé, le service est
    considéré comme déjà démarré.
  - Construit l'app web si mobile/build/web n'existe pas (ou avec -Rebuild).
  - Pour tout arrêter : fermer les deux fenêtres « AutoScan - ... ».

  Usage : double-clic sur start_autoscan.bat (à la racine du projet),
          ou  powershell -ExecutionPolicy Bypass -File scripts\start_autoscan.ps1 [-Rebuild] [-NoBrowser]
#>
param(
    [switch]$Rebuild,   # reconstruit l'app web même si elle existe
    [switch]$NoBrowser  # n'ouvre pas le navigateur (tests)
)

$ErrorActionPreference = 'Stop'

# ── Réglages (un seul endroit) ────────────────────────────────────────────────
$Root        = Split-Path -Parent $PSScriptRoot
$BackendDir  = Join-Path $Root 'backend'
$MobileDir   = Join-Path $Root 'mobile'
$WebDir      = Join-Path $MobileDir 'build\web'
$Python      = Join-Path $BackendDir '.venv\Scripts\python.exe'
$ServeScript = Join-Path $PSScriptRoot 'serve_web.py'   # serveur sans cache navigateur
$Flutter     = Join-Path $env:USERPROFILE '.puro\envs\stable\flutter\bin\flutter.bat'
$BackendPort = 8000
$WebPort     = 8765
$AppUrl      = "http://localhost:$WebPort/"
$HealthUrl   = "http://127.0.0.1:$BackendPort/health"

function Write-Step([string]$Text) { Write-Host "  > $Text" -ForegroundColor Cyan }
function Write-Ok([string]$Text)   { Write-Host "  OK $Text" -ForegroundColor Green }
function Stop-WithError([string]$Text) {
    Write-Host "  ERREUR : $Text" -ForegroundColor Red
    Read-Host '  Appuie sur Entrée pour fermer'
    exit 1
}

function Test-PortInUse([int]$Port) {
    $conn = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
    return [bool]$conn
}

function Start-Window([string]$Title, [string]$WorkDir, [string]$Command) {
    # Nouvelle fenêtre PowerShell réduite, titrée, qui reste ouverte en cas d'erreur.
    $script = "`$Host.UI.RawUI.WindowTitle = '$Title'; `$env:PYTHONUTF8 = '1'; $Command"
    Start-Process powershell -WorkingDirectory $WorkDir -WindowStyle Minimized `
        -ArgumentList '-NoExit', '-NoProfile', '-Command', $script | Out-Null
}

Write-Host ''
Write-Host '  AUTOSCAN - démarrage local' -ForegroundColor White
Write-Host ''

if (-not (Test-Path $Python)) {
    Stop-WithError "environnement Python introuvable ($Python). Crée-le : cd backend ; py -3.12 -m venv .venv ; .venv\Scripts\pip install -r requirements.txt"
}

# ── 1. App web : construire si besoin ─────────────────────────────────────────
if ($Rebuild -or -not (Test-Path (Join-Path $WebDir 'index.html'))) {
    if (-not (Test-Path $Flutter)) { Stop-WithError "Flutter introuvable ($Flutter)." }
    Write-Step 'Construction de l''app web (1 à 2 minutes)...'
    Push-Location $MobileDir
    try {
        & $Flutter build web --release --no-wasm-dry-run --pwa-strategy=none
        if ($LASTEXITCODE -ne 0) { Stop-WithError 'la construction de l''app web a échoué.' }
    } finally { Pop-Location }
    Write-Ok 'App web construite'
}

# ── 2. Backend ────────────────────────────────────────────────────────────────
if (Test-PortInUse $BackendPort) {
    Write-Ok "Backend déjà démarré (port $BackendPort)"
} else {
    Write-Step "Démarrage du backend (port $BackendPort)..."
    Start-Window 'AutoScan - backend' $BackendDir `
        "& '$Python' -m uvicorn app.main:app --host 127.0.0.1 --port $BackendPort"
}

# ── 3. Serveur de l'app web ───────────────────────────────────────────────────
if (Test-PortInUse $WebPort) {
    Write-Ok "App web déjà servie (port $WebPort)"
} else {
    Write-Step "Démarrage de l'app web (port $WebPort)..."
    Start-Window 'AutoScan - app web' $WebDir `
        "& '$Python' '$ServeScript' '$WebDir' $WebPort"
}

# ── 4. Attendre le backend puis ouvrir le navigateur ─────────────────────────
Write-Step 'Attente du backend...'
$ready = $false
for ($i = 0; $i -lt 60; $i++) {
    try {
        Invoke-WebRequest -Uri $HealthUrl -UseBasicParsing -TimeoutSec 2 | Out-Null
        $ready = $true
        break
    } catch { Start-Sleep -Seconds 1 }
}
if ($ready) { Write-Ok 'Backend prêt' }
else { Write-Host '  ! Le backend ne répond pas encore : regarde la fenêtre « AutoScan - backend ».' -ForegroundColor Yellow }

if (-not $NoBrowser) {
    Start-Process $AppUrl
    Write-Ok "Navigateur ouvert sur $AppUrl"
} else {
    Write-Ok "App disponible sur $AppUrl"
}
Write-Host ''
Write-Host '  Pour arrêter : ferme les fenêtres « AutoScan - backend » et « AutoScan - app web ».'
Start-Sleep -Seconds 4
