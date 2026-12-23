# CELEBORN-1818 : Murs, porte D1003, decoupage du lot C++ (LECTURE SEULE)

Aucun script modifie (rien a compiler : "scripts compiled" sans objet), aucun fichier de Source\ modifie, aucun build, aucun commit dans le worktree walls-1520 (@ 19f6ed84).

```
APPELS_DECLARES: ~32 (arret a 45 vus par moi)
HEURE_DEBUT/HEURE_FIN: 18:28 / ~18:40 (Get-Date)
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (lecture seule)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: aucun (decoupage seulement ; test rouge prevu plus bas) + « assertit l'effet : oui (stock du joueur relu) »   TEST_ROUGE_SEPARE: non, rien livre (tache lecture seule)
COMMITS: 0 dans le worktree, merge_main_fait: non (lecture seule) ; docs : voir GIT plus bas
TESTS: aucun lance ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune (D1003 est tranche : 50 % du paye, arrondi en bas sur le total) ; RETRAIT_CAPACITE: aucune
```

## Reponse : le correctif ne tient PAS en script seul, il faut du C++ (un lot de 3 petits changements)

Chaine d'appel de la porte qui remplace des palissades, du declencheur au premier .cpp :

1. `HOLBuildProcessor.cpp:967` (premier travail du chantier de porte) -> `UHOLWallLineBridge::RetireWallsUnderGate` (`Player/HOLWallLineBridge.cpp:65-81`) lit les pieces debout, appelle le script.
2. Script `Script/Buildings/HOLWallLineBridge.as:41-63` (`GateConstructionStarted`) : boucle `ToRetire` ; l. 58 appelle par PIECE `HOLRpcBridge::RetireBuildingForGate(piece, HOLWallLine::GateRetireRefundPercent(type))`.
3. Second appelant, la pose de la porte par le RPC : `Script/Net/HOLRpcPlayer.as:1854-1859`, meme boucle par piece, `HOLRpcBridge::OrderRemoveOwnBuildingRefund(this, piece, percent)` (`Net/HOLScriptRpcPlayerActor.cpp:511-519`, qui renvoie vers 2).
4. **Premier .cpp qui decide l'argent : `Net/HOLScriptRpcPlayerActor.cpp:521-538` `RetireBuildingForGate`** : l. 530 lit le PRIX DU TABLEAU (`UHOLBuildingSettings::GetBuildCost`), l. 531 `HOLConstruction::GetPercentRefund(Cost, Percent)` (`Buildings/HOLConstructionRules.cpp:463-468`, arrondi en HAUT, par ressource), l. 533 detruit sans decombres, l. 535 `AHOLGameState::AddSlotStock` credite, PAR PIECE.
5. Le prix paye existe deja (wave 1, 19f6ed84) mais seulement cote C++ : `Buildings/HOLBuilding.h:101-105` (`SetPaidCost` / `HasPaidCost` / `GetPaidCost`, serveur seul, pas de UFUNCTION), pose par `HOLConstructionSubsystem.cpp:615-618` quand `Order.CostPercent != 100` (part de ligne D915, l. 529-544). Le script ne peut pas le lire.

Ce qui est en script : le pourcentage (`CVar_WallGateRefundPercent`, `HOLWallLineRules.as:23`, defaut 25) et la regle `GateRefundOf(pieces, prixTuile, pourcent)` (l. 117-123). Pourquoi le script seul ne suffit pas : (a) il n'a ni lecture du paye, ni fonction de credit du stock ; (b) la regle D1003 est un arrondi sur le TOTAL des pieces retirees, donc l'appel par piece de `RetireBuildingForGate` ne peut pas la porter (piece par piece, arrondi en bas : 4 pieces payees 2,1,1,1 donnent 1,0,0,0 = 1 Bois, pas 2 ; arrondi en haut : 4).

Constat joueur AUJOURD'HUI : une porte sur 4 palissades (payees 5 Bois en tout : parts 2,1,1,1) rend 4 x ceil(5 x 25 %) = 4 x 2 = **8 Bois**, donc plus que le paye (boucle d'exploit : poser des palissades, poser une porte dessus, recommencer). Apres D1003 : floor(50 % x 5) = **2 Bois**.

