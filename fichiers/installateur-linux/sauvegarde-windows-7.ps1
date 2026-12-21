<#
  Sauvegarde avant l'installation de Linux Mint (Windows 7)
  ---------------------------------------------------------------
  A COPIER (jamais a deplacer) vos fichiers personnels sur une cle USB
  ou un disque externe. Ne fermez pas la fenetre pendant l'operation.

  Lancement : double-cliquez sur sauvegarde-windows-7.cmd
               ou : powershell -ExecutionPolicy Bypass -File sauvegarde-windows-7.ps1
#>

$ErrorActionPreference = "Continue"
$root = $env:USERPROFILE

Write-Host ""
Write-Host " ============================================================" -ForegroundColor Cyan
Write-Host "   SAUVEGARDE - avant l'installation de Linux Mint" -ForegroundColor Cyan
Write-Host "   (l'installation effacera le disque dur)" -ForegroundColor Cyan
Write-Host " ============================================================" -ForegroundColor Cyan
Write-Host ""

# --------------------------------------------------------------- 1. destination
Write-Host " Ou faut-il sauvegarder ?" -ForegroundColor Yellow
$dests = Get-CimInstance Win32_LogicalDisk | Where-Object { $_.DriveType -eq 2 -and $_.FreeSpace -gt 0 }
if ($dests.Count -eq 0) {
    Write-Host "  Aucun disque externe detecte." -ForegroundColor Red
    Write-Host "  Branchez une cle USB ou un disque dur externe, puis relancez." -ForegroundColor Yellow
    Read-Host "  Entrer pour fermer"
    exit 1
}
$i = 1
foreach ($d in $dests) {
    $nom = $d.VolumeName
    if (-not $nom) { $nom = "(sans nom)" }
    $go = [math]::Round($d.FreeSpace / 1MB)
    Write-Host ("   [{0}] {1}  -  {2} Mo libres  -  {3}" -f $i, $d.DeviceID, $go, $nom)
    $i++
}
Write-Host ""
$choix = Read-Host "  Numero du disque de destination (1-$($dests.Count))"
if ($choix -eq "" -or -not [int]::TryParse($choix, [ref]$null) -or [int]$choix -lt 1 -or [int]$choix -gt $dests.Count) {
    Write-Host "  Sauvegarde annulee. Rien n'a ete copie." -ForegroundColor Yellow
    Read-Host "  Entrer pour fermer"
    exit 0
}
$cible = $dests[[int]$choix - 1].DeviceID + "\"
$cible = $cible -replace "\\$", "\"
Write-Host ""
Write-Host "  Destination : $cible" -ForegroundColor Green
Write-Host ""

# --------------------------------------------------------------- 2. ce qu'on copie
$dossiers = @(
    @{ src = "$root\Desktop";         nom = "Bureau" },
    @{ src = "$root\Documents";       nom = "Documents" },
    @{ src = "$root\Downloads";       nom = "Telechargements" },
    @{ src = "$root\Pictures";        nom = "Images" },
    @{ src = "$root\Music";           nom = "Musique" },
    @{ src = "$root\Videos";          nom = "Videos" },
    @{ src = "$root\Favorites";       nom = "Favoris-Internet" },
    @{ src = "$root\OneDrive\Documents"; nom = "OneDrive-Documents" },
    @{ src = "$env:APPDATA\Mozilla\Firefox\Profiles"; nom = "Firefox-Profil" },
    @{ src = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Bookmarks"; nom = "Chrome-Favoris" },
    @{ src = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Bookmarks"; nom = "Edge-Favoris" }
)

# --------------------------------------------------------------- 3. copie
Write-Host " Copie en cours... (ne fermez pas la fenetre)" -ForegroundColor Yellow
Write-Host ""
$rapport = New-Object System.Collections.Generic.List[string]
$totalFichiers = 0
$totalOctets = 0
$erreurs = 0

foreach ($d in $dossiers) {
    $src = $d.src
    if (-not (Test-Path -LiteralPath $src)) {
        Write-Host ("   - {0,-22} : absent, ignore" -f $d.nom) -ForegroundColor DarkGray
        continue
    }
    $dst = Join-Path $cible $d.nom
    Write-Host ("   - {0,-22} : copie..." -f $d.nom) -NoNewline
    try {
        if ((Get-Item -LiteralPath $src).PSIsContainer) {
            robocopy $src $dst /E /R:1 /W:1 /XJ /NFL /NDL /NP | Out-Null
        } else {
            New-Item -ItemType Directory -Force -Path (Split-Path $dst) | Out-Null
            Copy-Item -LiteralPath $src -Destination $dst -Force
        }
        $fichiers = @(Get-ChildItem -LiteralPath $dst -Recurse -File -ErrorAction SilentlyContinue)
        $octets = ($fichiers | Measure-Object -Property Length -Sum).Sum
        if (-not $octets) { $octets = 0 }
        $totalFichiers += $fichiers.Count
        $totalOctets += $octets
        Write-Host (" ok ({0} fichiers, {1} Mo)" -f $fichiers.Count, [math]::Round($octets / 1MB)) -ForegroundColor Green
        $rapport.Add(("{0} : {1} fichiers, {2} octets" -f $d.nom, $fichiers.Count, $octets))
    } catch {
        $erreurs++
        Write-Host (" ECHEC" -ForegroundColor Red) -NoNewline
        Write-Host (" - {0}" -f $_.Exception.Message) -ForegroundColor Red
        $rapport.Add(("{0} : ECHEC - {1}" -f $d.nom, $_.Exception.Message))
    }
}

# --------------------------------------------------------------- 4. rapport
Write-Host ""
Write-Host " ============================================================" -ForegroundColor Cyan
Write-Host "   VERIFICATION" -ForegroundColor Cyan
Write-Host " ============================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host ("   Total : {0} fichiers, {1} Mo" -f $totalFichiers, [math]::Round($totalOctets / 1MB))
if ($erreurs -gt 0) { Write-Host ("   {0} dossier(s) en echec" -f $erreurs) -ForegroundColor Red }

$dossierRapport = Join-Path $cible "SAUVEGARDE"
if (-not (Test-Path $dossierRapport)) { New-Item -ItemType Directory -Force -Path $dossierRapport | Out-Null }
$fichierRapport = Join-Path $dossierRapport "rapport-sauvegarde.txt"
@(
    "Sauvegarde effectuee le $(Get-Date -Format 'dd/MM/yyyy HH:mm')",
    "Source      : $root",
    "Destination : $cible",
    "",
    "Detail par dossier :"
) + $rapport + @(
    "",
    "TOTAL : $totalFichiers fichiers, $totalOctets octets",
    "Dossiers en echec : $erreurs"
) | Set-Content -LiteralPath $fichierRapport -Encoding UTF8

Write-Host ""
Write-Host "  Rapport complet : $fichierRapport" -ForegroundColor Green
Write-Host ""
Write-Host " ============================================================" -ForegroundColor Cyan
Write-Host "   SAUVEGARDE TERMINEE" -ForegroundColor Cyan
Write-Host " ============================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Verifiez le contenu sur la cle USB (ouvrez quelques fichiers)."
Write-Host "  Ne lancez l'installation de Linux qu'APRES cette verification."
Write-Host ""
Read-Host "  Entrer pour fermer"
