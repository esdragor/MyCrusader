# PUBLISH-1345 : version 0.4.6 publiee (PASS)

APPELS_DECLARES: ~38 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 13:29:55 / 14:01
PREMIER_BUILD: sans C++   BUILD: sans objet (package.ps1 PASS, UAT lance par publish.ps1 apres attente d'un UBT occupe par une autre session, 13:32-13:43)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: sans objet (publication, aucun code) + assertit l'effet : non   TEST_ROUGE_SEPARE: non (aucun correctif)
COMMITS: 0 (aucun push, aucun commit : les notes sont dans Docs\Rapports, non suivi), merge_main_fait: non (sans objet)
TESTS: aucun lance ; precompile_scripts PASS (2 cibles) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
PROCESSUS_DETACHES: aucun lance par l'agent

## Resultat
- publish.ps1 : PASS, version 0.4.6 (release.json passe a 0.4.7), latest.txt = 0.4.6, versions gardees 0.4.3 a 0.4.6, serveur Saved\Manager\Servers\0.4.6. HOLPublish : 648 fichiers, 389 Mo compresses, 276 correctifs.
- Notes : C:\Users\baudo\Documents\MyCrusader\Docs\Rapports\NOTES-PUBLISH-1345.txt (fr), NOTES-PUBLISH-1345.en.txt, NOTES-PUBLISH-1345.ja.txt (meme dossier). Noms repris de Game.po en / ja.

## Retouches des notes FR (depuis NOTES-FR-1325.txt)
- BROUILLON retire de l'en-tete (la ligne d'en-tete reste, sans le mot).
- Mur de pierre : la tache prio:1 "pierre a 0 degat des tirs" n'est PAS dans main (50a95a432 / bc9368d5b sont sur integ-191 et pierre-tirs-1255) : demi-ligne retiree, reste "Murs : le bois resiste mieux a la melee."
- Rempart beni : la ligne entiere retiree (elle ne parlait que de l'anneau dore).
- Forum : "garnison de 10 places" gardee, sans les fleches.
- Aucune autre retouche.

## Reste
- L'archive Saved\Packages\0.4.6 (environ 2 Go) est gardee (la retirer a la main).
- Le package est fait depuis l'arbre de travail de la copie principale (main + modifs docs non commitees ; aucun code non commite signale dans git status).
- Journal / Avancement du sujet non mis a jour par cet agent (limite d'appels).
