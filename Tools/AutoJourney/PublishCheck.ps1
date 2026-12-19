# PublishCheck.ps1 (CELEBORN-1801, prio:2) : a dot-sourcer (sync_worktrees.ps1, session_gate.ps1 -Phase Launch).
# Une publication (Tools\Package\publish.ps1, qui lance RunUAT BuildCookRun) en cours sur la copie principale n'etait vue ni par ETAPE0
# ni par sync_worktrees.ps1 : la principale l'a vue a la main le 2026-12-19. Cet outil la DETECTE, il n'arrete rien.
# Get-PublishInProgress [-FakeFile <fichier>] : une chaine par processus de publication (« PID n (nom) : publish.ps1|BuildCookRun »), vide si aucune.
# -FakeFile (test) : une ligne de commande par ligne du fichier, a la place des vrais processus ; fichier absent ou vide = aucune publication.

function Get-PublishInProgress([string]$FakeFile = '') {
    # STUB (rouge) : ne voit rien.
    return @()
}
