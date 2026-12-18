[GDD](../../../GDD.md) > Interface

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

> **Sous-documents** : [Barre du bas et grille de commandes](15_Interface/GrilleDeCommandes.md) ; [Bloc du héros](15_Interface/BlocDuHeros.md) ; [Alertes](15_Interface/Alertes.md) ; [Discussion et panneau Diplomatie](15_Interface/DiscussionEtPanneauDiplomatie.md) ; [Signaux sur la carte](15_Interface/Signaux.md) ; [Menus, réglages et salon](15_Interface/MenusReglagesEtSalon.md) ; [Tutoriel et aide au nouveau joueur](15_Interface/Tutoriel.md).

## 15. Interface

**HUD principal :** ressources, population, minimap, sélection, commandes, production, technologies, niveau du héros, XP du héros, état du héros, temps de récupération.

**Structure du HUD *(décision D201)* : base AoE4, avec un emplacement de faction fixe.**

- **[Barre du bas et grille de commandes](15_Interface/GrilleDeCommandes.md)** : places fixes de la sélection, des commandes, des paliers du Paysan et de la mini-carte ; états des cases
- **En haut :** ressources, population, palier, Paysans inactifs.
- **[Bloc du héros](15_Interface/BlocDuHeros.md)** : place et contenu du bloc permanent, mort et retour, commande et présentation des capacités
- **Emplacement de faction : le même pour les 6 factions**, juste au-dessus du bloc du héros. Il accueille la mécanique de chaque faction : barre d'Honneur et pouvoirs (Aube), panneau de croisade (Templiers : cible, délai, contingents), jauge de l'*Ossuaire* (Légions), élément actif (Dragon), ordres du marché noir (Ombre), Chaleur (Héritiers). Un joueur qui connaît une faction sait où regarder dans les autres (pilier 1).

**[Alertes](15_Interface/Alertes.md)** : niveaux d'alerte, fil, sons et cercle de la mini-carte

**Communication entre joueurs** *(séance du 2026-10-23, § 22)* :

- **[Discussion et panneau Diplomatie](15_Interface/DiscussionEtPanneauDiplomatie.md)** : canaux, saisie, messages privés et spectateurs ; contenu, place et raccourci du panneau
- **[Signaux sur la carte](15_Interface/Signaux.md)** : types, geste, durée et marques, au sol comme sur la mini-carte

**Lecture de l'adversaire *(décision D203)* : l'inspection seulement.** Un clic sur un héros, une unité ou un bâtiment adverse **visible** affiche sa fiche (héros : niveau, sceaux et talents clés, D103, état). La spécialisation adverse se reconnaît à son bâtiment ou à son unité propre. Sans vision, aucune information : pas de carnet de renseignements, pas d'information publique sur le palier ou les spécialisations. L'éclairage garde toute sa valeur (D07).

**Duel :** fenêtre de défi reçu (Accepter / Refuser, compte à rebours, sans pause, D117), indicateur de défi envoyé, recharge du défi, posture active et kit de duel pendant l'affrontement.

Le joueur doit comprendre immédiatement :

1. ce qu'il peut construire ;
2. ce qu'il peut produire ;
3. ce qu'il peut rechercher ;
4. ce que fait son héros ;
5. ce que fait l'ennemi.

**[Menus, réglages et salon](15_Interface/MenusReglagesEtSalon.md)** : écran titre, « Nouvelle partie », réglages et raccourcis, écran Multijoueur, salon, fin de partie, statistiques et pause

**[Tutoriel et aide au nouveau joueur](15_Interface/Tutoriel.md)** : tutoriel scénarisé, escarmouche guidée et fiches « Comment jouer », derrière le bouton « Apprendre » (D1063, D1064)

## Décisions