## Decoupage du lot C++ (3 changements, un build)

**C1. Fonction de regle, `Buildings/HOLConstructionRules.cpp:463` (+ `.h:298`, + exposition `HOLConstructionReadLibrary.cpp:225` / `.h:229`)** : ajouter `HOLConstruction::GetPercentRefundDown(const FHOLResources& Total, int32 Percent)`, jumelle de `GetPercentRefund` (l. 463-468) avec `Share = Amount * Clamped / 100` (arrondi en bas) au lieu de `(Amount * Clamped + 99) / 100`. `GetPercentRefund` (haut) reste (l'usage restant : tests, a verifier au lot). Une seule source de la regle d'arrondi en bas, appelee depuis le script par la liaison de lecture existante.

**C2. `Net/HOLScriptRpcPlayerActor.cpp:521-538` + `.h:231-233` : remplacer `RetireBuildingForGate(Building, RefundPercent)` par `static int32 RetireBuildingsForGate(const TArray<AHOLBuilding*>& Pieces, int32 RefundPercent)`** :
- avant (l. 530-535) : par piece, `Cost = GetBuildCost(table)`, `Refund = GetPercentRefund(Cost, Percent)`, `DestroyBuilding(*Building, false)`, `AddSlotStock(Refund)`.
- apres : meme garde par piece (l. 523-527 : monde, `HasAuthority`, `IsFinished`) ; pour chaque piece valide, `Paid = Piece->HasPaidCost() ? Piece->GetPaidCost() : GetBuildCost(World, Type, Owner)` (piece sans paye connu = prix du tableau : cas grille de 4 m a 100 %, ou piece nee d'un test), additionner dans `FHOLResources Total` PAR SLOT du proprietaire (une porte n'a qu'un proprietaire, mais ne pas supposer), `DestroyBuilding(*Piece, false)` (sans decombres, D932, inchange) ; apres la boucle, UN seul `AddSlotStock(Slot, GetPercentRefundDown(Total, Percent))` et UN log (`Building removed with refund: slot, N pieces, paid X, Percent %, = Refund`). Renvoie le nombre retire. La somme est lue AVANT la destruction (comme l. 529).
- supprimer `OrderRemoveOwnBuildingRefund` (`.cpp:511-519`, `.h:224-229`) : plus aucun appelant apres C3 (a verifier par grep au lot ; sinon le faire appeler C2 avec un tableau d'une piece).

**C3. Rien de C++ ici, scripts du meme lot** (recompiles au lot) :
- `Script/Buildings/HOLWallLineBridge.as:55-60` : collecter `TArray<AHOLBuilding> Pieces` dans la boucle puis un seul `HOLRpcBridge::RetireBuildingsForGate(Pieces, GateRetireRefundPercent(...))` ; `Removed` = son retour.
- `Script/Net/HOLRpcPlayer.as:1854-1859` : meme chose (un tableau `Pieces` puis un appel).
- `Script/Buildings/HOLWallLineRules.as:23` defaut 25 -> **50** ; l. 109-123 : commentaire D1003 (pourcentage du PAYE), `GateRefundOf(RetiredPieces, PricePerTile, Percent)` devient `GateRefundOf(PaidTotal, Percent)` = `PaidTotal * Percent / 100` (arrondi en bas, ressource par ressource ; la version script sert aux tests et a l'affichage, la valeur creditee est celle du C++ C1) ; `GateRetireRefundPercent` (l. 127-132) inchange.
- Le nom de la cvar `hol.Wall.GateRefundPercent` reste (le sens change : % du paye, pas du tableau).

Risque d'arrondi par piece : le paye d'une piece depend de son rang dans SA ligne (`Share` : `ceil(P x pct x (r+1)/100) - ceil(P x pct x r/100)`, `HOLConstructionSubsystem.cpp:534-539`). Palisade 5 Bois a 25 % : rangs 0..7 = 2,1,1,1,2,1,1,1 ; 4 pieces consecutives = 5 quel que soit le depart, mais 3 pieces = 3 ou 4, 1 piece = 1 ou 2. Donc : jamais d'arrondi par piece (D1003 le dit : sur le total) ; le rang n'a pas a etre garde, c'est le paye de chaque piece qui est garde (deja fait, `PaidCost`). Autres points : `Percent` borne 0..100 (clamp existant, l. 465) ; chaque ressource arrondie seule ; une porte a cheval sur deux lignes additionne des parts de rangs differents, c'est voulu ; piece sans `PaidCost` = prix du tableau (comportement des pieces non issues d'une ligne a 25 %, jamais plus que paye).

Ce que le joueur voit change : poser une porte sur 4 palissades rend 2 Bois (au lieu de 8) ; sur 8 palissades 5 Bois (au lieu de 16) ; plus de gain a rejouer la boucle. Journal serveur : une ligne par porte (pieces, paye, pourcentage, rendu). GDD `Fortifications.md` a mettre a jour par la session principale (D1003 : 50 % du paye, arrondi en bas sur le total).

## Tests rouges prevus (script, `Script/Tests/HOLWallRefund_Test.as`, a la suite de `Test_WallRefundOtherBuildingsKeepTheFullPrice`, l. 105 ; ils reutilisent `WRState`, `WRShare`, `HOLTestWorld::SetBuildingPaidCost`)

Chaine reelle : `UHOLWallLineBridge::RetireWallsUnderGate(GateSite)` (la vraie regle `GateRetireIndices` sur de vraies pieces), stock relu par `HOLTestWorld::GetSlotResources` ; l'effet assert est le stock, pas une valeur de regle.
1. `Test_GateRefundsHalfOfThePaidTotalRoundedDown` : seat 0, 4 `Palisade` finies cote a cote sous un `PalisadeGate` en chantier (positions de `WRLineThenDestroy` : x = 2000 + 100 x rang), chacune `SetBuildingPaidCost` = `WRShare(5, 25, rang)` (2,1,1,1) ; stock vide ; apres retrait assert `Retired == 4` (verifie le placement des pieces d'abord) puis `After.Wood == 2` (litteral du texte D1003 ; l'ancien code donne 8 : ROUGE) ; Food/Stone inchanges.
2. `Test_GateRefundRoundsOnTheTotalNotPerPiece` : 3 pieces de rangs 1-3 (payees 1,1,1 = 3) -> `After.Wood == 1` (floor 1,5 ; par piece en bas donnerait 0, en haut 3, ancien code 6 : ROUGE).
3. `Test_GateRefundUnpaidPieceUsesTheTablePrice` : 1 piece SANS `SetBuildingPaidCost` -> `After.Wood == 2` (floor(5 x 50 %) ; VERT avant et apres : garde-fou du repli, a dire comme non rouge).
4. `Test_GateRefundOtherSeatAndUnfinishedPiecesGiveNothing` : piece du seat 1 et piece en fondation : stock du seat 0 inchange (VERT avant/apres, regression).
5. Defaut : `Test_GateRefundPercentDefaultIs50` : `AssertEquals(50, HOLWallLine::GateRefundPercent())` (ROUGE avant : 25).

Ordre des commits (agent_rules 7, deux commits) :
- **Commit 1 (test seul, compile sans bouchon)** : tests 1, 2, 5 (+ 3, 4) dans `HOLWallRefund_Test.as` ; ils n'utilisent que des API existantes (`SetBuildingPaidCost`, `RetireWallsUnderGate`, `GateRefundPercent`), donc aucun stub C++. Rouge VU a l'execution : 3 sur 5 rouges attendus (1, 2, 5), `quick_check` N-3/N. Pas de test tautologique : la valeur creditee vient de `RetireBuildingForGate`, jamais recopiee.
- **Commit 2 (correctif)** : C1 + C2 + C3, plus mise a jour des anciens tests qui figeaient la regle D921 (par piece, en haut, sur le tableau) : `HOLWallLineRules_Test.as:983, 989-1014` (valeurs 12 / 8 / defaut 25) et `HOLGateStart_Test.as:29-54` (attendu `GateRefundOf(Retired, 5, Percent)`). Ce n'est PAS affaiblir un test : la regle remplacee (D921, Q-gate-refund-arrondi = A) est supersedee par D1003 ; chaque ancien test est reecrit sur la nouvelle valeur, a dire dans le message du commit et le rapport. Build `Tools\build.ps1 -LiveCoding=0` en un lot, puis `quick_check`.

## Point reste non vu de la vague 1 : la pose reelle (Place / Cancel prives) rejouee par test

`Place` et `Cancel` sont prives (`HOLConstructionSubsystem.h:108-109`) mais ont un chemin public deja expose au script : `HOLCommandScript::GetCommands`, `HOLCommandScript::IssuePlace(Commands, Player, Type, Location, Units, bQueue)` (`Commands/HOLCommandScriptLibrary.cpp:270-286`) et `IssueConstructionCancel` (l. 288-298) -> `UHOLCommandSubsystem::IssueConstructionOrder` (`HOLCommandSubsystem.cpp:452`) -> `ApplyOrders` (`HOLConstructionSubsystem.cpp:481-500`) a chaque `OnStepStarted`, que `HOLTestWorld::AdvanceSteps` (`Tests/HOLTestWorldLibrary.h:199`) diffuse. Donc le test de pose reelle se fait en SCRIPT, sans toucher Place. Un seul manque C++ : `Command.CostPercent` / `CostCellIndex` viennent d'un RAII C++ `FHOLPlaceCostScope` (`Commands/HOLConstructionCommand.h:52`) que le script ne peut pas ouvrir ; hors portee ils valent leur defaut (a verifier : 100 ?), donc `Order.CostPercent != 100` (`Subsystem.cpp:529`, `SetPaidCost` l. 615) ne serait pas atteint.
- **C4 (lot C++, 3 lignes)** : `HOLCommandScriptLibrary.cpp:270-286` + `.h` : ajouter `IssuePlaceLine(Commands, Player, Type, Location, Units, bQueue, CostPercent, CostCellIndex)` (meme corps, `Command.CostPercent` et `CostCellIndex` pris des parametres). Pas de jumeau : `IssuePlace` peut l'appeler avec (100, 0).
- Test `Test_PlacedWallLineThenCancelledGivesBackThePaid` (HOLWallRefund_Test.as) : etat de partie + seat 0 avec 100 Bois ; `IssuePlaceLine` pour 4 `Palisade` au pas de 100 (rangs 0-3, pct 25) ; `AdvanceSteps` ; assert stock = 100 - 5 (somme PAYEE par `Place`, calculee par le code) ; puis `IssueConstructionCancel` pour chaque fondation, `AdvanceSteps`, assert stock = 100 (rembourse = paye, pas 4 x 5). Puis la porte : poser 4 pieces, les terminer (`SetBuildingConstructionWork`/etat fini via les aides existantes), poser la porte, `RetireWallsUnderGate`, assert +2. Cela relie `SetPaidCost` (l. 615-618) a `Cancel` (l. 671) et a la porte, de bout en bout, ce que la vague 1 n'a jamais vu.
- Risque a verifier au lot : le monde de test a-t-il le `UHOLConstructionBoard` script et un `UHOLCommandSubsystem` (sinon `AskPlace` renvoie -1, `Place refused, script board absent`, l. 578-596) ; sinon lancer ce test dans le scenario de reseau/partie au lieu du monde nu.

## NON VERIFIE
Rien n'a ete execute (lecture seule) : ni rouge ni vert vus ; les chiffres 8 / 2 / 5 sont calcules a la main depuis `GetPercentRefund`, `Share` (l. 534-539) et le prix 5 Bois de la palissade (assertions de `HOLWallLineRules_Test.as:1012`). Non lus : le corps de `GateRetireIndices` (la position exacte des 4 pieces sous une porte pour le test 1, d'ou l'assert `Retired == 4` en premier), `FHOLPlaceCostScope` defaut, `CreateTestWorld` (board et command subsystem), l'appelant `HOLBuildProcessor.cpp:967`. `OrderRemoveOwnBuildingRefund` : aucun autre appelant vu dans `Script\` (grep), `Source\` non balaye en entier. GDD `Fortifications.md` non relu en entier (lignes 62, 73, 77, 107 vues par grep).

## Divers
```
PROCESSUS_DETACHES: aucun (aucun processus lance ; stray_processes.ps1 non lance, lecture seule)
ANOMALIES_PROCESSUS: aucune
GIT_STATUS_PRINCIPALE: inchange hors docs voulus : oui (renommage indexe Q-ecarts-docs-1201 et Domaines_pris.md non touches)
```
