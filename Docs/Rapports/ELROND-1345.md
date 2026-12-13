# ELROND-1345 (Elrond, bois-plancher-1345 depuis siege-projectile-1330)

Impact joueur : le bois garde bien son plancher de 1 PV par flèche (prouvé) ; le cadavre levé par le Nécromancien reste affiché en solo (cause vue, correctif à faire).

APPELS_DECLARES: ~42 (arrêt à 45 vus)
HEURE_DEBUT/HEURE_FIN: 14:02:42 / ~14:20 (arrêt dur 14:45)
PREMIER_BUILD: 14:05   BUILD: PASS (58 s, puis 36 s pour l'instrumentation, revertée)   LAUNCHCHECK_DEBUT: vide (binaire à jour au départ)
TEST_ROUGE: sans objet : le test est VERT du premier coup (règle déjà juste), 249f31ff9 ; assertit l'effet : oui (PV relus après DamageBuilding)   TEST_ROUGE_SEPARE: non (un seul commit, pas de rouge à séparer)
COMMITS: 1 (249f31ff9, 14:12), merge_main_fait: non (hors consigne)
TESTS: quick_check -Parts tests = 2861/2861 PASS (14:12, 426 s) ; TESTS_TAUTOLOGIQUES: 0 (valeurs lues par DamageBuilding sur la vraie ligne BuildingTypes.csv)
TESTS_SCRIPT_AJOUTES: 0 (test C++ : degats des tirs aux batiments, D838/énoncé) ; BUILDS_DEMANDES: 0 ; TYPES_A_EXPOSER: aucun
ESSAIS: legions_necro_raise (rejeu -Hidden, PNG _before et _done ouverts et vus) : play.ps1 legions_necro_raise -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond ; LOGIQUE SEULEMENT (pas de fiche E-*, la scène montre le défaut)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune

FAIT :
- prio:1 bois : test HeroesOfLiberty.Buildings.WoodArrowFloor (HOLBuildingTests.cpp, FHOLBuildingWoodArrowFloorTest) : 5 flèches de 5 + 1 flèche de 0 sur Palisade / PalisadeGate / TowerWood = 1 PV chacune, sur StoneWall / StoneGate / StoneTower = 0 ; VERT. Ligne prio:1 cochée dans Fortifications.md (Avancement et Journal écrits). Aucun correctif utile.
- prio:6 (Nécromancien) : rejeu legions_necro_raise : le Squelette se lève, mais le corps du Lancier de l'Aube reste (PNG _done identique à _before). CAUSE VUE au journal instrumenté : "TakeDeath: queued body of slot 1" écrit, TakeNearest jamais appelé. Le vidage de BodiesTaken et TakeNearest est dans UHOLUnitReceptionSubsystem::ReadSlots (:~346), que Tick n'atteint qu'avec un AHOLUnitReplicator et une horloge (réseau) ; en solo, les corps sont posés par UHOLUnitSubsystem (HOLUnitSubsystem.cpp:1149) et personne ne vide la liste. Instrumentation revertée (aucun commit pour prio:6). Journal écrit dans Necromancien.md.
RESTE :
- prio:6 correctif (C++, 1 build) : dans UHOLUnitSubsystem::TakeDeath (~:933), si NM_Standalone, appeler HOLCorpse::TakeNearest(EntityManager, Location, OwnerSlot, 200) tout de suite, file gardée pour hôte et client ; test rouge d'abord (monde sans replicateur, Lay d'un corps du slot 1, TakeDeath, 0 corps). Client distant = évènement répliqué. La ligne prio:6 reste [ ].
- Branche bois-plancher-1345 prête (1 commit), non fusionnée.

NON VÉRIFIÉ: le correctif prio:6 n'est pas écrit ; l'hypothèse d'hôte (reception vide la liste) n'est pas rejouée en réseau ; DIAGNOSTICS_AS: sans objet (aucun .as touché).
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Elrond
ANOMALIES_PROCESSUS: attente de 262 s de l'éditeur libre dans quick_check (file de 5) ; premier commit refusé une fois (here-string de message pris pour un chemin), refait par fichier de message.
GIT_STATUS_PRINCIPALE: inchangée hors docs voulus : oui (Fortifications.md, Necromancien.md, Auto_Journey_File.md, EtapeDefini.md générés ; le reste préexistant)
