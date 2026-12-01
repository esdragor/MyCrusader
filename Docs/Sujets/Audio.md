# Audio

[GDD](../../GDD.md) > Audio

> **Source unique** du suivi de ce sujet hors GDD : avancement, tâches et journal s'écrivent ICI, dans la copie principale.

## Décisions

**D676** (AU-Q1 = A, AU-Q3 = A, § 15 Audio, réponses de l'utilisateur du 2026-11-04) : **la musique du prototype vient de pistes CC0** (ni ElevenLabs Music, ni musique au prototype), choisies à l'oreille parmi des échantillons ; remplaçables après le prototype. **Les sons qui manquent** (arcs, chevaux, foules, volcan, ambiances) viennent du bundle Sonniss, rangé hors dépôt dans `C:\Users\baudo\Documents\MyCrusader_Audio\Sonniss\<année>` ; seuls les sons utilisés entrent dans le jeu.

**D736** (Audio A2b, § 19, réponse de l'utilisateur du 2026-11-05 soir) : **les 79 sons Kenney importés (`.ogg` en `SW_<nom>`, classe `SC_Effects`, 1,89 Mo, CC0) sont commités dans le dépôt** (`Content/Audio/Kenney/`) ; sons provisoires, l'utilisateur valide à l'écoute. Écarté : les régénérer par machine. Dossier : `AudioInProgress.md`.

**D742** (§ 17.2, essais, réponse du 2026-11-07 à `Q-scenario-panel-covers-world`) : **option B : deux lignes `panel hide` / `panel show` autour des captures des scénarios** dont le panneau recouvre le monde (`ai_evolving` fait). **D743** (§ audio, réponse du 2026-11-07) : **sons de sélection des bâtiments : Bois = F (`s_wood_door`), Sacré = H (`s_sacred_book`), gain ×2 à ×3 (250 % codé, à écouter : écrêtage possible), Pierre et Métal refaits (dix nouveaux candidats doux chacun), Pièces : réutiliser le son d'achat.** **D744** (réponse du 2026-11-08 à `Q-audio-market-select`) : **option A : `handleCoins` devient le son de SÉLECTION du Marché et l'achat / vente se tait** (`Alert.Trade` muet). Câblage C++ : Audio B5 (`c763c6e`, branche `galadriel-tab`).

> Note de lecture (découpage des docs, D742) : D742 (panneau caché pendant les captures) est une règle des scénarios d'essai, D743 et D744 portent sur l'audio ; dans D743, « dix nouveaux candidats » pour Pierre et Métal est périmé : D798 a choisi un son par bâtiment (Atelier de siège, Forum, Forge), puis D832 et D834 ont choisi ceux de la Caserne, du Champ de tir et de l'Écurie ; Bois, Sacré et D744 restent valables.

**D798** (Audio des bâtiments, 2026-11-14, écoute de l'utilisateur sur `audio_compare_buildings_stone` et `_metal`, 3e tour) : **retenus** : Atelier de siège = **Building.Stone A** ; Forum (Centre principal) = **Building.Metal B** ; Forge = **Building.Stone G**. Le reste des candidats n'est « pas intéressant ». **À chercher ensuite** (tour 4, sons nouveaux et non des variantes de pierre / métal) : des **voix** pour la Caserne, des **tirs** (arcs / armes à distance) pour le Champ de tir, un **cheval** pour l'Écurie. Journal : `AudioBuildingsInProgress.md`.

> Note de lecture (découpage des docs, D798) : Périmé : « À chercher ensuite » (tour 4). Le tour 4 est rejeté (D801) ; Caserne et Champ de tir sont élus par D832 (la Caserne sans voix), l'Écurie par D834. Les trois sons retenus ici restent valables.

**D801** (Audio des bâtiments, tour 4, 2026-11-14, écoute de l'utilisateur) : le tour 4 de sons synthétiques est **rejeté** : Caserne (voix) : « horrible, distordu, loin d'un homme qui s'entraîne dans un camp » ; Champ de tir (tirs) : « soit des tirs de vaisseau spatial, soit des notes aléatoires » (note : l'utilisateur a écrit `audio_compare_buildings_barracks` pour ce retour, à confirmer : Champ de tir probable) ; Écurie (cheval) : « il y a de l'idée mais c'est en mode jeu vidéo d'arcade et pas fantasy ». **Piste retenue : l'Écurie** (le cheval) a une idée à garder ; Caserne et Champ de tir : sons à refaire, plus naturels, ancrés dans la fantasy médiévale (pas de synthèse « bip »). Journal : `AudioBuildingsInProgress.md`.

> Note de lecture (découpage des docs, D801) : Périmé : les sons à refaire sont choisis (Caserne et Champ de tir : D832 ; Écurie : D834). Reste valable : des sons naturels, ancrés dans la fantasy médiévale, sans synthèse « bip » ; D826 ajoute : aucun cri de douleur.

**D805** (Audio des bâtiments, tour 5, licences du cheval, 2026-11-15, réponse à `Q-audio-licences-tour5`) : **A** : les 8 sons de cheval de la Red Library (archive.org marqué CC0, marquage qui n'est pas celui de l'auteur) sont **gardés pour l'écoute** des 10 lettres de l'Écurie ; si une lettre A-H est élue, on cherche un enregistrement CC0 sûr qui lui ressemble avant de publier ; **aucune publication avant l'élection** (rien n'a changé : `Building.Stable` de `HOLAudioCandidates.as`). Crédits CC-BY 3.0 à prévoir si élus : Champ de tir H (copyc4t) et J (spookymodem). Journal : `AudioBuildingsInProgress.md`.

> Note de lecture (découpage des docs, D805) : Périmé : l'écoute des 10 lettres est finie (D826 élit la sorte de son de la lettre G, D834 le son final de l'Écurie) ; les crédits CC-BY 3.0 de H et J du Champ de tir ne sont pas à prévoir (non élus : D826, D832). Reste valable : un enregistrement CC0 sûr avant de publier si une lettre A-H de l'Écurie est élue.

**D826** (Audio des bâtiments, tour 5, D801, D805, 2026-11-16, écoute de l'utilisateur) : **Caserne : aucune lettre** : « ce sont des cris de douleur, et de mauvaise qualité » : le tour 6 de la Caserne ne doit contenir **aucun cri de douleur ni grognement de blessé** (D801 : des hommes qui s'entraînent dans un camp). **Champ de tir : G** (`s_shot5_bow`, tir d'arc) et **Écurie : G** (`s_horse5_vocal_b`, ébrouement + voix de cheval) : **la sorte de son est élue**, mais l'enregistrement donné est « de mauvaise qualité » : il faut une **version propre** du même son (meilleure source, ou un traitement moins destructeur que la coupe à 0,6-0,8 s et le passe-bas ≤ 800 Hz du tour 5), à réécouter avant d'entrer dans `HOLAudioTable.as`. Rien n'est élu dans la table à ce stade. Journal : `AudioBuildingsInProgress.md`.

> Note de lecture (découpage des docs, D826) : Périmé : « Rien n'est élu dans la table à ce stade » et le tour 6 à faire. Caserne et Champ de tir sont élus par D832, l'Écurie par D834 (l'ébrouement seul, sans la voix de cheval). Reste valable : aucun cri de douleur ni grognement de blessé pour la Caserne, un enregistrement propre.

**D832** (Audio des bâtiments, tour 6, D801, D826, 2026-11-16 16:5x, écoute de l'utilisateur) : son de sélection du **Champ de tir = B** du tour 6 (tir d'arc G du tour 5, version propre sans filtre) ; **Caserne = A** du tour 6 (une lame tirée, sans voix) ; **Écurie = B** du tour 6 MAIS seulement l'ébrouement (« pfff ») de la fin, SANS le hennissement du début (à couper, puis réécoute par l'utilisateur).

> Note de lecture (découpage des docs, D832) : Périmé : la coupe et la réécoute demandées pour l'Écurie sont faites ; D834 fixe son son (s_horse6_snort). Champ de tir = B et Caserne = A restent valables.

**D834** (Audio des bâtiments, D832, 2026-11-16 17:2x, réécoute de l'utilisateur) : son de sélection de l'**Écurie = s_horse6_snort** (le B du tour 6 coupé à 0,48 s : seulement l'ébrouement « pfff » de la fin, 0,94 s, sans le hennissement).

> Note de lecture (D834) : révisée par D967 : `s_horse6_snort` est à supprimer au prochain Auto_Journey.

**D967** (Audio, son de l'Écurie et licences, révise D834, précise D805 ; réponse de l'utilisateur, 2026-12-01) : réponse de l'utilisateur, citation : « marque de supprimer s_horse6_snort au prochain auto_journey et de faire attention a la licence ». **`s_horse6_snort` est supprimé du jeu au prochain Auto_Journey.** **Licence : y faire attention** ; lecture de la session, pas une citation : un son n'entre dans le jeu que si sa licence est vérifiée chez son auteur et permet de le publier, avec la source, l'auteur et la licence notés ; un CC0 annoncé par un site qui n'est pas l'auteur ne suffit pas (D805), et dans le doute le son n'entre pas. **Non dit, à demander à l'utilisateur** : le son de remplacement (défaut : Écurie muette en attendant) et quoi faire de la version 0.4.3 déjà publiée. Tâche de priorité 10 de ce document.

## Avancement

- À VÉRIFIER (découpage des docs, rien changé ; D805, D834) : Licence du son de l'Écurie : D805 demande un enregistrement CC0 sûr avant de publier si une lettre A-H est élue ; D834 élit `s_horse6_snort`, coupé dans le même enregistrement Red Library (`rl_snort_vocal.flac`, lettre G du tour 5, `make_round6_candidates.py`), sans dire si D805 est levée. Vérifié : `SW_s_horse6_snort.uasset` (ff668a90, 2026-11-20) est dans le code `ff48d76` de la version 0.4.3 publiée le 2026-11-24, qui empaquette tout `/Game/Audio` ; aucun remplacement ni accord trouvé dans les documents, les journaux audio et les retours archivés. Non vérifié : le contenu du paquet 0.4.3 lui-même, la licence réelle et un accord donné seulement dans une conversation. DÉCIDÉ (D967, 2026-12-01) : le son est supprimé au prochain Auto_Journey (tâche de priorité 10) ; VÉRIFIÉ le 2026-12-01 (nom dans les `.utoc`) : le son est dans la 0.4.3 ET dans la 0.4.4, proposée aux joueurs ; le CC0 n'est annoncé que par la personne qui a numérisé les bandes ; `s_shot6_bow_full` et `s_barr6_draw_a`, aussi dans ces deux versions, sont à vérifier. Détail : `Docs/Rapports/SONS-LICENCES-1201.md`. Reste à demander : que faire de ces deux versions.

### Sons

- Audio : A0 à A2 avancés ; ordres, sélection et alertes (côté C++), puis A3 : à vérifier dans le journal archivé

## Tâches

- [ ] {prio:10 wt:libre} (script + données, sans C++, Audio, D967, D805, PRIORITÉ : prochain Auto_Journey, avant toute nouvelle version publiée) supprimer `s_horse6_snort` du jeu : `Select.BuildingStable` (`Script/Audio/HOLAudioTable.as:181-182`), candidats (`HOLAudioCandidates.as:73` et `:100`) et l'asset `SW_s_horse6_snort`, après une recherche de toutes ses références ; test rouge d'abord (`HOLAudioElected_Test.as`). Défaut : Écurie muette en attendant un son à licence sûre, et sa ligne dans `Placeholders.txt` (ligne « Sons de selection des batiments », en retard : Caserne et Champ de tir ont un son depuis D832). LICENCE : vérifier aussi `s_horse6_vocal_full` et tout autre son venu de la Red Library, dans le jeu ou parmi les candidats ; pour chaque son ajouté, noter la source, l'auteur et la licence vérifiée chez l'auteur ; dans le doute, ne pas l'ajouter (D967). Contrôler que le paquet ne contient plus ce son, et ne pas publier avant. Versions 0.4.3 et 0.4.4 déjà publiées (la 0.4.4 est celle proposée aux joueurs) : `Docs/Rapports/SONS-LICENCES-1201.md` ; c'est à l'utilisateur de choisir, ne rien retirer sans son accord. AUSSI, avant cette version : vérifier ou remplacer `s_shot6_bow_full` (Champ de tir) et `s_barr6_draw_a` (Caserne), licence non prouvée, et ne pas faire de paquet depuis Arwen ou Galadriel tant que leurs candidats Red Library (`Content/Audio/Candidates`, cachés à git) y sont.


## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [AudioBuildingsInProgress.md](../../Docs/Archive/Journaux/AudioBuildingsInProgress.md).
Ancien journal (archivé tel quel) : [AudioInProgress.md](../../Docs/Archive/Journaux/AudioInProgress.md).
