# [À RÉPONDRE] Régénérer les 40 cartes pour les rochers à facettes (D802, D820) : quand et comment ?

Contexte : `ROCK_STYLE = "C"` (6 rochers à facettes sur 8, D820) n'agit qu'à la génération ; les 40 `.umap` de `Content\Maps` (379 Mo, dernière régénération complète le 2026-11-06) n'ont donc toujours que des rochers ronds. Six agents Sauron (1308, 1410, 1432, 1445, 1235...) n'ont pas pu régénérer : éditeur d'une autre session, build C++ d'une autre session, ou binaire du worktree plus ancien que ses sources.

Régénérer = supprimer puis refaire les 40 cartes (`Tools\make_maps.ps1 -Map <nom>` par carte), éditeur seul, sans build, puis commiter ~379 Mo de binaires (le dépôt grossit d'autant à chaque régénération).

- **A** : une régénération complète en fin de séance, par la session principale, éditeur seul, après le dernier build ; un seul commit « Maps: regenerate all (rocks D802) » (recommandé : un seul poids de binaire, pas de course avec les agents).
- **B** : seulement les cartes jouées le plus (Plaine, Forêt, Steppe, 3 tailles) maintenant, le reste plus tard ; plus léger, cartes mélangées entre-temps.
- **C** : ne pas régénérer ; les rochers à facettes n'existent que dans les essais (`rocks_compare`), D802 est clos sur le papier.
- **Autre**.

Conséquence en jeu : A et B donnent des rochers à facettes sur les cartes du lobby ; C laisse les rochers ronds.

Recommandation : A.

Valeur par défaut codée : `ROCK_STYLE = "C"` est déjà dans `common.py` ; sans réponse, aucune carte n'est régénérée (comportement actuel).
Reponse (utilisateur, 2026-12-22, par l'interface de choix, REPONSES-2212) : « A : tout en fin de séance (Recommandé) ». Une régénération complète des 40 cartes en fin de séance, par la session principale, éditeur seul, après le dernier build ; un seul commit « Maps: regenerate all (rocks D802) ». Rien n'est régénéré par cette réponse. Décision D1094 (Docs/Sujets/VisuelEtAnimations.md) ; tâche VisuelEtAnimations.md prio:260 réécrite (session principale, fin de séance) (REPONSES-2212).
