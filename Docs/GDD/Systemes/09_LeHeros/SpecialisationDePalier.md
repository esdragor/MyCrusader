# 9.5 Spécialisation de palier *(D07, D179, D332, D333, D683, D684, D785)*

[GDD](../../../../GDD.md) > [Le héros](../09_LeHeros.md) > Spécialisation de palier

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

**Ouverture d'un palier *(décision D07)* : un tronc commun et une spécialisation.**

Chaque palier (1, 2 et 3) ouvre :

1. **Un tronc commun**, garanti pour toute la faction : bâtiments et technologies essentiels, dont **les réponses de base aux contres**. Un joueur n'est jamais privé de réponse à cause d'un choix de spécialisation.
2. **Le choix d'une spécialisation parmi 2** : un bâtiment majeur, ou une branche de technologies et d'unités. Ce choix est définitif pour la partie. *Templiers :* la spécialisation est le choix d'une commanderie (D90, § 13.7).
   - **Comment on choisit *(décision D332)* : dans l'interface, quand on veut.** À l'ouverture du palier (pour le palier 2, une fois le choix du palier 1 appliqué, D785), un bouton s'allume dans le HUD (emplacement de faction, D201) ; le joueur choisit **quand il le décide**, **gratuitement**, mais **définitivement** une fois appliqué ; **le déblocage prend du temps** *(D684, révise « instantanément »)* : on clique, le déblocage se lance au Forum et **au bout de 30 / 45 / 60 s (paliers 1 / 2 / 3)** le choix est appliqué ; **annulable sans coût avant la fin**. Ce qui dépend du choix (bâtiments, unités, contingent templier) arrive à ce moment-là. Le choix est **séparé des bâtiments** : un bâtiment débloqué par une spécialisation (*Chapelle de campagne*, D335) reste un bâtiment ordinaire, constructible autant de fois que sa règle le permet *(remarque de l'utilisateur : un bâtiment qu'on construit plusieurs fois ne peut pas servir de choix de palier)*. Attendre a de la valeur : s'adapter après avoir éclairé l'adversaire, comme garder des points de talent (D103). Modèle : le groupement tactique de *Company of Heroes 3* ; nos paliers arrivent avec le niveau du héros (§ 9.1), sans recherche de passage d'âge sur laquelle greffer le choix (façon *Age of Mythology*). L'IA choisit selon ses profils de build. 
   - **Lisibilité pour l'adversaire *(décision D333)* : un signe dans le monde.** Comme le veut D203 (inspection seulement), l'adversaire lit la spécialisation à ce qu'il voit : son bâtiment ou son unité quand elle en débloque, sinon **une marque visuelle sur ce qu'elle modifie** *(précision de l'utilisateur : peu coûteuse à fabriquer, par exemple un mur de pierre qui reçoit des bannières)*. Rien sur la fiche du héros, aucune information publique. Écartés : spécialisations listées sur la fiche du héros adverse (seule ou en plus du signe).
   - **Une spécialisation est une technologie ou un bâtiment, et chaque tableau de § 13 le dit *(décisions D335, révisée par D683)*.** *Technologie* : un effet appliqué au choix, rien à construire (choisir dans l'interface suffit : gratuit, appliqué après le délai de déblocage de D684, définitif ensuite). *Bâtiment* : le choix débloque un bâtiment ordinaire, constructible en plusieurs exemplaires et payé en ressources comme tout bâtiment (D683). Son nom (*Lices de l'Aube*, *Monastère*, *Grande Forge*…) reste le nom du choix. **Bâtiment** quand l'effet a besoin d'un **lieu sur la carte** : *Chapelle de campagne*, *Autel de sang*, *Fosse des damnés*, *Cimetière maudit* ; *Passages secrets* et *Nids gardiens* sont des **technologies** (D683, ils étaient des bâtiments en D335). Le signe de D333 se pose **sur ce que l'effet modifie ou sur le bâtiment qui forme les unités concernées** *(précision de l'utilisateur : une icône de trompette au-dessus des Écuries, ou des banderoles dans la cour de l'Écurie)*. Écarté : un bâtiment par spécialisation (~20 à fabriquer, à placer et à faire jouer par l'IA).
   - Écartés (D332) : **choix par la construction**, façon monuments d'AoE4 (la première fondation posée verrouille l'autre option) ; **recherche dans un bâtiment du tronc commun** (taxe de plus à chaque palier).

Conséquences :

- Chaque partie produit un build différent : 2 × 2 × 2 = 8 combinaisons par faction.
- **L'éclairage des troupes adverses gagne de la valeur** : identifier la spécialisation adverse permet de s'adapter.
- Au prototype, chaque palier ouvre son tronc commun et 2 spécialisations.
- L'IA choisit ses spécialisations selon des profils de build.

