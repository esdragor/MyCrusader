# IA

[GDD](../../GDD.md) > IA

> **Source unique** du suivi de ce sujet hors GDD : avancement, tâches et journal s'écrivent ICI, dans la copie principale.

## Avancement

### Historique encore ouvert

- GLORFINDEL-0932d (2026-11-29 12:2x, gather-zig-0932, 1163aba + 1f3b1a2 instrumentation, 25114a7 revert du revert) : CAUSE VUE : retour chiffre vers le point Along 0 du depot, unite envoyee au point decale (311 chiffres, 2967 marches) ; reste : test rouge + correctif (point de retour commun) ; detail AIInProgress.md, Docs\Rapports\GLORFINDEL-0932d.md

### IA *(`AIInProgress.md`)*

- Reste : snipe et fermes reconstruites non vus en vraie partie ; repli de la vague punitive (AIQ-H = A, D670, rien à coder) ; IA5 (idée validée le 2026-11-04, après le prototype) : tournoi automatique IA contre IA pour régler les curseurs, parties IA contre joueur analysées, paliers Très facile / Très difficile après mesures

## Tâches

- [x] {prio:26 wt:libre} (IA, script si `StartSpecialization` est appelable depuis `Script\AI`, sinon C++ dans le lot ; D961, REPONSES-2-1130) coder le choix de voie de l'IA de l'Aube au palier 1 : Facile / Normal = B (Chapelle de campagne), Difficile = A (Bastion) seulement quand les effets du Bastion existeront, sinon aucune voie ; appel serveur `StartSpecialization` (palier du joueur + Forum fini) ; PROVISOIRE (utilisateur : « IA de l'Aube : en fait, ca reste du temporaire car je te rappelle que l'IA plus tard sera revu selon les milliards de simulations » ; vaut jusqu'à la révision de l'IA par les simulations ; 2e précision : « normalement on a deja discuté sur le fait, que quand le jeu sera quasi fini, on lancera enormement de parties et recupererons la data et c'est son raffinement, sa vitesse d'execution...etc qui definira le niveau » ; trace : `AIInProgress.md:63-69` IA4 / IA5 et GDD D422 / D329 ; PAS le modèle final des niveaux, qui viendra des données de ces parties ; « Selon le niveau » reste le choix provisoire) : coder SIMPLEMENT, réglage facile à remplacer, sans grosse architecture ni réglage fin ; QUAND le choix est codé (pas encore dans le jeu) ajouter dans `Placeholders.txt`, section « RÈGLES DE JEU À VALEURS PROVISOIRES » : « IA de l'Aube : voie du palier 1 selon le niveau (Facile / Normal B, Difficile aucune puis A) [à venir] » ; forme du réglage par niveau À CONCEVOIR (la cvar unique `hol.AI.DawnTier1Lane` ne suffit pas, ne rien inventer sans l'utilisateur) ; DÉPEND de `ai-chapel-1455@702ffa4` intégrée (règle `HOLAIChapel.as` inerte sinon) et, pour Difficile, de la ligne Bastion (C++, D944 Q2 = B, non faite) ; `Retours\Q-ai-chapelle-1455.md`. FAIT SAURON-2210 2026-12-01 (voies-cpp-1455 75044800, rouge 3b0c67fb VU 2628/2630, vert 2630/2630) : appelable SANS C++ (Script\AI -> HOLSpecialization::Start sur Seats.StateOf, pas l evenement C++ protege) ; HOLAISpecialization.as + HOLAIBrain::ThinkSpecialization ; Evolutive = aucune voie (D961 muet) ; PROVISOIRE ; a integrer, rejeu en jeu non fait.

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [AIInProgress.md](../../Docs/Archive/Journaux/AIInProgress.md).
- SAURON-2210 (2026-12-01 22:10-22:35, Sauron/voies-cpp-1455, sans C++) : T1 deja faite (HOLSpecEffects.as 41696f10, test rouge 37bd6e79 : les 15 cvars = D962 exactement, aucune valeur inventee ; DamageRule/BindDamageRule non touches, bloques). T2 : StartSpecialization appelable depuis Script\AI SANS C++ (chaine : HOLAIBrain::ThinkSpecialization -> HOLAISpecialization::Think -> HOLSpecialization::Start(UHOLSpecializationBoardScript::StateOf), l evenement C++ StartSpecialization protege n est PAS appele) ; test rouge 3b0c67fb VU 22:14 (2628/2630), correctif 75044800 vert 22:30 (2630/2630, after_commit). PROVISOIRE (D961). Reste : rejeu en jeu, integration.
