[GDD](../../../GDD.md) > Ordre de l'Aube

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

> **Sous-documents** : [Chevalier Vertueux et Moine Lumineux](OrdreDeLAube/ChevalierEtMoine.md) ; [Spécialisations de l'Aube](OrdreDeLAube/Specialisations.md) ; [Honneur et pouvoirs](OrdreDeLAube/HonneurEtPouvoirs.md) ; [Paladin-Commandant](OrdreDeLAube/PaladinCommandant.md).

### 13.2 Ordre de l'Aube

**Thème :** chevaliers, lumière, honneur, discipline, défense.
**Style :** solide, méthodique, défensif, efficace en combat organisé, capable de tenir des positions.

| Unité | Rôle | Traits |
|---|---|---|
| **Chevalier Vertueux** | frontline / tank | armure lourde, épée et bouclier, aura défensive (le passif du *Défi*, sans bonus d'armure, D687), *Défi du Chevalier* (voir ci-dessous) |
| **Moine Lumineux** | soutien | soins, **atténuation** des malus de moral et des malédictions (sans les retirer, D125), sceaux lumineux ralentissant les ennemis |
| **Archer de l'Aube** | distance / contrôle | arc long sacré, tirs précis, flèches de lumière, zones réduisant l'efficacité offensive ennemie |

**Variante du socle *(D79)* :** le **Hallebardier** remplace le Lancier (anti-cavalerie, bonus contre l'infanterie lourde, plus cher ; § 7.1).

**[Chevalier Vertueux et Moine Lumineux](OrdreDeLAube/ChevalierEtMoine.md)** : *Défi du Chevalier* passif et actif, ligne et valeurs du Chevalier Vertueux, type du Moine Lumineux et *Sceau de lumière*

**Économie *(D67)* : le Sanctuaire.** Les fermes situées dans le rayon d'un Sanctuaire produisent plus de nourriture. L'Aube a intérêt à bâtir une économie **compacte et défendable**, fidèle à son identité. ⚠️ Vigilance : une expansion lointaine lui rapporte moins qu'aux autres factions ; à surveiller sur les grandes cartes.

**[Spécialisations de l'Aube](OrdreDeLAube/Specialisations.md)** : les deux choix de chaque palier, leurs marques visibles, la Chapelle de campagne et le Bastion de l'Aube

**[Honneur et pouvoirs](OrdreDeLAube/HonneurEtPouvoirs.md)** : la mécanique signature : sources et pertes d'Honneur, pouvoirs de chaque palier (dont *Lumière sacrée* et sa visée, *Renforts de l'Aube*)

**[Paladin-Commandant](OrdreDeLAube/PaladinCommandant.md)** : le héros de l'Aube : kit RTS, kit de duel, capacité ultime, arbre de talents des trois Serments

## Décisions

**D685** (AQ-1, AQ-2 et ordre du chantier, § 7.1 et § 16.3, précise D79 et D678, réponses de l'utilisateur du 2026-11-04) : **dossier de l'Aube : socle et ordre.** (1) **Le socle multi-faction reste l'étape L0 du dossier des Légions** (rôles, surcharges, colonne `Faction`, grille filtrée) ; l'Aube l'attend et ne le refait pas. (2) **Le Hallebardier (D79) est un vrai type `Halberdier`** (ligne propre de `UnitTypes.csv`, faction Aube), qui tient le **rôle « Lancier »** de l'Aube dans la table des rôles : la Caserne de l'Aube le produit à la place du Lancier, l'IA et les tests lisent le rôle ; ses technologies (*Hallebardes trempées*, *Bénédiction des armes*) le nomment déjà. Écarté : une surcharge du Lancier. (3) **Ordre** : unités d'abord (Hallebardier, Chevalier Vertueux avec *Défi* passif, Moine Lumineux), puis l'Honneur (jauge, sources, interface), puis les pouvoirs, les spécialisations, le *Défi* actif, l'IA, le visuel. Écartés : l'Honneur d'abord, une boucle verticale par palier.

**D686** (AQ-3, § 13.2, précise D85 et D123, réponse de l'utilisateur du 2026-11-04) : **les fortifications manquent, donc deux éléments de l'Aube attendent.** Il n'existe encore ni mur, ni porte, ni tour dans le jeu. ***Rempart béni*** (palier 1) et ***Bastion de l'Aube*** (spécialisation du palier 1) **attendent le dossier des fortifications** ; *Bastion* reste grisé « Bientôt » (D601). **D'ici là, le palier 1 n'a pas de pouvoir d'Honneur** ; la spécialisation jouable du palier 1 est la *Chapelle de campagne*. Écartés : *Rempart béni* sur n'importe quel bâtiment, un pouvoir provisoire.

**D858** (Ordre de l'Aube, Hallebardier, précise D79 et D128 ; 2026-11-19 ~22:55, réponses de l'utilisateur par l'interface de choix à `Retours\Q-hallebardier-valeurs.md` : « B. Équilibrée » et « Il remplace le Lancier ») : valeurs de départ du **Hallebardier** : **75 nourriture + 30 bois, 18 s, 100 PV, vitesse 740** ; attaque 8, cadence 1,875 s, portée 130 et **+17 contre la cavalerie** (les mêmes que le Lancier) ; **+8 contre l'infanterie lourde** (catégorie `HeavyInfantry`) ; aucun coût en or. Pour l'Aube, le Hallebardier **remplace** le Lancier à la Caserne (les Légions gardent le Lancier) ; l'IA de l'Aube produit des Hallebardiers à la place des Lanciers. Valeurs réglables après essai (D345). Étape A1 d'`AubeInProgress.md`, plan `Docs\Rapports\SAURON-1119n1.md`.

**D859** (Socle commun des factions, valeurs de départ ; 2026-11-19 ~22:55, réponse de l'utilisateur par l'interface de choix à `Retours\Q-socle-factions-valeurs.md` : « OK recommandées partout ») : dix valeurs de départ, toutes réglables après essai (D345). **Honneur de l'Aube** : plafond **100**, départ **0** ; duel : **+10** en acceptant, **+30 de plus** en gagnant, **−5** en refusant ; au combat : **+1 par ennemi tué à moins de 12 m d'un bâtiment de l'Aube** et **+1 par 50 PV soignés** par le Moine Lumineux. **Lumière sacrée** : coût **25** d'Honneur, recharge **20 s**. **Sceau de lumière** (Moine Lumineux) : rayon **6 m**, durée **10 s**, portée de lancer **8 m**, recharge **40 s**, ralentissement **−40 %**. **Fin de duel** : rayon des effets *Triomphe*, *Démoralisé* et *Hésitation* **12 m** ; **150 XP** au vainqueur. **Défi du Chevalier** (actif) : durée **8 s**, rayon **8 m**, recharge **45 s**. Les règles en script du 2026-11-19 (`Script\Factions\`, `Script\Units\HOLGroundAbilityRules.as`, `Script\Duel\HOLDuelRewards.as`) ne portaient que des valeurs de test ; où chaque valeur ira : `Docs\Rapports\CELEBORN-1119n2.md`.

> Note de lecture (découpage des docs, D859) : précisée par D862 (Sceau sans coût en Honneur), D875 et D919 (Défi actif), D890 (portée de la Lumière sacrée) et D942 (autres valeurs d'Honneur) ; les valeurs de fin de duel (12 m, 150 XP) valent pour toutes les factions (§ 10.5) ; « ne portaient que des valeurs de test » est périmé pour l'Honneur (`HOLDawnValues.as`).

**D602** (Économie de l'Aube — Le Sanctuaire : coût, taille, effet, 2026-11-01, § 13.1, § 13.2) : **SC-Q1 = B** (réponse de l'utilisateur, contre la recommandation A de l'agent) : le **Sanctuaire de l'Aube** (palier 0) coûte **250 bois**, fait **3 × 3 cases (12 m)**, se bâtit en **30 s** par un Paysan, **1 500 PV** ; les fermes dans son **rayon de 30 m** produisent **+15 % de nourriture**. Valeurs de table, à régler à l'essai ; le bâtiment se pose d'abord, l'effet sur les fermes (un rayon) est un second pas. *Liturgie* et *Bénédiction des armes* s'y cherchent (D583). Écartés : A (150 bois, 2 × 2 cases, 20 s, 1 000 PV, rayon 20 m, +20 %). Précise D67 et D390. Journal : `TechnologiesInProgress.md`.

**D1009** (Rempart béni : peut-on le faire maintenant, ou faut-il attendre la suite des fortifications, précise D85, D686, D944 ; 2026-12-01, `Q-ecarts-docs-1201` question 19, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **A** : le faire maintenant sur les murs existants ; longueur protégée, durée, coût en Honneur et recharge te seront proposés avant le code. L'Aube a un pouvoir au palier 1 pour tenir une brèche, à revoir quand les remparts arriveront. Recommandation suivie : A, parce que les murs à protéger existent déjà et que l'Aube n'a toujours pas de pouvoir au palier 1.

**D1010** (Défi du Chevalier : le bouton doit-il aussi rediriger 100 % des dégâts des alliés vers le Chevalier, précise D19, D687, D865, D919 ; 2026-12-01, `Q-ecarts-docs-1201` question 20, option B) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **B** : provocation et 100 % des dégâts des alliés à 8 m ou moins pendant 8 s, héros exclus (D687). Très protecteur, mais le Chevalier peut mourir vite sans soin ; l'effet demande du C++ et un réglage en essai. Recommandation suivie : B, parce que c'est l'effet prévu par D687 et que la question de D919 ne demandait pas de le retirer ; à confirmer en essai, car le Chevalier peut mourir vite.

## Avancement

### Notes de la file

- - (FARAMIR-1128d 2026-11-28) file Faramir sans C++ vide ; LOT C++ Aube A5e (doc prioritaire ordre 4) : champ Index dans FHOLRelayBoardState + RelayStep / StepForRelay (HOLRelayBoard.h/.cpp, HOLRelaySubsystem.cpp:244), puis branchement de HOLHonorSources::ApplyHoldPoint dans HOLRelayBoardScript.as (gauge via AHOLGameState GetFactionResource / SetFactionResource) ; valeurs HoldPressureSteps / HoldGain a choisir (D345, defaut 0 = coupe) ; journal AubeInProgress.md

### Historique encore ouvert

- ELROND-1435a (2026-11-29 14:45-15:1x, worktree Elrond, branche spec-voie-1435 depuis main 0159b14, sans C++) : bouton de specialisation absent hors Aube corrige (rouge cc8c533 VU 15:04 2542/2543, correctif e765f11, vert a confirmer par after_commit) ; ReadView deja rempli (specialization_slot PASS) ; ligne 61 close par verification ; reste : scenario Templiers. Rapport Docs\Rapports\ELROND-1435a.md.
- ARWEN-1435d (2026-11-29 15:42-15:58, worktree Arwen, essais-1435, sans C++) : ai_knight_defi rejoue cache PASS (BUG trouve : aube-faramir-1435 7207f60 ne compile pas, saut de ligne avale dans HOLDawnPowers.as:22, correctif e2ff3e7 a reporter sur la branche) ; fiche E-gather_follow LOGIQUE SEULEMENT (sw0/sw1 PASS N=1, non concluant, tour absente des PNG) ; rapport Docs\Rapports\ARWEN-1435d.md
- FARAMIR-1128a (2026-11-28 10:1x, worktree HeroesOfLiberty-Faramir, branche knight-challenge-btn-1127m, C++ NON COMPILE) : Defi du Chevalier deja fait (4395036) ; eb40e2e : face Research via le script, CheckResearchAt retire (G-5b termine cote code) ; reste build + quick_check tests + forge_lignes
- FARAMIR-1128c (2026-11-28 10:4x, worktree HeroesOfLiberty-Faramir, branche knight-challenge-btn-1127m, sans C++) : commentaires Defi = Q deja faits (36dc797), .h:54 reste au lot C++ ; sync_worktrees : branche PRETE sautee seulement si ahead>0 verifie par git (rouge bc1a66c, correctif e3ccbd7, test PASS)
- FARAMIR-0937 (2026-12-09 09:3x, aube-1520 @ 6037d8c1, C++ vert, after_commit PASS 2762/2762) : Defi du Chevalier (100 % redirige) compile et teste ; Sceau du Moine commun a 0 par defaut ; suivant : essai en partie du Defi, essai Moine Templiers sans case Sceau, integration de aube-1520
- FARAMIR-1016 (2026-12-09 10:2x, aube-1520 @ a60308fa, sans C++) : essai du Defi du Chevalier VU A L ECRAN (knight_defi_redirect, W, 100 % redirige, fiche E-knight_defi_redirect.md) ; question texte D923 (case 4 -> 8, W) : Retours\Q-defi-chevalier-texte-d923.md ; suivant : integration de aube-1520
- 2026-11-28 13:5x GALADRIEL-1329a (dawn-honor-sources-1127m, sans C++ pour (a)) : (a) FAIT : merge main 0d5fe35 (CSV : Citadelle + Fosse/Autel gardes), tables regenerees 4f8e8d6 (rouge VU 13:48 2486/2490), Test_CGTables + Test_CGSWTableCellsUnique reparés d15bd52 (2488/2490) ; RESTE : les 2 tests C++ (MigrationKeepsEveryType, RealChain) = GALADRIEL-1329b ; (b) cout du Guerrier damne en script = C++ (GetCost n a aucun crochet de cout), au lot C++

### En tête de file (Galadriel, `Auto_Journey_File.md`)

- Aube, règles pures A5 (a à e) et A10 : dans main ; branchement et valeurs D345 à vérifier

## Tâches

- [x] {prio:60 wt:Faramir} (C++ fait + COMPILE ET VERT, FARAMIR-0937 2026-12-09 09:35, aube-1520 @ 6037d8c1 ; rouge c055ff17, fix 63499df3 ; after_commit PASS build 17 s, tests 2762/2762) Defi du Chevalier actif : provocation ET 100 % des degats des allies a 8 m ou moins redirige vers le Chevalier pendant 8 s, heros exclus. -> Docs/GDD/Factions/OrdreDeLAube.md
- [x] {prio:60 wt:Faramir} (essai VU A L ECRAN, D1010, FARAMIR-1016 2026-12-09 10:2x, aube-1520 @ a60308fa) Defi du Chevalier actif : scenario knight_defi_redirect, touche W, 100 % redirige (3 x 8, Chevalier 155 -> 131 PV) ; fiche Retours\E-knight_defi_redirect.md ; reste a juger en partie : le Chevalier peut mourir vite. -> Docs/GDD/Factions/OrdreDeLAube.md
- [ ] {prio:61 wt:Faramir} (texte, D923/D997) corriger la case et la touche du Defi dans ChevalierEtMoine.md:36 (case 4, touche T) et 22_RepriseDeLaReview.md:874 (case 4 touche Q) : code = case 8, touche W ; question Retours\Q-defi-chevalier-texte-d923.md. -> Docs/GDD/Factions/OrdreDeLAube.md
- [ ] {prio:60 wt:libre} (script, C++ si une liaison manque, Aube, D1009 ; `Q-ecarts-docs-1201` question 19) Rempart béni sur les murs existants ; proposer d'abord à l'utilisateur la longueur protégée, la durée, le coût en Honneur et la recharge. Test rouge d'abord.

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [AubeInProgress.md](../../../Docs/Archive/Journaux/AubeInProgress.md).

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E08, D85, D686, D944) : QUESTION POSÉE. D686 fait attendre Rempart béni jusqu'au « dossier des fortifications », sans nommer d'étape. L'ancien journal des fortifications (FortificationsInProgress.md:185) le lie à F10 et F12, mais ce n'est pas une réponse de l'utilisateur. Dans les données, la palissade, sa porte, le mur de pierre et la tour de bois existent ; la porte et les tours de pierre n'ont pas de ligne, et les remparts praticables (F12) sont encore une tâche ouverte (prio 251). D944 ne débloque que le Bastion de l'Aube. Le livre de pouvoirs (HOLDawnPowers.as) n'a que la Lumière sacrée, plus les Renforts derrière un réglage ; seuls deux textes de talents citent Rempart béni (HOLTalentNames.as:82 et 100), et aucune tâche ouverte ne le demande.
- 2026-12-01, vérification d'un écart entre les textes et le jeu (E09, D19, D687, D865, D919) : QUESTION POSÉE. Le jeu ne fait que provoquer : CastKnightChallenge écrit la fin et le rayon du Défi (HOLUnitSubsystem.cpp:1155), lus pour choisir la cible (HOLCombatProcessor.cpp:2187 et 2208). GetDamageRedirect (HOLCombatProcessor.cpp:730-760) ne lit jamais ChallengeEndStep et garde les 30 % du passif. D687 (2) demande aussi la redirection totale, et la recommandation retenue en D865 citait « l'actif à 100 % sur 8 m ». D919 dit « provocation seule », mais sa fiche Q-chevalier-defi-effet demandait seulement ce que subit un ennemi défié (provocation ou ralentissement) ; aucune réponse trouvée ne parle ensuite de la redirection, ni D922, ni D923, ni D946.
- 2026-12-08 12:4x FARAMIR-1241 (aube-1520) : Défi du Chevalier actif, 100 % redirigé. Existait : provocation (IsChallengedBy, ChallengeEndStep/RadiusCm) et la redirection passive 30 % (HOLDamageRedirectRules, D864/D865). Ajouté : FKnight::bChallenging + ChallengeRadiusCm, un Chevalier en défi prend ActiveChallengePercent (100) et passe avant un Chevalier passif plus proche ; HOLCombatProcessor::RedirectStepIndex. Tests : DamageRedirect.ChallengeChain (vraie chaîne, rouge c055ff17 PAS VU à l exécution : file de build occupée, le rouge est par lecture), DamageRedirect.ChallengeRules. Correctif 63499df3. Build + after_commit lancés ; résultat dans le rapport FARAMIR-1241.
- 2026-12-09 09:3x FARAMIR-0937 (aube-1520, C++) : after_commit.ps1 sur 6037d8c1 = PASS build 17 s, tests 2762/2762 (1er essai : FAIL build exit -1 en 10 s sans erreur, probable collision de file, relance OK) ; le Defi du Chevalier (c055ff17 test, 63499df3 correctif) est donc compile et vert. RESTE : essai en partie du Defi, integration de aube-1520.
- 2026-12-09 10:2x FARAMIR-1016 (aube-1520 @ a60308fa, sans C++) : essai knight_defi_redirect. preflight PASS 26 s ; play.ps1 -Hidden -Root Faramir : journal Knight challenge cast, puis 3 x 'Combat: redirect to #13 VirtuousKnight takes 8' (147, 139, 131 PV), Sanity OK ; 2 PNG OUVERTS et VUS (anneau blanc puis jaune, Chevalier 155 -> 131, case W grisee Defi 44 s, 3 Lanciers rouges sur l allie). GESTE reel (W par hol.UI.Key), SON non entendu ; fiche Retours\E-knight_defi_redirect.md. Ecart de texte : D923 dit case 4 (T / Q), le code a GetKnightChallengeCell()=8 (W, D997) : Retours\Q-defi-chevalier-texte-d923.md. RESTE : barre de l allie non lue, fin du Defi a 8 s non jouee, integration de aube-1520.
