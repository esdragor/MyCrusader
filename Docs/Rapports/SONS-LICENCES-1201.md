# Sons du jeu : paquets publiés et licences (relevé du 2026-12-01)

Relevé en lecture seule, rien n'a été retiré ni modifié. Ce n'est pas un avis juridique : les licences sont celles que les pages
affichaient ce jour-là, parfois lues par extraits de recherche. Rouvrir dans un navigateur les pages qui comptent avant de décider.
Décision liée : D967 (`Docs/Sujets/Audio.md`).

## 1. Versions publiées

| Version | `SW_s_horse6_snort` | `SW_s_shot6_bow_full` | `SW_s_barr6_draw_a` |
|---|---|---|---|
| 0.3.0 | absent | absent | absent |
| 0.4.3 | présent | présent | présent |
| 0.4.4 (proposée aux joueurs, `Saved/Manager/Versions/latest.txt`) | présent | présent | présent |

- Méthode : nom cherché dans `Saved/Packages/<version>/Windows/HeroesOfLiberty/Content/Paks/HeroesOfLiberty-Windows.utoc` (refait par
  la session principale). Pour `s_horse6_snort`, le `.uasset` et le `.ubulk` y sont. L'empreinte sha256 du `.utoc` local est celle du
  manifeste publié (0.4.3 et 0.4.4). L'audio lui-même, dans le `.ucas`, n'a pas été extrait.
- Version 2026-11-03-f5006b5 (encore gardée) : nom de `s_horse6_snort` absent. Le nom est aussi dans les paquets serveur 0.4.3 et 0.4.4,
  et dans trois paquets locaux de worktrees (`b0-runtime`, `atelier-1127ar2`, `atelier2-1127ar`), dont la diffusion n'est pas vérifiée.
- Cause : `/Game/Audio` est cuisiné en entier (`DefaultGame.ini:182`), et le son est dans la table depuis D834.
- Retirer une version du gestionnaire ne change pas les jeux déjà installés. Les correctifs vers la 0.4.4 contiennent aussi les données.
- Risque à venir : les candidats Red Library (`Content/Audio/Candidates/soft`) sont sur le disque dans Arwen et Galadriel, cachés à git
  par `.git/info/exclude`. Un paquet fait depuis ces copies les prendrait sans doute (déduit de la configuration, non essayé).
- Supprimer l'asset ne le retire pas de l'historique git ; le partage du dépôt n'est pas vérifié.

## 2. Sons joués dont la licence n'est pas prouvée

| Son | Source notée | Ce que disent les pages | Suite |
|---|---|---|---|
| `s_horse6_snort` (Écurie) | Red Library R12-60, `rl_snort_vocal.flac` | CC0 annoncé par Craig Smith, qui a **numérisé** les bandes (<https://freesound.org/s/479672/>), et par archive.org (<https://archive.org/details/Red_Library_Animals_Horses_1>). Il ne s'en dit pas l'auteur ; « the specific origins of these sounds are mostly lost » (<https://blog.freesound.org/?p=1064>). Aucun accord des ayants droit d'origine trouvé | à retirer (D967) |
| `s_shot6_bow_full` (Champ de tir) | `Bow.wav`, noté « Ogrebane » | les extraits nomment plutôt artisticdude ; plusieurs licences sur la page, dont CC0, sans lien sûr avec ce fichier (<https://opengameart.org/content/battle-sound-effects>, page non lue : 403) | à vérifier |
| `s_barr6_draw_a` (Caserne) | StillNorthMedia, « Sabre Draw Fast » | CC0 annoncé par le déposant (MedicineStorm) ; la phrase citée de l'auteur autorise l'usage sans crédit, mais ne dit pas CC0 ; son site n'a pas été retrouvé (<https://opengameart.org/content/medieval-sound-effects-weapon-textures>) | à vérifier |

Les 21 autres sons de la table viennent de Kenney (CC0, page de l'auteur et `License.txt` local) ou de VSCO 2 CE (CC0 1.0, page de
l'auteur et `LICENSE` local) : aucun doute relevé. Les 77 sons commités hors de la table viennent de Kenney. Le son du moteur
`1kSineTonePing` (Epic) n'a pas été étudié.

## 3. Autres sons, ni joués ni commités

- **Red Library** : 13 noms, 4 enregistrements (R12-60, R12-55, R12-57, R04-54), même situation que `s_horse6_snort`. Candidats encore
  cités dans `HOLAudioCandidates.as` : `s_horse6_vocal_full`, `_lp6k`, `_lp3k`, `_lp1k5`, `s_horse5_vocal_b`.
- **CC-BY 3.0 (crédit obligatoire)** : `s_shot5_volley_a` (copyc4t, mélange avec Anton, Benboncan et qubodup, non notés chez nous) et
  `s_shot5_bolt_hit` (spookymodem).
- **À vérifier** : autres sons de StillNorthMedia et de `Bow.wav` (mêmes questions qu'au point 2), voix HaelDB (OGA-BY 3.0 et CC0
  selon une page voisine) et StarNinjas (CC0), `s_horse5_trot_*` (EZduzziteh, page non retrouvée).

## 4. Crédits

`Docs/assets_audio.csv` couvre Kenney et VSCO, mais aucune source du tour 5 (elles sont seulement dans `SOURCES` de
`Tools/Audio/make_round5_candidates.py` et dans le journal archivé). Aucun fichier de crédits audio pour les joueurs n'a été trouvé.

## 5. Non vérifié

Les droits réels de la Red Library ; les 7 pages OpenGameArt (accès refusé, non contourné) ; le site de StillNorthMedia ; l'audio dans
le `.ucas` ; les téléchargements déjà faits ; ce que le gestionnaire sert en ce moment ; les licences affichées au jour du
téléchargement. Aucun son n'a été comparé à l'original en ligne.

## 6. Choix laissés à l'utilisateur

**Fermé le 2026-12-01 (D986) : les sons seront refaits, ce n'est plus une priorité. Les choix ci-dessous sont gardés pour mémoire.**

1. Version 0.4.4 proposée aux joueurs : publier vite une version sans le son, ou retirer la 0.4.4 en attendant, ou attendre. Les
   versions 0.4.3 et 0.4.4 sont concernées.
2. `s_shot6_bow_full` et `s_barr6_draw_a` : les vérifier (pages à ouvrir), les remplacer, ou les rendre muets dans la même version.
