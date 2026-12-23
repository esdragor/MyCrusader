# Domaines et fichiers pris (AXE 4, TOOLS-1128)

Tenu par un agent de docs (une ligne par domaine tenu, retiree a la fusion). Lu par `Tools\AutoJourney\launch_agent.ps1 -Domain <mots ou chemins>` : si un autre agent tient le meme mot (casse ignoree) ou le meme dossier, la ligne de sortie du lanceur porte `WARN domaine pris par <AGENT>` et l'enonce le dit. Regle : `Tools\AutoJourney\brief_commun.md` 3k ; test : `domaines_pris_test.ps1`. Les mots peuvent etre des chemins (`Script\AI`, `Tools\AutoJourney`), des noms de fichier ou des mots-cles de domaine, separes par des virgules.

| Domaine | Agent | Fichiers | Depuis |
|---|---|---|---|
| Templiers, Senechal (valeurs actuelles lues dans le code) | FARAMIR-0830 | Docs\GDD\Factions\Templiers\Senechal.md | 2026-12-23 08:34 |
| Templiers, Reliquaire (valeurs actuelles lues dans le code) | FARAMIR-0900 | Docs\GDD\Factions\Templiers\Reliquaire.md | 2026-12-23 08:58 |
| Legions, Ossuaire (valeurs actuelles lues dans le code) | FARAMIR-0935 | Docs\GDD\Factions\LegionsNoires\Ossuaire.md | 2026-12-23 09:37 |
| Interface, Alertes (valeurs actuelles lues dans le code) | FARAMIR-0935 | Docs\GDD\Systemes\15_Interface\Alertes.md | 2026-12-23 09:41 |
