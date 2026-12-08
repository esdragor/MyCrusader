# GALADRIEL-1108 (E-necro_curse BUG, worktree Galadriel, legions-int-2206)

APPELS_DECLARES: ~33 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 11:09 / 11:25
PREMIER_BUILD: sans C++   BUILD: sans C++   LAUNCHCHECK_DEBUT: sans C++ (Get-StaleBinaryProblem vide avant le merge main ; diff Source main/worktree vide)
TEST_ROUGE: b0d5ad89 (Test_CurseMarksAreRedrawnEveryStepForTheWholeZoneDuration) + assertit l'effet : oui pour le calendrier de redessin des marques (le dessin lui-meme n'est pas observable en test, VU sur PNG)   TEST_ROUGE_SEPARE: oui (rouge vu 11:18, tests 2733/2734)
COMMITS: 2 (b0d5ad89 rouge, 4a0eae64 correctif), dernier a 11:23, merge_main_fait: oui (6c0a24fd)
TESTS: quick_check -Parts tests 2733/2734 (rouge) puis 2734/2734 (vert, 11:23) ; TESTS_TAUTOLOGIQUES: 0 ; TESTS_SCRIPT_AJOUTES: 1 (Test_CurseMarksAreRedrawnEveryStepForTheWholeZoneDuration) ; BUILDS_DEMANDES: 0 ; TYPES_A_EXPOSER: aucun
ESSAIS: legions_necro_curse rejoue -Hidden sur main fusionne : preflight non relance, PNG before/cast/walk1/walk2 ouverts (cast, walk1, walk2 vus) = LOGIQUE + VU A L'ECRAN (anneau 8 m, marque qui suit le Lancier, plus de marque hors zone) ; commande : powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel\Tools\Scenarios\play.ps1 legions_necro_curse -Root C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel (E-necro_curse.md non modifie : GESTE reel par le scenario d'origine, branches: legions-int-2206)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- Le BUG « rien ne se passe » est deja resolu dans main : CAUSE = pas de bug de regle (GLORFINDEL-2230 846d960f : marche a 67 %, degats a 82 %) ; retour visuel (D1036) deja dans main (GLORFINDEL-1010 421fca14 / d77d9f5a). Chaine d'appel (3f) : touche X -> HOLRpcPlayer.as ServerCastUnitAbility -> CastNecroCurseNow -> HOLNecroCurse (script) + UHOLUnitSubsystem::CastNecroCurse (.cpp, effet deja fait) ; le dessin est un DrawDebugCircle script.
- Defaut trouve au rejeu sur main : la marque d'ennemi maudit restait fixe 8 s au point du lancer (le Lancier marchait, la marque non). Corrige en script : HOLNecroCurse::TickVisual / DrawMarksNow, redessin 0,25 s, FHOLCurseVisual tenu par HOLRpcPlayer::TickCurseVisuals. La marque disparait quand l'ennemi sort des 8 m (le ralentissement s'arrete aussi).
- C++ requis ? NON pour le solo / l'hote. OUI seulement si le client distant doit voir l'anneau et les marques (DrawDebugCircle = monde du serveur) : evenement replique, a grouper dans le lot reseau (signale, non compile).
- RESTE : branche legions-int-2206 prete, non fusionnee ; icone provisoire (double cercle) ; client distant ; essai a geste reel par l'utilisateur.
NON VERIFIE: client distant (multi), geste reel de la touche X sur la nouvelle branche (le scenario envoie bien la touche), preflight.ps1 non relance, merge main fait (Source identique donc DLL a jour).
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel
ANOMALIES_PROCESSUS: Premier Edit avant le 6e appel NON tenu (verification de l'etat de main d'abord, la tache etait deja faite) ; seule une tache traitee (restait 13 min a l'arret mais < 15 appels).
GIT_STATUS_PRINCIPALE: hors docs voulus inchange : oui (EtapeDefini.md genere, Retours/E-monk_luminous.md = autre agent)
