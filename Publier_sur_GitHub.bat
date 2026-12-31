@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ============================================================
echo   Publication du Calculateur cuisine et potions sur GitHub
echo ============================================================
echo.

set /p MSG="Description de la modification (Entree = message par defaut) : "
if "%MSG%"=="" set MSG=Mise a jour du calculateur

echo.
echo [1/4] Enregistrement des modifications sur la branche version-4...
git checkout version-4 || goto erreur
git add -A
git diff --cached --quiet && echo    (rien de nouveau a enregistrer) || git commit -m "%MSG%" || goto erreur

echo.
echo [2/4] Envoi de la branche version-4 sur GitHub...
git push origin refs/heads/version-4:refs/heads/version-4 || goto erreur

echo.
echo [3/4] Fusion dans main (la branche affichee en ligne) et envoi...
git checkout main || goto erreur
git pull --ff-only origin main
git merge --no-edit version-4 || goto erreur
git push origin refs/heads/main:refs/heads/main || goto erreur

echo.
echo [4/4] Retour sur la branche version-4...
git checkout version-4

echo.
echo ============================================================
echo   TERMINE ! La page se met a jour dans 30 a 60 secondes :
echo   https://kamema9907-avis.github.io/Calculateur_recettes_cuisine_et_potion/
echo   (Ctrl+F5 dans le navigateur si l'ancienne version reste affichee)
echo ============================================================
pause
exit /b 0

:erreur
echo.
echo *** Une etape a echoue : lis le message ci-dessus. ***
git checkout version-4 >nul 2>&1
pause
exit /b 1
