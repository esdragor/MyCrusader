# [RÉPONDU] Q-defi-chevalier-texte-d923 : corriger dans les docs la case et la touche du Défi du Chevalier (texte seulement)

Contexte : D997 (2026-12-01, `Q-ecarts-docs-1201` question 7, option A) a mis le Défi sur la touche W et laissé Q à l'attaque-déplacement ; le code le fait (`HOLCommandGridRules::GetKnightChallengeCell()` = 8, W ; `Script\Player\HOLCommandGridRules.as:57`) et le scénario `knight_defi_redirect` (FARAMIR-1016) lance bien le Défi par la touche W (case W « Défi » vue à l'écran). Mais D923 est encore cité avec l'ancienne case : `Docs\GDD\Factions\OrdreDeLAube\ChevalierEtMoine.md:36` dit « case 4 de la grille (touche T) » et `Docs\GDD\Historique\22_RepriseDeLaReview.md:874` dit « case 4 touche Q ». Aucune décision à prendre sur le jeu : seul le texte est faux.

Options :
- A (recommandée) : ajouter à D923 (ChevalierEtMoine.md:36) et à la ligne 874 de l'historique « (case 8, touche W depuis D997) », sans réécrire D923.
- B : réécrire D923 avec case 8 / touche W comme texte principal.
- C : ne rien changer (D997 prime déjà ; le risque est qu'un agent relise « touche T » ou « Q » et « corrige » le code).
- Autre : ...

Recommandation : A (une phrase, l'historique reste lisible, D997 est déjà la source).
Valeur par défaut codée : le code et le scénario utilisent W (case 8) ; rien à changer côté jeu, quelle que soit la réponse.

Reponse: A : « (case 8, touche W depuis D997) » ajouté à D923 et à la ligne 874 de l'historique, D923 non réécrit (utilisateur, 2026-12-09 ~11:1x ; trouvée en Docs/GDD/Factions/OrdreDeLAube/ChevalierEtMoine.md:99, commit 16c8147e, ajoutée le 2026-12-10)
