# [RÉPONDU 2026-12-01, D966] Ouvrier des Templiers : le Frère convers (D91) est-il abandonné ou reporté ? (REPONSES-1240, D965)

Contexte : tu as répondu « Ouvrier des Templiers : le paysan commun » (D965) : le Forum templier produira le Paysan de l'Aube (une cellule de données). Mais D91 (et § 7.1 / § 13.1 du GDD) dit que les Templiers ont un **Frère convers à la place du Paysan** (se défend bien, collecte plus vite pendant une croisade), et cette unité n'existe pas encore dans les données.

## Q1 : le Paysan commun est-il provisoire ou définitif ?
- A (recommandée, valeur par défaut) : **provisoire** : les Templiers produisent le Paysan commun maintenant, le Frère convers reste le but de D91 et viendra plus tard (lignes de `Placeholders.txt` : « ouvrier templier = Paysan commun, en attendant le Frère convers »). D91 et § 7.1 ne changent pas.
- B : **définitif** : le Paysan commun est l'ouvrier des Templiers pour de bon ; D91 est modifiée (plus de Frère convers : les Templiers perdent « se défend bien » et « collecte plus vite pendant une croisade »), § 7.1 / § 13.1 corrigés, et le rôle « Travailleur » n'a plus que la variante Zombie (D20).
- Autre : à préciser.

Conséquence visible : aucune dans le jeu aujourd'hui (le Paysan commun est produit dans les deux cas) ; la différence est ce qu'on dessine et code ensuite (un Frère convers ou rien) et la ligne de `Placeholders.txt`.

Recommandation : A.
Valeur par défaut codée : le Paysan commun est ouvert aux Templiers par UNE cellule de données (`UnitTypes.csv`, colonne Faction de `Peasant` = `Dawn;Templars`), à coder par la ligne `[ ]` en tête de `Auto_Journey_File.md` ; D91 inchangée. La case est A et le raccourci A (1re unité produite du Forum), la Croisade reste sur Q : aucune question là-dessus.

Réponse (2026-12-01, REPONSES-1240) : « Frère convers : C, on le cree en priorité ». L'option C n'était pas listée ; lecture retenue par la session principale (pas une citation) : le Frère convers est créé en priorité, D91 reste valable, le Paysan commun (D965) n'est que provisoire jusqu'à son arrivée et n'est pas annulé. Enregistré : GDD D966 ; lignes `[ ]` tout en tête de `Auto_Journey_File.md` ; valeurs à choisir : `Retours\Q-frere-convers-1250.md`.
