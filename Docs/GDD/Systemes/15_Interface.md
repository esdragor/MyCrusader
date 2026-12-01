[GDD](../../../GDD.md) > Interface

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## 15. Interface

**HUD principal :** ressources, population, minimap, sélection, commandes, production, technologies, niveau du héros, XP du héros, état du héros, temps de récupération.

**Structure du HUD *(décision D201)* : base AoE4, avec un emplacement de faction fixe.**

- **En bas *(précisé par D340)* :** une rangée façon AoE4 **à positions fixes**, de gauche à droite : le bloc de la sélection (largeur fixe ; plusieurs unités en **pastilles** « Tous (N) » puis une par type, qui passent à la ligne), le **panneau de commandes** 3 × 4 (grille de raccourcis de D30 : ordres des unités, production d'un bâtiment ; cases vides visibles), puis le panneau secondaire (les **paliers** du Paysan) ; la **mini-carte en bas à droite**. Rien ne bouge d'une sélection à l'autre.
- **En haut :** ressources, population, palier, Paysans inactifs.
- **Bloc du héros, permanent**, près de la mini-carte : portrait, niveau et XP, barre de vie, capacités, indicateur de récupération ou de duel. Clic sur le portrait : sélection du héros ; double-clic : caméra centrée sur lui (comme `F4`, D30).
- **Emplacement de faction : le même pour les 6 factions**, juste au-dessus du bloc du héros. Il accueille la mécanique de chaque faction : barre d'Honneur et pouvoirs (Aube), panneau de croisade (Templiers : cible, délai, contingents), jauge de l'*Ossuaire* (Légions), élément actif (Dragon), ordres du marché noir (Ombre), Chaleur (Héritiers). Un joueur qui connaît une faction sait où regarder dans les autres (pilier 1).

**Alertes *(décision D202)* : deux niveaux, doublés de signaux dans le monde** *(choix de l'utilisateur : options A et C)*.

- **Majeures** (ce qui vous vise directement : croisade ou mini-croisade contre vous, événement mondial, *Tour livrée* sur vos murs, attaque de votre centre) : **bandeau bref en haut de l'écran**, **voix d'un héraut propre à la faction**, **ping sur la mini-carte** ; clic ou raccourci pour centrer la caméra.
- **Mineures** (unité ou bâtiment attaqué ailleurs, recherche terminée, population pleine…) : **fil discret** sur le côté, ping et **son court** propre à chaque type.
- **Signaux dans le monde et sur la mini-carte**, en plus des deux niveaux : icônes animées sur la mini-carte (cible de croisade, zone d'événement), et signaux visibles sur le terrain (colonne et bannières de croisade, fumée ou grondement d'un événement, signal de la *Tour livrée* sur la porte visée). Le joueur qui regarde la bataille perçoit l'annonce sans quitter le terrain des yeux.
- Le défi de duel garde sa fenêtre propre (D117).
- But : les mécaniques « annoncées, donc contrables » n'ont de sens que si l'annonce est perçue.

**Communication entre joueurs** *(séance du 2026-10-23, § 22)* :

- **Canaux de discussion *(décision D385)*** : **Alliés** et **Tous** (Entrée pour écrire, un raccourci pour basculer), plus des **messages privés à un joueur précis** (choisi dans une liste ou par son nom), invisibles des autres, comme le choix des destinataires d'AoE2 : en *Diplomatie*, on négocie et l'on complote en secret. Les spectateurs ont leur canal (D376). Les annonces de diplomatie (postures, tributs) passent dans le fil.
- **Signaux sur la carte *(décision D386)*** : **roue de signaux typés** (Alt maintenu + clic, sur le monde ou la mini-carte) : **Attaque ici**, **Défends ici**, **Besoin d'aide**, **Regroupement**, **Éclaire ici** ; chacun avec son icône, son son et une ligne dans le fil (traduite d'office, fr / en / ja) ; un simple Alt + clic pose un signal neutre. Vus des **alliés seulement** (en *Diplomatie*, des alliés mutuels, D369) ; nombre limité contre le spam (indicatif : 3 toutes les 5 s). Une IA alliée pourra plus tard y réagir.
- **Panneau « Diplomatie » *(décision D387)*** : comme AoE2, un **bouton dans la barre du haut** (et un raccourci clavier) ouvre un panneau **par-dessus la partie, qui continue** : **une ligne par joueur** (couleur, nom, faction, vies du forum ; posture Allié / Neutre / Ennemi, D369 ; case « partager ma vision », D371 ; tribut : quatre ressources et « Envoyer », grisé sans Marché, taxe affichée, D372 ; bouton « message privé », D385). En standard, même panneau, postures **verrouillées et grisées** (équipes fixes), tributs et messages disponibles.

**Lecture de l'adversaire *(décision D203)* : l'inspection seulement.** Un clic sur un héros, une unité ou un bâtiment adverse **visible** affiche sa fiche (héros : niveau, sceaux et talents clés, D103, état). La spécialisation adverse se reconnaît à son bâtiment ou à son unité propre. Sans vision, aucune information : pas de carnet de renseignements, pas d'information publique sur le palier ou les spécialisations. L'éclairage garde toute sa valeur (D07).

**Duel :** fenêtre de défi reçu (Accepter / Refuser, compte à rebours, sans pause, D117), indicateur de défi envoyé, recharge du défi, posture active et kit de duel pendant l'affrontement.

Le joueur doit comprendre immédiatement :

1. ce qu'il peut construire ;
2. ce qu'il peut produire ;
3. ce qu'il peut rechercher ;
4. ce que fait son héros ;
5. ce que fait l'ennemi.

**Menu et réglages *(décisions D240 à D251, D266)* :** carte de menu dédiée avec écran titre (Jouer, Réglages, Quitter avec confirmation) et écran « Nouvelle partie » en solo façon AoE4, qui remplit la **configuration de partie** lue par le mode de jeu (carte, 8 emplacements avec état, faction, couleur et équipe, mode Standard et ses trois options ; ce qui n'existe pas encore est grisé, D240, D244). La carte et sa **taille** se choisissent dans deux listes (« Plaine », puis « Petite (2 joueurs) »…), au menu solo comme au salon ; l'option « Équipes ensemble » y est cochée par défaut (D491, D492). **L'équipe se choisit aussi en solo** (D495). Réglages vidéo, son, commandes (grisé jusqu'à M4) et langue : **français** (langue source), **anglais** et **japonais**, la langue de Windows au premier lancement (D245, D249). Interface en **Common UI**, écrans construits en C++ (D241, D242), dans un module à part que le serveur dédié ne charge pas (D247). À la manette, LB et RB passent d'une colonne à l'autre d'un écran, Gauche et Droite changent la valeur (D250), sauf dans « Nouvelle partie » où chaque paramètre se choisit dans une liste déroulante (D266) ; police de l'interface : Roboto, et Noto Sans JP normal et gras pour le japonais (D251).

**Multijoueur et salon *(décisions D503 à D509, D513)* :** le bouton Multijoueur de l'écran titre ouvre **la liste des salons** du PC de l'utilisateur (nom, joueurs, « au salon » / « en partie »), sans adresse affichée ; on y crée un salon, on rejoint, on regarde une partie en cours ou on revient dans la sienne (D503). Le salon est **l'écran « Nouvelle partie » en version réseau** : nom sur chaque ligne, « Prêt », couronne du chef, qui règle carte, taille et options et lance quand tous sont prêts ; chacun règle sa ligne ; couleur « Aléatoire » possible ; pas de discussion (D504, D505). **Spectateur de salon *(D642)* :** un bouton « Spectateur » libère mon emplacement (« Jouer » en reprend le premier ouvert) et « Observer » dans la liste entre sans emplacement, même dans un salon plein, sans plafond ; un spectateur n'a ni couleur, ni équipe, ni « Prêt », ne compte pas parmi les joueurs, et peut être chef (il règle et lance sans jouer). En fin de partie, le bandeau (D362) propose **« Retour au salon »** et **« Quitter vers la liste »**, sans retour d'office (D506) ; **statistiques « comme AoE »** (tableaux et courbes) à la fin pour tous et pendant la partie pour les spectateurs (D507, D508). En partie, le tableau des joueurs montre les noms, un bouclier vert (allié) ou des épées rouges (ennemi), et raye le nom d'un vaincu (D509) ; le menu d'Échap a un bouton **« Pause »** : 3 pauses par partie pour tous, écran de pause et minuteur de 60 s, libre en solo (D513).

## Avancement

### Notes de la file

- 2026-11-17 ~16:2x (écran Réglages, D840 lot 2) : essai joué par l'utilisateur, réponse OK (`Retours\E-ecran-reglages.md`) ; fusion dans main en cours (fusion groupée n°5, Sauron, visual) ; Multijoueur reste à essayer.

### Signaux sur la carte D386 *(`SignalsInProgress.md`, dans main 4851635 (2026-11-12))*

- Signaux : marque au sol faite ; H2 (mini-carte animée) et H3 (Alt + clic sur la mini-carte) à vérifier

### Interface *(`InterfaceInProgress.md`)*

- Mini-carte faite, essai validé (« très bien », meilleure résolution plus tard : terrain 480 x 480 fait, rendu 1920 x 1080 et coût non mesurés)  ; icônes de ressources à venir

## Tâches

- [~] {prio:69 wt:libre} (DEMANDE DE L'UTILISATEUR 2026-11-24 22:2x, D839, priorité haute) Passer en Angelscript le choix de l'action d'une case de la grille de commandes : aujourd'hui en C++ dans `Source\HeroesOfLiberty\Player\HOLPlayerController.cpp` (switch `EHOLGridCommand`, ~2804-2840, armements type `bBannerArmed` / `bMonkSealArmed`, clic sol) et `Source\HeroesOfLibertyUI\HUD\HOLGameScreen.cpp` (libellés/recharges par case, ~1093 `ShownGridTypes`, ~1320-1350 `case NecroticRage` / `LightSeal`). Le C++ ne garde que le widget Slate de base et un appel au script (D839 : une seule source). Raison : chaque case neuve (Sceau du Moine ce soir) coûtait 2 builds C++ de 8 à 15 min. Plan en étapes de 15 min, premier test rouge script sur la case LightSeal. || PREP-1126m (main 5dc2318) : G-1 a G-4, G-5a et G-6 DANS main (3421414, c3765bd, 9ac8a67, 0ff98f8, 0cfbbde, a493984, ce38e14) ; RESTE G-5b/c : Produce / Research / Trade / Build encore dans le switch (HOLPlayerController.cpp:2755-2872) + market-quote-1125s (3436577) : C++ n3, voir TACHE-CPP3-1126m.md
- [ ] {prio:190 wt:Galadriel} (C++ Slate, GALADRIEL-1122h, recette 1122d) le badge de touche (W) chevauche la 1re ligne du nom d'une case a etat (WCloche, Wallebarde) : la bande haute NameTopBand = 12 px ne couvre pas le badge ; defaut PRE-EXISTANT (main : UnitSlot->SetPadding(FMargin(0, 12, 0, 0))). Correctif : bande haute = hauteur reelle du badge (mesuree comme la ligne du nom) ou nom decale sous le badge, borne par ComputeNameZone ; test : Top + NameHeight + StatusHeight <= case avec la bande mesuree.
- [ ] {prio:191 wt:Galadriel} (C++ Slate, specialization-trial, D889, 2026-11-22) Bientot EN sur DEUX lignes : GALADRIEL-1123l 11:22, FText suit la langue (15abcb8), merge main fefe033, build PASS, tests 2136/2136 PASS ; branche prete, tip fefe033
  - GALADRIEL-1123k 11:11 : Bientot FR en EN = FString perime de HOLGridCell remis par FromString ; corrige par StatusSource (FText) 15abcb8, build PASS, tech_soon PNG EN 1920/1280 VUS (Coming / soon sur 2 lignes) ; quick_check -Parts tests a relancer
  - (GALADRIEL-1120b 2026-11-20) PARTIE SCRIPT FAITE : note de file a cote de la barre (tests aa1eae8, fix 3ba1ebe, branche specialization-trial). RESTE C++ (lot groupe) : duree 15 s (FHOLForumThread::LineSeconds = 8.0 constexpr, HOLForumMessages.h:234, pas de duree par ligne) + AddThreadLine(Line, Seconds) lie au script + son court D804 B. Rapport Docs\Rapports\GALADRIEL-1120b.md.
  - (GALADRIEL-1120c 2026-11-20) D860 H2 mini-carte FAIT (71fa32f test, 8ea7fff fix) ; D833 script : duree 15 s en regle (cd72b61, 8fe8b75) + PlayAlertSound ; reste : AddThreadLine(Line, 15.0) quand le wrapper C++ est dans l arbre. Rapport Docs\Rapports\GALADRIEL-1120c.md.
  - (GALADRIEL-1120f 2026-11-20) regle ClickPower FAITE (a3e4e80 test+stub, 44b8294, specialization-trial, sans C++, non compile) ; RESTE C++ (lot groupe) : SetFactionAim / GetFactionAim / ConsumeFactionAimClick + branche du clic gauche (HOLPlayerController.cpp:4770) ; puis boutons script. Rapport Docs\Rapports\GALADRIEL-1120f.md.
  - (GALADRIEL-1120g 2026-11-20) D804 B : regle MinorAlert (recherche terminee, batiment acheve ; 1/30 s par type, son, ping) FAITE sans C++ (4e7893e test+stub, 673c05a, specialization-trial, non compile) ; RESTE C++ (lot groupe) : UHOLScriptScreen::GetMinorEventsNow (compteurs de batiments finis et recherches faites + lieu), puis branchement HOLGameScreenScript.as. Rapport Docs\Rapports\GALADRIEL-1120g.md.
  - (GALADRIEL-1120pb 2026-11-20) D807 saisie du chat BRANCHEE dans HOLGameScreenScript.as (9cb9321 test+stub, aed7c7b, specialization-trial, sans C++, non compile) ; RESTE : tests a lancer, scenario chat_input, SetChatReport (C++), question du destinataire prive (defaut -1). Rapport Docs\Rapports\GALADRIEL-1120pb.md.
  - (GALADRIEL-1120pc 2026-11-20) A ET B FAITS sans C++, non compile (cfdb3b7 test+stub, 9e30982 regle /w, 2be72e9 branchement, specialization-trial) ; reste : tests a lancer, scenario chat_input. Rapport Docs\Rapports\GALADRIEL-1120pc.md.
  - (GALADRIEL-1121sc 2026-11-21) accesseur des coups recus FAIT, non compile (9659c97 test+stub, c6060a0 accesseur, specialization-trial) ; reste : branchement RefreshAttackAlert dans HOLGameScreenScript.as + coups d'unites. Rapport Docs\Rapports\GALADRIEL-1121sc.md.
  - (GALADRIEL-1120pd 2026-11-20) D872 LIGNE CLIQUABLE FAITE sans C++, non compile (8ab3d8a test+stub, 0301e05, specialization-trial) ; scenario chat_input ecrit (dd60572), a pre-voler ; reste : tests, preflight, frappe du champ = C++ (hol.UI.Type en jeu). Rapport Docs\Rapports\GALADRIEL-1120pd.md.
  - [FAIT NON COMPILE] (GALADRIEL-1120pf 2026-11-20 16:09) hol.UI.Type tape dans le champ ChatInputBox du jeu (TypeIntoTree, HOLUIOpen.cpp, test rouge 74745b8 puis fix e53ee06, specialization-trial) ; scenario chat_input = frappe reelle (GESTE: reel). A compiler : Tools\build.ps1 -LiveCoding=0 -Wait puis quick_check -Parts tests ; rejouer chat_input. Rapport Docs\Rapports\GALADRIEL-1120pf.md.
- [ ] {prio:202 wt:Galadriel} (C++, D804 Q-alerts-minor = B) alertes mineures : population pleine FAITE (galadriel-tab a11ed2a, test PopulationFullThread vert, pas dans main) ; scenario alert_population FAIT (GALADRIEL-1116b, 15097fc + 329037a, preflight PASS, Retours\E-alert_population.md VU A L'ECRAN) ; reste lignes recherche terminee et batiment acheve, son court par type, ping minimap (pas pour population pleine), « attaque ailleurs » = ligne + son, 1 fois / 30 s ; `AlertsMinorInProgress.md` (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque) | FARAMIR-1120pb (zone-effect, 9173e34, NON COMPILE) : partie SCRIPT FAITE (HOLAlertRules::MinorStep + HOLGameScreenScript.as RefreshMinorAlerts : ligne, son ping provisoire, ping minimap) ; reste : sons propres par type, lieu de la recherche (C++), 'attaque ailleurs' hors vue, build + tests
  - (GALADRIEL-1121b 10:55) son propre par type FAIT sans C++, NON COMPILE (d5cd309 test rouge, cce215c fix, specialization-trial) : FHOLMinorAlert.AudioEvent = AlertBuildingDone / AlertTechDone, ShowMinorAlert joue Audio.Play puis PlayAlertSound en repli. RESTE : attaque ailleurs hors vue = C++ (aucune source d'evenement de coup ni test de vue dans l'ecran HUD) ; lieu de la recherche (C++). Rapport Docs\Rapports\GALADRIEL-1121b.md.
 - [ ] (C++, lot groupe, GALADRIEL-1121sb 2026-11-21) HoverVerb (HOLUIMouse.cpp) lit GetToolTipText(), vide pour une infobulle widget : lire le texte du widget d infobulle (UWidget.SetToolTip) pour que le scenario income_tooltip asserte le texte par log (aujourd hui : PNG seulement) ; Docs\Rapports\GALADRIEL-1121sa.md.
  - (GALADRIEL-1122a/b 2026-11-22) infobulle or FR / bandeau Scenario : 8376a47 test+stub, 45b871c correctif, cablage SetBannerRect dans HOLGameScreenScript.as (specialization-trial, sans C++) ; VU a l'ecran degage ; reste : rejouer income_tooltip (timeout JA 1/2), branche non prete. Rapport Docs\Rapports\GALADRIEL-1122b.md. ; 1122c (16:55) : timeout JA = scenario (wait 1 = ~1 frame, c3487d4), 3 passages PASS ; sans bandeau vu a l'ecran ; DEFAUT RESTE : SetBannerRect abaisse les 8 infobulles (TipLeft=Left bandeau, HOLTopBar.as:505) meme hors bandeau (bois a y 93)
  - (GALADRIEL-1122d 2026-11-22 16:58) defaut des 8 infobulles CORRIGE : a1b7e0b test rouge (HOLTopBarTip_Test.as) + a8e3e24 correctif (rectangle propre a chaque infobulle) ; income_tooltip preflight PASS, PNG FR/EN/JA vus ; reste : quick_check des 2 fichiers de test. Rapport Docs\Rapports\GALADRIEL-1122d.md
- [ ] {prio:210 wt:Galadriel} C++ (liaison) : réécrire le test de retraduction de l'infobulle de revenu (retiré d'integ-43 par DIAG-1121sc) avec EnableGameLocalizationPreview ou une liaison qui applique la langue du jeu dans l'éditeur ; rouge à voir sur main sans 116bf29.

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [AlertsMinorInProgress.md](../../../Docs/Archive/Journaux/AlertsMinorInProgress.md).
Ancien journal (archivé tel quel) : [ChatInProgress.md](../../../Docs/Archive/Journaux/ChatInProgress.md).
Ancien journal (archivé tel quel) : [CommandGridInProgress.md](../../../Docs/Archive/Journaux/CommandGridInProgress.md).
Ancien journal (archivé tel quel) : [FactionChoiceInProgress.md](../../../Docs/Archive/Journaux/FactionChoiceInProgress.md).
Ancien journal (archivé tel quel) : [InterfaceInProgress.md](../../../Docs/Archive/Journaux/InterfaceInProgress.md).
Ancien journal (archivé tel quel) : [RebindInProgress.md](../../../Docs/Archive/Journaux/RebindInProgress.md).
Ancien journal (archivé tel quel) : [SignalsInProgress.md](../../../Docs/Archive/Journaux/SignalsInProgress.md).
