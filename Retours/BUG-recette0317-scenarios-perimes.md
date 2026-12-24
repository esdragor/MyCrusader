# BUG-recette0317-scenarios-perimes : 2 scenarios de test ne suivent pas main 0f39ad8d2 (Bastion de l'Aube, Centre secondaire)

Decouvert par : RECETTE-0317, 2026-12-24 03:2x, binaire de main 0f39ad8d2 (construit 02:23), copie principale. Aucun code du jeu en cause : ce sont des scenarios (Tools\Scenarios).

## 1. Scenarios qui attendent encore le Bastion de l'Aube « Bientot » (LU, NON REJOUES)

Depuis glorfindel-v11-0025 (04eda1881, 7d97a0b2f) le Bastion de l'Aube n'est plus grise : la case D est allumee et le clic lance le deblocage (VU a l'ecran par RECETTE-0317, scenario recette0317_bastion : case D allumee, infobulle sans « (bientot) », `Specialization: slot 0 starts tier 1 option 0, answer 0`, bouton « Specialisation : Bastion de l'Aube (palier 1) » apres 33 s).
Les scenarios suivants ecrivent l'ancien comportement et echoueront (a verifier en les rejouant) : `spec_names_fr`, `spec_names_ja` (le clic sur D attend `answer 9`), `specialization_button` et `specialization_slot` (.look : « Bastion de l'Aube (bientot) » grisee), `celeborn_speccancel_{fr,en,ja}` (a lire). Correctif : mettre a jour leurs .txt / .look (ou prendre recette0317_bastion comme modele) ; ni code ni design.

## 2. secondary_centre : preflight FAIL, reproductible (2 fois sur 2)

GESTE EXACT : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\Scenarios\preflight.ps1 secondary_centre`

VU : `Test sequence: timeout at step 65: waitlog Selection: SecondaryCentre of slot 0 (own)` ; `Selection: none` apres `Construction: slot 0 finished SecondaryCentre at (-16800, -6000)`. La fondation tombe en (-16800, -6000) (`Placement ghost: SecondaryCentre at (-16800, -6000) valid, moved beside the source`), alors que le scenario (commit b5bbb9a82) centre la camera sur (-16400, -4400) et clique au milieu de l'ecran : le clic de selection (`hol.Select.Click 0.5 0.5`) rate le batiment. Le preflight tourne en 1066 x 600 (`systemresolution 1066 x 600`).
CAUSE : non vue (probablement la position de la fondation, qui depend de la resolution et du curseur parque sur GridCell01, d'apres le commentaire ARWEN-1127m4 du .txt ; pas prouve, aucun run instrumente). Le geste de construction lui-meme marche : `placed`, `first work`, `finished` au journal, les 5 Paysans bâtissent. Les PNG sc_grille_age2, sc_grille_infobulle, sc_pendant ont ete produits (non ouverts : scenario non recette).
