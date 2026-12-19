# ide_diag_session.ps1 : couper / remettre les diagnostics clang de l'IDE pendant une Auto Journey, SANS toucher aux settings globaux (FARAMIR-1813, prio:271).
# Ecrit seulement <Root>\.claude\settings.local.json (reglage local du projet, ignore par git) : enabledPlugins."clangd-shiva@shiva-lsp" = false ; le plugin Angelscript n'est pas touche.
# -Mode Off     : coupe le plugin clangd pour ce projet ; l'ancienne valeur (absente / true / false) est gardee dans <Root>\.claude\ide_diag_session.prev.
# -Mode Restore : remet l'ancienne valeur (absente = la cle disparait ; fichier cree par nous et devenu vide = supprime) et efface le .prev.
# Le reglage ne vaut qu'apres /reload-plugins (ou une session neuve) : verifier ensuite par ide_diag_state.ps1 -Expect Off (il lit ce reglage local ; STALE = un clangd.exe vit encore).
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\AutoJourney\ide_diag_session.ps1 -Mode Off [-Root C:\Users\baudo\Documents\MyCrusader]
# Sortie : une ligne IDE_DIAG_SESSION: ... ; code 0 fait, 2 mode ou dossier invalide. Test : ide_diag_session_test.ps1
param(
  [Parameter(Mandatory = $true)][ValidateSet('Off', 'Restore')][string]$Mode,
  [string]$Root = 'C:\Users\baudo\Documents\MyCrusader',
  [string]$Plugin = 'clangd-shiva@shiva-lsp'
)
# STUB (rouge) : ne fait rien.
Write-Output "IDE_DIAG_SESSION: stub mode=$Mode"
exit 0
