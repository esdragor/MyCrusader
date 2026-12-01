# Règles du projet HeroesOfLiberty

## Emplacement des sessions Claude

Les sessions (transcripts) de ce projet sont dans `C:\Users\baudo\ProjectPersoClaude\c--Users-baudo-Documents-MyCrusader\`.
Ne **jamais** les chercher ni écrire de notes à leur sujet dans `C:\Users\baudo\.claude\projects` : cet emplacement n'est
pas utilisé. Toute note de ce type va dans le projet (ce fichier ou le document du sujet).

## Langage de développement : Angelscript par défaut, C++ par exception (règle permanente, D830, D836, D839)

Tout code NEUF s'écrit **directement en Angelscript** (règles, IA, interface, tests, outils de jeu) : plus de « C++ d'abord,
migration ensuite ». Le C++ reste l'exception et s'écrit seulement pour une raison dite dans la tâche : processeur Mass ou
code appelé par entité et par pas, réplication réseau, Slate / widget de base, mesure de performance, ou liaison à exposer au
script. Une règle n'a qu'une seule source (pas de jumeau C++ et script) ; sens de chaque règle existante : D836
(`Docs/Sujets/MigrationAngelscript.md`).
Les tests de la simulation Mass restent en C++ (D838) ; tout autre test neuf s'écrit en script. Une tâche qui a besoin de C++
neuf le regroupe dans le lot C++ de la séance (un build) au lieu d'ouvrir un build par fichier.

## Suivi à jour à chaque avancée (règle absolue)

À chaque avancée (question tranchée, boucle ou sous-étape faite, commit même sur une branche de worktree, fusion dans
`main`, bug trouvé ou corrigé, étape ouverte ou close), mettre à jour le document du sujet dans la copie principale
`C:\Users\baudo\Documents\MyCrusader` : `Docs/GDD/...`, ou `Docs/Sujets/...` hors GDD (sujet introuvable :
`Docs/Sujets/AClasser.md` ; sujet neuf : nouveau document avec les trois sections).

- `## Avancement` : titres seuls, où en est le sujet (fait / en cours / suivant, worktree, commit, bugs). Une ligne
  disparaît dès que c'est fait ou corrigé.
- `## Tâches` : `- [ ] {prio:N wt:Nom} (étiquettes) texte` ; la plus petite `prio` passe en premier.
- `## Journal` : le détail daté, le plus récent en dernier (remplace les `*InProgress.md`, archivés dans
  `Docs/Archive/Journaux/` ; les commentaires du code qui les citent y renvoient).
- Écrire avec `Tools\AutoJourney\edit_line.ps1`, qui lance la génération ; après une autre forme d'édition, lancer
  `Tools\AutoJourney\make_tracking.ps1`. `EtapeDefini.md` et `Auto_Journey_File.md` sont **générés** : ne jamais les
  éditer à la main (sauf leur en-tête).
- Chemin absolu, même depuis un worktree : c'est la copie vivante. Ne pas écrire ces sections dans une branche.
- Relire juste avant d'éditer, ne toucher que ses lignes (plusieurs sessions écrivent en parallèle).
- Restent à la racine : `PlaceholdersInProgress.md` (règle ci-dessous) et `DocsSplitInProgress.md` (ce chantier).

## Nouveautés publiées dans toutes les langues (règle permanente, 2026-11-24)

Toute publication du jeu avec nouveautés (`Tools\Package\publish.ps1 -Notes x.txt`) fournit **obligatoirement** leurs
traductions à côté : `x.txt` (français), `x.en.txt`, `x.ja.txt`, toutes non vides ; noms du jeu repris de
`Content/Localization/Game/{en,ja}/Game.po`. `publish.ps1` (avant le paquet) et HOLPublish refusent (FAIL) sinon ; le
lanceur montre les nouveautés dans sa langue (`Manager/PROTOCOL.md`, `?lang=`). Même règle pour les annonces de
l'accueil du lanceur (`Tools\Manager\home.ps1 add -From <dossier>` : `title.txt`, `body.txt` et leurs `.en.txt` /
`.ja.txt`, tous non vides, sinon FAIL et rien n'est écrit).

## Placeholders.txt à jour (règle permanente)

`C:\Users\baudo\Documents\MyCrusader\Placeholders.txt` liste TOUT ce qui est provisoire dans le jeu (unités, bâtiments,
arbres, décor, icônes, logo, sons...), une ligne courte par chose. Chantier : `PlaceholdersInProgress.md`.

- Tout chantier qui **ajoute** un provisoire (forme du moteur, mannequin, son d'attente, icône absente...) ajoute sa ligne.
- Tout chantier qui **remplace ou supprime** un provisoire retire sa ligne et le note dans « Remplacés » de
  `PlaceholdersInProgress.md`.
- Chemin absolu, même depuis un worktree ; relire le fichier juste avant d'éditer, ne toucher que ses lignes.
- Ne pas clore un chantier sans avoir relu ce fichier.
