# Deploy la politique de confidentialité sur GitHub Pages
# Prérequis : gh CLI installée et authentifiée
#
# Usage :
#   1. Créez un repo GitHub : mankas-music-privacy
#   2. Exécutez ce script

$repoName = "mankas-music-privacy"
$docsDir = "E:\ManKas\ManKas Music\mankas_music\docs"

Write-Host "=== Deploiement de la politique de confidentialite ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "Option 1: Creer un repo dedie sur GitHub et deployer"
Write-Host "  1. https://github.com/new -> nom: $repoName (public)"
Write-Host "  2. cd $docsDir"
Write-Host "  3. git init && git add . && git commit -m 'Add privacy policy'"
Write-Host "  4. git remote add origin https://github.com/votre-user/$repoName.git"
Write-Host "  5. git push -u origin main"
Write-Host "  6. Settings -> Pages -> deploy from main branch"
Write-Host "  7. URL finale : https://votre-user.github.io/$repoName"
Write-Host ""
Write-Host "Option 2: Utiliser le repertoire docs/ du repo principal"
Write-Host "  1. Settings du repo mankas_music -> Pages -> Source: docs/ folder"
Write-Host "  2. URL finale : https://votre-user.github.io/mankas_music/privacy_policy.html"
Write-Host ""
Write-Host "Apres deploiement, mettez a jour AppConstants.privacyPolicyUrl"
