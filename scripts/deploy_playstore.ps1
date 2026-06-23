# Deploiement ManKas Music sur Google Play Store
# Execute les verifications finales et construit l'APK/AAB de release

$projectRoot = Split-Path -Parent $PSScriptRoot | Split-Path -Parent
Set-Location -LiteralPath $projectRoot

Write-Host "=== Verification pre-deploiement Play Store ===" -ForegroundColor Cyan
Write-Host ""

# 1. Compte developpeur
Write-Host "[1/7] Compte developpeur Google Play" -ForegroundColor Yellow
Write-Host "     Creer un compte: https://play.google.com/console/signup"
Write-Host "     Frais unique: 25 USD"
Write-Host "     Necessite un compte Google standard"
Write-Host ""

# 2. Politique de confidentialite
Write-Host "[2/7] Politique de confidentialite" -ForegroundColor Yellow
Write-Host "     Fichier : docs/index.html"
Write-Host "     Script  : scripts/deploy_privacy.ps1"
Write-Host "     Heberger sur GitHub Pages et mettre l'URL dans la console Play Store"
Write-Host ""

# 3. Verifications
Write-Host "[3/7] Verification technique" -ForegroundColor Yellow
Write-Host "     flutter analyze"
$result = & flutter analyze 2>&1 | Select-String -Pattern "No issues found"
if ($result) {
    Write-Host "     OK - Aucun probleme" -ForegroundColor Green
} else {
    Write-Host "     ATTENTION - Corrigez les problemes avant publication" -ForegroundColor Red
}
Write-Host ""

Write-Host "[4/7] Tests" -ForegroundColor Yellow
Write-Host "     flutter test"
Write-Host ""

# 4. Build
Write-Host "[5/7] Generation de l'APK/AAB" -ForegroundColor Yellow
Write-Host "     Commande:"
Write-Host "       flutter build appbundle --release  (AAB recommande)"
Write-Host "       flutter build apk --release        (APK direct)"
Write-Host ""

# 5. Listing Play Store
Write-Host "[6/7] Preparation du listing" -ForegroundColor Yellow
Write-Host "     - Titre: ManKas Music"
Write-Host "     - Description courte: Lecteur musical local, rapide et personnalisable"
Write-Host "     - Description complete: ManKas Music est un lecteur musical local concu pour..."
Write-Host "     - Categorie: Musique et audio"
Write-Host "     - Tranche d'age: 3+ ( PEGI 3 )"
Write-Host "     - Prix: Gratuit"
Write-Host ""

# 6. Assets requis
Write-Host "[7/7] Assets requis pour le listing" -ForegroundColor Yellow
$assets = @(
    @{Name="Icone haute resolution"; Path="android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png"},
    @{Name="Feature Graphic (1024x500)"; Path="assets/feature_graphic.png"},
    @{Name="Capture 1 (360x640)"; Path="assets/screenshot_01_bibliotheque.png"},
    @{Name="Capture 2 (360x640)"; Path="assets/screenshot_02_player.png"},
    @{Name="Capture 3 (360x640)"; Path="assets/screenshot_03_equalizer.png"}
)
foreach ($asset in $assets) {
    $exists = Test-Path -LiteralPath $asset.Path
    $status = if ($exists) { "OK" } else { "MANQUANT" }
    $color = if ($exists) { "Green" } else { "Red" }
    Write-Host "     [$status] $($asset.Name)" -ForegroundColor $color
}
Write-Host ""

Write-Host "=== Resume des actions a faire dans la console Play Store ===" -ForegroundColor Cyan
Write-Host "  1. Creer le compte developpeur (25$)"
Write-Host "  2. Heberger la politique de confidentialite"
Write-Host "  3. Creer la fiche de l'application"
Write-Host "  4. Uploader l'AAB genere"
Write-Host "  5. Remplir le questionnaire de classification"
Write-Host "  6. Signer electroniquement"
Write-Host "  7. Publier"
Write-Host ""
Write-Host "Commande pour build final:"
Write-Host "  flutter build appbundle --release --dart-define=JAMENDO_CLIENT_ID=fd8d6365"
