# [À ESSAYER] E-knight_defi_redirect : le Chevalier Vertueux lance le Défi (touche W) et prend 100 % des coups portés à un allié à 8 m ou moins pendant 8 s

STATUT : VU À L'ÉCRAN   (2 PNG ouverts et vus + journal de la redirection ; l'état du jeu est celui de aube-1520 @ a60308fa)
GESTE: réel   (la touche W est un vrai événement clavier `hol.UI.Key W 0 0.1` sur la case 8 de la grille ; la sélection du Chevalier se fait par `hol.Select.Type VirtuousKnight`, pas par un clic : voir NON VÉRIFIÉ)
SON: non entendu   (-nosound, aucun son de Défi n'existe)
branches: aube-1520

Pré-vol (2026-12-09 10:16, agent FARAMIR-1016, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Faramir, aube-1520 @ a60308fa, sans C++) : `preflight.ps1 knight_defi_redirect` PASS (26 s, 2 PNG, Sanity OK, binaire à jour). Rejeu `play.ps1 knight_defi_redirect -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir` : le jeu s'est fermé seul après 19,5 s.
Journal du rejeu (Saved\Logs\HeroesOfLiberty.log) : `Grid: knight challenge (ability 2, Knight 13)`, `Unit ability: #13 VirtuousKnight challenges (until step 177, 800 cm)`, `RpcUnitAbility: Knight challenge cast by the Knight 13 of slot 0`, puis trois fois `Combat: redirect to #13 VirtuousKnight takes 8` : 147, 139, 131 PV restants (155 au départ) ; `Sanity: OK (45 steps, 17 units followed)`. Chaque coup de 8 est pris en entier par le Chevalier (100 %, contre 30 % sans Défi).
PNG OUVERTS et vus (C:\Users\baudo\Documents\HeroesOfLiberty-Faramir\Saved_Tests\Screenshots\WindowsEditor\HOL\ et Saved\Screenshots\WindowsEditor\HOL\) :
- knight_defi_redirect_before.png : le Chevalier Vertueux sélectionné (bloc du bas « Chevalier Vertueux », PV 155 / 155), un anneau blanc de 8 m autour de lui, un Lancier allié bleu dans l'anneau à sa droite, aucun ennemi ; la case W de la grille porte « Défi » (active).
- knight_defi_redirect_after.png (rejeu play) : l'anneau est devenu JAUNE (Défi en cours), trois Lanciers rouges collés à l'allié bleu à droite de l'anneau ; PV du Chevalier 131 / 155 (il n'a pas bougé, aucun ennemi ne le touche), la case W est grisée avec « Défi 44 s » (recharge) ; l'allié n'a aucune perte lisible. La note 1 reste affichée en haut (note en retard sur l'image, cosmétique).
NON VÉRIFIÉ : la barre de vie de l'allié (trop petite pour la lire ; aucun PV d'allié lu au journal, seule la redirection côté Chevalier l'est), la fin du Défi à 8 s et le retour aux 30 % (le scénario s'arrête à 3 s), la mort du Chevalier sous un grand nombre d'ennemis (D1010 : « il peut mourir vite »), le son, la sélection du Chevalier par un vrai clic (hol.Select.Type), et l'exclusion des héros.

Ce qu'il faut regarder : Chevalier sélectionné, touche W ; l'anneau devient jaune, trois ennemis frappent l'allié proche et ce sont les PV du Chevalier qui baissent (journal « redirect to #<Chevalier> ... takes 8 »), pas ceux de l'allié.
Commande complète (règle 13, copiable telle quelle) : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Faramir\Tools\Scenarios\play.ps1 knight_defi_redirect -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...` (D1010 : le Chevalier meurt-il trop vite ? valeur à régler : `ActiveChallengePercent`).