**D750** (§ interface, stats d'unité, réponse du 2026-11-08 à `Q-unit-stats-building`) : **option 1 : le bloc de stats montre « Attaque bâtiments N » seulement pour une unité sans attaque ordinaire (le Bélier : 60)** ; les autres blocs ne changent pas ; la ligne d'activité « Attaque » (l'unité frappe) reste telle quelle. Réglage `hol.HUD.UnitStatsBuilding` (défaut 1).

**D765** (§ 15, interface, stats d'unité, précise D750, réponse du 2026-11-09, Q14) : **la Mangonneau affiche « Attaque 45 » seul, sans ligne « Attaque bâtiments » : voulu.** Seul le Bélier (sans attaque ordinaire) porte « Attaque bâtiments 60 ».

**D773** (§ 15, interface, infobulle de bâtiment, 2026-11-12, réponse du 2026-11-11 à `Q-barracks-tooltip-damned`, comme recommandé) : **option A : la ligne « Produit : » d'une infobulle de bâtiment ne montre que les unités de la faction du joueur, sous leur nom localisé** (un joueur de l'Aube ne voit jamais l'Âme damnée des Légions) ; la ligne `build hud` sort de `known_reds.txt` une fois corrigé. Écartée : B (toutes les unités, nom localisé). Dossier : `LegionsInProgress.md`.

**D788** (§ 15, infobulle de revenu de la barre du haut, complète D780, 2026-11-12, réponse du 2026-11-12 à `Q-income-tooltip-rate`) : **C : chaque Paysan compte à son taux à la source corrigé des trajets, estimé par la distance au dépôt le plus proche (comme `HOLAINeeds::NetRate`)** : chiffre immédiat et proche du stock réel. Écartés : A (taux à la source sans trajets, codé par défaut, à changer), B (revenu mesuré sur 60 s). Dossier : `SacredSitesInProgress.md`.

**D814** (Interface, infobulle de revenu, 2026-11-15, réponse à `Q-income-tooltip-taille`) : **B** : l'infobulle de revenu de la barre du haut prend le **style du HUD** (police de la barre, environ 14 px au lieu de 7, fond du panneau sombre, bord doré) au lieu de l'infobulle par défaut de Slate ; C++ dans le widget de la barre (ToolTipWidget). **C** (style commun à toutes les infobulles, `HOLUIStyle`) à décider si d'autres infobulles ont le même défaut. L'infobulle de l'or ne doit plus recouvrir le titre du panneau du scénario. Précise D788. Journal : `ScenariosInProgress.md`.

**D886** (Marque de soin « + / ++ », remplace la solution de D881 ; 2026-11-22 ~22:05, réponse à `Q-heal-mark-couche-2`, dans la conversation : « comme recommandé ») : **A** : la marque est tracée dans `AHOLGameHUD::DrawHUD` (comme les « +N » de dépôt) au lieu de `DrawDebugString` : elle passe **sous** toutes les fenêtres et reste visible en Shipping. Le fond opaque de l'Arbre de talents (D881 A) est abandonné : la cause mesurée est la couche, pas la translucidité. À changer : `HOLHealEffectSubsystem.cpp`, `HOLGameHUD.cpp` (C++ : code de HUD existant). Écartés : B masquer pendant une fenêtre ; C rien. Fiche : `Docs\Archive\Retours_2026-11-22\Q-heal-mark-couche-2.md`.

**D780** (§ 5, § 14.3 et § 15, revenu affiché, remplace la ligne « +N or/min » du plan S6, précise D748, 2026-11-12, réponse du 2026-11-11 à `Q-sites-gold-line`, option Autre) : **pas de ligne fixe : « +N / min » est une infobulle qui apparaît au survol d'une ressource de la barre des ressources et additionne toutes les sources de revenu de cette ressource**, y compris les Paysans qui la récoltent (pas seulement les sites). La ligne S6 codée en script (`HOLSiteBanner::GoldLine`) et son test rouge `0c8792c` sont à abandonner ou à refondre dans cette infobulle. Écartés : A (ligne sous le bandeau), B (ligne fixe dans la barre), C (bloc du site seul). Dossiers : `SacredSitesInProgress.md`, `InterfaceInProgress.md`.

> Note de lecture (découpage des docs, D780) : règle valable, complétée par D788 (taux des Paysans) et D814 (style de l'infobulle) ; la phrase sur `HOLSiteBanner::GoldLine` et son test rouge est périmée : cette ligne n'existe plus dans le code, l'infobulle de D780 et D788 la remplace.

**D633** : sous 700 px de haut, le panneau Triches démarre replié (aucun chevauchement n'existait à 600 px : sans effet visible).

## Avancement
- GALADRIEL-1036 (2026-12-03 10:44) : alertes mineures, ligne 'attaque ailleurs' branchee en script (legions-int-2206 4d863217, test rouge 5405864f), NON LANCE : build inutile (script seul), reste sons propres par type, lieu de la recherche (C++)
- ELROND-1225 (2026-12-18 12:39) : fiche du heros adverse (prio:205) faite en script, NON LANCE (rouge a019438cb, correctif 511ab51a6, elrond-libre-1435) ; reste tests, Game.po, rejeu en jeu

### Interface *(`InterfaceInProgress.md`)*

- Mini-carte faite, essai validé (« très bien », meilleure résolution plus tard : terrain 480 x 480 fait, rendu 1920 x 1080 et coût non mesurés)  ; icônes de ressources à venir

## Tâches

- [x] {prio:191 wt:Galadriel} (FAIT dans main, verifie FARAMIR-1055 2026-12-03 : fefe033 DANS main (status.ps1 -InMain), la branche est integree) (C++ Slate, specialization-trial, D889, 2026-11-22) Bientot EN sur DEUX lignes : GALADRIEL-1123l 11:22, FText suit la langue (15abcb8), merge main fefe033, build PASS, tests 2136/2136 PASS ; branche prete, tip fefe033
  - GALADRIEL-1123k 11:11 : Bientot FR en EN = FString perime de HOLGridCell remis par FromString ; corrige par StatusSource (FText) 15abcb8, build PASS, tech_soon PNG EN 1920/1280 VUS (Coming / soon sur 2 lignes) ; quick_check -Parts tests a relancer
  - (GALADRIEL-1120b 2026-11-20) PARTIE SCRIPT FAITE : note de file a cote de la barre (tests aa1eae8, fix 3ba1ebe, branche specialization-trial). RESTE C++ (lot groupe) : duree 15 s (FHOLForumThread::LineSeconds = 8.0 constexpr, HOLForumMessages.h:234, pas de duree par ligne) + AddThreadLine(Line, Seconds) lie au script + son court D804 B. Rapport Docs\Rapports\GALADRIEL-1120b.md.
  - (GALADRIEL-1120c 2026-11-20) D860 H2 mini-carte FAIT (71fa32f test, 8ea7fff fix) ; D833 script : duree 15 s en regle (cd72b61, 8fe8b75) + PlayAlertSound ; reste : AddThreadLine(Line, 15.0) quand le wrapper C++ est dans l arbre. Rapport Docs\Rapports\GALADRIEL-1120c.md.
  - (GALADRIEL-1120f 2026-11-20) regle ClickPower FAITE (a3e4e80 test+stub, 44b8294, specialization-trial, sans C++, compilé (dans main, vérifié 2026-12-10), HOLFactionSlotClick_Test vert) ; RESTE C++ (lot groupe) : SetFactionAim / GetFactionAim / ConsumeFactionAimClick + branche du clic gauche (HOLPlayerController.cpp:4770) ; puis boutons script. Rapport Docs\Rapports\GALADRIEL-1120f.md.
  - (GALADRIEL-1120g 2026-11-20) D804 B : regle MinorAlert (recherche terminee, batiment acheve ; 1/30 s par type, son, ping) FAITE sans C++ (4e7893e test+stub, 673c05a, specialization-trial, compilé (dans main, vérifié 2026-12-10), Test_AlertMinor* verts) ; RESTE C++ (lot groupe) : UHOLScriptScreen::GetMinorEventsNow (compteurs de batiments finis et recherches faites + lieu), puis branchement HOLGameScreenScript.as. Rapport Docs\Rapports\GALADRIEL-1120g.md.
  - (GALADRIEL-1120pb 2026-11-20) D807 saisie du chat BRANCHEE dans HOLGameScreenScript.as (9cb9321 test+stub, aed7c7b, specialization-trial, sans C++, compilé (dans main, vérifié 2026-12-10), Test_ChatInputScreen* verts) ; RESTE : scenario chat_input, SetChatReport (C++), question du destinataire prive (defaut -1). Rapport Docs\Rapports\GALADRIEL-1120pb.md.
  - (GALADRIEL-1120pc 2026-11-20) A ET B FAITS sans C++, non compile (cfdb3b7 test+stub, 9e30982 regle /w, 2be72e9 branchement, specialization-trial) ; reste : tests a lancer, scenario chat_input. Rapport Docs\Rapports\GALADRIEL-1120pc.md.
  - (GALADRIEL-1121sc 2026-11-21) accesseur des coups recus FAIT, non compile (9659c97 test+stub, c6060a0 accesseur, specialization-trial) ; reste : branchement RefreshAttackAlert dans HOLGameScreenScript.as + coups d'unites. Rapport Docs\Rapports\GALADRIEL-1121sc.md.
  - (GALADRIEL-1120pd 2026-11-20) D872 LIGNE CLIQUABLE FAITE sans C++, non compile (8ab3d8a test+stub, 0301e05, specialization-trial) ; scenario chat_input ecrit (dd60572), a pre-voler ; reste : tests, preflight, frappe du champ = C++ (hol.UI.Type en jeu). Rapport Docs\Rapports\GALADRIEL-1120pd.md.
  - [FAIT NON COMPILE] (GALADRIEL-1120pf 2026-11-20 16:09) hol.UI.Type tape dans le champ ChatInputBox du jeu (TypeIntoTree, HOLUIOpen.cpp, test rouge 74745b8 puis fix e53ee06, specialization-trial) ; scenario chat_input = frappe reelle (GESTE: reel). A compiler : Tools\build.ps1 -LiveCoding=0 -Wait puis quick_check -Parts tests ; rejouer chat_input. Rapport Docs\Rapports\GALADRIEL-1120pf.md.
- [x] {prio:202 wt:Galadriel} (C++, D804 Q-alerts-minor = B) alertes mineures : FAIT (population pleine, recherche terminee / batiment acheve, son par type, ping minimap, attaque ailleurs hors vue, lieu de la recherche, coup d une UNITE : rouge 3a44e412, correctif 32434baf, legions-int-2206, GALADRIEL-1436, NON COMPILE ni lance) -> Docs/GDD/Systemes/15_Interface.md
  - (GALADRIEL-1121b 10:55) son propre par type FAIT sans C++, NON COMPILE (d5cd309 test rouge, cce215c fix, specialization-trial) : FHOLMinorAlert.AudioEvent = AlertBuildingDone / AlertTechDone, ShowMinorAlert joue Audio.Play puis PlayAlertSound en repli. RESTE : attaque ailleurs hors vue = C++ (aucune source d'evenement de coup ni test de vue dans l'ecran HUD) ; lieu de la recherche (C++). Rapport Docs\Rapports\GALADRIEL-1121b.md.
 - [ ] (C++, lot groupe, GALADRIEL-1121sb 2026-11-21) HoverVerb (HOLUIMouse.cpp) lit GetToolTipText(), vide pour une infobulle widget : lire le texte du widget d infobulle (UWidget.SetToolTip) pour que le scenario income_tooltip asserte le texte par log (aujourd hui : PNG seulement) ; Docs\Rapports\GALADRIEL-1121sa.md.
  - (GALADRIEL-1122a/b 2026-11-22) infobulle or FR / bandeau Scenario : 8376a47 test+stub, 45b871c correctif, cablage SetBannerRect dans HOLGameScreenScript.as (specialization-trial, sans C++) ; VU a l'ecran degage ; reste : rejouer income_tooltip (timeout JA 1/2), branche non prete. Rapport Docs\Rapports\GALADRIEL-1122b.md. ; 1122c (16:55) : timeout JA = scenario (wait 1 = ~1 frame, c3487d4), 3 passages PASS ; sans bandeau vu a l'ecran ; DEFAUT RESTE : SetBannerRect abaisse les 8 infobulles (TipLeft=Left bandeau, HOLTopBar.as:505) meme hors bandeau (bois a y 93)
  - (GALADRIEL-1122d 2026-11-22 16:58) defaut des 8 infobulles CORRIGE : a1b7e0b test rouge (HOLTopBarTip_Test.as) + a8e3e24 correctif (rectangle propre a chaque infobulle) ; income_tooltip preflight PASS, PNG FR/EN/JA vus ; reste : quick_check des 2 fichiers de test. Rapport Docs\Rapports\GALADRIEL-1122d.md
- [x] {prio:210 wt:Galadriel} FAIT GALADRIEL-1342 2026-12-07 14:05 (pas de C++ : la liaison HOLForumMessagesRead::SetLanguageName existait deja) : test de retraduction de l infobulle de revenu reecrit (legions-int-2206 a8951d4c rouge 2720/2721 vu 13:56 avec bouchon TipLanguageKey, a96e9429 correctif, 21ea31a5 test) ; after_commit PASS build 5 s, tests 2721/2721
- [ ] {prio:205 wt:Elrond} (script, Interface, lecture de l'adversaire, D203) FAIT NON LANCE (ELROND-1225 2026-12-18 12:39, elrond-libre-1435 : rouge a019438cb, correctif 511ab51a6) : un heros selectionne (adverse visible compris) montre niveau, etat, sceaux et cles dans les puces de statistiques ; sans C++ (chaine : HOLSelectionUnitRead::GetUnitSelectionView + HOLHero::GetHeroTalentSeals/Keys, deja lies) ; reste : quick_check -Parts tests (rouge a voir sur a019438cb), Game.po, rejeu en jeu (cliquer un heros adverse).

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [AlertsMinorInProgress.md](../../../Docs/Archive/Journaux/AlertsMinorInProgress.md).
Ancien journal (archivé tel quel) : [ChatInProgress.md](../../../Docs/Archive/Journaux/ChatInProgress.md).
Ancien journal (archivé tel quel) : [CommandGridInProgress.md](../../../Docs/Archive/Journaux/CommandGridInProgress.md).
Ancien journal (archivé tel quel) : [FactionChoiceInProgress.md](../../../Docs/Archive/Journaux/FactionChoiceInProgress.md).
Ancien journal (archivé tel quel) : [InterfaceInProgress.md](../../../Docs/Archive/Journaux/InterfaceInProgress.md).
Ancien journal (archivé tel quel) : [RebindInProgress.md](../../../Docs/Archive/Journaux/RebindInProgress.md).
Ancien journal (archivé tel quel) : [SignalsInProgress.md](../../../Docs/Archive/Journaux/SignalsInProgress.md).
- 2026-12-03 10:44 GALADRIEL-1036 (prio:202) : 'attaque ailleurs' (D804 B) en Angelscript seul : HOLAlertRules::GroundPlaceInView (point dans le quad de UHOLMinimapView.GetCameraGround ; sans quad = en vue) + ShouldAlertNewHits (compteur GetHitsReceivedNow, baseline a la 1re lecture, 1 ligne / 30 s) + HOLGameScreenScript.RefreshAttackedElsewhere (ligne 8 s, PlayAlertSound, ping minimap au lieu du coup) + fill_po.py (AttackedElsewhere EN/JA). Tests Script/UI/HOLAttackElsewhere_Test.as : rouge 5405864f (bouchons : jamais en vue, rien ne part), correctif 4d863217. A faire par la session principale : lancer les tests script (rouge a voir sur 5405864f, vert sur 4d863217), regenerer Game.po, rejeu en jeu (frapper un batiment hors vue). Le coup d'une UNITE n'est pas lu (C++ : pas d'enregistrement cote client).
- 2026-12-07 GALADRIEL-1010 (prio:202, legions-int-2206 merge main 69ee40cb, sans code) : Grep de main d'abord : les lignes 'Recherche terminee' / 'Batiment acheve', le son propre par type, le ping minimap et 'attaque ailleurs' sont deja dans main (Script/UI/HOLAlertRules.as MinorStep, HOLGameScreenScript.as RefreshMinorAlerts / RefreshAttackedElsewhere, HOLMinorEvents_Test.as, HOLAlertRules_Test.as, HOLAttackElsewhere_Test.as) : aucun test rouge ni correctif neuf a ecrire. Seul reste : lieu de la recherche (C++ : enregistrement replique du batiment qui recherche), non fait faute de design/lot C++.
- 2026-12-07 13:35 GALADRIEL-1308 (prio:202, legions-int-2206) : lieu de la recherche fait. Rouge 950ad8f6 (stub + Test_MinorEventsResearchPlace, 2710/2711 vu 13:18), correctif 98f6d03b : FHOLTechnologyState.LastResearchPlace (replique avec les technologies, proprietaire seul), AddTechnology / AddSlotTechnology prennent le lieu, HOLProductionSubsystem passe le XY du batiment a la fin de la recherche, ObserveMinorEvents le copie dans LastResearchBuildingLocation (le ping minimap de HOLGameScreenScript le lisait deja). after_commit : PASS build 713 s, tests 2711/2711. Reste : coup d'une UNITE non lu ; branche prete, pas fusionnee dans main.
- 2026-12-07 14:05 GALADRIEL-1342 (prio:210, legions-int-2206) : test Test_TopBarIncomeTipIsSetAgainOnALanguageSwitchWithTheIncomeUnchanged reecrit via HOLForumMessagesRead::SetLanguageName (Localization.ForceLoadGameLocalizationInEditor, deja lie), sans nouveau C++. Rouge a8951d4c (bouchon TipLanguageKey vide) 2720/2721 vu 13:56 ; a96e9429 restaure la regle (116bf29) ; 21ea31a5 retire une assertion wood (le .locres en de l editeur ne porte pas le mot : a regarder avec la regeneration des .locres). after_commit PASS build 5 s, tests 2721/2721. Reste prio:202 (coup d une UNITE non lu).
- 2026-12-07 14:40 GALADRIEL-1436 (prio:202, legions-int-2206, merge main fait) : coup d une UNITE lu (C++ liaison manquante : un client n a que la sante repliquee d une unite). Regle UHOLScriptScreen::ObserveUnitHitsReceived (sante qui BAISSE entre deux lectures = 1 coup au lieu de l unite ; base, hausse, unite nouvelle = rien), branchee dans GetHitsReceivedNow (HOLUnitView::Gather, unites du joueur) donc dans RefreshAttackedElsewhere sans changement de script. Rouge 3a44e412 (bouchon + 2 tests dans HOLHitsReceived_Test.as, NON VU : pas de build), correctif 32434baf. A LANCER : Tools\build.ps1 -LiveCoding=0 -Wait (worktree HeroesOfLiberty-Galadriel) puis quick_check -Parts tests (rouge attendu a voir sur 3a44e412 : Test_UnitHitCountedWhenItsHealthGoesDown et Test_UnitHitFeedsTheAttackedElsewhereAlert). Rejeu en jeu : frapper une unite hors vue.
- 2026-12-18 12:39 ELROND-1225 (prio:205, elrond-libre-1435, merge main fait) : fiche du heros adverse, script seul. Chaine : HOLSelectionUnitPanel.RefreshStats cachait les puces pour View.bHero ; GetUnitSelectionView (HOLSelectionUnitReadLibrary.cpp, deja lie) donne OwnerSlot / bHero, HOLHero::GetHeroLevel/GetHeroState/GetHeroTalentSeals/GetHeroTalentKeys (UHOLHeroLibrary, feuille publique repliquee, deja dans Binds.Cache) : aucun C++ neuf. Rouge a019438cb (bouchon HeroSheetLines + 2 tests HOLSelectionUnit_Test.as, NON VU : pas de lancement), correctif 511ab51a6 (HeroSheetLines, RefreshHeroSheet, DrawChips, 10 textes HOLGameScreen,* dans fill_po.py). A LANCER : quick_check -Parts tests (rouge attendu sur a019438cb : Test_SelectionUnitHeroSheetShowsLevelStateSealsAndKeys et ...OfAFreshOrFallenHero), regenerer Game.po, rejeu en jeu (cliquer un heros adverse visible : puces Niveau / Vivant / Sceaux / Cles). Hors tache : les en-tetes NOT COMPILED YET de HOLSelectionUnit.as sont perimes (le C++ existe).
- 2026-12-07 15:07 GALADRIEL-1456 (legions-int-2206, sans code) : coup d'une unite (1436) COMPILE ET LANCE. ROUGE VU : checkout 3a44e412 puis after_commit.ps1 = FAIL tests 2721/2723 (Test_UnitHitCountedWhenItsHealthGoesDown et Test_UnitHitFeedsTheAttackedElsewhereAlert, tous deux HOLHitsReceived_Test). VERT : legions-int-2206 (32434baf + merge) = PASS build 82 s, tests 2723/2723.
- 2026-12-10 16:0x MENAGE-1600 (copie principale, docs seuls, aucun build) : lignes NON COMPILE GALADRIEL-1120f / 1120g / 1120pb (Avancement) corrigées : a3e4e80, 44b8294, 4e7893e, 673c05a, 9cb9321, aed7c7b ancêtres de main (git merge-base --is-ancestor) ; Test_FactionSlotClick*, Test_AlertMinor*, Test_ChatInputScreen* présents dans main, tests verts 2801/2801 (quick_tests du worktree Faramir, 2026-12-10 13:09, contient main) ; mention remplacée par « compilé (dans main, vérifié 2026-12-10) » ; les RESTE C++ sont inchangés.
- 2026-12-10 relevé suivi / code (relevé complet, étape 7b) : 1 ajoutée (prio:205).