**Palier 3 *(décision D179)* : « Finir ou renverser ».** Le tronc commun du palier 3 donne à toutes les factions les outils de fin de partie (siège lourd, poudre, technologies finales). Les deux spécialisations de chaque faction sont **opposées** : l'une sert à **conclure** (percée, siège, pression), l'autre à **renverser** (tenir, contre-attaquer, reprendre l'avantage). Le joueur choisit en lisant l'état de la partie ; l'éclairage de l'adversaire gagne encore en valeur. C'est l'application directe des leviers de retour du § 14.2.

- **Exception *(D193, revue par D337)* :** les Héritiers du Feu n'ont pas de choix au palier 3 : une seule option, *L'Héritage* (statistiques de toutes les unités), appliquée automatiquement.
- ⚠️ Vigilance : la voie « renverser » n'est jamais un *rubber band* frustrant pour celui qui mène. Elle aide à tenir et à contre-attaquer, sans punir l'avance adverse (pas de bonus indexé sur le retard).

## Décisions

**D683** (§ 9.5 et § 13, révise D332 et D335, demande et réponses de l'utilisateur du 2026-11-04) : **chaque spécialisation de palier est une technologie ou un bâtiment, et le GDD le dit.** (1) **Règle** : *bâtiment* quand l'effet a besoin d'un lieu à poser et à défendre (le choix débloque alors un bâtiment ordinaire, constructible en plusieurs exemplaires, D332) ; *technologie* sinon (un effet appliqué au choix, rien à construire) ; chaque tableau de § 13.2 à § 13.6 porte l'étiquette en italique à côté du nom. (2) **Classement** : **bâtiments** : *Chapelle de campagne* (Aube), *Autel de sang*, *Fosse des damnés* et *Cimetière maudit* (Légions) ; **technologies** : toutes les autres, dont ***Nids gardiens*** (Dragon, sur les Nids existants) et ***Passages secrets*** (Ombre), que D335 rangeait parmi les bâtiments (réponse de l'utilisateur : « Nids gardiens, techno » ; « Passages secrets techno »). (3) ***Passages secrets*** (réponse de l'utilisateur) : **chaque bâtiment du Cercle reçoit un point d'entrée et de sortie** ; les unités entrent dans l'un et ressortent d'un autre, **le délai pour ressortir étant la distance** entre les deux ; sorties visibles par tous, aucune vision. (4) **Coût** (réponses de l'utilisateur : « si on le choisit dans nos choix, c'est bon » ; « le bâtiment se paie en ressources comme tout bâtiment, il faut juste le débloquer ») : **une technologie de spécialisation ne coûte rien de plus que le choix** (gratuit, aucun point de talent ni ressource en plus ; le délai de déblocage est de D684) ; **un bâtiment de spécialisation se paie en ressources comme tout bâtiment**, le choix ne fait que le débloquer. (Une première lecture « ça coûte le point de talent » a été écartée.) (5) **Templiers** (séance du même jour, « go le faire maintenant ») : les **9 commanderies sont des technologies** : le choix débloque l'unité dans son bâtiment existant (Caserne, Écurie, Champ de tir, Atelier de siège, Chapelle, D334) et son contingent de croisade ; aucune ne demande de lieu à poser. Écartés : tout bâtiment, ou ne marquer que les exceptions de D335.

**D684** (§ 9.5, révise D332, réponses de l'utilisateur du 2026-11-04) : **un choix de palier prend du temps.** « On clique, le déblocage se lance dans le Forum et après X secondes c'est appliqué » : (1) **durée croissante : 30 s (palier 1), 45 s (palier 2), 60 s (palier 3)**, valeurs à régler en test ; elle vaut pour les technologies **et** pour les bâtiments débloqués (qui se construisent ensuite, payés en ressources, D683) ; (2) **en parallèle** : le Forum continue de produire, **une barre à part** dans le HUD de faction (D201) montre le compte à rebours ; écarté : une place dans la file du Forum (D283) ; (3) **annulable sans coût avant la fin** : on peut annuler et rouvrir le choix tant qu'il n'est pas appliqué ; il devient **définitif une fois appliqué** (D07). Reste à régler au chantier : le compte à rebours quand le Forum est à terre, l'IA (choix selon son profil, D332) et le signe visible de la spécialisation (D333) qui n'apparaît qu'à l'application. Écartés : instantané (D332 d'origine), choix non annulable.

> Note de lecture (découpage des docs, D684) : Dans « Reste à régler », le compte à rebours quand le Forum est à terre est tranché par D785 (pause) et la voie de l'IA de l'Aube au palier 1 est fixée provisoirement par D961 ; ordre des paliers : D785 ; place de la barre (sous le bouton permanent) : D823. Réponses du 2026-11-13 sans numéro, citées dans `HOLSpecializationRules.as` : `Q-specialization-switch` = B (cliquer l'autre option remplace celle en cours, délai entier) et `Q-nomad-forum` Q2 = B (en Nomade, le bouton attend le premier forum achevé).

**D785** (§ 9.5 et § 13, choix de spécialisation de palier, précise D332 et D684, 2026-11-12, réponse du 2026-11-12 à `Q-specialization`) : **Q1 C : le palier 1 d'abord : le bouton du palier 2 ne s'allume qu'une fois le palier 1 appliqué** (l'ordre est imposé, une seule barre) ; **Q2 A : le compte à rebours se met en pause quand le Forum est à terre** et reprend où il en était quand le Forum est relevé. Écartés : Q1 A (un déblocage à la fois, recommandé et codé par défaut, à changer), B (deux barres en parallèle) ; Q2 B (le compte continue), C (annulé). Dossier : `SpecializationInProgress.md`.

> Note de lecture (découpage des docs, D785) : « Q1 A (... codé par défaut, à changer) » est périmé : l'ordre imposé (Q1 C) est codé (`PreviousTierFirst = true`, `HOLSpecializationRules.as`).

## Avancement

## Tâches

## Journal

Détail daté, le plus récent en dernier.
