# [RÉPONDU 2026-12-24] Les morts hors combat comptent-elles pour la Moisson et la résurrection ?

Contexte : `UHOLUnitSubsystem::KillUnitsWhere` (cheat `hol.Cheat.KillSelected`, coulées de lave et zones du volcan `HOLVolcanoSubsystem.cpp:489`) ne notait jamais la mort dans le journal des morts que lisent la Moisson du Seigneur damné et la résurrection du Nécromancien (CELEBORN-0025b : corrigé, voir le défaut ci-dessous). `KillUnitsOfOwner` (défaite d'un joueur, suppression d'un joueur) ne l'écrit toujours pas.

Question : quelles morts hors combat nourrissent le journal des morts (donc la Moisson, les corps à relever, les spécialisations) ?

- A : toutes celles de `KillUnitsWhere` (cheat, lave, zones) comptent comme des morts de combat ; `KillUnitsOfOwner` (défaite) non. Effet en jeu : une unité brûlée par la lave près du Seigneur damné donne un cran de Moisson et peut être relevée.
- B : seul le cheat compte (le correctif ne sert qu'aux essais) ; lave et zones ne comptent pas. Effet en jeu : la lave ne nourrit jamais la Moisson.
- C : toutes, y compris `KillUnitsOfOwner`. Effet en jeu : l'effondrement d'un camp vaincu donne jusqu'à 512 morts d'un coup à la Moisson.
- Autre : à préciser (par exemple sacrifices et exécutions seuls, quand ils auront leur propre chemin de mort).

Recommandation : A (une mort est une mort pour les règles qui lisent le journal ; le cheat sert à les essayer).

Valeur par défaut codée : A, derrière le réglage `hol.Units.KillsFeedDeathLog` (1 = A, 0 = ancien comportement, aucune mort hors combat dans le journal ; B se fait en le mettant à 0 hors cheat, C demanderait un appel dans `KillUnitsOfOwner`, non codé). Une ligne à changer : `ScriptedKillsFeedDeathLog` dans `Source\HeroesOfLiberty\Simulation\HOLUnitSubsystem.cpp`.
Réponse (utilisateur, 2026-12-24, REPONSES-1020) : A (Recommandé) : `KillUnitsWhere` (cheat, lave, zones) compte comme mort de combat dans le journal des morts ; `KillUnitsOfOwner` non. Déjà codé (`hol.Units.KillsFeedDeathLog` 1) : aucun travail. Décision D1120 (`Docs\GDD\Factions\LegionsNoires\SeigneurDamne.md`). Fiche archivée dans `Docs\Archive\Retours_2026-12-24\`.
