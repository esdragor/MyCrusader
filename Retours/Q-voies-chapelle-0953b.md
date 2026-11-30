# [RÉPONDU 2026-11-30] Chapelle de campagne : voie B de l'Aube et noms en/ja (ELROND-0953b)

Contexte : la Chapelle de campagne (FieldChapel) est l'option B du palier 1 de la spécialisation de l'Aube (l'option A est le Bastion). Elle est maintenant posable (BuildGridSlot 11, dernière case de la grille de bâtiments, touche V) et sa pose exige la voie B (règle script HOLSpecBuildingUnlock, refus code 5).

Question 1 : quelle voie ouvre la Chapelle de campagne ?
- A (défaut codé) : voie B, selon l'ordre de la table du GDD 13.2 (A Bastion, B Chapelle). Aucune décision écrite ne le dit.
- B : voie A (la Chapelle devient le choix par défaut, le Bastion la voie B).
- C : autre (à préciser).
Conséquence (A) : rien à changer. (B) : une constante de HOLSpecBuildingUnlock.as et les 4 tests Test_RpcPlaceFieldChapel*.

Question 2 : noms affichés en anglais et en japonais.
- A (défaut codé) : « Field Chapel » et « 野戦礼拝堂 » (mots Chapel / 礼拝堂 déjà dans le jeu ; « Field » vient de FarmField, 野戦 est le seul mot neuf).
- B : « Chapel of the Field » / « 野営礼拝堂 » ou autre tournure à préciser.
Conséquence (A) : rien. Note : la ligne LOCTEXT de HOLGameNames.cpp (C++) n'est pas écrite, le fichier est pris par SAURON-0953a ; sans elle, le nom runtime reste celui de la table.

Reponse: Q1 A (voie B) ; Q2 A (Field Chapel / 野戦礼拝堂) (2026-11-30 ; D943).
