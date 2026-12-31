@echo off
chcp 65001 >nul
REM Le script se copie dans le dossier temporaire et s'execute de la :
REM changer de branche peut remplacer ou effacer ce fichier pendant qu'il tourne.
if not "%~1"=="run" (
  copy /y "%~f0" "%TEMP%\publier_calculateur.bat" >nul
  call "%TEMP%\publier_calculateur.bat" run "%~dp0"
  exit /b
)
cd /d "%~2"
echo ============================================================
echo   Publication du Calculateur cuisine et potions sur GitHub
echo ============================================================
echo.

echo [1/4] Retour sur la branche version-4...
for /f %%b in ('git branch --show-current') do set BR=%%b
if not "%BR%"=="version-4" (
  git diff --ignore-cr-at-eol --quiet || goto sale
  git checkout -f version-4 || goto erreur
)
copy /y "%TEMP%\publier_calculateur.bat" "Publier_sur_GitHub.bat" >nul

echo.
set /p MSG="Description de la modification (Entree = message par defaut) : "
if "%MSG%"=="" set MSG=Mise a jour du calculateur

echo.
echo [2/4] Enregistrement des modifications...
git add -A
git diff --cached --quiet && echo    (rien de nouveau a enregistrer) || git commit -m "%MSG%" || goto erreur

echo.
echo [3/4] Envoi de version-4 sur GitHub...
git push origin refs/heads/version-4:refs/heads/version-4 || goto erreur

echo.
echo [4/4] Publication : main recoit version-4 (sans changer de branche)...
git fetch origin
git merge-base --is-ancestor origin/main version-4 || goto diverge
git push origin refs/heads/version-4:refs/heads/main || goto erreur
git branch -f main version-4

echo.
echo ============================================================
echo   TERMINE ! La page se met a jour dans 30 a 60 secondes :
echo   https://kamema9907-avis.github.io/Calculateur_recettes_cuisine_et_potion/
echo   (Ctrl+F5 dans le navigateur si l'ancienne version reste affichee)
echo ============================================================
pause
exit /b 0

:sale
echo.
echo *** Des fichiers ont ete modifies sur la branche %BR% : rien n'a ete touche. ***
git status --short
pause
exit /b 1

:diverge
echo.
echo *** main contient des changements absents de version-4 : publication annulee. ***
pause
exit /b 1

:erreur
echo.
echo *** Une etape a echoue : lis le message ci-dessus. ***
pause
exit /b 1
