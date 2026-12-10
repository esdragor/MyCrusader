# [RÉPONDU] Légions : japonais des 7 noms d'unités du socle (proposition de Galadriel-8)

Contexte : les noms français (D988) et anglais sont tranchés et déjà dans le jeu depuis le 2026-11-07 (essai `legions_roster_gesture` OK le 2026-11-07 et le 2026-11-13). Le japonais a été proposé par Galadriel-8 dans le style des noms de l'Aube (槍兵, 重装歩兵, 弓兵, 弩兵, 軽騎兵, 破城槌, マンゴネル) et n'a jamais été relu. Fiche refaite le 2026-12-10 (l'ancienne avait été supprimée après l'essai, la relecture restait ouverte, ligne prio:208).

Sources : `Content/Localization/Game/ja/Game.po` (clés `HOLGameNames,Legions_*`), `Tools/Localization/fill_po.py` l.501-507, `Source/HeroesOfLibertyUI/HUD/HOLGameNames.cpp` l.135-141.

| # | Français | Anglais | Japonais actuel en jeu | Lecture | Sens littéral | Remarque | Alternative proposée |
|---|---|---|---|---|---|---|---|
| 1 | Lancier squelette | Skeleton Spearman | スケルトン槍兵 | sukeruton sōhei | soldat-lance squelette | Clair, courant dans le jeu vidéo japonais ; même mot スケルトン que la levée du Nécromancien (« スケルトンとして蘇らせる ») : cohérent. Mélange katakana + kanji, normal ici. | (garder) ; variante plus sombre : 骸骨槍兵 (gaikotsu sōhei) |
| 2 | Garde noire | Black Guard | 黒衛兵 | kokueihei | garde (sentinelle) noir | Mot composé inventé, lecture hésitante (kokueihei ou kuro-eihei) ; 衛兵 = garde de poste, un peu faible pour l'infanterie lourde des Légions. La faction s'appelle 黒の軍団 : la forme en の serait plus lisible et cohérente. | 黒の衛兵 (kuro no eihei) |
| 3 | Archer squelette | Skeleton Archer | スケルトン弓兵 | sukeruton kyūhei | archer squelette | Rien à redire ; parallèle à 弓兵 de l'Aube. | (garder) |
| 4 | Arbalétrier squelette | Skeleton Crossbowman | スケルトン弩兵 | sukeruton dohei | arbalétrier squelette | Rien à redire ; 弩兵 = terme de l'Aube. | (garder) |
| 5 | Cavalier funeste | Dread Rider | 恐怖の騎兵 | kyōfu no kihei | cavalerie de la peur | Traduit l'anglais « Dread », pas « funeste » ; sonne un peu comme « cavalerie de la terreur » (registre plat, presque descriptif). Pas de contresens. | 冥府の騎兵 (meifu no kihei, « cavalier des enfers », mort-vivant) |
| 6 | Bélier d'os | Bone Ram | 骨の破城槌 | hone no hajōtsui | bélier d'os | Littéral et clair ; 破城槌 = terme de l'Aube. | (garder) |
| 7 | Mangonneau d'os | Bone Mangonel | 骨のマンゴネル | hone no mangoneru | mangonneau d'os | Cohérent avec マンゴネル de l'Aube (mot peu connu en japonais, 投石機 serait plus courant, mais c'est un choix de l'Aube, hors de cette fiche). | (garder) |

Cohérence avec les autres noms des Légions en jeu : 呪われた戦士 (Guerrier damné), 死霊術師 (Nécromancien), 呪われた者の穴 (Fosse des damnés), 死霊の怒り / 死霊の呪い : style « X の Y » ; les alternatives 2 et 5 le suivent.

Défaut repéré en passant (hors des 7 noms) : le Nécromancien s'appelle 死霊術師 partout sauf dans l'effet « Lever un cadavre » (`HOLCommandGridFace,RaiseCorpseEffect`), qui écrit ネクロマンサー : à aligner sur 死霊術師 (ligne de file à ouvrir, quelle que soit la réponse).

Hors fiche : les 7 noms L10 / L11 (GALADRIEL-1044, branche legions-int-2206, faute 壓 -> 墓 de « Cimetière maudit » déjà corrigée) attendent aussi une relecture : 呪われた墓地, アボミネーション, 縫合の穴, 彫られた骨, 腐った肉, 葬送の儀, 毒の刃. Fiche séparée quand la branche sera dans main.

Question : que fait-on des 7 noms japonais ?
- A. Valider tels quels (aucun changement).
- B. Appliquer les alternatives proposées : 2 = 黒の衛兵, 5 = 冥府の騎兵 (les 5 autres gardés). Changement : `fill_po.py` + GatherText, aucun C++.
- Autre. Corrections ligne par ligne (ex. « 1 = 骸骨槍兵, 5 = 死の騎兵 »).

Recommandation : B (deux noms plus lisibles et dans le style « X の Y » de la faction ; le reste est correct).

Valeur codée aujourd'hui : A (la proposition de Galadriel-8). Le numéro D sera pris par la revue du GDD à la réponse.

Réponse attendue en ligne, sous ce paragraphe : `Reponse: A`, `Reponse: B` ou `Reponse: 2 = ..., 5 = ...`.


Reponse: B + aligner RaiseCorpseEffect sur 死霊術師 (utilisateur, 2026-12-10) + anglais Doom Rider accepté (utilisateur, 2026-12-10) = D1051.
