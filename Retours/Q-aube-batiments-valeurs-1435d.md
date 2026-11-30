# [RÉPONDU 2026-11-30] Aube : valeurs de la Chapelle de campagne et du Bastion de l'Aube (ELROND-1435d, 2026-11-29)

Contexte : aucun des 4 bâtiments / technologies de spécialisation de l'Aube sans règle (Bastion, Chapelle de campagne, Autel du Jugement, Crypte des saints) ne se code en Angelscript seul : la chaîne d'appel de chacun finit dans un .cpp (voir le rapport `Docs\Rapports\ELROND-1435d.md`). Le lot C++ est prêt à écrire pour la Chapelle (D690 tranche rayon 30 m, +15 %, sans cumul) ; seules les valeurs de la ligne de bâtiment et du Bastion manquent. L'agent n'invente aucun nombre.

## Q1. Ligne `FieldChapel` de `BuildingTypes.csv` (Chapelle de campagne, D690)

Fixé par D690 : plusieurs exemplaires, pas près d'un centre ennemi (D22, déjà appliqué à tout bâtiment), fragile, bonus de ferme 30 m / +15 % sans cumul avec le Sanctuaire, point de ralliement, forme des Moines Lumineux.

- **A (défaut, recommandé)** : copie de la ligne `Sanctuary` en plus petit et plus fragile : empreinte 2 x 2 cases (800 x 800), 600 PV, coût 150 bois, 20 s, `Produces` = Monk, BuildGridSlot 11, Age 0, Faction Dawn, `Technological` remplacé par `Military`. Réglage : une ligne de CSV.
- B : même chose avec le coût du Sanctuaire (250 bois), 900 PV (moins fragile).
- C : Autre (à préciser).

Conséquence en jeu : la Chapelle de campagne devient constructible (après le choix de la voie, palier 1) ; A la rend peu chère et facile à raser, donc à poser en avant-poste.

## Q2. Valeurs du Bastion de l'Aube (technologie, palier 1, GDD 13.2 l.1136)

GDD : « murs et tours plus solides ; les tours bénies soignent lentement les alliés proches », aucun nombre. D686 le dit grisé « Bientôt » tant que le dossier des fortifications n'est pas fait.

- **A (défaut, recommandé)** : valeurs à 0 dans une table de données (effet coupé, comportement actuel inchangé), le bouton reste « Bientôt » : rien ne change tant que tu n'as pas tranché.
- B : proposition de départ en cvar : +25 % de PV des murs et tours de l'Aube, tours bénies : 2 PV par seconde dans 15 m.
- C : Autre (à préciser).

Recommandation globale : A pour Q1 (ou B si tu veux la Chapelle moins fragile), A pour Q2.
Valeur par défaut codée : aucune (aucun code livré : lot C++ non écrit, voir le rapport).

Reponse: Q1 A (600 PV, 150 bois, 20 s, 2 x 2) ; Q2 B (Bastion : +25 % de PV aux murs et tours de l'Aube, tours bénies 2 PV par seconde dans 15 m, en cvar) (2026-11-30 ; D944).
