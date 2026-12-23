# Protocole du gestionnaire de salons (HOLManager)

Contrat entre le **gestionnaire** (`Manager/HOLManager`, C#, toujours allumé sur le PC hôte), le **jeu des joueurs**
(R4, `UHOLManagerClient`) et le **serveur de partie Unreal** (R3, `HeroesOfLibertyServer.exe`). Chantier M6, étape
R2.2 ; décisions M6-Q1 à M6-Q9 de `NetPlaytestInProgress.md`.

**Version du protocole : 1.** Toute modification incompatible (route retirée, champ renommé ou de sens changé) passe
à 2 ; un champ ajouté ne la change pas (les deux côtés ignorent les champs inconnus), une route ajoutée non plus
(`back`, M6-Q15 : un serveur qui l'appelle chez un gestionnaire plus ancien reçoit 404 et continue).

## Choix ouverts (à faire valider par l'utilisateur)

1. **Port du gestionnaire : 7700** (TCP, toutes les adresses, donc joignable par Tailscale) ; serveurs de partie
   **7777 et suivants**. Le pare-feu de Windows demandera l'autorisation au premier lancement.
2. **Version du jeu servie** : `GameVersion` de la configuration, sinon lue dans `version.txt` à côté du
   `HeroesOfLibertyServer.exe` que le gestionnaire lance, ou dans `HeroesOfLiberty\Version.txt` sous lui (là où
   `package.ps1` l'écrit, R1.7, et où le serveur le lit). Pas de fichier → version `"dev"`, et seul un client `"dev"`
   entre. **Un serveur par version (D481)** : cette version n'est que celle **de départ** ; dès qu'une version est
   publiée (`latest.txt` du dossier des versions, `VersionsDir`, avec son dossier `<v>\`), **chaque nouveau salon
   prend la dernière publiée, lue à sa création**, et la garde toute sa vie. Un client entre dans un salon seulement
   s'il a **la version de ce salon** (sinon `version_mismatch`) ; `GET /status` donne la dernière (celle qu'aurait un
   nouveau salon). Publier ne coupe donc ni les salons ni les parties en cours : ils finissent sur leur version.
3. **Le joueur garde l'emplacement reçu à l'entrée** (premier emplacement ouvert) : pas de route pour changer
   d'emplacement (= position de départ) dans cette version ; « ma ligne » = couleur, équipe, faction.
4. **« Prêt » remis à zéro** : un changement de **ma** ligne remet **mon** « Prêt » à zéro ; un changement du chef
   (carte, options, emplacement ouvert / fermé) remet **tous** les « Prêt » à zéro. Le chef doit lui aussi être
   « Prêt » avant « Lancer ».
5. **IA au salon** (IA0.6) : un emplacement est ouvert, fermé, tenu par un joueur ou par une **IA** mise par le chef
   (niveau Normal). Une IA compte dans les 2 joueurs qu'il faut pour « Lancer » (Q3 = A : le chef seul avec une IA
   lance) ; elle n'a pas de « Prêt ». Les emplacements ouverts restés vides au lancement sont **fermés** dans
   `match.json`. Au retour de la partie, les IA restent à leur place avec leur ligne.
6. **Retour au salon après la partie** (M6-Q7, R2.11, D2) : après `finished`, le salon repasse `lobby` avec ses
   réglages mais **sans les joueurs de la partie** : aucune ligne ni aucun nom ne leur est réservé, personne n'est
   attendu ; « Retour au salon » n'est qu'un raccourci pour `POST /join` sous le même nom (refusé comme tout `join` :
   `name_taken`, `lobby_full`, `lobby_not_found`, `lobby_in_game` ; le client revient alors à la liste avec le message
   en rouge, R4.9). **Chef** (M6-Q14) : le chef de la partie **reste chef** tant qu'il n'est pas revenu (`leader` donne
   son nom) ; pendant son absence, personne d'autre ne règle ni ne lance (`not_leader`) ; revenu par `join` (s'il y a
   une place), il reprend la main. Le premier revenu devient chef seulement si le salon est plein sans lui, s'il a
   quitté le serveur de la partie (`left`) ou si ce serveur s'est arrêté, sans être revenu dans les **30 s** (le temps
   de « Retour au salon », qui quitte le serveur avant le `join`). Le chef peut relancer sans attendre les autres. Le salon, même vide,
   reste tant que le serveur de sa partie finie tourne. **Serveur arrêté sans `finished`** (`server_stopped`) : chaque
   joueur de la partie **garde sa ligne** (emplacement, couleur, équipe) et les réglages restent ; pendant **2 min**, il
   n'est **pas retiré par le silence** et **son nom lui est réservé** : `POST /join` avec ce nom reprend sa ligne avec
   un **nouveau jeton** (l'ancien ne vaut plus). Il est « revenu » à son premier appel avec un jeton ou à ce `join`.
   **Chef** : l'ancien chef s'il est revenu, sinon le premier revenu. Passé 2 min, la règle des 5 s reprend : ceux qui
   ne sont pas revenus (ou se sont tus) sont retirés et libèrent leur place. Voir « Retour au salon » plus bas.
7. **Routes du serveur Unreal acceptées seulement depuis la machine elle-même** (`127.0.0.1`) : un client ne peut pas
   se faire passer pour un serveur.
8. **Noms** : 1 à 16 caractères, lettres (accents compris), chiffres, espace, `-`, `_` ; comparés sans tenir compte de
   la casse ; noms de salon : 1 à 24 caractères, mêmes règles plus `'`. Les espaces autour du nom sont retirés avant
   la vérification (un nom fait seulement d'espaces est refusé) ; les caractères sont comptés en forme composée
   (`é` = 1).
9. **État `starting`** entre « Lancer » et « le serveur écoute » (quelques secondes) : la liste l'affiche « en
   partie » sans minutes.

## Généralités

- Adresse : `http://<adresse du PC hôte>:7700`, lue par le jeu dans `servers.json` (M6-Q5). Pas de HTTPS. Depuis D482, les amis passent par la redirection de ports et la clé d'accès ; avant, Tailscale
  chiffrait le trafic.
- Corps des requêtes et des réponses en **JSON UTF-8**, noms de champs en `camelCase`. Pas de WebSocket : les clients
  **lisent** l'état (2 fois par seconde dans un salon).
- Un joueur dans un salon est identifié par un **jeton** (`token`) rendu à l'entrée, renvoyé ensuite dans l'en-tête
  **`X-Player-Token`**. Pourquoi un jeton plutôt que le nom : c'est simple (une chaîne tirée au hasard, gardée par le
  client le temps du salon), cela ne dépend pas d'un nom qu'un autre client pourrait taper par erreur, et cela
  distingue deux entrées successives du même nom. Ce **n'est pas un secret** ni un mot de passe : pas de compte, pas
  de chiffrement ; c'est la **clé d'accès** (L11, D482) qui décide qui peut joindre le PC, et non plus Tailscale.
- Identifiants : `lobbyId` (ex. `"L7"`), `matchId` (ex. `"M20261023-153012-3"` : `M`, date et heure UTC du
  lancement, numéro d'ordre), `token` (32 caractères
  hexadécimaux). Les jetons et identifiants ne sont valables que tant que le gestionnaire tourne.

### Erreurs

Toute erreur rend un code HTTP et ce corps :

```json
{ "error": "lobby_full", "message": "The lobby is full (8 players)." }
```

`error` est un code stable : **le jeu choisit le texte affiché (fr / en / ja) d'après ce code** ; `message` (anglais)
sert au journal. Un code inconnu du jeu → message générique avec le `message` brut.

| `error` | HTTP | Quand |
|---|---|---|
| `bad_request` | 400 | JSON illégal, champ manquant ou hors bornes (couleur, équipe, index d'emplacement, carte inconnue) |
| `invalid_name` | 400 | nom de joueur ou de salon hors des règles |
| `version_mismatch` | 409 | `gameVersion` du client ≠ version servie ; `message` donne les deux |
| `protocol_mismatch` | 409 | (réservé) le client demande une version du protocole que le gestionnaire ne parle pas |
| `lobby_not_found` | 404 | salon inconnu ou supprimé (vide) |
| `not_in_lobby` | 403 | jeton absent, inconnu, ou joueur retiré (5 s sans lecture, « Quitter ») |
| `lobby_full` | 409 | plus d'emplacement ouvert libre |
| `name_taken` | 409 | nom déjà tenu par un joueur du salon (sauf le retour d'un joueur de la partie, choix 6) |
| `lobby_in_game` | 409 | entrée refusée : partie en cours (« Regarder » reste possible) |
| `color_taken` | 409 | couleur déjà prise par un autre joueur du salon (premier arrivé, M6-Q3) |
| `not_leader` | 403 | réglage ou « Lancer » demandé par un autre que le chef |
| `slot_taken` | 409 | ouvrir ou fermer un emplacement tenu par un joueur ; carte de moins d'emplacements que ceux tenus |
| `not_all_ready` | 409 | « Lancer » alors qu'un joueur n'est pas « Prêt » |
| `not_enough_players` | 409 | « Lancer » seul dans le salon, sans IA (2 joueurs ou IA au moins) |
| `max_servers` | 503 | « Lancer » alors que le maximum de serveurs de partie tourne déjà (M6-Q6) |
| `server_start_failed` | 500 | l'exécutable du serveur est introuvable ou n'a pas démarré |
| `no_match` | 409 | « Regarder » un salon qui n'est pas en partie |
| `not_local` | 403 | route du serveur Unreal appelée depuis une autre machine |
| `match_not_found` | 404 | `matchId` inconnu ou oublié (serveur arrêté) (route du serveur Unreal) |
| `bad_key` | 401 | clé d'accès absente ou fausse (en-tête `X-HOL-Key`, voir « Clé d'accès (L11) ») |

Un corps JSON illégal (syntaxe, type de champ faux) est un `bad_request` **vérifié avant tout le reste** ; l'ordre des
vérifications donné pour chaque route vaut pour un JSON légal.

« **Le serveur de la partie s'est arrêté** » n'est pas une réponse à une requête : c'est un **avis** dans l'état du
salon (`notice: "server_stopped"`, voir plus bas).

### Clé d'accès (L11)

Le gestionnaire exposé à Internet (redirection de ports de la box) ne sert que les lanceurs et les jeux du kit des
amis. `protocolVersion` ne change pas : **sans clé, tout est ouvert comme avant** (développement).

- **Clé** : `access_key.txt` à côté de `HOLManager.exe` (réglage `AccessKeyFile`, chemin relatif au dossier du
  gestionnaire), lue au démarrage et rognée ; fichier absent ou vide → pas de clé. Le journal dit « access key: on »
  ou « off », jamais la clé. `Tools/Package/make_kit.ps1` la crée si elle manque (32 octets aléatoires en base64url
  sans `=`) et l'écrit dans le `servers.json` du kit.
- **`servers.json`** : champ facultatif `"key"` par serveur : `{ "servers": [ { "name", "url", "key" } ] }`.
- **HTTP** : avec une clé, **toute requête** (toutes les routes, même inconnues) porte l'en-tête **`X-HOL-Key: <clé>`**
  (le lanceur et le jeu ne l'envoient qu'à l'adresse de leur `servers.json`) ; absente ou fausse (comparaison à
  temps constant) → **401** `{ "error": "bad_key", "message": … }`, avant toute autre vérification.
- **Exemption** : les requêtes venant du bouclage (`127.0.0.0/8`, `::1`, IPv4 en IPv6 `::ffff:127.0.0.1`) passent
  sans en-tête : serveurs de partie lancés par le gestionnaire, essais locaux.
- **Serveur de partie** : le gestionnaire ajoute **`-HOLAccessKey=<clé>`** à sa ligne de commande (voir « Routes du
  serveur Unreal ») ; le client ajoute l'option d'URL **`HOLKey=<clé>`** (encodée) à sa connexion
  (`UHOLLocalPlayer::GetGameLoginOptions`) et `PreLogin` refuse sans elle (« Access key mismatch ») si le serveur en
  a une.
## Routes du jeu (clients)

### `GET /status`

État du gestionnaire ; premier appel du jeu (écran Multijoueur), aussi utile pour vérifier à la main qu'il tourne.

```json
{ "protocolVersion": 1, "gameVersion": "2026-10-23-b4a8c8c", "lobbies": 2, "servers": 1, "maxServers": 2 }
```

### `GET /lobbies` — liste des salons

```json
{
  "lobbies": [
    { "id": "L7", "name": "Salon de Bob", "map": "Plain", "size": "Large", "players": 3, "maxPlayers": 8, "state": "lobby",
      "minutes": null, "canJoin": true, "canWatch": false, "away": [], "gameVersion": "2026-10-23-b4a8c8c" },
    { "id": "L8", "name": "2v2", "map": "Plain", "size": "Medium", "players": 4, "maxPlayers": 4, "state": "in_game",
      "minutes": 12, "canJoin": false, "canWatch": true, "away": ["Bob"], "gameVersion": "2026-10-23-b4a8c8c" }
  ]
}
```

- `state` : `"lobby"` (au salon), `"starting"` (serveur lancé, pas encore à l'écoute), `"in_game"` (en partie).
- `minutes` : minutes de partie écoulées depuis « partie lancée » (entier, arrondi vers le bas) ; `0` en partie avant
  « partie lancée » (`started`) ; `null` hors de `in_game` (`starting` compris).
- `map`, `size` : carte et taille du salon (TC3), affichées « Plaine — Grande » ; `size` vaut `""` pour une carte sans
  tailles.
- `maxPlayers` : emplacements **ouverts ou tenus** (le chef en ferme pour une partie à 4 ; ceux au-delà des places de
  la taille sont fermés : Petite → 2 au plus).
- `canJoin` : au salon et pas plein. `canWatch` : en partie (`"in_game"`).
- `spectators`, `canSpectate` (SP1, ajoutés à la version 1 : un client les ignore s'ils sont absents) : le nombre de
  spectateurs du salon (hors de `players`) ; `canSpectate` vaut `true` dès que le salon est au salon (`"lobby"`), **plein ou non**
  (un spectateur ne prend pas d'emplacement).
- `gameVersion` (D481, ajouté à la version 1) : la version du salon ; un client d'une autre version y est refusé
  (`version_mismatch`).
- `away` (R7.6, ajouté à la version 1 : un client l'ignore s'il est absent) : en partie, les joueurs de la partie
  **partis de son serveur et pas revenus** (`left` sans `back`) depuis moins de **180 s** (la fenêtre de R7, après
  laquelle le serveur déclare leur emplacement vaincu), sous leur nom dans la partie (`match.json`), triés ; `[]` hors
  de `in_game`. Le client montre « Revenir » au lieu de « Regarder » si son nom (comparé comme au choix 8) y est, et se
  connecte alors comme au démarrage (`?Name=<nom>&Version=…`, port de `GET /watch`). Un joueur encore connecté n'y
  est pas ; un départ avant `started` non plus (le serveur n'envoie pas `left` avant).

### `POST /lobbies` — créer un salon

Crée le salon **et y entre** : le créateur est chef (pas de salon vide).

```json
{ "name": "Salon de Bob", "playerName": "Bob", "gameVersion": "2026-10-23-b4a8c8c" }
```

Réponse `201` : la même que l'entrée (ci-dessous). Réglages de départ : carte par défaut du gestionnaire (`Plain`),
taille **`Large`** (Grande, 8 places, TC3), « Équipes ensemble » cochée, 8 emplacements ouverts, options désactivées.
Le salon prend la version servie à ce moment (la dernière publiée, D481) ; `gameVersion` doit être celle-là. Erreurs :
`invalid_name`, `version_mismatch`, `bad_request`.

### `POST /lobbies/{lobbyId}/join` — entrer avec un nom

```json
{ "playerName": "Alice", "gameVersion": "2026-10-23-b4a8c8c" }
```

Réponse `200` :

```json
{ "token": "9f2c4e0b7a3d4c1e8b6f5a2d0c9e7b14", "slot": 1, "lobby": { "…": "état du salon, voir GET /lobbies/{lobbyId}" } }
```

**Spectateur de salon (SP1, D642)** : `"spectator": true` (facultatif, `false` par défaut) entre **sans emplacement** :
`slot` vaut `-1`, aucune couleur, aucune équipe, pas de « Prêt ». Il entre **même si le salon est plein** (`lobby_full`
ne le concerne pas), sans plafond de spectateurs ; `name_taken` vaut pour tous les présents, joueurs et spectateurs.

Un joueur (sans `spectator`) reçoit le **premier emplacement ouvert libre**, la **première couleur libre** de la palette (0 à 7) et
l'équipe 0 (aucune) ; un joueur de la dernière partie finie du salon (même nom, casse ignorée) reprend sa couleur de
la partie si aucun joueur présent ne l'a (E2-1), et sa faction de la partie (sans condition : une faction n'est pas unique). Le premier entré d'un salon est chef. Erreurs : `lobby_not_found`, `version_mismatch`,
`invalid_name`, `name_taken`, `lobby_full`, `lobby_in_game`, `bad_request`.

Ordre des vérifications (la première qui échoue donne l'erreur) : `lobby_not_found`, `bad_request` (champ manquant),
`version_mismatch`, `invalid_name` (nom du joueur, puis du salon pour `POST /lobbies`), `lobby_in_game`, puis
**retour d'un joueur de la partie** (nom réservé, choix 6 : réponse `200` avec sa ligne et un nouveau jeton, même salon
plein), `lobby_full`, `name_taken`. Une requête refusée ne change rien.

### `GET /lobbies/{lobbyId}` — état du salon (en-tête `X-Player-Token`)

Lu **2 fois par seconde** par chaque client au salon. **Cette lecture vaut présence** : un joueur dont le jeton n'a
pas lu l'état depuis **5 s** est retiré comme s'il avait quitté (pas pendant `starting` / `in_game` : il est alors
dans la partie ; pas non plus dans les 2 min qui suivent le retour au salon, choix 6). Sans jeton, la lecture est permise mais ne vaut pas présence (outil, débogage). **Tout appel avec un
jeton valable** (lecture, ma ligne, réglages, emplacement) vaut aussi présence. Le retrait est fait au début de chaque
appel au gestionnaire, et aussi une fois par seconde par le gestionnaire lui-même (ménage, R2.10) : un joueur muet
depuis 5 s ou plus est retiré avant que sa requête soit traitée (`not_in_lobby`). Un retrait (départ ou silence) qui change le chef pose `notice: "leader_changed"` pour 10 s.

```json
{
  "id": "L7",
  "name": "Salon de Bob",
  "state": "lobby",
  "minutes": null,
  "leader": "Bob",
  "you": "Alice",
  "settings": { "map": "Plain", "nomad": false, "regicide": false, "catastrophe": false, "size": "Large", "teamsTogether": true, "fog": "Normal", "mode": "Standard", "biome": "default", "sacredSites": false },
  "maps": [ { "name": "Plain", "maxPlayers": 8, "sizes": [ { "key": "Small", "places": 2 }, { "key": "Medium", "places": 4 },
    { "key": "Normal", "places": 6 }, { "key": "Large", "places": 8 }, { "key": "Huge", "places": 8 } ] } ],
  "slots": [
    { "index": 0, "state": "player", "playerName": "Bob",   "colorIndex": 0, "team": 1, "faction": "DawnOrder", "ready": true },
    { "index": 1, "state": "player", "playerName": "Alice", "colorIndex": 3, "team": 2, "faction": "DawnOrder", "ready": false },
    { "index": 2, "state": "ai", "level": "Normal", "colorIndex": 2, "team": 0, "faction": "DawnOrder" },
    { "index": 3, "state": "open" },
    { "index": 4, "state": "closed" }
  ],
  "spectators": [ { "playerName": "Carol" } ],
  "match": null,
  "notice": null
}
```

- `settings.size` (TC3, TC-Q3 / TC-Q4) : clé de la taille (`Small`, `Medium`, `Normal`, `Large`, `Huge` = Petite,
  Moyenne, Normale, Grande, Immense ; `Tools/Data/MapSizes.csv`), qui fixe le nombre de places ; `""` pour une carte
  sans tailles. `settings.teamsTogether` (TC-Q6) : « Équipes ensemble », alliés sur des places voisines au tirage. `settings.fog` (F8, D522) : le brouillard de guerre, `Normal` (défaut, carte noire), `Explored` (carte explorée) ou `Disabled` (sans brouillard) ; le chef seul le change, et un changement remet tous les « prêt » à zéro. `settings.mode` (D5, chantier Diplomatie) : le mode de la partie, `Standard` (défaut) ou `Diplomacy` (alliances faites et rompues en cours de partie, chacun pour soi au départ) ; même règles que le brouillard (chef seul, remet les « prêt » à zéro, nom inconnu refusé `bad_request`), recopié dans `mode` de `match.json`. `settings.biome` (B2, D651-D656) : le biome du salon (ambiance : sol, lumière, ciel, brume, décor générique), par sa clé : `default` (défaut, l'ambiance propre de la carte), `fresh_grass`, `dry_steppe`, `autumn`, `dark_forest` ou `snow` (table de `Script/Biomes/HOLBiomeRules.as`, vérifiée par un test) ; n'importe quel biome sur n'importe quelle carte, le chef seul le change (même remise à zéro des « prêt »), inconnu = `bad_request`. `settings.sacredSites` (S7, D359, D699, `SacredSitesInProgress.md`) : la case « Sites sacrés » du salon, `false` par défaut (décochée) ; le chef seul la change (même remise à zéro des « prêt ») ; recopiée dans `bSacredSites` de `match.json` (version 4). Absente d'un gestionnaire plus ancien : le client la lit `false`. Sans site sur la carte, la case cochée n'active rien (le grisage à l'écran selon la carte n'est pas fait : le nombre de sites n'est connu qu'au chargement de la carte).
- `maps` : les cartes de la partie, dans l'ordre de `Tools/Data/Maps.csv` (la table unique des cartes, C0.2 ; la
  première est celle d'un nouveau salon), `LobbyRules.Maps` dans le gestionnaire et `FHOLMapRules` dans le jeu.
- `maps[].sizes` : les tailles de la carte et leurs places (vide pour une carte sans tailles) ; `maxPlayers` = places
  de la plus grande. `/Game/Maps/Plain` seule (carte d'essai, TC-Q11) n'est pas servie.
- `slots` : toujours 8 ; `state` vaut `"open"`, `"closed"`, `"player"` ou `"ai"`. `you` : le nom du jeton (`null` sans
  jeton).
- `spectators` (SP1, D642) : les spectateurs du salon, par leur nom, dans l'ordre d'entrée (`[]` sans eux ; absent d'un
  gestionnaire plus ancien). Un spectateur n'a pas de ligne : ni emplacement, ni couleur, ni équipe, ni « Prêt ». Il
  compte comme **présent** (même lecture 2 fois par seconde, même règle des 5 s) et **peut être chef** : `leader` peut
  nommer un spectateur ; le chef est toujours le présent entré le plus tôt, joueur ou spectateur. `you` nomme aussi un spectateur.
- `"ai"` (IA0.6, Q4-Q5) : une IA mise par le chef ; `level` (`EHOLAIDifficulty` par son nom) vaut toujours `"Normal"`
  au salon (grisé à l'écran). Pas de `playerName` ni de `ready` : le client la nomme comme le jeu, « IA Normal N »
  (`HOLForumMessages::GetAIName`, N = `index` + 1, texte traduit). Une IA n'est pas un joueur : elle ne compte pas
  dans `players` de `GET /lobbies` et son emplacement n'est pas ouvert à l'entrée.
- `faction` : `DawnOrder`, `BlackLegions` ou `Templars` (`EHOLFaction` par son nom) ; `DawnOrder` à l'entrée. Le joueur règle la sienne (`PUT /me`), le chef celle d'une IA (`PUT /slots/{i}`, `state` `ai`).
- `match` : `null` hors de `in_game` ; en partie, ce que le client doit faire (voir « Démarrage de la partie ») ;
  lu sans jeton, `playerName` y vaut `null`.
- `notice` : avis à montrer une fois puis effacé au bout de 10 s : `"server_stopped"` (le serveur de la partie
  s'est arrêté), `"leader_changed"`, `null`.
- Erreurs : `lobby_not_found`, `not_in_lobby` (le client revient à la liste).

### `PUT /lobbies/{lobbyId}/me` — ma ligne (en-tête `X-Player-Token`)

Champs facultatifs ; seuls ceux présents changent.

```json
{ "colorIndex": 4, "team": 2, "ready": true, "spectator": false, "faction": "BlackLegions" }
```

- `colorIndex` : 0 à 7, unique dans le salon, joueurs et IA (`color_taken`), ou 8 = « Aléatoire » (E2-2), que
  plusieurs joueurs peuvent avoir. Un joueur qui entre prend la première couleur qu'aucun joueur ni aucune IA n'a. `team` : 0 (aucune) à 4.
- Un changement de couleur, d'équipe ou de faction remet **mon** « Prêt » à `false` (choix 4), sauf si `ready` est dans la même
  requête. Une valeur égale à l'actuelle n'est pas un changement.
- `spectator` (SP1, D642) : `true` me fait quitter mon emplacement (libéré, avec ma couleur ; « Prêt » à `false`) et
  devenir spectateur, **chef compris** (il le reste et règle et lance sans jouer) ; `false` me donne le **premier
  emplacement ouvert** (`lobby_full` s'il n'y en a pas, rien ne change), avec la couleur que j'avais si elle est libre
  (sinon la première libre), l'équipe 0 et « Prêt » à `false`. Un spectateur (qui le reste dans la requête) n'envoie ni
  `colorIndex`, ni `team`, ni `faction`, ni `ready` : `bad_request`. Devenir joueur et régler sa ligne se font dans la même requête.
- `faction` : `"DawnOrder"`, `"BlackLegions"` ou `"Templars"` (casse ignorée, rendue sous sa forme canonique) ; absent = inchangée ; toute autre valeur, `DragonChildren`, `ShadowCircle` et `FireHeirs` compris (grisées dans le jeu), un nom inconnu ou une chaîne vide, est un `bad_request` qui ne change rien. **Le serveur ne vérifie pas le code de triche** des Templiers : il fait confiance au client, qui ne les propose qu'une fois le code activé. `spectator: true` remet la faction à `DawnOrder` ; `false` rend une ligne de faction `DawnOrder` (ou celle de la même requête).
- Réponse `200` : l'état du salon. Erreurs : `lobby_not_found`, `not_in_lobby`, `lobby_in_game`, `bad_request`,
  `color_taken` (dans cet ordre).

### `PUT /lobbies/{lobbyId}/settings` — réglages du chef (en-tête `X-Player-Token`)

```json
{ "map": "Plain", "nomad": true, "regicide": false, "catastrophe": false, "size": "Small", "teamsTogether": true, "fog": "Explored", "biome": "snow", "sacredSites": true }
```

Champs facultatifs. Un changement (valeur différente de l'actuelle) remet **tous** les « Prêt » à `false`. Une carte
de moins d'emplacements ferme ceux de trop (refus `slot_taken` s'ils sont tenus) ; une carte plus grande ne les rouvre
pas (le chef les rouvre). **Taille** (TC3, TC-Q4) : les emplacements au-delà de ses places sont fermés ; un joueur
ou une **IA** (IA0.6) assis au-delà est **remonté**, avec sa ligne (couleur, équipe), sur le premier emplacement
libre en dessous, dans l'ordre (comme `FHOLMapSizeRules::FitSlotsToSize` à l'écran solo) ; une taille de **moins de places que d'emplacements tenus (joueurs et IA)** est refusée
(`slot_taken` ; grisée à l'écran) ; une taille plus grande **rouvre** les emplacements qu'elle ajoute (ceux fermés par
le chef en dessous restent fermés). Sans `size`, la taille reste (ou devient celle par défaut d'une autre carte). Réponse `200` : l'état du salon. Erreurs : `lobby_not_found`, `not_in_lobby`,
`lobby_in_game`, `not_leader`, `bad_request` (carte ou taille inconnue), `slot_taken` (dans cet ordre).

### `PUT /lobbies/{lobbyId}/slots/{index}` — ouvrir / fermer un emplacement, y mettre une IA (chef)

```json
{ "state": "closed" }
{ "state": "ai", "colorIndex": 5, "team": 2, "faction": "Templars" }
```

`state` : `"open"`, `"closed"` ou `"ai"`. Un changement remet tous les « Prêt » à `false` (ouvrir un emplacement déjà ouvert
ne change rien). `"open"` ou `"closed"` sur l'emplacement d'une IA la retire.

`"ai"` (IA0.6, Q4) : met une IA de niveau Normal sur un emplacement ouvert ou fermé, en dessous des places de la carte
à sa taille ; sur l'emplacement d'une IA, change sa couleur ou son équipe. `colorIndex` (0 à 8, 8 = « Aléatoire »),
`team` (0 à 4) et `faction` (comme pour `PUT /me` : `DawnOrder`, `BlackLegions` ou `Templars`) sont facultatifs : seuls ceux présents changent ; une nouvelle IA prend sinon la première couleur
libre, l'équipe 0 et la faction `DawnOrder`. Couleur unique comme pour un joueur (`color_taken`). Ajouter, retirer ou changer une IA remet
tous les « Prêt » à `false` (Q6) ; la même IA avec les mêmes valeurs ne change rien. Erreurs `"ai"`, dans cet ordre :
`lobby_not_found`, `not_in_lobby`, `lobby_in_game`, `not_leader`, `bad_request` (index, couleur ou équipe hors
bornes, faction refusée, emplacement au-delà des places), `slot_taken` (emplacement d'un joueur), `color_taken`.

Erreurs `"open"` / `"closed"`, dans cet ordre : `lobby_not_found`, `not_in_lobby`, `lobby_in_game`, `not_leader`, `bad_request` (index
hors de 0 à 7 ou non entier, `state` absent ou inconnu, ouvrir un emplacement au-delà des places de la carte à sa taille), `slot_taken` (emplacement tenu).

### `POST /lobbies/{lobbyId}/start` — « Lancer » (chef)

Conditions : chef (joueur ou spectateur, SP1), 2 joueurs **ou IA** au moins (les spectateurs ne comptent pas) (IA0.6 Q3 = A : le chef seul avec une IA lance), **tous les joueurs
« Prêt »** (une IA n'a pas de « Prêt »), moins de `maxServers` serveurs en marche. Le gestionnaire
écrit `match.json` (format ci-dessous), lance le serveur et passe le salon à `starting`. Réponse `202` :
`{ "matchId": "M20261023-153012-3" }` ; l'état du salon dit alors `"starting"`, `match` reste `null` jusqu'à
`listening`. Erreurs, dans cet ordre : `lobby_not_found`, `not_in_lobby`, `lobby_in_game`, `not_leader`,
`not_enough_players`, `not_all_ready`, `max_servers`, `server_start_failed`. Une requête refusée ne change rien (le
salon reste au salon). « Lancer » vaut présence comme tout appel avec un jeton.

### `POST /lobbies/{lobbyId}/leave` — quitter (en-tête `X-Player-Token`)

Réponse `204`. Erreurs : `lobby_not_found`, `not_in_lobby`. Le chef qui part est remplacé par le joueur **entré le plus tôt** parmi ceux qui restent ; un salon vide
est supprimé (au salon seulement : un salon en partie vit jusqu'à la fin du serveur). Quitter rend aussi la place et
le nom réservés après une partie (choix 6).

### `GET /lobbies/{lobbyId}/watch` — « Regarder » (spectateur, M6-Q8)

Sans jeton. Réponse `200` : `{ "matchId": "…", "port": 7778, "minutes": 12 }` (salon `in_game` seulement :
`starting` → `no_match`). Le client se connecte avec
`?Version=…` et **sans `Name`** (ou un nom absent de la configuration) : le serveur en fait un spectateur (R3.2).
Erreurs : `lobby_not_found`, `no_match`.

## Démarrage de la partie (ce que reçoit le client)

Quand le serveur annonce qu'il écoute, l'état du salon passe à `"in_game"` et `match` devient :

```json
"match": { "matchId": "M20261023-153012-3", "port": 7778, "playerName": "Alice", "gameVersion": "2026-10-23-b4a8c8c" }
```

`gameVersion` est celle **du salon** (D481).

**Spectateur de salon** : `match.playerName` est son nom, absent de `match.json` : le serveur le fait spectateur (R3.2,
vision complète D376) ; il n'est pas dans `slots[].playerName`. Il suit donc la partie avec les joueurs.

Le client ouvre alors `<adresse du PC hôte>:<port>?Name=<playerName>&Version=<gameVersion>` (même adresse que le
gestionnaire, celle de `servers.json`). `playerName` est **le nom à passer tel quel** (encodé pour l'URL) : c'est lui
qui donne l'emplacement (M6-Q9, R3.2). Le serveur vérifie `Version` (R3.3).

Pendant la partie, le client ne lit plus l'état du salon. À la fin, « Retour au salon » (bouton, ou seul ~60 s après
la fin, R4.8) = `POST /join` avec le même nom, quand il veut, comme un nouveau venu (choix 6, D2) ; « Quitter vers la
liste » = rien (il n'a plus de place dans le salon depuis `finished`).

### Retour au salon (choix 6, R2.11)

- Après `finished` (D2) : salon `lobby`, réglages gardés, **plus aucun joueur de la partie, spectateurs de salon compris** (ancien jeton →
  `not_in_lobby`) ; un spectateur revient par un `POST /join` avec `"spectator": true` (le client s'en souvient). Le chef
  spectateur dirige LeaderReturnGrace (30 s) après la fin, le serveur ne signalant pas le départ d'un spectateur. Chaque joueur revient par un `POST /join` ordinaire (nouvel emplacement, équipe par défaut,
  couleur de la partie si elle est libre, E2-1), refusé comme tout `join`. **Chef** (M6-Q14) : le chef de la partie le reste, absent (`leader` = son nom) ;
  ceux revenus avant lui ne règlent ni ne lancent (`not_leader`) ; à son `join`, il reprend la main (devant eux dans
  l'ordre d'arrivée). Le premier revenu (ordre d'arrivée) devient chef, avec `notice: "leader_changed"` s'il n'est pas
  seul, quand : le salon est **plein** sans lui (au `join` qui le remplit ; le chef revenu ensuite a `lobby_full`) ;
  le chef a **quitté le serveur** de la partie (`left` : « Quitter vers la liste », déconnexion), ou ce **serveur
  s'est arrêté**, sans `join` du chef dans les **30 s** qui suivent ; le chef parti du serveur **avant** `finished`
  ne l'est plus après, sauf s'il y est **revenu** dans la fenêtre de R7 (`back`, M6-Q15 : il compte comme présent et
  reste chef ; revenu sur le serveur après `finished`, il redevient le chef absent, sans compte des 30 s). Personne revenu : pas de nouveau chef, `leader` garde le nom du chef absent ; le premier qui
  revient est alors chef si le chef ne l'est plus. « Lancer » ne compte que les joueurs
  revenus. Le salon, même vide, n'est pas supprimé tant que le serveur de la partie tourne (jusqu'à son arrêt, après
  `empty`) ; ensuite, vide, il est supprimé, et avec quelqu'un revenu, il suit les règles ordinaires.
- Les points suivants ne valent plus que pour le **serveur arrêté sans `finished`** (`server_stopped`).
- Au retour au salon (serveur arrêté avec `server_stopped`), chaque joueur encore au salon garde sa
  ligne, « Prêt » à `false`, et est **réservé 2 min** : pas retiré par le silence, nom à lui.
- `POST /join` avec le nom d'un joueur réservé (casse ignorée) : même ligne, **nouveau jeton**, réponse `200` ;
  l'ancien jeton donne ensuite `not_in_lobby`. Le gestionnaire ne distingue pas deux clients du même nom : c'est le
  dernier `join` qui tient la ligne (pas de compte, choix du jeton plus haut).
- Revenu = premier appel avec son jeton (lecture comprise) ou `join` par son nom. **Chef** = l'ancien chef s'il est
  revenu ; sinon le premier revenu ; personne revenu → l'ancien chef. (L'ancien chef garde son ordre d'arrivée, les
  autres arrivent de nouveau à leur retour.)
- Un nouveau venu prend un emplacement ouvert, jamais une ligne réservée. « Lancer » demande tous « Prêt » : un joueur
  pas revenu bloque donc « Lancer » jusqu'à ce qu'il revienne ou que ses 2 min passent.
- Après 2 min, la règle des 5 s reprend : les joueurs muets depuis 5 s ou plus (dont ceux pas revenus) sont retirés ;
  un salon où personne n'est revenu est supprimé.

## Routes du serveur Unreal

Le gestionnaire lance chaque serveur ainsi (un serveur neuf par partie, M6-Q9). L'exe est celui **de la version du
salon** (D481), `<ServersDir>\<version>\HeroesOfLibertyServer.exe` s'il existe, sinon `ServerExe` (repli : tant que
rien n'est publié par version) ; `publish.ps1` y copie `WindowsServer\` (sans `.pdb`) avant `latest.txt`. Le
ménage de chaque seconde supprime `<ServersDir>\<v>\` d'une ancienne version (pas la dernière) quand aucun salon vivant ni
aucune partie suivie ne l'a depuis 1 min (un échec, exe encore verrouillé, est réessayé). Le journal donne la version
et l'exe pris :

```
HeroesOfLibertyServer.exe /Game/Maps/Plain -Port=7778 -MatchConfig="<dossier>\M20261023-153012-3\match.json"
    -ManagerUrl=http://127.0.0.1:7700 -MatchId=M20261023-153012-3 -log -unattended -useperfthreads
    -abslog="<dossier>\M20261023-153012-3\server.log" [-HOLAccessKey=<clé>]
```

- Carte en premier argument, en chemin de paquet : le **fichier de la taille** (TC3, `/Game/Maps/<Nom>_<Taille>`, ex.
  `/Game/Maps/Plain_Small`, comme `FHOLMapSizeRules::GetMapFile`) ; dans `match.json`, chemin d'objet de la carte
  (`/Game/Maps/<Nom>.<Nom>`) et sa taille à part (`mapSize`).
- Les chemins sont entre guillemets **après le `=`** (`-MatchConfig="C: b\match.json"`), pas autour de toute
  l'option : `FParse::Value` d'Unreal lit la valeur après `=` et s'arrête à l'espace si elle ne commence pas par un
  guillemet.
- `-useperfthreads` : comme `Tools/Tests/net_match.ps1` (J7c.4) ; sans lui, un serveur dédié fait tourner chaque
  `ParallelFor` sur un seul fil.
- Port : le premier à partir de 7777 libre en **UDP** (Unreal écoute en UDP) et pas déjà donné à un serveur du
  gestionnaire encore en marche ; 100 ports essayés, puis `server_start_failed`.
- Le serveur est lancé sans fenêtre de console (son journal va dans `-abslog`) ; à l'arrêt du gestionnaire (Ctrl+C,
  fenêtre fermée, arrêt de Windows), les serveurs encore en marche sont arrêtés.
- Démarrage avec Windows (R2.12) : `Tools\Manager\install_startup.ps1` met le raccourci « Serveur HeroesOfLiberty »
  (fenêtre réduite, dossier de travail = celui de l'exe) dans le dossier Démarrage ; `uninstall_startup.ps1` l'enlève.
  Journal du gestionnaire : `Logs\manager-<aaaa-mm-jj>.log` à côté de l'exe, un fichier par jour, 14 gardés.
  Requêtes (L12, catégorie `HOLManager.Requests`) : refus `bad_key` en `Warning` (« Refused GET /lobbies from
  1.2.3.4: bad_key. », jamais la clé ni les en-têtes), au plus une ligne par adresse et par minute, puis « 12 more
  refused from 1.2.3.4 in the last minute. » au premier refus suivant la minute ; requête acceptée venant de
  l'extérieur en `Information` (« GET /versions/latest from 1.2.3.4: 200. »), fichier servi : « Served <chemin> to
  1.2.3.4: 200|206, <octets> bytes. » ; sondages du jeu (`GET /status`, `/lobbies`, `/lobbies/{id}`,
  `/lobbies/{id}/watch`) et tout ce qui vient du bouclage en `Debug` (non écrit par défaut). Lancement d'un serveur
  de partie : sa ligne de commande, avec `-HOLAccessKey=***`.

`<dossier>` = `Saved\Matches\` à côté du gestionnaire. Réglages (`appsettings.json` ou `--Clé=Valeur`) :
`ServerExe`, `ServersDir` (`Servers` : un dossier `<v>\` par version, D481), `MaxServers` (4), `FirstServerPort`
(7777), `MatchesDir` (`Saved\Matches`), `ManagerUrl` (`http://127.0.0.1:7700`), `LogDir` (`Logs` ; vide = pas de fichier). Le serveur appelle (corps JSON, réponse `204`, depuis
`127.0.0.1` seulement ; erreurs `not_local`, `match_not_found`) :

| Route | Corps | Effet dans le gestionnaire |
|---|---|---|
| `POST /matches/{matchId}/listening` | `{ "port": 7778 }` | salon `starting` → `in_game` ; `match` rempli pour les clients ; `port` absent ou 0 → port donné au lancement |
| `POST /matches/{matchId}/started` | `{}` | départ de l'horloge des `minutes` (tous arrivés ou ~60 s passées, R3.9) ; seul le premier appel compte |
| `POST /matches/{matchId}/finished` | `{ "winners": [0, 2] }` (emplacements) | salon remis `lobby`, sans avis, réglages gardés, **sans les joueurs de la partie** (aucune réservation ; retour = `join`) ; gardé même vide jusqu'à l'arrêt du serveur (choix 6, D2) |
| `POST /matches/{matchId}/left` | `{ "playerName": "Bob" }` | un joueur nommé a quitté le serveur (`Logout`, après `started`) ; pendant la partie : retenu pour `finished` ; après : si c'est le chef absent, il ne l'est plus que 30 s (M6-Q14) ; autre nom : rien ; `playerName` absent : `bad_request` |
| `POST /matches/{matchId}/back` | `{ "playerName": "Bob" }` | un joueur nommé est revenu sur le serveur dans la fenêtre de R7 (`PostLogin` qui reprend un emplacement absent, M6-Q15) : il compte comme présent ; pendant la partie : retiré de ce que `left` avait retenu (un chef revenu reste chef après `finished`) ; après : si c'est le chef absent, le compte des 30 s de `left` est annulé (même déjà écoulé) et il redevient le chef absent comme à `finished` ; autre nom : rien ; `playerName` absent : `bad_request` |
| `POST /matches/{matchId}/empty` | `{}` | plus aucun client ; le serveur va quitter (R3.8) ; le gestionnaire l'arrête s'il tourne encore 10 s après |

- `left` porte en plus, facultatifs (ajoutés à la version 1 : un serveur plus ancien ne les envoie pas, défauts 180 s et `false`) : `windowSeconds` (la fenêtre de reconnexion du serveur, `hol.Match.DisconnectWindowSeconds` : l'horloge unique, les 180 s du gestionnaire ne sont plus que le défaut) et `keepsSeat` (D718 : `true` quand l'IA garde le siège après la fenêtre, en équipe ; le joueur reste alors dans `away` jusqu'à `back` ou `finished`, sinon seulement `windowSeconds`).
- Ordre des vérifications : `not_local`, `bad_request` (JSON illégal, ou `playerName` absent pour `left` et `back` ; un corps vide est accepté ailleurs), `match_not_found`.
- Un appel répété, ou `listening` après `finished`, ne change rien (réponse `204`).
- Un `matchId` est connu de « Lancer » jusqu'à l'arrêt de son serveur (après `finished` aussi) ; ensuite
  `match_not_found`.

Le gestionnaire **suit le processus** (au début de chaque appel et une fois par seconde, sous le verrou des salons) :
s'il disparaît sans `finished` (avant `listening` comme en partie), le salon revient à `lobby` avec
`notice: "server_stopped"` ; un serveur qui n'a pas appelé `listening` dans les 120 s est arrêté, même avis ; un
serveur arrêté 10 s après `empty` sans `finished` donne le même avis. Au retour au salon par cet avis, les
joueurs gardent leur ligne et leur jeton, « Prêt » à zéro, et sont réservés 2 min (« Retour au salon » plus haut) ;
un salon que tous ont quitté pendant la partie est supprimé. Après `finished` (salon sans les joueurs de la partie,
gardé jusqu'à l'arrêt du serveur), le serveur reste suivi : il quitte seul
quand il est vide (`empty`, R3.8) et le gestionnaire l'arrête s'il tourne encore 10 s après.

## Questionnaire de fin de partie (PT5, D725, D1118)

Pendant le prototype (interrupteur `hol.Survey.Enabled`, 1 par défaut), chaque joueur peut répondre au questionnaire
de fin de partie ; le jeu garde sa propre copie (`Saved/Surveys/<matchId>.json` du serveur de partie, ou du jeu en solo)
et l'envoie aussi ici. **Exception à « rien envoyé hors du PC » de D723, limitée au questionnaire.**

### `POST /surveys`

- **Qui l'appelle** : le serveur de partie lancé par le gestionnaire (`-ManagerUrl=`, depuis `127.0.0.1`), pour
  chaque réponse acceptée d'un joueur ; en **solo**, le jeu du testeur lui-même, à l'adresse et avec la clé de son
  `servers.json` (`UHOLManagerClient`, `http://127.0.0.1:7700` sans fichier). Un serveur lancé à la main (sans
  `-ManagerUrl=`, `net_match.ps1`) n'envoie rien : seul son fichier local existe. Aucune nouvelle tentative : un
  envoi perdu (gestionnaire arrêté, pas de réseau) n'existe que dans le fichier local.
- **Clé** : comme toute route (« Clé d'accès (L11) ») ; le bouclage passe sans en-tête.
- **Corps** :

```
{ "matchId": "M20261023-153012-3", "playerName": "Bob", "answers": [4, 3, 0, -1, 5, 2, 1, 0, 3, 0, 2, 5, 4],
  "note": "texte libre", "gameVersion": "0.1.2", "solo": false }
```

  `answers` : **13 valeurs** dans l'ordre des questions (les 10 de GDD § 17.1 : héros, mort, résurrection, duel,
  progression, économie, armée, volcan, snowball, factions ; puis durée de la partie (1 trop courte, 3 bien, 5 trop
  longue), plaisir, lisibilité) ; chaque valeur `-1` pas de réponse, `0` sans objet, `1` à `5` la note.
  `note` : 280 caractères au plus (UTF-16). `matchId` : 1 à 64 lettres, chiffres, `-` ou `_` (le `-MatchId=`
  du gestionnaire, ou `Solo-<aaaammjj-hhmmss>-<4 hex>` / `Local-...` tiré par le jeu). `playerName` : 1 à 64
  caractères.
- **Réponse** : `204`. Refus `400 bad_request` (rien n'est écrit) : JSON illégal ou vide, `matchId` absent ou
  hors de la forme, `playerName` absent ou trop long, pas exactement 13 valeurs, une valeur hors de `-1..5`, note
  trop longue. Les spectateurs n'arrivent jamais ici (refusés par le serveur de partie).
- **Rangement** : `<SurveysDir>\<matchId>.json` (réglage `SurveysDir`, défaut `Saved\Surveys` à côté de
  `Saved\Matches`, chemin relatif au dossier du gestionnaire) :
  `{ "matchId": "...", "players": { "Bob": { "answers": [...], "note": "...", "gameVersion": "...", "solo": false,
  "receivedAt": "<ISO 8601 UTC>", "from": "<adresse>" } } }` ; une nouvelle réponse du même nom **remplace** la
  précédente, les autres joueurs restent ; écrit dans `<matchId>.json.tmp` puis renommé par-dessus (réécriture
  atomique). Deux testeurs solo ne partagent jamais un fichier (l'identifiant porte l'heure et 4 chiffres tirés).

## `match.json` (`FHOLMatchConfig` version 4)

Écrit par « Lancer », lu par le serveur avec `-MatchConfig=` (D243, `Source/HeroesOfLiberty/Match/HOLMatchConfig.h`).
C'est le JSON de `FJsonObjectConverter` (premières lettres en minuscule, énumérations par leur nom, noms de champs
lus sans tenir compte de la casse). **Version 2 = version 1 + `playerName` par emplacement** (R3.1,
`FHOLMatchSlot::PlayerName`) ; **version 3 = version 2 + `mapSize`, `bDrawPlaces`, `bTeamsTogether`** (TC1 / TC3,
tailles de carte) ; **version 4 = version 3 + `bSacredSites`** (S7, D699, case « Sites sacrés » du salon) :

| Champ | Type | Sens |
|---|---|---|
| `version` | entier | `4` |
| `seed` | entier | graine de la partie (tirée par le gestionnaire) |
| `map` | chaîne | chemin d'objet de la carte, ex. `/Game/Maps/Plain.Plain` |
| `mapSize` | `"None"`, `"Small"` … `"Huge"` | **nouveau en version 3** : taille du salon (`EHOLMapSize`) ; le serveur joue `GetMapFile(map, mapSize)` ; `"None"` (ou absent) = la carte telle quelle |
| `bDrawPlaces` | booléen | **nouveau en version 3** : `true` depuis un salon : places tirées par le serveur depuis `seed` (TC-Q6) ; absent = places fixes (emplacement i à la place i : scénarios, `quick_check`) |
| `bTeamsTogether` | booléen | **nouveau en version 3** : « Équipes ensemble » du salon (alliés sur des places voisines) |
| `fogMode` | `"Normal"`, `"Explored"`, `"Disabled"` | **F8 (D522)** : le brouillard du salon (`EHOLFogMode` par son nom) ; absent = `Disabled` (les scénarios de test) ; la console `hol.Fog.Mode` (0 à 2) le remplace sur le serveur |
| `biome` | `"default"`, `"fresh_grass"`, `"dry_steppe"`, `"autumn"`, `"dark_forest"`, `"snow"` | **B2 (D651-D656)** : le biome du salon par sa clé ; absent ou `default` = la carte telle quelle (les scénarios de test) ; une clé inconnue est lue comme `default` côté jeu ; répliqué aux clients avec la configuration |
| `slots` | 8 objets | emplacement du salon = index (la place de départ est tirée, `bDrawPlaces`) |
| `slots[].state` | `"Closed"`, `"Human"`, `"AI"` | `"Human"` pour chaque joueur du salon, `"AI"` pour chaque IA (IA0.6, avec sa couleur, son équipe et sa faction) ; ouvert vide ou fermé → `"Closed"` (faction `DawnOrder`, couleur = index, équipe 0, comme `Normalize`) |
| `slots[].faction` | `"DawnOrder"`, `"BlackLegions"`, `"Templars"` | la faction réglée au salon (`PUT /me`, `PUT /slots/{i}`) ; `DawnOrder` pour un emplacement fermé |
| `slots[].colorIndex` | 0 à 7 | palette D233 ; jamais 8 : un joueur ou une IA sur « Aléatoire » reçoit au lancement, tiré de `seed` dans l'ordre des emplacements, une couleur qu'aucun autre joueur ni aucune IA n'a (choisie ou déjà tirée) ; le salon garde « Aléatoire » |
| `slots[].team` | 0 à 4 | 0 = aucune |
| `slots[].playerName` | chaîne | **nouveau en version 2** : nom du joueur attendu (tel qu'au salon : sans espaces autour, forme composée) ; `""` pour un emplacement fermé ou une IA |
| `slots[].difficulty` | `"Normal"` | IA0.6 : **sur un emplacement `"AI"` seulement**, son niveau (`FHOLMatchSlot::Difficulty`, `EHOLAIDifficulty` par son nom) ; absent ailleurs (le jeu lit un niveau absent comme Normal), si bien qu'un salon sans IA écrit le même fichier qu'avant. Pas de nouvelle version : le jeu lit `"AI"` et `difficulty` depuis IA0.5 |
| `mode` | `"Standard"` | |
| `bNomad`, `bRegicide`, `bCatastrophe` | booléens | options du mode Standard |

Le nom `playerName` est celui que `FJsonObjectConverter` écrit pour une propriété `PlayerName`
(`StandardizeCase` : première lettre en minuscule ; les booléens gardent leur `b`) ; il le relit sans tenir compte de
la casse. Un fichier de version 1 (sans `playerName`) se lit encore : noms vides, le serveur donne alors le premier
emplacement humain libre comme aujourd'hui (R3.2). Exemple complet (3 joueurs, 2 contre 1, emplacement 1 fermé par le
chef, Nomade) :

```json
{
  "version": 3,
  "seed": 184467,
  "map": "/Game/Maps/Plain.Plain",
  "mapSize": "Large",
  "bDrawPlaces": true,
  "bTeamsTogether": true,
  "fogMode": "Normal",
  "biome": "default",
  "slots": [
    { "state": "Human", "faction": "DawnOrder", "colorIndex": 0, "team": 1, "playerName": "Bob" },
    { "state": "Closed", "faction": "DawnOrder", "colorIndex": 1, "team": 0, "playerName": "" },
    { "state": "Human", "faction": "DawnOrder", "colorIndex": 3, "team": 2, "playerName": "Alice" },
    { "state": "Human", "faction": "DawnOrder", "colorIndex": 5, "team": 1, "playerName": "Chloé" },
    { "state": "Closed", "faction": "DawnOrder", "colorIndex": 4, "team": 0, "playerName": "" },
    { "state": "Closed", "faction": "DawnOrder", "colorIndex": 5, "team": 0, "playerName": "" },
    { "state": "Closed", "faction": "DawnOrder", "colorIndex": 6, "team": 0, "playerName": "" },
    { "state": "Closed", "faction": "DawnOrder", "colorIndex": 7, "team": 0, "playerName": "" }
  ],
  "mode": "Standard",
  "bNomad": true,
  "bRegicide": false,
  "bCatastrophe": false
}
```

Ce fichier sert aussi de **référence partagée** entre le test C# de R2.8 et le test C++ de R3.1
(`Manager/HOLManager.Tests/Data/match_v3_reference.json` depuis TC3, le test C# le compare au JSON produit ;
`match_v2_reference.json`, créé en R2.8, reste pour le test C++ de lecture d'un fichier de version 2, lu avec places
fixes).

Avec des IA (IA0.6 L2), Bob et Alice (équipe 1) contre deux IA (équipe 2) ; référence partagée
`Manager/HOLManager.Tests/Data/match_v3_ai_reference.json` (test C# `LobbyAIStartTests.ReferenceAILobbyGivesTheAIReferenceFile`,
test C++ `HeroesOfLiberty.MapSize.Lobby.ManagerAIReference`) :

```json
  "slots": [
    { "state": "Human", "faction": "DawnOrder", "colorIndex": 0, "team": 1, "playerName": "Bob" },
    { "state": "AI", "faction": "DawnOrder", "colorIndex": 6, "team": 2, "playerName": "", "difficulty": "Normal" },
    { "state": "Human", "faction": "DawnOrder", "colorIndex": 3, "team": 1, "playerName": "Alice" },
    { "state": "AI", "faction": "DawnOrder", "colorIndex": 4, "team": 2, "playerName": "", "difficulty": "Normal" },
    { "state": "Closed", "faction": "DawnOrder", "colorIndex": 4, "team": 0, "playerName": "" },
    ...
  ],
```

## Versions du jeu (lanceur, L2)

Routes lues par le lanceur (`LauncherInProgress.md`). Elles **s'ajoutent** au protocole sans rien changer
(`protocolVersion` reste 1) ; la réponse de `/versions/latest` porte son propre `format` (1). Erreurs : même corps
`{ "error", "message" }` que plus haut.

Dossier des versions : réglage `VersionsDir` (défaut `Versions`, relatif au dossier du gestionnaire), rempli par le
script de publication (L4) :

```
<versions>/latest.txt                          nom de la dernière version
<versions>/release.json                       numéro de la prochaine publication (L14), jamais servi
<versions>/<v>/manifest.json                   liste des fichiers (HOLUpdate : chemin, taille, SHA-256)
<versions>/<v>/notes.txt                       nouveautés (facultatif), en français
<versions>/<v>/notes.<langue>.txt              leur traduction (facultatif ; en, ja), servie sur ?lang=<langue>
<versions>/<v>/published.txt                   date de publication (UTC) : ordre des versions (L4, L21), jamais servi
<versions>/<v>/files/<chemin>.gz               fichier compressé (gzip) à la publication
<versions>/<v>/patches/<depuis>/<chemin>.patch correctif binaire depuis la version <depuis> (L3/L4)
<versions>/launcher/latest.txt                 version du lanceur
<versions>/launcher/<lv>/HOLLauncher.exe
<versions>/home/...                            accueil du lanceur (lanceur 5, section « Accueil du lanceur »)
```

Noms de version (`{v}`, `{depuis}`, contenu des `latest.txt`) : `[A-Za-z0-9._-]+`, sauf `.` et `..` ; HOLPublish
refuse aussi `launcher` et `home` (dossiers du gestionnaire).

**Numérotation (L14).** Les versions publiées par `Tools/Package/publish.ps1` s'appellent `0.Y.X` : `Y` = nombre
d'étapes validées par l'utilisateur, `X` = numéro de la mise à jour dans l'étape en cours (à partir de 0). Le nom
stocké n'a ni `V` ni espace ; le lanceur et le jeu affichent `V 0.Y.X` (`HOLUpdate.VersionName.Display`,
`HOLVersion::Display`). `release.json` (`{"stage":Y,"update":X}`) contient le numéro de la **prochaine** publication :
`HOLPublish release name|done|next-stage|set --file <release.json>` le lit et le tient à jour (`done` : X + 1 après
une publication réussie de ce numéro ; `next-stage` : Y + 1, X = 0). Les anciens noms datés restent valides et
s'affichent tels quels. Le protocole ne change pas (`protocolVersion` reste 1).

### `GET /versions/latest[?lang=<langue>]`

```json
{
  "format": 1,
  "version": "2026-10-25-b",
  "manifest": { "format": 1, "version": "2026-10-25-b",
                "files": [ { "path": "HeroesOfLiberty.exe", "size": 348127232, "sha256": "3f5a…" } ] },
  "notes": "Archers plus rapides.",
  "patchesFrom": [ "2026-10-24", "2026-10-25-a" ],
  "launcherVersion": "L3",
  "history": [
    { "version": "2026-10-25-b", "published": "2026-10-25T18:02:11.5120000Z", "notes": "Archers plus rapides." },
    { "version": "2026-10-25-a", "published": "2026-10-25T09:40:03.1170000Z", "notes": "" },
    { "version": "2026-10-24", "published": "2026-10-24T21:15:47.0040000Z", "notes": "Nouvelle carte." }
  ]
}
```

`version` est le nom du dossier (celui des routes ci-dessous) ; `manifest` est `manifest.json`, relu et vérifié
(chemins sûrs, empreintes) ; `notes` vide sans `notes.txt` ; `patchesFrom` : les dossiers de `<v>/patches/`, triés ;
`launcherVersion` vide sans `launcher/latest.txt`.

**`history` (L21)** : les nouveautés de chaque version gardée (celles qui ont un `manifest.json` ; `publish.ps1 -Keep`
retire les plus anciennes), de la plus récente à la plus ancienne **dans l'ordre de publication** (`published.txt`, à
défaut la date d'écriture de `manifest.json` ; jamais l'ordre des noms), en commençant par `version` : une version
publiée après celle de `latest.txt` (remis en arrière à la main) n'y est pas. `notes` vide sans `notes.txt` ;
`published` en UTC (ISO 8601). Champ **ajouté**, `format` reste 1 : un lanceur plus ancien l'ignore et montre `notes`
seul ; un gestionnaire plus ancien ne l'envoie pas, le lanceur L21 montre alors `notes` seul. Le lanceur montre les
nouveautés de chaque version plus récente que la version installée (chacune sous son nom affiché, `V 0.Y.X`) ; si la
version installée n'est plus dans la liste, toutes celles de la liste et une ligne « nouveautés plus anciennes non
disponibles » ; à jour ou pas installé : celles de `version` seule.

**`?lang=<langue>` (lanceur 3)** : `notes` et chaque `notes` de `history` sont lus dans `<v>/notes.<langue>.txt`
quand il existe, sinon dans `notes.txt` (français, la langue où elles sont écrites) : version par version, une version
sans traduction reste en français. `<langue>` = deux lettres minuscules (`en`, `ja`) ; autre chose (absent, `de` sans
fichier, majuscules, chemin) donne le français. Le lanceur envoie la langue de sa fenêtre pour la lecture de l'état et
la relit après un changement de langue ; un gestionnaire plus ancien ignore le paramètre (français). `publish.ps1
-Notes x.txt` publie aussi `x.en.txt` / `x.ja.txt` posés à côté : **obligatoires** (règle de l'utilisateur, 2026-11-24 :
des nouveautés se publient dans toutes les langues du lanceur ou pas du tout ; `publish.ps1` et HOLPublish refusent une
traduction absente ou vide). Les versions publiées avant la règle peuvent n'avoir que `notes.txt` (repli français).

| `error` | HTTP | Quand |
|---|---|---|
| `no_version` | 404 | pas de `latest.txt`, nom illégal, ou dossier absent |
| `bad_manifest` | 500 | `manifest.json` illisible ou refusé ; `message` dit pourquoi |

### `GET /versions/{v}/files/{chemin}`

Envoie `<v>/files/<chemin>.gz` **tel quel** (`application/gzip`) : le lanceur décompresse puis vérifie l'empreinte de
la liste. **Reprise** par l'en-tête `Range` (réponse 206). `<chemin>` doit être **exactement** un `path` de la liste
de `v` (casse comprise) ; le fichier résolu doit en plus rester sous `<versions>/<v>/`.

| `error` | HTTP | Quand |
|---|---|---|
| `invalid_version` | 400 | `{v}` hors des règles de nom |
| `version_not_found` | 404 | pas de `<v>/manifest.json` |
| `file_not_found` | 404 | chemin hors de la liste, ou `.gz` absent |
| `bad_manifest` | 500 | liste de `v` illisible |

### `GET /versions/{v}/patches/{depuis}/{chemin}`

Envoie `<v>/patches/<depuis>/<chemin>.patch` (`application/octet-stream`), `Range` comme plus haut. Mêmes
vérifications (`{depuis}` compris) ; correctif absent → `patch_not_found` (404) : le lanceur prend alors le fichier
complet.

### `GET /launcher/latest`

Envoie `launcher/<lv>/HOLLauncher.exe` (`application/octet-stream`), `Range` comme plus haut, avec deux en-têtes,
présents aussi sur une réponse 206 : **`X-Launcher-Version`** (`<lv>`) et **`X-Launcher-Sha256`** (empreinte du
fichier entier, calculée une fois par fichier). Pas de lanceur publié → `launcher_not_found` (404).

## Accueil du lanceur (lanceur 5)

Page d'accueil du lanceur refait : **annonces** de l'hôte, **liens communautaires** (Discord, YouTube, site) et
**image de fond**. Routes **ajoutées** (`protocolVersion` reste 1), derrière la même clé d'accès que les autres
(`X-HOL-Key`, 401 `bad_key`) ; la réponse porte son propre `format` (1). Pas de compte à rebours de session ni de
salons en direct (choix de l'utilisateur, 2026-11-24).

Fichiers de l'hôte, dans le dossier des versions (`<versions>/home/`, à côté de `latest.txt` ; en production
`Saved\Manager\Versions\home\`), relus à chaque requête (aucun redémarrage) et écrits par
`Tools\Manager\home.ps1` (`HOLPublish home ...`, format commun : `HOLUpdate.HomeFiles`) :

```
<versions>/home/announcements.json   [ { "id", "date", "title": {"fr","en","ja"}, "body": {"fr","en","ja"}, "link"? } ]
<versions>/home/links.json           [ { "kind": "discord|youtube|website|other", "url": "https://..." } ]
<versions>/home/background.jpg       image de fond facultative (ou background.png ; 4 Mo au plus par l'outil)
```

`id` : `[A-Za-z0-9._-]`, 64 caractères au plus ; `date` : ISO 8601 (sans décalage = UTC). Un fichier écrit à la main
peut avoir des commentaires `//`, des virgules finales, et un `title` / `body` simple chaîne (pris comme du français).

### `GET /launcher/home[?lang=<langue>]`

```json
{
  "format": 1,
  "announcements": [
    { "id": "playtest-3", "date": "2026-11-24T18:00:00Z", "title": "Playtest 3 on Saturday",
      "body": "See you at 6 pm.\nNew map.", "link": "https://discord.gg/xxxx" },
    { "id": "bienvenue", "date": "2026-11-01T10:00:00Z", "title": "Welcome", "body": "…", "link": null }
  ],
  "links": [ { "kind": "discord", "url": "https://discord.gg/xxxx" }, { "kind": "youtube", "url": "https://youtube.com/@…" } ],
  "background": "/launcher/home/background"
}
```

- **Langue** : chaque texte (`title`, `body`) dans `<langue>` s'il y est et non vide, sinon en français, champ par
  champ ; `<langue>` comme pour `/versions/latest` (deux lettres minuscules ; autre chose donne le français).
- **Annonces** : de la plus récente à la plus ancienne (`date`, puis `id`), **20 au plus** (les plus anciennes restent
  dans le fichier) ; `date` en UTC à la seconde ; `body` garde ses lignes (`\n`) ; `link` : adresse http(s) ou `null`.
  Une entrée sans `id` valide, sans date lisible ou sans aucun titre est **laissée de côté** (les autres servies) ; un
  `link` qui n'est pas http(s) est retiré (l'annonce reste).
- **Liens** : dans l'ordre du fichier ; seulement les adresses http(s) ; `kind` en minuscules, inconnu → `other`.
- **`background`** : le chemin de la route de l'image (relatif à l'adresse du gestionnaire), `null` sans image (ou
  si le fichier n'est ni un JPEG ni un PNG, d'après ses premiers octets).
- **Fichier illisible** (JSON invalide, pas un tableau) : **seule cette partie** est vide, la page reste 200 ; le
  gestionnaire l'écrit dans son journal (une fois par état du fichier). Pas de dossier `home/` : tout vide.

Un gestionnaire plus ancien répond 404 : le lanceur 5 cache alors ces panneaux.

### `GET /launcher/home/background`

Envoie `home/background.jpg` ou `.png` (le plus récent des deux) en `image/jpeg` / `image/png`, avec **`ETag`**
(date d'écriture et taille : une nouvelle image change d'étiquette) et **`Last-Modified`** ; `If-None-Match` /
`If-Modified-Since` correspondants → **304** sans corps. Pas d'image → `no_background` (404).

### Côté lanceur et outil de l'hôte

- **Lanceur** (`HOLLauncher.HomeClient` → `HomeContent`) : jamais d'exception ; 404 (gestionnaire ancien), 401, autre
  erreur, `format` inconnu ou JSON illisible → contenu vide ; lignes invalides ignorées une à une. Image gardée dans
  `HOLLauncher.home\` à côté de l'exe du lanceur (`background.jpg|png` et `background.etag`, dossier du lanceur :
  jamais listé, remplacé ni supprimé par une mise à jour du jeu, `UpdatePlan.LauncherOwned`), redemandée avec
  `If-None-Match` ; gestionnaire injoignable → annonces et liens vides mais **dernière image gardée** ; échec du seul
  téléchargement de l'image → dernière image gardée ; `background: null` → image du cache supprimée.
- **Outil** (`Tools\Manager\home.ps1 list|add|remove|link|unlink|background`, détail en tête du script) : une annonce
  s'écrit **dans toutes les langues du lanceur** (`title.txt`, `body.txt` en français, `title.en.txt`, `body.en.txt`,
  `title.ja.txt`, `body.ja.txt`, tous non vides) ou pas du tout (FAIL, rien écrit ; même règle que les nouveautés) ;
  un titre tient sur une ligne ; un lien par `kind` ; image `.jpg` / `.png` vérifiée sur ses octets, 4 Mo au plus. Un
  fichier dont l'outil ne pourrait pas tout réécrire (entrée invalide écrite à la main) est refusé, jamais écrasé.
