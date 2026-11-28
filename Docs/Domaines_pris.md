# Domaines et fichiers pris (AXE 4, TOOLS-1128)

Tenu par un agent de docs (une ligne par domaine tenu, retiree a la fusion). Lu par `Tools\AutoJourney\launch_agent.ps1 -Domain <mots ou chemins>` : si un autre agent tient le meme mot (casse ignoree) ou le meme dossier, la ligne de sortie du lanceur porte `WARN domaine pris par <AGENT>` et l'enonce le dit. Regle : `Tools\AutoJourney\brief_commun.md` 3k ; test : `domaines_pris_test.ps1`. Les mots peuvent etre des chemins (`Script\AI`, `Tools\AutoJourney`), des noms de fichier ou des mots-cles de domaine, separes par des virgules.

| Domaine | Agent | Fichiers | Depuis |
|---|---|---|---|
| Marche noir Cercle de l'Ombre (D69, taxe du marche) | ARWEN-1329b | Script\Economy\HOLMarketRules.as, HOLMarketRules_Test.as | 2026-11-28 14:26 |
| Pieges du Piegeur, Cercle de l'Ombre (D159) | FARAMIR-1329d | Script\Factions\HOLTrapRules.as, HOLTrapRules_Test.as | 2026-11-28 14:38 |
