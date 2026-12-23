# [À RÉPONDRE] Q-ia-entree-obstacle : que fait l'IA quand le point de sa porte tombe sur un obstacle (rochers) ?

Contexte (FARAMIR-0130, essai `ai_entrance`, IA Normale, palier 1, Plain Small) : `HOLAIBrain::ThinkEntranceBuild` ordonne bien son goulot (journal : `build entrance at (13450.0, 200.0) by #15: 8 piece(s) of 25`), mais le point de la porte tombe sur trois rochers du décor : la porte et 16 pièces de mur voisines sont refusées (`AI order of slot 1: PalisadeGate not placed at (13450, 200): off the navmesh`, `Palisade not placed at (13450, -50)` ... `(13450, 950)`), seules les 8 pièces des deux bouts sont ordonnées, donc une enceinte SANS PORTE et trouée sur 20 m ; ensuite `HasEntrance` voit ces pièces, rend vrai, et l'IA ne réessaie jamais.

Options (pour le joueur : où et si l'IA ferme son entrée sur une carte avec des rochers ou des arbres) :
- A. Ne rien poser si la porte est refusée, et réessayer à la prochaine réflexion avec un point décalé le long du mur (par pas de `hol.AI.EntranceSegmentLength`, alternance +/-), jusqu'à une porte placable ; l'IA finit par fermer son entrée à côté des rochers, la porte n'est plus en face exacte du centre ennemi.
- B. Ne rien poser si la porte est refusée et ne plus réessayer (pas d'enceinte sur cette carte ni sur ce côté) : aucun mur orphelin, aucune porte ; simple, l'IA reste ouverte.
- C. Comme aujourd'hui (poser ce qui passe, sans porte) : mur orphelin visible, entrée ouverte de 20 m.
- Autre : à préciser.

Recommandation : A (l'enceinte sert à canaliser l'ennemi, une porte décalée de 12 m reste un goulot ; B donne une IA sans protection sur les cartes à rochers).

Valeur par défaut codée : C (comportement actuel, aucun code changé) ; A et B se coderont derrière `hol.AI.EntranceBlocked` (0 = C, 1 = A, 2 = B) quand l'utilisateur répond.
Reponse (utilisateur, 2026-12-23, REPONSES-1026, réponse globale « tout comme recommandé sauf 7, je recommande de commencer le travail de faire une icone pour chaque et d'avoir le nom et les explications dans le hover de la case et le 12 qui est B ») : A (recommandé). Porte refusée : ne rien poser, réessayer à la réflexion suivante avec un point décalé le long du mur (pas de `hol.AI.EntranceSegmentLength`, alternance +/-). PAS le défaut C : non codé, à coder derrière `hol.AI.EntranceBlocked` (0 = C, 1 = A défaut, 2 = B). Décision D1106 (Docs/GDD/Systemes/14_VictoireModesEtMomentum/ReglesIA.md) ; tâche ReglesIA.md prio:253 wt:libre (porte refusée), prio:253 wt:Faramir mise à jour (REPONSES-1026).
