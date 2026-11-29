# final_reply_trim.ps1 (AXE 1 du budget de la principale, ELROND-0932c) : la reponse finale d'un agent tient en 3 lignes.
# Rend les 3 premieres lignes non vides du texte (chacune coupee a 240 caracteres) ; si le texte etait plus long, la derniere
# ligne rendue se termine par ` [... voir <ReportDir>\<AGENT>.md]` et le code de sortie est 1 (0 si rien n'a ete coupe).
# Usage : powershell -ExecutionPolicy Bypass -File <ce fichier> -Agent <AGENT> -Text "<reponse>" [-ReportDir <dossier>]
param(
  [Parameter(Mandatory = $true)][string]$Agent,
  [Parameter(Mandatory = $true)][string]$Text,
  [string]$ReportDir = 'C:\Users\baudo\Documents\MyCrusader\Docs\Rapports'
)
# BOUCHON (rouge) : rend le texte tel quel.
Write-Output $Text
exit 0
