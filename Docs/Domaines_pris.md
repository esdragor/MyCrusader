# Domaines et fichiers pris (AXE 4, TOOLS-1128)

Tenu par un agent de docs (une ligne par domaine tenu, retiree a la fusion). Lu par `Tools\AutoJourney\launch_agent.ps1 -Domain <mots ou chemins>` : si un autre agent tient le meme mot (casse ignoree) ou le meme dossier, la ligne de sortie du lanceur porte `WARN domaine pris par <AGENT>` et l'enonce le dit. Regle : `Tools\AutoJourney\brief_commun.md` 3k ; test : `domaines_pris_test.ps1`. Les mots peuvent etre des chemins (`Script\AI`, `Tools\AutoJourney`), des noms de fichier ou des mots-cles de domaine, separes par des virgules.

| Domaine | Agent | Fichiers | Depuis |
|---|---|---|---|
| HOLGatePassage HOLWallLineBridge HOLSimulationProcessors HOLUnitOrderProcessor HOLGatherProcessor | CELEBORN-1135 | walls-1520 : porte de palissade par camp (prio:16) | 2026-12-11 |
| HOLBuilding.cpp GetOrientedBody corps-pieces-finies | GLORFINDEL-1135 | wallbody-1120 : corps des pieces finies (prio:134/136) | 2026-12-11 |
| HOLCombatProcessor splash-batiments DamageBuilding HOLSiegeRules | ELROND-1135 | templiers-1520 : Mangonneau sur batiments (prio:61/60) | 2026-12-11 |
| BuildingTypes.csv Tour-pierre Porte-pierre HOLBuildingTypes | ARWEN-1135 | essais-1520 : batiments de pierre (prio:241/250) | 2026-12-11 |
| reparation Paysan HOLSpecEffects.as MasonRepair rampart_blessed | FARAMIR-1135 | aube-1520 : reparation par Paysans (prio:81) | 2026-12-11 |
| Forum CentreSecondaire GarrisonSlots BuildingAttack | SAURON-1135 | garnison-1120 : garnison Forum (prio:165) | 2026-12-11 |
| HOLRampartRules rempart chemin-de-ronde HOLVisionRules | HALDIR-1135 | ramparts-1120 : chemin de ronde (prio:251) | 2026-12-11 |
| Legions Localization Technologies.uasset technology_table_test | GALADRIEL-1135 | legions-int-2206 : fusion main + regen Technologies.uasset | 2026-12-11 |
