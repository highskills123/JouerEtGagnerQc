# Shadow Siege · journal de développement

Une version correspond à une amélioration jouable, testée séparément.
Branche de suivi : `shadow-siege`. Ne pas modifier les sauvegardes sans test de migration.
Les 18 illustrations de campagne mises de côté ne sont pas requises pour le rendu.

## V21 · Sprites des monstres

- Neuf silhouettes originales, six images par monstre dans une seule planche SVG.
- Les pas suivent la distance parcourue par les unités terrestres; les créatures volantes ont leur propre cadence.
- Le gel arrête la pose et le rendu V20 prend le relais si l'atlas ne charge pas.
- Les points de vie, boucliers, brûlures et phases du boss restent lisibles par-dessus les sprites.
- La compilation Android n'est pas nécessaire entre les jalons.

Régénération de la planche : `python3 tools/draw-enemy-atlas.py`.
Régression : `node --test tests/*.test.cjs`.
Test mobile de la scène de combat : servir `assets/web` sur le port 8765, puis exécuter
`python tests/shadow-siege-sprites.py` avec Playwright et Chromium.

## V22 · Effets de défaite

- Les ennemis se dispersent, éclatent ou laissent des runes selon leur type; un ennemi gelé se brise en glace.
- Le Void Lord a une animation de fin distincte. Le mode mouvement réduit garde un effet discret, sans retarder le résultat.
- Les effets peuvent finir après la vague sans changer le gain d'or, les règles de combat ni les sauvegardes.

## V23 · Routes lisibles dans les douze royaumes

- Le parcours se démarque des cases de construction, même sur les cartes sombres.
- Pierre, rails, bois, glace, racines, basalte ou runes donnent à chaque royaume sa propre piste, avec une palette par carte.
- Des chevrons signalent le sens aux virages. Les chemins et cases jouables restent identiques.

## V24 · Portes et sanctuaires de chaque carte

- Le passage ennemi et le sanctuaire à protéger ont chacun un dessin adapté au décor, du torii de Sakura à l'anneau d'Éclipse.
- Des symboles constants distinguent l'entrée et l'objectif à petite taille.
- Les éléments restent dans leur case et sont mis en cache avec le terrain; ils ne changent pas le chemin ni les collisions.

## V25 · Sprites d'Akira, Yuki et Ren

- Trois silhouettes inédites, avec quatre poses chacune et une arme qui se reconnaît au premier coup d'œil.
- Les héros changent de pose lorsqu'ils frappent et se tournent vers leur cible; une tour sur la même case ne déclenche plus leur pose.
- Le mouvement réduit conserve une pose d'attaque sans rebond ni déplacement du sprite.
- Aucun changement aux dégâts, au déblocage des héros ni aux sauvegardes.

Régénération : `python3 tools/draw-hero-atlas.py`.

## V26 · Les six gardiens ont leurs propres sprites

- Épéiste, mage de glace, archer, sanctuaire, moine et sorcière ont des silhouettes reconnaissables et des poses de frappe distinctes.
- L'orientation suit la cible pendant la frappe; les niveaux et les signaux de combat restent visibles.
- La planche se charge localement. Le jeu conserve son ancien rendu si elle ne charge pas.

Régénération : `python3 tools/draw-guardian-atlas.py`.

## V27 · Comparaison des voies d'ascension

- Avant de choisir Focus ou Spread, les cartes de choix affichent les dégâts, la portée et l'intervalle réels du gardien après spécialisation.
- Une forme et une couleur signalent chaque voie sur le terrain; les commandes vocales et lecteurs d'écran disposent d'un libellé de case avec le gardien et son niveau.
- Les marqueurs survivent à la reprise d'un point de contrôle. Les règles et coûts restent identiques.

## V28 · Les trois formes du Void Lord

- Le boss change de silhouette aux seuils existants : armure, forme enragée à pointes et forme Éclipse à couronne.
- Les auras accompagnent chaque transformation sans changer la vitesse, les boucliers ou les seuils de combat.
- Le mouvement réduit conserve la silhouette et les marqueurs de phase, sans rotation ni battement.

## V29 · Santé, bouclier et phases lisibles

- Le panneau du Void Lord nomme la forme actuelle et sépare santé et bouclier.
- Deux repères montrent les seuils de transformation sur la barre de santé.
- Le lecteur d'écran annonce les changements de phase, sans annoncer chaque variation des points de vie.

## V30 · APK de test Android séparé

- Le jalon Android regroupe les nouveaux sprites, les décors et les signaux du boss.
- L'application **Shadow Siege V30 Test** utilise un identifiant Android différent de celui de la V17; elle ne remplace pas la V17 et ne reprend pas sa sauvegarde.
- Le workflow vérifie l'identifiant, la version, la signature et les ressources avant de déposer l'APK dans GitHub Actions. Cette vérification n'est pas un test sur téléphone.
- Téléchargement : ouvrir la compilation V30 dans Actions et télécharger **ShadowSiege-V30-Test** en étant connecté à GitHub, puis extraire l'APK.

## V31 · Priorités de tir tactiques

- Chaque gardien peut prioriser les soigneurs ou le boss, en plus des quatre réglages existants.
- Si la cible souhaitée est absente, hors de portée ou vaincue, le gardien attaque l'ennemi qui menace le plus le sanctuaire.
- Les réglages se retrouvent après une reprise. Les anciennes sauvegardes gardent leurs priorités et les valeurs inconnues reviennent à « First ».

## V32 · Planifier la défense avant de dépenser

- « Plan placement » permet de comparer plusieurs cases et plusieurs gardiens avant le début d'une vague.
- Le terrain affiche la portée réelle, y compris les reliques actives, et marque les cases du chemin dont le centre est couvert.
- La prévisualisation ne coûte rien. Seul « Deploy » confirme l'achat; les anciens raccourcis de pose restent disponibles.

## V33 · Visée des pouvoirs héroïques

- Pendant la visée, le terrain indique en direct les cases où un pouvoir toucherait un ennemi.
- Les meilleures zones affichent le nombre de cibles et utilisent la portée exacte du héros, y compris la zone plus large de Yuki.
- Le pouvoir part toujours en un seul tap. Une case sans cible ne consomme rien. Les dégâts et les temps de recharge ne changent pas.

## V34 · Reconnaissance avant chaque vague

- Le panneau annonce la taille de la prochaine vague, sa composition, les points de vie, le bouclier et l'armure au départ.
- La reconnaissance réutilise les valeurs du moteur, y compris les modificateurs de difficulté, le mode Survie et le thème des cartes.
- Un conseil dépend des ennemis à venir. Ouvrir le détail ne lance pas la vague et ne dépense rien.

## V35 · Marque de foudre de Ren

- Les ennemis qui survivent à Stormfall portent une marque pendant quatre secondes.
- Les gardiens leur infligent 15 % de dégâts de plus pendant cette fenêtre. L'armure et les boucliers continuent de s'appliquer; la marque ne s'empile pas.
- Un éclair doré signale la marque sur le terrain. Les dégâts directs des trois pouvoirs restent identiques.

## V36 · Fracture de glace de Yuki

- Frozen Realm pose un cristal sur les survivants gelés. Le prochain coup d'un gardien leur inflige 25 % de dégâts supplémentaires et brise le cristal.
- Le bonus ne s'applique qu'une fois par ennemi et disparaît à la fin du gel. Les dégâts directs du pouvoir ne changent pas.
- Un cristal bleu distingue les cibles prêtes à être fracturées.

## V37 · Braises du Dragon d'Akira

- Dragon Slash laisse des braises pendant quatre secondes sur les survivants.
- Si un gardien cible directement un porteur près d'un groupe, la braise se consume et touche jusqu'à trois ennemis voisins. Elle ne déclenche pas d'autre braise.
- Le bouclier et l'armure protègent normalement contre l'explosion. Le coup direct et la brûlure d'Akira gardent leurs valeurs.

## V38 · Interrompre le Voile d’éclipse

- Lorsque le Seigneur du Vide entre en phase Éclipse, il prépare pendant trois secondes un deuxième gain de bouclier, annoncé en haut du terrain.
- Un pouvoir de n’importe quel héros qui touche le boss interrompt le Voile. Les tirs normaux n’interrompent pas la charge. Le premier bouclier de la phase reste inchangé.
- La pause arrête la charge. Le conseil avant une vague de boss recommande de garder un pouvoir prêt.

## V39 · Bilan après chaque vague

- Le bilan affiche les ennemis éliminés, les vies perdues, l’or de combat et le temps de la vague. Le résultat final inclut le bilan de la dernière vague.
- L’or de combat sépare les primes des ennemis du bonus de vague et ne compte pas la vente d’un gardien.
- Le bilan est informatif : ni l’économie ni le format de sauvegarde ne changent. Il se renouvelle au prochain combat.

## V40 · APK Android de test du nouveau combat

- Version de test dédiée : **Shadow Siege V40 Test**. Elle s’installe à côté de V17 et de V30, avec ses propres sauvegardes.
- Le test comprend les combos héroïques, le Voile d’éclipse interruptible et le bilan de vague.
- Le workflow contrôle les régressions, la signature, l’identifiant et la version Android, et compare les ressources de l’APK au code de la V40.

## V41 · Reconnaissance des terrains de campagne

- La carte miniature trace la route réelle entre la porte et le sanctuaire, avant de commencer une mission.
- Le briefing indique les vagues, l’or et les vies de départ pour la difficulté sélectionnée, ainsi que les effets de terrain.
- On peut consulter les missions encore verrouillées sans les débloquer ni toucher à la sauvegarde.

## V42 · Couverture du trajet

- Avant une vague, l’option **Route coverage** affiche le nombre de gardiens à portée au centre de chaque case du chemin.
- Les cases sans défense et celles couvertes par plusieurs gardiens se distinguent par leur nombre et leur contour.
- La portée intègre les améliorations, les spécialisations et les reliques. Les déplacements du héros et le lancement de la vague ne sont pas modifiés.

## V43 · Meilleurs emplacements en un tap

- Le mode de planification suggère trois cases pour le gardien sélectionné.
- Le classement privilégie les nouvelles cases de trajet couvertes, puis la portée totale sur le trajet. À égalité, il favorise une position qui couvre plus loin vers le sanctuaire.
- Toucher une suggestion ouvre une prévisualisation sans dépense. Il faut toujours confirmer l’achat.

## V44 · Promontoires de Sakura Gate

- Trois cases signalées par un losange rose donnent +0,35 case de portée au gardien qui y est installé.
- La carte de reconnaissance, le planificateur, les statistiques du gardien et le combat utilisent le même bonus de terrain.
- Aucun coût supplémentaire. Les sauvegardes restent compatibles : le bonus dépend de la carte et de la case, pas d’une nouvelle donnée enregistrée.

## V45 · Lanternes de Moon District

- Trois cases marquées d’un croissant réduisent de 15 % le délai entre les attaques d’un gardien. Le bonus se cumule avec les reliques et les améliorations, sans changer les dégâts d’un coup.
- Le planificateur affiche le délai exact avant l’achat. Les suggestions signalent les cases de terrain spéciales lorsqu’elles figurent dans le classement.
- L’effet s’applique à Moon District, pas aux autres cartes du même thème.

## V46 · Courant de Crimson Shrine

- Trois cases marquées d’un chevron annoncent un tronçon où les ennemis avancent 18 % plus vite.
- Le bonus cesse à la sortie et les pouvoirs de gel fonctionnent encore. On peut couvrir le tronçon avec du contrôle ou concentrer les gardiens à la sortie.
- Les cases sont visibles dans le briefing et sur le terrain; le trajet, les vagues et les récompenses restent inchangés.

## V47 · Évents de dégel de Frozen Peaks

- Sur le tronçon balisé, le terrain ne protège plus les ennemis contre le ralentissement. Un gardien de givre peut mieux y contrôler le passage.
- Les résistances propres à certains ennemis et le pouvoir de gel de Yuki restent inchangés.
- Le briefing indique l’exception. Crystal Abyss conserve sa résistance de terrain sur tout son trajet.

## V48 · Le feu contre Spirit Forest

- Les brûlures de l’Ember Witch ou d’Akira arrêtent temporairement la régénération naturelle des ennemis sur cette carte.
- Les soins des chamans fonctionnent encore. Une fois le feu éteint, la régénération du terrain reprend.
- Le briefing et le terrain expliquent la règle. Jade Labyrinth garde son comportement actuel.

## V49 · Sceaux brise-boucliers de Void Citadel

- Trois cases violettes augmentent de 25 % les dégâts que les gardiens infligent aux boucliers.
- Le bonus est réservé aux boucliers : il ne renforce ni les coups sur un ennemi sans protection, ni la portion du coup qui atteint sa vie après la rupture du bouclier.
- Les sceaux sont visibles au briefing et sur le terrain. Les boucliers de départ, les coûts et les pouvoirs des héros ne changent pas.

## V50 · APK Android de test des terrains

- **Shadow Siege V50 Test** s’installe séparément de V17, V30 et V40 et a ses propres sauvegardes.
- Ce jalon regroupe la reconnaissance de carte, la couverture du trajet, les suggestions de placement et les règles des six premiers terrains.
- En plus des tests de régression, le flux Android vérifie la signature, l’identité de l’APK et l’intégrité des fichiers web embarqués.

## V51 · Équipement et comparaison par héros

- L’inventaire affiche les trois emplacements du héros sélectionné ainsi que la puissance de chaque objet équipé.
- Avant d’équiper une pièce, le joueur voit le gain ou la perte de puissance et si l’objet appartient à un autre héros.
- Les filtres affichent tout, les objets non équipés ou ceux du héros actuel. Ils ne changent ni les objets ni les sauvegardes.

## V52 · Protection des objets et recyclage confirmé

- Un bouton protège les pièces qu’on veut garder, même quand elles ne sont plus équipées. L’état est conservé à la reprise.
- Recycler demande une confirmation qui indique la pièce et les fragments reçus. Annuler ne change ni l’inventaire ni les fragments.
- On ne peut recycler une pièce équipée ou protégée; les anciennes sauvegardes restent utilisables.

## V53 · Comparer un rang de compétence avant de l’acheter

- La maîtrise du héros affiche les dégâts d’attaque, les dégâts du pouvoir et son délai de recharge, avant et après le prochain rang.
- Le calcul utilise le héros et l’équipement réellement sélectionnés. Il affiche les valeurs du début du combat, avant l’armure des ennemis et les reliques.
- Le moteur de combat et l’aperçu utilisent le même calcul. Les coûts, effets et plafonds existants ne changent pas.

## V54 · Comparer les armes à la forge

- Avant de dépenser des fragments, on voit la prochaine rareté, les nouveaux dégâts d’attaque et de pouvoir, et les fragments qui resteront.
- Si le solde est insuffisant, la forge affiche le nombre de fragments qui manque. Aucun achat n’est fait sans confirmation dans le jeu.
- Les prix, la puissance et la rareté maximale restent inchangés.

## V55 · Progression permanente du héros

- L’équipement affiche l’XP manquante pour le prochain rang et la progression depuis le dernier.
- En fin de bataille, le bilan distingue le niveau de combat de l’XP permanente et annonce les rangs et points de maîtrise gagnés.
- Les seuils, le plafond et les récompenses restent les mêmes. Revenir sur le résultat ne crédite pas l’XP une deuxième fois.

## V56 · Reçu des objets et fragments de bataille

- Le bilan annonce la pièce réellement ajoutée à l’inventaire et sépare les fragments gagnés par les éliminations du bonus de victoire.
- Si l’inventaire est plein, le jeu le dit clairement. Sous dix ennemis éliminés, il explique le seuil requis pour un objet.
- Les chances de butin, les plafonds et les récompenses restent identiques.

## V57 · Fabriquer une pièce d’équipement précise

- Les fragments gagnés en jeu permettent de fabriquer une armure, une bague ou une amulette sans attendre un butin aléatoire.
- Une pièce commune coûte 12 fragments, et une pièce rare en coûte 22. L’aperçu indique la puissance et le solde restant, sans dépense avant confirmation dans le jeu.
- La pièce arrive non équipée. Un solde insuffisant ou un inventaire plein empêche la fabrication.

## V58 · Suggestions pour équiper son héros

- L’inventaire propose la meilleure pièce non équipée pour chaque emplacement qui peut gagner de la puissance.
- L’aperçu indique les remplacements et le gain total. Une confirmation applique l’ensemble; les anciennes pièces reviennent dans l’inventaire.
- Le jeu ne retire jamais automatiquement une pièce équipée sur un autre héros. Une sélection devenue obsolète doit être revue.

## V59 · Affiner une pièce déjà obtenue

- La forge peut améliorer une pièce existante d’un seul niveau de rareté. La pièce conserve son emplacement, son héros et sa protection contre le recyclage.
- L’aperçu montre le gain de puissance, le coût et le solde après confirmation. Aucune seconde pièce n’est créée.
- Une pièce mythique est au maximum. Le jeu empêche la dépense si les fragments manquent.

## V60 · APK Android de test de la progression

- La V60 regroupe les comparaisons d’équipement, la protection des objets, l’aperçu des compétences et de la forge, la fabrication et l’affinage.
- **Nouvelle partie sur V60.** Elle s’installe à côté des versions précédentes sans les remplacer. Les sauvegardes de V17, V30, V40 et V50 ne sont pas importées.
- Le rechargement d’une sauvegarde dans V60 est vérifié dans Chromium mobile. La signature, les ressources et l’identifiant Android sont vérifiés par le workflow. Aucun test d’installation sur téléphone n’est revendiqué.

## V61 · Terrain d’entraînement

- Trois vagues courtes sur Sakura Gate : ennemis rapides, mélange armure/soigneur, puis un boss avec escorte.
- On peut essayer ses héros et gardiens avec un budget d’essai. Ni pièces d’arcade ni progression permanente ne sont attribuées.
- L’entraînement n’écrit pas et n’efface pas la sauvegarde de campagne.

## V62 · Exercices de vitesse et de boucliers

- Le terrain d’entraînement propose trois scénarios : patrouille équilibrée, passage rapide à Crimson Shrine ou boucliers à Void Citadel.
- Chaque exercice a sa propre composition de vagues, son terrain et son budget de départ. La reconnaissance annonce ce qui arrive réellement.
- Les missions de campagne restent verrouillées et les exercices n’accordent aucune récompense permanente.

## V63 · Records personnels à l’entraînement

- Un exercice réussi conserve localement le meilleur pourcentage de vie du sanctuaire, séparément pour chaque difficulté et scénario.
- Un résultat égal, moins bon, ou une défaite ne remplace pas le record. Un bonus de vie ne favorise pas artificiellement la comparaison.
- Le record s’affiche au résultat et au choix d’exercice, dans un stockage isolé des pièces, de la progression et de la reprise de campagne.

## V64 · Défis à équipement fixe

- Le terrain d’entraînement offre un équipement fixe : Akira pour la patrouille, Yuki pour la vitesse, Ren pour les boucliers.
- Les essais commencent au rang 1 sans équipement, talents ni bonus de campagne. À difficulté égale, on retrouve les mêmes conditions de départ.
- Les records de ce mode sont séparés de ceux joués avec son propre équipement. La reprise de campagne ne change pas.

## V65 · Trois lanternes

- Nouveau défi de trois vagues à Moon District : trois gardiens actifs au maximum, peu importe le niveau ou l’équipement.
- Le compteur suit les placements et ventes. À la limite, on peut encore comparer les cases, mais pas déployer avant de libérer une place.
- Le défi possède ses propres records. La limitation ne s’applique pas aux autres entraînements ni à la campagne.

## V66 · Défi du jour hors ligne

- Un des quatre exercices tourne chaque jour entre difficulté Story et Elite, avec un héros imposé sans bonus de campagne.
- Le défi change à minuit selon l’heure locale de l’appareil. Un écran laissé ouvert montre le nouveau défi avant de le lancer; une partie commencée la veille reste jouable.
- Le meilleur résultat du jour est local, séparé des records d’entraînement et des récompenses de campagne.

## V67 · Objectifs tactiques

- Les quatre exercices demandent chacun une performance différente : protéger au moins 80 % du sanctuaire, ne rien laisser passer en première vague, éliminer tous les Sentinels ou gagner sans vendre de gardien.
- Le défi quotidien reprend l’objectif de l’exercice choisi. Le jeu affiche le compteur pendant la bataille et le verdict au résultat, sans modifier les conditions de victoire.
- Aucun bonus de campagne, aucune pièce et aucune nouvelle écriture de sauvegarde ne sont liés à ces objectifs.

## V68 · Bilan complet d’un exercice

- La fin d’un entraînement ou d’un défi du jour montre toutes les vagues jouées : ennemis vaincus, vies perdues, or de combat et durée.
- Une défaite indique la vague où le sanctuaire est tombé. Les vagues non jouées ne sont pas comptées.
- La campagne garde son bilan de dernière vague. Les bilans d’exercice ne sont pas enregistrés dans les sauvegardes.

## V69 · La purge de Spirit Forest

- Cinquième exercice : trois vagues de soigneurs, d’unités blindées et d’un Void Lord en finale. Le terrain applique sa régénération habituelle; les brûlures peuvent la bloquer.
- Le mode à équipement fixe confie Akira au joueur; le bonus exige de vaincre les sept Shamans et de défendre le sanctuaire.
- L’exercice a ses propres records et ne déverrouille pas Spirit Forest dans la campagne. La rotation quotidienne originale de quatre exercices reste inchangée.

## V70 · APK Android de test des modes et défis

- Regroupe les cinq exercices, l’équipement fixe, les records, le défi du jour, les objectifs tactiques et les bilans par vague.
- Nouvelle partie dans un paquet Android séparé. Les sauvegardes des anciens APK ne sont pas importées.
- Le workflow valide les tests de régression, l’identifiant et la signature Android et les ressources incluses. Un test physique n’est pas revendiqué.

## V71 · Accès rapide aux modes

- Quatre raccourcis en haut de l’écran mènent à la campagne, aux exercices, au défi du jour ou à Endless War.
- Une bataille sauvegardée ajoute un raccourci indiquant le royaume et la prochaine vague. Toucher le raccourci ne lance ni n’écrase la bataille.
- Les raccourcis transfèrent le focus à la section visée sans changer de page. L’onglet des améliorations permanentes devient « Talents » pour éviter la confusion.

## V72 · Indicateurs de combat

- Le terrain indique clairement la prochaine vague pendant la préparation, puis la vague active ou la pause.
- L’état du sanctuaire s’affiche aussi en mots quand ses vies tombent à la moitié ou au quart, sans dépendre de la couleur.
- La barre mesure uniquement la vague active, et sa valeur est lisible avec un lecteur d’écran. Aucun changement aux règles ou à la sauvegarde.

## V73 · Signaux sonores facultatifs

- Des sons courts signalent le départ d’une vague, une compétence, la fin de vague et la victoire ou la défaite.
- Désactivés par défaut; le bouton d’activation garde le choix local. Les repères visuels restent disponibles sans son.
- Les sons sont produits dans le jeu, sans téléchargement ni service externe.

## V74 · Alertes sonores tactiques

- Un son distinct signale la charge d’Eclipse Ward, et un autre signale un sanctuaire qui passe au niveau critique.
- Les alertes se déclenchent au changement d’état, pas en boucle ni après un simple repositionnement. Elles respectent le bouton son et restent silencieuses en pause.
- Les indications visuelles et les mécaniques d’interruption du boss restent inchangées.

## V75 · Volume des effets

- Trois niveaux indépendants du bouton silence : Doux, Normal et Fort. Le réglage s’applique aux sons de combat ainsi qu’aux alertes.
- Un court aperçu se joue seulement si le son est déjà activé. Modifier le volume n’enlève jamais la sourdine.
- Le niveau choisi reste après rechargement, sans toucher à la progression.

## V76 · Effets visuels calmes

- Un réglage local retire les pétales et autres particules d’ambiance, réduit les mouvements des sprites et remplace les grands effets par des repères fixes.
- Les ennemis continuent leur trajet, les zones de compétence restent visibles et les règles de combat ne changent pas.
- Si l’appareil demande de réduire les animations, le jeu respecte ce choix. Le réglage personnel reste mémorisé séparément.

## V77 · Blasons des douze royaumes

- Chaque royaume a un blason vectoriel distinct : torii, lanterne, bouclier, cristal et autres silhouettes dessinées pour leur décor.
- Le même repère apparaît dans la liste de campagne, la reconnaissance et l’en-tête du combat, même sans illustration de fond.
- Les blasons sont statiques en mode calme comme en mode normal. Les chemins et les cases jouables ne changent pas.

## V78 · Symboles d’état en combat

- Les marques de feu, de gel et de foudre ne se superposent plus lorsqu’un ennemi cumule plusieurs effets.
- Un symbole distinct indique aussi une brûlure sans braise, un gel sans sceau ou un ralentissement. Une légende les explique sans masquer le terrain.
- Les marqueurs fonctionnent en mode calme. Les dégâts, durées et barres de bouclier restent inchangés.

## V79 · Réglages en pleine bataille

- Un panneau compact donne accès au volume et aux effets visuels depuis le terrain. Le bouton de sourdine reste accessible sans ouvrir le panneau.
- Changer un réglage ne quitte pas la bataille, ne redémarre pas la vague et ne change pas l’état de pause.
- Les commandes gardent le focus clavier et les réglages restent les mêmes dans le menu et en jeu.

## V80 · APK Android de l’interface et de l’ambiance

- Regroupe les raccourcis, le nouveau suivi de vague, les sons et leur volume, le mode calme, les blasons des douze royaumes et les repères d’état.
- Le menu des réglages reste accessible pendant le combat. Le nouveau paquet Android s’installe à côté des anciens; leur progression n’est pas importée.
- Le workflow vérifie les tests de régression, la signature, l’identité et les ressources de l’APK. Les tests tactiles utilisent Chromium mobile, pas un téléphone physique.

## V81 · Réutilisation du décor

- La route, le sol et les monuments d’une carte sont dessinés une fois, puis réutilisés quand on place un gardien, ouvre les réglages ou met la vague en pause.
- Le jeu garde jusqu’à trois décors récents en mémoire. L’arrivée d’une illustration remplace uniquement le décor de la carte concernée.
- Les personnages, effets, hitboxes et sauvegardes restent indépendants. Le test compte les reconstructions de décor, sans prétendre mesurer la vitesse sur un téléphone physique.

## V82 · Illustration de combat à la demande

- Seule l’illustration du royaume ouvert est chargée par le moteur de combat, au lieu de lancer les douze d’un coup.
- Le décor vectoriel s’affiche sans attendre; une image manquante ne bloque ni le terrain ni les placements. Une commande ne relance pas la même demande.
- Le changement concerne les images du combat. Les vignettes du menu et le chargement des sprites restent inchangés.

## V83 · Moins d’écritures de sauvegarde

- L’ouverture d’un panneau ou la prévisualisation d’un placement ne réécrit plus un point de contrôle identique.
- La formation, l’or et les autres changements sauvegardables sont toujours écrits dès la préparation. Un échec d’écriture peut être retenté au prochain affichage.
- Les anciens points de contrôle restent lisibles; le texte d’interface n’a jamais été nécessaire pour reprendre une bataille.

## V84 · Copie locale du point de contrôle

- Lors d’une sauvegarde réussie, le jeu garde une deuxième copie locale de la bataille. Rien n’est transmis.
- Si le point principal devient illisible, le jeu propose explicitement la copie valide. Il ne ressuscite pas une bataille terminée ou effacée.
- L’entraînement n’écrit pas de copie de campagne. Les anciens points de contrôle restent lisibles sans conversion.

## V85 · Validation de la reprise

- Avant de relancer une bataille, le jeu vérifie le mode, le héros, les gardiens et leurs cases. Un point de contrôle incohérent laisse place à la copie locale valide de la V84.
- Les anciens gardiens sans identifiant ou sans priorité de ciblage reçoivent une valeur compatible. Les champs secondaires invalides ne troublent plus l’affichage.
- Aucun changement au format de la progression de campagne. La reprise et le ciblage des parties existantes sont vérifiés.

## V86 · Export local de la campagne

- Le menu propose un texte de sauvegarde à copier. Il contient les médailles, les héros, l’équipement, les défis et les records du mode sans fin de cette installation.
- L’export n’écrit rien et ne transmet rien. Les points de contrôle de bataille, records d’entraînement, données de compte et pièces arcade sont exclus.
- L’import n’est pas encore disponible. Le bouton ne permet pas de récupérer la progression d’une ancienne APK installée séparément.

## V87 · Aperçu d’une copie de campagne

- Collez le texte d’export pour vérifier son format et afficher un aperçu des royaumes terminés, des médailles et de l’équipement.
- Une copie tronquée, trop longue, issue d’un format non pris en charge ou contenant des données inattendues est rejetée.
- La vérification n’écrit ni la copie ni la progression dans le stockage local. Elle ne restaure pas encore la campagne.

## V88 · Restaurer la campagne dans une nouvelle installation

- Une copie vérifiée peut être restaurée après une confirmation distincte. Le jeu refuse de remplacer une campagne ou une bataille locale, même si son contenu est illisible.
- Seule la progression de Shadow Siege est écrite. Les pièces arcade, les comptes, les records d’entraînement et les points de contrôle de bataille restent séparés.
- Un export créé par la V86 ou une version compatible est nécessaire. Les anciennes APK restent séparées et ne sont ni lues ni modifiées.

## V89 · Aperçu rapide avant la reprise

- Le point de contrôle apparaît près des raccourcis. On voit la vague, le héros, la difficulté, les gardiens, les vies du sanctuaire et l’or avant de reprendre.
- Une copie de secours est signalée clairement. Le mode sans fin est distingué de la campagne.
- Consulter l’aperçu ou activer son raccourci n’écrit pas dans la sauvegarde. La partie reprend en préparation, avant la prochaine vague.

## V90 · APK Android de test

- Regroupe les améliorations de reprise (V83–85 et V89), le chargement des décors (V81–82) et les copies de campagne (V86–88).
- La V90 s’installe à côté des anciennes versions. Conservez les anciennes applis : la V80 et les versions antérieures ne peuvent pas exporter leur progression avec ce nouveau menu.
- Une copie compatible restaure la campagne dans une installation qui n’a pas encore de sauvegarde. Elle n’inclut pas la bataille active, les records d’entraînement ni les pièces arcade.
- Les tests de copie et de reprise utilisent Chromium mobile. Le workflow Android vérifie séparément la signature, l’identité et les ressources embarquées.

## V91 · Ciblage tactile

- Les six priorités de ciblage sont disposées en deux rangées sur petit écran et les boutons mesurent au moins 44 pixels de haut.
- Le bouton reste sélectionné et garde le focus après l’action; sa description précise la priorité appliquée.
- Le test à 320 pixels vérifie le toucher, le clavier, la reprise et le choix réel de cible. Aucun changement aux dégâts ou aux sauvegardes.

## V92 · Pause au retour dans le jeu

- Une vague active se met en pause si la page devient invisible. Au retour, le joueur reprend quand il est prêt, sans accélération liée au temps passé ailleurs.
- Une pause manuelle reste une pause manuelle. La préparation et les points de contrôle ne changent pas.
- Le test simule les événements de visibilité dans Chromium mobile; le comportement en arrière-plan d’un téléphone Android n’est pas encore testé.

## V93 · Reprendre depuis le haut du terrain

- Après une pause automatique, le bouton de reprise est à côté du message au-dessus du terrain. Le bouton de pause ordinaire reste disponible.
- Après activation, le focus retourne à l’état de la vague plutôt que de se perdre quand le bouton disparaît. Rien ne démarre sans action du joueur.
- Le parcours à 320 pixels vérifie la reprise tactile et la conservation du point de contrôle. Pas de test sur téléphone physique.

## V94 · Confirmation intégrée avant de quitter une bataille

- Le bouton Maps montre un choix dans le jeu au lieu d’ouvrir une boîte de dialogue du navigateur. La vague se fige pendant la décision.
- Annuler ne change pas la formation ni le point de contrôle. Confirmer revient aux cartes; une vague en cours se rejoue depuis le dernier point disponible et les exercices ne reprennent pas.
- Le parcours à 320 pixels vérifie l’annulation, la pause et le retour au point de contrôle sans écrire par-dessus.

## V95 · Ne pas remplacer une bataille par mégarde

- Depuis le menu des cartes, démarrer une mission ou le mode sans fin montre le point de contrôle existant et la destination avant de remplacer quoi que ce soit.
- Annuler conserve la bataille et remet le focus au bouton de départ. Si le point de contrôle change pendant la confirmation, la nouvelle copie est affichée et il faut confirmer à nouveau.
- Seul le point de contrôle de bataille est remplacé après confirmation. Les médailles, l’équipement et les records de campagne demeurent intacts.

## V96 · Signaler les échecs de sauvegarde

- Le jeu distingue un point de contrôle non enregistré d’une copie de secours non mise à jour. La formation en mémoire reste disponible.
- En préparation, le bouton de nouvelle tentative réessaie l’écriture sans démarrer de vague. L’avertissement s’enlève quand l’écriture réussit.
- Les tests simulent les deux pannes séparément. L’entraînement ne sauvegarde pas de bataille et les actions d’interface ne provoquent pas d’écriture redondante.

## V97 · Copier une sauvegarde en un geste

- Après un appui sur Copier, le texte de campagne est envoyé au presse-papiers local si l’appareil le permet.
- Si la copie automatique est indisponible, le texte est sélectionné pour la copie manuelle. Le jeu n’annonce pas un succès quand le navigateur refuse.
- Aucune écriture de progression et aucun envoi réseau. Le parcours Chromium mobile couvre l’API de copie, le refus et le chemin de compatibilité.

## V98 · Vérification mobile automatique

- À chaque changement sur la branche, neuf parcours Chromium mobile vérifient les commandes tactiles, la pause, la reprise, le remplacement du point de contrôle, les copies de campagne et l’isolation de l’entraînement.
- La suite précédente reste active. Le script peut être lancé localement avec `bash ci/shadow_mobile_smoke.sh` après installation de Playwright et Chromium, ou avec `CHROMIUM_PATH` pour un Chromium existant.
- Ce contrôle ne change pas la progression et ne remplace pas un essai dans le WebView sur Android.

## V99 · Vérifier le passage de V90 à la prochaine installation

- La suite mobile inclut maintenant un export produit par le code de la V90 (commit `b11eaff80e52`) à partir d’une progression fictive, sans données de joueur.
- L’import dans une nouvelle partie rend les royaumes et l’équipement disponibles après redémarrage. Une bataille existante suffit à bloquer l’import, sans devoir terminer une mission.
- Le menu précise quand restaurer la copie. Cette vérification utilise le code Web de la V90 dans Chromium mobile, pas deux APK installées sur un téléphone.

## V100 · APK finale de test Android

- Le paquet V100 est distinct de la V90 et des versions antérieures. Il n’écrase ni l’application ni sa sauvegarde; ce jalon ne publie pas sur Google Play.
- Regroupe la pause automatique, la reprise tactile, les confirmations de sortie et de remplacement, le signalement des erreurs de sauvegarde et la copie de campagne en un geste.
- Depuis V90 : dans **Campaign backup**, sélectionnez puis copiez le texte. Dans une V100 vierge, ouvrez **Campaign backup → Check a backup**, collez et vérifiez la copie, puis confirmez la restauration. Une bataille en cours, les pièces arcade et les records d’entraînement ne sont pas transférés.
- Le workflow contrôle l’identité Android, la signature et les ressources embarquées, puis joue dix parcours Chromium mobile à partir des fichiers extraits de l’APK. Ce n’est pas un essai sur téléphone.

## V101 · Shadow Siege en vedette dans l’application

- L’accueil et l’arcade ouvrent avec une bannière Shadow Siege et un bouton de jeu. Les autres jeux restent accessibles sans carte en double.
- La bannière indique la présence d’une bataille sauvegardée et ouvre le menu du jeu sans lancer ni écraser de partie.
- L’accueil conserve les sections de portefeuille, de bonus et d’offres. La navigation et la reprise sont testées à 320 pixels.

## V102 · Accueil Play & Earn plus léger

- Le jeu reste en tête. Une seule carte rassemble le check-in et le défi du jour, puis l’accueil présente les autres jeux avant les sections liées au portefeuille.
- Le récapitulatif sépare les pièces d’arcade du solde USD. L’historique et les retraits restent dans le portefeuille; les offres et le bonus existant restent accessibles.
- Le test sur écran étroit vérifie les actions du jour, l’accès au portefeuille et aux offres, sans modifier les règles de récompense.

## V103 · Des jeux plus faciles à trouver

- L’arcade garde Shadow Siege en vedette, et sépare les autres jeux en deux catégories avec un bouton pour tout afficher.
- Les boutons sont dimensionnés pour le téléphone. Le filtre reste sélectionné en revenant d’un jeu, et l’onglet actif est annoncé même dans les sous-écrans.
- Les cartes des jeux utilisent leurs motifs et symboles intégrés plutôt que des images absentes du paquet. Le test couvre le toucher, les six autres jeux, le retour et la persistance du filtre pendant la session.

## V104 · Lantern Warden

- Un nouveau monstre avec un sprite original à six images protège les alliés proches : 30 % de réduction des dégâts normaux, sans cumul ni protection des boss et des autres Wardens.
- Les liens pointillés restent visibles en mode calme. Le repérage explique comment les briser : cibler le Warden avec la nouvelle priorité ou le geler avec Yuki.
- Il rejoint deux vagues des royaumes avancés et certaines vagues de Survie. Les premières cartes, les exercices et les sauvegardes précédentes gardent leur format.

## V105 · Mirror Husk

- Cette carapace de cristal se brise en deux éclats rapides, chacun avec son propre sprite et un point de dégâts au sanctuaire. Le feu d'Akira ou de l'Ember Witch peut empêcher la division.
- La prime et l'expérience sont versées une seule fois. Le compteur de progression ne recule pas quand les deux éclats apparaissent.
- Le repérage annonce la mécanique. Le monstre rejoint deux vagues de campagne avancée et certaines vagues de Survie, sans modifier les exercices ou le format des sauvegardes.

## V106 · Prism Scribe

- Nouvelle tour de soutien pour 100 pièces d’or de combat. Son rayon inflige 60 % de dégâts supplémentaires aux boucliers et désactive pendant 2,4 secondes les liens des Lantern Wardens touchés.
- Le repérage suggère de combiner la tour et la priorité Wardens. Un symbole indique la coupure des liens, y compris quand les effets sont réduits.
- Sprite original à trois poses; la tour peut être achetée, améliorée et reprise dans une sauvegarde. Les anciennes tours et le format de sauvegarde restent inchangés.

## V107 · Lotus Bell

- Nouvelle tour de contrôle pour 135 pièces d’or de combat. Elle sonne après 0,55 seconde à un endroit précis, blesse et ralentit les ennemis encore dans le cercle. Un virage ou un Mage de givre aide à retenir le groupe.
- Le cercle de préparation reste visible en mode calme. La pause fige le délai, et les résonances de combat sont effacées à la fin de la vague.
- Sprite original à trois poses. La tour se restaure à côté des anciennes formations sans inscrire les résonances dans les sauvegardes.

## V108 · Mirror Empress

- Boss original du Crystal Abyss (vague 8) et de la Survie (vagues 16, 26, etc.). À 60 % de vie, elle invoque deux reflets : leurs liens réduisent de 45 % les dégâts normaux qu’elle subit tant qu’un reflet vit.
- Ses deux formes et les reflets ont des sprites distincts. La barre de vie indique le seuil, le nom du boss et le nombre de reflets; les liens sont lisibles même en mode calme. La priorité Boss cible l’impératrice; First ou des attaques de zone aident à éliminer les reflets.
- Le Void Lord reste inchangé et la campagne de Crystal Abyss a été terminée dans le simulateur. Prochaine étape : rendre la rencontre accessible dès une nouvelle installation sans affecter la campagne.

## V109 · Mirror Court

- Depuis la page principale de Shadow Siege, le bouton Play boss challenge ouvre directement trois vagues au Crystal Abyss, sans attendre de déverrouiller la carte. Akira et deux tours déjà déployées (Prism Scribe et Lotus Bell) sont prêts à affronter le Warden, le Husk et la Mirror Empress.
- Le défi possède un budget d’entraînement, un objectif bonus et son record séparé. Il est également disponible dans Training Grounds. Aucun effet sur la campagne, les sauvegardes ou les récompenses; les anciens défis et la rotation quotidienne sont conservés.
- Le combat a été gagné avec les 15 vies dans le simulateur. Une sauvegarde de campagne synthétique exportée par l’interface de la V100 (commit 32e6832) a été ajoutée aux contrôles de compatibilité de campagne pour le prochain APK.

## V110 · APK Android du nouveau cycle

- Regroupe l’application repensée depuis V101 : Shadow Siege en vedette, accueil simplifié et filtres de l’arcade, plus deux nouveaux monstres, deux nouvelles tours et Mirror Empress.
- Application Android de test séparée, identifiant `com.joueretgagner.jouer_et_gagner.ssv110test`. Le workflow vérifie l’identité, la signature et les octets des fichiers essentiels avant d’exécuter les parcours Chromium sur les assets extraits de l’APK.
- Pour une nouvelle installation : ouvrir Shadow Siege, puis Play boss challenge. Pour importer une progression de V90/V100 : Campaign backup → Check a backup dans une nouvelle installation sans campagne ni bataille sauvegardée. Les anciennes applications restent installables séparément.

La barre de navigation fixe n’utilise plus de translation CSS : le parcours mobile vérifie la cible à l’écran et simule un véritable toucher sur le bouton Arcade après un retour à l’écran contenant une sauvegarde.

Le statut et les fichiers de livraison sont consignés dans les artifacts GitHub Actions du workflow Shadow Siege V110 test APK.

## V111 · Contrôle de l’APK dans Android

- Un workflow Android isolé récupère exactement l’APK V110 signé depuis son artifact (run 50969637379), contrôle le SHA-256 et la signature puis tente de l’installer sur Android 34 x86_64.
- Le parcours ADB utilise les boutons affichés par le WebView : lancement hors ligne, Mirror Court, formation de Sakura Gate, mise en arrière-plan, reprise, redémarrage depuis la dernière préparation et navigation Arcade. Il ne touche aucune donnée réelle.
- Le premier essai a confirmé le téléchargement, le SHA-256 et la signature, mais le runner Ubuntu 26.04 ne trouvait pas sdkmanager. Nouveau passage sous Ubuntu 24.04, avec chemin SDK explicite (run 51232242273). Le résultat de l’émulateur reste à vérifier avant d’affirmer que le parcours Android a réussi.

## V112 · Jouer ou reprendre depuis l’accueil

- La bannière de Shadow Siege sur Accueil et Arcade propose un accès direct à Mirror Court et, si une bataille existe, un bouton pour reprendre sa formation. Le royaume et le numéro de la prochaine vague restent visibles.
- Le bouton Open Shadow Siege conserve l’accès au menu complet. Les actions se réorganisent sur les petits écrans et restent de taille tactile; tous les autres jeux, le portefeuille et les récompenses restent inchangés.
- Le parcours Chromium à 320 px vérifie que le défi ne crée ni ne remplace de sauvegarde, que la véritable formation se retrouve après un retour à l’arcade et qu’un point de contrôle disparu ouvre simplement le menu. 81 tests Node, 38 historiques, 10 contrôles de paquet et 27 parcours Chromium mobile passent localement.

## V113 · Codex des monstres illustré

- Le menu de Shadow Siege comporte un codex repliable avec les 14 ennemis, leurs sprites réels, statistiques de base et conseils contre leurs mécaniques. Les filtres distinguent monstres, boss et invocations.
- Les valeurs proviennent du moteur et distinguent les statistiques de base des valeurs réelles de la vague. Le codex explique notamment les reflets de Mirror Empress, le Ward de Void Lord et les réponses au Lantern Warden.
- Les commandes restent tactiles et lisibles sur 320 px. Ouvrir, filtrer ou fermer le codex préserve la formation et toute donnée de campagne. Les 129 tests automatisés et 28 parcours Chromium mobile passent.

## V114 · Ash Hound

- Ce nouveau monstre accélère de 50 % à mi-vie, sauf s’il est ralenti ou gelé. Une marque de sprint et son sprite original à six poses restent lisibles même lorsque les effets visuels sont réduits.
- Il apparaît dans les vagues 6 et 9 des royaumes à partir du septième et dans certaines vagues de Survie à partir de 13. Les exercices existants et les anciens points de contrôle conservent leur format.
- Le codex et le repérage expliquent les contre-mesures. Le test du moteur vérifie le seuil, le ralentissement, le gel et la pause; Chromium vérifie l’apparition réelle du monstre et de la marque.

Le second essai Android (V111) avait installé le SDK mais échoué avant le lancement, car l’AVD n’était pas trouvé. Le troisième passage (51242541822), avec répertoire AVD explicite, a démarré Android 34. Le parcours de l’APK sur l’émulateur reste en cours.

## V115 · Gale Fan

- Nouvelle tour à 120 pièces d’or de combat : elle frappe un ennemi ordinaire et le repousse de 0,75 case sur son chemin. Chaque cible résiste aux nouveaux reculs pendant trois secondes; Titans et boss sont immunisés. La tour reste utile pour son dégât normal contre ces derniers.
- Son sprite original possède trois poses et une marque indique la résistance au recul; l’effet reste visible en mode calme. Le recul ne change pas le compteur de vague, ne crée ni récompense ni nouvelle entité, et ne touche pas le format de sauvegarde.
- Achat, restauration de la formation, animation du guardian et recul réel sont vérifiés dans Chromium; les tests du moteur couvrent notamment l’immunité et le délai partagé entre tours.

## V116 · Gale Run

- Septième exercice accessible dans Training Grounds même si Neon Harbor n’est pas encore déverrouillé. Trois vagues avec Ash Hounds, un Titan et le Void Lord; 1150 pièces d’or de combat. Le kit fixe utilise Yuki au rang 1.
- Objectif bonus : gagner après avoir repoussé au moins trois Ash Hounds distincts avec Gale Fan. Les reculs répétés du même ennemi ne gonflent pas le compteur. Aucun changement à la rotation du défi quotidien, aux récompenses ou au format de sauvegarde.
- Le test complet gagne avec 15/15 vies, l’objectif bonus et le record d’entraînement fixe, sans toucher au point de contrôle d’une campagne existante. Les 132 tests automatisés et 31 parcours Chromium mobile passent.

Contrôle Android V110 : le troisième essai (51242541822) a bien installé l’APK original dans Android 14 et ouvert l’accueil hors ligne puis le menu Shadow Siege. Le test ADB a ensuite choisi un bouton dont les coordonnées exposées se trouvaient sous la navigation fixe. Il a touché Earn au lieu de Play boss challenge. Le test est corrigé pour faire défiler entièrement les commandes avant un toucher (nouvel essai 51243180156). Aucun succès de parcours complet ni test de téléphone physique n’est revendiqué.

## V117 · Tempest King

- Nouveau boss de Scarlet Skyline (vague 9) et de certaines vagues de Survie dès 18. À 65 % puis 30 % de santé, il annonce sa charge avant un sprint à triple vitesse. Ralentir ou geler le boss coupe la charge ou le sprint; la pause fige les délais.
- Deux silhouettes originales à six poses, barre de vie et seuils propres, alertes « Charging », « Dashing », « Grounded » et conseils au codex. Les autres boss et le format de sauvegarde restent inchangés.
- 133 tests automatisés (85 Node, 38 historiques, 10 APK) et 32 parcours Chromium, notamment l'apparition réelle du boss, son sprite chargé et l'interruption par le gel.

## V118 · Storm Throne

- Défi accessible depuis le menu du jeu et Training Grounds sans déverrouiller Scarlet Skyline. Trois vagues, Yuki au rang 1 et deux gardiens déjà placés (Frost Mage et Gale Fan); il reste 1325 pièces d'or.
- Objectif : gagner, vaincre Tempest King et interrompre au moins une charge. Le record est indépendant de la campagne et les deux défis de boss restent rejouables.
- La stratégie de référence gagne 15/15 vies et arrête les deux charges; 134 tests automatisés et 33 parcours Chromium mobile, dont la victoire et le rejeu sans écraser le point de contrôle existant.

## V119 · Défis mis en vedette et transfert V110

- Accueil et Arcade montrent côte à côte Mirror Court et Storm Throne; les raccourcis de reprise et de menu sont conservés. Les boutons restent tactiles sur 320 px et ne modifient pas le point de contrôle.
- La campagne synthétique V110 a été exportée avec le code et le menu de la vraie version V110 (commit 3cd4efee), puis restaurée et relue après redémarrage. Une campagne ou bataille existante bloque la restauration. Les tests V90 et V100 restent actifs.
- 134 tests et 34 parcours Chromium mobile passent. Le contrôle natif V110 a confirmé l'installation, le lancement hors ligne, l'ouverture de Mirror Court et le retour aux cartes. Il n'a pas terminé la séquence: le bouton Campaign Twelve realms était hors champ. Le test natif est ajusté pour défiler vers la cible et vérifier également Storm Throne dans la V120.

## V120 · Jalon Android signé

- APK de test distinct `com.joueretgagner.jouer_et_gagner.ssv120test` avec les nouveautés V111–V119, comprenant codex, Ash Hound, Gale Fan, Tempest King, Gale Run, Storm Throne et raccourcis depuis Accueil/Arcade.
- Le workflow vérifie 135 tests automatisés, l'identité Android (y compris l'absence de collision V110), la signature, les octets des assets essentiels et 34 parcours Chromium sur le contenu exact extrait de l'APK.
- Un job supplémentaire installe l'APK signé dans un émulateur Android 14 isolé, avec traces et résultat distinct du test Chromium. Aucune affirmation de réussite native avant le résultat réel.
- Anciennes installations conservées. Les campagnes V90, V100 et V110 sont restaurables dans une installation V120 vierge; aucune migration de bataille active ou pièces arcade. Instructions dans `ci/android-v120-install.txt`. Aucun changement Play Store, backend ou portefeuille.

## V121 · Portraits réels des héros et gardiens

- Les cartes de héros et de déploiement montrent désormais les sprites originaux utilisés sur le champ de bataille, dont Prism Scribe, Lotus Bell et Gale Fan. Les symboles restent visibles, avec noms et coûts lisibles à 320 px.
- Les trois atlas SVG remplacent les requêtes aux anciens portraits WebP absents du paquet; le dessin vectoriel reste disponible en cas d’échec. Les contrôles de jeu et les sauvegardes ne changent pas.
- 135 tests automatisés et 35 parcours Chromium mobile passent; les neuf gardiens et trois héros ont des positions d'atlas distinctes et aucun portrait individuel manquant.

## V122 · Douze paysages originaux intégrés

- Les cartes de campagne affichent douze paysages SVG originaux, distincts par leurs palettes et repères (cerisiers, ville, sanctuaire, glace, forêt, citadelle, port, cendres, jade, cristal, skyline et éclipse). Le menu utilise également le paysage de l'éclipse.
- Le champ de bataille affiche le paysage du royaume actif à faible opacité derrière le tracé tactique; la grille, les tours, les repères et les chemins restent prioritaires. La mémoire cache continue d'éviter le redessin et le chargement de tous les paysages de combat simultanément.
- 135 tests et 36 parcours Chromium mobile réussis. Le test vérifie la présence des douze fichiers, l'affichage de la bonne carte et aucune requête de carte manquante. Les futures compilations contrôleront les octets de ces douze ressources dans l'APK.

## V123 · Comparaison rapide des gardiens

- La sélection de gardien affiche ses vrais dégâts par coup, portée, intervalle d'attaque et disponibilité selon le budget, avec les bonus actuels, en précisant les effets de terrain et d'armure.
- Le budget indiqué se met à jour pendant la vague sans reconstruire le menu ni acheter automatiquement. Les limites d'entraînement et le message d'or insuffisant sont préservés.
- 135 tests et 37 parcours Chromium mobile, dont achat et mise à jour du budget réel à 320 px.

## V124 · Jade Scarab

- Nouveau monstre des royaumes 9–12 (vagues 7 et 12) et de certaines vagues de Survie à partir de 15 : 105 santé et 70 bouclier de base. Après 2,5 secondes sans dégâts, il récupère 25 % de son bouclier maximal chaque seconde. Les frappes rapides, la brûlure et Prism Scribe offrent des contre-stratégies; la pause fige le délai.
- Sprite original à six poses, ressource contrôlée et examinée, codex, reconnaissance et symbole ↻ pendant la recharge en mode calme inclus. Aucun changement du format de sauvegarde.
- 136 tests automatisés et 38 parcours Chromium mobile. Le contrôle natif V120 a installé le vrai APK hors ligne, ouvert les deux défis, démarré la campagne, suspendu et repris la vague via Android puis restauré la formation et 175 pièces d'or après fermeture forcée. L'assertion finale a rejeté une tuile hors écran dont le libellé figurait dans l'arbre d'accessibilité; le test corrigé distingue une assertion de contenu d'un vrai toucher, et sera rejoué sur l'APK exact V120.

## V125 · Sun Herald

- Dixième gardien, 130 pièces d'or : attaque à courte portée et réduit de 15 % l'intervalle d'attaque des gardiens situés à 1,6 case ou moins. Les auras ne se cumulent pas, n'accélèrent ni héros ni autres Sun Heralds. La cadence réelle utilise ce bonus; la vente annule immédiatement la source, sans toucher aux sauvegardes.
- Trois poses originales, cercle et liens de soutien à la sélection, symbole soleil sur chaque gardien soutenu, statistiques et nombre de voisins dans l'interface. Les neuf anciens gardiens gardent leurs sprites et leurs statistiques.
- 137 tests automatisés et 39 parcours Chromium mobile, notamment achat tactile, cadence réelle, restauration, retrait du bonus après vente et anciennes sauvegardes.

## V126 · Jade Bastion

- Neuvième entraînement, sélectionnable sans débloquer la campagne. Jade Labyrinth, Ren en kit fixe, 1500 pièces d'or, trois vagues. Objectif : vaincre les neuf Scarabs et atteindre trois Scarabs distincts avec des attaques directes accélérées par Sun Herald.
- Les objectifs suivent les attaques réellement infligées, sans crédit double ni récompense permanente. La stratégie de référence réussit à 15/15 vies, et l'entraînement ne remplace pas la campagne.
- 138 tests automatisés, 40 parcours Chromium mobile réussis. Le contrôle natif de l'APK V120 exact a réussi sur Android 14 émulé (installation, hors ligne, défis, pause et reprise native, fermeture forcée et restauration, navigation) dans le run 51260402432. Aucun test sur téléphone physique.

## V127 · Jade Sovereign

- Quatrième boss original, présent au milieu de Jade Labyrinth (vague 8) et certaines vagues de Survie à partir de 17. À 68 % et 32 % de santé, il ralentit le temps d'un rituel de 2,6 secondes. Infligez 8 % de sa santé maximale durant ce rituel pour l'interrompre; sinon il regagne 12 % de santé, sans répéter les seuils.
- Deux silhouettes à six poses examinées, barre de vie nommée, seuils, avertissement et phase lisibles même en mode calme. Le codex et la reconnaissance expliquent la stratégie; la pause fige le rituel.
- 140 tests automatisés (91 Node, 38 historiques, 11 APK), dont une victoire de campagne complète en Jade Labyrinth, et 41 parcours Chromium mobile réussis.

## V128 · Sovereign Court

- Défi du nouveau boss jouable immédiatement depuis le menu Shadow Siege, sans déverrouiller Jade Labyrinth. Trois vagues, Ren fixe rang 1, Sun Herald et Prism Scribe installés, 1470 pièces d'or restantes. Le joueur doit vaincre Jade Sovereign et casser au moins un rituel.
- La stratégie de référence gagne à 15/15 et interrompt les deux rituels. Le record reste distinct de la campagne; le bouton Play again rejoue le même défi.
- 141 tests automatisés et 42 parcours Chromium mobile réussis, y compris victoire, rejouabilité et intégrité du point de contrôle.

## V129 · Défi Jade mis en vedette et transfert V120

- Accueil et Arcade permettent maintenant d'ouvrir Sovereign Court en un toucher, avec un bouton pleine largeur mis en vedette. Mirror Court, Storm Throne et la reprise d'une bataille restent accessibles; aucun changement des autres jeux.
- Une campagne synthétique a été exportée depuis la vraie interface V120 (commit c7c9fb6c), puis importée et relue après redémarrage. L'import refuse toujours d'écraser une bataille existante. V90, V100 et V110 restent testées.
- 141 tests automatisés, 43 parcours Chromium mobile réussis, navigation à 320 px et sauvegardes préservées.

## V130 · Jalon Android signé

- Nouveau test APK distinct `com.joueretgagner.jouer_et_gagner.ssv130test` regroupant V121–V129 : portraits, paysages, fiches gardiens, Jade Scarab, Sun Herald, Jade Sovereign, Jade Bastion et Sovereign Court.
- Le workflow vérifie 142 tests (92 Node, 38 historiques et 12 identité/paquet), signature, identité, contenus exacts, et 43 parcours Chromium sur les fichiers extraits de l'APK. Le job Android installé est séparé et vérifie aussi Sovereign Court avant les autres défis.
- L'APK V120 exact a déjà réussi le test Android 14 émulé. La V130 n'est déclarée testée sur Android qu'après le résultat de son propre job. Instructions de transfert testées V90–V120 dans `ci/android-v130-install.txt`. Aucune modification de backend, portefeuille ou Play Store.

## V131 · Filtres de rôles des gardiens

- Les dix gardiens sont filtrables par Damage, Control et Support. Le nombre de cartes et le gardien actuellement sélectionné restent visibles; filtrer ne sélectionne ni ne déploie une tour. Les boutons sont tactiles et conservent le focus.
- 142 tests automatisés et 44 parcours Chromium mobile réussis. Le filtre ne modifie pas le budget, les tours déjà placées ni le point de contrôle; l'achat nécessite toujours une action explicite.

## V132 · Planification du soutien solaire

- Les suggestions de placement de Sun Herald privilégient maintenant les gardiens qui recevront réellement un nouveau bonus, avant la couverture de la route. Une aura déjà active n'est pas comptée comme un nouveau bonus.
- Le mode planification montre les gardiens nouvellement soutenus et ceux déjà accélérés, le cercle et les liens prévus. L'achat reste explicite; aucune pièce dépensée pendant la prévisualisation.
- 143 tests automatisés, 45 parcours Chromium mobile réussis; planification, achat unique et sauvegarde préservée.

## V133 · Dusk Binder

- Nouveau monstre des royaumes 10–12 (vagues 8 et 13) et de certaines vagues de Survie à partir de 21. Il allonge de 25 % l'intervalle d'attaque des gardiens à 1,45 case ou moins, sans cumul. La brûlure ou le gel désactive son aura; le changement est pris en compte lors de l'attaque suivante.
- Sprite original six poses, symbole et liens lisibles, intervalle de la tour sélectionnée mis à jour pendant la vague, reconnaissance et codex. Les héros ne subissent pas ce malus.
- 144 tests automatisés et 46 parcours Chromium mobile réussis, dont cadence réelle, non-cumul et suppression du malus par le gel, sans toucher aux sauvegardes.

## V134 · Moon Lance

- Onzième gardien, 155 pièces d'or. Tous les trois tirs consécutifs sur la même cible, le dernier inflige deux fois les dégâts habituels; changer de cible ou de vague remet le compteur à zéro. Les dégâts, priorités, boucliers et bonus existants restent appliqués.
- Trois poses originales, compteur de tirs dans la fiche et indicateurs sur le champ de bataille. Les états transitoires du tir ne sont pas restaurés dans la formation sauvegardée.
- 145 tests automatisés et 47 parcours Chromium mobile réussis : achat, tir doublé réel, compteur, changement de cible et anciennes sauvegardes.

## V135 · Moonlit Siege

- Onzième entraînement, accessible depuis Training Grounds, trois vagues à Crystal Abyss. Kit fixe Akira rang 1, 1650 pièces d'or. Vaincre les six Binders et réussir un tir chargé de Moon Lance sur au moins trois ennemis distincts.
- Les tirs réellement infligés sont comptés une fois par ennemi; les victoires d'entraînement ne donnent pas de récompenses permanentes. La stratégie de référence gagne à 15/15.
- 146 tests automatisés et 48 parcours Chromium mobile réussis; aucune modification de campagne ni pièces arcade.

## V136 · Priorité aux Binders

- Un gardien peut cibler en priorité les Dusk Binders à portée, puis revenir à la cible la plus proche du sanctuaire. Le choix est proposé dans les royaumes concernés, la Survie et Moonlit Siege, et reste lisible si une ancienne formation utilise déjà ce mode.
- La priorité est sauvegardée et restaurée avec le gardien, sans toucher aux autres préférences. Les autres priorités sont conservées et les boutons restent accessibles.
- 147 tests automatisés et 49 parcours Chromium mobile réussis : reprise de formation et attaque réelle du Binder devant un ennemi plus avancé.

## V137 · Navigateur des royaumes

- La campagne affiche maintenant ses royaumes terminés pour la difficulté choisie, le nombre de royaumes déverrouillés et des filtres All, Ready, Cleared et Locked. Les compteurs changent lorsque la difficulté ou le filtre change; les cartes verrouillées restent inactives.
- Les paysages et sceaux sont conservés, les filtres gardent le focus et la mise en page a été examinée à 320 px. Aucune partie n'est lancée et aucun progrès n'est modifié lors du filtrage.
- 147 tests automatisés et 50 parcours Chromium mobile réussis, dont difficulté Elite, état vide, cartes verrouillées et compatibilité des sauvegardes.

## V138 · Profil du joueur Shadow Siege

- La page Profile affiche maintenant un bilan de campagne locale distinct des pièces arcade : royaumes réussis sur 12 (toutes difficultés confondues, sans doublon), étoiles de campagne, meilleur niveau de survie et rang des trois héros. Les données ne sont pas modifiées à l'ouverture.
- En présence d'une bataille sauvegardée, son royaume et sa prochaine vague sont affichés; reprise en un toucher avec formation préservée. Le menu de jeu reste accessible sans lancer de bataille.
- La V130 exacte a réussi son test installé Android 14 hors ligne (run 51270749306, preuve 17637840657), dont Sovereign Court, Storm Throne, Mirror Court, pause système, reprise et restauration. Aucun téléphone physique testé.
- 147 tests automatisés et 51 parcours Chromium mobile, dont le profil à 320 px et la reprise de sa formation.

## V139 · Transfert de la campagne V130

- Une campagne synthétique avec trois royaumes réussis, équipement épique, rangs de héros et meilleur niveau de Survie a été exportée directement via l'interface du commit V130 fbc4459ad.
- Le test reproduit l'import dans une installation vierge, la vérification après redémarrage et le refus d'écraser une bataille existante. Les quatre anciennes versions de sauvegarde restent couvertes.
- 147 tests automatisés et 52 parcours Chromium mobile.

## V140 · Jalon Android signé

- APK test distinct `com.joueretgagner.jouer_et_gagner.ssv140test` : filtres de gardiens, planification de Sun Herald, Dusk Binder, Moon Lance, Moonlit Siege, ciblage Binder, navigateur des royaumes et profil de campagne.
- Le workflow du jalon vérifie 148 tests (97 Node, 38 historiques, 13 identité/paquet), la signature, l'identité et les contenus exacts, puis 52 parcours Chromium sur les fichiers extraits de l'APK. Le job Android 14 installé est séparé; son résultat doit être vérifié avant de déclarer V140 testée sur Android.
- La V130 exacte a passé le test Android 14 installé. Instructions de transfert V90–V130 dans `ci/android-v140-install.txt`. Aucune modification du backend, du portefeuille ou de Google Play.

## V141 · Mist Courier

- Nouveau monstre des deux royaumes finaux (vagues 7 et 14) et certaines vagues de Survie à partir de 22. À sa mort, accélère de 25 % les ennemis ordinaires à 1,5 case pendant 2,4 secondes, sans cumul ni effet sur les boss ou les autres Couriers. Ralentir ou geler le porteur avant sa défaite annule l'impulsion.
- Six poses originales, symbole de vitesse, reconnaissance et codex. Le calcul applique les impulsions avant les déplacements, indépendamment de l'ordre des ennemis.
- 149 tests automatisés et 53 parcours Chromium mobile, avec contrôle de la vitesse, fin du bonus, non-cumul et contre tactique. Les sauvegardes existantes restent inchangées.

## V142 · Tide Keeper

- Douzième gardien, 125 pièces d'or, rôle Support. Une pulsation d'eau inflige 14 dégâts aux ennemis à 1,05 case autour de la cible et ralentit durant 1,15 seconde. Elle dissipe la hâte de Mist Courier, et ralentit avant d'infliger les dégâts, empêchant l'impulsion si elle tue le Courier.
- Trois poses originales, sélection via les filtres et fiche de statistiques existante. La spécialisation Spread élargit la pulsation à 1,35 case.
- 150 tests automatisés et 54 parcours Chromium mobile, dont effet de zone réel, dissipation, placement et reprise de formation.

## V143 · Mist Harbor

- Douzième entraînement à Neon Harbor avec Yuki fixe rang 1 et 1650 pièces d'or, trois vagues. Vaincre six Mist Couriers et empêcher quatre impulsions en les ralentissant ou les gelant avant leur défaite.
- La stratégie de référence avec Tide Keepers, Frost Mages et Yuki termine à 15/15. Le succès de l'objectif mesure les vrais ralentissements/gels à la défaite, pas les Couriers isolés qui n'auraient touché personne.
- 151 tests automatisés et 55 parcours Chromium mobile. Entraînement et campagnes restent séparés.

## V144 · Mist Regent

- Cinquième boss de Shadow Siege, à Eclipse Throne vague 10 et en Survie à partir de 19 sur les vagues se terminant par 9. À 65 % et 30 % de santé, prépare une brume durant deux secondes qui confère aux escortes ordinaires à 2,25 cases un bouclier d'au moins 20 % de leur santé maximale; ne cumule pas les boucliers et ne protège aucun boss.
- Ralentir ou geler le Regent pendant la préparation interrompt le voile. Deux rangées de sprites originaux, barre du boss avec seuils, états et signal accessible, codex et reconnaissance.
- 152 tests automatisés et 56 parcours Chromium mobile. Les 38 campagnes historiques restent réussies; aucune réinitialisation ni nouvelle règle de sauvegarde.

## V145 · Mist Court

- Défi du cinquième boss accessible dès le menu Shadow Siege, sans déverrouiller Eclipse Throne. Trois vagues, Yuki fixe rang 1, Tide Keeper et Frost Mage déjà installés, 1570 pièces d'or restantes.
- Vaincre Mist Regent et disperser au moins un voile; la stratégie de référence termine à 15/15 et disperse les deux voiles. Le bouton Play again répète le même défi et sa meilleure note reste séparée.
- 153 tests automatisés et 57 parcours Chromium mobile, dont partie gagnée, rejeu et sauvegarde de campagne protégée.

## V146 · Mist Court en vedette

- Accueil et Arcade mettent le nouveau challenge en vedette avec un bouton cyan pleine largeur, distinct du vert de Sovereign Court. Les trois défis historiques, le menu Shadow Siege et la reprise restent disponibles.
- Les raccourcis de défi utilisent un entraînement fixe, n'écrasent aucun point de contrôle et n'attribuent aucune pièce arcade. La navigation mobile a été testée à 320 px, y compris retour et reprise de formation.
- 153 tests automatisés et 57 parcours Chromium mobile.

## V147 · Progression des défis vedettes

- Accueil et Arcade affichent les quatre défis de boss, le nombre terminé et le meilleur pourcentage de sanctuaire de chacun. Seuls les records de difficulté Story avec équipement fixe sont comptés, car les raccourcis lancent exactement ce format.
- Les badges ne touchent jamais aux sauvegardes, aux pièces arcade ou à la campagne. Les commandes tactiles et noms accessibles restent identiques.
- 153 tests automatisés et 58 parcours Chromium mobile.

## V148 · Filtres du terrain d'entraînement

- Les treize entraînements sont regroupés en Basics, Tactics et Bosses avec compteur et sélection lisible. Filtrer ne sélectionne ni ne lance un autre exercice. Les boutons sont disposés sur deux colonnes tactiles, et le kit fixe/mode personnel reste indépendant.
- 153 tests automatisés et 59 parcours Chromium mobile, dont filtre à 320 px, conservation du défi sélectionné et lancement explicite sans modification de sauvegarde.

## V149 · Transfert de la campagne V140

- Export d'une campagne synthétique directement depuis le commit V140 4eb3a862, avec trois royaumes réussis, équipement épique, héros avancés et record de Survie.
- Test d'import propre, relecture après redémarrage et refus d'écrasement d'une bataille; les cinq versions précédentes restent testées.
- 153 tests automatisés et 60 parcours Chromium mobile.

## V150 · Jalon Android signé

- APK test distinct `com.joueretgagner.jouer_et_gagner.ssv150test` : Mist Courier, Tide Keeper, Mist Harbor, Mist Regent, Mist Court, défis et leurs records en vedette, filtres d'entraînement et transfert V140.
- Le workflow vérifie 154 tests (102 Node, 38 historiques, 14 identité/paquet), la signature, l'identité, les contenus exacts et 60 parcours Chromium sur les fichiers extraits. Le job Android installé vérifie aussi Mist Court et son équipement avant les trois anciens défis.
- Les instructions de transfert V90–V140 sont dans `ci/android-v150-install.txt`. Aucune modification du serveur, du portefeuille ou du Play Store.

## V151 · Pause Android renforcée

- L'APK V150 a démarré les quatre défis sur Android 14 émulé, mais le scénario de mise en arrière-plan a retrouvé la vague terminée. Le même test V140 a réussi intégralement. La cause exacte V150 reste à confirmer.
- Flutter transmet désormais l'état d'activité natif au moteur de jeu, indépendamment de la visibilité du WebView. Une bataille n'avance pas quand l'un des deux signaux indique une absence; la reprise reste explicite et la pause manuelle est conservée. Les sauvegardes ne changent pas.
- Le test Android autonome relance l'APK V150 exacte avec déclenchement Home groupé et confirmation du changement d'activité. Ce test ne contient pas le nouveau code V151; il faut encore compiler et vérifier la future APK pour valider le pont natif.
- 154 tests automatisés et 61 parcours Chromium mobile.
- Un workflow de validation interne (distinct des livraisons APK) compile et installe aussi le pont Flutter V151 sur Android 14 pour tester le changement avant V160.

## V152 · Resonance Docks

- Trois nouvelles cases spéciales à Neon Harbor ajoutent 0,30 case au rayon des attaques de zone de Nova Shrine, Lotus Bell et Tide Keeper (y compris leur spécialisation Spread). La portée d'acquisition et les dégâts de base ne changent pas; les tours monocibles n'en bénéficient pas.
- Terrain visible dans la reconnaissance et sur la grille, rayon exact au moment de planifier une pose et sur la fiche de la tour déployée. Une attaque réelle dans la zone supplémentaire a été vérifiée.
- 155 tests automatisés et 62 parcours Chromium mobile; les 38 campagnes historiques réussissent.

## V153 · Ember Rifts

- Trois segments de la route d'Ashen Temple amplifient de 50 % les dégâts de brûlure pendant que le monstre les traverse. Aucune brûlure gratuite et aucun bonus permanent à sa sortie; les attaques directes ne changent pas.
- Marques et légende accessibles, reconnaissance avant la bataille. Test d'un ennemi en feu sur la faille et d'un voisin hors de la zone, puis passage hors faille.
- 156 tests automatisés et 63 parcours Chromium mobile, sauvegardes et campagnes historiques préservées.

## V154 · Cinder Carapace

- Nouveau monstre blindé d'Ashen Temple (vagues 8 et 13) et de certaines vagues de Survie à partir de 23. Sa carapace absorbe les dégâts périodiques de brûlure tant que son bouclier est intact. Les attaques directes restent efficaces; Prism Scribe ouvre la carapace, puis Ember Witch profite des brûlures et des failles.
- Six poses originales, symbole de carapace, reconnaissance et conseil dans le codex. La brûlure conserve sa durée normale et reprend ses dégâts après rupture.
- 157 tests automatisés et 64 parcours Chromium mobile, dont tir réel de Prism et brûlure amplifiée après rupture.

## V155 · Phoenix Brazier

- Treizième gardien, 165 pièces d'or, rôle Damage : une explosion de feu inflige 18 dégâts et embrase les ennemis à 1,00 case (1,35 Spread), pendant trois secondes. Les brûlures ne se cumulent pas. Les Resonance Docks élargissent cette zone; les Ember Rifts amplifient les brûlures sur la route.
- Trois poses originales, achat et sauvegarde indépendants, rayon affiché dans le plan et la fiche. Test d'ennemis groupés et d'un ennemi éloigné non touché.
- 158 tests automatisés et 65 parcours Chromium mobile; anciennes formations intactes.

## V156 · Cinder Forge

- Quatorzième exercice, à Ashen Temple, Akira fixe rang 1 et 1750 pièces d'or. Vaincre six Cinder Carapaces et brûler réellement au moins quatre noyaux exposés après rupture de leur bouclier. Un même ennemi n'est compté qu'une fois.
- Les Prism Scribes ouvrent les protections, les Phoenix Braziers et Ember Witches embrasent les noyaux; l'objectif est réalisable à 15/15 avec la stratégie de référence. L'exercice est filtrable dans Tactics.
- 159 tests automatisés et 66 parcours Chromium mobile, dont victoire, objectif et conservation de la campagne.

## V157 · Reconnaissance des boss

- Les cartes des douze royaumes affichent les noms des boss réels. La reconnaissance détaille les vagues exactes à partir des files de la campagne, par exemple Mist Regent vague 10 puis Void Lord vague 20 à Eclipse Throne.
- Les royaumes verrouillés restent inactifs; consulter les adversaires ou les vagues n'écrit aucune sauvegarde et ne démarre pas de campagne.
- 160 tests automatisés et 67 parcours Chromium mobile; l'interface à 320 px est vérifiée.

## V158 · Profil de l'application réorganisé

- Le profil donne la priorité à l'identité du joueur et à Shadow Siege, puis sépare Arcade & cosmetics, Account et Privacy & data. Le mode local démo/compte réel est visible; chaque groupe est balisé et les boutons tactiles font au moins 44 px de haut.
- Les liens boutique, succès, connexion, administration, parrainage et confidentialité restent disponibles avec leurs règles existantes. Aucun changement de portefeuille, de récompenses ou de connexion.
- 160 tests automatisés et 68 parcours Chromium mobile, dont navigation et absence de modification de sauvegarde.

## V159 · Transfert de la campagne V150

- Une campagne synthétique a été exportée via l'interface exacte de V150 (124f9f87), puis importée dans une installation vide et relue après redémarrage. Les six versions précédentes restent couvertes.
- Refus vérifié d'écraser une bataille existante; ni les pièces arcade ni la progression hors campagne ne sont modifiées.
- 160 tests automatisés et 69 parcours Chromium mobile.

## V160 · Jalon Android signé

- APK test distinct `com.joueretgagner.jouer_et_gagner.ssv160test` : pause Android renforcée, Resonance Docks, Ember Rifts, Cinder Carapace, Phoenix Brazier, Cinder Forge, reconnaissance des boss, profil réorganisé et transfert V150.
- Le workflow vérifie 161 tests (108 Node, 38 historiques, 15 identité/paquet), la signature, l'identité, les 22 ressources et 69 parcours Chromium sur les fichiers extraits. L'essai Android installé reste séparé; ne déclarer le résultat qu'après preuve.
- Instructions de transfert V90–V150 dans `ci/android-v160-install.txt`. Aucune modification du portefeuille, du backend ou de Google Play.
- La reprise du test de V150 a confirmé le départ au Home Android, mais la vague était terminée au retour. Le pont V151 a été compilé et signé dans le workflow de validation interne; sa vérification installée est en cours.

## V161 · Aurora Observatory

- Treizième royaume de campagne, déverrouillé après Eclipse Throne. Nouvelle route à dix virages, vingt-deux vagues, 670 pièces d'or en Story. Tempest King (11), Mist Regent (16), Void Lord (22), avec escortes Cinder, Jade Scarab, Binder et Courier.
- Paysage vectoriel original d'observatoire polaire sous aurore, nouveau sceau, entrée et sanctuaire, trois Resonance Docks. Les douze anciens royaumes, identifiants, sauvegardes et étoiles restent compatibles; le compteur passe à treize.
- Le nouveau chapitre se joue jusqu'à la victoire avec la stratégie de référence. 165 tests automatisés (109 Node, 41 historiques, 15 paquet) et 70 parcours Chromium mobile; 23 fichiers web requis au prochain APK.

## V162 · Aurora Wells

- Le nouveau royaume contient trois puits d'aurore sur la route : un héros qui se trouve sur l'une de ces cases récupère sa compétence active 25 % plus vite, mais son attaque normale et son déplacement conservent leur cadence. Aucun effet sur les ennemis ou les tours.
- Sur la grille et la fiche du héros, le bonus apparaît uniquement lorsque le héros occupe la case. Déplacer le héros hors du puits rétablit la récupération normale.
- 166 tests automatisés et 71 parcours Chromium mobile; test réel du déplacement et du temps de récupération.

## V163 · Astral Moth

- Nouveau monstre rapide d'Aurora Observatory (vagues 8, 15, 19) et de certaines vagues de Survie à partir de 26. Son voile réduit de 30 % les dégâts ordinaires si le héros est à plus de 2,4 cases; approcher le héros dissipe le voile. Les brûlures périodiques et Stormfall de Ren le contournent.
- Six poses originales, symbole du voile conditionnel, codex et reconnaissance de la vague. Le test compare des tirs réels avant et après rapprochement du héros.
- 167 tests automatisés et 72 parcours Chromium mobile.

## V164 · Astral Matriarch

- Sixième boss, finale d'Aurora Observatory vague 22 (remplace le Void Lord seulement dans ce nouveau royaume) et en Survie à partir de 31 certaines vagues. À 65 % et 30 % de santé, prépare une constellation de 2,6 secondes. Un héros à 2,4 cases ou moins la disperse; sinon deux Astral Moths arrivent derrière elle.
- Deux rangées de sprites originaux, seuils et signal accessible, reconnaissance/codex et stratégie de rapprochement. Le test vérifie une constellation interrompue et une réussie donnant exactement deux moths, sans apparition répétée.
- 168 tests automatisés et 73 parcours Chromium mobile; le treizième royaume reste gagnable avec le nouveau boss.

## V165 · Astral Court

- Défi immédiatement disponible depuis le menu Shadow Siege, sans déverrouiller Aurora Observatory. Trois vagues, Yuki fixe rang 1, Tide Keeper et Spirit Archer déjà installés, 1600 pièces d'or disponibles.
- Vaincre la Matriarch et briser au moins une constellation en rapprochant le héros. La stratégie de référence termine 15/15 et brise les deux constellations. Le résultat d'entraînement, le rejeu et la sauvegarde de campagne sont indépendants.
- 169 tests automatisés et 74 parcours Chromium mobile.

## V166 · Astral Court en vedette

- Accueil et Arcade mettent Astral Court au premier plan dans une carte pleine largeur; les quatre défis précédents restent accessibles sur une grille compacte à deux colonnes. Les cinq meilleurs records affichent leur pourcentage en kit fixe Story, sans transformer la carte en longue liste.
- L'entrée directe ne modifie pas la campagne; les raccourcis historiques et la reprise du point de contrôle restent fonctionnels.
- 169 tests automatisés et 74 parcours Chromium mobile, y compris les cinq records et la navigation à 320 px.

## V167 · Entraînement quotidien sur l'accueil

- Dans Today, le défi Shadow Siege du jour affiche son exercice, difficulté, kit fixe et meilleur score local. Un toucher ouvre directement l'entraînement, et Replay permet de recommencer. Les activités et récompenses arcade existantes ne changent pas.
- Le raccourci contrôle la date locale au moment du toucher : une page laissée ouverte après minuit n'ouvre jamais l'exercice de la veille. Aucun point de contrôle ni pièce arcade n'est modifié.
- 169 tests automatisés et 75 parcours Chromium mobile, y compris meilleur score et refus d'une date périmée.

## V168 · Filtre des royaumes par boss

- Filtre repliable permettant de trouver les royaumes où apparaissent chacun des six boss, combinable avec All/Ready/Cleared/Locked et la difficulté. Les résultats sont dérivés de la vraie file de vagues; aucune carte verrouillée n'est déverrouillée.
- Contrôles tactiles, focus retrouvé et filtre courant visible même replié. Aucun lancement, achat ou changement de sauvegarde.
- 169 tests automatisés et 76 parcours Chromium mobile.

## V169 · Transfert de la campagne V160 vers Aurora

- Une campagne synthétique ayant terminé les douze anciens royaumes est exportée directement depuis l'interface V160 du commit 864cafc9c203. À l'import dans une installation vierge, Aurora Observatory se déverrouille naturellement, avec 12/13 royaumes complétés. Aucun résultat inventé sur le nouveau chapitre.
- Import, relecture après redémarrage et refus d'écraser une bataille existante; les sept anciens formats de transfert restent testés.
- 169 tests automatisés et 77 parcours Chromium mobile.

## V170 · Jalon Android signé

- APK test distinct `com.joueretgagner.jouer_et_gagner.ssv170test` : Aurora Observatory, Aurora Wells, Astral Moth, Astral Matriarch, Astral Court et cinq défis vedettes, entraînement quotidien sur l'accueil, filtres de boss et transfert V160.
- Le workflow vérifie 170 tests (113 Node, 41 historiques, 16 identité/paquet), la signature et les 23 ressources, puis 77 parcours Chromium sur les fichiers extraits. Le job Android installé vérifie aussi le nouveau royaume et ses gardiens dans Astral Court.
- Instructions de transfert V90–V160 dans `ci/android-v170-install.txt`. Aucune modification du backend, du portefeuille ou de Google Play.
- Le workflow autonome de vérification d'une APK déjà livrée cible désormais la V160 exacte. Il ne se relance plus pour chaque simple modification du script; il reste déclenchable à la demande.

## V171 · Vitrine illustrée

- Accueil et Arcade utilisent le vrai paysage d'Aurora Observatory, ainsi que les trois portraits issus de l'atlas animé d'Akira, Yuki et Ren, plutôt qu'un décor générique. La zone de défis reste lisible et le bouton principal est visible dès l'ouverture, même à 320 px.
- Le visuel n'ajoute aucun téléchargement externe, aucun achat ni changement de sauvegarde. Les cinq raccourcis de boss et la reprise restent identiques.
- 170 tests automatisés et 78 parcours Chromium mobile.

## V172 · Arcade illustrée

- Les six mini-jeux hors Shadow Siege ont chacun une illustration vectorielle originale liée à leur mécanique : cartes jumelles, calculatrice, suite, lettres, couleur de l'encre et carte géographique. Pas de pictogrammes génériques ni d'assets distants.
- Les cartes restent tactiles, filtrables et jouables, avec les mêmes libellés, progression et règles de pièces. Aucun changement de sauvegarde ni de compte.
- 170 tests automatisés et 79 parcours Chromium mobile.

## V173 · Rune Leech

- Nouveau monstre d'Aurora Observatory (vagues 9 et 18) et de certaines vagues de Survie à partir de 27. À 1,6 case du héros, il réduit sa récupération de compétence de 40 %, sans toucher aux attaques normales ni au déplacement. Geler le Leech ou s'éloigner annule le malus; plusieurs Leeches ne cumulent pas.
- Le calcul se combine avec Aurora Well (75 % de récupération normale si les deux effets s'appliquent). Six poses originales, symbole du malus, état en direct sur la fiche du héros et conseils de reconnaissance.
- 171 tests automatisés et 80 parcours Chromium mobile. La colonne du champ de bataille reste limitée à la largeur du téléphone, même quand les états du héros s'allongent; les illustrations des cartes Arcade s'alignent en haut.

## V174 · Star Weaver

- Quatorzième gardien, rôle Support, 145 pièces d'or : accélère de 20 % la récupération de compétence du héros à deux cases ou moins. Les auras de Star Weaver ne se cumulent pas; elles se combinent multiplicativement avec Aurora Well et Rune Leech.
- Trois poses originales, lien et cercle de soutien sur le champ, statut en direct du héros, achat explicite. La restauration conserve la tour et la position du héros, sans écrire de nouveau format de sauvegarde.
- 172 tests automatisés et 81 parcours Chromium mobile.

## V175 · Rune Watch

- Seizième entraînement, à Aurora Observatory, Yuki fixe rang 1 et 1850 or. Vaincre six Rune Leeches et récupérer réellement sa compétence pendant au moins cinq secondes sous Star Weaver, sans subir de drain.
- Le compteur mesure la durée durant laquelle le cooldown est actif et le soutien réellement disponible (pas le temps inactif). La stratégie de référence termine à 15/15. Le défi est filtrable dans Tactics.
- 173 tests automatisés et 82 parcours Chromium mobile; progression, pièces arcade et sauvegarde de campagne restent séparées.

## V176 · Planification du soutien au héros

- Les suggestions de pose de Star Weaver privilégient une case qui apporterait réellement un nouveau soutien au héros, avant la couverture de la route. Le cercle et le lien prévus sont visibles; l'interface indique aussi un soutien déjà actif et l'absence de cumul.
- La prévisualisation ne modifie ni la formation ni l'or; le déploiement reste une action distincte. Le test compare une zone non soutenue, un achat et une seconde aura redondante.
- 174 tests automatisés et 83 parcours Chromium mobile.

## V177 · Prévisualisation du déplacement du héros

- En préparation, les destinations affichent la vitesse de récupération effective du héros quand elle diffère de 100 %. Aurora Well et Star Weaver combinés donnent 150 %. La fiche montre aussi le taux net en direct pendant la bataille, en tenant compte de Rune Leech.
- La prévisualisation est un calcul sans mouvement ni écriture. En vague, seules les valeurs en direct sont affichées, pour éviter des indications périmées alors que les monstres bougent.
- 175 tests automatisés et 84 parcours Chromium mobile.

## V178 · Succès Shadow Siege dans le profil

- L'écran Achievements distingue les cinq succès arcade existants et sept jalons de Shadow Siege : premiers royaumes, six royaumes, tous les royaumes, trente étoiles, Survie vague 20, héros rang 10 et cinq défis vedettes réussis.
- Chaque progression est calculée à partir des données locales de campagne et des records fixes Story, sans créer de valeur ni de nouvelle sauvegarde. Les succès ne donnent aucune pièce ni récompense monétaire.
- 175 tests automatisés et 85 parcours Chromium mobile; les anciens succès restent accessibles.

## V179 · Transfert V170

- Une campagne synthétique ayant terminé les treize royaumes, dont Aurora Observatory, est exportée depuis l'interface V170 exacte (cb726dddeccf). L'import restaure les 13/13 royaumes, l'équipement, les rangs et le record de Survie, sans altérer les autres données.
- Relecture après redémarrage et refus d'écraser une bataille existante. Les huit précédents exports restent testés.
- 175 tests automatisés et 86 parcours Chromium mobile.

## V180 · Jalon Android signé

- APK test distinct `com.joueretgagner.jouer_et_gagner.ssv180test` : nouvelle vitrine et arcade illustrées, Rune Leech, Star Weaver, Rune Watch, planification et déplacement du héros, succès et transfert V170.
- Le workflow vérifie 176 tests (118 Node, 41 historiques, 17 identité/paquet), la signature, les 23 ressources et 86 parcours Chromium sur les fichiers extraits. L'essai Android installé couvre également les réussites locales et le défi quotidien depuis l'accueil.
- La V170 exacte a passé le test installé (09:34 UTC, preuve 17647483415) : Astral Court, autres défis, pause native, restauration et profil. Instructions de transfert V90–V170 dans `ci/android-v180-install.txt`; aucun changement serveur, portefeuille ou Google Play.

## V181 · Sora, Wind Dancer

- Quatrième héros sélectionnable dès le menu : Sora frappe rapidement à moyenne portée et lance Gale Break, 105 dégâts de base, ralentissement de 1,4 seconde et recul de 0,85 case sur ennemis ordinaires. Boss, Titans et ennemis temporairement résistants au recul ne sont pas repoussés. Le cooldown de base est 23 s.
- Quatre poses animées originales dans l'atlas, portrait et fiche de profil, progression pleine, sauvegarde et équipement. Le format de campagne v1 conserve exactement les anciens exports sans Sora; ses champs optionnels s'y ajoutent lorsque le joueur possède une progression ou un équipement Sora.
- 177 tests automatisés et 87 parcours Chromium mobile, dont compétence réelle et export de progression Sora. Les neuf anciens exports restent acceptés.

## V182 · Wind Gate

- Dix-septième entraînement, à Neon Harbor, Sora fixe rang 1, 1700 pièces d'or. Vaincre six Ash Hounds et repousser trois Hounds distincts avec Gale Break. Les Hounds arrivent par paires pour permettre une vraie attaque de zone; le recul de Gale Fan ne compte pas.
- La stratégie de référence attend la paire de Hounds avant de lancer la compétence et termine à 15/15. L'objectif mesure le mouvement réel de chaque survivant, une seule fois.
- 178 tests automatisés et 88 parcours Chromium mobile. Le défi apparaît dans les entraînements Tactics.

## V183 · Anchor Sentinel

- Nouveau monstre d'Aurora Observatory (vagues 13 et 20) et de certaines vagues de Survie à partir de 29. Le bouclier d'ancrage bloque le recul de Gale Fan et Gale Break tant qu'il est actif. Après rupture, l'ennemi redevient repoussable; les Titans et boss gardent leur immunité existante.
- Six poses originales, marque d'ancre, codex et reconnaissance; les tests mesurent de vrais tirs et compétences avec puis sans bouclier.
- 179 tests automatisés et 89 parcours Chromium mobile.

## V184 · Rift Hammer

- Nouveau gardien de contrôle, 165 or, 36 dégâts, portée 1,65, intervalle 1,8 s. Inflige 125 % de dégâts supplémentaires au bouclier et repousse de 1,15 case uniquement lorsque le coup brise effectivement le bouclier d'un survivant repoussable. Boss et Titans restent immunisés.
- Trois poses originales dans l'atlas; le gardien apparaît dans le filtre Control. Test de bouclier partiel, rupture, ennemi sans bouclier et Titan.
- 180 tests automatisés et 90 parcours Chromium mobile.

## V185 · Codex des gardiens

- Les quinze gardiens sont consultables avant le combat avec leurs portraits d'origine, prix, dégâts, portée, fréquence et description. Filtres All, Damage, Control, Support, sans achat ni modification de formation.
- Counter Anchor Sentinel actualisé pour Rift Hammer, sans changer les anciens conseils. Tests des filtres, statistiques réelles et repli du panneau à 320 px sans modifier la sauvegarde.
- 180 tests automatisés et 91 parcours Chromium mobile.

## V186 · Anchor Break

- Dix-huitième entraînement, Sakura Gate, Sora rang 1 fixe et 1800 or. Vaincre six Anchor Sentinels et réussir trois reculs réels sur des Anchors différents en brisant leur bouclier avec Rift Hammer. Le test de référence déploie trois Rift Hammer à l'entrée et gagne à 15/15.
- Les reculs sans rupture, les cibles déjà comptées et les cibles qui ne reculent pas ne comptent pas. Le record reste séparé de la campagne.
- 181 tests automatisés et 92 parcours Chromium mobile.

## V187 · Records personnels arcade

- Chaque mini-jeu affiche son record local : meilleur score /5 ou nombre minimal de tentatives de paire au Memory. Un résultat complet est enregistré une seule fois; quitter un jeu inachevé ne change rien.
- Les records restent sur cet appareil et ne donnent aucune pièce ou récompense. Les données historiques et Shadow Siege ne sont pas touchées. Teste les scores avant réclamation, une partie plus faible, le Memory réel et le redémarrage.
- 181 tests automatisés et 93 parcours Chromium mobile.

## V188 · Priorité Shields

- Nouveau ciblage dédié aux spécialistes Prism Scribe et Rift Hammer : attaque les ennemis ayant encore un bouclier (pas le type statique de monstre), puis revient automatiquement à la cible la plus avancée si aucun bouclier ne reste à portée.
- Choix explicite conservé dans la formation et restauré après reprise; groupe de boutons lisible à 320 px, cible réelle vérifiée avec deux ennemis. Aucun changement aux ciblages par défaut.
- 182 tests automatisés et 94 parcours Chromium mobile.

## V189 · Transfert V180 vers le nouveau roster

- Export synthétique de la source V180 exacte ba5cd7321e4d, treize royaumes, rangs modifiés et record Survie 47. La V189 restaure les anciens héros et données à l'identique, Sora reste disponible sans créer de fausse progression; un export d'ancienne campagne reste exactement compatible.
- Import en installation vide, après rechargement, contrôle équipement et refus d'écraser une campagne ou bataille. Aucun changement au format v1.
- 182 tests automatisés et 95 parcours Chromium mobile.

## V190 · Jalon Android signé

- APK test distinct com.joueretgagner.jouer_et_gagner.ssv190test : Sora, Wind Gate, Anchor Sentinel, Rift Hammer, codex des gardiens, défi Anchor Break, records arcade, priorité Shields, transfert V180.
- Le workflow vérifie 183 tests (124 Node, 41 historiques, 18 identité/paquet), la signature, les 23 ressources et les 95 parcours Chromium sur les fichiers extraits. L'essai Android installé ouvre également le codex des gardiens et vérifie Sora et Rift Hammer.
- Instructions V90–V180 dans ci/android-v190-install.txt. Aucun changement serveur, portefeuille, règles de récompenses ou Google Play.

## V191 · Accès rapide aux héros et aux gardiens

- Deux raccourcis complètent le menu des modes : Hero loadout (quatre héros) et Guardian guide (quinze gardiens). Ils amènent instantanément au bon titre, sans lancer de partie ni toucher à la sauvegarde, et restent accessibles au clavier et sur écran de 320 px.
- Le test Android exact V190 a vérifié quatre défis, le codex Rift Hammer et Sora, puis échoué en cherchant un raccourci situé au-dessus après la fermeture du codex. Correction du sens de défilement dans le test, relance sur l'APK originale V190 sans la remplacer. V180 a réussi son essai installé.
- 183 tests automatisés et 95 parcours Chromium mobile.

## V192 · Clockwork Bastion

- Quatorzième royaume, labyrinthe de cuivre et cadrans, 24 vagues, 720 or de départ, trois sceaux de rupture de bouclier. Vaincre Aurora Observatory ouvre Clockwork Bastion; Jade Sovereign, Astral Matriarch puis Void Lord constituent les trois rencontres actuelles.
- Paysage vectoriel original de 600 × 480, sceau, chemin en cuivre et portails d'horlogerie dessinés dans le terrain. Les anciennes cartes et leurs sauvegardes restent identiques; les anciens badges Beyond Eclipse (13 royaumes) restent gagnés, le nouveau badge Clockwork Conqueror récompense uniquement cette carte.
- 187 tests automatisés et 96 parcours Chromium mobile; le paquet vérifie désormais 24 ressources originales.

## V193 · Gear Relay

- Trois plateformes exclusives à Clockwork Bastion : +25 % de dégâts du gardien posé sur la plateforme seulement si le héros se trouve à deux cases ou moins. Les gardiens hors plateforme, le héros lui-même et les autres terrains ne gagnent rien. Pas de cumul.
- Aperçu chiffré des dégâts avant achat, état du relais dans la fiche en direct, marques lisibles dans le terrain. L'effet est recalculé après déplacement et confirmé sur deux attaques réelles; aucune donnée de sauvegarde supplémentaire.
- 188 tests automatisés et 97 parcours Chromium mobile.

## V194 · Cog Revenant

- Nouveau monstre adaptatif de Clockwork Bastion (vagues 6, 15, 22) et de certaines vagues de Survie 32+. Les coups directs consécutifs d'un même gardien font 35 % moins de dégâts; un autre gardien réinitialise la série. Les compétences du héros et les brûlures périodiques ne sont pas réduites. Lotus Bell conserve l'identité du gardien dans son écho.
- Six poses originales, marque de plaque adaptative et avertissement de reconnaissance. Correction de l'échelle du codex des ennemis selon la hauteur réelle de l'atlas : tous les portraits correspondent désormais à leur ligne.
- 189 tests automatisés et 98 parcours Chromium mobile.

## V195 · Harmony Harp

- Seizième gardien, soutien 150 or, 20 dégâts, portée 2,4 cases, intervalle 1,5 s. Une marque de trois secondes améliore de 30 % le prochain coup direct d'un gardien différent, puis disparaît. Une attaque ultérieure de la même harpe la renouvelle sans profiter du bonus. Les héros et dégâts périodiques ne consomment pas la marque, aucun cumul.
- Trois poses originales, portrait et rôle Support, symbole de marque en bataille. Test d'achat tactile, coups réels avec et sans bonus, passage entre les gardiens.
- 190 tests automatisés et 99 parcours Chromium mobile.

## V196 · The Chronarch

- Septième boss, final de Clockwork Bastion vague 24 et vagues Survival 32+. À 65 % et 30 % de santé, charge une distorsion de 2,8 secondes. Trois gardiens différents qui touchent directement pendant la charge l'interrompent (les tirs répétés ne comptent pas deux fois). Sinon les gardiens dans un rayon de 2,4 cases cessent d'attaquer pendant 2,2 secondes.
- Douze images originales sur deux formes, indication de progression 0/3 à 3/3 et état de gardien bloqué; le héros et les gardiens éloignés restent libres. Le verrou s'efface en fin de vague et ne change pas les checkpoints.
- 191 tests automatisés et 100 parcours Chromium mobile.

## V197 · Clockwork Court

- Défi vedette de trois vagues, accessible dès une installation vide, sur Clockwork Bastion. Sora fixe, Harmony Harp sur un Gear Relay, Frost Mage et Rift Hammer préplacés, 1680 or disponible. Vaincre The Chronarch et interrompre au moins une distorsion de trois gardiens distincts.
- Le parcours de référence gagne à 15/15 et interrompt les deux charges. Rejouable, record séparé et aucune récompense de campagne. Le dix-neuvième drill apparaît dans la catégorie Bosses.
- 192 tests automatisés et 101 parcours Chromium mobile.

## V198 · Clockwork Court en vedette

- Vitrine d'accueil et arcade avec le nouveau paysage réel de Clockwork Bastion et quatre portraits. Bouton Clockwork Court en premier, accès direct au défi avec ses trois gardiens et record fixe. Les cinq anciens raccourcis et la reprise restent disponibles.
- Le sixième record apparaît sur la vitrine; le badge Boss Challenger original reste lié aux cinq premiers défis, et Timekeeper récompense la réussite de Clockwork Court. Aucune modification aux récompenses ou aux sauvegardes.
- 192 tests automatisés et 101 parcours Chromium mobile; les tests vérifient les six raccourcis, les records, le badge et la lisibilité.

## V199 · Transfert V190 avec Sora et déverrouillage Clockwork

- Export synthétique de la source V190 exacte 38fc17901fee : 13 royaumes, Sora avec 1520 XP, forge niveau 2, maîtrise et amulette protégée, Survie 53. Import dans le roster V199 sans changement, Clockwork Bastion est déverrouillé mais pas déclaré gagné.
- Relecture après redémarrage, équipement du quatrième héros et réexport exact, refus d'écraser une bataille. Les dix anciens formats restent acceptés.
- 192 tests automatisés et 102 parcours Chromium mobile.

## V200 · Jalon Android signé

- APK test distinct com.joueretgagner.jouer_et_gagner.ssv200test : 14e royaume Clockwork Bastion, Gear Relay, Cog Revenant, Harmony Harp, The Chronarch, Clockwork Court, accueil en vedette et transfert V190 avec Sora.
- Le workflow vérifie 193 tests (130 Node, 44 historiques, 19 identité/paquet), signature, 24 ressources, et 102 parcours Chromium sur les fichiers extraits; un test Android installé vérifie aussi le défi Clockwork Court et les trois gardiens préplacés.
- Instructions V90–V190 dans ci/android-v200-install.txt. Aucun changement serveur, portefeuille, règles de récompenses ou Google Play.

## V201 · Accueil compact

- L'accueil présente Shadow Siege, la reprise, le nouveau Clockwork Court et le compteur de six défis. Les cinq défis précédents sont repliés par défaut sous un bouton accessible qui garde son état durant la session, sans toucher à la progression. L'arcade conserve les six raccourcis visibles.
- La mise en page réduit le défilement avant les activités quotidiennes et les autres jeux. Test tactile des deux vues et de l'ouverture/fermeture, focus clavier, raccourcis et zéro écriture de sauvegarde.
- 193 tests automatisés et 103 parcours Chromium mobile.

## V202 · Équilibrage Clockwork et lien du héros

- La plateforme Gear Relay active affiche une marque visible sur chaque gardien soutenu. Sélectionner la tour montre le rayon de deux cases et le lien avec le héros; les couleurs et le texte restent lisibles sans dépendre de l'animation.
- Test de référence de toute la campagne Clockwork Bastion sur Story et Elite : vraies dépenses, améliorations, reliques, ascensions et compétences de Sora, 24/24 vagues et sanctuaire intact (16/16 et 13/13 avec un talent de chaque type). Aucun changement de règles ou d'or de départ.
- 194 tests automatisés et 103 parcours Chromium mobile.

## V203 · Budget et prix des gardiens

- Deux contrôles indépendants des rôles : tri par prix croissant, et affichage des gardiens abordables en préparation. La sélection explicite ne change pas même si elle est filtrée, le prix réel reste dans la fiche. Après achat le filtre se recalcule; il est désactivé pendant la vague pour ne pas masquer les nouveaux achats possibles.
- Les filtres ne touchent pas à la formation ni à l'or. Test de tri, achat tactile, liste vide, retour aux rôles et conservation de la sauvegarde.
- 194 tests automatisés et 104 parcours Chromium mobile.

## V204 · Reconnaissance vers planification

- Le rapport des ennemis propose jusqu'à trois gardiens utiles selon les véritables groupes de la prochaine vague (Chronarch, Anchor Sentinel, Cog Revenant, boucliers, monstres rapides, etc.). Chaque fiche indique le rôle tactique et le prix réel.
- Un appui ouvre directement le mode de prévisualisation du gardien choisi et place le focus sur le contrôle Plan placement, sans déplacement, achat ni modification de la sauvegarde. Le joueur choisit ensuite la case et décide de déployer.
- 194 tests automatisés et 105 parcours Chromium mobile.

## V205 · Hourglass Sprite

- Nouveau monstre rapide de Clockwork Bastion (vagues 7, 16, 23) et de Survie 34+. Toutes les quatre secondes, une préparation visible annonce une ruée de 1,1 seconde à +65 % de vitesse. Le ralentissement ou le gel annule la ruée, avant ou pendant le mouvement.
- Six images originales, symboles de préparation et de ruée, signalement dans la reconnaissance et conseils de Frost Mage. Test de déplacement réel, ralentissement et présence sur la vague; les 24 vagues de Clockwork restent jouables : Story 16/16, Elite 11/13, trois étoiles dans les deux difficultés.
- 195 tests automatisés et 106 parcours Chromium mobile.

## V206 · Hourglass Run

- Vingtième entraînement, catégorie Tactics, Clockwork Bastion avec Yuki fixe et 1800 or. Vaincre six Sprites et annuler quatre véritables ruées sur des Sprites différents avec ralentissement ou gel, avant le déclenchement ou pendant la ruée. Une cible qui meurt avant sa ruée ou une annulation répétée sur la même cible ne compte pas.
- Stratégie de référence : 15/15, cinq ruées annulées. Résultat et record séparés de la campagne, aucun changement de récompense.
- 196 tests automatisés et 107 parcours Chromium mobile.

## V207 · Déplacement tactique des Gear Relays

- Lors du déplacement en préparation sur Clockwork Bastion, chaque destination affiche le nombre de plateformes actuellement occupées qui seraient alimentées (+25 % dégâts). Les cases sont annotées ⚙1/⚙2 et leur libellé est accessible. La fiche du héros affiche le compte réel en direct.
- Le calcul exclut les plateformes vides et ne change ni l'or, ni la position, ni le checkpoint avant le choix de destination. Test comparant une, deux et zéro plateforme, puis placement réel du héros.
- 197 tests automatisés et 108 parcours Chromium mobile.

## V208 · Tempo Dial

- Dix-septième gardien, soutien 140 or, 19 dégâts, portée 2,25, intervalle 1 seconde. Chaque coup retire 1,2 seconde à la résistance temporaire au recul; permet une nouvelle poussée de Gale Fan, Rift Hammer ou Sora plus tôt. Il ne repousse pas lui-même et ne change pas l'immunité des boss, Titans ou boucliers Anchor.
- Trois poses vectorielles originales; fiche, reconnaissance et rôle support. Test des coups successifs, nouvelle poussée après expiration et bouclier d'ancrage toujours actif.
- 198 tests automatisés et 109 parcours Chromium mobile.

## V209 · Transfert V200

- Export synthétique de la source V200 exacte 0aa4095ddb71, quatorze royaumes dont Clockwork Bastion 14/15, Sora 2500 XP et forge rang 3, amulette protégée et Survie 61. La V209 importe les données à l'identique, sans toucher aux autres données locales, puis réexporte le même format.
- Tous les onze anciens exports restent validés; la restauration refuse d'écraser une campagne ou bataille existante.
- 198 tests automatisés et 110 parcours Chromium mobile.

## V210 · Jalon Android signé

- APK test distinct com.joueretgagner.jouer_et_gagner.ssv210test : accueil compact, validation Clockwork, budget et prix des gardiens, recommandations de reconnaissance, Hourglass Sprite et Hourglass Run, aperçu des relais, Tempo Dial, transfert V200.
- Le workflow vérifie 199 tests (135 Node, 44 historiques, 20 identité/paquet), signature, 24 ressources et 110 parcours Chromium sur le contenu extrait. L'essai Android installé vérifie en plus la recommandation Scout, l'aperçu gratuit et l'achat explicite.
- Instructions ci/android-v210-install.txt, aucune modification serveur, portefeuille, récompenses ou Google Play.

## V211 · Retour à la carte arcade

- En ouvrant une partie depuis l'Arcade, l'application mémorise la carte réellement choisie et sa position dans la vue. Au retour, elle replace cette carte à la même hauteur et lui rend le focus; même si le contenu au-dessus a changé, le calcul reste relatif à la carte.
- Le filtre Arcade est conservé; les entrées depuis l'accueil démarrent toujours au début de l'Arcade. Aucune donnée persistante, aucun changement aux pièces ou récompenses.
- 199 tests automatisés et 110 parcours Chromium mobile, test de retour tactile et de focus étendu.

## V212 · Prochaine mission de campagne

- Une carte près de la reprise indique le premier royaume accessible non terminé sur la difficulté sélectionnée, ses vagues et ses rencontres, et la progression globale. Si tous les royaumes accessibles sont terminés, elle ouvre la liste plutôt que lancer une partie arbitraire.
- Démarrage explicite et même confirmation si un combat existe déjà; annuler rend le focus au raccourci. Changer la difficulté actualise la carte sans écrire dans la campagne.
- 199 tests automatisés et 111 parcours Chromium mobile.

## V213 · Celestial Archive

- Quinzième royaume, bibliothèque céleste, 26 vagues, 760 or, trois puits de récupération. La victoire à Clockwork Bastion déverrouille la nouvelle carte. Tempest King, The Chronarch et Void Lord composent les rencontres actuelles; les archives gardent aussi Cog Revenant et Hourglass Sprite.
- Paysage vectoriel original 600 × 480, sceau de livre, chemin à pages gravées et portails de bibliothèque. Le nouveau badge Archive Defender ne retire aucun succès antérieur; les sauvegardes V90–V210 restent compatibles.
- 203 tests automatisés et 112 parcours Chromium mobile. Le paquet vérifiera 25 fichiers obligatoires.

## V214 · Scriptorium Sigils

- Trois cases du nouveau royaume améliorent de 30 % les attaques normales du héros uniquement quand il se tient sur un Scriptorium Sigil. Ni les gardiens, ni la compétence active ou son temps de recharge ne sont modifiés.
- Le déplacement en préparation affiche 130 % et un libellé accessible sur les cases; la fiche du héros annonce le bonus en direct. Deux coups réels avant/après déplacement vérifiés; la sauvegarde ne change pas lors de la prévisualisation.
- 204 tests automatisés et 113 parcours Chromium mobile.

## V215 · Ink Shade

- Nouveau monstre des archives (vagues 6, 15, 22) et de Survie 36+. Son voile réduit de 40 % les dégâts directs des gardiens jusqu'à deux attaques normales du héros, après lesquelles la protection est dissipée définitivement. Les compétences actives et brûlures périodiques ne sont pas réduites.
- Six poses originales, symbole de voile et recommandations de reconnaissance. Tests de la vraie vague, de l'atténuation du premier coup et de la disparition de la défense après deux coups normaux.
- 205 tests automatisés et 114 parcours Chromium mobile.

## V216 · The Archivist

- Huitième boss, finale de Celestial Archive à la vague 26 et Survie 43+. À 65 % et 30 % de santé, annonce un sceau de 3,2 secondes. Deux attaques normales du héros pendant la charge l'interrompent. S'il aboutit, la récupération de compétence est arrêtée quatre secondes; les attaques normales, le déplacement et une compétence déjà prête restent disponibles.
- Douze images originales (deux formes), compteur de deux coups, état du héros et signes de charge lisibles. Le sceau est temporaire et s'efface en fin de vague; pas de nouveau champ de sauvegarde.
- 206 tests automatisés et 115 parcours Chromium mobile.

## V217 · Runic Quill

- Dix-huitième gardien, soutien 145 or, 18 dégâts, portée 2,45 cases, intervalle 1,3 seconde. Marque de 2,8 secondes : prochain coup normal du héros sur la cible +40 % de dégâts, puis marque consommée. La compétence active ne la consomme pas et les marques ne se cumulent pas.
- Trois poses originales, portrait et symbole de marque; la reconnaissance propose ce gardien contre Ink Shade et The Archivist. Test d'achat tactile et des vrais dégâts du héros avec/sans marque.
- 207 tests automatisés et 116 parcours Chromium mobile.

## V218 · Archive Court en vedette

- Septième défi vedette, trois vagues, Celestial Archive, Ren fixe, Runic Quill, Frost Mage et Spirit Archer préplacés, 1825 or disponible. Vaincre The Archivist et interrompre un sceau par deux attaques normales du héros. La stratégie de référence gagne à 15/15 et interrompt les deux sceaux.
- Vitrine et Arcade illustrées avec le véritable nouveau paysage, raccourci Archive Court, sept records distincts; accueil garde les six précédents repliables. Badge Master of Seals, sans retirer Boss Challenger ou Timekeeper.
- 208 tests automatisés et 117 parcours Chromium mobile. Le record et le défi restent isolés des récompenses et de la campagne.

## V219 · Transfert V210 vers les archives

- Export synthétique issu de la source V210 exacte 474bca4108c8 : quatorze royaumes terminés, Sora 3200 XP, équipement protégé, Survie 70. La nouvelle installation conserve les données à l'identique, déverrouille Celestial Archive sans la déclarer terminée, et réexporte le même JSON.
- Les douze exports historiques restent compatibles; restauration uniquement dans une installation vide, jamais sur une campagne ou bataille existante.
- 208 tests automatisés et 118 parcours Chromium mobile.

## V220 · Jalon Android signé

- APK test distinct com.joueretgagner.jouer_et_gagner.ssv220test : prochaine mission, 15e royaume Celestial Archive et sigils, Ink Shade, Runic Quill, The Archivist, Archive Court en vedette, transfert V210.
- Le workflow vérifie 209 tests (141 Node, 47 historiques, 21 identité/paquet), signature, 25 ressources et 118 parcours Chromium sur les fichiers extraits. L'essai Android installé inclut Archive Court avec Ren et trois gardiens préplacés.
- Instructions ci/android-v220-install.txt. Aucun changement serveur, portefeuille, récompenses ou Google Play.

## V221 · Équilibrage des archives et puissance du héros

- La fiche du héros montre les dégâts de base et de compétence réellement calculés : progression, équipement et sigil actif. Le déplacement sur une case Scriptorium fait varier uniquement les dégâts de base, avec affichage immédiatement actualisé.
- Test de référence de Celestial Archive en Story et Elite : placement réel, dépenses, ascensions, améliorations, déplacements de Ren et reliques. Les deux difficultés sont franchies en 26 vagues, sanctuaire intact et trois étoiles. Aucun changement aux règles ni à l'or de départ.
- 210 tests automatisés et 118 parcours Chromium mobile.

## V222 · Difficulté au moment de choisir une mission

- Le sélecteur Story, Elite, Nightmare se trouve désormais dans la carte Prochaine mission, près du bouton de démarrage. Le royaume recommandé et la progression changent immédiatement, le choix est signalé visuellement et accessible (focus et état sélectionné).
- Les mêmes contrôles servent à la campagne et aux entraînements personnalisés; les défis à kit fixe restent indépendants. Aucun changement de progression ou de confirmation de remplacement. Test tactile étendu de la mission suivante.
- 210 tests automatisés et 118 parcours Chromium mobile.

## V223 · Gardiens favoris

- Le joueur peut épingler le gardien sélectionné dans sa fiche et retrouver ses favoris avec Pinned only, combinable avec rôle, prix et budget. L'étoile identifie les cartes épinglées. Aucun achat implicite, sélection conservée même si un filtre masque la carte.
- Préférence locale séparée de la campagne et du portefeuille, retrouvée après rechargement. Tests d'épinglage de deux gardiens, filtre, retrait et vérification de la sauvegarde inchangée.
- 210 tests automatisés et 119 parcours Chromium mobile.

## V224 · Null Scribe

- Nouveau monstre des archives (vagues 9, 16, 25) et Survie 44+. Toutes les 2,2 secondes il efface les marques de Ren, Harmony Harp et Runic Quill des alliés ordinaires dans un rayon de 1,6 case. Les boss, cibles éloignées, ralentissements et brûlures restent inchangés. Le gel suspend la pulsation.
- Six poses originales, marque de dissipation, conseils tactiques et vraie vague. Test de suppression des trois marques, gel et absence d'effet sur le boss.
- 211 tests automatisés et 120 parcours Chromium mobile.

## V225 · Priorité Scribes

- Nouveau ciblage lorsqu'un Null Scribe peut apparaître, dans les archives et en Survie : vise ce monstre avant la cible la plus avancée. S'il n'y en a aucun à portée, l'attaque revient à First. Les autres royaumes conservent leurs boutons habituels.
- Sélection tactile et clavier, explication, reprise de formation et vrai tir contre Null Scribe vérifiés. La reconnaissance signale cette priorité pour protéger les marques des alliés.
- 212 tests automatisés et 121 parcours Chromium mobile.

## V226 · Silent Archive

- Vingt-deuxième entraînement, archives, Yuki fixe et 1950 or. Vaincre six Null Scribes et en geler quatre différents avec Frozen Realm. Les ennemis arrivent par paires; les coups de Frost Mage ne comptent pas pour l'objectif de gel du héros.
- La stratégie de référence finit à 15/15 avec quatre Scribes gelés, en gardant Yuki hors de la route initiale pour ne pas éliminer les cibles trop tôt. Record fixe séparé, aucun changement de récompense.
- 213 tests automatisés et 122 parcours Chromium mobile.

## V227 · Reconnaissance tactique du héros

- Les vagues contenant Ink Shade, Archivist, Astral Matriarch, Rune Leech ou Null Scribe (avec Yuki) proposent des conseils adaptés au héros et au terrain. Les sigils et relais sont rappelés si pertinents.
- Le bouton Preview hero position ouvre directement le mode de destination, sans déplacer le héros avant confirmation par choix de case. Le focus, l'état de la sauvegarde et les annotations de déplacement sont vérifiés sur mobile.
- 213 tests automatisés et 123 parcours Chromium mobile.

## V228 · Seal Monk

- Dix-neuvième gardien de soutien : 155 or, 24 dégâts, portée 2,25, intervalle 1,4 s. Les coups réduisent au silence Dusk Binder, Rune Leech et Null Scribe pendant 2,5 s, désactivant leurs capacités de soutien. Le silence ne se cumule pas et ne bloque jamais les phases des boss.
- Trois poses originales, rôle Support, marque de silence et conseils de reconnaissance; les effets de gel/brûlure déjà présents restent distincts. Test de tir et des trois mécanismes, puis retour du pouvoir à expiration.
- 214 tests automatisés et 124 parcours Chromium mobile.

## V229 · Transfert de la campagne V220

- Export réel du code V220 avec les 15 royaumes terminés, progression Sora, amulette légendaire protégée et Survie 83. Import dans une installation vierge, contrôle après rechargement et réexport identique.
- Refus d'écraser une bataille existante, économie de l'arcade inchangée. Aucune migration destructive.
- 214 tests automatisés et 125 parcours Chromium mobile.

## V230 · Jalon Android signé

- APK de test séparé V230, sans remplacement des installations V220 ou précédentes. Regroupe HUD, difficulté, favoris, Null Scribe, ciblage, Silent Archive, reconnaissance tactique et Seal Monk.
- Vérification d'identité, ressources, signature, tests sur les ressources extraites, puis test Android 14 installé (preuve distincte) avec le Seal Monk dans le codex Support. Transfert V220 validé sans écrasement.
- 215 tests automatisés et 125 parcours Chromium mobile.

## V231 · Revue de la formation

- Panneau compact des gardiens réellement déployés, or investi et limite du mode. Liste ordonnée par case, portrait, niveau et coordonnées. Sélection directe sans achat ni déplacement, ouvre les statistiques existantes et conserve le focus.
- Ouverture/fermeture, placement, sélection, vente et restauration vérifiés sur écran mobile 320 px; aucun changement de règles.
- 215 tests automatisés et 126 parcours Chromium mobile.

## V232 · Compteurs de vague en direct

- Sous la jauge de progression, nombre réel d'ennemis sur le terrain, en attente et pourcentage de vague, avec texte lisible et chiffres stables. Les invocations sont comptées individuellement dans le nombre présent; la jauge garde son calcul pondéré pour les divisions/reflets.
- Texte et jauge restent figés lors de la pause, disparaissent en préparation. Test mobile du HUD, pause et sanctuaire critique intégré à la suite.
- 215 tests automatisés et 127 parcours Chromium mobile.

## V233 · Lattice Sentinel

- Nouveau monstre de Celestial Archive (vagues 7, 12, 21), Survie 45+. Réduit de 25% les dégâts ordinaires reçus si un allié non-boss hors Lattice se trouve à 1,05 case. L'effet disparaît s'il est isolé ou gelé, et les compétences perforantes ignorent la garde.
- Six poses originales de sentinelle à armure de jade, marque de formation et reconnaissance tactique. Vraie vague, attaque, isolation et gel vérifiés; campagne Archive Story/Elite rejouée.
- 216 tests automatisés et 128 parcours Chromium mobile.

## V234 · Glacier Ronin

- Vingtième gardien : 145 or, 28 dégâts, portée 2,05, intervalle 1 s. Dégâts +50% sur une cible déjà ralentie ou gelée, sans appliquer lui-même de ralentissement. Synergie avec Yuki, Frost Mage, Tide Keeper et Lotus Bell, sans toucher aux autres gardiens.
- Trois poses originales, rôle Damage, conseil de reconnaissance contre Lattice Sentinel. Achat, coups ordinaires et coups sur cibles ralenties/gelées vérifiés.
- 217 tests automatisés et 129 parcours Chromium mobile.

## V235 · Frostspire Citadel

- Seizième royaume, 28 vagues, 800 or initial, nouveau tracé, Thaw Vents et Resonance Docks. Lattice Sentinels, Astral Matriarch et Archivist font partie des rencontres, avant le boss final. Décor original de citadelle de glace, sceau, chemin de verre et portails distincts.
- Déblocage à partir d'une campagne précédente complète, ancien badge Archive Defender conservé et nouveau Frostspire Defender. Extraction APK exige aussi la seizième illustration; anciens exports intacts.
- 221 tests automatisés et 130 parcours Chromium mobile.

## V236 · Frostspire Monarch

- Neuvième boss, finale de Frostspire (vague 28), Survie à partir de 44. À 65% et 30% de vie, crée un bouclier de 12% de sa vie maximale, charge pendant 3,4 secondes. Briser le bouclier annule la charge; sinon deux Lattice Sentinels rejoignent la vague et le bouclier disparaît.
- Douze poses originales (garde et charge), indication de vie du bouclier et conseils de reconnaissance. Test de vrais coups de Rift Hammer, interruption et invocation en cas d'échec.
- 222 tests automatisés et 131 parcours Chromium mobile.

## V237 · Frostspire Court

- Huitième défi de boss en accès direct dès la première installation, mis en vedette sur l'accueil et l'arcade avec illustration de Frostspire. Yuki fixe, Rift Hammer, Prism Scribe et Glacier Ronin déjà placés, 1940 or restant. Trois vagues, vaincre le Monarque et briser une garde.
- Ancien Archive Court et ses records conservés; huit records de défis distincts, Crystal Breaker ajouté sans changer Boss Challenger. Challenge sans récompense permanente ni remplacement de sauvegarde.
- 223 tests automatisés et 132 parcours Chromium mobile.

## V238 · Priorité Chilled et équilibre Frostspire

- Glacier Ronin possède désormais un ciblage Chilled propre à son rôle : attaque les ennemis ralentis ou gelés, puis revient à First si aucun n'est accessible. Le réglage est explicite, accessible et conservé dans le checkpoint, sans changer les autres gardiens.
- Campagne complète Frostspire, 28 vagues : stratégie de référence Story avec Yuki et Elite avec Ren, achats/ascensions/reliques réels, trois étoiles et sanctuaire intact. La stratégie Yuki de référence n'a pas suffi en Elite; Ren et des archers longue portée offrent une voie viable.
- 225 tests automatisés et 133 parcours Chromium mobile.

## V239 · Transfert de la campagne V230

- Export réel du code exact V230 avec 15 royaumes terminés, Archive Elite, Sora XP 4720/gear 4, amulette légendaire protégée et Survie 91. Réimportation sans modification, Frostspire disponible mais non marqué comme terminé.
- Réexport identique après rechargement, refus d'écraser une bataille existante et solde arcade inchangé. Les anciennes installations ne sont pas remplacées.
- 225 tests automatisés et 134 parcours Chromium mobile.

## V240 · Jalon Android signé

- APK distinct V240; aucune installation précédente remplacée. Formation, HUD, Lattice Sentinel, Glacier Ronin, Frostspire Citadel, Frostspire Monarch, Frostspire Court et priorité Chilled intégrés.
- Tests d'identité et de signature, 26 ressources requises, validation Chromium du contenu extrait et émulateur Android 14 séparé (preuve supplémentaire). Compatibilité V230 avec ancien export complet.
- 226 tests automatisés et 134 parcours Chromium mobile.

## V241 · Aperçu de la prochaine amélioration

- Compare avant achat le niveau actuel et suivant du gardien déployé : dégâts, portée, intervalle réel et coût; indique l'or manquant. Bonus du terrain et des soutiens pris en compte et actualisés pendant la vague.
- Aucun achat implicite. L'aperçu disparaît au niveau maximal ou à la porte d'ascension, puis revient après choix de voie.
- 226 tests automatisés et 135 parcours Chromium mobile.

## V242 · Prochaine mission depuis l'accueil

- Accès direct au prochain royaume Story disponible depuis l'accueil et l'arcade, avec chapitre, nombre de vagues et progression réelle. Disparaît si tous les royaumes Story sont terminés.
- Si une bataille existe, ouvre la confirmation de remplacement déjà éprouvée; conserver la sauvegarde laisse son contenu identique. Ouverture explicite d'une nouvelle mission uniquement après confirmation.
- 226 tests automatisés et 136 parcours Chromium mobile.

## V243 · Aperçu du héros équipé

- Dans le choix des héros, compare le rang permanent, dégâts normaux, dégâts de compétence, délai et portée/intervalle à l'entrée en bataille. Calcul réel avec équipement, rang, butin et compétences, avant les bonus temporaires du terrain.
- Sélection accessible et focus conservé. Test d'un ancien export Sora équipé comparant l'aperçu au HUD réel, sans écriture de campagne avant la bataille.
- 226 tests automatisés et 137 parcours Chromium mobile.

## V244 · Chilled Formation

- Vingt-quatrième entraînement, 2050 or, Yuki fixe. Toucher six Lattice Sentinels distincts avec les coups bonifiés de Glacier Ronin sur des ennemis déjà ralentis/gelés; un même ennemi ne compte jamais deux fois. Trois vagues.
- Combinaison réelle de Frost Mage, ciblage Chilled et Glacier Ronin : référence 6/6 et sanctuaire 15/15. Entraînement séparé, aucune récompense permanente ni remplacement de campagne.
- 227 tests automatisés et 138 parcours Chromium mobile.

## V245 · Formation et accès aux détails

- Répartition réelle Damage, Control, Support dans la revue de formation; portraits plus compacts. Bouton Inspect pour le gardien sélectionné, qui défile jusqu'à ses statistiques et place le focus sans achat ni action de combat. Même accès après sélection d'une case sur le terrain.
- La vente retire le gardien et actualise les rôles. Test tactile des quantités, sélection sans dépense, accès direct, vente et reprise.
- 227 tests automatisés et 138 parcours Chromium mobile.

## V246 · Alignement de l'accueil mobile

- Contrôle visuel de l'accueil Frostspire : la prochaine mission et le bilan des défis prennent désormais toute la largeur des actions au lieu de se retrouver sur deux colonnes étroites. Titres longs lisibles et bouton Play stable, au moins 44 px de haut.
- Vérification aux tailles 320 et 390 px sans débordement; chemin de reprise et confirmations inchangés. Le bouton Deploy de planification occupe une ligne tactile complète et reste accessible au-dessus de la barre fixe; test de hit-testing réel après défilement.
- 227 tests automatisés et 138 parcours Chromium mobile.

## V247 · Reconnaissance des ennemis par royaume

- La fiche terrain offre une liste repliable des monstres ordinaires réellement programmés dans toutes les vagues : type, quantité totale, première et dernière apparition. Les boss restent dans leur calendrier dédié; divisions et invocations ne sont pas comptées comme apparitions initiales.
- Disponible même pour consulter un royaume verrouillé, sans déblocage ni sauvegarde modifiée. Vérification de toutes les quantités Frostspire, navigation vers Archive, focus et écran mobile.
- 227 tests automatisés et 139 parcours Chromium mobile.

## V248 · Cible actuelle des gardiens

- Pendant une vague, le gardien sélectionné affiche le prochain ennemi qu'il ciblerait si son attaque partait maintenant et le nombre d'ennemis dans sa portée réelle. Le calcul utilise exactement la même sélection que le tir, sans modifier les ennemis ni la formation.
- Changer de priorité Chilled/First actualise le texte, y compris pendant une pause; montre explicitement une portée vide. Test de vraie attaque et vérification mobile, aucune modification de règles.
- 228 tests automatisés et 140 parcours Chromium mobile.

## V249 · Transfert de la campagne V240

- Export réalisé depuis le code V240 : 16 royaumes terminés dont Frostspire, Archive Elite, Sora XP 5550/gear 4, amulette légendaire protégée, Survie 100. Restauration, rechargement et réexport identique sur installation vierge, sans écraser une bataille existante ni modifier l'arcade.
- Aucun changement destructif de format ou des installations précédentes.
- 228 tests automatisés et 141 parcours Chromium mobile.

## V250 · Jalon Android signé

- APK de test séparé V250 : aperçu des améliorations et des héros, accès Story en vedette, Chilled Formation, inspection des gardiens, reconnaissance du royaume et cible réelle. Sauvegardes V240 compatibles; anciennes installations conservées.
- Contrôles d'identité Android, 26 ressources, signature, Chromium sur le contenu extrait et émulateur Android 14 séparé avec le raccourci Story et la confirmation de conservation de sauvegarde.
- 229 tests automatisés et 141 parcours Chromium mobile.

## V251 · Comparaison rapide des gardiens

- Le codex permet de trier les gardiens par coût croissant, portée décroissante ou intervalle d'attaque le plus court. Le filtre de rôle reste combinable et le tri initial peut être restauré.
- Les valeurs sont celles du niveau 1, sans bonus de terrain; aucun achat ni modification de sauvegarde. Vérification tactile des trois tris, de l'ordre exact et du focus.
- 229 tests automatisés et 141 parcours Chromium mobile.

## V252 · Rejouer Frostspire Court

- Corrige un renvoi erroné vers Mirror Court depuis le résultat de Frostspire. Les huit défis rapides ont maintenant chacun leur action de reprise explicite; les entraînements normaux, quotidien, campagne et Survie conservent leurs chemins.
- Un vrai combat Frostspire se termine puis le bouton Play again recrée Frostspire, Yuki et les trois gardiens d'origine, avec 1940 or, sans toucher à la campagne.
- 229 tests automatisés et 141 parcours Chromium mobile.

## V253 · Rime Shell

- Nouveau monstre de Survie à partir de la vague 47 : armure de givre, réduit les dégâts normaux de 35% uniquement lorsqu'il est ralenti ou gelé. La brûlure annule cette réduction, et les dégâts directs de compétence qui ignorent les protections restent inchangés. Les campagnes existantes ne changent pas.
- Six frames originales, marque d'armure, conseil de reconnaissance et entrée du codex. Vérification de dégâts réels, apparition dans la vague et rendu de l'atlas.
- 230 tests automatisés et 142 parcours Chromium mobile.

## V254 · Cinder Duelist

- Vingt-et-unième gardien : 150 or, dégâts de base 30, portée 1,9, intervalle 0,95 s. +45% de dégâts directs sur une cible déjà en feu. Ne crée ni ne consomme la brûlure. Synergie avec Ember Witch, Phoenix Brazier, Akira et l'armure de Rime Shell.
- Trois poses originales, codex classé Damage, conseils contre Rime Shell, achat et reprise de formation vérifiés avec vrais dégâts. Aucun changement de récompense ou ancien format.
- 231 tests automatisés et 143 parcours Chromium mobile.

## V255 · Priorité Burning

- Cinder Duelist dispose d'une priorité propre : cible les ennemis en feu accessibles avant les autres; si aucun ne brûle, revient à First. La sélection utilise la même règle que le tir réel et la cible prévisualisée.
- Réglage tactile explicite, focus conservé et reprise du checkpoint. Les autres gardiens ne peuvent pas adopter cette priorité; les anciens réglages sont inchangés.
- 232 tests automatisés et 144 parcours Chromium mobile.

## V256 · Rime Forge

- Vingt-cinquième entraînement, Yuki fixe et 2200 or. Trois vagues pour tester Cinder Duelist et Rime Shell dès la première installation, sans attendre la vague 47 de Survie. Objectif : six Rime Shells distincts touchés par un coup bonifié pendant leur brûlure.
- Référence réelle avec Ember Witch, Phoenix Brazier et priorité Burning : 6/6 et sanctuaire intact 15/15. Le score reste indépendant de la campagne; aucune récompense permanente ou sauvegarde remplacée.
- 233 tests automatisés et 145 parcours Chromium mobile.

## V257 · Rime Forge en vedette

- Accès direct depuis l'accueil et l'arcade au nouvel entraînement, accompagné de son meilleur score de sanctuaire réel. Le défi ouvre un kit fixe Yuki Story de 2200 or et conserve la bataille enregistrée; aucune récompense permanente.
- Carte tactile pleine largeur, testé depuis les deux entrées sur écran 320 px, puis reprise de la formation de campagne intacte.
- 233 tests automatisés et 146 parcours Chromium mobile.

## V258 · Conditions de départ des entraînements

- Avant lancement, le panneau affiche les véritables or, vies du sanctuaire, héros et rang, avec difficulté sélectionnée. Le calcul utilise exactement la même création de bataille que le bouton Start training, y compris le kit fixe et les talents du joueur.
- Le choix du drill et du kit conserve le focus; vérification tactile des valeurs d'un Sora équipé puis du kit fixe Yuki en Elite, sans modification de campagne.
- 233 tests automatisés et 147 parcours Chromium mobile.

## V259 · Transfert de la campagne V250

- Export effectué depuis le code exact V250, avec les 16 royaumes terminés, Frostspire Elite, Sora XP 6320/gear 4, équipements protégés et Survie 109. Restauration en installation vierge, rechargement et réexport exactement identiques.
- Refus d'écraser une bataille existante, pas de changement du solde arcade, anciennes versions conservées.
- 233 tests automatisés et 148 parcours Chromium mobile.

## V260 · Jalon Android signé

- APK de test distinct V260, regroupant tri du codex, reprise Frostspire, nouveau monstre Rime Shell, gardien Cinder Duelist, priorité Burning et accès Rime Forge en vedette; aperçu réel des conditions d'entraînement.
- Vérifications d'identité, signature, 26 ressources, Chromium mobile sur fichiers extraits et émulateur Android 14 isolé avec chemin Rime Forge et retour à la formation existante. Transfert V250 testé; ne remplace aucune autre installation.
- 234 tests automatisés et 148 parcours Chromium mobile.

## V261 · Rime Dragon

- Dixième boss, en Survie à partir de la vague 53. À 65% puis 30% de vie, charge un souffle pendant trois secondes. L'embraser interrompt la charge; sinon les escortes ordinaires dans 2,2 cases gagnent 25% de réduction des dégâts normaux pendant quatre secondes, tant qu'elles ne brûlent pas. Aucun boss ne bénéficie de cette armure.
- Deux formes originales de six frames, alerte accessible, marque d'armure et conseils de reconnaissance. Le filtre de boss de campagne ne propose que les boss réellement présents en campagne. Test de vraie attaque de feu et apparition en Survie.
- 235 tests automatisés et 149 parcours Chromium mobile.

## V262 · Emberglass Palace

- Dix-septième royaume, après Frostspire, 30 vagues, 850 or. Route originale de verre incandescent, trois Ember Rifts et trois cases de brise-bouclier; Rime Shell apparaît en campagne. Boss aux vagues 15 (Monarch), 22 (Chronarch) et 30 (Rime Dragon).
- Illustration originale, sceau, portail et sanctuaire propres au royaume. Le code ancien continue de lire les 16 royaumes terminés sans débloquer ni marquer Emberglass comme terminé automatiquement. Test de déblocage, achat Cinder Duelist et reprise.
- 239 tests automatisés et 150 parcours Chromium mobile.

## V263 · Emberglass Court

- Neuvième défi de boss, accessible dès une installation neuve depuis Shadow Siege, avec Akira fixe, Ember Witch, Cinder Duelist (Burning) et Phoenix Brazier déjà placés. 2050 or restant, trois vagues, interruption du souffle du Rime Dragon par le feu.
- Combat de référence réellement joué : deux souffles interrompus, Dragon vaincu, sanctuaire 15/15. Record propre au défi et bouton Play again recrée le même kit; aucune modification de campagne.
- 240 tests automatisés et 151 parcours Chromium mobile.

## V264 · Emberglass Court en vedette

- L'accueil et l'arcade présentent le nouveau panorama Emberglass Palace et donnent accès au neuvième défi de boss, avec son record fixe réel. Frostspire et les sept anciens défis restent accessibles; l'ancien succès Boss Challenger conserve les cinq défis d'origine.
- Vérification tactile des deux entrées, du score affiché et de la reprise intacte de Sakura Gate.
- 240 tests automatisés et 152 parcours Chromium mobile.

## V265 · Stratégie du boss final avant la mission

- La reconnaissance de chaque royaume propose trois gardiens et leur coût contre le véritable boss final, avec raisons concrètes. Pour Emberglass, Ember Witch interrompt le Rime Dragon et Phoenix Brazier expose les escortes protégées. Disponible même si le royaume est verrouillé, sans achat ni écriture.
- Référence des 30 vagues d'Emberglass, Story Akira et Elite Ren : achats, spécialisations, reliques et compétences réels, trois étoiles, sanctuaire intact 16/16 et 13/13.
- 241 tests automatisés et 152 parcours Chromium mobile.

## V266 · Progression Emberglass dans le profil

- Deux nouvelles réussites locales : Emberglass Defender pour le royaume et Dragon Conqueror pour le défi fixe. Le profil affiche aussi le nombre de défis de boss fixes terminés et un raccourci vers les badges.
- Calcul à partir des vrais records séparés; les 13 anciens succès, dont Boss Challenger à cinq défis et Beyond Eclipse à treize royaumes, conservent leurs conditions. Aucun gain monétaire, aucune écriture lors de la consultation.
- 241 tests automatisés et 152 parcours Chromium mobile.

## V267 · État réel de la cible

- Le gardien sélectionné affiche la vie et le bouclier restants de sa cible actuelle, ainsi que ses protections et états utiles : armure Rime, souffle du Dragon, Lattice, lanterne, voile, reflet, gel, lenteur, brûlure. Les bonus conditionnels Glacier/Cinder sont explicitement signalés.
- Mise à jour pendant la bataille ou en pause, sans modifier les ennemis. Le détail disparaît si la portée est vide; vérification réelle de l'armure qui se désactive au contact du feu.
- 242 tests automatisés et 152 parcours Chromium mobile.

## V268 · Première défense guidée

- Pour un nouveau joueur sans campagne ni bataille sauvegardée, accès facultatif à Mixed Patrol fixe depuis l'accueil et l'arcade. Trois vagues, 500 or, aucun impact permanent; le raccourci disparaît après un premier record ou une campagne commencée.
- Guide en trois étapes au début : Blade Guardian, Frost Mage, lancement de vague. Les deux achats sont explicites et utilisent l'or réel de la bataille. Test tactile complet et sauvegarde de campagne séparée.
- 242 tests automatisés et 153 parcours Chromium mobile.

## V269 · Transfert de la campagne V260

- Export depuis le code exact V260 : 16 royaumes terminés, Frostspire Nightmare, Sora XP 7040/gear 4, objets protégés et Survie 117. Import et réexport après rechargement identiques sur une installation vierge; Emberglass accessible, non marqué comme terminé.
- Les anciens records restent intacts. Refus d'écraser une bataille existante; solde arcade et anciennes installations inchangés.
- 242 tests automatisés et 154 parcours Chromium mobile.

## V270 · Jalon Android signé

- APK de test distinct V270, incluant Emberglass Palace, Rime Dragon, Emberglass Court en vedette, conseils de reconnaissance, détails des cibles, badges et première défense guidée.
- Corrige la barre de navigation tactile qui pouvait perdre son hit-testing après remplacement du long écran campagne sur Chromium récent (APK V260 non livrée). Barre permanente, contexte de rendu séparé et marge de défilement sur les contrôles plutôt que sur le viewport; test de touches aux coordonnées exactes à 320 et 390 px.
- Contrôles d'identité, signature, 27 ressources, Chromium sur fichiers extraits et émulateur Android 14 isolé avec le défi Emberglass et conservation de la formation existante. Transfert V260 vérifié; ne remplace aucune ancienne installation.
- 243 tests automatisés et 155 parcours Chromium mobile.

## V271 · Aperçu des reliques méritées

- Les reliques offertes comparent les véritables statistiques du gardien sélectionné (dégâts, portée, intervalle), du héros équipé, du sanctuaire ou de la prime d'un Shadow. Le soin est plafonné aux vies maximales.
- Projection sans achat, sans modifier la formation ou le checkpoint. Test de trois vagues réelles et choix explicite de Crimson Pact donnant exactement le bonus affiché.
- 244 tests automatisés et 156 parcours Chromium mobile.

## V272 · Indications de combat réellement actives

- Lors d'une vérification visuelle, le gardien Cinder Duelist affichait à tort « Time-locked » avant la première vague, car le style des notes forçait leur affichage malgré l'attribut hidden. Correction générale : les signaux de combat inactifs restent invisibles, sans masquer un signal actif.
- Test de l'état normal d'Emberglass et du véritable verrou du Chronarch avant, pendant et après expiration. Aucune modification des règles du combat ni des données sauvegardées.
- 244 tests automatisés et 156 parcours Chromium mobile.

## V273 · Commandes de vague au-dessus du terrain

- Le lancement, la pause/reprise et la vitesse sont maintenant au-dessus de la carte plutôt qu'en dessous du héros et de la revue de formation. Évite de faire défiler tout le panneau pour lancer ou arrêter une vague.
- Groupe accessible et libellés explicites de pause, reprise et vitesse; un seul bouton par action. Test de l'ordre réel des commandes au-dessus du terrain et de la bataille avec pause.
- 244 tests automatisés et 156 parcours Chromium mobile.

## V274 · Sélection rapide des gardiens

- Sous le terrain, quatre gardiens maximum : sélection actuelle, favoris épinglés, puis Blade/Frost/Spirit par défaut. Le coût est visible et le nom complet accessible. La sélection reste indépendante du filtre de la grande liste.
- Aucun achat implicite : le joueur choisit une tour puis une case libre. Le raccourci conserve les favoris et la formation après reprise; test tactile 320 px.
- 244 tests automatisés et 157 parcours Chromium mobile.

## V275 · En-tête de combat compact

- L'écran de combat actif n'affiche plus deux grands titres superposés. Il conserve le titre Shadow Siege, le retour Arcade, les pièces, le royaume et les réglages, mais récupère de la hauteur pour le terrain, le bouton Start wave et les choix rapides.
- Contrôle visuel et tactile à 320×720 et 390×844, lancement visible, navigation de retour conservée. Aucun changement des récompenses ou règles de combat.
- 244 tests automatisés et 158 parcours Chromium mobile.

## V276 · Navigation dans le flux de page

- La seconde compilation V270 a révélé que Chromium 151 pouvait toujours attribuer une touche au long panneau campagne plutôt qu'à la barre fixe, malgré la barre permanente. La navigation devient désormais sticky dans le flux réel, avec une zone de contenu extensible; elle garde son emplacement en bas et ne dépend plus d'une couche fixed indépendante.
- Le parcours Rime Forge vérifie le véritable élément sous le point tactile avant chaque geste à l'écran, puis la navigation réellement active. Le test de la barre permanente couvre aussi 320 et 390 px. Les actions de navigation et sauvegardes sont inchangées.
- 244 tests automatisés et 158 parcours Chromium mobile.

## V277 · Raccourcis de déploiement lisibles

- Les quatre choix rapides affichent un nom court reconnaissable sous leur portrait, leur prix et l'étoile si épinglés. Le nom complet reste accessible. La rangée vient juste après le terrain et les indications de ciblage, avant les notes et le héros.
- Test de lisibilité à 320 px, sélection sans achat, achat explicite et reprise de la formation préservée.
- 244 tests automatisés et 158 parcours Chromium mobile.

## V278 · Prévalidation Android et reprise des téléchargements

- Huit parcours tactiles critiques peuvent maintenant être vérifiés avant toute compilation Gradle : arcade, mission Story, Rime Forge, navigation, Emberglass, débutant, déploiement et commandes. La suite complète sur les ressources de l'APK restera obligatoire.
- Nouveau script de compilation : au maximum trois tentatives uniquement pour refus temporaire du réseau (429/502/503/504, délai ou reset), avec attente progressive. Une erreur de compilation normale arrête immédiatement; aucun APK incomplet copié. Trois tests de comportement et vérification de l'identité intégrés à la CI.
- 247 tests automatisés, 158 parcours Chromium mobile + prévalidation de huit parcours.

## V279 · Transfert depuis le format V270

- Export réalisé avec le code exact V270 : 17 royaumes terminés, Emberglass Elite, Sora XP 7810/gear 4, équipement protégé, Survie 128. Restauration et réexport identiques après rechargement.
- Les exports de V250, dernière APK effectivement livrée, et des anciennes versions restent testés individuellement. Refus d'écraser une bataille existante et portefeuille intact.
- 247 tests automatisés et 159 parcours Chromium mobile.

## V280 · Jalon Android signé

- APK de test distinct V280 : regroupement des nouveautés Rime et Emberglass, interface de combat compacte, commandes proches du terrain, raccourcis de gardiens et navigation sticky corrigée. Les jalons V260/V270 n'ont pas été livrés à cause du test tactile bloqué.
- Prévalidation tactile préalable au build, reprise uniquement des erreurs réseau temporaires, contrôles d'identité, signature, 27 ressources et suite Chromium complète sur les fichiers extraits. Transfert des exports V90–V270, y compris V250 dernière APK livrée. Validation Android 14 isolée supplémentaire.
- 248 tests automatisés et 159 parcours Chromium mobile.

## V281 · Glass Mender

- Nouveau monstre de soutien en Survie dès la vague 58 : toutes les 2,4 secondes, répare 20% du bouclier maximal des alliés ordinaires déjà dotés d'un bouclier et proches (1,6 case), sans dépasser leur maximum ni créer un nouveau bouclier. Jamais sur un boss. Gel et silence de Seal Monk bloquent sa pulsation.
- Six frames originales, symbole de réparation, codex et reconnaissance tactique, vrais tests des dégâts et du contre. Les campagnes existantes ne changent pas.
- 249 tests automatisés et 160 parcours Chromium mobile.

## V282 · Obsidian Needle

- Vingt-deuxième gardien, 145 or, 19 dégâts, portée 2,35, intervalle 1,15 s. Marque pendant trois secondes les ennemis ordinaires dotés d'un bouclier : empêche la réparation du Glass Mender et la régénération du Jade Scarab, sans toucher les boucliers de boss ni les soins de vie.
- Trois poses originales, rôle soutien, icône de marque et détail de cible lisible. Achat et reprise de formation, dégâts réels et expiration testés.
- 250 tests automatisés et 161 parcours Chromium mobile.

## V283 · Priorité Repairable

- Obsidian Needle cible d'abord les ennemis ordinaires ayant une capacité de bouclier et non marqués, même lorsque leur bouclier est vide. Préfère ensuite les cibles déjà marquées, puis First. Cette priorité répartit la protection anti-réparation au lieu de tirer systématiquement sur le même ennemi.
- Réglage spécifique au gardien, sauvegardé, repris et affiché par le calcul de cible réel. Vérification des deux marques obtenues et du repli si aucun ennemi réparable.
- 251 tests automatisés et 162 parcours Chromium mobile.

## V284 · Glassworks

- Vingt-septième entraînement, Sora fixe, 2250 or, trois vagues. Le joueur doit empêcher quatre réparations de Glass Mender sur quatre ennemis marqués différents. Ne compte que l'instant où la réparation aurait réellement eu lieu : pas de simple marque ni de répétition sur le même ennemi.
- Référence jouée avec Obsidian Needle et Repairable : dix réparations distinctes empêchées, sanctuaire intact 15/15. Record local séparé et campagne intacte.
- 252 tests automatisés et 163 parcours Chromium mobile.

## V285 · Glassworks en vedette

- Accès direct au nouveau drill depuis l'accueil et l'arcade, score local réel et kit fixe Sora de 2250 or. Les deux cartes tactiques restent distinctes : Glassworks pour la réparation, Rime Forge pour la brûlure.
- Deux chemins tactiles vérifiés à 320 px, sans écrire la campagne; reprise de la formation existante après entraînement intacte.
- 252 tests automatisés et 164 parcours Chromium mobile.

## V286 · Glass Harbinger

- Onzième boss en Survie à partir de la vague 66. À 65% et 30% de vie, lie jusqu'à trois escortes ordinaires proches possédant un bouclier, pendant 3,2 s. Briser les boucliers liés interrompt le rituel; sinon la moitié des boucliers restants est réellement transférée au boss, dans la limite de 15% de sa vie maximale.
- Deux formes de six frames originales, marque des escortes liées, alerte de boss accessible, conseils de Prism/Rift. Test du vrai bris de bouclier et d'un transfert de 50 sur 100 sans création de bouclier.
- 253 tests automatisés et 165 parcours Chromium mobile.

## V287 · Prismforge Bastion

- Dix-huitième royaume après Emberglass, 32 vagues, 900 or. Route originale de prismes, trois cases brise-bouclier et trois sigils du héros. Glass Mender rejoint la campagne; Rime Dragon à la vague 16, Frostspire Monarch à 24, Glass Harbinger à 32.
- Illustration originale, portail, sceau et sanctuaire distincts. Test de déblocage après Emberglass existant, déploiement Obsidian Needle et sauvegarde de la formation.
- 257 tests automatisés et 166 parcours Chromium mobile.

## V288 · Prismforge Court et équilibre du royaume

- Dixième défi rapide : kit Ren avec Prism Scribe, Obsidian Needle et Rift Hammer, 2190 or restant. Objectif : vaincre le Harbinger et interrompre un véritable rituel avec au moins une escorte effectivement liée, pas une charge sans cible.
- Référence réelle trois vagues, priorité Boss puis Shielded pendant le rituel, 15/15 et une vraie interruption. Campagne complète 32 vagues Story Yuki et Elite Ren testée avec achats/runes/ascensions, trois étoiles et sanctuaire intact.
- 259 tests automatisés et 167 parcours Chromium mobile.

## V289 · Prismforge Court en vedette

- Nouveau panorama Prismforge Bastion sur l'accueil et l'arcade, accès direct à Prismforge Court avec le record fixe réel. Emberglass reste en vedette et huit anciens défis sont regroupés sous un bouton. Le profil affiche dix défis; les conditions historiques de Boss Challenger sont conservées.
- Vérification des raccourcis et du record, navigation tactile et retour à la formation sauvegardée. Les autres défis, le portefeuille et les anciens badges demeurent accessibles.
- 259 tests automatisés et 168 parcours Chromium mobile.

## V290 · Jalon Android signé

- APK de test distinct V290 : Glass Mender, Obsidian Needle, priorité Repairable, Glassworks, Glass Harbinger, Prismforge Bastion (32 vagues) et Prismforge Court en vedette.
- Export effectué avec le code exact V280, 17 royaumes terminés, Emberglass Nightmare, Sora XP 8640/gear 4 et Survie 139. Restauration et réexport identiques; Prismforge accessible mais non terminé. Pas d'écrasement de campagne ou de changement d'arcade.
- Prévalidation tactile, reprise réseau temporaire, identité Android, signature, 28 ressources, Chromium complet sur contenu extrait, et émulateur Android 14 isolé avec l'accès Prismforge.
- 260 tests automatisés et 169 parcours Chromium mobile.

## V291 · Badges Prismforge

- Deux nouveaux badges locaux distincts : Prismforge Defender (royaume terminé) et Harbinger Conqueror (défi fixe terminé). Le badge Boss Challenger reste lié à la liste explicite des cinq défis historiques, même si d'autres sont ajoutés.
- Les badges reflètent uniquement les records existants; aucun changement de récompenses, de progression ou de sauvegarde. Vérification sur écran tactile 320 px, records vierges, anciens et récents.
- 260 tests automatisés et 169 parcours Chromium mobile.

## V292 · Conseils anti-boucliers

- Codex et reconnaissance expliquent comment Obsidian Needle bloque la recharge, même sur une escorte au bouclier vide, et comment utiliser la priorité Shielded pendant le rituel du Harbinger avant de revenir à Boss.
- Conseils spécifiques à Yuki contre Glass Mender et Akira contre Rime Dragon, sans modification des règles de combat ou des sauvegardes.
- 260 tests automatisés et 169 parcours Chromium mobile.

## V293 · Priorité Linked

- Prism Scribe et Rift Hammer peuvent cibler automatiquement les boucliers effectivement liés par le Glass Harbinger. En leur absence, la priorité revient à un boss à portée puis à First; les autres boucliers ne détournent pas l'attaque d'une escorte liée.
- Même sélecteur pour l'aperçu et le tir réel, aide accessible, sauvegarde de formation et anciens modes conservés. Codex et reconnaissance expliquent le nouveau mode.
- 261 tests automatisés et 170 parcours Chromium mobile.

## V294 · Bastion Ram

- Nouveau monstre de Survie à partir de la vague 70 : 205 PV, 95 bouclier, 0,68 vitesse et 50 or. Il inflige quatre dégâts au sanctuaire tant que son bouclier tient, deux une fois exposé. Une vraie raison de briser le bouclier même si l'ennemi approche de la sortie.
- Six sprites originaux animés, marque tactique lisible, codex et conseils de reconnaissance. Les vagues de campagne précédentes restent identiques; tests des deux dégâts et de l'apparition réelle.
- 262 tests automatisés et 171 parcours Chromium mobile.

## V295 · Gate Sentinel

- 23e gardien original : 150 or, 24 dégâts, 2,35 portée, 1,05 s. Bonus de 75 % sur les trois derniers segments de la route, idéal pour intercepter un Bastion Ram avant le sanctuaire.
- Trois poses originales, aperçu de dégâts et suggestions de placement prioritaires pour la fin du chemin. Test réel : 24 dégâts avant la zone, 42 dans la zone; achat explicite et reprise intacte.
- 263 tests automatisés et 172 parcours Chromium mobile.

## V296 · Last Stand

- 29e exercice : kit Yuki fixe, trois vagues, six Bastion Rams. Objectif : gagner et toucher quatre Rams distincts avec le bonus réel du Gate Sentinel sur la fin du trajet.
- Référence vérifiée : deux Gate Sentinels près du sanctuaire et Rift Hammer, améliorations entre vagues, six Rams touchés et 15/15 vies. Accessible dès une nouvelle installation; campagne, pièces de l'arcade et sauvegarde inchangées.
- 264 tests automatisés et 173 parcours Chromium mobile.

## V297 · Stabilité des contrôles Chrome

- Le build V290 a signé et validé son identité, mais le contrôle Dusk Binder a échoué sur une expression JavaScript de test rejetée par la politique CSP. Correctif des attentes Binder, Moon Lance et audio avec fonctions explicites, sans affaiblir la sécurité ou retirer un test.
- Deux contrôles automatisés analysent toutes les attentes des tests mobiles et conservent `script-src 'self'`. Ils précèdent chaque parcours, y compris le précontrôle APK. Les quatre tests ciblés réussissent avec la politique stricte.
- 266 tests automatisés et 173 parcours Chromium mobile.

## V298 · Last Stand en vedette

- Accès direct à l'exercice Last Stand sur l'accueil et l'arcade, avec record du kit fixe et aperçu du nouveau Gate Sentinel et Bastion Ram. Glassworks, Rime Forge et Prismforge Court restent accessibles.
- Parcours tactile réel à 320 px, navigation et reprise de la campagne inchangée. Le raccourci est ajouté au précontrôle APK.
- 266 tests automatisés et 174 parcours Chromium mobile.

## V299 · Dawnwatch Keep

- 19e royaume, 34 vagues, 970 or initial; nouvelle route de 27 tuiles unique, Wells de récupération héroïque et trois Gear Relays. Bastion Rams et Glass Menders font leur entrée dans la campagne; Jade Sovereign à la 17e vague, Rime Dragon à la 26e et Glass Harbinger à la 34e.
- Panorama original de forteresse maritime dorée, sceau, matériau du chemin et sanctuaire distincts; le paysage devient la vedette sur l'accueil et l'arcade. Le sanctuaire Prismforge reçoit son dessin prévu, séparé du matériau de route.
- Campagne complète de référence Story Yuki et Elite Ren : 34 vagues, trois étoiles et sanctuaire intact. Les anciens royaumes, records et règles de déverrouillage restent inchangés.
- 268 tests automatisés et 175 parcours Chromium mobile.

## V300 · Jalon Android signé

- APK de test distinct V300 : 19 royaumes, 23 gardiens, 11 boss, Dawnwatch Keep 34 vagues, Bastion Ram, Gate Sentinel, Last Stand en vedette et ciblage Linked. Correctif CSP des tests sans relâcher la politique de sécurité.
- Export effectué avec le code exact V290 : 18 royaumes terminés, Prismforge Elite, Sora XP 9510/gear 4, Survie 150. Restauration et réexport identiques, Dawnwatch déverrouillé mais non terminé. Les sauvegardes V280 et antérieures restent compatibles sans écrasement d'une campagne ou bataille en cours.
- Prévalidation tactile, reprise temporaire en cas de réseau, identité Android, signature, 29 ressources, Chromium complet sur contenu extrait et essai Android 14 isolé incluant Last Stand.
- 269 tests automatisés et 176 parcours Chromium mobile.

## V301 · Accueil plus compact

- Last Stand reste en vedette; les deux exercices précédents sont regroupés sous un bouton accessible sur l'accueil. L'arcade continue à les afficher directement, et les records sont conservés.
- Contrôle tactile réel à 320 et 390 px : la section quotidienne remonte d'au moins 110 px, ouverture/repli avec focus et état annoncés, navigation et campagne préservées. Contrôle Android mis à jour pour ouvrir le groupe.
- 269 tests automatisés et 177 parcours Chromium mobile.

## V302 · Accès rapide au roster en combat

- Un bouton dans Quick deploy mène au roster complet, puis Battlefield ramène immédiatement au terrain. Les gardiens rapides, filtres, sélection actuelle et état de pause restent intacts.
- Focus clavier et tactile à 320 et 390 px, aucun achat implicite, aucune progression pendant la pause; les commandes compactes restent visibles.
- 269 tests automatisés et 178 parcours Chromium mobile.

## V303 · Solar Colossus

- 12e boss original, Survie vague 77+. 1200 PV de base, 17 % d'armure. À 65 % et 30 % de vie, charge solaire de 3,6 secondes. Il faut appliquer brûlure et ralentissement/gel ensemble; sinon les escortes ordinaires à 2,4 tuiles gagnent 45 % de vitesse pendant quatre secondes.
- Vitesse du Courier et du Colossus non cumulable, Tide Keeper dissipe les deux. Deux poses animées de six images originales, barre de phase et avertissement accessibles, codex et reconnaissance.
- Tests des vrais dégâts, deux états de charge, vitesse effective, portée, et suppression du bonus. 270 tests automatisés et 179 parcours Chromium mobile.

## V304 · Solar Court

- 11e défi de boss, 30e exercice, trois vagues sur Dawnwatch Keep. Yuki en kit fixe, Ember Witch, Frost Mage et Tide Keeper prêts, 2235 or. Objectif : vaincre Solar Colossus et interrompre une charge avec brûlure et froid simultanés.
- Accès immédiat dans le jeu et sur les deux surfaces de l'application. Le record de la formation fixe et les anciens défis restent distincts.
- Référence véritable 15/15, deux surges interrompus, retour en arcade et relance sans modifier la campagne. 271 tests automatisés et 180 parcours Chromium mobile.

## V305 · Twilight Archer

- 24e gardien original : 160 or, 30 dégâts, 2,45 portée et 1,15 seconde. Bonus de 80 % contre un ennemi simultanément brûlant et ralenti ou gelé, sans produire lui-même les états.
- Trois poses originales, nouveau portrait, détails/codex, filtre Damage et aperçu de la cible en direct. Les vrais tirs infligent 30 dégâts si aucun état ou un seul, 54 si les deux.
- 272 tests automatisés et 181 parcours Chromium mobile.

## V306 · Priorité Dual status

- Twilight Archer cible automatiquement les ennemis avec les deux états (brûlure et ralentissement ou gel), puis revient à First si aucun n'est à portée. Cette priorité reste spécifique à ce gardien.
- Sélecteur commun entre aperçu et tir, sauvegarde de formation, focus tactile et reconnaissance du Solar Colossus mis à jour. Dégâts réels 54 sur une cible combinée puis 30 sur la première cible.
- 273 tests automatisés et 182 parcours Chromium mobile.

## V307 · Parcours Android de reconnaissance fiabilisé

- Le test supplémentaire V290 a installé l'APK et joué plusieurs défis, mais son défilement de recherche du codex n'a pas atteint le bouton. Il utilise désormais le raccourci réel Guardian guide avant de toucher Open guardian codex, sans injection JavaScript ni contournement de l'interface.
- Contrôle unitaire de l'ordre des touches ADB, et parcours Chromium tactile supplémentaire du raccourci jusqu'à l'ouverture/fermeture du codex. Le nouvel essai natif restera à valider sur le prochain APK.
- 274 tests automatisés et 182 parcours Chromium mobile.

## V308 · Twilight Forge

- 31e exercice, kit Yuki fixe, trois vagues et 1700 or. Allier Ember Witch, Frost Mage et Twilight Archer, avec la priorité Dual status, pour toucher six ennemis différents sous deux états.
- Référence réelle 15/15, quatorze ennemis distincts touchés par le bonus. Défi accessible immédiatement depuis Training Grounds et records séparés de la campagne.
- 275 tests automatisés et 183 parcours Chromium mobile.

## V309 · Twilight Forge en vedette et nouveaux badges

- Twilight Forge devient l'exercice mis en vedette sur l'accueil et l'arcade. Last Stand rejoint les exercices repliables sur l'accueil et demeure accessible directement dans l'arcade.
- Dawnwatch Defender et Solar Conqueror sont deux nouveaux badges locaux tirés des vrais records de campagne et kit fixe; les conditions des anciens badges restent identiques.
- Tests de raccourcis, records, deux états de badges, retour à la formation et interface tactile compacte. 275 tests automatisés et 184 parcours Chromium mobile.

## V310 · Jalon Android signé

- APK distinct V310 : 19 royaumes, 24 gardiens, 12 boss. Solar Colossus, Solar Court, Twilight Archer, priorité Dual status, Twilight Forge, nouveaux badges et raccourcis de navigation.
- Export exact V300 : 19 royaumes terminés, Dawnwatch Elite, Sora XP 10500/gear 4, Survie 162. Restauration et réexport identiques, anciennes campagnes préservées; aucun écrasement autorisé.
- Prévalidation tactile, conditions CSP strictes, identité distincte, signature et 29 ressources, Chromium sur contenu extrait et essai Android 14 actualisé (guide, Solar Court, Twilight Forge). 
- 276 tests automatisés et 185 parcours Chromium mobile.

## V311 · Illustration manga principale

- Nouvelle illustration originale de Dawnwatch Keep, Akira et Yuki sur la partie droite du panorama, avec espace sombre pour le titre à gauche. Créée avec le générateur d'images intégré, sans modèles de franchises ni texte incrusté. Source optimisée en WebP 1440×960, environ 240 Ko : `assets/web/art/ss-dawnwatch-keyart.webp`.
- Prompt : « Use case: stylized-concept. Asset type: premium mobile manga tower-defense game home-screen key art. Create entirely original, polished illustrated fantasy artwork for Shadow Siege, a four-hero tower defense game. At golden sunrise on a coastal fortress named Dawnwatch Keep, an adult orange-haired sword guardian in charcoal and bronze samurai-inspired armor and an adult silver-haired ice oracle in blue and ivory robes stand together on the right half, defending the golden seawall against abstract distant shadow creatures. Dynamic heroic poses, tasteful anime JRPG concept illustration, fine intentional linework, painterly cel shading, warm dawn rim light against cool deep violet shadows, iconic readable silhouettes. Composition: landscape banner roughly 3:2, heroes and battlement focal point in the right 55%; left 45% very quiet deep indigo shadowed sky/architecture, no faces or bright detail in that area because the app overlays its own white title. Keep faces in upper-right center, not at the edges, to survive mobile cropping. No words, logos, lettering, UI, borders, watermarks, recognizable franchise characters or gore. The result should feel like original premium anime game cover art, not a vector mockup. »
- L'accueil et l'arcade utilisent cette illustration, avec l'ancien SVG en secours. Visuels vérifiés à 320 et 390 px; test des octets WebP incorporés et contrôle des 30 ressources du prochain APK.
- 276 tests automatisés et 185 parcours Chromium mobile.

## V312 · Le jeu et l'application partagent la même direction artistique

- Le panorama manga de V311 s'affiche aussi dans le menu de campagne, avec un dégradé différent pour préserver le titre Eclipse, les médailles et le nombre de royaumes. Le Royaume Dawnwatch reste identifiable; le SVG original est conservé en secours.
- Vue inspectée à 390 px et testée à 320/390 px; aucune lecture-modification des sauvegardes, accès aux modes inchangé.
- 276 tests automatisés et 186 parcours Chromium mobile.

## V313 · Phase Stalker

- Nouveau monstre de Survie à partir de la vague 80 : 175 PV, vitesse 1,3, 46 or. À 55 % de vie il passe une seule fois en voile de phase pendant 1,4 seconde : les gardiens ne peuvent pas le sélectionner directement, mais les attaques du héros, les brûlures et dégâts de zone le touchent encore.
- Deux poses originales animées de six images, marque lisible, codex et reconnaissance. Tests du vrai changement de cible, dégâts de zone et héros, expiration et absence de répétition.
- 277 tests automatisés et 187 parcours Chromium mobile.

## V314 · Moon Beacon

- 25e gardien original : 150 or, 17 dégâts, portée 2,05, intervalle 1,2 s. Révèle passivement les Phase Stalkers à 1,8 tuile même lorsque son tir recharge; la brève marque de révélation est lisible et les ennemis hors portée conservent leur voile.
- Trois poses originales, nouveau rôle Support et recommandation de reconnaissance. Achat, reprise et véritable révélation sans dégâts implicites testés.
- 278 tests automatisés et 188 parcours Chromium mobile.

## V315 · Prévisualisation de révélation

- Moon Beacon affiche son véritable rayon passif (1,80 tuile), le nombre de nouvelles cases de route révélées et la couverture totale. Suggestions classées selon les zones supplémentaires plutôt que les doublons; cercle pointillé en planification et sur un Beacon sélectionné.
- Vérifié à 320 px sans dépense avant confirmation; les anciennes suggestions de Star Weaver et Gate Sentinel restent distinctes.
- 279 tests automatisés et 189 parcours Chromium mobile.

## V316 · Moonwatch

- 32e exercice : trois vagues, Yuki fixe et 1550 or. Révéler quatre Phase Stalkers distincts avec la véritable aura du Moon Beacon, puis gagner. Accessible immédiatement, sans récompenses permanentes.
- Référence réelle six Stalkers révélés, 15/15 vies, record fixe séparé, sauvegarde de campagne inchangée. Filtres d'entraînement testés.
- 280 tests automatisés et 190 parcours Chromium mobile.

## V317 · Lunar Gatekeeper

- 13e boss, Survie à partir de la vague 84 : 1320 PV, armure 18 %, vitesse 0,43. À 65 % et 30 % de vie, charge un voile lunaire de 3,2 secondes. Pour interrompre, le héros doit se trouver à 2,4 tuiles et un Moon Beacon actif à 1,8 tuile.
- Sinon, le boss évite la sélection directe des gardiens durant 2,2 secondes; héros, brûlure et zone le touchent encore. Trois poses animées de six images, statut et avertissement de phase lisibles, codex et reconnaissance.
- Tests de la vraie apparition, des deux conditions de position, voile, retour du ciblage et dommages héroïques. 281 tests automatisés et 191 parcours Chromium mobile.

## V318 · Lunarglass Observatory

- 20e royaume : 36 vagues, 1030 or, route unique de 24 tuiles, Moon Lantern et Aurora Wells. Phase Stalkers, Bastion Rams, Glass Menders; Solar Colossus en vague 18, Glass Harbinger en vague 27 et Lunar Gatekeeper en finale.
- Nouveau paysage original d'observatoire nocturne, sceau, matériau de route et sanctuaire distincts. Le menu indique le dernier royaume; l'illustration manga Dawnwatch reste visible.
- Défense de référence Story Yuki et Elite Ren sur 36 vagues, trois étoiles et sanctuaire intact. Déverrouillage depuis vrai export V300, reprise et filtres des nouveaux boss vérifiés.
- 283 tests automatisés et 192 parcours Chromium mobile.

## V319 · Lunarglass Court

- 12e défi de boss, 33e exercice : trois vagues sur Lunarglass Observatory. Ren fixe, Moon Beacon, Frost Mage et Spirit Archer prêts, 2320 or restant. Objectif : vaincre Lunar Gatekeeper et interrompre au moins un voile grâce aux deux positions.
- Nouveau défi en vedette sur l'accueil et l'arcade; Emberglass rejoint les neuf défis repliables sur l'accueil, tous accessibles sur l'arcade. Référence réelle 15/15, deux voiles interrompus, nouveau record distinct et campagne inchangée.
- 284 tests automatisés et 193 parcours Chromium mobile.

## V320 · Jalon Android signé

- APK distinct V320 : 20 royaumes, 25 gardiens, 13 boss, Lunarglass Observatory 36 vagues, Phase Stalker, Moon Beacon, Moonwatch, Lunar Gatekeeper et Lunarglass Court. Illustration manga originale sur accueil, arcade et menu.
- Export exact V310 : 19 royaumes terminés, Dawnwatch Nightmare, Sora XP11400/gear 4, Survie175. Restauration/reexport identiques, Lunarglass déverrouillé mais non terminé; aucun écrasement de campagne existante.
- Prévalidation tactile, contrôles CSP stricts, identité distincte et signature, 31 ressources, Chromium sur contenu extrait, essai Android 14 avec les nouveaux défis.
- 285 tests automatisés et 194 parcours Chromium mobile.

## V321 · Apprentissage jusqu'à la victoire

- Le guide facultatif First defense ne s'arrête plus après la première vague : conseils adaptés à l'état du sanctuaire, sélection explicite de Spirit Archer, amélioration d'une tour et déplacement du héros avant la finale.
- À la victoire de l'exercice, une carte explique comment passer à Sakura Gate sans lancer ni écraser une campagne automatiquement. L'assistance reste absente durant les vagues actives pour garder le terrain visible.
- Véritable exercice de trois vagues terminé sur écran tactile; aucune dépense de sélection, sauvegarde ou récompense permanente modifiée.
- 285 tests automatisés et 195 parcours Chromium mobile.

## V322 · Progression du profil par difficulté

- Le profil conserve la progression globale et ajoute trois barres compactes Story, Elite et Nightmare calculées à partir des vrais records de campagne. Un même royaume terminé sur plusieurs difficultés est compté dans chacune, sans gonfler le total global.
- Lecture seule; libellés accessibles, compte sur 20 royaumes et contrôle de reprise de formation inchangés. Tests de profil vierge, ancienne sauvegarde et navigation tactile.
- 285 tests automatisés et 195 parcours Chromium mobile.

## V323 · Transfert de campagne depuis le profil

- Nouveau bouton Campaign backup / transfer dans le profil de progression. Il ouvre directement le panneau de copie et de vérification du jeu et place le focus sur le contrôle, sans chercher dans le long menu.
- Export réel depuis ancienne sauvegarde; vérification d'une copie, refus d'écraser une campagne/bataille et aucune modification de la progression. Le transfert reste manuel et local.
- 285 tests automatisés et 196 parcours Chromium mobile.

## V324 · Hana, Lotus Conductor

- Cinquième héroïne originale : Hana, 27 dégâts de base, portée 2,6, intervalle 0,82 s. Lotus Pulse inflige 90 dégâts de zone et divise par deux le temps restant avant les attaques des gardiens dans le rayon 2,1, sans supprimer un verrouillage temporel ni consommer une compétence sur une zone vide.
- Quatre poses originales, portrait dans l'accueil, menu, profil et terrain; sélection et reprise réelle. Les anciennes copies de campagne qui ne contiennent pas encore Hana sont restaurées et réexportées à l'identique.
- 286 tests automatisés et 197 parcours Chromium mobile.

## V325 · Raccourcis Android pour les défis

- Sur V310 installé, plusieurs défis fonctionnaient mais le test ADB s'est arrêté en cherchant Jade Court dans le menu du jeu très long. L'outil de test passe désormais par la navigation Arcade et les raccourcis directs, sans modifier les mécanismes du jeu ni injecter du JavaScript.
- Deux contrôles unitaires de l'ordre des touches Android et parcours tactiles Chromium des entrées directes et du guide. Ce nouveau chemin reste à valider sur un émulateur réel.
- 287 tests automatisés et 197 parcours Chromium mobile.

## V326 · Lotus Relay

- 34e exercice, trois vagues, Hana fixe et 1600 or. Grouper les gardiens près d'un virage et lancer Lotus Pulse là où la zone touche des ennemis et accélère quatre gardiens distincts.
- Référence intégrale : quatre accélérations réelles et 15/15 vies, record fixe séparé; aucune modification de campagne ou récompense permanente.
- 288 tests automatisés et 198 parcours Chromium mobile.

## V327 · Visée de soutien Hana

- Pendant Lotus Pulse, les cellules valides indiquent le nombre d'ennemis et un marqueur « + » pour les gardiens dont le temps de recharge restant serait réduit. Les meilleures zones combinent les deux valeurs.
- Calcul en lecture seule avec rayon réel; aucune cellule sans ennemi n'est proposée. Annuler conserve le temps de recharge; seul un véritable lancer consomme la compétence. Les quatre anciens héros gardent leur visée habituelle.
- 289 tests automatisés et 200 parcours Chromium mobile.

## V328 · Lotus Relay en vedette

- Le dernier exercice Hana, Lotus Relay, apparaît sur l'accueil et l'arcade. Moonwatch et Twilight Forge restent accessibles directement dans l'arcade et dans le groupe de cinq exercices repliables de l'accueil.
- Les meilleurs records du vrai kit fixe sont affichés. Le contrôle Android sait ouvrir le groupe quel que soit le nombre de défis. Les raccourcis conduisent au vrai défi sans altérer une bataille sauvegardée.
- 289 tests automatisés et 201 parcours Chromium mobile.

## V329 · Dawn Purifier

- Nouveau monstre de Survie dès la vague 90 : 185 PV, vitesse 0,88, 54 or. Chaque 2,8 s élimine brûlure et ralentissement des alliés ordinaires dans un rayon de 1,5 tuile, sans retirer freeze, marques ou boucliers. Le gel ou le silence du Seal Monk suspend son impulsion.
- Six sprites originaux animés, marque tactique et conseils de reconnaissance. Tests de l'apparition réelle, des états préservés, des alliés éloignés et de l'interruption par le silence.
- 290 tests automatisés et 202 parcours Chromium mobile.

## V330 · Jalon Android signé

- APK distinct V330 : 20 royaumes, 25 gardiens, 13 boss et cinq héros. Hana, Lotus Pulse, Lotus Relay, visée de soutien, Dawn Purifier, tutoriel complet, progression par difficulté et transfert depuis le profil.
- Export exact V320 : 20 royaumes terminés, Lunarglass Elite, Sora XP12500, Survie188. Les anciennes copies n'ajoutent pas artificiellement Hana; ses nouveaux rang, équipement et compétences sont également exportés, restaurés et réexportés à l'identique. Aucune campagne existante écrasée.
- Prévalidation tactile, contrôles CSP stricts, navigation native via Arcade, identité et signature, 31 ressources, test Chromium sur APK extrait et Android 14 isolé (Lotus Relay).
- 291 tests automatisés et 204 parcours Chromium mobile.

## V331 · Recontrôle Android de l'APK V320 exact

- Nouveau workflow de contrôle supplémentaire : télécharge uniquement l'artefact V320 exact issu du run 51403506260, vérifie le SHA source et le digest/signature de l'APK, puis installe cette copie sur Android 14 isolé et joue les parcours natifs avec le script de navigation récent.
- Ne recompile, ne remplace ni ne publie aucune application. Les droits du workflow sont en lecture seule. Le contrôle unitaires vérifie le lien de l'artefact, SHA, identité et vérifications cryptographiques.
- 292 tests automatisés et 204 parcours Chromium mobile.

## V332 · Formation plus lisible

- Les cartes de formation déployée affichent la priorité de cible et le rôle, en plus du niveau et de la case. Les vingt royaumes et vingt-cinq gardiens restent inchangés; le joueur peut repérer rapidement une priorité Boss, Linked ou Dual status sans ouvrir chaque unité.
- Vérifié en sélection tactile, changement de priorité réel et reprise de la formation après rechargement. Rien n'est acheté ou déplacé en consultant la liste.
- 292 tests automatisés et 204 parcours Chromium mobile.

## V333 · Enregistrer un plan de formation

- Depuis la revue en campagne, enregistrer un plan local par royaume : types de gardiens, cases et priorités; le prix de base est recalculé. Les niveaux et ascensions ne sont pas copiés. Le plan ne modifie ni la campagne ni la bataille, ni l'or.
- Un remplacement de plan existant demande une confirmation explicite; annulation et données invalides sont gérées. Tests de cases uniques/valides, modes adaptés et conservation de la formation.
- 293 tests automatisés et 205 parcours Chromium mobile.

## V334 · Déployer un plan de formation

- Prévisualisation gratuite des gardiens niveau 1, positions, priorités et prix total. Un second geste confirme le déploiement indivisible, uniquement en campagne, avant la vague 1, sur un terrain vide du même royaume et avec les fonds nécessaires. La confirmation correspond exactement au plan affiché; si celui-ci change, il faut le revoir.
- Un terrain occupé, un plan invalide, un changement de royaume ou un montant insuffisant n'entraînent ni achat partiel ni écrasement. La formation légitime est retrouvée à la reprise de la bataille.
- 294 tests automatisés et 206 parcours Chromium mobile.

## V335 · Bibliothèque des formations

- Les cartes de royaume signalent un plan local existant et sa taille. Depuis la campagne, une bibliothèque repliable réunit les formations par royaume, permet de consulter gratuitement leurs gardiens, positions, priorités et prix de base.
- Suppression explicite d'un seul plan, après confirmation liée au contenu affiché, sans toucher aux sauvegardes de campagne ou de bataille. Annulation, rechargement et reprise de la formation intacte vérifiés à 320 px.
- 294 tests automatisés et 207 parcours Chromium mobile.

## V336 · Priorité tactique Support

- Nouveau choix de cible pour tous les gardiens : les ennemis ordinaires de soutien passent devant le premier ennemi en portée, qu'ils soignent, protègent, accélèrent, purifient ou perturbent. Sans soutien en portée, la priorité revient au premier ennemi. Aucun changement des anciennes formations.
- Le tir réel, l'aperçu de cible, la persistance et le contrôle tactile à 320 px concordent; le plan de formation conserve également cette priorité.
- 295 tests automatisés et 208 parcours Chromium mobile.

## V337 · Verdant Hunter

- 26e gardien : archer verdoyant original, 145 or, 24 dégâts, portée 2,45, intervalle 1,1 s. Attaque de base +80 % contre les véritables ennemis ordinaires de soutien. Priorité Support automatique au premier placement, modifiable ensuite; dégâts ordinaires contre les boss (armure normale).
- Trois poses animées inédites dans l'atlas, codex, rôle Dégâts, bouton de sélection rapide et conseil de vague contre Dawn Purifier. Tir réel, calcul exact, sauvegarde et portrait à 320 px vérifiés.
- 296 tests automatisés et 209 parcours Chromium mobile.

## V338 · Briar Herald

- Nouveau monstre de Survie dès la vague 100 : 205 PV, vitesse 0,84, 58 or. À sa défaite, attribue 40 points de bouclier à un maximum de trois alliés ordinaires proches sans capacité de bouclier, dans un rayon de 1,5 tuile. Ni boss, ni invocations, ni autres Heralds, ni blindage existant ne sont modifiés. Geler ou réduire au silence avant sa défaite annule le don.
- Six sprites originaux, conseils de reconnaissance et vrai compteur de sélection des soutiens. Apparition réelle, rendu Canvas et limites du don vérifiés; le Verdant Hunter et le Seal Monk offrent des réponses distinctes.
- 297 tests automatisés et 210 parcours Chromium mobile.

## V339 · Briar Grove

- 35e exercice, trois vagues, Yuki fixe et 1750 or. Jouable directement depuis l'accueil ou l'arcade : Verdant Hunter, Briar Herald, Dawn Purifier et Seal Monk, objectif de quatre dons de bouclier empêchés par gel ou silence réel.
- Référence intégrale : six dons interrompus, 15/15 vies, record local séparé. Le terrain et la progression de campagne sont inchangés. Les 35 exercices restent filtrables, les anciennes entrées demeurent accessibles.
- 298 tests automatisés et 211 parcours Chromium mobile.

## V340 · Jalon Android signé

- APK distinct V340 : vingt royaumes, vingt-six gardiens, treize boss, cinq héros et trente-cinq exercices. Formations locales enregistrables, consultables, déployables avec confirmation; priorité tactique Support, Verdant Hunter et Briar Herald; Briar Grove accessible directement à l'accueil et l'arcade.
- Export exact V330 : vingt royaumes terminés, Lunarglass Nightmare, Hana rang 6 XP2600 équipement 3 et compétences 2/1/2, Survie201. Import et export dans une installation vierge sans écraser la bataille ni les autres données. Les plans locaux restent séparés de la sauvegarde de campagne.
- Prévalidation tactile ciblée, identité, 31 ressources, signature, Chromium sur APK extrait et Android 14 isolé (Briar Grove).
- 299 tests automatisés et 212 parcours Chromium mobile.

## V341 · Entrée directe sur le terrain

- Corrige une gêne visible sur téléphone : après avoir choisi un royaume ou un exercice au bas d'un long écran, l'écran ne reste plus au niveau de la liste des gardiens. Il remonte au terrain et place le focus sur le statut de bataille, aussi à la reprise d'une sauvegarde.
- L'achat et les choix de gardiens conservent leur défilement; le changement de vue n'affecte pas la formation. Parcours réel à 390×844 depuis une liste défilée de plus de 1000 px.
- 299 tests automatisés et 213 parcours Chromium mobile.

## V342 · Accueil du jeu axé sur les actions

- Les raccourcis Campagne, entraînement, défi du jour, Survie et héros passent juste après l'illustration et les onglets. La reprise et la prochaine mission sont aussi placées devant les réglages audio, visuels et les sauvegardes, qui restent accessibles.
- Vérifié à 390×844 : les deux premiers raccourcis sont directement visibles, l'onglet Talents conserve les options, et reprendre la formation reste intact.
- 299 tests automatisés et 214 parcours Chromium mobile.

## V343 · Briar Queen

- 14e boss, Survie dès la vague 107 : 1450 PV de base, 18 % armure, 390 or. À 65 % et 30 % de vie, fait apparaître un Herald lié et prépare une couronne de 4,5 s. Geler ou réduire au silence cet Herald interrompt la couronne; le tuer sans contrôle ne suffit pas. En cas d'échec, bouclier de 18 % des PV maximum, sans empilement.
- Deux rangées animées originales (repos et incantation), véritable symbole sur le Herald lié, HUD et reconnaissance avec contre-mesures. Apparition en Survie, deux phases, bouclier plafonné et vraie compétence de Yuki validés.
- 300 tests automatisés et 215 parcours Chromium mobile.

## V344 · Briar Crown Garden

- 21e royaume : jardin royal de 38 vagues, itinéraire inédit de 25 cases, perchoirs, sigils du héros et régénération forestière sensible au feu. Solar Colossus vague 19, Lunar Gatekeeper vague 30, Briar Queen finale à la vague 38. Premiers Heralds et Purifiers dès la vague 6.
- Paysage original, sceau, route et sanctuaire distincts, codex et prévision réelle des boss. Le royaume s'ouvre après Lunarglass; anciennes sauvegardes continuent à s'importer sans ajouter de progression.
- Référence intégrale Story et Elite : 15/15 puis 12/12 vies, trois étoiles, combat réel avec construction, améliorations et capacités.
- 305 tests automatisés et 216 parcours Chromium mobile.

## V345 · Briar Crown Court

- 13e défi de boss et 36e exercice, trois vagues avec Yuki fixe sur Briar Crown Garden. Verdant Hunter, Seal Monk et Frost Mage préplacés (2445 or restant). Objectif : vaincre la Queen et interrompre au moins une couronne en contrôlant le Herald lié.
- Accessible dès une installation vierge depuis l'accueil, l'arcade et le menu. Trois défis récents visibles; les dix anciens, dont Prismforge, restent disponibles dans le groupe repliable.
- Référence réelle : deux couronnes interrompues et 15/15 vies; record de kit fixe distinct, aucune modification de campagne ni de récompense.
- 306 tests automatisés et 217 parcours Chromium mobile.

## V346 · Compte à rebours des boss

- Une petite minuterie affiche la durée restante réelle de toutes les incantations de boss à durée limitée, à côté de la phase, sans masquer les cases. Aucun changement de durée ni de difficulté.
- La minuterie s'arrête avec la pause et disparaît lorsque l'attaque est interrompue ou terminée; les anciens avertissements et symboles restent visibles. Briar Queen et Solar Colossus vérifiés à 320 px.
- 306 tests automatisés et 218 parcours Chromium mobile.

## V347 · Priorité Crown link

- Le Seal Monk et le Verdant Hunter peuvent cibler spécifiquement le Herald réellement lié à la couronne de Briar Queen, avant les autres soutiens et le premier ennemi. Le lien doit appartenir au boss en train d'incanter; un Herald ordinaire ne reçoit pas cette priorité spéciale.
- Le tir, l'aperçu et le texte de cible indiquent le vrai lien; une fois la couronne interrompue, le repli cible les autres soutiens. La priorité est conservée dans la formation et les plans locaux, et refusée sur les autres gardiens.
- 307 tests automatisés et 219 parcours Chromium mobile.

## V348 · Briar Warder

- 27e gardien, soutien à 150 or : 18 dégâts, portée 2,0, intervalle 1,4 s. Protège les autres gardiens dans un rayon de 1,8 tuile contre le malus d'intervalle de Dusk Binder. Ne se protège pas lui-même, aucun empilement et l'aura se coupe lorsque le Warder est verrouillé dans le temps. Il ne retire pas les verrous.
- Trois poses originales, codex, statut de protection lisible et vrai calcul d'intervalle. Placement tactile, aura inactive durant un verrou et sauvegarde vérifiés.
- 308 tests automatisés et 220 parcours Chromium mobile.

## V349 · Prévisualisation de la protection

- Le Briar Warder dispose d'un cercle de protection réel et de suggestions classées par gardiens nouvellement protégés, puis couverture. Les gardiens déjà couverts sont distingués visuellement, sans empilement. Un Warder verrouillé dans le temps affiche son aura inactive.
- Le plan montre la portée, gardiens protégés et déjà couverts, prix et liens; il ne dépense rien avant le bouton de déploiement explicite. Une vraie nouvelle protection est retrouvée après l'achat.
- 309 tests automatisés et 221 parcours Chromium mobile.

## V350 · Jalon Android signé

- APK distinct V350 : vingt et un royaumes, vingt-sept gardiens, quatorze boss, cinq héros et trente-six exercices. Briar Crown Garden, Briar Queen et Briar Court, Briar Warder, nouvelles priorités et prévisualisation, raccourcis du menu et arrivée directe sur le terrain, compteur des incantations.
- Export exact V340 : vingt royaumes terminés, Hana XP4000 équipement 4 compétences 3/2/1 et Survie225. Briar Crown Garden est déverrouillé mais non terminé; restauration et export conservent les données anciennes sans écrasement.
- Prévalidation tactile ciblée, identité distincte, 32 ressources, signature, Chromium sur contenu extrait et contrôle Android 14 (Briar Crown Court).
- 310 tests automatisés et 222 parcours Chromium mobile.

## V351 · Décor du jardin royal

- Le terrain de Briar Crown Garden devient un vrai jardin royal : haies taillées fleuries, bacs de pierre, arches de ronces et mosaïques de couronne. Palette d'émeraude et pierre chaude, paysage un peu plus visible, centre des cases préservé pour les sprites.
- Le chemin de 25 cases, les emplacements, l'or et la difficulté restent identiques. Le rendu Canvas des trois motifs est vérifié en situation réelle sur téléphone.
- 310 tests automatisés et 223 parcours Chromium mobile.

## V352 · Guide des gardiens directement depuis l’application

- Nouveau bouton tactile « Compare 27 guardians » sur l’accueil et dans l’arcade, juste sous l’accès Shadow Siege. La liste illustrée s’ouvre directement et le focus se place sur son titre.
- Consulter ou filtrer le guide ne lance aucune bataille ni ne modifie une formation existante ; retour et reprise de la sauvegarde testés à 320 px.
- 310 tests automatisés et 224 parcours Chromium mobile prévus.

## V353 · Reprise Android du guide et de Lotus Relay

- Le test sur APK installé revient par la vraie navigation de l’arcade et utilise le nouveau raccourci du guide lorsqu’il est disponible. Pour les anciens APK, il rouvre Shadow Siege en haut du menu et défile vers le bas jusqu'au guide.
- Nouvelle vérification Android 14 isolée, épinglée sur le SHA exact et l'APK signé V330 déjà livré. Le chemin vise notamment Lotus Relay que le précédent essai n'a pas atteint.
- Contrôles unitaires des deux chemins natifs et de l'artefact original, sans injection JavaScript ni écrasement de sauvegarde. Résultat Android à vérifier dans Actions.

## V354 · Compteur des essais et contrôle exact de V350

- La suite mobile signalait une attente obsolète de douze défis alors que le profil affichait correctement les treize défis après Briar Crown Court. Le contrôle compare maintenant le compteur à la liste réelle, en vérifiant l'identité de chaque défi et la progression après un enregistrement Briar.
- Une compilation de récupération épingle le commit V350 exact, atteste l'identité des ressources de jeu et ne transporte que ce test corrigé. Le téléchargement demeure V350, sans modifier le jeu ni les anciennes installations.
- Vérification mobile des anciens records et du nouveau record Briar ; suite intégrale et APK signé à confirmer dans Actions.

## V355 · Quatre badges de Lunarglass et Briar

- Le profil affiche maintenant 23 badges ; les nouveaux récompensent les vraies victoires en campagne à Lunarglass Observatory et Briar Crown Garden, ainsi que les deux défis fixes correspondants.
- Une victoire d’exercice ne débloque pas le badge de campagne, les anciennes difficultés et anciennes sauvegardes restent reconnues ; aucune récompense monétaire ni écriture de progression à la consultation.
- Tests tactiles à 320 px : verrouillage, déblocage distinct, compteur des défis et retour profil.

- Le guide direct possède son propre écran concis et un retour campagne. Le parcours tactile ne défile plus à travers le long hub ; la navigation principale reste réellement touchable, y compris après filtrage.

## V356 · Reprise de navigation native depuis une carte d’arcade

- Les sept courts initiaux ont bien fonctionné sur V330 installé. Le test suivant retrouvait l’arcade à la position du dernier défi, en dessous de l’accès Shadow Siege ; le script cherchait alors dans le mauvais sens.
- La recherche du guide commence maintenant vers le haut depuis la position restaurée, avec un repli borné dans l’autre sens. Contrôle unitaire des deux directions et du retour au hub d’un ancien APK.
- Nouvelle vérification Android 14 épinglée sur l’APK V340 signé déjà livré, notamment Briar Grove ; aucun changement du jeu ou des sauvegardes.

## V357 · Thorn Charger

- Nouveau monstre de Survie dès la vague 110 : 210 PV, vitesse 0,88, bouclier 60, 57 or. À la première rupture du bouclier, il sprinte 60 % plus vite durant deux secondes. Gel ou ralentissement annule le sprint ; bouclier réparé l'interrompt, sans deuxième déclenchement.
- Six nouvelles images animées originales, marque tactique, codex et reconnaissance : préparer un Frost Mage ou Yuki avant de briser la carapace. Aucun changement aux anciennes cartes de campagne.
- Vérifications du vrai spawn, de la vitesse, de la prévention du sprint, de l'annulation et de l'absence de répétition.

- Navigation tactile isolée en couche fixe du viewport : après retour du guide court vers le long menu, le focus revient en haut sans défilement forcé et la barre conserve sa zone de contact.

## V358 · Thorn Netter

- 28e gardien, contrôle ciblé : 155 or, 28 dégâts, portée 2,3, cadence 1,25 s. Inflige 50 % de dégâts supplémentaires aux sprints de monstres ordinaires et ralentit durant deux secondes. Empêche aussi le premier sprint du Thorn Charger lorsqu'il brise directement son bouclier.
- Trois poses originales, rôle Contrôle, aperçu du bonus réel, recommandation de reconnaissance et sauvegarde de formation. Les boss et les ennemis ordinaires sans sprint ne reçoivent pas de bonus.
- Le test historique des portraits vérifie désormais la longueur réelle du roster ; le test Hunter corrigé réussit aussi sur les ressources exactes V350.

- Le chemin tactile du guide touche les coordonnées réellement présentes dans le viewport (sans clic forcé ni défilement automatique du locator) et confirme que l’écran attendu s’ouvre.

## V359 · Thorn Run

- 37e exercice de Training Grounds, catégorie Tactics : Yuki en kit fixe, 1800 or, trois vagues avec Thorn Charger. Empêcher ou interrompre au moins quatre premiers sprints différents par ralentissement ou gel.
- Formation de référence entièrement jouable : six sprints empêchés ou stoppés et sanctuaire intact 15/15. Le bon record est distinct de la campagne et ne confère aucune récompense permanente.
- Contrôles de l'objectif réel, de l'accès tactile à 320 px et de la sauvegarde de campagne préservée.

## V360 · Jalon Android et transfert exact V350

- APK de test séparé, 21 royaumes, 28 gardiens, 14 boss, cinq héros et 37 exercices. Nouveau décor royal, guide direct, quatre badges, Thorn Charger, Thorn Netter et Thorn Run.
- Export réellement généré par l’interface V350 à partir d’une campagne de test synthétique : 21 royaumes terminés, Briar Garden Story et Elite, Hana XP 6200, équipement 4, compétences 4/2/2, Survie 245. Vérifier restauration, redémarrage et refus d'écrasement.
- Identité Android de test, contrôle de signature, 32 ressources embarquées et suite tactique sur les fichiers extraits ; résultat à confirmer dans Actions.

- Récupération du téléchargement V350 en parallèle : deux seuls tests corrigés (compteur des défis et dimension de l’atlas). 142 parcours restants, de Hunter jusqu’aux restaurations V340, réussis sur les ressources V350 exactes ; les parcours précédents réussissaient déjà en CI. Recompilation/signature et test empaqueté complets toujours requis.

## V361 · Recherche dans les gardiens

- Champ de recherche immédiate par nom ou capacité dans le guide illustré, compatible filtres de rôle et tri par prix, portée ou cadence. Le clavier conserve le focus pendant la saisie ; effacer revient au filtre sélectionné.
- Le nombre de correspondances et l’état vide sont lisibles à 320 px. Aucun achat, changement de sélection de défense ni écriture de sauvegarde.

## V362 · Recherche des monstres par tactique

- Recherche du codex des ennemis par nom, capacité ou contre (par exemple « freeze »). Les filtres monstres, boss et invocations se combinent avec le texte, le compteur et l’état vide.
- Consultation tactile à 320 px sans écriture : fermeture et reprise de la véritable formation sauvegardée vérifiées.

## V363 · Contres illustrés dans le codex

- Les monstres et boss avec des contres spécifiques proposent jusqu’à trois gardiens illustrés : nom, prix en or de base et raison tactique. Les suggestions utilisent exactement les recommandations de reconnaissance des vagues ; les ennemis sans contre spécifique ne reçoivent pas de liste artificielle.
- Exemples : Thorn Charger (Netter/Frost), Briar Queen (Seal Monk/Hunter/Prism), Glass Mender (Obsidian/Seal Monk/Prism). Consultation repliable à 320 px, aucun achat ni modification de sauvegarde.

## V364 · Abyssal Leviathan

- 15e boss original de Survie dès la vague 118 : 1580 PV, vitesse 0,43, armure 18 %. À 65 % et 30 % de vie, charge Tidal Grasp pendant quatre secondes ; maintenir le héros hors de son rayon de 2,6 tuiles durant 0,8 seconde consécutive interrompt l'attaque. En cas d'échec, déplacement du héros bloqué 3,5 secondes, attaques et compétences toujours disponibles.
- Douze images originales (normal/charge), rayon et avertissement visibles, compte à rebours et conseils du codex/reconnaissance. Privilégier des gardiens à longue portée pendant le repli du héros.
- Vrai spawn de Survie, évitement soutenu, échec et récupération du héros vérifiés.

## V365 · Abyssal Court, accès immédiat au nouveau boss

- 38e exercice, 14e défi de boss, trois vagues au Neon Harbor avec Sora en kit fixe. Spirit Archer, Frost Mage et Star Weaver sont déjà déployés ; 2725 or restant. Le défi est accessible directement sur l'accueil et dans l'arcade.
- Formation et déplacements de référence : victoire réelle 15/15 vies, deux Tidal Grasps évités, objectif accompli. Record séparé, aucune modification de campagne ou récompense permanente.

## V366 · Abyssal Harbor, 22e royaume

- 40 vagues, route originale de 31 tuiles, docks de résonance et sources de récupération. Ennemis Thorn Charger et Glass Mender, Solar Colossus vague 20, Briar Queen vague 32, Abyssal Leviathan vague 40.
- Paysage SVG original de port submergé, sceau, voie balisée, sanctuaire et décor aquatique de chaque tuile. Le royaume est débloqué après Briar Crown Garden.
- Campagnes complètes Story et Elite validées avec trois étoiles et sanctuaire final intact ; sauvegardes historiques, prévision des boss, rendu et reprise de formation testés.

## V367 · Aperçu de repli pendant Tidal Grasp

- En visant un déplacement pendant la charge du Léviathan, les 80 tuiles indiquent le rayon actuel : ✓ hors du périmètre, × dedans. Marques lisibles et libellés accessibles, recalculés quand le boss avance.
- Le repère est consultatif, pas un déplacement automatique. Il disparaît après annulation, déplacement ou fin de charge ; seul le déplacement choisi consomme le délai normal. Rester dehors 0,8 seconde demeure nécessaire.

## V368 · Royaume en vedette dans toute l’application

- Nouvelle vignette de l’illustration réelle du dernier royaume sur l’accueil et l’arcade, sous le bandeau manga : Abyssal Harbor, 40 vagues, 22 royaumes, 28 gardiens et 15 boss. Les compteurs proviennent directement du jeu, pas de texte figé.
- Les accès Jouer, Reprendre, guide et défi Abyssal restent disponibles ; mise en page tactile à 320 et 390 px, sans écriture de sauvegarde.

## V369 · Progression Abyssal et validation Android

- Deux badges locaux supplémentaires (25 au total) : Abyssal Defender pour la campagne Abyssal Harbor, Leviathan Conqueror pour le défi Abyssal Court en kit fixe. Déblocages indépendants réels, aucune pièce ni récompense supplémentaire.
- Parcours natif Android optionnel ajouté : ouvre directement le défi Abyssal depuis l'accueil, vérifie le kit et l'objectif puis retrouve la formation de campagne sauvegardée. La suite APK V370 l'exécutera.

## V370 · Jalon Android et transfert exact V360

- APK de test distinct, 22 royaumes, 28 gardiens, 15 boss, cinq héros, 38 exercices et 25 badges. Abyssal Harbor (40 vagues), Leviathan, défi Abyssal Court, repères de repli, guide de contres et recherche, royaume en vedette sur les deux écrans de l’application.
- Export réellement produit par l’interface V360 à partir d’une campagne de test : 21 royaumes terminés, Briar Nightmare, Hana XP 8000, équipement 4, compétences 4/3/2, Survie 260. Restauration, reprise et refus d'écrasement vérifiés ; Abyssal Harbor débloqué sans être marqué terminé.
- Signature, identité Android séparée et 33 ressources embarquées, suite mobile sur le jeu extrait de l'APK et vérification facultative du vrai APK en émulateur. Résultats à confirmer dans Actions.

## V371 · Reconnaissance directe du royaume en vedette

- Le bouton Scout route ouvre un écran compact de reconnaissance depuis l’accueil et l’arcade, même pour un royaume verrouillé : tracé, terrain, trois boss prévus, contres recommandés et liste des monstres.
- Navigation précédent/suivant et retour campagne explicite. Aucun lancement de bataille, déblocage ni écriture de progression ; sauvegarde existante retrouvée intacte.

## V372 · Undertow Eel

- Nouvelle créature de soutien : 185 PV, vitesse 1,04, Survie dès la vague 120 et escorte aux vagues 16, 26 et 36 d’Abyssal Harbor. À moins de 1,5 tuile, le cooldown de déplacement du héros récupère à 65 % ; jamais cumulatif. Geler, réduire au silence ou s’éloigner ; attaques et compétences inchangées.
- Six images animées originales, symbole, état du héros, reconnaissance et contre avec Seal Monk et Verdant Hunter. Tests de vrai spawn et récupération du déplacement uniquement.

## V373 · Tide Lantern

- 29e gardien, rôle Soutien : 145 or, 22 dégâts, portée 2,35, cadence 1,25 s. Dans un rayon de 1,8 tuile, protège le héros de l’aura Undertow ; jamais cumulatif, arrêté par Time Lock. Ne raccourcit pas les déplacements normaux ni l’effet Tidal Grasp.
- Trois poses originales, conseil de reconnaissance et état du héros explicite. Déploiement, formation restaurée, protection réelle puis perte de protection testés.

## V374 · Planifier la protection du Tide Lantern

- L’aperçu de placement affiche le rayon réel de protection 1,8 tuile, si le héros est couvert, déjà protégé ou hors de portée. Les recommandations privilégient une nouvelle protection avant la couverture de la route.
- Trait et cercle de protection actifs sur le terrain. Aperçu et annulation gratuits ; seul le déploiement explicite dépense l’or. Aucun cumul.

## V375 · Undertow Relay

- 39e exercice, catégorie Tactics, Sora en kit fixe et 1850 or. Trois vagues avec Undertow Eel ; récupérer au moins six secondes de délai de mouvement sous protection du Tide Lantern, en se déplaçant réellement près d’un Eel actif.
- La formation de référence gagne les trois vagues avec 15/15 vies et plus de dix secondes effectivement protégées. Aucun progrès ni récompense de campagne modifié ; record d’exercice distinct.

## V376 · Undertow Relay en vedette

- Accès direct au nouveau défi Undertow Relay dans l’accueil et l’arcade, avec record du kit fixe. Briar Grove reste dans l’archive repliable de six exercices sur l’accueil et visible dans l’arcade ; Lotus Relay reste en vedette.
- Les raccourcis ouvrent Sora et la vraie formation fixe sans remplacer une campagne. Parcours native Android optionnel ajouté pour V380.

## V377 · Maîtrise des exercices dans le profil

- Nouveau résumé Training mastery : 39 exercices, progression réelle par Basics, Tactics et Bosses, nombre de sanctuaires parfaits. Seuls les records Story en kit fixe sont comptés, sans mélanger campagne, kit personnalisé ou difficultés supérieures.
- Compteurs et barres accessibles reflètent les records effectivement enregistrés. Consultation sans écriture, prix ou récompense modifiés.

## V378 · Accès aux exercices depuis le profil

- Bouton Browse training dans le résumé de maîtrise : ouvre directement Training Grounds dans un écran compact, kit fixe et Story présélectionnés, catégories et autres difficultés disponibles.
- Sélection puis lancement explicite d’un exercice, retour campagne et reprise de l’ancienne formation testés. Aucun enregistrement de campagne n’est remplacé.

## V379 · Filtrer les exercices par résultats

- Nouveau filtre de progression combinable avec les catégories : tous, pas encore réussi, réussi et sanctuaire parfait. Le résultat correspond au kit et à la difficulté sélectionnés, pas à un record d'une autre configuration.
- Recherche d’un exercice restant plus rapide parmi 39, état vide explicite, sélection préservée lorsqu’elle est masquée. Aucun changement des records pendant la consultation.

## V380 · Jalon Android et transfert exact V370

- APK test distinct, 22 royaumes, 29 gardiens, 15 boss, cinq héros, 39 exercices et 25 badges. Undertow Eel, Tide Lantern, Undertow Relay, aperçu de protection, reconnaissance directe du royaume et amélioration du profil/exercices.
- Export synthétique réellement produit par l’interface V370 : 22 royaumes, Abyssal Story et Elite, Hana XP 10000, équipement 4, compétences 4/3/3 et Survie 275. Restauration, reprise et refus d'écrasement testés.
- Identité Android de test séparée, signature, 33 ressources et tests sur fichiers extraits ; contrôle Android additionnel du défi Undertow Relay. Résultat à confirmer dans Actions.

## V381 · Fiabilisation du test de budget et recompilation V380 exacte

- Le test de budget historique attendait 11 gardiens de soutien malgré l’ajout de Tide Lantern. Vérification corrigée à 12, avec présence explicite de Moon Beacon et Tide Lantern ; aucun changement du jeu.
- Récupération APK épinglée sur le commit V380 exact : seuls les fichiers de test corrigés sont autorisés, la compilation vérifie les ressources de jeu inchangées et atteste la source.

## V382 · Mira, Tide Dancer

- Sixième héroïne originale accessible dès le menu : 28 dégâts, portée 2,4, cadence 0,72 s ; Riptide Step (105 dégâts de zone, cooldown 22 s) rafraîchit le déplacement du héros uniquement lors d’un vrai toucher. Ne retire jamais un blocage Tidal Grasp.
- Quatre poses manga originales, portraits dans l’accueil, l’arcade et le profil, sélection/sauvegarde et équipement individuel. Les anciennes copies ne reçoivent pas artificiellement Mira.
- Tests du vrai cast, du miss gratuit, de la reprise de formation et de la protection du verrouillage de déplacement.


## V383 · Retour sur le déplacement et transfert de Mira

- Le bouton de déplacement affiche le temps restant réel, y compris le ralentissement Undertow ; le verrou Tidal Grasp est nommé séparément. Riptide Step indique explicitement quand le verrou empêche son effet de rafraîchissement.
- Test mobile à 320 px du bouton, du verrou et du retour à l’état prêt. Export et restauration de la progression de Mira et de Hana ensemble, conservation fidèle des héros antérieurs et reprise après rechargement.


## V384 · Riptide Run

- 40e exercice, kit fixe Mira, trois vagues mixtes et objectif de deux rafraîchissements de déplacement réels. Star Weaver accélère l’aptitude, mais un cast vide ou sous verrou Tidal Grasp ne compte jamais.
- Défi terminé à 15/15 avec quatre gardiens, bonus 2/2 démontré ; profil et filtres comptent 40 exercices, dont 22 tactiques. Les records restent séparés de la campagne.


## V385 · Mira en vedette

- Carte illustrée Mira sur accueil et arcade, lancement direct de Riptide Run en kit fixe Story, vrai record local affiché. Les raccourcis Undertow et Lotus et les archives restent disponibles.
- Contrôles tactiles à 320 et 390 px, aucun débordement horizontal, retour au combat de campagne conservé.


## V386 · Coral Siren

- 49e ennemi, six poses originales : la Sirène réduit de 25 % la portée d'attaque des gardiens à 1,6 case. Aucun cumul, aucune réduction des dégâts, cadence, héros ou auras de soutien ; gel ou silence interrompt le chant.
- Survie dès la 130e vague et Abyssal Harbor 18/28/38. Codex, reconnaissance, compteurs recommandés, cercle visible et portée réelle actualisée sur le gardien sélectionné.
- Test de ciblage réel, annulation du chant et parcours mobile. 


## V387 · Pearl Sentinel

- 30e gardien original, 150 or, dégâts 20, portée 2,2 et cadence 1,3 s. Protège les autres gardiens de la réduction de portée de Coral Siren dans un rayon de 1,8 case. Non cumulable, ne se protège pas lui-même et cesse pendant un verrou temporel.
- Trois poses originales, rôle soutien, codex et compteurs de la Sirène. Achat réel, protection visible et changement de portée contrôlé ; les anciens filtres comptent désormais 13 soutiens.


## V388 · Planificateur de Pearl Sentinel

- Prévisualisation des gardiens protégés du chant, rayon exact de 1,8 case, distinction entre nouvelles protections et couvertures répétées. Suggestions prioritaires sur les nouvelles protections, cercle et liens visibles.
- Aucun achat, sauvegarde ou déplacement avant confirmation explicite, tests du chevauchement et des suggestions.


## V389 · Coral Choir

- 41e exercice, 23e tactique, kit fixe Mira. Trois vagues de Sirènes et objectif de 6 secondes de protection de portée effectivement active via Pearl Sentinel. Chaque instant ne compte qu'une fois, aucun crédit pour une Sirène gelée/silencée.
- Victoire 15/15, 9,25 secondes protégées dans la formation testée ; record séparé, aucun changement de campagne ni récompense permanente.


## V390 · APK Mira et Coral Choir

- Milestone Android séparé : 22 royaumes, 30 gardiens, 15 boss, 49 ennemis, six héros, 41 exercices, 25 badges. Mira, deux exercices, Coral Siren et Pearl Sentinel, protection planifiable et retour de déplacement.
- Nouvelle copie synthétique réellement exportée dans l'interface V380 : 22 royaumes, Abyssal Nightmare, Hana XP 12500 équipement 4 compétences 4/4/3, Survie 300. Test de migration, reprise et refus d'écraser une bataille ; Mira n'est pas ajoutée artificiellement.
- Contrôle des chemins critiques, signature Android puis suite mobile complète sur les ressources extraites; contrôle Android additionnel du raccourci Riptide Run. Résultats à confirmer sur Actions.


## V391 · Comparaison des héros

- Comparer les six héros en kit de base ou avec leurs bonus réellement équipés. Affichage dégâts de base, compétence, récupération et portée, portrait et héros sélectionné.
- Panneau repliable, lisible à 320 px, mode conservé lors de la sélection ; aucune modification de sauvegarde ni achat.


## V392 · Comparaison depuis le profil

- Lien direct « Compare heroes » depuis les rangs du profil vers un panneau compact, équipé/base, sans passer par les options de campagne.
- Focus et retour explicites, reprise du combat sauvegardé et formation intacte.


## V393 · Reef King

- 16e boss, 50e ennemi, douze poses originales. En Survie dès la vague 139, le Roi déclenche Pearl Chorus à 65 % et 30 % de vie. Deux gardiens distincts protégés par Pearl Sentinel doivent toucher directement pendant les quatre secondes. Sinon, bouclier de 16 % des PV maximaux.
- Codex, reconnaissance et HUD affichent les vrais compteurs de charge et d'interruption, avec animation spécifique.


## V394 · Pearl Court

- 42e exercice, 15e défi de boss. Mira fixe, trois vagues, Pearl Sentinel et deux attaquants déjà placés ; accès depuis l’accueil et l’arcade.
- Victoire 15/15 avec deux choruses effectivement interrompus. Record local, aucun effet sur la campagne, reprise et autres défis préservés.


## V395 · Coral Sanctum

- 23e royaume, 42 vagues, route de 28 cases, plateformes brise-boucliers et puits de récupération. Décor original, sceau et éclats de corail sur le terrain. Solar Colossus 21, Leviathan 32, Reef King 42.
- Campagne Story et Elite entièrement gagnées à 15/15 et 12/12 avec formation réelle, Mira et Pearl Sentinel. Verrouillage de progression, ancien export, reprise et illustration du nouveau royaume vérifiés.
- Correction du hit testing de la navigation après retour du comparateur : suppression de la transformation forcée de la barre fixe et test tactile avec vérification réelle du point de contact. Profil : maximum actualisé à 23 royaumes.


## V396 · Indicateurs Pearl Chorus

- Pendant la charge, les attaquants directs protégés et réellement à portée portent ◉, ceux dont le toucher a été compté portent ✓. Le HUD indique le nombre d'attaquants encore disponibles; les gardiens verrouillés ou à écho différé n'apparaissent pas.
- Calcul non-mutant, indication accessible et suppression immédiate à l'interruption. Test tactile du compteur 0/2, 1/2 et de l'état nettoyé.


## V397 · Oathbreaker Knight

- 31e gardien, dégâts directs 31, 170 or, portée 2,4, cadence 1,15 s. Priorité Boss initiale et +60 % de dégâts uniquement pendant une vraie charge de boss, sans interruption automatique. Trois poses originales et indication du bonus sur le ciblage réel.


## V398 · Oath Watch

- 43e exercice (24 tactiques), Ren fixe, trois vagues contre Solar Colossus, Abyssal Leviathan et Reef King. Objectif : quatre vrais coups d'Oathbreaker Knight pendant une charge active.
- Formation testée gagnante à 15/15 et quatorze touches bonifiées, compteur réel, aucune récompense permanente ni changement de sauvegarde.


## V399 · Défi Oath Watch en vedette

- Accès direct à Oath Watch depuis l’accueil et l’arcade avec le kit fixe Ren et affichage du vrai record. Les trois cartes récentes restent visibles ; Lotus Relay rejoint les sept anciens défis repliables sur accueil, sans suppression.
- Navigation tactile 320/390 px, reprise du combat précédent et archives conservées. Contrôle Android du raccourci Lotus adapté au volet.


## V400 · APK Coral Sanctum et Oath Watch

- 23 royaumes, 31 gardiens, 16 boss, 50 ennemis, six héros, 43 exercices, 25 badges. Nouveau royaume complet, Reef King et son défi, Oathbreaker Knight, défi Oath Watch et comparateur des héros.
- Export synthétique réellement produit par V390 : 22 royaumes terminés, Mira XP 6200 équipement 3 compétences 3/2/2, survie 325. Coral Sanctum déverrouillé sans être marqué terminé; sauvegarde préservée.
- APK séparé signé, chemins source critiques, suite mobile intégrale sur les fichiers extraits et contrôle Android additionnel des nouveaux accès. Résultats à confirmer dans Actions.
- Le parcours Reef King place réellement les gardiens avant d'ouvrir la reconnaissance étendue, puis vérifie l'annonce et les deux touches distinctes, sans clic forcé.


## V401 · Arcade personnalisée

- Filtres réels joués/non joués et tri par nombre de parties avec compteurs réels sur cartes, combinables avec les catégories. L’état est conservé au retour du mini-jeu sans modifier les records ni les pièces. Shadow Siege reste en vedette.


## V402 · Aiko, Lantern Architect

- Septième héroïne originale, dégâts 25, portée 2,35, cadence 0,78 s. Beacon Weave (82 dégâts, 24 s) donne +20 % de portée d'attaque pendant quatre secondes aux gardiens de la zone si le cast touche un ennemi. Non cumulable, n'affecte pas les auras, ne retire pas les verrous ; aucune dépense en cas de cast vide.
- Quatre poses originales, comparateur/profil/accueil actualisés, indicateur du gardien sélectionné, sauvegarde ancienne sans héros artificiellement ajouté.


## V403 · Visée Beacon Weave

- Prévisualisation des ennemis et gardiens réellement affectés par la zone d’Aiko, nombres sur le terrain et libellés accessibles. Annulation sans dépense; les effets sont appliqués uniquement après le cast explicite.


## V404 · Beacon Network

- 44e exercice, 25e tactique, Aiko fixe. Objectif de quatre vrais coups directs à une distance supérieure à la portée sans Beacon Weave, mais dans la portée étendue, pas un simple décompte de buffs.
- Formation testée gagnante à 15/15 avec huit coups réellement hors portée ordinaire. Aucun changement de campagne ou de récompense.


## V405 · Aiko en vedette

- Carte illustrée Aiko et accès direct à Beacon Network sur l’accueil et l’arcade, record vrai. Undertow Relay rejoint les huit tactiques précédentes repliables sans être retiré.
- Contrôle des nouveaux accès et archives, reprises intactes à 320/390 px. Le test Android Undertow sait ouvrir le volet.


## V406 · Buffs et sauvegarde Aiko

- Les tours sous Beacon Weave sont marquées et la portée sélectionnée affiche son vrai délai restant. Marque retirée à l’expiration, lisible par lecteur d’écran.
- Export et restauration réelle d’Aiko, Mira et Hana ensemble sans modifier les données des héros précédents. Tests du passage prêt/boosté/expiré et de la reprise après rechargement.


## V407 · Opal Manta

- 51e ennemi, six poses originales, Survie dès la vague 142 et Coral Sanctum 16/26/36. Son premier toucher par compétence de héros subit −60 % de dégâts et consomme définitivement le voile. Les attaques normales et effets de statut restent intacts.
- Codex, reconnaissance et icône de voile active ; les chefs de guerre peuvent privilégier des attaques normales avant de dépenser une compétence.


## V408 · Moon Etcher

- 32e gardien, soutien 155 or, dégâts 19, portée 2,4, cadence 1,3 s. Marque pendant 3,5 s le survivant : prochaine compétence héroïque +25 % de dégâts, puis consommation. Les attaques normales ne consomment pas la marque et elle ne se cumule pas. Retire aussi Opal Ward par une vraie attaque.
- Trois poses originales, indicateurs de statuts, recommandation de contre et filtres mis à jour.


## V409 · Opal Etching

- 45e exercice (26 tactiques), kit fixe Aiko et Moon Etcher. Retirer deux voiles Opal avec de vrais tirs puis toucher quatre ennemis marqués par des compétences.
- Formation testée à 15/15, six voiles retirés et quatre touches bonifiées, sans récompense ni écrasement de campagne.


## V410 · APK Aiko et Opal Manta

- 23 royaumes, 32 gardiens, 16 boss, 51 ennemis, sept héros, 45 exercices, 25 badges. Aiko et sa visée de portée, Beacon Network, Opal Manta et Moon Etcher, Opal Etching, filtres Arcade.
- Copie synthétique réellement exportée dans l'interface V400 : 23 royaumes, Coral Sanctum Story et Elite, Mira XP 9200 équipement 4 compétences 4/3/2, survie 350. Aiko non ajoutée artificiellement et restauration sans écraser bataille.
- Compilation d'un APK de test distinct, signature, chemins critiques source, suite complète sur ressources emballées, test Android additionnel Beacon Network. Résultats à confirmer.


## V411 · Recherche des royaumes

- Recherche instantanée par nom, terrain, chapitre ou boss des 23 royaumes, combinable aux filtres difficulté/état et boss. Focus conservé, résultats et absence de correspondances explicites, aucune écriture de progression.


## V412 · Accès rapide aux campagnes

- Accès direct depuis Shadow Siege en vedette à la liste des 23 royaumes, filtres et difficulté, sélection compacte des sept héros. Le joueur n’a pas à traverser tout le hub.
- Lancement explicite et écran de confirmation si un combat existe ; conservation et reprise vérifiées.


## V413 · Opal Sphinx

- 17e boss, 52e ennemi, douze poses originales. En Survie dès la vague 151, à 55 % de vie charge de cinq secondes : interrompre avec une compétence héroïque sur la marque Moon Etcher. En cas d’échec, deux Opal Mantas apparaissent.
- Règle sans raccourci artificiel, HUD lisible avec marque active et véritable interruption. Codex et reconnaissance actualisés.


## V414 · Opal Court

- 46e exercice, 16e défi de boss, kit fixe Aiko et trois gardiens déjà placés. Accès direct depuis accueil/arcade. Garder la compétence d’Aiko prête et frapper le Sphinx marqué par Moon Etcher pendant Opal Riddle.
- Trois vraies vagues gagnées à 15/15 et riddle interrompu, record isolé et campagne inchangée.


## V415 · Revalidation native V400

- L’émulateur V400 a lancé le vrai APK et passé les premiers défis, mais le scénario de test attendait encore un maximum de 22 royaumes. L’écran montrait effectivement « Campaign 23 realms ». Le pilote accepte désormais les nombres valides, sans supprimer le contrôle tactile.
- Revalidation épinglée sur l’APK V400 déjà livré, SHA de source, ID d’artefact et digest exacts vérifiés puis signature ; aucun nouvel APK ni changement de jeu. Résultat Android à suivre.


## V416 · Lecture tactique Opal Riddle

- Le HUD du Sphinx montre l’état réel de la marque et son délai, ainsi que le délai avant la disponibilité de la compétence du héros. Le joueur sait s’il peut déclencher son interruption avant la fin de la charge.
- Vérification tactile de la marque, récupération de la compétence et cast réussi.


## V417 · Opal Cathedral

- 24e royaume, 44 vagues, 30 cases de route, lanternes et sigils de héros. Décor et sceau propres au royaume ; Lunar Gatekeeper vague 22, Reef King 34 et Opal Sphinx 44.
- Campagnes Story et Elite intégrales simulées avec formation réelle : 44 vagues, sanctuaire intact et trois étoiles. 244 tests Node, 74 historiques, contrôles statiques et 280 parcours mobiles locaux (un scénario Hana tactile instable en parallèle, repassé isolément sans changement).


## V418 · Quatre succès Coral et Opal

- Coral Defender et Opal Defender reflètent les victoires de campagne ; Reef Conqueror et Riddle Breaker reflètent uniquement les records du kit fixe Story des deux défis. 29 succès locaux, sans récompenses monétaires ni écritures de sauvegarde.


## V419 · Entraînement Opal en vedette

- Accès direct depuis accueil et Arcade à Opal Etching, kit fixe Aiko, Moon Etcher et vrai record de sanctuaire. Les raccourcis précédents restent disponibles et la campagne en cours reste intacte.


## V420 · Migration V410 et APK test

- Export réellement produit par l’interface V410 à partir d’une campagne synthétique de 23 royaumes, Aiko XP 11200, équipement 4, compétences 4/4/2, amulette protégée et Survie 375. Restauration dans une installation propre et refus d’écraser une sauvegarde existante.
- APK distinct V420, 35 ressources obligatoires, tests tactiles sur paquet, test Android natif facultatif Opal Court et Opal Etching. Revalidation native épinglée sur SHA/artefact/digest de V410 avec le pilote corrigé.
- Validation locale : 244 tests Node, 74 historiques, 57 contrôles Python, 282 parcours Chromium complets réussis sans échec ; migration V410 réelle par export/restauration synthétique et refus d’écrasement confirmés.


## V421 · Reconnaissance des difficultés

- Le raccourci Scout route permet de comparer Story, Elite et Nightmare sur chaque royaume : or réel de départ, sanctuaire, multiplicateurs de santé/vitesse des ennemis. Focus des boutons conservé, aucune sauvegarde ni bataille modifiée.


## V422 · Escouades Opal et Null Scribe

- Trois vagues de la cathédrale mêlent Null Scribes et Opal Mantas. Le Scribe dissipe aussi les marques Moon Etcher de ses alliés ordinaires, sans rendre une protection Opal consommée. Les boss restent marqués, le gel et le silence bloquent la dissipation ; priorité Scribes proposée dans le royaume.


## V423 · Lantern Devourer

- 53e ennemi, six poses vectorielles originales, vagues 18/26/40 Opal Cathedral et Survie dès 156. Toutes les trois secondes, dissipe seulement le bonus Beacon Weave actif sur les tours à 1,7 case ; portée de base et auras intactes. Gel, Seal Monk et Verdant Hunter offrent des contres, indication visuelle et reconnaissance.


## V424 · Opal Spear

- 33e gardien, 165 or, dégâts directs 31, portée 2,45 et intervalle 1,05 s. Inflige +50 % aux ennemis marqués par Moon Etcher sans consommer/réinitialiser le délai ; la compétence héroïque peut toujours utiliser la marque. Trois poses vectorielles originales, rôle dégâts et sauvegarde de formation.


## V425 · Priorité Etched

- Opal Spear vise par défaut les ennemis réellement marqués par Moon Etcher, puis le plus proche du sanctuaire. Priorité exclusive à ce gardien, modifiable, persistée dans la formation et checkpoint ; aperçu du bonus +50 % en direct.


## V426 · Opal Vanguard

- 47e exercice à kit fixe Aiko, trois vagues associant Mantas, Devourers et Scribes. Objectif : six ennemis distincts réellement touchés avec le bonus Opal Spear, sans double comptage. Entraînement indépendant des progrès de campagne.


## V427 · Opal Vanguard en vedette

- Accueil compact : accès direct au nouveau défi, record réel et rappel de la synergie Spear/Etcher. Oath Watch rangé dans les neuf entraînements précédents, toujours directement accessible dans Arcade. Conserve les autres raccourcis et les batailles sauvegardées.


## V428 · Planifier la synergie Opal

- Les aperçus de placement Etcher et Spear montrent les véritables cases de route communes avec les gardiens partenaires, les trient et les surlignent. Couverture potentielle (une marque n’est pas garantie), calcul en lecture seule et achat explicite seulement.


## V429 · Prochaine mission depuis le profil

- La progression de l’application expose la vraie prochaine mission Story, avec chapitre, vagues et compteur. Reprendre reste prioritaire pour une bataille sauvegardée ; remplacement uniquement après confirmation explicite.


## V430 · Migration V420 et compilation

- Export réellement produit par l’interface V420 à partir d’une campagne synthétique de 24 royaumes incluant Opal Cathedral Story et Elite ; Aiko XP 13500, équipement 4, compétences 4/4/3, amulette protégée et Survie 400. Restauration sans écrasement.
- APK V430 distinct ; contrôle natif Opal Vanguard. Cache Gradle limité aux dépendances publiques et distributions, jamais aux APK/identités, pour réduire les téléchargements après les refus temporaires HTTP 429.
- Validation locale : 250 tests Node, 74 historiques, 59 contrôles Python et 290 parcours Chromium complets réussis sans échec ; export/restauration V420 et refus d’écrasement vérifiés.


## V431 · Recherche des entraînements

- Recherche instantanée parmi les 47 exercices par nom, héros et objectif, combinable aux catégories, kit et filtres de records. Sélection conservée même sans résultats, boutons accessibles et campagne intacte.


## V432 · Recherche des gardiens en bataille

- Le panneau de déploiement permet de rechercher les 33 tours par nom/aptitude avec rôle, budget, favoris et tri. La sélection active reste explicite même si masquée ; rechercher ne dépense ni or ni sauvegarde.


## V433 · Prism Oracle

- 18e boss, 54e ennemi, douze poses originales, Survie dès 163. À 65 % puis 30 % de vie, Threefold Rite charge 3,6 s : dégâts réels provenant d’un gardien de chacun des trois rôles requis ; même rôle ne compte qu’une fois, compétences héroïques exclues. Échec : bouclier 280 non cumulatif. HUD, compteur et conseils de reconnaissance.


## V434 · Oracle Court

- 48e exercice, 17e défi de boss, Ren fixe et trois tours de rôles distincts déjà placées en priorité Boss. Trois vagues, objectif deux rites vraiment interrompus, record indépendant, raccourcis Accueil et Arcade.


## V435 · Threefold Citadel

- 25e royaume, 46 vagues, 33 cases de route, relais de gardiens et puits de récupération héroïque. Sceau et illustration originale de citadelle prismatique ; Solar Colossus 23, Opal Sphinx 36, Prism Oracle 46. Story et Elite intégrales gagnées avec sanctuaire intact et trois étoiles. 254 tests Node, 77 historiques, 59 contrôles Python et 295 parcours mobiles (assertion V350 sur Survie 245 corrigée puis repassée, sans changement de jeu). Le scénario du profil utilise les coordonnées tactiles vérifiées plutôt que le défilement automatique du bouton fixe.


## V436 · Rôles tactiques des gardiens

- Le rôle dégâts/contrôle/support apparaît sur le gardien sélectionné et la tour déployée. L’aperçu de cible Prism Oracle en charge indique si ce rôle est encore nécessaire, a déjà frappé ou si la tour est verrouillée. Basé sur le vrai état de la bataille.


## V437 · Revalidation exacte V430

- V430 a compilé et signé avec 35 ressources, mais Chromium hébergé a bloqué le scénario de profil sur le défilement automatique du bouton fixe. Recompilation de la source V430 épinglée sans changement des assets ni du jeu : seul le scénario de test est remplacé par le véritable point de contact vérifié par elementFromPoint et tap tactile. Tous les tests du paquet seront relancés ; pas de livraison avant validation.

## V438 · Présentation combat-first

- Le champ de bataille, les touches et le HUD ont la priorité : suppression de l'en-tête d'application redondant pendant le combat, HUD réuni, terrain presque bord à bord et barre de navigation plus compacte. Les fonctions et les sauvegardes restent identiques.
- La largeur du document et de la barre fixe est contenue dans le viewport pour empêcher les débordements lors des retours depuis le profil. Vérification tactile réelle à 320 et 390 px.

V1190: V1185 passed the installed camera, spectator, pacing and 15 other jobs, but four online solo tests missed real profile registration after the connected lobby moved the practice buttons under the account form. The login form now remains fixed until authentication; all ten exact installed network scenarios enter the name before connecting, then wait for the actual settled, enabled Connect and Register coordinates and real profile. The 2v2 Clockwork installed scenario also sends an actual Gate B callout and requires an independent authenticated ally to receive and reply Need Aid, with rival receipt forbidden; the existing 4v4 camera check now requires real initial minimap shrine state and Dragon Slash readiness. This build remains gated on the complete native and Android suite.

V1191: actual allied Gate A/B quick callouts now point directly to the correct entry on the live battlefield and zoom minimap, using one shared server-snapshot selector with the banner (no rival data, no new action). A cool cyan locator distinguishes teammate intent from real hostile spawn effects, expires or clears when a newer non-gate signal arrives, and never modifies gold, camera or combat. Four focused native scenarios passed: independent Clockwork network UI with exact gate/minimap target and clear on Need Aid, real 2v2/4v4 signal privacy and expiry, genuine zoom gestures and local live minimap. Installed visual proof is future work.

V1192: the existing live team scoreboard now explains exact callout availability in its existing compact header. The real server tick countdown (1–4 seconds), pending action, reconnect and unavailable states replace silent disabled buttons; green READY reappears only when an actual new send is possible. Offline practice remains unchanged. Four focused exact native checks passed: actual mixed 2v2 Clockwork round with visible countdown and automatic re-enable, genuine network 2v2/4v4 team battles, offline practice and independent 1v1 victory/ladder. No new menu or resources.

V1193: authenticated online 2v2/4v4 ally observation transport. Only a player whose own independent defense really ended can explicitly request a still-active connected ally. Same-team and integer seat checks, 10-server-tick switch spacing, stop at will, clear on disconnect or ally completion; no opponent positions, action sequence, aid controls or account data in the rendering-only projection. Reuses existing snapshot batch, bounded to 90 KB, no extra board generation. Real four/eight-client Clockwork tests showed actual elimination, live ally projectiles, start/stop, denied active/rival/fractional/spoofed actions, disconnect/reconnect revocation and real separated persisted outcomes; 25 observed packets totaling 85,369 bytes in that exact combined run. Three additional regressions (ordinary 2v2/4v4 network, private squads, 32 invite-gated peer lab) passed; the lab measured 10/2,509 slow ticks and max 3,952-byte ordinary snapshots. Client UI is not yet connected; no public server deployment or performance certification.

V1194: client-side allied observation state is separate from your own authenticated board and sequence. Only server-advertised active allied seats, acknowledged explicit requests, same exact match/tick/ruleset/team and allowlisted render fields are accepted; stale/rival/action-sequence projections are rejected. Switching/return/disconnect clears watched state; actual ally audio uses a separate event cursor, discards previous history and never duplicates repeated frames. Own ended-board gameplay actions are blocked locally as well as by server. Real 4/8-client Clockwork exercise validated observation, actual audio/dedup, denied forged projection/commands, disconnect/reconnect, rate-limited switches and persisted results (31 observed packets/105,429 bytes in that run). Ordinary team network, private squads, and solo native UI/ladder passed too. Client UI button integration follows.

V1195: online ranked teammate observation accessible from the existing AID action slot after the player’s independent defense actually ends. WATCH ALLY, NEXT ALLY, OWN FIELD and clear waiting/read-only labels; the live ally arena, resource HUD, forecast, animations, projectiles and event audio are genuine authenticated snapshots. All guardian, placement, move, spell, upgrade and sell controls remain blocked; zoom/minimap works read-only, Back restores full map then returns to own field before leave. Older servers and offline bot practice retain their existing behavior. Four exact native checks passed: actual 2v2/4v4 independent network UI with legal allied formation, actual eliminated player, projectile/sound delivery, second ally switching and safe Back, actual persisted matches and unchanged campaign; existing offline spectator, ordinary ranked team UI and solo 1v1 also passed. Installed Android validation remains next.

V1196: compact cool-cyan ALLY N • READ ONLY badge directly on the actual watched arena, distinct from the live tactical banner and minimap. The badge never takes touch, fits inside the camera, follows confirmed ally switching and hides on return. Debug evidence is now reported only after the actual native badge is visible in bounds, own field restored, and an actual watched projectile drawn by the renderer; audio marker comes from actual normal sound dispatch. Exact four focused native regressions passed after final changes (authenticated 2/4-player spectator UI, ordinary zoom, offline spectator and real 1v1). No new action or menu; installed testing follows.

V1197 Android milestone: distinct signed-test package, all 22 previous jobs retained, plus a dedicated 23rd installed ranked 2v2/4v4 observer contract against 3/7 independent local WebSocket clients. Uses real own elimination, an enabled watch control, actual drawn ally projectile and normal sound, visible read-only badge, real zoom/minimap and Back, next ally and unchanged own gold/empty field, then actual separately persisted team result. The independent fixture uses ordinary legal actions and the real build timer, never changes a board or score directly; it waits for actual human elimination before the next allied ready. All 20 versioned scripts and 11 dynamic wrapper identities are mandatory, with five preflight regressions. Full source and all Android jobs required before delivery.

V1198: actual shrine approach threat is now visible on the whole competitive field, not just the zoom minimap. Genuine enemies in the final two steps of their real route produce a warm outer alert and small count at the actual shrine, without altering health segments or predicting damage; shared route endpoints deduplicate, no warning when the shrine is already lost. Balanced uses a static high-contrast cue; Cinematic pulses from authoritative ticks. The minimap and shrine rows share the same validated route predicate. Four final exact native checks passed, including real moving threats and ally field switch, full-to-zero real shrine damage, actual online 2v2/4v4 observation and 1v1 network victory. Installed visual proof follows in a later milestone.

V1199: the new shrine danger projection is computed exactly once per accepted authoritative arena snapshot, then shared by the full-field and minimap draws. The cache has independent copied readouts and is cleared when observing a different board; finite integer lanes/IDs are checked rather than rounding invalid data. A genuine moving-enemy frame read 2,000 times measured 10,892 µs for repeated direct scans versus 758 µs cached in this exact local microbenchmark; this is not an Android FPS result. Four final exact source checks passed (live minimap and real shrine count, exact health-to-zero, actual 2v2/4v4 online ally observation, and real 1v1 victory). No gameplay or authority change.

V1200 Android milestone: distinct signed-test package and all 23 previous Android jobs. V1197 had a genuine recorded Pixel Launcher (Android OS) ANR covering the functioning game home during one tactical emulator job, so that exact job is retried rather than treating it as a game failure. Future network scenario login performs a single precise recovery only on the verified disposable emulator and only for the actual Android Pixel Launcher ANR title, with fresh UI bounds; never dismisses Shadow Siege ANRs or bypasses the real native menu/profile evidence. Eight helper regressions and the five identity checks are mandatory. The installed zoom scenario now requires the actual whole-field positive shrine approach marker after the real projectile and captures the genuine warning. All 20 versioned scripts/11 dynamic wrappers retained. Source and Android gates required before delivery.

V1201: five original scalable guardian-tier seals replace ambiguous tiny dots in both the native campaign field and ranked arena. The bronze I, silver II, cyan III, violet IV and gold/crown V vector badges are tied exclusively to the actual purchased level, remain stable across attack poses and cosmetic skins, and use a single atlas region draw per guardian (no added input). Atlas visually inspected. Four exact native checks passed: actually spending ordinary 720G to progress a Blade Guardian through all five real legal levels in native practice and the authoritative ranked board, exact atlas crops, existing campaign base-batch sale/resize, real ranked 1v1 and 2v2/4v4 observation. No stats, progression or purchase-system change. Android proof follows.

V1202: the existing Upgrade action in both native campaign and ranked now previews the actual next tier seal (level V shows its MAX seal), alongside the unchanged real cost. Compact campaign price text fits the same existing control; no extra menu. Selected invalid/empty/ended fields show no icon. A shared lazy icon cache reuses exactly five atlas objects instead of allocating per snapshot or refreshing themes. Four exact tests passed: ordinary 720G actual native and ranked I–V, real campaign range/price/upgrade/no double-spend, actual ranked solo action cost/tooltip and icon stability over repeated frames, and real online team observation controls. No pay-to-win or stat changes; installed visual proof remains subsequent.

V1203: original Prism Scribe art remaster, keeping her silver/ivory hood, emerald crystal, grimoire and face identity. New genuinely transparent 1254×1254 source contains four distinct drawn idle, charge, beam contact and recovery poses; byte-exact source PNG preserved with crop/anchor metadata, enlarged 4096×4096 transparent master sheet (not native 4K), and four optimized aligned 768×768 runtime sprites. The old 384 sprites remain intact. The native campaign portrait/field and ranked/observed field now consume the new actual pose frames and exact imported roster alpha crop; a slight visual extent correction preserves body height with safe transparent casting margins. The actual shield-piercing timing, cooldown, damage, selection and range remain unchanged. Six final exact native checks passed: real painted contact, four distinct transparent frames and true cast, exact roster alpha crop, actor readability, real 1v1 and real 2v2/4v4 observation. Android main smoke now expects real 768px Prism art; installed proof is planned for a later exact release. Original source, mobile files and 4K derivative are independently retained.

V1204 exact Android visual milestone: all 23 previous native jobs retained, 20 versioned scripts/11 wrappers. Campaign upgrade button now retains its 30px expandable next-level seal instead of the old generic-icon initializer overriding that configuration. The campaign installed Prism scenario requires the actual tier-I seal and four actual 768px pose draws; tactical installed duel requires the real ranked HD Prism impact frame and tier-II draw; Clockwork requires actual tier-I/II seals and actual next-tier II/III icon changes at the independently authorized 121G/158G Frost upgrade prices. New art and upgrade seals are not gameplay modifiers. Five exact focused native tests pass, 590 exact source tests and all Android gates required before delivery.

V1204 validation refinement before publication: the older battle-action-art assertion expected the generic upgrade icon even when the upgrade control was hidden. The check now validates the intended actual next-tier seal only on a real selected guardian, while retaining all eight distinct action-art assets and the other original button/pause/no-combat checks. No game source change.

V1205: the Archivist boss now exposes its genuine study ritual on the actual battlefield: countdown arc from real 3.2s charge, two pale-violet gems filled only by normal hero hits, distinct broken-seal vs successful-seal recovery effects from the actual 1.2s state and hit count. Balanced retains the legible core; Cinematic adds a restrained outer arc. A pure presentation selector reports actual charge/recovery pose phases, without creating new timers or modifying damage/cooldown/hero seal rules. Four exact native checks passed: two real normal hits versus tower/skill rejection and 4s seal expiry, genuine two-seal 15/15 Archive trial, earned-gold 26-wave Siege win, original boss spawn/art. New illustrated phase poses follow.

V1206: the Archivist becomes an original illustrated animated boss rather than a static 448px portrait. Four genuinely distinct transparent 896px frames share the fixed floating anchor: idle, initial charge, intense actual study seal, and real recovery. The pure V1205 selector drives the actual rendered pose; the normal-wave prewarm progressively loads only the relevant family and Codex offers the same explicit charge preview. Original transparent 1254px PNG preserved byte for byte plus 4096px enlarged transparent master (not native 4K) and optimized runtime textures. Old static art retained. Five exact focused native tests passed: actual 4 distinct textures and study threshold pose transitions/skill seal, true normal-hit interruptions, 15/15 independent Archive mastery, 26-wave earned-gold Archive Siege victory, and actual incremental prewarm. Main installed scenario updated to require real 896px boss art; future installed phase proof is next.

V1207: new independent Forbidden Archive advanced training trial (20th entry, existing 18-day daily rotation preserved). Ren and two fixed beginner guardians face two real waves from different entrances of a distinct two-gate map with five blocked cells. The Archivist enters gate A; the Chronarch enters gate B. Two normal-hit seal breaks and two three-distinct-guardian lock breaks must all genuinely happen to earn mastery; 12 shrine lives and a limited 1,900G starting kit. True lane counts and both objective counters share the existing compact HUD. The existing Archive, Chronarch, campaign and daily records are unchanged; the new local journal uses the same backup interface, accepts old packs without the new optional record, and refuses double recording. The exact legal 12-guardian deployment with 215G unspent achieved 12/12, two real archive seals and two time locks at the actual 1/30-second tick without changing any game values. Art variant follows.

V1208: original premium Forbidden Archive dedicated arena illustration: a secret violet-and-brass astronomical vault, illuminated hourglass and chained ancient books, distinct border architecture and clean tactical slate floor. Actual two routes and five blocked pads still use the authoritative V1207 layout; campaign Celestial Archive and old Archive Trial retain their original art. Byte-exact original 1402×1122 PNG, 1920×1536 mobile backdrop (Godot high-quality lossy import 0.99), 480×384 card thumbnail and enlarged 4096×3277 master are separately preserved with exact hashes, not claimed as native 4K. Eight exact focused native tests passed including genuine two-boss 12/12 win, map identity/dimensions, intact legacy trial/campaign art, both legacy original boss arenas and filtered training. Android visual proof follows.

V1209: new original Forbidden Archive landmarks, painted brass-and-obsidian purple vortex gates and faceted violet hourglass shrine. Actual two gates and actual shrine use two independent transparent 768×768 mobile textures with common grounded anchor; violet/amber route tints make the two routes more distinctive while real spawn pulses and live shrine HP remain authoritative. Byte-exact 1774×887 transparent source and enlarged 4096×2048 artist master preserved, visually inspected, no native-4K claim. Nine exact focused native checks passed including full two-boss mastery, old archive and boss arenas, two actual static gate entries, separate true shrine cache and real spawn pulse/texture, two-gate forecast. No gameplay change.

V1210 Android milestone: preserve all 23 previous native jobs and add focused installed Forbidden Archive visual/mastery proof (24 total). The exact ordinary 12-pad Spirit/Frost formation requires no priority or hero movement shortcuts, leaves 190G, and achieved 12/12 on both actual source attempts at the fixed 1/30 tick: legal far-gate movement allows a real Archivist seal and all four actual pose phases; no movement gives two true seals and two true Chronarch time-lock interruptions. First installed attempt must visibly reach the new trial by touch scroll, deploy every guardian legally, observe original 1920×1536 arena, original 768px landmarks, actual two gate pulses, original 896px boss poses 0–3 and true successful seal. Independent second attempt must observe true break, wave two Chronarch entering gate B and actual 12/12 perfect mastery with exact saved journal. The source and signed APK also verify all four new runtime boss sprites and both map textures and landmark props, excluding masters. Debug instrumentation only reports real touch bounds, successful placements and actual final counts; no simulation alteration. Exact 21 versioned Python scenarios, 11 dynamic wrappers, identity and emulator-login preflight gates. Full source and Android suite gates before delivery.

V1210 exact pre-publication compatibility correction: the full source suite found an old genuine V937 earned mastery export was restored correctly but re-export included an extra zero-valued record for the new Forbidden Archive. The new trial is explicitly optional until its first real clear, so old earned exports remain exactly identical on restore/re-export; any nonempty new trial journal is still included and any corruption still fails closed. The untouched historical V937 transfer regression passes, as do new trial real clear/export, strict mastery validation, preserved daily rotation and filters. No change to existing saves, actual gameplay or previous published source history. Full corrected source rerun required.

V1211: scalable private ranked history lookups for actual 1v1, 2v2 and 4v4 ladders. A derived server-only account/mode index links the existing persisted authoritative match keys; it is rebuilt on verified store reload and only after a successful durable write, never serialized or exposed to the client. History and solo arena records now visit only the relevant player's entries while preserving exact ordering, legacy counts, streaks, map totals, privacy, distinct rankings, and failed-write behavior. Ten exact focused native checks passed, including real authenticated solo/team/party/spectator WebSocket matches and exact Elo. In an isolated synthetic scaling fixture (not live accounts or matches), 80 identical solo history reads across 1,203 entries measured 269,756µs with the old full-key scan versus 10,734µs indexed; 80 identical 2v2/4v4 history reads across 804 entries measured 3,577,770µs versus 5,300µs. These are local server-side query microbenchmarks, not an internet latency or production capacity promise.

V1212: the 2v2 and 4v4 team ladder's existing My Matches view now shows a compact actual dated win streak/best streak and individual mode-specific lifetime W/L/D and RP by arena. These optional fields are derived only from the authenticated player's real server results, across all their mode's matches rather than the latest 12, using V1211's account/mode index. Earlier unordered records still count toward genuine arena totals but not chronology/streak; no guessed dates, no solo or other-mode contamination, no pay-to-win or rating change, no public account identifiers. UI retains the familiar history heading, recent rows and scroll, with streak shown above and four arena cards below. Six exact focused tests passed: genuine 2v2 Sakura win, 2v2 Moonbridge draw, independent 4v4 Clockwork draw, synthetic bounded-display 14-win chronology and legacy reload, actual 2v2/4v4 authenticated touchscreen UI labels, team ladder, indexed history, real team network and invited teams. The real WebSocket UI contract reads JSON numerics as numeric values rather than assuming local integer Variant types. Android proof follows.

V1213: genuine Null Scribe cleanse presentation. The existing 2.2-second cooldown, 1.6-tile range, four actual removable mark types, boss immunity, and freeze/silence blocking remain unchanged. An actual successful removal alone now records the count of cleansed allies and triggers a 1.2-second purely visual impact/recovery with three distinct timed poses, an expanding crossed silver sigil and real-count pips, without adding damage, delaying cleanse or faking a windup. Actual old 0.5-second pulse remains intact. Six exact native checks passed: strict radius, four actual marks, boss/slow/burn immunity, freeze/silence and no empty pulse; ordinary unmodified Archive Trial at fixed 1/30 step really triggered two cleanses and all four presentation states; classic Archive and Forbidden Archive full mastery, 26-wave Archive Siege, and Archivist still pass. New original HD four-pose enemy art follows.

V1214: original premium Null Scribe enemy remaster preserving the old dark-indigo masked scholar, pale visor and crossed null sigil. Four independent transparent 768px runtime poses (idle/true cleanse contact/two recovery phases) align to the same floating body anchor; actual cleanse outcome from V1213 drives the frames, with route-facing, contact shadow and real progress bob, no change to stats, radius, cooldown or movement. Enemy Guide and actual scout portrait use the new original art; explicit PLAY CLEANSE preview plays and stops, lazy family prewarming only when the true next queue calls for Null Scribe. Preserved byte-exact 1254×1254 native source, separate enlarged 4096×4096 transparent master (not native 4K) plus four mobile WebPs and exact crop/anchor metadata. Six final exact focused native tests pass: real ordinary Archive Trial cleanses twice and all four distinct alpha textures used by actual state, shared Codex inspection and four-frame preview, incremental prewarm, guide, live cleanse and exact 12/12 Forbidden Archive. Old atlas remains for legacy/source continuity.

V1215: genuine Ink Shade veil readability and rupture. Two actual remaining normal-hero-hit charges are shown as two protective ink shards and the true remaining arc. First real hit visibly cracks one, second real hit alone starts a 0.9-second purely visual violet shell fracture; once its recovery ends the already-revealed state stays exposed. The existing 40% guardian-damage resistance, exact two hero hit thresholds, skill/guardian exclusions and all damage rules are unchanged; the death ghost records the actual final veil state without inventing a break. Four distinct exact native checks passed, including resistance/skill immunity/actual complete rupture and ghost state, genuine Inkbreaker mastery 15/15 with four real veils and all four presentation phases, old Archive and new Forbidden Archive unchanged. Original HD art follows.

V1216: original premium Ink Shade remaster keeps the old spectral hood, pearl orb and pale parchment, now with a convincing painted amethyst protective ink shell. The four transparent 768px actual sprites show intact veil, first real hero-hit crack, second-hit shell rupture, and the revealed creature. The same quadrant coordinates keep its real body steady while the painted shell contracts; facing and floating bob follow actual route progress, dead ghost uses the true final veil state, no false rupture. Codex PLAY VEIL BREAK is explicit, loads the same four frames, stops and returns to original idle; prewarm only actual next-queue families. Exact original 1254×1254 transparent PNG, 4096×4096 enlarged master (not native 4K), four mobile WebPs and crop hashes separately preserved. Seven exact focused tests passed: actual perfect Inkbreaker 15/15 with real hero-driven veil states and truthful defeat texture, actual four distinct alpha textures, Codex/preview/prewarm, Null Scribe ordinary real cleanse and Forbidden Archive mastery preserved. No stat changes.

V1217: actual Rune Leech skill-recovery tether, replacing the old static line. One read-only projection uses the real selected nonstacking source, its authoritative position and genuine skill recovery; the beam is subdued while no skill is recharging and disappears if freeze, silence, movement or an overriding Archive seal actually blocks the link. Balanced remains lightweight; Cinematic adds a short dual-strand luminous siphon and moving motes from hero toward the actual source, tied to battle time rather than wall time. Four genuine presentation states (idle, two active drain phases, blocked) are derived without altering any cooldown, damage or support rules. Six exact native checks passed: 72% real combined recovery and no stacking, true counter states, exact tether endpoints, actual ordinary Rune Watch with genuine legal skill cast and 286 linked ticks/all four states, independent perfect Rune Watch/Inkbreaker/Archive/Forbidden Archive. Original HD Rune Leech sprites follow.

V1218: original premium Rune Leech monster retains the old violet heart core, bright eyes, wing fins and hovering orb, now four genuinely distinct transparent 768px sprites with common orb anchor: idle, two ongoing active drain phases and actual freeze/silence-closed core. The true selected V1217 source/recovery projection drives animation and rendered tether; no fake simultaneous drain, no active beam under Archive seal, no effect on rules. Codex PLAY DRAIN is explicit and stops after the four real asset poses, field/scout share the original portrait, prewarm only the real wave families. Byte-exact 1254×1254 original transparent source, separate enlarged 4096×4096 master (not native 4K), four mobile textures and exact metadata retained; aligned preview inspected. Eight exact focused native tests passed: actual Rune Watch skill cast, selected drain and genuine frozen/silenced phases in ordinary combat, distinct texture hashes, independent perfect Rune Watch retained, Codex/preview/prewarm and authored Ink Shade/Null Scribe. Android proof follows.

V1219: native Training Hall now has a small FIND action beside the existing three filters. Search is collapsed by default, so the existing opening page, daily card, initial training layout and scroll are not burdened by another large option. On demand the true native text field finds a challenge by name, hero, boss or tactic (multiple case-insensitive words), composes with NEW / PERFECT, shows an accurate empty state, and CLEAR closes the field while preserving the current mastery filter. No spending or unintended selection; all 20 cards, the original 18-day daily rotation and old earned backup re-export remain exact. Six final focused tests pass including actual UI search/filter combination and visible bounds, featured/filtered entries, new Forbidden Archive perfect record, native catalogue and untouched genuine V937 transfer.

V1220 exact Android support-enemy and team-history milestone: all 24 prior Android jobs preserved, new 25th focused actual device test proves native on-demand FIND, ordinary Archive Trial genuinely animates all four new Null Scribe cleanse poses, exact six legally paid Spirit guardians and one normal Ren placement move yield real Inkbreaker 15/15 with four hero-driven veil breaks and saved record, and an actual Rune Watch skill with native best-target touch exposes the true active/blocked Rune Leech drain and original four poses. The exact ordinary source formation test verifies all three actual scenarios. The actual 2v2/4v4 Android history job now requires each visible mode-specific real streak and arena result. Private team history suppresses the prior result receipt only while history is open (receipt unchanged on Back), and exact real WebSocket team UI verifies actual full visibility/scroll. Checked 12 new runtime textures and source masters excluded from APK; 22 exact versioned scenarios, 11 dynamic wrappers, 5 identity and 8 login preflight tests, Python syntax and 25-job YAML pass. A bounded SDK system-image preflight retries the external Android 14 download up to three times on each isolated runner, addressing V1210's observed archive download failure before emulator/app startup without skipping or substituting any game test. Nine focused exact native regressions passed plus final actual team UI visible-card test. Full exact 600 source and Android validation required before delivery.

V1221: Runic Quill's genuine attack and support mark now have a dedicated instantaneous contact inscription and four readable cast phases. Actual existing damage and 2.8s mark are unchanged; the protective mark symbol appears only when the actual struck foe survives and receives the real mark, never on a dead target. A real cooldown/target gives preparation, existing attack produces .72s purely visual contact/recovery, original arcane impact SFX, and the presentation event is tied to the exact guardian ID so a sold/replaced guardian cannot inherit a stale cast. Seven exact focused native tests passed, including actual ordinary Forbidden Archive starter Quill with all four phases and a real marked ally, exact +40% normal hero mark consumption/skill and guardian exclusion/expiry, actual sale/redeployment, classic/new Archive mastery and fixed Android formation, sound/volume unchanged. Original HD Quill artwork follows.

V1222: original HD Runic Quill guardian remaster addresses the visibly low-resolution starter tower in Forbidden Archive. Same silver-haired scholar, violet coat, luminous open tome and long pale feather, now four grounded transparent 768px poses: idle, real cooldown/target preparation, actual quill contact and recovery. True V1221 cast ID/direction drives the sprite (never an inherited cast on sale); actual role, attack, mark bonus, price and range unchanged. Roster, Codex, field and opt-in four-pose preview share the original art, lazy load only placed guardian families. Byte-exact transparent 1254×1254 source, enlarged 4096×4096 artist master (not native 4K), four runtime textures and exact aligned ground/crop metadata preserved and visually inspected. Eight focused native tests pass: true original distinct alpha frames in actual Forbidden Archive, real mark, exact portrait/preview/card/cache, actual cast sale safety, mark gameplay and exact two-boss mastery/ordinary Android-formation outcomes. Existing legacy atlas retained.

V1223: real Seal Monk support-silence visuals and cast phases. Actual current native rule remains exactly Dusk Binder, Glass Mender, Rune Leech and Null Scribe only, 2.5s nonstacking silence, never a boss. Each true cast has its own guardian-ID-bound contact/recovery event; the crossed teal inscription appears only when an actual eligible living target was silenced, and a compact timed seal over the target disappears when its real status expires. Uses existing original arcane impact SFX, no damage, range, cooldown or balance change. Native-only description now accurately names the four actually implemented support counters (removed inherited unimplemented claims; old application intact). Six exact focused tests passed: ordinary Rune Watch four actual Seal Monk cast phases and true support silence, boss/ordinary immunity and sold/replaced guardian no stale pose, real Leech and Null Scribe counters, perfect Rune Watch and Forbidden Archive, audio unchanged. Original HD art follows.

V1224: original premium Seal Monk guardian remaster preserves the original pale-haired teal-clad monk and distinctive circular staff seal. Four separate transparent 768px mobile poses anchored at the real pedestal: idle, real target/cooldown preparation, actual staff contact, and recovery. Real cast ID, direction and actual support-silence effect from V1223 drive the artwork, without changing the four native counter types or any stats. Roster/Codex/actual battlefield share the same original art, four-frame opt-in inspection and lazy placed-guardian cache. Exact 1263×1246 original transparent source, separately enlarged 4096×4041 master (not native 4K), 768px runtime crops; custom unequal bottom crops preserve the full cast seal and avoid neighbor artwork. Eight exact focused tests pass: actual Rune Watch Seal Monk support silence and four real poses, pose texture hashes, roster/preview/cache, perfect Rune Watch and Forbidden Archive, original Quill retained. No real money or stats change.

V1225: compact persistent foe-status badges replace overlapping rings for three distinct genuine guardian marks. Feather means the next ordinary hero hit (Runic Quill), crescent means the next hero skill (Moon Etcher), harp means the next different guardian hit (Lunar Harp). Each shows only the actual living target's active timer, with individually normalized remaining-duration arcs. The presentation consumes no mark, changes no damage or timing, and does not invent simultaneous statuses. Seven focused native checks pass: independently applied real marks, each separate normal/skill/guardian consumption, genuine Null Scribe cleanse, actual expiry and dead target removal, existing Quill/Etcher/Harp mechanics, painted Etcher/Null Scribe and perfect Forbidden Archive. Android readability proof follows.

V1226: real invited-squad matchmaking now shows every member of an actively queued 2v2/4v4 squad its own authoritative elapsed time and expanding rating tolerance, just like solo/team public-queue search. Updates once per second from the server's existing queue timestamp, not a speculative local duration, and no opposing squad identities, ratings or queue counts. Only that precise squad and mode can accept the message; stale, malformed and contradictory status rejected. Cancel/disconnect/match start reset the status; changing the timer does not rebuild the member cards or reset scroll. Four exact focused native checks pass: actual private 4/8-client squad matches with real +150 RP search windows and cancellation/privacy, native visible status at 100/150 without replacing a member card, mixed consent and actual independent 2v2/4v4 queue fairness. This does not alter matchmaking, ratings, rewards or public availability.

V1227: first isolated shared-arena simulation foundation for the large team custom-game direction. Convergence Citadel uses one continuous 17×13 grid for two allies or 21×21 for four, with symmetric distinct turn-by-turn gates converging on the same shrine, one enemy list, genuine existing projectile/tower/boss combat and one shared life pool. Each seat has its own 720 starting gold, legal sector and shared central/boundary placement, ownership-limited upgrades/sales/priority, separate tower cap and fair shared actual bounty/wave reward distribution with carried integer remainder. Four concurrent guardian owners can actually damage the very same living Jade Sovereign; deterministic contact fixture verifies all sources, shared leak and distinct gate attribution. Separate ordinary simulations with unmodified health, timers and wave queues achieved all three waves with genuine boss arrivals, affordable five guardians per seat, 20/20 and 40/40 shrine respectively. This is a source-only proof, neither balanced ranked content nor a finished playable or networked Android mode; a shared match controller, per-player heroes, protocol/ownership validation, camera/art/controls and real multi-client tests follow. Existing 10×8 placement bounds remain exact via a virtual board extent, and five focused checks passed (shared core, original 1v1, original parallel 2v2/4v4, campaign and battle checkpoint). Do not replace prior rulesets or ladder.

V1228: isolated server-only shared team match controller runs two real opposing Convergence Citadel boards at the fixed 30 Hz combat clock. Four or eight authenticated-seat-shaped inputs use per-seat exact command envelopes/sequence/rate budgets, sector/tower ownership and affordable legal actions; command payloads cannot supply gold, team, seat or score. A global 30-second preparation countdown or all active seats' READY starts the same wave for both teams, then the next preparation waits for both actual boards; scoring compares actual cleared waves, shrine and KOs, with individual and total-team forfeit handling. Three exact focused tests pass including genuine 2v2 and 4v4 wins from legal starting formations against undefended opponents, identical-build 2v2 draw 3/3 waves and 20/20 shrine both sides, real countdown, replay/injection/rate/foreign ownership rejection, team forfeit, shared board and previous parallel team regression. No ladder update, server handshake, Android UI or public mode exposed yet; actual independent network sessions, per-player heroes, balancing and continuous arena rendering remain next.

V1229: versioned read-only shared arena geometry/own-team projection, for the isolated Convergence Citadel network/UI foundation. Actual route coordinates, shrine, and extent are sent once; compact frame includes each allied guardian's genuine owner/pose/direction and real enemy position/health, arrow/projectile, prism beam, boss ritual/arrival, gate pulses and defeat effects. Each player sees their own gold and tower transaction prices, allied board state and readiness, and rival aggregate score only (no rival resources, placement, private account or token). Preparation and finished-board presentation timers now age at the same authoritative clock. Four exact source tests pass, including both sizes' actual matching ally enemy/arrow/beam frames, real cues expire in build, own price/resource privacy and payload bounds, prior shared board/match and parallel team simulation. Not yet exposed via a network protocol or APK mode.

V1230: first real independent-client shared-arena network proof. A dedicated unranked loopback-only lab service reuses tested authenticated WebSocket transport while advertising only the new versioned shared protocol; legacy public/parallel ranked queues are unavailable there. Separate 2v2/4v4 FIFO pools, real groups of four/eight independent authenticated network clients, server-trusted seat/ownership and exact action sequence, same team’s actual enemies/arrows/guardian positions, own resources and rival aggregate results only. Existing login rate and transport limits plus 90 KB frame bound, reconnect grace retains original seat/sequence/towers (a legacy client cannot reset or steal that slot), no real rank writes. Actual four/eight client battles gave genuine common-shrine wins 20/20 and 40/40, all participants received the same authoritative result. The real shared mode is still a lab, not a publicly available or finished Android mode; independent client snapshots and controls are the next UI work. In the normal Android game, new exact focused guardian test exercises native Forbidden Archive Quill startup, actual hit/mark badge contact and recovery, real rightward roster paging to Seal Monk, legal paid Rune Watch placement and actual support silence plus combat capture. Original eight mobile guardian frames and source master exclusion are APK gates. Preserve existing 25 Android jobs and add the 26th; 23 exact versioned scenarios, 11 wrappers, five identity and eight login checks passed. Full 609 native checks and exact 26 Android checks required before delivery.

V1231: strict versioned shared-lab wire validation before native rendering. Geometry rejects invalid extents, duplicate gates, discontinuous/repeated routes and non-common shrine. Frame checks exact numeric ranges and phase, unique owned towers and legal cells, per-owner cap, actual own-only prices, enemy bounds/lane/health, finite positions, bounded effects/particles, private member/readiness/grace and consistent actual scores; result must match exact own/rival end-state scores and tick. Rejects malformed/missing fields, forged owner/cell/asset, invalid values and injected teammate prices before changing client state. 9,255 actual serialized real simulation frames across 2/4 team sizes passed, 52 explicit corrupted frame mutations rejected, plus invalid geometry/results. Both real independent 4/8-client wins, original reconnect/ownership, shared projection and isolated match tests remained green. Still an unranked local lab, no public service or new Android mode.

V1232: original Convergence Citadel large shared-arena terrain and genuine native camera/touch foundation. Premium overhead dark indigo/gold painted courtyard, byte-exact original 1254×1254 source, separately enlarged 4096×4096 master (not native 4K), compressed 1536×1536 runtime. The artwork is only floor; the actual 17×13/21×21 server route geometry draws real convergent roads, individual colored numbered gate landmarks and one shared shrine. Exact server sector ownership helper reused for local build hints. Native whole-board fit plus 1.7×/2.35× zoom, clipped pan, bounded gate/shrine focus, accurate logical tile conversion, release-to-select and emulated-mouse/drag suppression. Terrain is a separate static draw layer; incoming true snapshots never rebuild camera/roads. Four exact focused source checks pass including both real geometries, original import, real touch/mouse suppression and drag, gate and shrine visibility, resizing/pan bounds, owned pad/occupied/path hints, static terrain unchanged across actual simulation frames; shared board, projection and strict wire validation retained. This is the shared lab's camera/terrain foundation, not yet the visible finished gameplay mode.

V1233: dynamic native shared-arena draw layer driven by the exact validated team snapshot, separately from static terrain. Original guardians and enemy textures use actual server cast/attack poses, move-facing from connected actual route progress, per-owner colored rings and level markers, real health/shield/ice states, shared shrine defender, Jade Sovereign ritual and arrival animation, actual arrows and beam paths, shrine hits and genuine defeat fades. No fabricated combat or client score logic; camera projection stays aligned to the exact same logical positions and culls offscreen actors on zoom. Three focused checks passed: both ordinary actual 2/4-player team boards with affordable formations exhibited all owners’ art, real movement/arrow/beam, actual sovereign and defeat; exact position alignment, culling and camera/terrain behavior, and prior authoritative wire projection. Source/headless proof only; no physical visual capture or finished Android UI yet.

V1234: first native shared-siege lab screen, only for the real unranked local service. Compact illustrated lobby with 2v2/17×13 and 4v4/21×21 choices, real authenticated matchmaking/cancel, clear local-only status. Actual battle view shows a common continuous camera, shared shrine, personal gold, rival score, colored ally/ready/disconnect status, gate focus and two zoom levels, eight actual guardian buttons in horizontal roster, release-to-place, selected owner-only upgrade/sell, actual ready and real win/draw receipt. Reconnect is bounded, back/leave confirms while a match continues. Native source UI smoke connected to truly independent local clients through both sizes: actual touch purchase and legal upgrade, another ally's placement appeared and could not be modified, opposing board private, all four/eight actual participants and legitimate 20/20 and 40/40 shrine victories; 720×1280 control bounds passed. No ranking change or public access. The panel is not yet linked from the main game; Android entry and installed network scenario are next.

V1235: actual native Adventure → Custom Games → shared siege lab navigation without adding a first-page Home option. The former decorative Adventure preview becomes one functional illustrated Custom Games card while existing campaign/training/ranked controls remain, and the separate custom screen honestly states the local-only unranked lab requirement. Back routes to Custom Games then Adventure, with safe keyboard/leave confirmation handling; original campaign bytes unchanged. Added explicit standalone loopback-only shared dev server command on port 9081 with separate local identity/store, no public deployment. Seven focused source checks pass (actual main entry/viewport bounds after text wrapping correction, original Home/Opening/Codex, actual previous 2v2/4v4 native ranked UI, true shared lab UI, standalone loopback server startup). This is a native entry requiring a separate test server, not yet an installed public or offline mode.

V1236: playable standalone **offline shared-siege rehearsal** in Custom Games, explicitly you plus local AI teammates versus AI rivals in 2v2 or 4v4. No socket/server/network login, no account or RP persistence. Same authoritative shared match/controller and genuine continuous map/actors, fixed 30Hz clock, budgeted deterministic AI submits ordinary legal placements/upgrades/READY in its own sectors (no health, score, currency or opposing-board cheats). Separate AI-labelled member HUD, actual native touch placements, pause/resume and app-suspend clock freeze, leave confirmation, actual shared match result. Ordinary main-screen source test with five real human purchases won neither artificially: genuine equal-score 2v2 20/20 and 4v4 40/40 draws after actual three waves and boss appearances on both sides. Four focused tests passed: native offline UI real legal human/AI game and result, no network, campaign exact, old Home and local lab entry, prior real independent-client UI. The private network lab remains separate. Installed Android validation follows at a milestone; no claim of public online availability.

V1237: genuine competitive shared-siege clear-time tie-break when both teams actually finish all waves with identical scores; only fixed active combat ticks of each shared board count, never preparation, lobby, reconnect or pause time. True results and compact HUD/receipt carry own/rival active ticks. New strict shared lab protocol revision v2 prevents old prototype clients silently accepting incompatible frames; legacy ranked protocols unchanged. Exact real 2v2 equal-score victories with 1127 vs 1232 combat ticks and 4v4 equal-score victories with 1743 vs 2229 produce rightful faster winners; identical formations still draw, tampered receipt rejected. Six exact focused checks pass, including real independent 4/8-client network and native UI, offline AI practice and strict frame validation. No ranked or public deployment.

V1238: first distinct Tower Wars ruleset foundation. Actual gold-funded send command after wave one, with four tactical enemy types and transparent 65/110/145/175 in-game costs, exactly two sends per seat per next wave, validated gate, sequence and rate, no payment or RP. The opposing shared board's actual original next wave is preserved and extra paid units are appended with real lane routing; they appear in the true gate forecast, spawn at the actual selected gate and carry a real dispatched-unit marker. Enemy bounties stay normal. Unlike standard Siege, raw KOs are deliberately not a tie-break on Tower Wars because purchased additional attackers would inflate that count; real cleared waves, shrine and active clear time decide. Ordinary actual 2v2 and 4v4 battles tested two paid sends (Hound last gate and Scout gate zero), exact gold debit, no source-queue change, true spawns, rejection of invalid gate/kind/third send, and actual equal-shrine opposing games with 25 vs 27 and 49 vs 51 KOs; faster clear wins rather than inflated KOs. Three exact focused shared/Tower Wars tests passed. Source-only ruleset, offline mode UI follows.

V1239: distinct playable offline Tower Wars custom game card (2v2/4v4, clearly AI allies/rivals, no network or RP). Actual native SEND drawer opens after first wave, four transparent gold prices, selected rival gate, visible actual two-send cap and genuine last paid dispatch, actual incoming dispatched enemy marker and true AI sends using same budgeted legal commands. Native scores and result validate Tower Wars-specific clear-time decision excluding unequal KOs, preserving the standard shared mode. Actual native 2v2 rehearsed with paid Hound 145 and Scout 65 to chosen gates, four sends each side and 20/20 both teams; 4v4 seven vs six sends and unequal KOs, 40/40 both, genuine faster clear wins. Six focused native tests green: actual UI two sizes, ordinary shared practice/entry, new distinct core, strict wire and real legacy shared network. No public mode or ranked points yet; installed Android verification follows.

V1240: exact native Android custom-games milestone. Source-proven offline shared siege 4v4 (21×21), native camera/real owned guardians, actual arrow/boss/defeat evidence and unranked result; distinct offline Tower Wars 2v2 uses exact legal fixed human pads, actual 145/65 gold Hound/Scout sends to selected rival gates, real arriving AI-paid enemy and true outcome. Added new installed Android scenario for those real offline games and a separate actual Android/7 independent loopback WebSocket peer scenario (explicitly isolated unranked; own sector placements, shared board, four real owner colors, true arrow, camera and validated outcome), with actual device logs/coordinates from rendered state only. New exact portrait 720×1280 tests preserve all prior 26 jobs and add two, 25 exact scenarios/12 dynamic wrappers, 5 identity/8 login/Python/YAML passed; 1536px Convergence runtime packaging gate and original source/enlarged masters excluded from APK. Exact source fixed formation test real 4v4 40/40 genuine full boss draw, actual 2v2 Tower Wars 20/20 both and paid sends/actual faster win; isolated host-peer fixture also exercised. Require complete exact source and all 28 emulator jobs before delivering APK, no physical device or public server claim.

V1241: distinct Maze TD Labyrinth Bastion core with true deterministic bounded orthogonal shortest-path search on a 16×11 board, gate and shrine and four fixed pillars. In preparation a legal paid guardian can occupy the current road and reroute actual enemies; candidate is checked for a complete path first, and a final blocking purchase is rejected atomically without cost, tower, revision or route change. Selling lawfully reopens the path; no mid-wave route-changing purchase/sale, no teleport of existing enemies. Fixed shrine defender and actual combat, five waves. Actual 12 affordable starting-budget towers grow a straight 16-cell route to a genuine 24-cell zigzag; ordinary five-wave tactical formation with actual movement, boss and paid purchases won 15/15 shrine. Four exact native checks pass (Maze core, unchanged campaign, prior 1v1 and shared board). This is source-only mode foundation; native path preview, construction and game UI follow.

V1242: original Labyrinth Bastion autumnal stone/gold terrain for Maze TD, byte-exact original generated rectangular source, separate enlarged 4096×2816 master (not native 4K), compressed 1536×1056 runtime. Actual four pillar coordinates, grid, real current computed road and single gate/shrine are native draw layers, not baked imaginary paths. Touching a tile previews the actual BFS candidate with gold dashed route without spending or changing the battle; confirmed purchase invokes real maze legality again, swaps road only after legal price/placement. Full-block rejected preview stays empty, sells reopen dynamically, true local guardian/enemy/arrow frames render through shared actor view, camera zoom/pan remains aligned. Five exact focused source checks pass, including real native preview, legal path commit, refused final block, static ordinary terrain and actual enemy/projectile projection, Maze core and previous shared arena, actors and wire projection. Main playable Maze UI follows separately.

V1243: playable native offline Maze TD entry in Custom Games, separate from ordinary campaign and shared siege/Tower Wars. Tap a free tile to inspect the genuine dashed alternative route and its length; explicit BUILD confirms the actual paid tower only if all paths remain connected. Real route length/best, gold, shrine, wave, tactile roster, zoom/pan, preparation-only path changes/sale, legal upgrades, active spell, pause/resume, 1×/2×, five actual waves and genuine victory/defeat receipt. Back confirms unfinished run safely; no campaign/store/rank writes. Four focused source checks pass including actual main-screen Maze entry and legal native preview/purchases, fixed step pause and real five-wave victory, original shared lab entry, Home, Maze arena. Source-only until a later exact APK milestone.

V1244: Hero Defense standalone custom-game core: actual hero-only battles, all seven original hero choices, no tower purchases, five real waves with Jade Sovereign. Run-local Edge/Focus/Stride gear tiers paid only with earned in-game gold between waves, genuinely modify existing attack damage/range/interval, skill damage and cooldown, while XP comes exclusively from genuine credited enemy kills and levels improve the same real combat stats. Separate copy of hero data; no campaign, cosmetic stats, persistent paid items or real transactions changed. Real ordinary legal Akira and Yuki simulations with actual movement, targeted spells and affordable equipment each finished 12/12 shrine at hero level 7 (three/five genuine casts); all seven original choices initialize with no upgrades, and no tower purchases or wrong-phase gear. Five focused native tests pass: core, original hero/campaign and original Akira/Yuki art/stats. Solo source prototype only, native Hero Defense controls, difficulty and eventual cooperative hero mechanics still follow.

V1245: Hero Defense now uses its own larger continuous 14×9 Echo Gate route with orthogonal turns and actual native hero repositioning. Added distinct Heroic selection rule with 1.35 vs 0.90 health scale, eight vs twelve shrine lives, two extra real enemies per wave and a second Jade Sovereign in the last wave. Normal Akira/Yuki and the more demanding Heroic Akira source simulations all completed five genuine waves with legal temporary gear; Heroic 8/8 at level 9 and five real casts versus normal level 7. Heroic is proven beatable, not yet finely balanced or cooperative. No normal campaign change or Android exposure until future Hero Defense UI.

V1246: original Echo Gate moonlit blue/jade temple terrain for the actual 14×9 Hero Defense route (byte-exact generated landscape source preserved, separately enlarged 4096px master not native 4K, compressed 1536×988 runtime). Local combat projection now preserves actual selected hero identity, correct source attack/relocation pose, connected relocation trail, real original spell texture and affected contact points; shared wire guardian defaults remain Akira as before. All seven Akira/Yuki/Ren/Sora/Hana/Mira/Aiko were independently driven by actual legal movement, actual normal attack and genuine cast with real contacts; correct seven distinct original move/attack/spell asset families were verified, no fabricated visual. Real route and live range on native camera, Maze and shared actor/old projection unchanged. Five exact focused source checks pass; native Hero Defense UI follows.

V1247: playable distinct native offline HERO DEFENSE card in Custom Games, all seven original hero portraits/choices on native selection, Story or Heroic, actual Echo Gate route and hero-centric HUD, temporary Edge/Focus/Stride prices/tiers and live damage/range/spell/cooldown stats. Player taps genuine path to reposition and targets actual spell, with original selected hero move/attack/spell art, zoom + focus hero, pause/speed, real five-wave progress and victory/defeat; no tower construction or permanent equipment/rank. Native source UI test ran actual Story Yuki 12/12 level7 and Heroic Akira 8/8 level9, real legal temporary equipment, movement and spell touch, untouched campaign; previous Maze and Shared entry and hero arena regressions green. Solo native mode source verified, installed Android proof at next milestone and true cooperative heroes follow.

V1248: separate personal offline Custom Games journal for genuine completed shared-siege and Tower Wars 2v2/4v4, Maze TD, and seven hero choices independently in Story/Heroic. One-shot terminal game flags prevent duplicate recording; coherent best actual cleared-wave/shrine/KO score, real full-clear win ticks, longest Maze route and highest run-local hero level, separate plays/wins/draws. Atomic bounded versioned save, corrupt local file preserved, checksum export/explicit replacement import and identical restore; no ranked, campaign, original survival/training, wallet or payment data touched. Actual offline shared/Tower Wars results, Maze and Heroic hero runs exercised with legal gameplay; reload, distinct keys/size/difficulty, duplicate protection, corrupt backup and replacement confirmation source checks passed, plus native Hero, Maze, Shared and Tower Wars UI regressions (five focused). Native end receipts now show actual personal save/result where relevant, no fabricated global ranking.

V1249: custom-game hub now features four independently playable offline modes with distinct native illustrated cards, short actual mechanics, personal play/best-wave counts, separate private local network test entry and one secondary Personal Bests screen. No extra first-page Home buttons. Dedicated native journal shows recorded size/difficulty/hero rows and coherent actual best score/route/level/full-win time, not a global ladder; separate custom-record export/copy/paste, checksum validation, explicit replacement confirmation and cancel safe path, corrupted backup refused without changing campaign. Six exact focused native checks pass: actual portrait bounds for every card and records/backup navigation, valid separate personal result fixture plus confirm/cancel/tamper, real shared/Maze/Hero/Tower Wars entry and original Home unchanged. Next exact signed milestone includes new Maze/Hero Defense installed testing in addition to prior modes.

V1276: original four genuinely distinct Sun Herald and Briar Warder animation poses, retaining their gold-standard and emerald-branch identities and actual fixed ground anchors. Original transparent sheets (1261×1247 and 1312×1199), separate aspect-preserving masters enlarged to 4096px on the long side (not native 4K), optimized 768px mobile sprites. Actual wind-up, contact and recovery select the sprites; golden beam/solar rays and green thorn leaf impact only draw for actual model contact. Six guardian families now have real four-state artwork; existing passive interval/ward mechanics unchanged. Exact source gameplay test observed all four phases, distinct texture bytes and real impacts for Nova/Gale/Bell/Moon/Sun/Warder.

V1277: complete the eight original Rune Draft cast families with Star Weaver's violet constellation staff and Tempo Dial's gold hourglass, four individually painted full-body poses per family. Original transparent 1235×1274 sheets, separately aspect-preserving enlarged 4096px masters (not native 4K), compressed 768px mobile runtime. Actual contact renders a constellation or time-dial ring from the genuine combat event; no changes to damage or passive effects. Focused real model/arena source smoke observed four actual state phases, four distinct textures and actual hit FX for all eight guardians. No installed Android claim yet.

V1278: prevent first-attack texture decode on active Rune Draft waves by prewarming precisely the four cast textures of a newly purchased paid guardian during preparation. Draft offers and unbuilt guardian choices do not prewarm alternate families, no combat timing or mechanics change. A distinct native UI smoke independently selected each of the eight seeded first-wave guardian offers (1/2/5/7/10), legally paid on a real recommended visible cell, verified only its four textures cached before combat, then observed all four actual model-driven states plus real impact. All eight families passed with this actual UI path.

V1279: added a separate installed Android test scenario that actually launches eight independent seeded Rune Draft runs, selects each real original guardian card, pays for a real legal visible placement, starts the first actual wave and requires actual rendered idle and animated pose markers plus the family's genuine model contact effect. Each run records real screenshot and logcat; exact source separately verifies all four genuine pose transitions and distinct texture bytes for all eight. No forced state, fabricated damage, offline video, or physical-phone claim. Scenario prepared for the next exact APK milestone.

V1280: exact signed native Android milestone with all eight original animated Rune Draft guardian families (32 real 768px cast frames plus original transparent and separately enlarged aspect-preserving 4K sheets), actual timed damage/passives/impact effects and prewarming on paid preparation placement. Preserved all 34 previous Android jobs and added the genuinely installed eight independent first-contact scenario (35 jobs total, 32 versioned scenarios/14 wrappers). Android identity, Python/YAML checks and exact focused native tests green; require full exact source and every Android job green before delivering a test APK. No public service or physical-device claim.
V1280 pre-publication Android diagnostic correction: exact V1270 installed Draft run cleared four waves, then the test touched an old wave's Etcher coordinate before the current preparation reported its freshly laid-out offers. Real game correctly selected Moon at the old coordinate. V1280's test now requires the actual current build-wave marker before looking up the specific offer coordinate, so it never accepts an earlier preparation's position. No gameplay or Godot source behavior changed; V1270 withheld.

V1281: new original Abyssal Convergence endless survival foundation. Genuine 17×11 connected dual lanes join into a single shrine, alternating real gate pressure, three rotating tactical enemy families (Rush, Bastion, Coven), bounded live spawn queues with increasing actual HP and native rotating bosses every fifth wave. No artificial 200-wave victory: the next wave horizon extends dynamically until a real defeat, while the original 200-wave Survival is unchanged. Story starts with 18 shrine lives/650 in-game gold; Heroic 12/550, 35% higher health scale, 15% speed and extra units. Each actually survived fifth wave earns exactly one legal choice: repair up to three missing shrine lives or 180 run-only gold (no duplicate or full-health repair). Actual ordinary tactical Story and Heroic ten-wave simulations cleared both real boss waves on the shared shrine; unprepared Heroic genuinely lost wave 2. Additional actual ten-wave Story test let real opening enemies leak, then repaired shrine 12→15 after wave five and earned gold at ten. Separate explicit post-200 initialization fixture verified the genuine wave 201 queue and no artificial win; not a claimed 201-wave playthrough. Both committed model tests passed, catalogue unchanged. Native player UI and original terrain follow; no installed claim.

V1282: original painted Abyssal Convergence floor, original source 1561×1007, aspect-preserving 4096×2642 enlarged master (not native 4K), compressed 1536×991 runtime. Two actual native roads, real gates, four genuine forbidden construction pillars and one real shrine are rendered from the authoritative local geometry, never painted into the floor. Native camera, gate focus/zoom, actual touch/build preview and real guardian sprites. Local projection now preserves actual enemy/defeat/arrival lane (single-lane modes remain lane zero) and genuine gate pulses. Exact focused source test verified original asset, both connected real roads, distinct actual lane positions, blocked pads, true paid Spirit Archer touch and a genuine moving arrow on the shared approach. Previous Rune Draft, Hero Defense, Maze and shared actor tests were rechecked; no installed Android claim.

V1283: actual playable native Abyssal Convergence entry in the six-card Custom Games hub (Home unchanged), all seven real hero choices and distinct Story/Heroic challenge selection. Eight fully represented original guardian types in a horizontally scrollable roster, legal preparation-only purchases/upgrades/sales, real fixed-step two-gate combat and hero spell, gate focus/zoom, speed and actual pause. HUD shows real wave/omen, remaining gate counts, shrine, gold and cleared waves with no fake denominator; genuine boss-wave survival opens earned repair/reinforce choice and locks the next wave until one is taken. Real native source UI traversed all six visible cards, scrolled to last guardian, built actual formations, completed first five waves with real spells and both lanes, earned +180 reinforcement, exercised pause and hardware-Back cancellation/confirmation and proved original campaign backup unchanged. Existing ranked kit is curated per mode; no paid advantage or network claim. No APK claim until exact milestone.

V1284: separate Abyssal personal results integrated in the existing custom-record journal and checksummed offline backup, preserving campaign, original 200-wave Survival, prior mode records and ranked accounts. Save a coherent real cleared-wave score (waves, shrine and KOs) immediately after each actual clear, count each run exactly once, and mark explicit retirement or real defeat without claiming an impossible endless win. Day-to-day abrupt app exit retains the last completed wave; no in-progress formation is falsely restored. Story/Heroic keys isolated; bound record inputs, reject forged wins, preserve prior valid rows and confirmation-based backup replacement. Actual UI completed five waves and confirmed every saved best and one run count before retiring; actual unprepared Story/heroic simulation checked persistent reload, loss, separate difficulties, duplicate prevention and checksum restore. Existing custom journal/records, Rune Draft and original Survival tests passed, as did previous Abyssal tests.

V1285: double the genuine Abyssal guardian roster from eight to sixteen with the eight original recently animated cast families (Nova, Gale, Lotus Bell, Sun Herald, Moon Lance, Briar Warder, Star Weaver, Tempo Dial). Reuse the exact timed contact engine of Rune Draft as an isolated common base; ordinary campaign, ranked, and original Survival still use unchanged base hooks. Real Nova AoE, Gale push, fixed Bell echo, Moon third hit, four support contacts/passives and prewarm during paid build are preserved; true four-pose original sprites and actual synchronized effects now render in this second native mode without copying assets or pretending a static card is animated. Actual native UI independently paid for every new guardian in the real dual-lane mode and observed all four true phases and true contacts; 16-card horizontal scroll to Tempo Dial verified. Previous Rune Draft actual attacks, first-cast art and complete mode, Abyssal record/lobby, ranked guardian FX and Survival regression tests all green.

V1286: a distinct original Abyssal Oracle encounter on real wave 15 (then recurring rotation). Uses genuine three timed Prism Oracle seals, but in Abyssal alone a missed interruption additionally opens the opposite real entrance and spawns exactly two actual escorts (shield/swift, warden/hourglass, null scribe/hound according to the seal). Distinct guardian contacts or actual hero spell interrupt normally and prevent those reinforcements; actual gate pulse, model event and HUD warning reflect the true seal/gate. Each seal is one-shot, no forged or duplicated summons, original campaign Oracle retains its old rules/name. Actual optimized fifteen-wave Story simulation reached full 18/18 with real Tempest, Sovereign and Oracle encounters; a separately explicit late-wave source fixture exercised actual HP-triggered charge, expired timed seal, genuine two opposite-gate spawns and real hero skill interrupt of second seal, no additional summons and old campaign unchanged. Original dedicated action art follows.

V1287: original Abyssal Oracle silhouette and four distinctly painted full-body poses (idle, real charge, genuine failed seal release, recovery) with consistent floating anchors, larger readable boss framing, original transparent 1312×1199 sheet, separate aspect-preserving enlarged 4096×3743 master (not native 4K), compressed 896px runtime. Actual model seal timer and number of distinct contacting guardians draw the legible countdown ring and seal gems; an actual failed seal shows pose 2 and a restrained spell beam/rings to the true opposite gate. Interrupted seal has recovery without the false release or summons. Prewarm only on a planned Abyssal Oracle wave during preparation. Four distinct texture bytes/alpha and actual state-driven pose changes/real summoned foes were verified by the isolated late-wave model/arena fixture; actual native Abyssal, Rune Draft and shared actor regression tests green. No physical Android claim.

V1288: isolated debug-only Android evidence for genuine Abyssal native touch controls, current wave and current layout-generation coordinates, fully visible scroll cards, legal real recommended construction cells, actual paid receipts, real spell targets/contact, earned boss rewards and saved personal score. Two independent actually drawn enemy-lane markers come from native actor draw, not inferred from the planned queue. The exact proposed Android fifteen-wave no-upgrade strategy was source-played successfully: actual legal guardian purchases, both gates, real spells, Tempest/Sovereign/Abyssal Oracle bosses, each earned milestone reward and 18/18 shrine; unprepared Heroic loss remains genuine. Debug input discovery does not change combat, save state, or actual user touch controls.

V1289: prepared an actual installed Android long-play Abyssal scenario, not a scripted damage injection. Native tap entry and hero choice, real scroll to guardian cards using only the current layout generation (avoiding stale controls), minimum-price legal purchases, true optional 2× speed and real spell target taps through fifteen actual waves. Each fifth wave requires the real paid-reward receipt and persistently saved cleared-wave record; actual rendered both lanes, arrows and Tempest/Sovereign/Oracle draw markers required. Real screenshots, actual wave-15 screen recording and full logcat evidence. Genuine source fifteen-wave no-upgrade plan already passed. This installed test awaits the next exact signed Android milestone.

V1290: exact signed native Android milestone for the sixth Custom Game, Abyssal Convergence endless dual-gate survival, sixteen really animated guardians, all seven heroes, genuine rotating enemies and boss-wave rewards, separate persistent Story/Heroic bests and original Abyssal Oracle seal/gate-call artwork. Preserve all 35 previous Android jobs and add the actual fifteen-wave Abyssal scenario (36 jobs, 33 versioned scenarios and 14 dynamic wrappers). APK verification requires original optimized Abyssal floor and all four 896px boss frames while excluding original/enlarged masters; Android identity 5/5, Python and YAML checks green. Require exact complete source and all Android job outcomes before delivery; no public hosting or physical-phone claim.

V1291: distinct competitive Rune Draft duel core. Two independent genuine native boards share an identical original seed, difficulty, starting kit, resources and enemy schedule; each player selects their own legal different guardian cards and pays for their own placements/upgrades. Fixed authoritative clock and synchronized preparation rounds; a faster defender waits for the other before next preparation, so never gains extra build time. Timeout selects the first real offer only (no invented purchase), strict per-seat sequence/rate/field validation rejects false scores and seat impersonation. Outcome is cleared waves, shrine and lowest active combat ticks; KOs are displayed only (never reward a boss summon or split), equal actual play draws. Actual independent full eight-wave battles with different drafts both finished 15/15, rightful faster clear 3509 vs 3644 ticks, actual underprepared rival lost and identical strategies drew. Model test verifies no ranked points or public online claim; isolated authenticated transport next.

V1292: separate authenticated loopback-only private Rune Draft duel service and client, capability opt-in, seed/difficulty-matched queue, bounded rate/packet/strict command and renderer validation. Opponent gold and board remain private; only real score, ready and reconnect state exposed. Two actual independent WebSocket peers with mismatched seeds did not pair, then same seed matched; genuine legal different draft choices/paid formations and real arrows completed all eight waves, each 15/15; actual authoritative result 3509 vs 3644 active ticks and same verified parsed result on both clients. Real connection interruption paused both boards within the 15-second authenticated grace and resumed same identity/sequence; a second actual match demonstrated expired disconnect forfeit without RP. Forged seat command and altered winner/rival-wallet frames refused, original ranked rating remains 1000 and both ladder histories untouched. No public service. Native duel lobby and arena follow.

V1293: real native competitive Rune Draft arena that consumes only validated authoritative snapshots, no client-side battle clock, gold, scores or damage simulation. Deterministic original fixed road geometry shared with the server, original painted Runeforge art, all selected guardian sprites and real projectiles/contacts, actual touch selection/camera and true server-provided upgrade price/sell value/range/capacity/skill cooldown. Client validation refuses stale or mismatched match/seed/seat, hidden rival wallet/units, illegal path placements and off-kit tower rows. Source fixture native real touch chose legal pad, server paid the guardian and rendered its actual arrow, forged and stale frame refused; full two independent actual network clients, prior Rune Draft combat/model and original first-cast tests green. UI lobby follows.

V1294: playable native private Rune Draft duel entry inside solo Rune Draft selection, not a crowded Home button. Explicit local host connection/profile, equal seed and difficulty queue, actual authoritative own board and rival score/ready/reconnect status, real current draft cards and scrollable unlocked guardian roster, legal paid build/upgrade/sell and actual hero spell, synchronized preparation countdown, result and explicit confirmed forfeit. No client combat simulation or ranking points. Actual native main menu opened local duel, connected and registered via real UI with one independent authenticated WebSocket rival; actual native card purchases/touches and spells completed all eight waves with both shrines 15/15, rightful actual faster clear 3512 vs 3669 ticks, both authentic matching result, original campaign/ladder untouched. Back returns to solo Rune Draft. No installed Android or public-host claim yet.

V1295: honest correction of the installed Rune Draft evidence harness. Exact V1280 Android successfully played all eight seeded choices, won 15/15 with 70 real KOs and a genuine saved result, drew Tempest/Archivist/Sovereign and all four actual Nova poses with real impact; nevertheless the CI test demanded a literal trailing space after the real Godot log line ending in "nova", and failed after actual victory. Retrieved exact artifact and replayed real log, which confirms all those outcomes. Correct current-wave offer regex and exact end-of-word draw assertion live in reusable Python helper; check the real Nova draw immediately after its paid placement, retain ample isolated emulator log buffer, and preserve final outcome/boss checks. Two focused Python regression tests cover real marker EOL and changing card coordinates; actual V1280 log replay passed. Historical V1280/1290 workflow commits are not rewritten; V1280 withheld because its exact CI wasn't all green, corrective subsequent Android milestone uses this fixed harness.

V1296: reproducible separate loopback Rune Draft duel host runner, private port 9084, and an independently authenticated legal-opponent process for actual Android validation. Both use existing validated protocol; the fixture receives only its own real state and chooses real legal offers, paid pads and spell actions, never reads host battle internals. Shared preparation window 60 seconds for mobile planning, simultaneous ready starts remain unchanged. Actual distinct host plus two separate real Godot client processes (isolated test identities, fixed loopback clock) completed all eight waves 15/15 with different drafts and identical authoritative receipt, actual 3491 vs 3679 active ticks, both exit 0. Android wrapper prepared; no public network or physical-phone claim.

V1297: debug-Android-only private duel input/evidence markers. Discover the actual new local duel button, connection/profile/queue controls, current authoritative round and seed, real current layout generation and visible roster/draft positions, legal recommended free pad and actual server resulting wallet/tower count. Spell evidence is emitted only on actual server command acceptance; actual rendering uses original draft sprites and projectile markers. UI aim resets outside live fighting and input waits for acknowledged server state; no client-side outcomes or hidden opponent resources. Full real source native eight-wave duel UI, genuine independent network, and existing single-player Story/Heroic Rune Draft UI all rechecked green.

V1298: actual installed Android private Rune Draft duel scenario, isolated loopback host and one independently authenticated Godot opponent process. Genuine native page connection/profile registration and seed queue, current-generation visible card/roster coordinates, real swipes/buttons, legal paid purchases and actual spell touches. Eight real synchronized waves and both genuine boards completing, actual actor/arrow markers, canonical matching independent-peer result and native screen recording required. No fabricated local client score or claims of a second human player. Python syntax verified; installed Android milestone follows.

V1299: strengthen Abyssal Heroic after wave five, with genuine additional +7% map health scale per extra wave up to ×2.8 and +2 percentage-points actual movement speed per extra wave up to ×1.45, layered on existing endlessly increasing wave HP. Story unchanged; UI shows actual upcoming HP and speed scale in preparation, and model prepares that exact pressure before spawn (no fake preview difficulty). Exact source test compared each forecast to the real first spawned enemy's max health, verified the actual speed curve, and legally cleared ten Heroic waves at 12/12 with meaningful purchase/spell strategy; unprepared Heroic still genuinely fell on wave two. Original campaign and other modes unchanged.

V1300: next exact signed Android milestone: actual playable private seeded Rune Draft duel (equal starting resources, separate real boards/drafts, synchronized preparation and native own/rival score) plus actual independent loopback opponent test, original Abyssal Heroic escalating pressure, corrected Rune Draft native Android evidence marker. Retain all 36 prior Android jobs and add the authoritative eight-wave seeded duel (37 jobs, 34 exact versioned scenarios and 15 dynamic wrappers), preserve original 720×1280 portrait dimensions rather than accidentally changing height with version number, and require both Python evidence regression checks during exact native identity gate. Source-focused gameplay, genuine independent process, native UI and Python/YAML/identity tests passed. Complete exact source and every installed validation before delivery; original older APKs, backups, campaign, device and ranked ladders unchanged; no public hosting.

V1301: optional tactical minimap on the true continuous shared 2v2/4v4 team board, including Tower Wars. One compact MAP toggle (off by default, no extra obstruction) overlays the actual complete terrain/routes, true gate colors, every visible team ownership marker, real enemy/boss movement and a shrine warning based on actual remaining route distance. Shows precise current camera crop; tap a distant gate/sector to move the camera without issuing purchase or combat actions, close to restore uncluttered view. No rival positions, extra network subscription or hidden rendering loop. Actual sources with both 2/4 owners, both shared sizes, real approaching enemies, viewport/pan and no-gold-change touch passed; actual offline UI toggled map, moved camera, placed real guardians and completed 2v2/4v4, Tower Wars separate paid-send regressions passed. No installed Android claim yet.

V1302: live shared shrine warning remains visible even when tactical minimap is closed. Cache a single exact accepted-snapshot route-distance threat projection on native team arena, reuse the same count for HUD and optional minimap (no duplicated cross-board query), per-lane counts and genuine imminent hostile markers. Team shrine label displays actual approaching enemy count and danger color, without adding another screen or changing any combat rule. Actual 2v2/4v4 source fixture observed genuine near-shrine enemies and verified the cached total/per-lane count against actual authoritative movement, with both owner colors and camera-only navigation. Existing 2v2/4v4 genuine socket UI and offline Tower Wars regressions remain green.

V1303: real team-private tactical gate signals (HELP, HOLD, FOCUS) in shared Siege and Tower Wars 2v2/4v4. Authenticated seat action uses strict sequence/fields, gate bounds, 90-tick cooldown and 120-tick expiry; forfeited seats cannot send and old-client optional snapshot capability remains compatible. Signals are information only, never alter gold, combat, ownership or ratings, never reveal a rival team's signal. Exact four model combinations passed privacy/validation/expiry/forfeit; genuine independent 4/8-WebSocket shared match test sent an actual ally signal to all teammates, rival clients received none, gold unchanged, reconnect/results remained authentic and unranked. Native game UI rendering follows.

V1304: native real team signals on the continuous shared Siege and Tower Wars field. Focus the desired gate, then optional SIGNAL drawer HELP/HOLD/FOCUS; existing server confirms the team-only action and true gate/owner marker. Actual team-color pulse and concise label on battlefield and optional minimap, short teammate banner while valid; no fabricated send indicator, free information only and no overlap with the Tower Wars send drawer. Older local host without optional capability hides the button. Genuine native 2v2 and 4v4 socket UI drove actual gate selection/button/paid formation, ally-only authoritative signal and unchanged gold, then real battle outcomes with prior controls accessible.

V1305: clarify the native Custom Games hub so the Adventure card now accurately advertises six distinct original games rather than only Shared Siege. Rune Draft card explicitly indicates solo/private duel, Abyssal explicitly endless, original team/maze/hero choices and separate personal bests remain accessible. Compact explanation distinguishes offline play and private test host, never implies public service. No additional first-page Home button and no removed gameplay. Exact portrait test confirms all six mode cards, private lab and personal bests fit the 720×1280 viewport, correct mode captions and original checksummed custom-record restore/campaign preservation.

V1306: actual native Android touch/reporting for optional large-team minimap and real gate signals. Reports current actual MAP/SIGNAL controls, actual screen coordinates of each minimap gate, and only server-projected teammate signals with actual seat, gate, kind and unchanged in-game wallet; main field and optional map render from the same true state. Refreshed layout coordinates when panel or signal visibility changes. No debug gameplay injection or score submission. Native parser check green; previous actual shared-socket UI source confirms genuine teammate-only signals.

V1307: extend the real installed Android + seven independently authenticated shared-board peers scenario to exercise the optional minimap's actual gate-touch camera navigation and true ally-only HELP gate signal during real play. Require actual authoritative team signal state and actual visible gate signal draw, genuine screenshot with map/marker, closing map and returning camera overview, before completing the same true paid 4v4 battle; no simulated marker or purchase injection. Retains prior actor, owner, arrow and result checks; previous source network/UI privacy and unchanged wallet verification remain green. Python syntax validated; next exact Android milestone will run it.

V1308: actual near-shrine pressure by lane appears directly on each corresponding existing gate camera button (number plus real threat count and danger color), not merely the global shrine alert. Uses the same accepted cached projection as the minimap and full shrine HUD, restores normal owner color when clear, adds no new controls or combat effects and never estimates pressure by unrelated screen position. Genuine native offline 2v2/4v4 rehearsal validated gate captions against every accepted actual per-lane count throughout gameplay and completed both real team battles.

V1309: consistent native custom-game guardian tiers. Reuse the original scalable tier-seal atlas on actual shared/Rune Draft/Maze/Abyssal guardian levels rather than tiny mixed owner/tier text, retain independently colored owner chip on team boards, and show real next-level seal in actual selected guardian Upgrade action (and no icon for unavailable/no selection). Existing native campaign/Ranked art retained. Actual 2v2/4v4 network UI real paid guardian upgrade checked tier II then tier III preview, actual Rune Draft and Abyssal legal buys verified correct next seal, and Maze, original modes and true battle results still playable. No combat-stat change or new paid advantage.

V1310: exact signed Android milestone focused on the real large common team maps: optional camera-only team minimap, actual shared shrine and per-gate threat counts, genuine private ally HELP/HOLD/FOCUS signals, consistent original real guardian tier seals and clearer six-mode arcade. Preserve 37 previous Android jobs, 34 exact scenarios and 15 dynamic wrappers; deepen the existing actual Android+7 independent real peer shared-field scenario with actual minimap camera tap and server-projected ally signal both on field/map before the same real result. Corrected Rune Draft draw evidence helper retained, portrait 720×1280 unchanged, identity 5/5, evidence regression 2/2, Python/YAML pass. Require exact full source and all installed checks green before delivery; no public host or physical-phone claim.

V1311: original Crownbreaker boss-gauntlet core, a distinct seventh custom game instead of a cosmetic map swap. Six actual mechanically different native encounters (Tempest, Jade Sovereign, Archivist, Mirror Empress, Chronarch, Prism Oracle) with genuinely different support units, a continuous 15×9 route, constrained 14/12 guardian slots and 19 curated real guardian types, movable chosen hero and lethal true boss escape. Each actually defeated boss wave earns one meaningful run-local recovery decision: heal two missing shrine lives, 160 earned reinforcement gold or restore real nonzero hero skill/move cooldown. No duplicate claim, no real payment or catalogue/campaign change. Genuine legal native model six-wave Story and harder Heroic playthroughs cleared all bosses 8/8 and 5/5, actual hero movement/spells, actual renewal and gold choices, and unprepared Heroic genuinely lost when the first boss escaped. Original terrain and native UI follow; not yet installed Android.

V1312: Crownbreaker Sanctum gains its own original painted cathedral floor (1619×971 original source, enlarged 4096×2457 master, 1536×921 mobile), exact visible continuous native road, blocked pillar pads, original portal and shrine, touch/zoom and actual guardian range. Preserve unique true Tempest, Sovereign, Archivist, Mirror Empress and Chronarch action textures and original Prism Oracle body; live charge countdown, actual contact gems and genuine Mirror ward guard count. Manifestation art returns to idle when the real animation ends, even if ward guards remain. Actual native source scene tested map and route geometry, legal physical screen-touch purchase, real projectile, and six isolated actual boss resolver/texture scenarios; clean PASS. Original campaign unaffected.

V1313: original Crownbreaker Prism Oracle remastered as four distinct hand-painted full-body poses for the real idle, seal charge, genuine successful release and recovery. Original 1295×1214 transparent source, separately enlarged aspect-preserving 4K sheet, four 896×896 mobile frames with one shared anchor, actual seal timer and true hero interruption skips release; a duplicate release is refused. Clean native source tests confirm four distinct image hashes, actual successful shield result and hero interruption, all six Story/Heroic fights still won legally, unchanged separate Abyssal Oracle. Inspected all four rendered frame cutouts.

V1314: seventh original native custom game is genuinely playable from Adventure > Custom Games > Crownbreaker Sanctum. Compact all-seven-card home hub retains previous six, local private lab and personal bests in actual 720×1280 portrait. Original painted selection, all seven heroes, Story/Heroic, actual scrollable 19 guardian portraits, paid native placement/upgrade/sell, explicit road hero movement, spell, pause/speed/zoom, true boss notice, five earned relic decisions, victory/defeat and native Android Back confirmation. Clean actual UI source scenario completed all six real boss waves from legal screen-touch placements (8/8 shrine), multiple actual moves/spells/upgrades, no duplicated reward or hidden setup, pause and Back cancellation and unchanged campaign backup. Android installed validation and persistent records follow.

V1315: separate actual Crownbreaker Story and Heroic personal records, six-wave/8-or-5-shrine validation, coherent best wave/shrine/KOs, fastest full win time and one-shot true terminal result only. Hub shows best of six and Personal Bests identifies Story and Heroic independently, within the existing separate checksummed custom-game backup. Native UI test completed actual Story 6/6 with 8/8 shrine, rejected duplicate and immature record, actual underprepared Heroic first-boss shrine destruction, correct independent loss, reloaded both through checksum backup and rejected invalid Heroic shrine six, actual hub/journal, unchanged campaign. Existing custom-record and journal roundtrip tests PASS. No account, rank or payment changes.

V1316: corrected genuine custom-game mobile guardian roster paging. The V1290 installed evidence showed the fourth guardian Flame could be repeatedly clipped on both adjacent pages (viewport offset 0 ↔ 560), preventing purchase; the arrows now snap to real laid-out card boundaries, including variable widths and last-page clamping. Applied to Abyssal, Crownbreaker, Maze, offline Rune Draft and private Rune Draft Duel; actual portrait regression confirms every one of 16/19 roster cards is fully revealed in both directions, including Flame. Native five existing mode suites pass actual legal five/eight/six-wave gameplay, including independent private duel peers. Swipe stays native. V1310 exact source 662/662 passed, but avoid re-triggering the known-broken Android paging scenario; keep its exact commit in the strict fast-forward sequence and publish a later corrected milestone.

V1317: Crownbreaker combat HUD reserves stable two-line boss intel and notice so actual touch controls do not shift with charge messages. Guardian capacity accurately disables Build. Installed debug diagnostics report only visible real playable target coordinates, real paid upgrade ID/level/wallet, actual hero relocation and spell targets, and true terminal record; no action injection. Construct and complete six actual native source fights again with all controls in 720×1280 and genuine paid/hero/relic/UI behavior, clean PASS.

V1318: exact installed Android Crownbreaker six-boss scenario prepared via real touch targets only: actual legal paid guardians and upgrades, genuine hero relocation and spell, five server-free earned inter-boss chest decisions, six actual visible original boss draw diagnostics, terminal 6/6 win and separate persisted Story record. Retain real field screenshots, final result, full log and actual Oracle fight recording; no synthetic score or debug action injection. Python syntax green; integrated next exact APK workflow follows.

V1319: seven-hero gauntlet entry now offers a compact illustrated six-boss scout strip. Select each real boss portrait to see its actual tactical counter (Tempest slow/freeze, Jade 8% ritual damage, Archivist normal hero hits, Mirror reflections, Chronarch three guardian contacts, Oracle successive 2/3/4 guardians or hero spell), not a fabricated attack or decorative card. Real portrait controls and Start fit 720×1280. Full actual native UI gauntlet, both difficulty records and backup still PASS.

V1320: exact seven-game native Android milestone integrates Crownbreaker six real boss gauntlet, dedicated original painted Sanctum and actual four-pose Prism Oracle, real paid formations, heroes, tactical scout strip, earned relics, separate Story/Heroic records and safe backup; fixes the observed Abyssal roster page skip, and retains shared 2v2/4v4 tactical field/map and Rune Draft Duel. Preserve all 37 previous exact Android jobs, plus actual new Crown installed scenario (38 jobs, 35 versioned scripts, 15 wrappers). Exact identity contract 5/5, evidence 2/2, login/ANR 8/8, Python and YAML verification PASS, packaged original runtime floor and four true Oracle frames required, masters excluded. Full exact source and all installed Android checks required before APK delivery. No public-host or phone-tested claim.

V1321: individual authentic Crownbreaker boss effects instead of the same generic ring. Tempest uses real charge/dash/grounded FX with direction from the actual connected route edge, including vertical bends. Archivist displays actual study hits and sealed versus interrupted recovery. Chronarch uses true 2.4-tile time lock radius, distinct guardian contact clock and real interrupted/locked pulse. Jade gets original painted ritual and break/heal art; Mirror uses original actual broken ward effect. No gameplay mutation in projection/draw. Actual resolver/arena smoke checks charge, real dash at bend, genuine Yuki grounding, sealed hero recovery, actual clockwork lock and actual jade/mirror ward breaks, clean PASS.

V1322: actual large boss health bar in the Crownbreaker combat HUD with precise current/max HP and genuine ward amount; stable reserved space before arrival, actual completion/loss caption and guardian capacity during preparation. No fabricated HP or pause-dependent progression, exact full live UI integration test checked each of the six actual boss health values and final victory caption while executing paid formation, upgrades, movement, spells and relics, all controls still fit. Story/Heroic record and backup remain independent.

V1323: genuine guardian target priorities exposed in both Crownbreaker and Abyssal native battle actions. Tap a paid guardian then cycle First, Strong, Near, Weak, Shielded, Boss, Support and Etched, with actual selection state and active-wave changes (no charge or stat change). Native fixture places an actual archer, changes real priority from advancing escort to boss and observes the actual delayed arrow targeting that boss in both modes. Existing full six-boss and five-wave actual native UI playthroughs PASS, portrait controls fit, separate records unchanged.

V1324: bring the existing original percussive native combat sound bus into five playable offline custom modes (Crownbreaker, Abyssal, Maze, Rune Draft, Hero Defense), connected to actual combat signals for placement, upgrade, real arrow/sword/spell hits, boss arrival/defeat. Preserve user-global enabled and volume preferences, stop on application suspension, no new music or external recordings. Native source test verified actual paid guardian placement and real boss arrival sound playback, disabled/zero volume prevents subsequent real events, existing modes use the same bus; all five existing native gameplay UI scenarios PASS. No extra menus or network.

V1325: V1300 actual installed Rune Draft Duel evidence reached 7/8 with both real peers 15/15 shrine, eight-wave private server remained authentic; artifact lacked final result, so do not claim installed success. Strengthen next installed test to read the newest actual selected guardian and cell/Build enabled state from native controls, allow bounded idempotent roster and cell retaps only, and submit every paid Build once with exact authoritative wallet/count confirmation. Generation changes now include real pending/disabled state. No fake test action or altered gameplay. Clean actual independent socket UI source completed 8/8 for both true players with identical authoritative result, Python syntax PASS. This new scenario will seed the next exact Android version after V1320 validation.

V1326: original eighth custom game core, Elemental Covenant, distinct from random Rune Draft and boss gauntlet. Ten real waves, 17×11 two converging native gates, changing assault pressure, 4 original school choices (Ember/Frost/Storm/Arcane), permanently choose first before wave1 and second after actual wave4 (no reroll), 3 real guardians per school and one of 6 pair-specific genuine hybrid unlocks. Real damage contacts of two distinct chosen schools within 2.5 seconds trigger bounded actual resonance damage with 1.6-second per-enemy cooldown; neutral/same school/expired contact do not proc, no duplicated unique-source boss contact or overkill accounting. Exact real legal Story Frost+Ember ten-wave 12/12 with 44 links, tougher Heroic Storm+Arcane 8/8 with 39 links; both gates and real bosses, unprepared Heroic naturally loses, six pair rule fixtures, cooldown/window and paid contact fixture pass, original catalogue unchanged. Dedicated visual and native UI follow.

V1327: original detailed four-element academy battlefield floor (1470×1070 original, aspect-preserving enlarged 4096px master, center-fit 1536×994 mobile art for actual 17×11 board). Two real converging roads, blocked pillars, gate focus/zoom, real touch placement and range from native geometry, no false painted paths. Actual mixed-school hits project two color one-time resonance FX from actual source to target, with original guardian art and existing unique boss action sprites; genuine Oracle interrupted/released pose based on actual seal outcome, not copied animation timing. Inspected original artwork. Native actual map/floor/touch/dual-route/contact/Oracle source fixture PASS, both real ten-wave strategies and original Crown effects regressions PASS.

V1328: eighth original playable native Custom Game, Elemental Covenant. All eight real cards plus private lab and personal bests remain fully visible at 720×1280. Original painted selection, four illustrated permanent school choices with actual guardian names, seven heroes, Story/Heroic; battle opens only actual legal first school roster; after wave4 the true round gate requires choosing second school and reveals its exact three guardians and pair-specific hybrid. Native real paid builds/upgrades/sell, actual priority, move/spell, two gate focus/zoom, pause/speed, live links and wave count. Actual ten-wave UI source via real touch purchase, school choice and hybrid, actual 12/12 victory with 37 genuine resonance events and unchanged campaign. All hub cards fit and existing journal test PASS. Separate records follow.

V1329: Elemental Covenant gains separate authentic Story/Heroic terminal personal records, coherent best waves/shrine/KOs plus independent most actual resonance links and fastest full win. New best_links field only on Covenant rows; older valid custom rows keep exact schema and checksummed roundtrip semantics. Hub shows best of ten and actual journal shows most links. Real native UI Story 10/10 12/12 with 37 genuine links, actual unprepared Heroic loss, no duplicate or immature record, safe export/import and reject negative links, correct journal/hub and unchanged campaign. Earlier record/journal/Crown tests PASS. Added honest installed diagnostics for actual paid upgrade, hero move, both real visible lanes, real mixed-school effects and actual record; no debug game action injection.

V1330: exact eight original game Android milestone includes full Elemental Covenant ten-wave native school strategy with genuine hybrid, true mixed-school resonance, all original dedicated artwork, actual target priorities, improved individual Crown boss FX and live HP, existing original combat SFX and independent Story/Heroic records. Retain all 38 earlier exact Android jobs, including genuine Crown, Rune Draft Duel, 4v4 and Abyssal; add actual installed ten-wave Covenant touch scenario, two permanent schools, true late hybrid, real paid formation/upgrades/hero moves/spells/two gates/link/boss draws and separate earned victory/links record, screenshot/video. Corrected private Rune Draft evidence from V1325 (actual latest selected/ready state, idempotent nonspending retry, never repeat purchase). 39 jobs, 36 versioned scripts and 15 wrappers; identity 5/5, evidence2/2, login8/8, all Python/YAML PASS; exact mobile floor payload and separate 4K master exclusion. Require exact full source and all installed checks green; not a public server or physical-phone test.

V1331: first entirely original exclusive Elemental Covenant hybrid guardian, Cinderfrost Oracle, earned only by Ember+Frost along with existing Lotus Bell; no real purchase or global catalogue mutation. Real paid cost185, 30 damage/range2.3, actual .32s windup/.65s four-phase attack, 65% higher damage only when enemy already genuinely burning AND slowed/frozen, does not self-apply those statuses or invent another elemental contact. Four distinct original full-body transparent sprites from 1310×1200 original sheet, separate aspect-preserving enlarged 4096px master, 896px mobile frames, original two-color actual attack and dual-status burst, original SFX timing. Inspected all frames; source exact hash and real four pose/contact/65% damage fixtures pass. Actual Story ten-wave paid touch run bought this new guardian, 12/12, 45 links and five genuine dual-status boosted hits; independent Heroic and old catalogue records unchanged.

V1332: original Concordance Golem enemy appears only in Elemental Covenant late waves after genuine second school. Real 42% mitigation while its four-crystal ward is intact, actual mixed-school contact resonance permanently shatters ward once, never immune to neutral or hero attacks, true damage and bounty. Actual ward-only HUD cue, original four distinct transparent 896px intact/exposed walk frames from 1312×1199 source, separate enlarged 4K master, original actual ward shatter animation/SFX; defeat preserves true ward state. Inspected all four cutouts. Exact actual paid contact fixture checks damage reduction, same-school and neutral cannot break, two genuine school hits break exactly once, actual warded-to-exposed moving poses distinct. Native actual two ten-wave Story/Heroic wins with real ward breaks and native Story 12/12, 37 links, 3 actual Cinderfrost boosted hits, separate records unchanged. New enemy catalogue remains mode-local.

V1333: natural two-finger pinch in/out and panning on the actual native shared battlefield camera, inherited by the original custom games. Three exact overview/action zoom levels anchored to the physical touch midpoint on the real grid; releasing either finger is swallowed until the whole gesture ends, never sends a paid placement or other command. Existing one-finger drag and normal tap resume afterward; native lobby zoom button captions remain synchronized. Source real 2v2 and 4v4 common boards tested pinch in/out, midpoint camera and no accidental gold/tower/selection changes, normal touch restored. Actual live minimap, private team UI/socket battles, co-op 2/4, private Rune Draft, Maze, Crown and Elemental native regressions pass.

V1334: 2v2 and 4v4 continuous team maps now offer one-tap actual player-sector camera shortcuts by pressing the existing colored P1/P2/P3/P4 badges (own badge says YOU). Focus uses the middle of that player's exact connected gate route, not an invented position; existing gate/shrine/minimap and pinch remain. No extra top row or game commands, no gold/owner change, no public-service implication. Shared roster arrows now use actual fully laid-out card boundaries, all eight core guardians reachable without skipping. Genuine independent 4/8-client private source UI tested every player sector and all roster cards, real legal purchase/upgrade, ally-only signal and final battle; offline real 2/4 AI and pinch tests PASS.

V1335: actual shared-team formation capacity visible on each existing colored player badge (true P1–P4 current/12 towers), own full formation explains upgrade/sell instead of offering an illegal build. Cache exact owner/cell and per-seat counts once per accepted authoritative snapshot, including same server tick changes; no extra scanning per touch, no rival or local fabricated state. The actual server still validates every purchase. Isolated genuine 2v2/4v4 cap fixture with explicit affordability verifies 12 legal paid towers, extra rejected without wallet change, actual sell then replacement at same accepted tick updates ownership and cap. Genuine live independent 2/4-team UI purchase, count, signal, final result and offline rehearsal/minimap/private Draft all pass.

V1336: clear actual tactical guidance for Cinderfrost selection (+65% only burning AND chilled) and genuine active Concordance Golem ward counts directly in Elemental Covenant battle HUD, actual cumulative breaks separately. No extra first-page options. Found stale prior boss notices could hide later waves' Golem counter; show boss note only while an actual boss is alive. Crown likewise distinguishes actual defeated boss with escorts remaining rather than stale charge or falsely approaching. Genuine full native ten-wave Story paid Cinderfrost UI tested real active ward count, actual break/boost and victory; Crown actual six-boss UI and independent records PASS.

V1337: next exact installed Android Covenant scenario now purchases the real new 185G Cinderfrost only after Frost+Ember, requires actual original idle and live action draw plus true ordinary and dual-status impact, actual Concordance Golem warded/exposed walking and genuine ward-break draw, all ten actual wins and separate record. Next exact shared 4v4 installed scenario presses actual P1/P4 player-sector camera controls and verifies same five paid guardians and exact unchanged gold before continuing same real 8-client match. Python syntax PASS, real model/UI and rendering source tests already pass; no synthetic action, fake score or claimed installed success. Seed these scripts for next exact APK.

V1338: native illustrated end-of-run debrief overlay on actual resolved Crown and Covenant battles; original arena artwork banner, true Victory/Defeat, actual cleared waves/bosses/shrine, earned KOs/relics/links/ward breaks and truthful saved-record label, existing Play Again and Back remain accessible. No computed/fabricated score, extra purchase, or network. Actual full two-mode Story wins and genuine underprepared Heroic defeats verify correct headlines and actual stats, portrait result panel inside battlefield and Play Again control still visible, independent backups/campaign unchanged.

V1339: two diagnosed exact V1320 installed evidence failures were log formatting, not the actual gameplay. Authentic Android shared 4v4 drew the actual teammate HELP gate3 and won 40/40 with seven independent peers; validated JSON rendered seat/gate as 0.0/3.0 while old regex required integers. Normalize actual validated integer logs; new strict helper accepts only exact integral representation and correct seat/kind/gate, rejects fractional/other gate/state-only logs. Tested helper 3/3 and against actual saved V1320 log. Actual Android Crown completed all six bosses 8/8, five relics, upgrades, hero move/spell and persistent result; previous renderer only logged FIRST arrow family (frost), masking later actual Spirit Archer projectiles. Log each genuinely visible arrow family independently. Next Crown/Covenant scenario requires actual native victory debrief mark; next shared uses precise corrected genuine draw and actual player-sector controls. Actual real native shared socket UI, minimap, Crown and Covenant arenas regressions pass; Python scenarios compile. V1320 Abyssal actual 15-wave test and private 8-wave Duel genuine installed tests independently passed. V1320 APK remains withheld because exact suite not entirely green.

V1340: exact eight-game Android milestone with original unique Cinderfrost Oracle tower and Concordance Golem enemy, actual illustrated debriefs, real elemental synergy and ward counters, intuitive shared pinch, player-sector camera and formation capacity, corrected observed V1320 signal integral-format and first-projectile-family evidence bugs. Retain 39 previous exact Android jobs and 36 scenarios/15 dynamic wrappers; new Covenant scenario proves actual paid exclusive hybrid and dual-status impact, actual warded/exposed Golem visible and true ward shatter with ten-wave actual record, Crown actual native debrief victory and shared 4v4 actual player-sector touches and unchanged wallet, true signal draw, seven independent peers. Require exact new .ctex payloads and art masters excluded. Identity 5/5, evidence 2/2, shared evidence 3/3, login8/8, all Python/YAML PASS. Require exact full source and actual complete installed workflow green before delivery; no public host or physical-phone claim.

V1341: native victory/defeat cards gain one voluntary COPY RESULT action. Clipboard text is built from the actual resolved mode, difficulty, earned wave/boss/shrine and true links/relic/KO numbers, not a fabricated promotional score. No external posting, account link, network, referral promise or payment. Actual native two-mode full wins, result payload verified exact and copy control exercised, portrait debrief remains within battlefield and Play Again visible; actual underprepared loss and separate records unchanged.

V1342: fixed real V1320 Tower Wars portrait overflow: installed log showed SEND at physical x747 on a 720px display because one action row grew with Upgrade/Sell/Wave/Pause/Signal/Send. Split real battle/tactical actions into two clean rows; native Send is a styled clipped arena drawer anchored above battlefield bottom, three monster cards per row, live gate/price/locked/receipt state unchanged, input captured by drawer, never places a guardian behind it. Debug touch coordinates only emitted for actual visible in-viewport buttons, and actual drawer-open marker. Actual native 720×1280 2v2 and 4v4 Tower Wars UI re-test physically clicks SEND and target gates through viewport input (not only button signals), checks all real controls and entire drawer within view, actual Hound and Scout dispatch pay exact gold and genuine opposing sends/results. Shared real 4/8-client UI and offline source regression pass. Do not publish staged V1340 with known old layout; exact V1343 incorporates fix and all intervening commits.

V1343: exact corrected Android milestone replaces the not-launched V1340 workflow. Preserve all intervening source commits and 39 exact native Android jobs/36 scripts/15 wrappers, actual original Cinderfrost/Golem and eight modes, genuine result debrief/share, camera/formation, signal integer and per-family arrow evidence. Includes observed V1320 real Tower Wars portrait control overflow fix and next installed actual drawer-open marker, paid Hound/Scout and true unranked outcomes. Full source suite remains unchanged in scope; CI runs four isolated test workers instead of two (local exact validation uses eight), explicit safe worker bound, to reduce previous long compile queue without skipping cases. Identity 5/5, draft evidence2/2, shared evidence3/3, login8/8, Python/YAML all PASS. Require exact full source and entire installed result before delivery.

V1344: actual separate offline Rune Draft daily result foundation, deterministic validated UTC date seed (same draft offers for two independent instances), Story/Heroic latest daily rows only, one actual terminal run record, day-specific reset, reject malformed dates, stale older-day overwrite and duplicate or wrong-seed result. No online leaderboard, currency, reward, purchase or claim of tamper-proof date. Actual full legal eight-wave win on a date, genuine underprepared loss next date, correct reset and previous normal draft win remains, validated separate backup reload and unchanged campaign. Existing custom records and journal regressions pass. Native daily UI and voluntary seed result sharing follow.

V1345: native Rune Draft now clearly offers TODAY UTC next to New Seed, deterministic same UTC day seed across devices, actual latest daily personal score/attempt count and explicit custom seed separate; Story/Heroic normal records unaffected. Actual daily run gets separate earned UTC result and native illustrated victory/defeat panel with true shared seed/record, user can voluntarily copy result to friends without posting or network. Source UI ran two genuine custom seeded 8/8 wins plus actual today's seed 20261230 8/8 15/15 and six real spell touches, daily record and journal distinct, no duplicate, campaign unchanged. Existing private duel still offers same freely entered seed, no public service or online daily ladder claim.

V1346: actual native shared-team and Tower Wars combat SFX now use the existing original user-controlled audio bus from accepted same-team snapshots, not client-predicted actions. Read-only transition projection hears own genuine paid placement/upgrade, actual new arrow/skill impacts, real boss arrival/defeat; deduplicate identical or declining-duration effect frames, initial snapshot silent, no rival-board audio or extra network, skip projection with no listener, app suspension stops sounds and existing mute/volume retained. Actual paid/upgrade/boss/arrow accepted-frame fixture and muted real native practice pass; full genuine independent 2v2/4v4, offline Tower Wars actual sends, offline rehearsal/minimap regressions PASS.

V1347: actual shared 2v2/4v4 and Tower Wars owner-only target priority button using existing validated server action (First/Strong/Near/Weak/Shielded/Boss/Support/Etched). Visible only for your own selected guardian, free and no stat/RP change; real state shows accepted priority and exact wallet, ally controls remain read-only. Tactical row stays compact within corrected portrait layout. Actual independent 4/8-client native UI cycles all eight priorities with authoritative acknowledgement and unchanged gold then real wins, ally button hidden; offline practice and 2/4 Tower Wars true paid send drawer controls and outcomes remain green.

V1348: actual optional Grand Convergence foundation for larger shared 4v4, 27×27 = 729 real tiles instead of 21×21 = 441 (65% larger), four unique connected longer bent routes toward one actual shrine, larger true wave queues/stronger pressure, real same 12 guardians per teammate and symmetric resources. Original standard 2v2/4v4 and Tower Wars geometry/rules untouched. Strict exact Grand-specific geometry/wire/result validation rejects malformed or masquerading dimensions/flag; separate unranked offline Grand record. Actual eight-seat legal paid formations, live exact native 729-cell frame, four actual lanes and genuine battle result in isolated source model, record separated. Existing standard real wire 2/4, authentic private 4/8 shared and Tower Wars sockets, offline practice/journal/bak regression pass. Optional authenticated Grand network queue and dedicated art/UI follow; not yet installed Android.

V1349: original square Grand Convergence citadel painted for the actual 27×27 shared grid (1254×1254 original, separately enlarged 4096 master, 1536×1536 mobile), four visible themed outer wings and actual native connected routes/shrine overlay. True optional authenticated Grand 4v4 queue via explicitly advertised new capability, separate from default standard 2v2/4v4 pool and disabled in Tower Wars; older clients remain compatible, old geometry accepted unchanged, Grand reconnect preserves ownership/sequence/gold. Actual eight independent WebSocket clients queue Grand while ninth standard 4v4 remains separately queued, paid formations, actual disconnected/reconnected peer, four live lanes and real same authoritative unranked result, rating unchanged. Real offline Grand client same 729-cell model and paid action, distinct record. Existing standard 4/8-client and Tower Wars socket/offline regression PASS. No public server, dedicated user-visible mode choice follows.

- V1350–1352: Grand Convergence (729 real cells, +65% over 21×21) is a separate native 4v4 offline rehearsal or authenticated local unranked queue. Original 1254px source, separate upscaled 4K master, 1536px runtime art; five genuine legal touch placements, sector focus, minimap, distinct earned result. Exact Android scenario adds one device and seven independent authenticated local peers; previous 39 checks retained. No public service or ladder changes.

- V1353–1360: larger Grand tactical camera retains standard tile density and real pinch safety; exact Android pad/peer formation proof wins at 40/40 shrine and 48 KOs. Native Heroic Labyrinth is an optional independent eight-wave mode (eight fixed pillars, tougher later bosses, 12 shrine lives), selectable only before any paid construction or after a result. Original basalt/eclipse floor 1515×1038 source, separate 4096×2816 upscaled master and optimized 1536×1056 runtime. Genuine earned-gold eight-wave perfect play, 78 KOs, longest route 26 cells, independent record and old Story unchanged. New installed Heroic Labyrinth check preserves all prior Android jobs.

- V1361–1370: contextual original-art framing only in unused portrait canvas, actual terrain/clickable tiles remain unchanged. Named teammate chips display authenticated local public profiles only, no rival/account credentials. Private custom invitation rooms use real authenticated 8-character codes, explicit team seats, host-only start at full capacity, member-only roster, local queue isolation, host migration on disconnect, and native create/join/move/leave controls. Real 4/8 independent clients completed 2v2 and Grand 4v4 wins with genuine paid formations; Grand 40/40 shrine and 48 KOs, no ranking. Installed Android private host scenario plus seven independent peers adds one check; all previous checks preserved. No public server.

V1371–1372: the exact Android installer display version must match its unique side-by-side package and numeric version code; all 39 installed scenarios and 17 wrappers resolve the same V1372 identity. This milestone includes the actual authenticated custom invitation rooms and their host-only eight-client battle without changing campaign saves or rating. Require full source and installed checks before delivery.

V1373: optional eight-wave Grand Convergence Marathon source ruleset, isolated from the normal three-wave Grand and all ranked/campaign modes. Same original continuous 729 real cells, four genuine routes, 720 starting gold per teammate, legal 12 guardian cap, equal team bounties and increasing enemy profiles, four actually spawned Sovereigns across waves three, six and eight. Exact isolated headless source test uses only legal placements/upgrades and earned bounties: all eight waves, 238 genuine KOs, 48 owned towers, all four gates, 40/40 shrine; unprepared board actually loses at wave two. Catalog and old Grand unchanged. Match/lobby/wire exposure follows; not an installed or publicly online mode yet.

V1374: genuine authoritative Marathon match controller opt-in for Grand 4v4 only, two separate eight-wave team boards, extended bounded 900-second timeout/sequence budget (normal shared and Tower Wars limits unchanged), distinct "grand_marathon" result. Eight real controller seats submit sequenced legal placements, upgrades and ready commands within rate limits, same economic/ownership rules. Both fully built teams cleared eight waves, 238 KOs and 40/40 shrine each, 96 total legally placed guardians, identical combat ticks 9562 and genuine draw (9571 simulation ticks). No client-supplied score, no ladder, no network exposure until exact compatible wire and room option.

V1375: strict compatible Marathon wire/arena projection. Distinct exact geometry name, eight waves, 27×27 and explicit boolean Marathon marker only on this ruleset; reject mismatched old frame/flag, false 9th wave, wrong result arena and wrong rule combinations. Server frame limits use the variant timeout and wave count; pre-existing standard/Grand/Wars retain three waves and original limits. Actual 8-wave authoritative draw renders accepted snapshots on native arena with the genuine Grand artwork, correct final score and rejects forged frames/results. HUD wave denominator now reads actual validated geometry, not a hard-coded 3. No user-facing start yet.

V1376: real native offline Grand Marathon entry next to regular Grand, explicit 8-wave mode, not advertised as online. Uses the same actual authoritative match engine with seven deterministic AI seats and real paid touch actions, original shared arena, minimap, sector camera and truthful /8 HUD. Separate personal key shared:marathon:4 (8-wave/40-life limits) and Journal caption, preserving existing Grand and older records, checksum/backup logic unchanged. Actual native lobby test taps five paid guardians, uses sector and minimap, completes an earned outcome and saves separate record; full symmetric match saves its true eight-wave draw once, reload matches and old Grand refuses an eight-wave score. Old Grand native lobby, record and journal suite PASS. Private room long-mode opt-in and Android exact installation follow.

V1377: authenticated local invite-only Marathon 4v4. Explicit opt-in capability on shared support (legacy handshake/room view stays identical); only opted-in clients can host/join/start/resume the eight-wave room, normal ranked and standard/Grand queue unchanged. Private room marker validated only for Grand with eight seats, host chooses Marathon from actual native room UI, room title and match HUD accurate. Actual eight independent WebSocket clients joined explicit teams, paid formations and same real unranked winning result (40/40 shrine, 48 KOs, opposing unprepared team eliminated in wave two); ninth legacy-shaped client rejected and remains separately queued. Native 720px room host Marathon button, move teams, host-only start, 0/8 HUD and legal paid touch verified. Previous private 2v2/Grand room, wire and lobby regressions pass. Actual full eight-wave completion remains independently proved by V1373–1375. No public service.

V1378: exact next-installed Marathon private room evidence uses actual native host selection and live 0/8 HUD marker, seven independently connected authenticated peer clients, real paid placements, visible attacks/minimap/signal/sector camera and authoritative distinct Marathon result. Existing old Grand fixture stays valid. The helper explicitly distinguishes Marathon invitation-only mode from normal Grand, including same real result validation rather than fabricated score. Python/bash syntax verified; actual Android installation remains pending next full milestone.

V1380: exact Android milestone for Grand Marathon (longer eight-wave genuine offline and private invite 4v4) with strict compatible room/wire, true 8-wave earned result and separate records, retaining all prior 42 native jobs and adding one installed room scenario (43 total including APK; 42 Android checks; 40 versioned scenarios, 18 dynamic wrappers). Exact display identity 1.3.80-native-test, package com.shadow.siege.nativev1380test. Installed scenario requires actual Marathon host choice, live /8 HUD, real seven independent peers and paid touch/arrow/minimap/signal/result; actual adversarial fixture may end early if the opposing team falls. Full eight-wave source victory and draw proved separately. Identity 5/5, all Python/Bash and YAML checked; require exact source and whole native workflow before APK delivery.

V1381: native Custom Games browsing categories ALL / SOLO / TEAM / PRIVATE replace the static subtitle with compact actual filter controls; all nine entry cards (eight original games plus independent private Shared lobby) remain immediately visible by default. Filters show only real supported paths, highlighted selection, texture previews and clearer left-aligned cards; refreshed touch diagnostics are only emitted for visible entries. Grand Marathon explicitly identified in shared entries and actual personal practice count. Real source test exercises each category (9/6/3/4 cards), all controls fit phone viewport, opens actual Maze TD from a filtered card and Back restores default without campaign changes. Existing custom journal, Grand Marathon and 2v2/4v4 real offline practice regression PASS.

V1382: actual authenticated private custom room occupancy and team readiness UI. Displays true connected players/total and each team's count, distinct host/you/empty colors, your team and full-team buttons disabled, waiting count or host-start caption backed by accepted member-only room snapshot, never fabricated players or readiness. Real native 720px eight-client Marathon fixture verifies 1/8 then 8/8, per-team 4/4, host-only start and actual paid touch; legacy Grand 4v4 and real two-lobby join/leave tests PASS. No protocol or match-rule changes.

V1383: original Grand Marathon cinematic key illustration, distinct from the real top-down gameplay map: Jade-themed colossal guardian/boss, ornate citadel and four elemental gate approaches. Original generation 1536×1024, preserved unaltered PNG, separate 4096×2731 upscaled long-edge master (not native 4K), optimized 1536×1024 WebP runtime. Actual Godot imported lossy .99 texture 715 KiB rather than initial 1.9 MiB, no master assets shipped. Used cropped native banner in shared lobby, Marathon private room and actual entry buttons; no change to the terrain/clicks/actual boss or rules. Source actual native Marathon practice/room and old Grand/room regression PASS, exact imported dimensions and key-art references verified. Installed visual proof follows.

V1384: real tactical Sovereign gate warning in shared 2v2/4v4/Grand/Marathon. One bounded pass over accepted real enemy snapshots now counts active bosses by actual lane alongside the existing near-shrine cache; HUD shows only active gates (including multiple bosses), gold warning color and per-gate tooltip, clears on actual removal. No extra network data, damage/stat change or repeated per-control scans; existing near-shrine labels remain intact. Actual full eight-wave Marathon match validates live native accepted boss counts and each gate throughout the authoritative battle; genuine offline source UI, live minimap and strict wire regressions PASS.

V1385: next exact installed Marathon room scenario also requires a real Private tab touch, changed actual card screen coordinates, original 1536×1024 runtime key illustration visible in the room and actual 1/8 then 8/8 occupancy text before host start. Native debug evidence comes from current real UI nodes and accepted room state only. APK payload gate requires optimized key-art texture and rejects source/master in packaged assets. Actual source room UI verifies visible AtlasTexture backing original asset, exact dimensions, occupancy and paid touch; native filter test PASS. Existing installed scenarios default All retained.

V1390: exact Android visual/navigation milestone (actual custom category controls, private host occupancy, original Grand Marathon key illustration and live Sovereign gate alerts). VersionCode 1390, display 1.3.90-native-test and exact unique test package. Retains 43 jobs including APK (42 Android), 40 installed scenario scripts, 18 wrappers and previous exact gameplay validations. Marathon next-installed test additionally requires filter touch/actual changed card coordinates and imported key art + real room occupancy, while all original All routes remain available. Identity gate 5/5, Python syntax and YAML count PASS; full 698 source and entire Android workflow required before installation delivery.

V1391: corrected an actual V1380 installed Rune Draft duel evidence race (run 52739744693, failed job 163237035860) without relaxing gameplay requirements. Actual final-round log/screenshot shows seven waves cleared, full 15/15 shrine, 19 paid guardians and visible previous arrow; old Python block waited on NEXT from one generation then read latest partial generation before the previous marker arrived. Native reporter now emits an exact synchronous END token after all real visible control markers. Fixture accepts only a complete latest matching round/phase/token with both navigation coordinates and selected-state marker, rechecks same token before use, never accepts stale/partial generation or retries a paid command. Five parser regressions pass. Actual native seeded duel through all eight waves with two real clients (both 15/15, 70 KOs) now exercises real last-round paging 522→0, both actual complete control logs parsed, deliberately truncated newer block rejected. Original gameplay and campaign/ladder remain unchanged. V1380 whole-failed APK withheld; next exact corrected milestone incorporates all V1390 content and this correction.

V1392: exact corrected Android milestone carrying all V1390 custom interface, Grand Marathon key art/room occupancy and live boss gate alert improvements, plus V1391 fixed complete-generation Draft fixture and parser regression. Exact 1392 package/display identity, preserve 43 native jobs including APK (42 Android), 40 installed scripts, 18 wrappers. V1390 exact 698/698 local source passed before the diagnostic-only change; modified native full duel itself passed all eight waves and parser tests. CI repeats all 698 exact source cases and every installed job before delivery. No V1380/V1390 artifact falsely declared complete.

V1393: when Custom Games is filtered, actual spare viewport space now contains a large original illustration and concise category-specific guidance, not blank background or extra buttons. Solo uses the Crown artwork and offline records; Team/Private use the new Marathon key art with truthful AI vs local-test-host descriptions. Default All stays compact with all nine live entries visible and no extra content. Actual native source confirms feature art loads, allocated banner height, viewport bounds for every card and feature, actual Maze entry/back and exact campaign preservation; existing journal and actual Grand Marathon offline lobby PASS.

V1394: isolated Ember Exchange war-economy variant, inspired by general income TD mechanics without copying any external game. Six authentic waves with role-specific enemies and Sovereigns, same legal directed summons, separate ruleset. A genuinely paid rival dispatch invests a bounded personal in-game gold income rate (12–28 per send, max60); paid once only after successful completed wave into next build, never on waiting, failed/terminal waves, rejected sends or duplicate actions. No real money/reward or ranked points. Full source 2v2 and 4v4 actual six-wave draws with intact shrines 20/20 and40/40, 76/144 KOs per side, six legal sends per side and exact 192 earned income for each investing seat, zero for non-investors; terminal no duplicate. Old 3-wave Tower Wars paid sends/score and sequence checks PASS. UI/network exposure follows, not installed yet.

V1395: strict isolated Ember Exchange wire geometry (6 waves, normal shared 2/4 dimensions, distinct ruleset and bound 720s); actual personal income/current paid totals/cap and fixed income table are accepted only for this geometry. Old Tower Wars view cannot impersonate the economy variant; rejected missing mode, inflated rates, extra rival income field, wrong wave count and forged final ruleset. Genuine legal six-wave 2v2/4v4 server projection and exact result pass. Existing Tower Wars and Grand Marathon full match plus shared wire mutations PASS. Runtime uses the existing original Ember Warforge floor, no new map claim. Offline/room UI next.

V1396: actual native offline Ember Exchange selection in the existing Tower Wars lobby (Classic remains default; choose 6-wave economy then 2v2/4v4). Real paid-send drawer displays income increment by monster, actual personal income rate/cap, earned income and current next-wave cost; gold stat and /6 HUD use only accepted simulation state. AI uses the same legal sends and budgets. Separate six-wave personal records (2v2/4v4) and Journal entries, old Classic records remain unchanged. Native viewport touch tests actually send Hound+Scout (210G, +32G/wave) and observe earned payout, both sides completed six waves: 2v2 true loss by clear time,20/20,80 KOs; 4v4 true victory by clear time,40/40,158 KOs, distinct offline records. Existing Classic paid send UI and journal/backup tests PASS. No network exposure yet.

V1397: real authenticated invite-only Ember Exchange rooms for 2v2 and 4v4 on the isolated Tower Wars local server. Explicit negotiated economy capability required (old clients may queue Classic but cannot join/resume the new ruleset), separate six-wave geometry and personal income, host-only start, validated slots and no ranked points. Eight independent authenticated sockets complete actual 4v4 six-wave draw, 40/40 shrine and139 KOs each, real paid scout dispatch and 48 earned gold on each investing seat; 2v2 actual four-client draw,20/20 and71 KOs, 48 earned. Ninth legacy-shaped client rejected on invite and can queue Classic separately. Actual native 720px economy host button, team move, real 0/6 HUD and paid touch tested. Older Classic network, shared private and Grand Marathon network regression PASS. No public server.

V1398: original Ember Exchange trading fortress battlefield (four decorated gates, bronze/gold and teal edge details, readable stone play area) distinct from classic Ember Warforge. Original PNG 1254×1254 retained; separate 4096×4096 master enlarged from source, not native 4K; optimized 1536×1536 mobile runtime, Godot lossy .99 imported texture 833KiB vs 2.4MiB initially. Actual native arena renders original new art in both 2v2 and 4v4, same exact authoritative routes/clickable coordinates, selected economy lobby/room artwork switches while Classic stays old. Actual economy native 2/4 offline and eight-client room UI texture/dimensions/paid placement, old Classic UI all PASS. Android exact visual proof follows.

V1399: exact next-installed Ember Exchange room scenario with actual Android host selection, seven independent authenticated rival/allied test peers, native 1536px original board and /6 HUD, real paid Hound/Scout dispatch to chosen gates, accepted +32 in-game income then actual 32G paid after cleared wave, true incoming rival attack and same authoritative distinct unranked result. Existing classic peer fixture stays compatible; new explicit economy invite code and ruleset validated. Native source actual economy room host/paid touch PASS; Python/bash syntax checked. Installed proof remains pending.

V1400: exact Android Ember Exchange milestone carrying all source-tested original six-wave income strategy, actual native offline and authenticated invite-only 2v2/4v4, separate earned offline records, original 1536px trading-fortress runtime art and optimized import; illustrated category features also retained. Adds one installed private economy room scenario (44 jobs including APK, 43 Android checks; 41 installed scenarios, 19 wrappers). Exact versionCode1400/display1.4.00-native-test/package, prior Draft synchronization fix retained, Python identity 5/5 and parser5/5, YAML count and wrapper syntax PASS. Full 702 exact source tests and entire Android workflow required before delivery. No public server, real currency or store deployment.

V1401: V1400 installed competitive duel failed its real hero movement-frame gate: the authentic hero arrived at (4,0) and later fought there, but no painted relocation frame appeared in log before the initial GPU/render slowdown. Retain only the actual authoritative relocation snapshot (own target and connected route), on the arena presentation layer. If newer snapshots expire the 0.42s server cue before the first rendered frame, the original four poses remain available, aging only after a rendered pose with a bounded step; actual hero position, action cooldown, score and resources remain server-controlled. Clear upon a real attack, changed destination, terminal state or observing another board. No test marker fabricated; same installed draw gate remains. New headless regression feeds 20 genuine server snapshots before the first draw, verifies four distinct painted assets and unchanged state, no relatch from expired snapshot and no crossed spectator. Seven prior movement, team aid, terrain, camera, Clockwork, projectile and quality checks PASS. The new Ember Exchange 4v4 Android job itself passed in V1400; entire V1400 withheld pending corrected duel.

V1402: exact corrective Android milestone carrying the real Ember Exchange economy and V1401 retained authoritative hero relocation. Same installed duel requires actual rendered Crossroads arena before the real move touch (V1400 first screenshot still showed lobby), and retains all pre-existing animation, placement, arrow, result, ladder and history assertions. Same 44 jobs (43 Android), 41 exact versioned scenarios, 19 dynamic wrappers; exact identity V1402 / 1.4.02-native-test, Python identity and syntax, wrapper syntax and YAML job count PASS. Requires the complete 703 source cases and whole Android workflow before delivery.

V1403: native illustrated team match debrief for Convergence, Grand, Marathon, classic Tower Wars and Ember Exchange. Actual accepted final result is now above the lobby choices, with victory/defeat/draw, personal-side and rival waves, shrine HP, KO, real combat durations, actual tiebreak reason and sends, personal earned income for the economy variant, unranked/private or offline label, and separate offline record. Copy result is voluntary and contains no credentials, invite codes or opponent profiles; offline replay uses exact finished mode/team size even after changing the selector, never saves a new record until a new real conclusion. Private results cannot trigger a public rematch. Existing lobby actions remain visible on mobile. Actual model symmetric 2v2/4v4 draws (192G earned each), actual native offline 2v2 defeat and 4v4 victory with genuine clear-time reason, score UI and viewport, exact replay/campaign preservation PASS. Classic, Shared and Grand Marathon practice regressions PASS. No public server or monetary rewards.

V1404: original premium Ember Exchange four-defender illustration placed directly on native result recap (red katana hero, ice mage, prism scribe, spirit archer, teal sanctuary and bronze fortress), actual 1536×1024 PNG source preserved with 4096×2731 enlarged master, not native 4K generation. Runtime 1536×1024 lossy .99 imported texture about 798 KiB. Native result art has outcome-specific tint while gameplay still uses the original top-down battlefield, not splash art. Actual six-wave victory/defeat UI art and viewport fit/identical gameplay, real draws, offline replay, classic regression and actual four/eight-client Classic private debrief with real score and no replay/credentials PASS. Copy result now emits diagnostic only after the genuine clipboard action. Exact next-installed result and artifact size gate follow.

V1405: exact Android milestone for shared team match debrief and Ember Exchange original key illustration. Native economy room scenario additionally compares actual server final own/rival scores and real outcome to the rendered recap, requires imported 1536×1024 art and on-screen Copy Result control, performs an actual Android touch and checks genuine clipboard-action evidence. Source artistic/viewport and full-mode tests from V1403–V1404 retained. APK package gate now verifies the optimized key illustration and excludes its source/master. Exact versionCode1405 / 1.4.05-native-test, 44 jobs including APK, 41 installed scenarios, 19 dynamic wrappers; identity5/5, Python and YAML checks PASS. Requires 703 exact source and entire Android run before delivery.

V1406: actual Tower Wars/Ember Exchange rival dispatched-wave alerts are now visible even with the send drawer closed. One bounded scan of accepted real snapshots provides queued counts per gate (next actual wave) and live hostile dispatched counts from actual marked enemies; switches from RAID W2/G1+1 to RAID LIVE/G1×1 when the actual enemy spawns, clears from actual removal, never displays rival gold or unit commands. Gate buttons and minimap show actual queued count; existing near-shrine and boss priority colors remain. Actual real four/eight authenticated Classic clients with paid opposing Scout verify queued and live gate alerts, layout viewport and legal unchanged result; six-wave economy native practice and normal Shared practice regressions PASS. No additional mechanic multiplier, no server mutation.

V1407: native amber count badges mark the actual targeted entrance directly on the visible shared battlefield before the rival's dispatched wave. Uses the precise real gate coordinate and connected first road step, follows zoom/camera, culls off-screen markers, clears queued badge on real wave start. The minimap also distinguishes actual live dispatched enemy dots without inventing rival positions. Actual Classic 2v2 and 4v4 private network fixtures verify real paid enemy gate projection, zoom to same real gate, badge disappears on actual Scout spawn, true live map marker. Separate minimap, terrain/pinch mapping, real actor and offline shared tests PASS. Installed diagnostic is emitted only by actual visible badge draw, not a network assertion alone.

V1408: Ember Exchange send drawer now shows the true marginal income increase after the existing 60G cap, instead of promising the full nominal amount near the cap. Shows explicit cap or final-wave/no-payout labels and number of eligible future successful non-final clears; tooltip gives only a maximum additional in-game gold amount conditional on actual clears, not a guaranteed return or real currency. No mechanic, price, authority or balance changes. Actual full 2v2/4v4 six-wave draws verify 12G scout ×4 eligible clears, near-cap Hound limited to 12 not20 ×2, saturated zero and last-wave zero potential; real final 192 earned unchanged. Native economy drawer/viewport and full two/four-player outcomes, old Classic source regression PASS.

V1409: next exact installed Ember Exchange scenario also waits on true queued rival G1+1 HUD warning AND actual camera-visible gate badge draw, captures it before sending or ready, then checks real visible Hound +20G/W offer and four eligible payouts, actual rival Scout live-warning, original economic receipts/income, exact final illustrated debrief and copy action. New Android diagnostic derives only from actual visible native card and send-info label text; no fabricated marker. Native actual offline economy two/four-player six-wave result, controls/viewport and backup regression PASS; Python fixture syntax PASS. Exact APK identity version follows.

V1410: exact next Android tactical Tower Wars/Ember Exchange milestone carrying V1406–V1409 real gate warnings, direct native board badge and live dispatched minimap marker, honest bounded marginal income previews, actual installed private economy gate/wave/offer checks and prior illustrated recap. Exact versionCode1410 / 1.4.10-native-test, 44 jobs including APK, 41 installed scenarios, 19 wrappers; identity5/5, YAML/Python/wrapper checks PASS. Exact full 703 source and whole Android workflow required, do not publish over a pending V1405 result.

V1411: corrected a genuine V1405 installed fixture regression, not an art/gameplay change. The old broad version text replacement accidentally changed actual 1402×1122 original Moonbridge/Thunderforge/Clockwork texture dimensions to package code 1405 (and staged V1410 repeated it). V1405 Android Moonbridge actual log explicitly shows 1402 1122; six affected exact scenario assertions restored to correct dimensions. Added reusable scoped version migration script, replacing only literal explicit identity tokens, and Python gate verifies every genuine original arena marker separately from version identity. Seven identity regression tests (incl. deliberately corrupted dimension and scoped roll preserving unrelated 1402 number) PASS; Python AST, dynamic wrapper and YAML 44 jobs PASS. V1411 exact package version 1411 / 1.4.11-native-test; all original V1410 game source/scenes/art and Godot smoke tests remain byte-identical. Exact whole Android gate required; V1405 withheld despite actual new Ember recap job PASS. Do not confuse package identity with original asset pixel measurements.

V1412: new isolated original Rune Fusion custom ruleset foundation. Seeded eight-wave draft remains real, but direct upgrades are disabled; two adjacent identical paid same-tier guardians merge into one higher tier at the chosen anchor, free the donor pad, preserve the sum of invested gold and ordinary 60% resale, no free gold, no wave-phase merging, no mixed-type/diagonal/max-tier merges. More constrained placement capacity (16 Story/12 Heroic), 650 starting in-game gold. Original Rune Draft and ranked rules remain unchanged. Actual two/four paid guardian tier-II/III fusion and refund, freed pad, failure gates, legal combat clear PASS. Actual full seeded eight-wave Story 15/15,70 KOs,7 fusions; Heroic 10/10,86 KOs,6 fusions, real tier III, unprepared Heroic lost at wave 3; old Draft Story/Heroic exact regressions PASS. Model not yet exposed as UI or records; next versions add touch selection, visuals, independent records and real Android proof. No paid randomness, public network or reward money.

V1413: Rune Fusion has independent Story/Heroic offline achievement keys, actual best wave/shrine/KOs, completion time and most successful fusions, compatible with prior custom record schema and journal backup. Real Fusion runs cannot accidentally award normal Rune Draft or its UTC daily records (even a real run with exact valid UTC day seed), and unfinished/duplicate outcomes refused. Actual legal Story and Heroic wins, actual Heroic loss, exact record coherent best and fusion count, checked backup restore and invalid negative-fusion rejection, journal actual displayed Most fusions, unchanged normal/daily and campaign data PASS. Existing custom-record and daily Draft source regression PASS. No private/ranked or real rewards.

V1414: actual native Rune Fusion is playable from the existing Rune Draft screen without crowding Custom Games. Switch Classic/Fusion and two difficulties; the real Fusion model and independent record apply, private duel hidden/disabled and today's seed reproducible but not falsely credited as a normal daily run. During build the Upgrade action becomes Fuse with next tier icon; choose a real anchor, confirm a highlighted matching adjacent donor, or cancel. Invalid taps cannot spend, merge or start wave; real fusion frees paid donor slot, gold unchanged, actual tier visible. HUD shows forged count/capacity, result debrief uses distinct Fusion identity and record. Actual native touch complete eight waves, seven real fusion merges, 15/15 shrine, separate record/campaign untouched; viewport and cancel assertions PASS. Existing Classic Story/Heroic/UTC daily actual eight-wave lobby regressions PASS, original private duel unchanged. Further distinct visual polish and Android evidence follow.

V1415: real Rune Fusion merge now produces a native gold energy transfer from the actual consumed guardian pad to the actual surviving anchor, contact burst, expanding sparks and the true resulting tier seal; three actual draw phases, camera-aware and retains unseen first frame against a slow renderer. Only a successful legal fusion creates a new presentation event; visual copy never changes gold, attack stats or simulation. Native touch test checks exact donor/anchor/tier/serial, no aging before first rendered pose, real expiration with unchanged gold, and completes all eight waves with real fusions. Normal Draft still fully passes Story/Heroic and UTC daily. No music added.

V1416: original distinct gold-and-teal celestial forge floor illustration for Rune Fusion (actual original 1586×992 source PNG; separate 4096×2562 enlarged derivative, not native 4K; optimized 1536×961 runtime WebP and lossy .99 imported ~508 KiB). Actual selectable mode and native battle terrain switch to the Rune Fusion art; original purple Draft floor and online mode unchanged. Exact native UI full eight-wave fusion variant, real paid merges and separate record, art resource and same actual routes validated; original Classic and Draft artwork regressions PASS. Distinct tactical route follows separately, not a baked picture.

V1417: Rune Fusion receives its own real 33-cell connected winding route, longer than original Runeforge Draft, with different bends/entrance-to-shrine geometry and actual build cells; Story enemy scale1.15, Heroic scale2.18 and speed1.32, preserving tighter 16/12 guardian capacity and true eight waves. No original Draft or private match map mutation. Exact connected unique terrain, route cells reject placement, actual legal full Story 15/15/70 KOs/8 fusions/tier III, Heroic 10/10/86 KOs/6 fusions/tier III, unprepared Heroic defeat wave3, existing normal Draft same old results. Actual native touch full new route 15/15 and 8 real fusions, art/tier/record/source backup regressions PASS.

V1418: real Fusion-specific placement guidance now favors useful adjacent same-family tier-I donors when choosing a free legal pad, while retaining actual route coverage and resource checks; selection explains genuine matching neighbors rather than generic upgrade. Android diagnostic reports actual Fusion art/import/route length, real matching pair from visible camera cells, actual arm anchor and a complete build-generation marker with paid guardian count, current gold and real merge count. Actual eligible donors are printed only after actual arm. Existing recommendations for normal Draft unchanged. Native full eight-wave Fusion with eight actual merges, real touch/cancel, visuals and record PASS. Prepares a separate installed full variant scenario, not simulated touches.

V1419: exact next installed independent Rune Fusion scenario uses the actual native mode switch, seed 738, genuine 33-cell 1536×961 painted board, real paid recommended placements, validated current same-tier pair and real donor touch, all three actual energy/contact/recovery draw phases, no gold change, all eight real seeded guardian choices and combat rounds with actual spell touches and boss art, separate earned offline result. A video begins on the genuine first fusion action; actual phase screenshots captured, no synthetic images. Current complete-generation parser rejects stale/incomplete/mismatched pair markers, 5/5 parser regressions and Python syntax PASS. Exact fixture not run on Android yet; next milestone adds actual job/identity gate.

V1420: exact milestone for the new original eight-wave Rune Fusion mode, real paid adjacent combinations, independent records, native visual effects and distinctive original 33-cell battlefield. Adds one installed Android scenario (45 jobs including APK, 44 Android checks; 42 exact scenarios and 19 wrappers). Scoped identity roller preserves actual original arena dimensions, new 5/5 Fusion current-generation parser and existing identity7/7, YAML and Python syntax PASS. APK texture gate requires actual imported optimized Fusion board and rejects source/master; exact versionCode1420 / 1.4.20-native-test. Requires all 706 source tests and entire Android validation before delivery. Keep prior V1411 run isolated.

V1421: Ember Exchange personal bests now use the same six-wave constant as the real mode, instead of the old eight-wave bound. Actual offline 2v2 defeat at 6/6 and 4v4 victory at 6/6 now keep separate legitimate result records; the winning full match saves its real 4764 combat ticks (158.8s), while the defeat saves no fastest win. Legacy honest six-wave records with no time stay valid; impossible seven-wave records rejected. Journal shows actual 6/6 and fastest real full win where earned, exact reload/export/import and alternate slower-win preservation. Five isolated source regressions passed (actual Ember practice, symmetric 2v2/4v4, journal, custom records, Rune Fusion touch); no campaign or ranked changes.

V1422: actual Rune Fusion preparation gains a tactical coverage preview before consuming a guardian. Pure legal-pair selector computes present union of the two real ranges and the actual next-tier surviving anchor range, sampling the connected route cells only (never promising damage). Native teal next-range ring, gained teal dots and lost orange rings when exactly one donor is eligible; multiple legal donors show only anchor range and count, no falsely specific pair. Cancel or invalid donor does not spend gold, change towers or record a fusion. Actual pure comparison on a real paid pair (4 route cells to 2: one gained near entrance, three lost along north bend), exact resulting range after legal fusion; native touch full eight-wave Story 15/15 with eight merges, Story/Heroic actual model wins and ordinary Draft including daily pass. No balance changes.

V1423: custom mode discovery improved without adding first-page clutter or another menu row. Rune Draft and Rune Fusion are now two explicit side-by-side native selection buttons, single active choice, same original variant art and truthful offline/private labels. Returning to Classic restores its private duel and normal upgrades; repeated selection is idempotent. Custom menu advertises the eight mode families plus variants, shows actual separate Draft/Fusion bests, names Ember Exchange and includes both Classic/economy plays with clearly earned in-game gold sends instead of ambiguous “paid waves.” SOLO/TEAM feature guidance names the real variants. Five focused source checks PASS: all filter controls fit, actual custom journal, native Fusion full win/cancel/range, classic Story/Heroic/daily and real Ember 2v2/4v4 results. No first-page clutter, campaign/ranked changes or real payments.

V1424: actual visible Rune Fusion coverage ring emits a scoped debug Android proof only after a real camera-visible anchor draw, with tier, donor count and pair route counts (multi-donor counts unknown, no fabricated data). Separate debug Android journal evidence reports the actual visible earned Fusion row after layout, with saved waves, merges and wins. Real native touch fixture now proceeds from legal 15/15 eight-wave victory through the actual Back, updated Fusion 8/8 card, Personal Bests and the exact visible row with earned merges, verifying no campaign change. Journal and full Fusion source checks PASS. No production telemetry or new external service; exact installed verification follows.

V1425: next exact Android milestone for the more discoverable Classic/Fusion and Ember Exchange custom variants, true six-wave economy personal bests, and real pre-merge coverage tradeoffs. Exact versionCode1425 / 1.4.25-native-test, 42 scenarios and 19 wrappers, 45 jobs (APK plus 44 Android validations). Existing exact installed full Fusion scenario now waits for actual next-tier range draw and real donor count, captures actual coverage preview before touch, verifies resulting exact tier and then after true win uses native Back/Personal Bests to verify the actual visible earned journal row and capture screenshot. Scoped version roll preserves unrelated arena dimensions. Identity 7/7, Fusion generation parser 5/5, Python AST, YAML and all shell syntax PASS. Requires full exact 706 source tests and entire Android run; do not update branch until V1420 verified or deterministic failure resolved.

V1426: retained the exact V1425 tactical preview, native journal, menu and production gameplay verified by all 706 source checks (zero failures). The V1420 older installed observer job recorded genuine eligibility after own shrine defeat but the genuine 2v2 result arrived before the badge. Only the independent development opponent fixture now uses its normal remaining preparation countdown to keep a real allied field available for slower Android runs; it places/updates only legal new pads and avoids duplicate Thunder at wave3. No game timer, authority, scores, network permissions or production source changed. Independent real local server/clients verified the new fixture in 2v2 and 4v4: actual human destroyed in wave2, authenticated read-only observation, actual projectile, 4v4 next ally and return to own field, real final team result; all peers completed, ordinary countdown windows 318/540 ticks, no injected ticks/state. Exact next versionCode1426 / 1.4.26-native-test with scoped identity roll, 42 scenarios, 19 wrappers, 45 jobs (44 Android). Syntax/identity 7/7 and Fusion parser 5/5 pass. V1425 full source proof applies to unchanged actual game and source tests; exact native CI repeats full 706 and all installed jobs before delivery.

V1427: original Astral Spire portrait Rune Fusion board implemented as a second actual logical map, preserving Runeforge 16×10/33-cell original. New 10×16 portrait field has 41 connected unique winding road cells, real top entrance and bottom shrine, reserved void/battlement perimeter cells blocked from real placement, independent Story/Heroic scale and speed (1.36/2.42 and 1.04/1.36), same legal paid merges and slot cap. Distinct separate personal record keys and journal captions, prior Fusion and normal Draft records unaffected. Actual source simulation: Story seed738 8/8 15/15 70 KOs 6 legal fusions tier III; Heroic seed972 8/8 10/10 86 KOs 7 legal fusions tier III; unprepared Heroic defeats at wave3. Exact valid backup roundtrip and original 33-cell Story/Heroic results unchanged. Focused five model/records/journal tests PASS. Native map selection and original art integration follow; no playable APK claim yet.

V1428: original portrait Astral Spire art integrated into real native Fusion map choice. Original generated 992×1586 PNG preserved; enlarged 2562×4096 master is not native 4K; optimized 961×1536 WebP, Godot .99 lossy texture ~469 KiB. Moonlit violet/silver celestial battlements and actual top/bottom entrances, route painted by native grid not baked art. Fusion shows two actual map choices only inside that selection, original Runeforge default remains, Classic hides map selection and retains its private duel. Actual portrait board occupies at least 90% of available height, 10×16 real touch coordinates map round-trip, invalid void edge cannot build. Native seeded full Story 8/8,15/15 and 6 genuine paid fusions, same independent Astral Spire saved result and journal after Back; baseline original Fusion eight merges, standard Draft Story/Heroic/daily and journal all pass. Art source and master excluded from mobile package by existing export rules, optimized texture only. Exact installed milestone to follow after preceding Android validation.

V1429: portrait Astral Spire exposes exact installed-check evidence from the actual native camera and imported art, not the declared phone resolution. The visible overview board must fit the active arena rectangle and occupy at least 90% of its height; actual board/view dimensions and 41 connected cells emitted only for genuine portrait overview in Android debug build. Source native touch checks exact 10:16 ratio, overview evidence absent while zoomed and restored after return, all actual cell round-trips and six paid fusions/8-wave 15/15 clear unchanged. Original landscape Fusion run passes. Exact installed portrait scenario will verify the full real new variant and journal, with no changes to actual simulation/monetization.

V1430: exact standalone native Android milestone for original Astral Spire portrait map. Adds separately installed eight-wave scenario from actual native map button, authentic 961×1536 texture and 41-cell connected route, real active-camera view at least 90% available height, true paid merges/coverage/three actual animation phases, actual boss and spell touches, earned separate win and visible journal after native Back. Previous original Runeforge and all prior scenarios retained. APK gate now includes actual imported portrait texture and excludes source/master. Scoped identity 1430 / 1.4.30-native-test, 43 scenarios, 19 wrappers, 46 jobs (45 installed Android validations). New portrait and original Fusion dimensions protected independently from identity roller; Python identity 8/8, current generation parser 5/5, AST/YAML/bash checks pass. Requires all 708 exact native source tests and entire Android run green before delivery. Keep previously verified V1426 and earlier runs intact.

V1431 (CI-only, retains exact V1430 Android package identity): V1426 native APK source passed all 706 tests; separate unchanged historical Mobile Chromium compatibility job exhausted its 12-minute runner limit during V420 import (started 18:18:10, canceled 18:30:26; no compatibility assertion failure, separate regression success). Increase that job's bounded timeout to 18 minutes, keeping all existing tests, trigger, app code and browser behavior unchanged. This prevents premature cancellation on slow runners without hiding a real test failure or changing the original browser app. Exact V1430 game/source tests are byte-identical and passed 708/708 locally before this CI-only adjustment; new native workflow repeats them.

V1432: Astral Spire gains four actual tactical rune pads, not decorative baked bonuses. Two Astral Wells apply +10% genuine tower range, two Swift Runes apply a 10% shorter actual attack interval through the base combat engine. Original Runeforge and all other modes unchanged. Native terrain draws original teal targeting rings and violet hourglass markers directly under the real cells; selecting shows precise effect, building uses earned gold as usual, and actual Fusion next-tier range automatically accounts for the surviving anchor. Placement guidance on this portrait map now accounts for actual range and interval, rather than ignoring rune effects. Pure actual four legal purchases verify each multiplier, no effect in Runeforge. Full original model Story/Heroic and unprepared Heroic loss still pass; native actual recommended-placement touch run now achieves 8/8 and 15/15 with 8 real fusions; prior normal Fusion/Draft Story/Heroic/daily regression all pass. No production change to competitive PvP or monetization.

V1433: real portrait rune pad rendering and paid construction evidence prepared for later exact Android milestone. Debug Android evidence is emitted only after a visible true terrain marker draw or successful legal guardian purchase, and includes actual map cell, kind, earned gold remaining and genuine range/interval multiplier. Full actual native touch, using the real recommended-cell function, placed all four marked pads: Swift Exorcist (6,12) 495G, Range Spirit (6,7) 370G, Swift Blade (3,10) 300G, Range Nova (2,4) 22G; genuine 8/8 15/15 with 8 paid fusions. Both rune families verified twice each, exact pad modifiers and separate saved run, no artificial setup or paid randomness. V1430 published package remains separate pending prior validation.

V1434: Starbound Sentinel, an original local-only Astral Spire elite, now actually replaces one shield enemy in each of waves 3, 5 and 7. Real stats (HP124, shield68, armor12%, speed.94, bounty38), existing damage/armor/shield rules, plus exactly one 45%-of-original-shield renewal when wounded to 55% HP and shield broken, without reviving or applying to other enemies. This is not a new global catalog/ranked enemy. Actual legal full Story/Heroic games each spawned three true Sentinels and triggered exactly three real renewals, all eight waves still won with 15/15 and 10/10 respectively; weak Heroic still loses wave3. Original Runeforge and caller catalog proven unchanged. New original animated sprite and true recharge effects are in next artwork/render integration; not delivered until complete.

V1435: original Starbound Sentinel celestial construct animated in real Astral Spire combat. Original 1312×1199 transparent four-pose sheet retained, enlarged 4096×3743 derivative (not native 4K); four genuine distinct walk silhouettes cropped and aligned to same ground anchor, optimized 768×768 runtime WebP frames (.99 imports ~160–185 KiB). Actual progress drives four real walking frames, forces no animation when stationary, local/spire-only prewarm when the real wave draft includes the elite. Real one-time shield renewal renders original violet double-ring/star burst and triggers existing original spell sound; player warned at map choice and relevant actual draft. Full native touch proof checks all four actual moving frame resources and distinct image hashes, true recharge FX, three spawned/three renewals, all four actual tactical rune purchases, eight-wave 15/15 victory and separate journal. Model Story/Heroic pass and original Fusion/classic Story/Heroic/daily regressions pass. Original art source and enlarged derivative preserved, no paid assets or protected IP.

V1436: next exact native Android milestone for all four visible Astral Spire rune pads, verified genuine paid construction on both rune families, and the original four walking poses plus real bounded shield renewal of Starbound Sentinels. Exact installed portrait scenario captures live actual elite and renewal, validates all four draw poses, three sentinels and at least one actual renewal (directly destroyed sentinels need not renew), both legal paid rune modifiers and the true final separate record. Source true full run built all four pads and achieved three genuine renewals. APK gate requires all four optimized 768px imported frames and excludes original/master. Identity versionCode1436 / 1.4.36-native-test, 43 scenarios, 19 wrappers, 46 jobs (45 installed Android checks). Original map dimensions protected, Python identity8/8, Fusion parser5/5, AST/YAML/bash pass. Requires exact full 708 source tests and entire Android workflow; V1430 remains separate in-flight prior milestone.

V1437: Grand Ember Exchange model, a larger actual 4v4 economy variant, separate from the standard six-wave 21×21 Ember Exchange. Genuine 27×27 board (729 actual cells), four unique 24-cell rotated winding paths sharing only central shrine, 8 increasingly demanding waves including two final sovereigns, 40 shrine HP, per-player resources/ownership and exact compensated send-income cap preserved. Same legal earned-gold dispatch to actual chosen gate, up to two per seat per wave, distinct ruleset and arena result. Real eight-seat simulation on opposing shared maps: both fully clear 8/8, 40/40,250 KOs, seven legal opposing sends each, 240 earned gold per investing player, true draw. An unprepared four-blade team loses wave2. Original 2v2/4v4 default map, wave rules and caller catalog unchanged. Actual projection, wire, local UI and network integration still follow; model-only, not a delivered APK.

V1438: Grand Ember Exchange actual geometry, snapshot and final result validation now recognize only the distinct 27×27, four-player-per-team, eight-wave ruleset, bounded 900-second game tick limit, earned-income cap and legitimate send counts. Old normal Grand/Marathon, classic Wars and six-wave Ember rules remain separate. Real eight-seat source model validates authoritative frame at each actual wave boundary and terminal result (8/8,40/40,250 KO each, true draw and 240G paid each investing player); rejects old map name/dimensions, wrong wave count or mode, missing send state, invalid income cap, wrong arena result and oversized income. Original 2v2/4v4 strict wire with 26 malformed mutations each, ordinary economy 2v2/4v4, actual Grand shared board/lobby and Marathon match/lobby seven focused regressions PASS. Native offline entry, original art and local room integration still follow.

V1439: Grand Ember Exchange gets genuine offline AI rehearsal in the independent Tower Wars practice client (not an exposed public queue). Real eight-seat simulation with personal gold, actual paid send at gate4, incoming real AI units, actual earned payouts and independent 8-wave personal best/backup key. Proof: 8/8 waves each,40/40 shrine, 271 vs265 KOs, real clear-time defeat 9153 vs8670 combat ticks (22 vs28 real sends), correctly no fastest-win award for a defeat. Actual record restored exactly, six-wave economy and Grand shared record untouched, then real standard economy selection returns to the 6-wave 21×21 map. Four previous regressions custom records/journal, regular 2v2/4v4 economy and actual Grand model all pass. Native user-visible mode button, art and installed/network proof still to come.

V1440: user-visible real Grand Ember Exchange offline mode integrated, original ornate infernal citadel floor and actual map. Original generated 1254×1254 PNG retained, enlarged 4096×4096 derivative not native 4K, optimized 1536×1536 WebP .99 imported ~686 KiB, actual four gate/route geometry rendered natively. Separate 4v4/27×27/8-wave direct choice in Tower Wars without changing existing Classic and Ember choices or exposing unimplemented private network entry. Actual native touch buys guardians, sends Hound to gate4/Scout to gate1, sees incoming real AI and earned income, six possible subsequent payouts, true full 8/8 on 40/40 lives with 271 vs266 KOs, 23 vs28 sends and actual clear-time defeat; direct actual debrief and separate Grand personal record, backup roundtrip, exact replay even when next selection was Classic, all controls within viewport. Existing standard economy 2v2/4v4, Grand shared and journal regressions PASS. Private invite rooms and full exact Android test will follow.

V1441: real invite-only Grand Ember Exchange private-room protocol and separate explicit capability negotiation, without changing old standard, Grand/Marathon or six-wave economy clients. Actual authenticated server creates true 729-cell four-player-team match only when all eight clients opt in, old economy-capable client without new capability rejected, no queue/ranked bypass, exact room/seat/variant handshake, valid state/result, and genuine reconnect retaining own command sequence and gold; actual local eight independent WebSocket clients completed all eight waves, 40/40 each, 244 KOs each, real paid directed send per side,72G genuinely earned, same true unranked draw. Old economy 2v2/4v4, private room and Marathon network regressions pass. JSON number test corrected to compare exact integer extent (27.0 from wire). This genuinely longer proof took 105s with concurrent source tests; specific bounded CI test timeout180s, all other tests retain120s and assertions unchanged. Native room chooser art/UI follow.

V1442: native Grand Ember Exchange invite-room host control added only for the explicitly advertised new local capability, along with original warm citadel art, actual room capacity/8 members, team choice, host-only start, true 27×27 active board and 0/8 wave HUD. Real native UI host and seven independently authenticated local clients changed explicit teams, filled eight slots, started actual authoritative match and bought a real Spirit Archer by native touch for 125 earned gold. Exact old six-wave Ember and Grand Marathon room UI regressions and Grand offline full eight-wave UI pass. Debug-only actual capacity/art/board markers prepared for installed proof. No public server, no production payments.

V1443: independent real-time Grand Ember private-room CI peers now negotiate the exact larger mode and upgrade/build one genuinely affordable guardian in each later preparation. Actual wall-clock loopback server plus eight real authenticated clients (host probe reproduces planned Android four paid placements, Hound/Scout at selected gates, later fifth/anchor upgrades) finished both full 8/8 waves,40/40HP,244 vs245KO, actual team combat times 7290 vs7298 ticks, true victory by clear time, 2 vs1 paid sends, 192G earned personal income, all seven peers reported same result. No injected model time, gold or outcome, no public server. True visible native Grand UI upgrade/gold/art diagnostics prepared for later installed Android touch. Native Grand room, old economy room, full Grand offline UI tests pass. Original Classic and standard economy CI peer behavior unchanged.

V1444: V1436 actual installed Spire scenario exposed a real mobile layout interaction: choosing a special rune produced a two-line message, moving BUILD upward after the old Android fixture captured its coordinate (actual screenshot showed legal selected Swift Rune, 650G, enabled BUILD, no purchase). Reserve fixed two-line caption height so the real touch control no longer jumps under the thumb, and report a fresh actual post-layout enabled build target for the exact wave/count/gold/selected cell on Android debug builds. Native test now clicks the original visible BUILD button center using real root input after every actual map selection, validates the button still encloses that center, and completes all eight waves with 15/15, all four real rune purchases, eight fusions and three Sentinel renewals. Original Fusion, classic Story/Heroic/daily still pass. Deterministic installed scenario will be corrected, not blindly retried; no user save, game balance or monetization change.

V1445: exact next native Android milestone combines corrected stable post-selection BUILD target in both Rune Fusion variants with true larger Grand Ember Exchange local offline/private 4v4. New independently installed scenario uses one actual Android emulator and seven separately authenticated local clients, actual Grand invitation/art/8/8 room, paid touch placements, camera and genuine rival gate raid, real Hound/Scout paid dispatch, 6 possible income payouts, actual later affordable fifth guardian and real selected upgrade, eight real waves/40HP shared result as proven in wall-clock local probe, actual 192G personal earned income and copied debrief. APK gate includes actual 1536px original Grand imported texture and excludes source/master. New scoped Android identity versionCode1445 / 1.4.45-native-test, 44 scenarios, 20 wrappers, 47 jobs incl APK (46 Android), 713 exact source scenarios expected (five additional real Grand proofs). Existing Spire tactical pads and Starbound Sentinel installed test now taps actual post-layout legal BUILD coordinates after each real selection, with stable two-line area; deterministic prior failed installed fixture not retried. Identity8/8, Fusion parser5/5, AST/YAML and shell checks PASS. Needs full exact source and entire native Android run green before delivery. No public network or production assets beyond the original game.

V1446: real tactical map selection preview for classic Rune Draft, Runeforge Fusion and Astral Spire. Exact same 27/33/41 connected model cells, directional arrows, portal and sanctuary endpoints over complete aspect-centered original art. The four actual Astral pads show distinct teal range and violet attack-interval marks; the intro describes the real +10% range and −10% interval. The preview is noninteractive, redraws on selection/layout only, never constructs/mutates a live battle or changes campaign. New focused source smoke verifies all three maps, both difficulties, route-cell projection, actual pad legality, visible controls and unchanged campaign; full classic, Fusion and Spire lobby scenarios individually passed. Android debug-only evidence is emitted from the actual draw path after layout. No new public networking or paid content.

V1447: compact route dimensions/count and wave count on each real custom selection. Draft instructions explicitly state the choice of one of three cards. The three existing installed Draft, Fusion and Astral Spire proofs now require actual pre-battle draw-path evidence with exact 27/33/41 cell counts, correct art aspect, and exactly two range/two swift markers only on Spire; they capture actual selection screenshots and retain all prior battle assertions. Python AST for all three passed; native source preview plus three full lobby scenarios individually passed, including 8/8 15 shrine and eight actual fusions in each Fusion variant. Exact V1445 remains separately running Android CI.

V1448: native Grand Ember Exchange private room displays exact four colored approaches, 24 cells each, to one common sanctuary with original illustrated background, 729-cell/8-wave game identity and no added menu step. A pure static route generator is shared with the existing real board; no alternate simulation or fake paths. The real eight-client lobby source test verifies exact equality against model routes, actual room art, projected points inside the preview, all eight seats and paid native board interaction. All four full Grand source scenarios passed (model eight-wave 40/40 symmetric, offline true eight-wave with separate record, eight actual authenticated clients with reconnect and paid sends/earned income, eight-seat lobby actual touch). The installed Grand fixture now requires actual rendered room preview geometry before the actual 8/8 host starts. No public hosting.

V1449: menu launch now has a pure visible native current-action geometry function, identifying exact map, difficulty and connected cell count. The existing three installed custom game tests await the matching post-layout launch coordinates instead of stale generic PLAY markers. Source preview proof dispatches a real root mouse press/release to the actual final Story/Heroic selection controls' Play center and verifies the resulting exact heroic classic board, 27 connected cells, no live selection target thereafter and no campaign mutation. Source and three modified installed Python AST checks passed.

V1450: exact Android milestone for the custom tactical map selection previews (classic 27, Fusion 33, Spire 41 exact connected cells and 4 real runes), current native launch geometry, and the Grand Ember 4v4 private lobby overview (729 cells, four actual 24-cell routes to one shrine). All existing genuine installed battle assertions retained, with actual preview draw verification and screenshots in the existing four jobs. Scoped Android identity versionCode1450 / 1.4.50-native-test, 44 scenarios, 20 wrappers, 47 native jobs including APK (46 Android checks), 714 exact source scenarios expected. Identity 8/8, all 44 Python ASTs, workflow YAML and wrapper shell syntax passed. Exact source and full Android validation required before delivery. Previous V1445 validation running separately; no public hosting or real purchases.

V1451: true Maze TD tactical route-difference overlay on the actual prospective BFS route, without placing a tower or changing the live route. Retained edges remain faint gold, discarded real edges have coral crossbars, and actual new traversable edges use teal directional arrows, all on the same camera projection. Pure canonical edge comparison handles reversed geometry and unchanged/invalid candidates, caches per actual route revision, and clears on purchase/wave. Source geometry proof actual Story/Heroic legal detour, unchanged gold before purchase, correct paid result; both full native Story/Heroic lobby victories individually passed in an isolated copy of exact V1450. Android draw-only evidence for new, removed and retained real edges prepared. No difficulty, catalogue, or campaign changes.

V1452: Maze preparation shows the selected real level-one guardian's nominal attack radius and candidate route cell centers in range, drawn as gold perimeter and contact dots, recalculated only when route/selection/kind changes. Range comes from authoritative battle guardian_range (including real terrain multiplier); it is a visual planning estimate, not guaranteed damage or a change of combat. Compact +/− route length and teal/red edge legend, with stable two-line caption and route header. New source UI scenario verifies all edge memberships, Blade/Spirit actual coverage, prior gold/route unchanged, actual stable native root mouse purchase and invalid fixed gate in both Story/Heroic, exact campaign backup preserved. Focused source proof passed in isolated copy. Real installed rendering evidence prepared.

V1453: actual current Maze BUILD target identifies exact revision, tower count, gold, selected guardian/cell and visible enabled post-layout coordinate. Both existing installed Story and Heroic fixtures now await actual rendered edge counts and nominal range dots from the same selection and this fresh target; they capture first Blade and Spirit preview frames and preserve all paid construction, boss-wave, save and animation assertions. Focused source UI root touch and both full five/eight-wave lobbies passed; both modified Python ASTs passed. No simulated Android result.

V1454: Maze preview separates legal route availability from actual purchase affordability and capacity. The enabled build action now follows the same real model conditions as placement; a full guardian limit or actual missing gold is explained while the valid route and range preview remain available. Native UI source tests in both difficulties use real paid guardians until actual remaining gold is insufficient, test an explicitly reduced isolated capacity boundary with the original limit restored, verify disabled fresh touch target, range/route visibility and unchanged campaign. Exact isolated proof passed. No real economy, price, capacity or progression changes.

V1455: exact corrective Android milestone. V1445 real Grand Ember 4v4 installed evidence passed (one actual Android-14 emulator + seven distinct authenticated peers, 27×27, all eight waves with 40/40, 244 vs 245 KOs, victory on measured clear time, actual 192G earned and paid Hound/Scout). V1445 is withheld: exact Astral Spire installed job reached wave 7/8 preparation, 16 guardians, 559G, six fusions and showed original animated Sentinel recharge, but stale pre-draft anchor (294,554) was used after choosing Frost expanded the native portrait board and moved actual anchor to (283,467). The new actual debug evidence group is generation- and drafted-choice-scoped after two layout frames, rejects incomplete or pre-choice groups even when count/gold/fusions are identical, and FUSE must await fresh exact current legal selected anchor action coordinates. Source reproduces the precise installed reflow: wave 7 anchor (3,4), (294,554) -> (282.6562,467.0312); root input to real fresh FUSE actions, four paid rune pads, 8/8 15/15 with eight actual merges, and Runeforge Fusion full 8/8 15/15 with eight merges both passed. Parser 6/6 includes exact historical truncated-log regression; new marker never alters player-facing battle layout or model. Full source V1455 expected 716 scenarios, same 47 native jobs (46 Android), exact signed test identity 1455 / 1.4.55-native-test, 44 scenario ASTs, 20 wrappers, identity8/8 and wrapper shell/YAML checks passed. Includes V1450 map previews and V1451–1454 actual new Maze path/coverage/affordability UI. Do not deliver V1445 or V1455 until whole exact V1455 proof passes; no public hosting, payments or ads.

V1456: actual selected shared-arena guardian attack range ring and colored lane cell-center coverage at native camera coordinates. Both your own and read-only ally towers use the already validated authoritative server snapshot range, including actual paid upgrade, not a guessed level or new protocol field. Unique path cells and per-gate counts are exact geometry estimates, not attack damage; concise selected guardian label and detailed tooltip. Cached projection only recomputes when selected tower identity/owner/level/range/cell changes; zoom merely reprojects. Source full real multi-client 2v2 and 4v4 UI victories with legal paid upgrade and read-only ally inspection passed; genuine eight-client local Grand Ember lobby paid placement, exact server range/coverage and paid tier change passed in an isolated copy of V1455. No extra commands, gold, network service or model change.

V1457: Grand and regular 4v4 installed fixtures require the actual range-and-coverage draw after a real purchased selected Spirit Archer, with exact initial range 2.65, real capture, and in Grand a later genuine funded tier upgrade with larger server range, all previous full battle assertions unchanged. Grand source verifies 500 repeated accepted-row refreshes do not recompute the geometry; actual selected range label leaves the native map rectangle unchanged before/after placement, zoom remains camera-only, and the real paid upgrade reprojects exactly once. Actual eight-client source scenario and both changed Android Python ASTs passed. No claim of installed V1457 yet.

V1458: original deterministic shareable Rune challenge descriptors, e.g. SS1-A-H-738, encode only actual mode (Draft/Runeforge Fusion/Astral Spire), difficulty and bounded seed, with no score/account/network/economy. Existing seed field accepts typed/pasted versioned codes, selects actual map and difficulty without another menu, preserves complete editable text until explicit Play, and rejects malformed/overflow seeds rather than launching another run. Manual mode/difficulty choices preserve the seed while clearing imported-code status. Actual source tests cover all six variants and boundary seeds, invalid private/play rejection, incremental character-by-character entry, actual native root touch into deterministic Heroic Spire (same seeded offers and 41-cell model), no changed campaign. Original map selection and full seeded Story/Heroic/daily lobby scenarios passed. No public matchmaking or automatic sharing.

V1459: actual seeded custom result card now displays its validated challenge code, includes it in Copy Result text and offers an explicit Copy Code button beside the result (clipboard only, no automatic publication). The copy exactly reproduces the played mode/difficulty/seed but does not encode or trust a score. Actual native root click after real eight-wave victories in both Runeforge Fusion and Astral Spire verified correct code and button confirmation; original Crownbreaker six-boss and Elemental Covenant ten-wave debrief/copy behavior and seeded challenge import source tests passed. Existing actual installed Spire fixture now enters SS1-A-S-738 through real Android text input before native play and checks loaded map, and all three installed seeded fixtures require genuine Copy Code touch and marker after actual victory, with existing battle/record assertions retained. Three Python ASTs passed; Android proof awaits later exact milestone.

V1460: next exact Android candidate combining actual shared guardian server range/route coverage (paid initial placement, real tier upgrade, read-only ally inspection, cached and camera-only layout) and deterministic local Rune challenge descriptors with actual native typed import and victory-card Copy Code. Existing V1455 post-draft corrective proof and all gameplay/backup/installed assertions retained. Identity V1460 1.4.60-native-test / com.shadow.siege.nativev1460test, 44 versioned scenarios, 20 wrappers and 47 native jobs including APK (46 Android), expected 717 source scenarios. Scoped identity8/8, AST44/YAML/shell PASS, new source focused tests individually passed. V1455 full suite remains separately in progress; no intermediate promotion and no user delivery until exact release checks. Clipboard is local only, no public matchmaking/automatic publication.

V1461: original painted stone road surfaces replace the flat blue shared/custom battlefield route strips. Existing original 1024×1024 material textures only, with narrow actual connected segment/joint polygons, warm edging, map-space repeating UVs invariant under pan/zoom, and a cached mesh of unique true route geometry. Shared Grand Ember actual 92 edges / 93 joints, no extra roads/collision, and actual paid Maze reroute recomputes once. New source geometry/material test and complete Grand room, Maze route/cost, and eight-wave Astral Spire source lobbies passed in isolated exact-V1460 copy. No game model or source edition change, no claim of new native 4K source. Actual installed artwork proof pending.

V1462: arena-specific original material/color direction for twelve real illustrated boards: obsidian ember for Grand/Ember/Fusion and Heroic Maze, cool stone for Convergence and violet/silver draft/Spire, jade in Elemental Covenant, tidal stone in Echo Gate and Abyssal, warm original stone in Story Labyrinth and Crown sanctum. Each keeps the actual connected corridor geometry and original illustrated floor, with distinct trim and tint, no fake terrain or source master inflation. Source tests verify all twelve art-specific texture paths and palettes, 1024px material and unchanged cached geometry when only art changes, genuine full Runeforge Fusion and Heroic Maze victories. No installed claim yet.

V1463: legible colored directional inlays with dark outline derived from actual next connected route edge, cached with the same real mesh. Twenty-eight genuine Grand directional guides on four routes; thirteen on actual 41-cell Astral Spire; no fictitious road shortcuts. New existing installed Grand/Spire/Fusion/Maze Story and Heroic fixtures require actual stone render path and expected dimensions/edge counts on real installed board; Maze verifies the actual post-paid reroute material count, Grand/Spire/Fusion verify real direction-guide draw. Five Python AST proofs passed; exact focused source geometry, genuine eight-client Grand room and actual full Spire 8/8 15/15 with eight fusions passed. Retains all original combat/save assertions. No device proof until next exact Android milestone.

V1464: original 768px portal and shrine identities now follow the real illustrated custom/shared arena: Ember's fire gates and amber crystal, Astral Spire's icy portal/shrine, Rune Draft's purple mirror, Echo Tide, Crown gold-violet, Heroic Labyrinth ember; Grand Convergence uses four distinct original landmark silhouettes matching its actual four lanes and a neutral clockwork sanctuary. Exact existing assets, actual endpoints, colored route marks and camera only. Source verifies all art-specific materials, actual selected landmarks, Grand four distinct gates and same true 92/93 road geometry, real eight-client room and rune map selection passed. No newly claimed native 4K source.

V1465: luminous queued-wave gate manifestation with two precise expanding rings, split rotating sigil and eight bounded sparks. Presentation entirely driven by actual accepted gate_pulses from authoritative queued spawns, not static gates or fake enemies; pure phase helper maps actual 0.46-second model lifetime, visible markers camera projected from exact lane entrance. Source full genuine 2v2/4v4 shared simulation with original actors, actual arrows, beam, boss and defeats verifies all real gate lanes and three phases; world road proof and full Astral Spire eight-wave also passed. Android real draw marker prepared. No model/time/score mutation.

V1466: real boss arrival emits layered gold shock rings and eight luminous rays behind its original sprite; real shrine breach with positive actual loss shows dual coral/gold ring, bounded fracture sparks and exact lost-lives text, all from accepted event lifetimes. Shared native source real 2/4 matches verify actual gate and boss arrival phases/endpoints, eight-seat weak model real shrine leaks validate exact authoritative loss and location and all three phases; invalid zero-loss event never presents a fake breach. No new damage or score simulation. Source actual tests passed, Android evidence pending.

V1467: exact five installed custom scenarios now additionally require matching real thematic shrine/gate draw (Grand four ember gates, Spire frost, Fusion ember, Story/ Heroic Maze jade/ember), and actual queued gate and boss arrival draw in the Grand and two Fusion battle fixtures. The actual first gate coordinate and real Sovereign manifestation are asserted, previous route material/direction/source gameplay gates preserved. Five Python AST checks passed. Source proof remains real; no invented installed result, no added network service.

V1468: actual shared/custom Prism beam now has bright refracted core and bounded contact sparks; Thunder's real cast and chain-jump event has deterministic layered glowing zigzag between exact accepted origin/target and contact, not a fake second target. Source real paid Prism/Thunder match confirms actual server effect endpoints, lifetime and path shape, rounded-zero expired events ignored. Actual full shared 2v2/4v4 actor sequence and Astral Spire full eight-wave isolated source tests passed. No attack damage/interval/authority changes. Debug actual draw marker prepared.

V1469: shared/custom Glacier strike and Tide pulse render original 768px painted slash/tidal contact assets aligned with actual origin/target, with Tide ring reflecting exact actual model radius and bounded contact shimmer. New source proves four independent actual seeded Rune first-wave paid contacts: Prism seed5, Thunder seed4, Glacier seed8, Tide seed3, exact actual first placement/impact geometry. Full Runeforge Fusion 8/8 source and actual shared Prism/Thunder source tests passed. Existing focused Draft casts installed fixture retains eight individual actual legal guardian pose/contact runs and adds four source-proven paid native first-wave base attacks requiring actual rendered effect markers/screenshots, total twelve; Python AST passed. No new fake attack contacts or native installed claim.

V1470: native visual polish milestone. Original connected stone textures with 12 real arena palettes and four distinct Grand Convergence landmarks, crisp actual lane guides, real queued gate/boss/shrine event effects, genuine Prism/Thunder beam and original Glacier/Tide contact artwork, all in shared/custom renderer without changing accepted wire, true path, paid costs or damage. Current installed proofs retain all previous 46 scenarios and require material/landmarks/direction/gate/boss markers in existing actual Grand/Spire/Fusion and Maze jobs; Draft casts uses twelve paid independent native contacts (eight previous plus four new source-proven). Exact Android V1470 versionCode1470 / 1.4.70-native-test / com.shadow.siege.nativev1470test; 44 versioned scripts, 20 wrappers, 47 jobs including APK (46 Android), 721 expected source scenarios. Scoped identity8/8, Python AST44, YAML and shell checks passed; new targeted native actual model/lobby proofs passed. V1460 full source and V1455 Android validation remain separate. No claim of installed V1470, no actual public service, purchases or fake 4K source.

V1471: zoomed shared 2v2/4v4/Grand build phase draws discreet route-side corner guides on actual free own-sector (seat color) and shared (gold) cells. Candidates come only from the real connected route geometry and accepted occupancy, and are suppressed in overview, combat, read-only guardian inspection, unaffordable/disconnected/pending/paused states or at formation cap. All legal non-highlighted cells remain usable and no guide can issue a command. Source actual 2v2, 4v4 and Grand 27x27 paid placement yielded 23/38/40 visible legal hints, then hid occupied cell; genuine independent local lobby exercised source UI, actual ally read-only and full match end, real Grand eight-user lobby and formation cap passed. 722 expected source scenarios including new test. No installed claim.

V1472: native shared/Grand build-phase gate buttons now show true incoming lane counts from the already accepted authoritative snapshot, with compact next-wave total and explicit per-gate queued/active tooltip; the prior live raid, queued raid and near-shrine warnings keep priority. The total includes scheduled paid enemies exactly once. Source real Grand eight-client lobby compared each gate and compact HUD total to the model; full real Tower Wars 2v2/4v4 verified a genuine paid rival Scout increases the correct lane by exactly one and preserves its raid warning; full offline 2v2/4v4 rehearsal passed. Debug Android marker for actual visible forecast prepared; no installed claim.

V1473: shared-team match HUD now uses the same original ornate art frame and individual gold/shrine/wave icons as campaign, with actual sanctuary health and completed-wave thin meters; health turns coral for actual critical life or current approach threat, without modifying the source state. The icon/meter UI preserves the accessible numeric text and compact one-row layout; no extra browser-like cards or controls. Actual 720×1280 source Grand eight-client lobby verifies three visible distinct icons, original frame, exact initial meters and all controls inside the viewport; full offline 2v2/4v4 checks real life/cleared-wave meter values throughout combat, and full local independent 2v2/4v4 source wins passed. Native Android art and exact value markers prepared, not installed yet.

V1474: actual paid shared-team guardian tier increases now trigger 42 authoritative-tick visual celebrations: original next-tier seal rises, amber ring expands, owner-colored inner ring and six bounded rays fade. Only a matching previously accepted tower ID/owner/cell/kind with increased level can trigger; new placement, identical snapshots, expired events and sold guardians never produce a ghost upgrade. Actual 2v2/4v4 paid model tests verified all three phases, real gold deductions, second tier increase and removal; full actual shared combat including gate/boss/projectile effects, Grand real eight-user lobby and eight-wave Rune Fusion nonregression passed. New exact source count 723 expected. Android actual upgrade draw marker prepared, no installed claim.

V1475: actual newly placed level-I guardians on shared local team snapshots now materialize through a short owner-colored collapsing summoning ring, rotating triangular sigil and four converging sparks beneath their original sprite. No initial snapshot or repeated rows create fake summons; exact guardian ID is retired on expiry/sale/upgrade, and the paid upgrade effect remains independently visible. Source actual 2v2/4v4 legal paid placements prove all three phases, ally placement, expiration and immediate upgrade replacing summon (no refund/sell ghost); separate actual upgrade, full shared combat and real Grand room UI passed. 724 expected source scenarios. Visible Android marker prepared; no installed result.

V1476: route-side guide geometry now caches exact visible legal cells by accepted formation revision, camera/view and seat. Ordinary enemy/gold changes, repeated same-state draws and same-cell tier upgrades reuse the same route-side projection; same-tick placement/sale and real pan/zoom invalidate immediately, affordability/phase/inspection gating remains outside cache. Actual source 2v2/4v4/Grand each performed 1,000 same-view queries without rebuilding, then actual paid occupation and zoom forced one refresh each; full formation cap, independent shared team UI and Grand actual lobby passed. No claimed frame-rate gain and no game-model mutation.

V1477: native shared combat actions receive a cohesive illustrated control bar: original march/sell/target/pause icons, three new original scalable 64×64 SVGs for signal, raid gate and tactical map, and ornate ready/send frame matching the game HUD. Paused rehearsal uses actual play/resume icon; live ready remains disabled with compact in-battle caption; next-tier upgrade seal preserved. Actual eight-client Grand 720×1280 source lobby verified distinct visible ready/map/signal/send icons and original frame, full actual shared 2v2/4v4, Tower Wars paid sends and offline pause/resume all passed with no lost controls. Source SVG import passed; actual installed marker prepared, not native Android proof.

V1478: existing installed Grand 4v4 and native offline 4v4/2v2 fixtures now require actual original HUD/action draw markers, truthful sanctuary/wave meters and source-proven 24/16/8 queued enemy counts. Grand also touches the real player's sector, requires visible legal route-side guides, captures it, returns overview without placement, then validates actual summon and paid upgrade FX on the exact selected server guardian ID and genuine incoming rival Scout changes 24→25 (gate 1 six→seven) while prior raid marker, eight-wave result and paid cost assertions remain. Source actual eight-client Grand lobby now repeats the precise native camera/no-spend/paid guardian event sequence; real offline and both paid event tests passed. Two Python ASTs passed. These are prepared installed contracts, not fabricated Android results.

V1479: the actual interactive shared minimap now shows compact true own-team next-wave lane counts just inside each real gate; paid raid +N retains urgent coral priority without double-counting, and forecast badges disappear during combat. Actual 2v2/4v4 source verified each exact model count, map point and camera-only touch; full genuine Tower Wars rival paid Scout verified correct total and +1 badge, full Grand lobby passed. Grand Android fixture adds a real map touch and source-proven initial 6/6/6/6 forecast screenshot before actual paid placements (AST passed). No opponent private positions, no fake counts or commands.

V1480: next signed Android candidate consolidates the game-native co-op/competitive UI: route-side placement hints with cached exact legality, true queued lane counts and minimap, original ornate HUD and action icon set, actual health and cleared-wave meters, real paid summon and tier upgrade effects. All targeted source full real 2v2/4v4/Grand matches, actual paid transactions and offline/multiplayer nonregression passed. Exact scoped versionCode1480 / 1.4.80-native-test / com.shadow.siege.nativev1480test; 44 versioned scenarios, 20 dynamic wrappers, 47 jobs including APK (46 Android), 724 source cases. All 32 Python unit tests, AST44, YAML47 and shell syntax passed. Existing native Android fixtures retain actual Grand eight-seat combat and previous 46 scenarios; new proof requires real HUD/action artwork, actual 24→25 forecast and 6/6/6/6 minimap, guide and paid summon/upgrade draw, not fabricated screenshots. Entire source/Android validation required before user delivery. V1470 is separate and live. No public hosting, production transactions or physical-device claim.

V1481: a genuinely different portrait Maze TD model, Verdant Catacombs, targets wider visual battlefield use on phone. Actual 10×18 board with separate top gate and lower shrine, three offset walls/17 fixed blocks (21 Heroic), real deterministic shortest path, eight waves including Sovereign, Tempest and Archivist; paid construction/sale can reroute but the last opening refuses purchase atomically. Story and Heroic true model runs from actual starting budgets and earned gold reached 55-cell routes, eight waves and 15/15 or 12/12 sanctuary, respectively. Separate Catacombs Story/Heroic record keys, checked backup/reload, no overwrite of existing Maze/campaign; previous exact ordinary/heroic victories, actual lobby and journal/records regression passed. Existing public Maze lobby remains the original layout until new original portrait art and explicit selectable variant have been integrated and tested. Model foundation only, not advertised as installed or available to users yet.

V1482: original generated Verdant Catacombs portrait arena and separate transparent moss/jade barricade artwork. Source preserved exactly (936×1681 floor, 1254×1254 RGBA pillar), Lanczos archival derivatives 2281×4096 and 4096×4096 (upscaled, not native 4K), mobile floor 855×1536 with quality-0.99 Godot import, alpha-preserving 512×512 barricade. Game draws real jade road texture and actual portal/shrine/17 or 21 blocked cells, not baked path or decoration masquerading as obstacles. Actual model-view source test Story/Heroic with 820/820px portrait camera height, real 31→33 paid route, updated exact mesh and preserved legacy terrain on return; original art dimensions/alpha verified, model eight-wave and old route delta/material tests passed. Still not an installed or exposed variant until next native selector and complete validation.

V1483: Verdant Catacombs becomes a native selectable Maze TD arena within the existing custom-game card, no extra first-page clutter. Story/Heroic and Bastion/Catacombs toggles are visible only before any paid route change or after actual result; attempted mid-run changes do nothing. Actual original portrait art/geometry and clear Heroic title, separate record summary, eight-wave loop, real preview then explicit paid build and hero spell touches. Source user-entry full actual Heroic Catacombs win 8/8, 12/12 shrine, separate saved best, return to card showing 8/8, campaign bytes unchanged; previous ordinary/Heroic, custom journal and records source tests passed. Debug native visible portrait-height and actual map geometry markers ready for later installed evidence. No exact Android result yet.

V1484: all Maze arenas share a new compact native solo HUD using the original ornate frame and distinct gold/sanctuary/wave art, readable exact numeric values and genuine health/cleared-wave meters. Sanctuary turns coral only on actual critical life; no simulated damage or progress. Real undefended source game reached actual shrine leaks and defeat (0 meter, incomplete wave meter), full Catacombs Heroic eight-wave paid UI checked icons/viewport and actual wave progress, original Story and Heroic lobby full wins passed. Actual native HUD art and meter marker prepared; exact Android evidence pending. Reusable helper available for other solo modes.

V1485: real committed Maze route changes now animate for 0.90s with luminous teal new edges/arrows and fading dashed red removed edges, independently of the game model. Exact prior/current accepted route and revision generate the effect only after a real paid construction or sale; unchanged route, preview, rejection and repeated snapshots cannot invent a transition. Actual classic and portrait paid model tests verify all three presentation phases, sell/reopen, exact edge counts and gold, no preview/blocked ghost; old route delta coverage and Catacombs art and full Heroic native source lobby passed. Android visible paid-route effect marker prepared.

V1486: Maze native action controls now use two original scalable tower-construction and arcane spell icons, existing original march/sell/speed/pause art, and ornate primary build/wave frames; genuine pause/resume state changes icon, original tier upgrade badge preserved. Actual Catacombs eight-wave UI, old Story/Heroic, true defeat and pause checks passed. New exact source Android plan proves Heroic Catacombs with no spell help using the genuine native legal BFS suggestion and earned gold: first paid Blade (3,9) 1150→1080 G, 31→33 cells, four added/two removed edges; full eight waves, 12/12 sanctuary, 78 KOs, 55-cell longest route and 32 paid guardians. Plan is source proof, not a fabricated installed result. Original SVG import and focused source tests passed.

V1487: added a dedicated genuine installed Android14 Catacombs eight-wave Heroic scenario (45 versioned scenarios, 20 wrappers, 48 native workflow jobs including APK; historical jobs untouched). Actual navigation through existing Maze card, portrait selector, Heroic, 10×18 geometry, 855×1536 art, original 512×512 barricades at 21 real blocked cells, at least 90% camera height, actual HUD/action markers, paid first (3,9) 31→33 route and real paid edge animation, 32 real touches/builds using source-proven earned-gold plan, actual arrows/boss/result, video and separate Catacombs save. Requires true eight-wave win and >=50 route/78 KOs. Updated exact identity to require new portrait source art tokens and 45 scenarios, scoped version roll still preserves unrelated literals; 33 Python tests, AST45/YAML48, source art/Android plan/actual Heroic lobby passed. New Android marker proves actual draw of themed barricades, not screenshot mock. No installed claim until CI.

V1488: Maze build phases show a compact actual next-wave queue count and genuine boss warning (single named boss or number of bosses), no simulated forecast; clears on live combat or actual route preview, avoids redundant color theme writes. Actual source no-spell Catacombs Heroic eight-wave plan verifies every authored queue and boss count, native lobby verifies visible exact status and true final double-boss warning, full prior Story/Heroic wins passed. Dedicated Android fixture now requires actual first 6-foe and final 12-foe/two-boss visible forecast; AST passes. No game balance or save change.

V1489: corrective regression for V1480 actual Grand Android fixture. Exact failing log showed zoomed stale diagnostic pixel (80,818) used after overview changed; a real paid Spirit appeared at (2,20) with 0 route centers instead of intended (3,11), then test timed out. Current debug touch reports defer actual requested cell, recompute live local/screen transform after layout, verify cell_at mapping and include exact zoom/board width/phase/wave/own count/cell. Grand fixture requires fresh post-zoom markers and phase/own-bound pad coordinates, not old screenshot or logs; Python parser rejects obsolete overview/zoom/wave/cell/occupancy evidence. Actual eight-client source Grand lobby reproduces stale local pixel mapping to different cell, fresh target maps correct cell, legal paid range and summon/upgrade verified. Genuine full eight-wave Grand network match, independent 2v2/4v4 lobby, native pinch and Python regression pass. No combat economy/range/model/backups modified; no fabricated V1480 success or unchanged retry. V1490 is corrective successor candidate.

V1490: corrective native release candidate after V1480's observed stale zoom touch fixture failure (real wrong cell, no false APK delivery). Exact fresh accepted camera/cell/phase/ownership proof in Grand, plus new fully playable portrait Verdant Catacombs eight-wave Maze with original 855×1536 floor and transparent 512×512 barricades, true legal routes, separate records, ornate solo HUD/actions, genuine paid route animation, actual next-wave double-boss warning. Dedicated actual Catacombs Android scenario and original 46 Android checks retained (47 Android plus APK). Exact identity V1490 / 1.4.90-native-test / com.shadow.siege.nativev1490test, 45 versioned scripts and 20 wrappers; 35 Python tests, AST45/YAML48 and Bash checks passed. New APK packaging asserts actual Catacombs runtime art and excludes archival masters; 730 source cases expected. All focused source old/new maze, paid plan, full independent Grand and actual local team UI passed; require entire exact source and native Android green before user delivery. No history rewrite, public hosting, production transactions or actual native 4K/physical device claim.

V1491: actual solo Maze paid guardian transactions now receive native 0.9s feedback even when the shortest route stays unchanged: mint summoning ring, true next-tier seal and gold rays on paid upgrade, and brief exact +G refund on real removal with no ghost sprite. Effects use real successful model tower ID/type/level/cell and actual gold delta; failed purchases/upgrades/sales no longer invent effects, sell clears stale route preview while actual reopened route animates. Real classic and portrait paid same-route placement/upgrade/refund tests prove exact cost, all three summon phases, no mutation beyond model command; paid reroute/delta and full actual Catacombs and original lobby source wins passed. V1490 verification remains separate. Native Android effect marker prepared, not an installed claim.

V1492: compact original ornate solo HUD cards extend to Rune Draft, Rune Fusion and portrait Astral Spire with true shrine life and cleared-wave meters, actual gold and visible forged/slots caption retained separately. Compact 46px resource strip preserves portrait camera use and existing source layout; no menu clutter. Source exact Astral Spire eight-wave 8 fusions/15 shrine, actual route/roster reflow, Rune Fusion eight-wave victory, true Story/Heroic/daily Draft wins and Maze loss-meter nonregression all passed. Actual debug HUD art and meter markers prepared; no Android result for this version yet.

### V1493 — Rune mode native action bar
- Original build, march, spell, sell, pause and speed art on actual native Rune Draft/Fusion controls. Primary actions use the shared ornate battle frame; tier-specific FUSE remains intact.
- Source: actual normal Draft, Fusion and portrait Astral Spire victories with touch selection and legal paid actions, all controls inside viewport. Android artwork marker prepared; installed validation pending.

### V1494 — True Rune wave briefing
- Classic Draft, Fusion and Astral Spire display real upcoming enemy count and boss count before choosing a guardian and after the choice; special Starbound Sentinel forecast includes its one-time shield restoration. No model state mutation, no forecast in combat.
- Source: true eight-wave Fusion and Astral victories, exact queue assertions and ordinary Draft clear; phase and portrait reflow verified. Android trace prepared.

### V1495 — Readable tactical draft cards
- Every real offered guardian shows its tactical role and build gold, separately from the free draft choice; detailed base damage/range/interval and catalogue mechanics in offer and roster tooltips. Three-line mobile layout checked against live text widths without clipping across actual Story, Heroic and daily runs.
- Source: classic Draft full real wins and no gold debit on choosing, and preceding three-mode victory checks; no Android claim yet.

### V1496 — Hero Defense native experience HUD
- Four compact ornate real resource cards: earned gold, actual sanctuary life, cleared waves and XP progress toward the actual 50 XP level threshold. Original march/spell/pause/speed art on controls. Model threshold centralized without changing progression.
- Source: genuine Yuki Story/Akira Heroic five-wave victories, real gear/spells, exact XP/meter ratios, all seven base heroes and old Maze critical meter unchanged. Installed evidence pending.

### V1497 — Shared co-op Hero Defense resource HUD
- Offline and independent local real-player 2/4 hero battle screens now show the same ornate own-gold/shared shrine/wave/team level cards. Authoritative shared experience is projected explicitly, never inferred from an account; an older frame without XP hides its progress bar. Actual action icons shared with solo play.
- Source: four- and two-player real loopback native lobby wins, offline Story/Heroic co-op victories, actual paid gear/movement/spells, team XP and exact no-RP/campaign isolation.

### V1498 — Exact Hero Defense gear previews
- Each equipment action shows real next-tier stat gain; attack, spell, cooldown, range and attack interval details derive from the same pure stats formula used on successful paid purchases. Preview calculations cached until actual tier/level change; no gold/equipment/XP mutations.
- Source: preview equals actual paid Edge/Focus stats, insufficient-gold Stride retains state; full solo Story/Heroic victories and real co-op core still pass.

### V1499 — Verify actual displayed combat HUD values
- Debug instrumentation reads visible native ProgressBar values (permille) and real phase in Rune, Hero and co-op; tests reject mismatched ratios, missing true authored forecasts, wrong-cell/refund vs paid summon evidence. Source model and widget proofs remain separate from installed Android.
- Python evidence checks: 39 passed, including stale and inconsistent logs; targeted full Rune Fusion, Hero Defense and co-op actual source victories passed.

### V1500 — Unified custom-game battle presentation milestone
- Native Maze paid action animations and Rune Draft/Fusion/Astral original action art, true forecasts, readable roles and actual HUD values. Hero Defense solo and shared 2/4-player private/local both show real shrine, wave and run-earned XP, with exact next-tier gear previews for solo.
- Android identity 1.5.00-native-test / code 1500 / com.shadow.siege.nativev1500test, 45 exact scenarios / 48 jobs (47 installed validations plus package); nine existing scenarios extended to require actual visible meter/forecast/paid draw evidence. 39 Python evidence tests and scenario AST/CI identity verified. Full source and installed proofs required before delivery.

### V1501 — Switchback Siege custom rule foundation
- Original 17×13 shared-junction arena with mirrored equal-length roads. Each preparation defaults to alternating route; player may spend one scarce earned switch charge to reroute the upcoming real queue. One switch per wave, one charge earned every two cleared waves, cap two, both roads always reserved, no live teleport or illegal placement.
- Source: eight real Story waves, three tactical switches, 64 KOs and 16/16 shrine; independent undefended native simulations prove both actual branches; Heroic tougher queues and genuine undefended defeat, no post-defeat switching; catalog unchanged. Isolated core only, not yet selectable in the app.

### V1502 — Original Switchback Siege terrain
- New orthographic charcoal-slate and amber-brass fortress with crimson/turquoise perimeter identity, original 1433×1098 generated painting. Separate 4096×3132 Lanczos enlarged archival master (not native 4K), exact 1360×1040 17:13 mobile terrain and lossily optimized Godot import. No baked roads or UI; actual routes remain the genuine model geometry.
- Source validates imported pixel dimensions, ratio, exact source hash and separate master. Ready to integrate into actual arena, not yet a playable menu entry.

### V1503 — Real native Switchback arena
- Original painted floor, active actual road with branch-colored stone material, distinct dashed reserved alternate corridor (17 exclusive edges), real fixed obstacles and gate/shrine. Native camera and real paid guardian animation pipeline preserved. Actual route refit keeps zoom, selection, paid guardians and gold; enemies project from the active model path.
- Source: native arena touch selection, actual geometry/mesh after switch, both roads reserved, paid tower and zoom unchanged, real spawned foes and no combat reroute. No menu or installed claim yet.

### V1504 — Playable native Switchback Siege lobby
- Standalone actual eight-wave screen with ornate real HUD, next-wave north/south briefing, a large earned-charge switch control, branch-colored forecast, visible disabled combat lock, mobile roster paging, genuine paid build/upgrade/refund and spell, zoom/pause/speed, Story/Heroic and safe restart/leave.
- Source full native touch victory 16/16, three charge switches, real paid upgrade and refund, actual spell, reserved road rejection and true progress. Isolated native screen not yet wired into the main arcade menu or records.

### V1505 — Switchback Siege joins Custom Games
- Ninth distinct genuine custom mode and tenth arcade card including private entry. Original mode artwork, SOLO filter, actual native launch/back, leave confirmation and offline play. Existing 2v2/4v4 and private filters unchanged, no overflow in all ten cards.
- Source: all four filters, all cards fit actual mobile viewport, real Switchback and Maze entries, native Back, exact campaign backup; existing journal test remains green.

### V1506 — Separate earned Switchback personal records
- Story/Heroic keys, actual completed waves/shrine/KOs, earned route switches (bounded 0–4), fastest completed win and native journal/arcade best. Separate validated backup/restore; no duplicate or mid-run record, no ranked or campaign rewards.
- Source: actual native perfect eight-wave win recorded exactly once with three switches; exported/imported exact result, invalid excess switches rejected, existing journal/filter tests pass.

### V1507 — Switchback Heroic tactical pressure
- Heroic routes have distinct authentic threats: four northern rush stones accelerate foes 22%, southern spawns gain actual 15%-max-HP shield. Scarce reroute charges cap one and recharge every three clears (three total), ensuring both routes matter. Visible branch forecast, real rune chevrons, bounded records; Story unchanged.
- Source: genuine northern enemy reaches active rush stones, southern spawn shield exactly matches model, real eight-wave Heroic victory 12/12 with three switches and both routes; Story native and core full wins unchanged.

### V1508 — Tactical coverage and actual animated reroute
- Tap a legal build tile to compare actual nominal guardian range over north and south corridor cells; update when the roster selection changes. Paid charge switch and default road change trigger a real junction pulse and colored route sweep (different diagnostic flags), rendered then aged; no fake purchase or model mutation.
- Source: exact route comparison, reserved-cell rejection, real paid guardian/zoom preserved, visible-effect lifecycle and three real Story/Heroic wins.

### V1509 — Exact native Switchback evidence and proven Android plan
- Actual current fresh screen targets identify wave, route, paid guardian count, gold, selected kind and exact tile, with real projected dual-road coverage, paid construction and route switch traces. Real Heroic ward spawn, current HUD values, final result and visible separate journal evidence.
- Source-proven actual main arcade no-spell Android plan using first-page Frost/Spirit guardians: 8/8 waves, 12/12 shrine, 24 paid guardians, 80 kills, three switches, both routes including real north rush tiles. Native Back then visible separate personal best and exact campaign unchanged.

### V1510 — Switchback Siege custom-game Android milestone
- Ninth native arcade mode, original terrain, actual two-road branch switching, distinct Heroic rush/ward, real paid guardian/spell combat and coverage/route animation, separate completed personal record and native menu.
- Code1510 / 1.5.10-native-test / com.shadow.siege.nativev1510test. Preserves 45 prior Android scenarios, adds focused installed Switchback verification: 46 scenarios, 49 jobs (48 installed controls plus APK), exact current coordinates, original art, actual rush/ward, true no-spell Heroic 8/8, 24 towers, 80 kills, 12/12 shrine, three switches and visible saved record. 41 Python checks, AST and workflow identity verified; full source/installed Android required before delivery.

### V1511 — Hero Defense Tempest Stair portrait foundation
- Separate 10×17 portrait map, actual 48-cell winding road and eight waves with Tempest/Archivist/Sovereign, three focus wells (actual 20% skill recovery boost, preserving seal/leech), three rush stones (actual 18% enemy move bonus), run-local gear. Echo Gate and co-op unchanged.
- Source genuine Yuki Story 16/16 and Akira Heroic 12/12 eight-wave victories, real movement/spells/wells/rush, unchanged original catalog. Model only; native art and selector still pending.

### V1512 — Vanguard Clash original Legion-style moving warriors
- User confirmed Legion TD inspiration and explicitly wants 1v1 alongside 4v4. New isolated authoritative board for one, two or four per team, true mobile recruited vanguard/ranger/bulwark/arcanist with health, actual automatic pursuit, contact blocks, enemy retaliation, ranged attacks, paid formation slots and upgrades/refunds, revival for next wave. Large shared 27×27 team board (duel 21×13), one shrine per side, no stationary towers or manual hero. Existing Tower Wars untouched.
- Source: real first-wave clears 1/2/4, actual attacks/movement, damage and blocking, no invented income, paid recruitment, invalid and mid-wave rejects, real rival schedule support; isolated catalog. Core only, no installed or PvP public claim.

### V1513 — Authoritative Vanguard 1v1, 2v2 and 4v4 economy matches
- Two independent shared team boards; exact seat-scoped recruit/forge/release commands, strict sequence/rate/field guards, no tower commands, no action after ready. Actual purchased opposing next-wave enemy with directed gate, bounded earned income per completed wave and objective result unaffected by extra raw KOs.
- Source: fully completed genuine six-wave 1v1, 2v2 and 4v4 matches (both teams cleared; 1/2/4 actual team formations, real sent armor and earned income), real combat tie-break, attacks/deaths and no catalog mutation. No local multiplayer service or UI claim yet.

### V1514 — Vanguard workforce and separate earned Ember economy
- Gold buys warriors/workers; earned Ember buys enemy reinforcements. One worker costs 60 gold, increasing cost up to six, each worker earns 40 extra Ember per cleared wave on top of 70, capped stored Ember at 480. Sends increase later gold income; no real money, no mid-wave worker purchase or double reward.
- Source actual 1v1/2v2/4v4 six-wave matches complete, genuine worker debit, exact Ember dispatch spending and opponent gate, insufficient Ember rejected, earned income once; no classic tower or RPG progression change.

### V1515 — Authoritative Vanguard fighter projection
- Dedicated mode protocol view projects only the real own-team mobile fighters, actual position, HP, level, idle/walk/attack/fallen pose and facing, own gold/Ember/worker/income, relative opponent score. No fake shrine hero, rival formation or wallet, mutable model references or rank changes.
- Source: both 1v1 and 4v4 actual move/attack/HP-drop projections, private own costs, detached geometry/role data, opposing player sees only own team.

### V1516 — Native Vanguard fighter board and animated actual projection
- Native 1v1 and 27×27 grand 4v4 arena, actual own route recruitment slots, touch selection/zoom, moving and striking fighter sprites with real HP bars, owner/tier indicators, no ghost hero and no opposing frame injection. Uses existing original project art provisionally; dedicated Legion-style art will replace it.
- Source exact native actual 1/4 animations, own-slot legality, real mobile movement and damage, camera and local view guard.

### V1517 — Authentic offline Vanguard AI rehearsal
- Real AI allies and rivals use the identical authority commands and limited gold/Ember/worker budget, recruit formations, forge, send enemies and ready. No hidden opponent formation reads, no fake network or RP; actual pause/suspend.
- Source complete 1v1 and 2v2 victories and genuine 4v4 loss by combat time with identical shrine/waves (all 6/6), actual human/rival sends and worker/economy, no scripted winner.

### V1518 — Playable native Vanguard offline lobby
- Native 1v1/2v2/4v4 selection and real combat display. Four actual fighter roles, visible gold/Ember/shrine/wave, worker/income, collapsible enemy-send with target gate, recruit/forge/release and ready, true rival scores and honest AI labels. Private button intentionally disabled until real client integration.
- Source actual native touch 1v1 and 4v4 six-wave games, real paid fighters/workers/sends, true loss/win by combat time, native layout and actual authoritative result. No installed APK yet.

### V1519 — Vanguard joins the real arcade and separate offline records
- Tenth original custom-game mode, 11 cards including private shared siege; all four filters and cards fit. Native launch/Back, authentic offline 1v1/2v2/4v4, no false online promise. Separate vanguard:1/2/4 personal records only for actual offline outcomes; classic Tower Wars record rejects this mode, no campaign/ranked mutation.
- Source: actual native 1v1 loss / 4v4 win, real records once, all arcade card/journal/filter tests pass.

### V1520 — Dedicated bounded Vanguard wire contract
- Exact 1v1/2v2/4v4 geometry and real formation slots verified before native setup; authenticated local clients will accept only bounded finite frames, own-team fighter positions/roles/HP/poses, relative scores and private wallet/economy. Invalid geometry, role, position, rival data and overbound Ember rejected, no ghost hero or arbitrary tower payload.
- Source live projected frames and invalid mutations checked across all sizes, native 1/4 arena remains green. This is an internal transport contract, not a published Android milestone or service.

### V1521 — Authenticated private Vanguard WebSocket test service
- Loopback-only private room codes and explicit teams, real 1v1/2v2/4v4 admission, separate unranked service and client, bounded snapshot protocol, sequence/identity controls and reconnect grace. Actual JSON-roundtrip correction for numeric face values; tests reject invalid live frames.
- Source eight independent authenticated clients: complete actual six-wave 1v1 with five paid opponent sends, genuine reconnect same seat; real 4v4 and 2v2 private room starts/recruits and result closure, no ranked match records. Full 2v2/4v4 connected combat next; no public host.

### V1522 — Complete real 2v2 and 4v4 Vanguard client matches
- Four and eight separately authenticated independent WebSocket test clients in private selected-team local rooms, genuine paid warriors/workers/Ember sends and actual 6/6 shared combat. All clients received the same authoritative result; no ranked updates.
- Source: 2v2 team 20/20, 4v4 team 40/40, actual five directed sends into rivals, combat-time result excludes artificial KO count advantage. Loopback only, not public.

### V1523 — Real native private Vanguard room UI
- Native connect/register, private room code, exact 1v1/2v2/4v4 selected teams, real authoritative recruit/worker/send/ready and identical combat presentation. No pause or speed advantage in real matches; local test host clearly labeled, reconnect and leave grace. Offline AI remains independent, private category enabled.
- Source actual complete 1v1 and 4v4 native UI matches with independent authenticated peers, real human touch buys, five opponent sends, genuine common six-wave results, no ranked records. Arcade filters and offline lobby unchanged. Dedicated source network timeouts bounded.

### V1524 — Original Vanguard duel and grand arenas
- Original generated bronze/emerald floor art for 21×13 duel and 27×27 shared team arenas; distinct mobile 1512×936 and 1536×1536 textures, real route geometry remains independent. Archived originals 1754×896 and 1254×1254, separate resized near-4K masters explicitly enlarged, not native 4K. Real native selection/menu use the original Vanguard identity.
- Source: genuine art/ratio/archival hash and actual 1v1/4v4 native arena, mobile fighter render and zoom.

### V1525 — Crossroads final-wave stale Android touch correction
- V1510 installed evidence shows genuine Heroic battle through seven cleared waves, 12/12 shrine and 24 guardians; at final preparation the old combat action coordinate activated an actual 144-gold guardian upgrade instead of Start Wave (gold 768→624, final screenshot confirms upgraded guardian). Do not deliver that failed package.
- Fresh actual wave/switch targets include exact wave, route, charges/count/gold and current visible button position after native layout settles. Source reproduces stale wave-7 combat coordinate landing in upgrade after reflow, presses exact current wave-8 target, preserves gold/tier and wins 12/12, 80 KOs, 24 guardians. Parser rejects stale mismatched target. 42 Python tests.

### V1526 — Vanguard local test host and independent Android peer runners
- Dedicated loopback-only port 9084 host, fixed 30Hz, distinct local account store; CI peers register independently, choose actual room/team, spend their own authentic gold/Ember, auto-fight, report common result. No public deployment or fake client slots.
- Both native headless entry points compile; real independent client behavior previously proven by full source matches.

### V1527 — Fresh native Vanguard interaction and actual Android evidence
- Exact current wave, wallet, selected role/slot and raid gate keyed touch targets; wait for current visible layout before recruit, worker, send or ready. Real native start artwork, own-team state, HUD values, connection/room status and final match result markers.
- Source reproduces genuine current READY touch after raid panel reflow in full offline 1v1/4v4; actual paid economy/combat outcome and no site/public claims. Network lobby parses and earlier real client proof retained.

### V1533 — Actual Vanguard ranged arrows and arcane bolts
- Ranger and arcanist now release genuine moving projectiles from their real mobile position, follow the original living target and apply the authoritative damage only once on impact, including the arcanist shield multiplier. No hit after a foe dies or escapes; melee still uses real contact. Existing original arrow/bolt artwork and the shared native projection render the actual moving projectile.
- Source seven focused tests passed, including single delayed shield/health damage, actual projected flight, no dead-target impact, full 1v1/2v2/4v4 matches and offline native UI. No Android claim yet; V1530 remains the milestone under installed validation.

### V1534 — Vanguard real gate raid/boss/shrine warning
- Actual per-gate incoming paid raids appear as gold count markers on the correct route before combat, then the fixed-height HUD alert follows live raiders, actual Sovereigns and foes near the sanctuary. Clears when the threat is gone. Uses only the accepted own-team projection, never a rival wallet or future private command; no combat actions or economy changes.
- Source 1v1 and 4v4 actual paid raid from the rival through the chosen gate, genuine active Sovereign, cleared alerts, actual shrine approach in a no-defense wave, unchanged gold and full native offline/private 1v1/4v4 six-wave results. Four focused tests pass; installed Android still separate.

### V1535 — Actual Vanguard original combat sound
- Existing original local-only SFX bus plays actual same-board blade, arrow, arcane, shield and boss effects, plus confirmed own paid warrior recruitment/forge. Native offline and private lobbies share the audio/mute/volume settings. No invented attacks, repeated identical snapshots, rival events or old reconnect playback; audio stops on leave or disconnect.
- Four focused source tests passed, including actual paid recruit and forge, genuine moving projectiles/contact, three distinct original audio families, mute and stale-frame checks, complete offline/private native matches and all arcade filters.

### V1536 — Original Bulwark shield-warrior animation
- Original transparent 9-frame emerald-and-bronze Bulwark atlas replaces the provisional Ren hero art for this fighter only. Actual idle, four walk poses and four shield-bash poses all use the same knight identity; the accepted authoritative fighter pose selects a real distinct cell, not a static jitter. Same role/economy/HP preserved.
- Original generated 1263×1246 atlas archived with SHA-256; padded/foot-aligned 1536×1536 runtime atlas (512×512 cells), enlarged 4096×4096 master archived explicitly not native 4K. Godot lossy .99 texture 911 KiB instead of 1.7 MiB default; alpha and nine unique frames confirmed. Three focused source tests passed, actual walk/bash, native arena and completed offline 1v1/4v4; Android proof pending.

### V1537 — Original Ranger archery sprite atlas
- Original green-bronze ranger distinct from campaign towers, nine actual idle/walk/draw/release/recovery poses selected from the real mobile fighter state. Preserves real moving arrows and delayed contact. No duplicated campaign sprite for this role.
- Transparent 1281×1228 source, padded 1536×1536 runtime (512×512 cells, 589 KiB imported texture), separate enlarged 4096px master, not native 4K. Source-cell cuts preserve tall bow tips. Four focused tests passed, including original nine frames, real walking and bow poses, original Bulwark preserved, full offline 1v1/4v4. Next: align projectile launch to the actual bow-release pose.

### V1538 — Real ranged release aligned to animation
- Actual ranger bow draw and arcanist channel hold the moving fighter in place. The server releases the tracked shot at the third attack pose, not before the draw; real contact remains delayed to impact. A fallen warrior or defeated original target cancels an unlaunched shot. Debug-only release and impact evidence ties the actual fighter and target IDs.
- Nine focused source tests pass, including genuine two-step draw/release/flight/impact, canceled fallen-windup, full offline 1/2/4, native 1v1/4v4 UI, full actual 4/8 independent-client private six-wave matches, and sound from actual impacts. No Android release claim yet.

### V1539 — Original Arcanist casting sprite atlas
- Original midnight-blue robed battlemage with emerald crystal staff replaces the provisional Yuki art for Vanguard's ranged shield specialist. Nine unique transparent idle, walk, channel, release and recovery poses, actual cast selection. The genuine server release and delayed impact remain synchronized.
- Original 1312×1199 transparent source, 1536px/512px-cell runtime atlas, imported 637 KiB, separately enlarged 4096px master explicitly not native 4K. Four focused native tests passed: actual arcanist walk/cast, Ranger/Bulwark art preservation and real arena.

### V1540 — Four original warrior identities and synchronized melee
- Original sword infantry completes the four distinct original nine-frame Vanguard warrior atlases (36 transparent poses, real movement and attack). Original 1263×1246 swordsman source, 1536px mobile atlas/512px cells, 528 KiB imported texture; separate 4096px master enlarged, not native 4K. Custom source cuts preserve the full extended sword.
- Actual sword and shield bash contact now occurs once on the third attack pose, with separate golden/cyan directional impact arcs. A foe that has moved beyond contact cannot be damaged. Nine focused native tests pass, including real delay/contact/escape, actual sword poses, original Bulwark, full 1/2/4 battles and audio. All four roles use original distinct art, no reused campaign hero.
- V1540 exact Android identity preserves all 49 prior scripted scenarios/22 wrappers and 52 jobs. Installed Vanguard gates additionally require actual four original atlas draws (including real walk/attack), visible moving arrow/arcane bolt, actual paid raid and boss warning, actual original sound and offline release/impact timing. Signed and installed validation pending.

### V1541 — Correct private Vanguard mobile text-entry Back and registration
- V1530 Android offline duel and Heroic Switchback installed evidence both succeeded. Both private Android fixtures connected to the real loopback host, then the emulator's Back key returned to the offline lobby before registration; final log and screenshot confirm this exact UI transition. Withhold V1530 package, do not retry unchanged.
- Focused name/room Back now dismisses text entry first, not the entire private lobby. Enter releases focus and preserves the typed name or room; Android reports the actual connected full-name registration target after text layout, without exposing name text. The installed fixture uses Enter and the exact current connected 15-character registration target instead of a stale Back action. Reproduction source pass; parser rejects malformed/stale registration and wrong/missing original atlas/pose evidence. Full V1540 identity release regression and new installed run remain required.

### V1542 — Emerald Stair portrait duel rules and isolated record
- Original optional 13×17 portrait arena for Vanguard 1v1, continuous 33-cell winding route with seven segments and 27 real formation slots. Existing 21×13 classic and 27×27 team geometries unchanged. Same authoritative role stats, waves, workers, and earned Ember sends; exact optional variant checked in geometry/frame/result, classic protocol remains compatible. Separate offline portrait record cannot overwrite classic record or rank.
- Five focused source checks pass, including actual six-wave portrait duel (both 10/10 shrines, 40/40 KOs, paid sends/real ranged impacts), exact route forgery rejection, full classic 1/2/4 matches, records and journal. Model only: selection, portrait art, and private-network support still separate.

### V1543 — Native portrait duel selection and genuine map preview
- Vanguard selection now shows the actual route/extent/shrine for classic duel, Emerald Stair portrait duel, and 2v2/4v4 team arenas. A true native 1v1 map chooser starts the independent portrait offline game; private selection is explicitly classic-only until portrait room negotiation is implemented.
- Actual battlefield preview and portrait arena fill over 90% of available field height instead of black top/bottom bands; touch placement, paid workers/units and six-wave finish remain real. Four focused source tests pass, original classic/team navigation and all custom filters preserved. Temporary shared terrain until new original portrait art.

### V1544 — Original painted Emerald Stair terrain
- Original orthographic emerald stone and bronze-inlaid portrait fortress replaces the temporary art in both actual duel and route preview. Live game route/gate/shrine and formation positions stay independent of painting. Original 1086×1448, exact 1170×1530 runtime texture (862 KiB Godot), enlarged 3120×4080 master explicitly not native 4K.
- Three focused source tests pass, including archive/source dimensions and hash, correct native portrait art and over 90% combat field height with a genuine full six-wave match, classic and grand art preserved. Installed Android proof remains separate.

### V1545 — Exact private portrait duel room negotiation
- Optional portrait capability explicitly advertised by local host; classic clients keep identical queue packet. New portrait selection valid only for 1v1, room code fixes exact size and arena, mismatched classic/portrait request rejected before match. Accepted actual geometry and state/result/reconnect must agree with selected variant. No ranked or public-host changes.
- Four focused source tests pass: two independent authenticated clients finish genuine portrait six-wave duel, mismatch refused, same seat/variant reconnect, shared authoritative result; classic 1/2/4 and complete 4/8-client real team matches still green. User-facing private portrait selection follows.

### V1546 — Playable native private Emerald Stair duel
- Offline selector passes chosen arena into the actual local private room lobby. Native private menu previews exact route and selectable classic/portrait maps; older host capability keeps classic only, same code with wrong arena gives explicit message. Actual two authenticated clients play the selected portrait board, with no speed or pause privilege. CI independent peer runner accepts optional exact portrait argument while preserving legacy three arguments.
- Five focused native tests pass: genuine paid six-wave private portrait 1v1 (both sanctuaries 10/10), real human recruit/worker/send actions and shared result, native offline portrait and classic 1v1/4v4 full matches, Android Back input source guard and all arcade filters. Public network deployment remains absent; installed proof next milestone.

### V1547 — More readable real warrior portraits and paid formation feedback
- Larger original combat warriors, especially on portrait duel; normalized foot-ground anchoring, HP/seat badge follows real fighter location, depth-ordered by actual position. Bigger native roster icons and visible exact role HP/damage/range/block/shield traits, or occupied warrior's actual tier and HP. No new spending or stat changes.
- Actual newly paid warrior placement creates original rune-ring effect, real level increase creates tier crest, sold warrior/reconnect/duplicate snapshot cannot replay or invent a purchase. Four focused tests pass, including real 155G recruit and 186G forge, 450→720 actual HP, no stale replay, native portrait/classic/grand complete matches. 

### V1548 — Actual Vanguard tactical minimap and safe camera Back
- Native MAP overview uses the real own-team living moving warriors, accepted enemy/boss/raid and shrine signals, exact gate routes and camera rectangle. Tapping a true gate moves only camera, never a recruit/worker/spend action. Covered formation coordinates excluded from Android interaction reports; Back closes map and returns whole field before leaving.
- Four focused native tests pass, including actual 4v4 warrior map position changes, map touch to fourth gate with unchanged gold/formation, safe Back, portrait and classic/grand full matches, paid cues and role UI. No opposing formation disclosure.

### V1549 — Genuine initial formation contact/reach preview
- Selecting an own formation slot shows the exact initial path-distance contact envelope of the selected role, or the actual occupying warrior's range. The preview follows the real winding road, not a misleading circular range; it clears once combat starts as warriors move automatically. Actual camera diagnostics also identify overview and minimap state.
- Four focused source tests pass, including 2.25-range archer path through real turns, 0.7-range melee, occupied role respected, no gold paid before true recruit, no map/placement side effects, genuine portrait six-wave match and paid cues.

### V1550 — Emerald Stair and 2v2 Android milestone
- Release identity advances to V1550 with the real original portrait arena selectable in both offline AI and authenticated private 1v1. Existing 1v1 landscape and 2v2/4v4 maps remain. Larger original moving warriors, accurate roster role traits, real paid cues, camera-only minimap and initial route-distance contact preview.
- Preserve all 49 prior exact installed scripts; add three independent scenarios: genuine portrait offline 1v1 with actual camera/minimap and contact preview, actual private portrait 1v1, actual private 2v2 with three independent authenticated peers. Exact 52 versioned scripts, 24 shell wrappers and 55 CI jobs. New package asserts distinct portrait terrain resource as well as all four warrior atlases. Native regression and installed emulator proof required before delivery; no public server or physical phone claim.

### V1551 — Authoritative cleared-wave economy and formation receipt
- Each seat's true cleared-wave receipt measures earned gold, investment-income subset, earned Ember, shared own-team KOs/shrine losses and surviving own formation from start to actual clear. Terminal forfeit/timeout/loss does not invent a clear or credit; original economy untouched. Projection exposes only that seat's receipt, validates optional bounded fields, and cannot be mutated to affect the game.
- Four focused source tests pass, including exact first-wave 110 Ember and second-wave +16 income with actual paid raid, no duplicate waiting credit, private rival-income isolation, full 1/2/4 matches and wire. Native receipt presentation next.

### V1552 — Actual cleared-wave economy receipt on mobile HUD
- After the real wave clears, a compact native reward line shows that seat's earned gold and investment-income subset, Ember, actual team KOs and own surviving formation. The receipt is hidden throughout combat to preserve the battlefield, returns only on the next actual clear, and never invents or pays rewards.
- Four focused source tests pass: actual 110 Ember first clear and +16 gold income after a paid raid, true portrait field fit and real 1v1/4v4 offline/private full matches. Private old snapshots without receipt remain compatible.

### V1553 — All seven genuine Vanguard rival-enemy choices accessible
- Two-page native send tray exposes all already-authorized monster sends, including Sentinel shield, Lantern Warden and Jade Scarab. Current Ember, exact wave unlock, real selected rival gate and price control availability; visible tooltip provides actual base HP/shield and later income. Explicit MORE/back controls avoid unreachable offscreen options; no new currency or economy imbalance.
- Four focused source tests pass, real paid Sentinel, Warden and Scarab bought in distinct later rounds with exact Ember debit, unchanged gold and authentic rival spawns, complete six waves, original portrait/classic/grand controls and recap still green.

### V1554 — Transparent authoritative duel/team outcome explanation
- Actual result HUD explains the winning criterion: cleared waves, shrine life, team forfeit, or genuine own/rival combat time in seconds when tied. No fabricated winner, score, rank or time; private remains unranked. Two focused source tests pass with real offline and authenticated native 1v1/4v4 six-wave combat and exact time labels.

### V1555 — Independent Vanguard seasonal Elo ledger (server foundation)
- Isolated 1v1, 2v2 and 4v4 standings use authenticated identities but never ordinary TD rating. Atomic append/replay of authoritative completed Vanguard outcomes with distinct match IDs, strict seat identities, actual board scores and combat time, bounded zero-sum Elo and fresh 1000 RP per mode. Corrupt/duplicate/invalid-state outcomes fail closed; only a future trusted ranked admission path may call it, never existing unranked rooms/offline practice.
- Focused test passes with actual 1v1 portrait combat victory, real team-forfeit simulations in each size, 1000→1016→1031 duel progression, intact separate team ratings and identity store, duplicate/forged/corrupt ledger rejection and failed-write rollback. No client-facing ranked queue or public service yet.

### V1556 — Actual ranked Vanguard local matchmaking and separate standings
- Explicit host-only `--ranked-lab` capability on the existing loopback Vanguard server. Authenticated clients negotiate ranked support; 1v1 classic/portrait, 2v2 and 4v4 use independent FIFO arena queues, exact minimum total-RP gap between equal-size team partitions and no client-selected team/room. Private rooms and offline retain zero RP. Authoritative completed match persists once before per-seat rating receipt; a failed write never shows a fabricated award. Bounded standings expose only public names and mode-specific ranks.
- Real independent WebSocket clients complete opposed 1v1, 2v2 and 4v4 matches (2/4/8 clients, actual warrior hits), obtain exact +16/-16 receipts and public standings, and complete a separate private duel without any rating change. Replay and forged ranked-team request rejection pass; expanded equality-of-balanced-team assertion will be covered by full suite. No public host.

### V1557 — Real native ranked Vanguard mode and local seasonal ladder
- On an explicitly ranked-capable local host, native lobby offers a separate ranked toggle, 1v1/2v2/4v4 standings and genuine Top 10 dialog. Ranked matchmaking removes room/team choice, shows actual rating/W-L-D, and acknowledges the durable result and actual signed RP delta. Existing private host UI and offline rehearsals remain unranked; no public-hoster or physical-device claim.
- Focused native test passes on 720×1280: reachable controls and actual four warrior touch purchases, portrait battle against independent authenticated opponent, ranked reconnect with accepted seat/arena retained, true victory 1000→1016 RP, rival 984, mode-isolated profile and actual leaderboard, then private toggle. No pause/speed controls in real matches.

### V1558 — Exact installed ranked proof instrumentation and independent peers
- Diagnostic-only ranked touch anchors, actual ranked state/result receipt and real leaderboard dialog markers, kept distinct from unranked and offline battle evidence. Existing independent local CI peers can explicitly negotiate ranked without changing their private default; receipts must actually be persisted before they report success.
- Android touch harness adds genuine ranked queue/receipt/ladder checks, unique peer seats and zero-sum points. Additional host-side validation reads the actual isolated durable ledger, compares authoritative scores/time/result and proves ordinary TD untouched; exports no account IDs or tokens. Native ranked UI regression passed; CLI explicit loopback ranked server starts and Python proof utilities compile. Installed evidence pending milestone run.

### V1559 — Genuine personal ranked Vanguard match history
- Recent six results per authenticated account/mode are derived from the actual successfully committed ledger (including reloading after disconnect), own/rival clear and shrine scores, map, terminal reason, exact RP delta and resulting rating. No rival credentials/account IDs or private wallets; private/offline results never appear. Native ladder dialog adds the player's last three actual outcomes rather than placeholder history.
- Focused ledger + real native ranked UI tests pass: 1000→1016→1031 progression, actual battle/forfeit/outcome scores, other modes isolated, read-only history and durable reload. UI shows actual 2–1 cleared-wave win +16 RP and matching local leaderboard after independent opponent reconnect.

### V1560 — Independent Vanguard ranked ladder Android milestone
- Exact release identity V1560. Standalone native original Vanguard economy and formations retain portrait/classic 1v1 and shared 2v2/4v4, true cleared-wave rewards, seven raid choices, transparent outcome and competitive local-only ladders/history. Preserve all 52 previous installed scripts, add actual ranked Emerald Stair 1v1 and Grand 4v4 with independent authenticated peers and durable Elo proof (54 exact scripts, 26 wrappers, APK plus 56 Android jobs). Exact package identity and workflow YAML pass preflight; full native + installed proof required before release.

### V1561 — Fix ranked tiebreak to follow real Vanguard authority
- V1560 exact full native source passed 771/771, but review of actual six-wave results found a real ledger mismatch before publication: the rank validator incorrectly treated raw KOs as a deciding score even though extra rival raids create extra targets. Corrected to compare cleared waves, shrine lives, then genuine active combat time only when both finish, exactly like the authoritative match. Preserve actual KOs in history, not in the ranking decision; normalize replayed integer score values; tied incomplete matches explain tied objectives rather than inventing equal time.
- Focused actual complete 1v1, 2v2 and 4v4 source simulation proves directed paid raid gives unequal KOs but each completed game awards exactly ±16 RP to the correct team based on actual time (35/36, 70/71, 140/141 KOs), persists/reloads, rejects reversed winner. V1560 unreleased identity is withheld; next milestone will incorporate this correction.

### V1562 — Original Dawnkeeper tactical support in Vanguard casual play
- New original Dawnkeeper: nine distinct foot-aligned idle/walk/cast frames, ivory/moss/gold design, original transparent 1254×1254 artwork, 1536² atlas with 512² runtime frames, separate enlarged 4096² archival source master (not native 4K), exact checksums. Explicit SUPPORT/FRONTLINE native tray page keeps the four existing roles accessible on a phone.
- A paid 160 gold support fighter actually heals a wounded living combat ally on its own road at cast pose 2. At tier 1 up to 45 HP per cast, capped at 12% recipient maximum and a real 2.2-second cast cooldown; 1.4-second same-recipient recovery prevents immediate stacking. No self/support/cross-road heal or resurrection. Weak real ranged attack when healing is unavailable. Original green-gold cast effect and actual local spell sound. True reach preview, no fabricated resource or damage changes.
- Experimental roster only in offline/private Vanguard, not competitive season 1; ranked retains identical four roles and rejects experimental match recording. Explicit v2 transport negotiation rejects incompatible older clients without changing the existing ranked ruleset or stored season. Focused actual 2-lane first wave: five real heals totaling 203.82 HP; independent private portrait 1v1 full 6/6 shows 27 heals from the purchased Dawnkeeper, rival zero, no RP. Native touch UI and role art tests pass, original portrait six-wave and ranked reconnect/Elo regression pass; merged source verifies V1561 actual unequal-KO tiebreak. Installed validation pending.

### V1563 — Narrow Android emulator system-ANR recovery
- V1550 attempt 1 showed a real Pixel Launcher ANR system dialog covering the already rendered game home; exact failed Veteran job retry succeeded, all 55 jobs green, and APK delivered. The future Veteran test now recovers only from a uniquely detected Android-system "Pixel Launcher isn't responding" dialog with the exact Close app control, then retries the original actual home touch and still requires the genuine next game marker. Never dismisses game ANRs or unknown dialogs, never skips an assertion. Parser tests cover unrelated game ANR, different package, invalid/ambiguous control and malformed XML; Python compilation passes.
- Specific independent Dawnkeeper network fixture has bounded 180-second source-test allowance; all real assertions preserved.

### V1564 — Independent installed Dawnkeeper and asymmetric ranked proof plan
- Added exact native Android touch fixture: genuine support tray, 160 gold Dawnkeeper recruitment, original atlas draw and actual measured living ally heal (≤45 HP tier 1), real first clear/worker Ember, return to original frontline. Actual earlier source tests remain the full six-wave support proof; upcoming installed test is focused on the new role.
- Ranked Android peers now make one genuine asymmetric economic choice by saving Ember on wave 3, so the installed ladder cannot silently rely on equal sends; require actual different dispatch totals, real result and durable exact RP. Previous default private peer behavior untouched. Python installed proof helpers compile; new Android evidence pending.

### V1570 — Ranked Vanguard and genuine Dawnkeeper Android release candidate
- New exact signed test identity V1570 (not the withheld V1560 candidate), preserves all 54 prior exact installed scenarios, adds actual Android Dawnkeeper support role cast proof with 55 exact scripts, 26 dynamic wrappers, 58 workflow jobs total (APK plus 57 Android scenarios). Package guard requires all five original Vanguard warrior runtime atlases; original archival 4K enlarged source remains excluded.
- Ranked actual local 1v1/2v2/4v4 seasonal Elo with correct genuine objective/combat-time result, real per-seat history, independent authenticated peers, exact asymmetric raid proof, and an experimental original healing warrior only in casual offline/private. No public hosting, real payments or physical phone claim. Exact full native and installed validations required before delivery.

### V1571 — Genuine personal Vanguard position and promotion progress
- Each ranked mode now exposes the authenticated player's actual position across all completed participants (including below visible top 30), real population and played count; unplayed accounts show "unranked", not a fabricated position. Promotion requirement follows the actual rating tier thresholds.
- Current win/loss streak and all-time best win streak are reconstructed chronologically from the committed ledger, not guessed from the six-row display window. The native ladder dialog shows position, progress and streak without leaking account IDs or tokens. The local-only ranked label remains.
- Focused test uses 36 actual authenticated participants with valid authoritative simulation endings, 7-win streak beyond display window, real rank below top 30, separate mode population, replay integrity, tampered rank/threshold rejection. Real native 1v1 match and authenticated reconnect UI test passed: position #1/2, +16 RP, streak 1 and 134 RP to Silver.

### V1572 — Actual tactical team signals in Vanguard 2v2/4v4
- Native team ping tray for real local private or ranked squads: select an actual ally gate, send HELP/HOLD/FOCUS in preparation or active combat, using the authoritative same-team signal protocol. Existing map/minimap shows the accepted position and team color; HUD reflects only signals in the accepted frame. Explicit gate selector independent of paid rival raid target, close tray with Back without leaving the match.
- No damage, gold, Ember or rank bonus. Exact server cooldown and expiry are reflected in availability. Rival team sees no signal. Wire rejects duplicate/oversized/malformed signal entries. Solo and offline AI hide team-only controls.
- Focused native 720×1280 test with eight real authenticated local clients confirms actual team-only gate 4 HELP and live wave FOCUS, cooldown, expiry, no resource changes, raid gate unchanged, no ranking, rival isolation, malformed duplicate rejection. Original full private 1v1 and 4v4 six-wave native UI regression also passed.

### V1573 — Shareable real Vanguard match debrief
- Native finished-match Summary action opens a read-only result dialog, with actual mode/arena/team size, outcome and deciding criterion, own/rival cleared waves, shrine life, KOs, paid raids, active battle duration, fighter hits, and actual ally heal count where present. A ranked receipt displays the exact durable RP delta and resulting balance only when recorded; offline/private never show ranked points. Interrupted matches are labeled honestly.
- Local explicit COPY RESULT action builds shareable text from the terminal accepted frame and authoritative result; no account ID, token or private wallet, no unsolicited posting or external communication. Back closes the dialog, not the match. Completed formation controls give way to Summary and New Match.
- Hardened result validation: terminal relative scores, active clock and directed raid counts must agree with the accepted final snapshot; numeric bounds and actual objective/combat-time decision rules enforced, no raw KO tiebreak. Actual 1/2/4 six-wave and JSON-roundtrip tests verify both perspectives, real ±16 RP, no credentials, wrong counts/time/KO/raid/death values rejected. Actual ranked native reconnect/result modal UI, copy control and Back tested; live wire regression passed.

### V1574 — Genuine smarter Veteran Vanguard offline AI
- New explicit Standard / Veteran offline selection for classic and Emerald Stair 1v1, 2v2 and 4v4. Veteran AI uses the very same legal resource/formation/worker/raid/forge commands and start budget, with denser later firing formations, early Ember investment, affordable repeated sends and stronger sustained raid pressure. It never reads the rival's hidden roster/resources and receives no bonus HP, damage, gold, Ember or RP.
- Direct actual head-to-head policy benchmark on six complete matches (both sides of classic/portrait 1v1, plus 2v2 and 4v4): Veteran won 6/6 against unchanged Standard, with genuine superior active-combat objectives/time, and asymmetric paid sends (6/5 per solo, 12/10 team2, 24/20 team4). This is reproducible source benchmark evidence, not a universal gameplay guarantee.
- Separate Veteran personal records for all four layouts, original Standard keys and existing backup schema preserved. Journal and best-wave card correctly identify records, native selected difficulty and finished debrief show Veteran. Real 720×1280 veteran portrait six-wave UI, actual legal recruit/worker, separate persistence, standard toggle restored; original standard portrait native UI and records backup regression passed. Local offline only; no change to competitive ranked roster or season.

### V1575 — Real rival raid guide and exact economic preview
- Native reachable Raid Guide for all seven original Vanguard enemy sends. Displays true catalog base HP/shield/shrine leak and actual behavior (armor, Hound surge, Shaman nearby heal, Warden protection, Scarab recharge), real unlock wave and Ember price, current own wallet/send limit, selected rival gate, exact capped additional future clear income and remaining Ember for a ready purchase. Explicit base stats, actual encounter scaling is not guessed. Available as read-only information even during battle.
- Guide never spends Ember or gold or leaks rival assets; only the existing separate legal send action pays. Closing the guide with Back leaves the game intact. Real first-clear source test confirms 110 Ember, actual armor 110E → zero and +16G future income as predicted, healer locked until Wave 3, insufficient Ember after debit; actual portrait mobile guide controls and no unintended purchase, two-wave receipts and field fit passed.

### V1576 — Exact installed proof instrumentation for new ranked and tactical UI
- Added diagnostic-only accepted signal receipts in independent CI peers; upcoming installed ranked 4v4 will send an actual HELP gate signal and require exactly its own three independent teammates to see it, no rival. Existing unflagged scenarios remain unchanged.
- Prepared optional installed native summary copy (actual clipboard readback), raid guide touch (actual 110E forecast before any purchase), and exact personal standing/streak assertions against the returned ladder and real signed RP. Explicit dialog Close controls get actual diagnostic coordinates. No gameplay mutation in informational guide or share action. Pinned Godot parse and Python compilation passed; Android checks not yet run.

### V1577 — Installed real Veteran pressure and record proof
- Diagnostic-only evidence for actual accepted Veteran AI recruits, workers, raids and forges (never fabricated action labels). Upcoming installed Veteran portrait test selects the real policy, completes actual waves, requires rival paid enemies and genuine separate saved Veteran record with Standard untouched, and copies the actual Veteran summary when prompted. Exact Python compilation and pinned Godot parse passed.

### V1580 — Competitive UX and genuinely stronger Veteran Android candidate
- Exact new Android test identity V1580, preserves all 55 prior scenarios and adds real Veteran portrait offline six-wave test and separate personal record (56 exact scenarios/26 wrappers, 59 total jobs APK +58 Android). Ranked 1v1/4v4 fixtures now verify exact personal place, population and promotion progress, result text copied only from actual accepted outcome/receipt, and real team-only gate signals in 4v4. Existing portrait fixture checks read-only raid forecast before real paid attack. All new evidence requires actual native touch and accepted game data; no public hosting or physical-device claim.
- V1571–V1577 substantive changes and focused tests are recorded above; complete exact source and installed verification of this candidate are still required, after V1570 validation. Do not release solely for version number.

### V1581 — Correct the historical private room close test to the explicit accepted interrupted outcome
- The strengthened terminal result validator introduced in V1573 properly rejects unknown reason strings. The existing private 2v2/4v4 room-start fixture used an artificial test_closed string solely to clean up its short room recruitment test after a real six-wave 1v1. Use the actual recognized authoritative invalid_state interrupted outcome for that cleanup, not a fictional reason or a relaxation of production result validation. No gameplay, rating, APK identity or release gate changes.
- Focused real network test passed again: eight authenticated clients, full 1v1 with actual paid raid and reconnect, distinct 4v4/2v2 room starts and genuine recruit, accepted terminal close with zero ranked results.

### V1582 — Repair two genuine V1570 Android evidence failures without weakening gameplay gates
- Official V1570 source passed 775/775 and the signed APK was built. The installed Dawnkeeper fixture really paid 160 gold, cast the original atlas animation and healed an ally (45 HP), then cleared wave one for 110 Ember. Its return tap used a stale pre-clear coordinate before the recap resized the screen, starting the next wave instead. A new state-keyed exact roster touch target binds wave, gold, owned count and current page to the settled on-screen control; the fixture requires page zero while still in the same wave-one preparation, with the same four fighters, worker and Ember.
- The real installed ranked 4v4 completed six waves, eight authenticated clients, unequal legal raids (19 vs 20), combat-time result and exact zero-sum RP (+16/-16). Android Godot truncated the long JSON diagnostic for the actual visible eight-row ladder, causing a parser failure. Emit the full accepted standings in bounded 420-character base64 parts with sequence/index/count and final marker; the Python fixture reassembles the entire payload and still requires all original per-player and rating checks, plus V1580 personal standing. Reject missing/duplicate/malformed parts. No change to actual protocol, ladder results, UI or competitive rules.
- Focused native source proved real Dawnkeeper first-clear reflow with the previous and current control centers distinct, real resources/roster unchanged on returning; 30-row Unicode payload exactly round trips through the Godot encoder and Android Python decoder. All eight Python harness tests passed including stale coordinates and missing/duplicate chunks. V1570 is withheld due to the failed Android evidence gates; V1580 test identity remains the next corrected candidate, pending full official validation.

### V1583 — Preserve all actual long Android modal evidence, not just the ladder
- Applied the same bounded lossless diagnostic transport to the actual Raid Guide and match debrief. The real seven-monster guide after wave one is 1,150 UTF-8 bytes, beyond the failed Android single-line limit. Decode complete tagged sequence frames; keep full rendered guide, exact earned Ember preview, no spend, original accepted debrief and real clipboard verification. Cross-tag payloads cannot mix.
- Actual native same-match source proof cleared wave one with four paid original/support fighters and one worker, opened all seven raid entries without spending its 110 earned Ember, completed the actual battle, and opened the real summary. Actual Godot-produced 1,150-byte guide, 263-byte final debrief and full 30-row Unicode ladder all decoded losslessly by the Android Python fixture. Nine Python harness tests passed including cross-tag isolation and missing/duplicate chunks. Diagnostic change only; no alteration to combat, economy, rank, public availability or APK identity. Full official Android gate remains mandatory.

### V1584 — Game-native readable tactical dialogs
- Actual V1580 Android captures showed the default gray system dialogs and a clipped raid-guide explanation despite correct full data. Replaced Vanguard raid guide, personal ladder and match summary with a native themed dark/gold modal, bounded by the active viewport, word-wrapped text, vertical touch scrolling, fixed 64px close/copy actions, and an opaque interaction-blocking backdrop. No external window chrome or horizontal clipping. Back closes each modal without exiting the battle or disconnecting a ranked account. Existing accepted guide/debrief/ladder content and clipboard action are preserved.
- Actual source test opened a genuine first-clear seven-enemy guide with 110 earned Ember, verified the panel and action bounds at 720×1280 and 480×800, no horizontal overflow, vertical scroll reached the bottom, no spending, Back, reset on reopen, and independent copy action. Ranked real local UI regression additionally confirmed Back closes the ladder while preserving authenticated connection; all 11 affected native source tests and nine Python harness tests passed.
- Added diagnostic-only live modal scroll geometry plus an installed Android fixture that requires actual swipe movement when the original guide needs vertical scrolling. New installed visual/touch proof remains pending; V1580 delivered separately, no claim that these visuals are installed yet.

### V1585 — Genuine squad gate overview for team battles
- Added one compact SQUAD action only in 2v2 and 4v4, with the new native scrollable modal. Read-only rows use accepted own-side member status, real living/total warriors by owner, active enemies/raiders by actual lane, base wave queued count and shared shrine. No rival formation, account data, individual wallet, gameplay action or rank advantage. Active view updates with accepted snapshots and closes safely with Back. Solo retains its original controls.
- Native source proof for 1/2/4 selections confirms the extra action appears only in team modes, arena and controls fit 720×1280, actual gate rows, no resource mutation. Eight independent authenticated local clients: a genuine ally purchase updated the panel; a simultaneous rival purchase stayed absent from the own-side count. Existing real HELP/FOCUS/cooldown/expiry and live wave proof preserved. All 12 focused native source regressions and nine Python harness tests passed.
- The upcoming ranked 4v4 installed fixture actually opens the squad panel after paid mobile recruits, checks its own 4/4 warriors and all four gates, closes it, verifies identical gold/Ember/count and records screenshot. Android validation pending.

### V1586 — Jump from the squad overview to a real allied gate
- Added G1–G2/G1–G4 actions inside the optional squad panel. A tap uses the authoritative arena route's actual gate coordinate and existing bounded camera zoom, closes the overview, and lets players inspect allies without changing selected formation, gold, Ember, commands or rank. Back returns to the map overview instead of leaving the match. No rival map knowledge.
- Source proof native 2v2 and 4v4 all gate buttons and map controls fit; last gate is visible at true zoom level one, no formation selection/spend, Back safely restores overview and modal. Eight real authenticated local clients: gate four focused, same accepted resources and connection, followed by original tactical signal and live combat verification. Nine Python evidence tests still green. Installed ranked 4v4 fixture now taps the actual G4 control, asserts real camera focus then Android Back restores overview with identical state; Android proof pending.

### V1587 — Immutable fighter-stat reuse without changing combat
- Reuse the exact 20 immutable role/tier stat dictionaries across original/support warriors, teams, combat ticks and accepted projections rather than allocating and exponentiating on every query. All values follow the original formula; dictionaries are read-only. No change to movement, attacks, healing, cost, roster, rank or outcomes.
- Rejected experimental per-tick lane buckets after actual wall-clock regression, so none of that prototype is shipped. Actual complete 1v1/2v2/4v4 six-wave source simulations executed three times before/after: exact winner, score, combat ticks, paid sends, hits/deaths and Elo identical; same cloud wall-clock median 5.213 s before vs 4.698 s cached (roughly 10% lower, not Android FPS). Focused 200,000 equivalent stat calls: 338,834 µs direct vs 148,180 µs cached, exact checksum, 20 read-only rows; not a frame-rate claim. All 45 Vanguard smoke tests passed, including real network, Veteran and Dawnkeeper.

### V1590 — Tactical interface, squad coordination and verified optimization milestone
- New exact independent Android test identity (no overwrite of V1580), preserves all 56 prior exact scripts and 26 dynamic wrappers, APK plus 58 installed Android validations. Actual guide modal width/scroll gesture and rank 4v4 squad panel/G4 camera touch/Back assertions extend existing installed scenarios. Game-native three modal screens, accepted own-side squad status, direct camera focus and immutable role stat cache are the actual V1584–1587 changes. 783 source scenarios; full official verification required before delivery.

### V1591 — True incoming base-wave forecast in Vanguard
- Added NEXT WAVE / RAID GUIDE switching inside the existing native tactical modal, with no new HUD row. The upcoming fixed base schedule now comes directly from the same public function that populates authoritative spawn queues. For each of the six waves, it shows the exact per-gate and team-wide base enemy count, enemy names, base HP/shield/shrine leak, tactical traits and the actual Jade Sovereign boss on waves 3 and 6. Extra rival sends are explicitly unknown until revealed. Read-only; no spend, no hidden enemy purchase disclosure, no ranked or gameplay change.
- Extended actual first-clear native portrait practice smoke: real 110 earned Ember remains unchanged; toggle between raid intel and the actual second-wave lineup, close/back, both buttons fit 720×1280 and 480×800; all 18 1/2/4 team-size wave schedules compared to the authoritative board queues, including actual boss and final-wave cases. All 45 affected Vanguard source scenarios passed (including authenticated 2/4/8 clients, ranked/debrief, Veteran and support); installed Android proof remains pending at a later milestone.
- Baseline V1590 official 783 source tests, APK and 58/58 installed Android checks verified after retrying the sole infrastructure out-of-memory failure before install; both historical checks passed. V1590 APK delivered separately to user. No public hosting or physical phone claim.

### V1592 — Compact visual squad command panel
- Replaced the long text-only Vanguard 2v2/4v4 squad list with compact Godot-native game cards: distinct gate/player identities, preparing/ready/fighting/forfeit status with color, true living and total warriors, active enemies, revealed raids and base queue counts. Shared shrine and wave are visible at the top. All four gate cards fit the normal 720×1280 modal without obscuring the gate-focus action; smaller viewports retain vertical scrolling and fixed close/focus actions. Existing accepted text is retained for exact verification, and no opponent or private-wallet information is added.
- Real source 2v2 and 4v4 test checks all cards fully within scroll viewport at normal portrait dimensions, 480×800 controls remain reachable and no width overflow; eight independent local authenticated peers verify an actual ally recruit updates the correct visual card and a rival recruit is absent. Same resources and camera/back guarantees. All 45 Vanguard source tests passed. Actual installed card count and fit assertion prepared; Android validation is pending.

### V1593 — Exact Android proof for tactical forecast and visual squad cards
- Added bounded diagnostic-only DEFENSE payload and current tab touch coordinates. The upcoming installed first-clear scenario must tap the actual NEXT WAVE button, verify the true wave-2 lineup, screenshot the forecast, return to identical raid guidance, and verify unchanged gold, Ember and warrior count. The upcoming installed ranked 4v4 scenario must verify all four visual squad cards are fully visible, then focus the actual gate and return with Android Back. Existing exact guide-scroll, actual raid/debrief and real team combat assertions remain.
- Extended genuine first-clear Godot diagnostic smoke for the actual defense tab and lossless payload, and Python tag isolation. Six affected native scenarios (including ranked and eight-client live team UI) and all nine Python Vanguard harness tests passed. No gameplay, economy, rank or APK identity change; actual installed proof remains pending.

### V1600 — Vanguard defensive intelligence and compact team coordination milestone
- Exact separate Android V1600 test identity, preserving all 56 precise scenarios, 26 dynamic wrappers and 58 installed Android validations. The true next-wave forecast and four compact allied gate cards from V1591–1592 are now included; V1593 adds exact installed touch and authoritative-state evidence. Real portrait 1v1 first clear must show the actual wave-2 lineup, restore raid guidance and retain resources; ranked 4v4 must show all four cards fully visible and preserve camera focus/Back and accepted state. All eight Python preflight suites and exact identity checks passed, including script compilation. 783 native source tests are required by the official build before APK. Never deliver before signed APK, full source, historical and installed Android checks succeed.

### V1601 — Reliable native result-copy confirmation
- V1600 installed 4v4 evidence reached the real six-wave result and tapped COPY RESULT; Android showed its system ClipboardOverlay, but immediate exact readback did not produce the confirmation. The same prior V1590 action had passed; V1600 candidate remains withheld pending full verification. Result copying now writes the exact accepted debrief once per deliberate tap, then verifies exact readback asynchronously for a short bounded period; shows COPYING then COPIED only on matching content, otherwise RETRY COPY. Prevents repeated writes, false confirmation and stale completion after dialog close/reopen. No background clipboard reads, external sharing, resource or rank mutation.
- Genuine full native offline battle terminal summary used in deterministic delayed/stale/cancelled readback tests: fourth read confirms an actual exact string, wrong text never confirms after the limit, closing/reopening cancels pending verification, only one write per tap. All 45 Vanguard native source scenarios passed, including independent authenticated ranked 1/2/4, source diagnostic, team and old modal regressions. Android proof pending.

### V1602 — Capture only settled real gate camera frames
- V1600 ranked installed attempt accepted the four full squad cards and real gate-4 camera focus, but the screenshot taken on a busy emulator still depicted the just-closed modal. Added diagnostic-only wait for two actual rendered frames and an assertion that the modal is hidden, true arena zoom is one and the selected real allied gate is visible before taking the focus capture. The original accepted focus and Android Back/resource proof remain mandatory. No new player or combat action.
- Four affected actual native source smoke scenarios passed (squad, 8-client team signal, guide modal and real terminal diagnostic), as did all nine Python harness tests. Installed evidence is still required; no claim of Android validation until a new exact verified artifact.

### V1603 — Narrow emulator-only launcher recovery
- V1600 Jade Throne installed evidence was interrupted by an Android system Pixel Launcher ANR over the functioning game home screen (actual screenshot, no Shadow Siege crash). Hardened the existing emulator-only launcher guard: verify emulator properties before inspecting any UI, require the exact system-owned Pixel Launcher text and enabled Close app button, never inspect a physical device or dismiss a game/unknown dialog. The reusable guarded tap retries only a demonstrably lost tap and still requires the genuine next native marker.
- Expanded Python preflight to 11 launcher/login tests, including exact enabled system dialog, unrelated/game/disabled rejection, physical-device noninspection and genuine marker required after one verified recovery. All passed plus py_compile. The next exact Jade Throne wrapper will use this narrow guard; no change to game content or any player device.

### V1604 — Read-only warrior inspection and exact forge comparison
- One compact STATS button beside the existing roster detail opens a native scrollable warrior inspector. Recruited units use the accepted own-slot health and forge price; compare real current and next-tier max HP, attack, attack interval, range, speed, block and shield damage, or show the actual unowned recruitment cost. Dawnkeeper's heal preview uses the identical formula as combat. Unaffordable prices and maximum tier are explicit; the panel never sends a command. Android Back dismisses it before match navigation.
- New real source scenario exercises actual native ranger selection, two accepted forge transactions, exact tier-1 → tier-2 and tier-2 → tier-3 stats, insufficient gold, max tier and all five role formulas, compact 480×800 layout, Back and unchanged accepted state during inspection. Focused board, formation and Dawnkeeper regressions passed. Prepared optional installed portrait 1v1 proof using a settled keyed touch target, exact projected insufficient-gold cost and comparison, screenshot, closed dialog and unchanged resources. Nine Python harness tests passed. Full affected suite and installed Android proof remain pending.

### V1605 — Illustrated warrior inspector and authenticated no-spend proof
- Dedicated STATS panel now presents the actual selected warrior's idle atlas portrait in a gold-framed heading, reusing the original combat artwork. The portrait updates when switching from an owned unit to an unowned support recruit, while the responsive scroll height reserves enough room for the fixed Close action on compact screens. Other dialogs keep their established layout.
- Added an exact installed diagnostic for the real rendered portrait atlas and actual selected role, plus an authenticated 1v1/4v4 source proof that inspecting an own warrior does not send a command or change server resources.
- V1604 full affected suite: 46/46 native Vanguard tests including the independent authenticated 2/4/8-client ranked/network scenarios. V1605 focused native inspector, portrait switch to Dawnkeeper, compact viewport, raid/debrief and four-card squad regression, and nine Python harness tests passed. The actual installed proof now waits two rendered frames at open/close and requires the fresh close marker with exact unchanged accepted gold, Ember, own warriors and slot, not merely an earlier state. Native authenticated 1v1 completed, 4v4 proof and installed Android remain pending.

### V1610 — Illustrated tactical forge and stable native Android milestone
- Exact separate V1610 APK identity with all 56 versioned scenarios, 26 dynamic wrappers and 58 installed Android validations preserved. The next portrait Vanguard match must show the actual owned VANGUARD atlas preview, unchanged resources after a real Close tap, and exact next tier HP/attack and unaffordable price. Existing base-wave forecast, compact four-card ranked squad, genuine focus, full six-wave result, earned raids, exact copied debrief and ladder proof stay mandatory. The exact Jade Throne fixture uses the narrow emulator-only Pixel Launcher guard from V1603; no real device or game crash is hidden.
- V1604 full 46/46 affected native scenarios passed. V1605 six focused native scenarios passed, including complete authentic 1v1 and 4v4 with independently authenticated peers, genuine pre-wave inspection and unmodified economic state. New source count is 784. Official full source, signed APK, historical and 58 installed checks must all succeed before delivering V1610.

### V1611 — Obsidian Foundry original portrait Vanguard arena
- New playable 1v1 rehearsal map: 15×19 (285 cells), 47-cell continuous eight-turn route, 41 legal distinct formation slots; compared with Emerald Stair's 33-cell route, an entirely new volcanic fortress board with more room to deploy and reposition. Both sides use exactly the same authoritative route. Preserves original classic, Emerald Stair, 2v2/4v4 and Season 1 ranked rules. Foundry is explicitly offline only at this step; private/competitive server queue rejects it. Standard and Veteran records remain independent and the actual debrief names the arena.
- Original generated top-down obsidian fortress floor (1114×1411 source) with molten borders and copper details, actual ember road, gate and shrine visuals, exact 1215×1539 runtime and 3240×4104 enlarged archival derivative (not native 4K). Runtime import quality 0.99. No painted fake road; draw the true authoritative winding route and initial warrior reach. Three map choices on the native 1v1 menu, shorter explanatory text and adaptive map preview in 480×800; existing zoom, pan, minimap and Back.
- Verified actual six-wave 1v1 match with paid fighters, earned-Ember raid, true hits and separate personal record; reject malformed geometry/illegal slots; art dimensions and hashes, true native selection/zoom/minimap/paid recruit and compact layout, classic/portrait/board/records/Veteran regressions. Installed Android proof remains pending.

### V1612 — Foundry heat vents and native touchscreen control
- Six actual heat-vent cells on the two long central Foundry road sections accelerate unblocked foes by 30%, using the real inherited battle path speed factors. Same exact rules on both sides; ordinary classic/Emerald and ranked remain unchanged, blocking still stops engaged enemies. Gold-orange directional chevrons render from the same authoritative cell list; live threat caption, map preview and selected-slot guidance explain their effect. Original generated volcanic art and ember shrine retained.
- Actual spawned scout measured 0.037333→0.048533 route cells/tick at marked vents, exactly ×1.30, not an invented visual effect. Full six-wave Foundry and existing Emerald matches, native touch selection, actual two-finger pinch 1×→1.7×→2.35×, one-finger drag moves camera without selecting/buying, return to overview, minimap and prior shared 2v2/4v4/Grand pinch proof all passed. No new ranked eligibility.

### V1613 — Real authenticated Obsidian Foundry private duel
- Added explicitly negotiated Foundry capability to the existing loopback-only authenticated host/client. Private invitation accepts Foundry at 1v1 only; mismatched arena/size and old clients without the capability are refused server-side, including direct packets. Host retains the same original classic/Emerald ranked allowlist, and the new map is hidden in ranked selection; direct ranked requests for it fail. New clients still negotiate old hosts without Foundry. Reconnect preserves the exact Foundry geometry and own-seat rights, never rival resources.
- Actual independent-client proof used a host with competitive lab enabled: legacy capability omitted and raw Foundry queue refused; raw ranked Foundry refused; mismatched invitation denied; authorized private Foundry clients reconnected and completed six waves, earned raids and equal accepted result with zero ranked ledger entries. Actual native private UI also finished six waves against independently authenticated opponent. Existing Emerald network/reconnect and ranked native ladder regression (1000→1016 RP) passed. Installed Android proof pending.

### V1614 — Installed Foundry camera, heat and actual six-wave preparation
- Prepared exact native Android harness for the new map in both offline and negotiated private modes: exact 15×19/47 cells and actual volcanic atlas, real heat-vent draw marker, two explicit zoom levels and real single-finger swipe changes authoritative-view camera focus while 600 gold, zero warriors and selected slot -1 remain unchanged; Android Back must restore overview. Existing minimap/initial formation proof retained. Actual late defensive formation at slots 34/36/38/40 deliberately lets foes reach heat vents, so installed offline must observe existing true road-speed 130% marker, not just a painted warning. Both actual late-formation six-wave native offline and authenticated private UI passed.
- Full 52/52 Vanguard scenarios passed on V1613, including prior ranked 1/2/4, existing private and all new Foundry tests. V1614 late-formation and Python evidence checks (10/10) passed; official installed proof remains pending.

### V1615 — User-reported fixed-map and missing Legion controls corrective pass
- User reported being unable to zoom/pan and not seeing a builder/send controls in 4v4. Added a prominent direct VANGUARD CLASH / LEGION STYLE entry adjacent to CUSTOM GAMES high on the Modes screen, visually distinguishes classic ranked TD, and moves the existing Vanguard custom card to the first position. No new title-screen clutter or removal of modes; new Foundry personal records included.
- Actual Vanguard camera now auto-zooms on deliberate one-finger drag from overview, preserving the touched world anchor and never treating a drag as a purchase. New FULL MAP toggle expands the true battlefield by hiding only the action panel, then CONTROLS or Back restores all actions; existing zoom buttons, pinch and minimap remain. Built-in raid readiness checkmark reflects exact authoritative Ember affordability and legal wave/phase, next-wave instruction and worker tooltip explain actual economy. No spend without deliberate purchase.
- Native 4v4 mode-entry test exercises real direct Legion card, actual 729-cell overview swipe to zoom, expanded field and pan, controls restoration without economy/placement mutation, actual worker→110 Ember→selected rival gate send in 4v4; all eight focused tests passed including other modal/minimap/squad/Foundry/entry/ranked regressions. Physical-device issue remains unconfirmed until user tests new APK; installed proof pending.

### V1616 — Visible animated Vanguard Builder
- User's screenshot confirmed they had opened classic 4v4 AI (three waves, gold sockets, independent 10×8 field), not the Legion-style Vanguard mode. Vanguard now has a distinct player-controlled visual forge Builder during preparation, with four original transparent poses (idle, two walking poses, actual hammer) that follows a legal own formation-slot tap. BUILD is the explicit recruitment button. Builder hammer only follows an accepted own recruit or forge in the real match projection, never a speculative or failed request. It is a placement avatar, not a combat unit, cannot buy automatically, and disappears during combat/ready. Existing exact server economy and competitive fairness unchanged.
- Original 1254×1254 generated sheet, 1024×1024 normalized four-pose runtime with common 460/512 foot baseline, 4096×4096 enlarged master (not native 4K). Six actual native inspector/camera/formation/support tests passed, including 4v4 real builder traversal, no spend until separate BUILD, hammer after actual 125 gold payment, no ally slot control, no combat presence, all poses distinct/hash-verified.

### V1617 — Illustrated game-mode hub, clearer classic camera, full-map and Builder proof
- User's exact screenshot confirms classic 4v4 AI, not Legion. Game Modes now opens a curated hub with three large illustrated game choices (Campaign, Vanguard Legion-style, Custom Games). Extra difficulty, featured/mirror and crossroads shortcuts are folded behind one CHALLENGES & DIFFICULTY control; training/survival, classic PvP and all prior game functionality still reachable. Opening extras collapses primary cards to their previous compact heights. Native title screen keeps its four actions, and the primary entry reads GAME MODES. Existing native and installed fixture paths use actual extra-menu taps, not hidden controls. Custom list emphasizes Vanguard, clear distinction from classic.
- The precise classic team-practice onscreen header now says CLASSIC TD, larger ZOOM +/TEAMS touch targets, and a deliberate overview swipe auto-zooms without a placement; real release commits a legal guardian, canceled/dragged gestures never spend. Existing ranked online rules unchanged. User's V1610 device screenshot explained mode mismatch; physical-device verification remains pending.
- V1620 installed Foundry proof will use the true direct Vanguard illustrated entry and actual MODE_EXTRAS false marker. Real FULL MAP expands, overview swipe zooms while no resource or selection changes, close controls and Back restore view; actual Builder's idle and hammer atlas only after accepted paid recruit. The new independent private Foundry case and old ranked grand proof will exercise these genuine controls. Nine mode/entry/feature regressions and seven classic camera/team practice regressions completed successfully; all prior Foundry and Builder focused tests passed.

### V1620 — Native illustrated mode hub, actual Builder and Foundry test milestone
- Separate test package V1620 contains V1611–V1617: Obsidian Foundry with original painted map, six real heat vents, actual dual-client unranked private 1v1 and distinct records; clarified classic TD versus Legion-style Vanguard, large illustrated mode hub and grouped secondary choices, direct Vanguard entry, visible moving and accepted-build hammer avatar, full battlefield and drag-to-zoom. User's actual screenshot confirmed they had opened classic 4v4 AI (three waves and individual maps); clarified it does not have enemy sends. Current release addresses discoverability and device camera usability, not yet the newly requested two side-by-side camps and per-wave random draft rules.
- Exact workflow: 58 versioned scenarios, 27 dynamic wrappers, signed APK plus 60 installed emulator jobs (61 total). Added independent Foundry offline and private Android cases; prior 58 installed checks preserved. Both verify real art, actual swipe and Builder, complete six waves and earned attacks; offline verifies actual heat movement and separate record, private verifies independent client. Existing Grand 4v4 private case verifies full map, swipe and actual Builder. Previous guide, ranked ladder/clipboard and squad proof remain mandatory. 793 native source tests expected; 9 Python preflight suites, exact identity, YAML 61 jobs and py_compile passed. Do not deliver before all official source, installed Android and historical validations plus signed exact package.

### V1621 — Isolated true Legion Camps authoritative foundation
- User explicitly requested four players in one camp on the left, four on right, each their own construction square; five random tower choices renewed each round or freely selected. Added separate Legion Camps model, no ranked eligibility or alteration to Vanguard map/rules. Two symmetrical 27×27 boards, four disjoint 13×13 construction squares per camp, actual legal off-road pads only within own square. The common route is derived from same rotated path. Combined overview geometry is 57×27 with mirrored rival-side coordinates. Purchase on owned pad, actual fighter rallies to corresponding route on combat.
- Twelve actual balanced warrior role specs (including seven new roles isolated from existing four/five-role roster), paid gold purchase/forge/release, real attack/range/speed and ranged release/impact, private worker/Ember and rival gate send. Random draw exactly five unique from 12 each round, guaranteed functional frontline and ranged, refreshed set, deterministic paired-lane parity with no client-provided options. Free Pick all twelve. Existing Vanguard retains exact allowed roles and prior stats.
- Verified 32 seeds × 4 lanes × 6 waves for distinct renewed five picks; wrong choice and invalid/cross-seat pad refused without spending. Eight authoritative seats completed actual six-wave proof with true fights 1130/1184 hits and 5 paid target-gate raids, independently accepted result; Free Pick actual Runelord 200 Gold transaction and old mode rejects it. Seven existing Vanguard board/wire/projection/projectile/heal/stat/Foundry regression tests passed. Foundation only, no native public entry yet; next real long-form King/continuous lumber/rally and dual-camp presentation.

### V1622 — Authentic long-form Legion Camps: King corridor, continuous lumber, 30 waves
- User asked to study Warcraft III Legion TD. The original designers describe towers coming alive, and the archived map quest log describes lumber-funded summons, per-level income, King defense and Prophet Random renewed towers. Research: https://beta.legiontd2.com/updates/the-story-of-legion-td/ and https://wc3map.com/maps/legion-td-mega/legion-td-mega-3-43d-56841/ ; mechanics only, original Shadow Siege assets/rules.
- New mode now has two 27×36 camps, each four disjoint 13×13 deployment squares leading through four 39-cell roads into a true shared 21-cell King corridor (60 cells total route), mirrored 57×36 combined overview. Default 30 original curated increasingly diverse waves, six-wave quick rehearsal explicit. Champion waves; no copied enemy order. Real leaking enemies stop and attack their team's King; King actually strikes them and earns bounty, surviving fighters can rally into the shared corridor to help allied leaks. King HP 800, three shared paid attack/health/regeneration upgrades using earned lumber, capped. Existing Shrine-leak and Vanguard/ranked rules unchanged.
- Lumber now generates on actual server combat/preparation ticks, 2/second plus 3/second per paid worker, bounded; suppress inherited Vanguard post-clear Ember payout and use genuine per-wave gold income from paid sends. No hidden resources, no external money or automatic premium advantage.
- Genuine full 30-wave Free Pick eight-seat authoritative match completed, both camps cleared 30, 18 targeted paid opponent sends, 5093/5252 real fighter hits and combat-time outcome. Separate actual unopposed spawned wave reached King, stopped, struck and was struck; actual 20s worker 100 lumber vs 40, paid shared attack upgrade and no unauthorized health upgrade. Random six-wave mirrored draft proof still passed, both contain exact paid placement, no ranked change. Native UI and network for this new distinct ruleset still pending.

### V1623 — Real tower-to-fighter rally, private/public dual camps and actual offline AI
- Own square buildings transform into real moving fighters at wave start. They physically traverse from accepted bought pad to their lane at a role-derived rally speed, cannot attack, heal or block until deployed, then participate in original combat. Existing Vanguard fighter behavior remains unchanged.
- Dedicated Legion projection publishes the actual builds and combat of both camps with separate 4-seat squares, current phase, health and King stats; private view exposes only player's own gold, lumber, workers, next five choices, exact forge/refund, own send and upgrade prices. No rival account, wallet, draft seed, future hidden send, allied private price or upcoming purchase fields. Both teams still authoritative identical rules.
- Actual offline practice controller uses seven independent legal seat AI planners, current random/free picks, same earned resources and real rival sends, with local player commands. Full 30-round proof still passes with real moving rally (5105/5261 hits, 18 sends); real human + seven AI six-round random proof completed, 16 actual sends each camp, genuine visible opponent fights and unchanged private data; direct builder deployment before firing and actual projection verified. Existing Vanguard projectile and Foundry regressions passed. Native dual-camp visual UI and local multiplayer still forthcoming.

### V1624 — Native Legion Camps dual battlefields and real playable 4v4 UI
- New independent native arena renders the actual two opposing camps left/right simultaneously, mirrored right camp, four outlined player squares per camp with labels, real units/projectiles and common King corridor. Own square has visible legal construction pads, placement Builder, direct MY SQUARE and BOTH CAMPS navigation, three meaningful zoom levels and auto zoom/pan from overview, FULL MAP expanding battlefield; no opponent placement. Actual Kings have current HP bars. Original new painted 1086×1448 fortress floor aligned to four 13×13 squares and lower shared King hall, optimized 1152×1536 runtime, enlarged 3072×4096 archival derivative (not native 4K). Roads are the genuine geometry, not painted fake routes.
- Standalone native Legion Lobby has Random 5 renewed each wave vs Free Pick 12 with visible paginated chooser, default full 30 waves or quick 6, AI rehearsal 3 allies/4 rivals clearly labeled, gold/lumber/worker controls, actual build/forge/sell, send to selected rival square, shared King upgrades and READY. Live projection, no invented resources. Actual native test played random roster from real owned pad, paid Builder construction, worker, full map, actual AI wave and new five picks; switched to Free Pick, paged through 12 and did real 200-gold Runelord purchase. Native test passed at 720×1280. Direct application menu entry, persistent separate record, authentic private network and installed Android verification remain forthcoming. Current published V1620 still being checked; V1624 is staged only.

### V1625 — Direct native Legion Camps entry and separate offline records
- Primary illustrated game-mode card now explicitly opens **Legion Camps 4v4 Random 5 / Free Pick**; separate Vanguard and classic PvP remain available. Also first in Custom Games (now 11 modes plus variants) and in Team filter, not listed as ranked or real private until those services are built. User's requested Legion mode no longer shares the classic 4v4 route.
- Real offline terminal rewards tracked in distinct 4 record categories: Random/Free × full 30/quick 6. Validated King health bound, true clears, outcome and combat time; no campaign or original Vanguard records overwritten, journal captions and backup/restore preserved. A complete real random six-wave human/7-AI run saved exactly one Random6 record and did not touch Random30/Free6.
- Seven focused native source tests passed including direct illustrated Legion entry, existing Vanguard path and 729-cell camera, actual dual-camp UI with 8 squares and Random/Free draft, six-wave offline record, all 12 custom cards fit/filter, existing journal/backup and classic mode path. New original map/Builder still source only; authentic private network, further role animations, performance and installed Android proof pending. No new public host or payments.

### V1626 — Authentic private Legion Camps server and eight-client match
- Dedicated, strictly loopback-only authenticated eight-seat service. Exact independent dual-camp geometry and bounded frames, private own-seat draft, wallet, forge and paid-send state; public camp frames whitelist visible fighters and effects only. Room negotiates the same Random/Free policy and six/thirty-round length; incompatible or non-negotiated requests, classic ranked operations and forged formation fields are denied. Own commands use server sequence, rate and real earned resources; reconnect uses saved authenticated identity and restores exact seat/geometry. No score/RP submitted by client and no public host.
- Real native WebSocket proof with eight independent clients, genuine paired Random 5 choices and new round draft, paid construction and workers, actual earned lumber raids, reconnect to the same right-side seat, six completed waves on both camps and identical server result for all eight users; existing ranked ledger remains empty. Exact JSON geometry/frame and terminal result validation proof rejects a forged pad and private wallet leak. Dedicated local dev entry on port 9085 uses separate account data. Legacy ranked/Vanguard untouched.

### V1627 — Real Legion private room in the native game interface
- Native direct Legion selection now offers offline or a clearly labeled private-local test room. Same two-camp arena and selection, no local pause/speed, no client spends or invented state; host ACK and server snapshots update the actual paid Builder, wing, worker, raid, and King controls. Right-camp ownership and camera mirror use exact numeric wire coordinates; YOUR KING follows actual team instead of always left.
- Native 720×1280 smoke opened a real local room with eight independent authenticated clients, actual right-side paid pad recruitment/worker and genuine wave, no offline controls. Offline Random5/Free12 UI, both maps, hub, filters, existing Vanguard camera and exact wire tests passed. Android debug diagnostics report real touch controls, owned pads, current state, both camps and camera. Existing Foundry Android fixture now enters distinct Vanguard through Custom Games, so direct Legion cannot accidentally launch old rules. No public host, no device testing claimed for this staged version.

### V1628 — Original animated Legion King, linked to real combat
- Replaced the temporary Akira portrait with a distinct gold/lapis crowned King, original four-pose transparent art generated at 1312×1199; normalized 1536×1536 runtime atlas (768-cell), archival enlarged 4096×4096 derivative, not native 4K. Both camps draw the genuine King with mirrored sprite, real health and authoritative idle/windup/slash/recovery pose. Slash only during the real King cooldown after his actual attack; recovery and anticipation follow that cooldown and an active enemy in range, not a cosmetic timer. The existing damage, health, regen and costs remain unchanged.
- Four focused source tests passed: actual spawned attackers reached King, real strike effect and health loss, all four poses, exact private wire round-trip, native offline Random/Free and actual right-camp private UI. Original source/master/runtime hashes retained.

### V1629 — Installed Legion verification preparation and real external peers
- New exact Android touch harness targets the direct new Legion entry, both camps/57×36, real overview swipe and full-map control, actual own square and paid Random 5 fighters/worker, next-round changed draft, lumber-funded raid, six-wave result, and Free Pick 12 with paged Runelord. Separate native private path exercises right camp, host-confirmed actions and seven genuine other WebSocket clients; no offline speed/pause on private match. These Android checks are prepared, not yet run.
- Added external headless peer program so the installed Android client connects to seven independently authenticated clients in a separate process rather than bots or direct server mutation. Source proof launched actual external process, filled both camps and began a real paid combat wave with eight accounts. Two Python parser/strict incomplete-log tests passed. V1630 will integrate the installed scenarios without removing prior tests.

### V1630 — Exact native Android milestone prepared for Legion Camps
- Rolled only Android test identity to 1630/1.6.30-native-test; all 58 preceding scenario entry points retained, plus two new installed Legion checks for a total of 60 exact scenario scripts, 28 dynamic wrappers and 63 CI jobs (one APK/source job plus 62 actual installed Android jobs). Added packaged native Legion arena and King asset gates and exact new harness proof checks; original assets/dimensions and legacy scripts unchanged.
- Python identity, all nine preflight suites (53 checks), all scenario py_compile and YAML job count passed. 802 native source smoke tests started; full source result and exact installed Android CI remain pending. This milestone is staged, not a released APK; no phone or public multiplayer claim.

### V1631 — Authentic Legion Duel 1v1 rules foundation
- Added a true one-square-per-team 1v1 variant of Legion Camps: dedicated 13×23 field with one full 13×13 construction sector, unique orthogonal winding road continuing to its own King corridor, 320 HP King and 40-health upgrades sized for one player, same twelve roles and mirrored Random5 reroll, real worker production and paid raids. Constructor default remains unchanged four seats and 800 HP per camp. Gate 1 is rejected in the one-lane mode, only genuine opposing lane 0 is legal.
- Source duel test completed all 30 actual waves with paid opposing raids and verified mirrored Random5 choices; all previous four-seat draft, deployment/projection, wire and King tests preserved. This is model-only until dedicated private wire, UI and installed Android proof; existing V1630 exact release remains running in GitHub CI.

### V1632 — Strict 1v1 projection and wire
- The same independent Legion protocol now validates either exact 29×23 duel geometry and one owned square or unchanged 57×36 eight-square geometry. Both camps publish only genuine visible fighters, effects, King state and scores; each seat's private wallet/draft/forge/send remains isolated. Exact lane, pad, frame coordinates, solo 320-HP King scaling and terminal result are size-aware. No extra fields or rule changes in existing 4v4 frame. Real six-wave duel with earned raid, forged seat/pad/coordinates rejected, wire result, and pre-existing 4v4 wire and Native UI tests passed.

### V1633 — Corrective Legion visual and actual paid-send verification
- V1630 Android offline completed with actual Random5/Free12, worker, camera and six waves, but inspecting the installed screenshots exposed a real compositing defect: generic right-camp letterbox painted over the entire left ground and its fighters. Do not deliver that APK as finished. One arena backdrop and strictly local camp borders now prevent the second layer from covering the first. Native layer test validates actual order and own-square camera. Added screenshot pixel checks on real installed overview (both camp interiors) and zoomed own square; rejected the actual prior V1630 dark screenshots (left median 15 and bright coverage 3.4%, right median 72.33 and 96.1%; zoom dark median 21.67). Synthetic positive/negative PNG preflights passed.
- Private installed V1630 host really accepted the 110-lumber raid (HUD 155→50 with +5 production), but stale HUD baseline made the test fail. Exact authoritative purchase receipt now includes before/after lumber at the same simulation instant, wave, kind, gate, cost, and own seat; arithmetic and ownership validated. Both offline UI and private ACK report this true receipt, installed harness asserts 110 difference and target gate, not timing-sensitive snapshots. Existing four-seat offline projection, native UI, solo wire and layering smoke passed. Eight-client source test also reserves the worker cost against real random draft (rather than requiring an unaffordable four purchases); full network rerun pending. No public deployment. Corrective exact Android milestone next.

### V1634 — Corrective signed Android milestone
- V1633 eight independently authenticated client source match rerun passed all six waves, actual paid exact receipt, same-seat reconnect, and shared result/no RP. Native rendering layers, original offline and duel wire tests passed as documented. APK identity 1634/1.6.34-native-test; retain all 60 exact scenarios, 28 dynamic wrappers, 63 jobs and add real pixel visibility and precise paid-raid receipt checks to both installed Legion jobs. Ten Python preflights, exact identity and py_compile passed. Expected 805 source smokes; full exact source and Android are pending. V1630 is withheld due real visual defect and failed private fixture; do not claim complete until corrective installed screenshots and all controls pass.

### V1635 — Genuine private Legion Duel rooms
- Capability-negotiated solo size, room policy and round count; same actual isolated authenticated private host, same paid command and reconnect path. Existing clients without duel capability continue using original 4v4 packets and default size, and cannot request or receive solo match frames. Same room rejects size mismatch. Two actual authenticated WebSocket clients completed the real six-wave 1v1, exact paid send only to opposing lane 0, opposing gate 1 rejected, real reconnect to seat, same authoritative result, no RP. Full eight-client 4v4 source regression passed too, preserving original rooms and private state. Not yet in UI or installed APK.

### V1636 — True solo practice, separate records and original royal duel art
- Offline Legion Duel 1v1 uses the same real authoritative model against exactly one scripted rival, with owned squad, worker economy and one opposing gate. Distinct duel Random/Free and 6/30 personal records, 320-HP King limit plus upgrades, exact checked backup and restore; no corruption of 4v4 history or campaign. Actual six-wave duel practice completed with paid send; records, backup, and earlier eight-seat practice regression passed.
- Original gold/lapis portrait royal fortress art generated at 941×1672; optimized 868×1536 runtime and enlarged 2315×4096 archival master (not native 4K). The open square and ceremonial King court support real runtime-rendered routes; hashes stored, art integration in next UI version.

### V1637 — Native playable Legion Duel and 4v4 in one game hub
- Direct Legion game card now offers a simple 1v1/4v4 selector before Random5/Free Pick and full30/quick6. Actual solo arena 29×23 displays both 13×23 camps, original royal portrait terrain, full owned square, correctly mirrored right side, two real Kings and same touch camera, fullscreen, worker, Builder, and paid raid controls. Solo target gate is fixed (no irrelevant gate picker). Same private UI negotiates selected size and clearly labels two or eight actual local test players; private doesn't expose offline pause or speed. Old 4v4 behavior and main menu preserved.
- Native test used actual 1v1 selector, original art, owned paid pad build/worker, actual two-client authenticated private match with right-side own pad and first wave; previous native 4v4 offline/private, mode hub, custom filter and renderer tests all passed. Android duel proof still forthcoming; do not claim online/public or user-device testing.

### V1638 — Real installed duel test preparation and external one-peer host proof
- Exact new Android touch harness for authentic 1v1 on original portrait field, both camps/29×23 and 320-HP Kings, own-square zoom and actual screenshot brightness, real paid Fighter/worker, paid opposing-lane receipt and six actual waves; Random5 offline rerolls and Free Pick private using a distinct one-peer helper. Existing seven-peer helper default unchanged. Source tests launch the actual external one-client and seven-client Godot helper processes against the isolated host; both connect/authenticate and begin true waves. Python parser/pixel preflight and compile checks passed. APK installed 1v1 validation not yet launched; V1634 correction is official CI milestone under way.

### V1639 — Original animated Rune Lord warrior
- One distinct original purple/gold rune mage with nine true idle/walk/cast pose artworks, generated at 1246×1263, normalized 1536×1536 runtime atlas with 512px cells and real aligned foot baseline, archival enlarged 4096×4096 master (not native4K). Clean alpha and isolated poses. The Legion-exclusive Rune Lord now selects actual walking/cast frames from his authoritative motion/attack, rather than bobbing a static guardian portrait; actual Frost projectile and hit remain unchanged. Other roles and all existing combat rules unchanged.
- Real source fight purchased Rune Lord, witnessed multiple walking/attack poses, actual combat projectile and damage, selected correct atlas regions; final cleaned atlas imported. Both native 1v1 and 4v4 UI regressions passed.

### V1640 — Exact future Android milestone for playable 1v1
- Version 1640 identity, all 60 V1634 installed scenario scripts preserved, plus genuine Legion Duel offline and private installed scripts. Total 62 exact scenario entry points, 29 dynamic wrappers, 65 jobs (64 actual installed Android checks plus APK/source), expected 810 source smoke tests. Authentic 1v1 terrain and Rune Lord original atlas included in APK packaging gates. Two new Android checks cover real visible one-square camps, 320-HP Kings, Random5/Free Pick, earned worker send, six actual waves, two genuine private accounts; 4v4 pixel/receipt proofs retained.
- Ten Python preflight suites, exact identity, py_compile and YAML job count passed. All source additions were independently exercised in V1635–1639. Staged only: official V1634 corrective Android CI is still running, so V1640 is not an available download.

### V1641 — One-tap scout camera for every actual Legion square
- Added compact actual 8-seat/2-seat shortcuts in battle, own/ally/rival labels and real ready or visible enemy counts. One tap jumps camera to exact real square (right camp mirrored) without any spend or foreign construction. Scouting a rival or ally clears selected pad so the player cannot accidentally buy in an unseen own square; MY SQUARE restores actual build area, BOTH CAMPS restores overview; all usual touch/zoom/fullscreen controls retained.
- Native 720×1280 source proof tapped all side types, actual 4v4/1v1 geometry, no spend and no foreign build, real own paid tower, actual ready badge and overview. Existing offline 4v4, native private 8-account and duel native UI passed. Installed Android visual check still pending for this staged change.

### V1642 — Original animated Stormshot archer
- New distinct original cobalt and silver archer, nine true idle/walk/draw/aim/release/recovery artwork frames, original 1263×1246 source, optimized 1536² runtime atlas (512-cell aligned feet), enlarged 4096² archival derivative (not native 4K). Alpha cleaned, no neighboring pose fragments. Uses actual authoritative walking/cast pose; arrow release is the genuine pose-2 event, actual arrow travels and hits, not a glow-only effect. Rune Lord and other role stats unchanged.
- Source actual paid Stormshot fight exercised three+ real movement and attack poses, launch at pose 2, moving projectile and actual impact. Rune Lord and native 4v4 UI regressions passed.

### V1643 — Public tactical wave intel and real fighter stats
- One compact INTEL button opens scrollable native modal with actual scheduled regular enemy composition per lane and per camp, boss/armor/shield/healer/fast tags from original enemy database, and current selected fighter tier HP/damage/attack interval/range/block/speed, shield multiplier or actual heal ceiling. Uses exact same public wave table and role tier formula as host simulation; warns that purchases by the rival remain hidden until arrival. No private server changes or extra fields. Read-only, Android Back closes the modal before changing camera/match.
- Source tests compare all 30 real queue rows for 1v1 and 4v4, all 12 roles and four levels to actual combat formulas, reject synthetic hidden raid influence and exercise real native button/modal/back/no spend. Scout camera and both native offline 1v1/4v4 regressions passed.

### V1644 — Authentic raid shop information and capped income preview
- INTEL now has a secondary RAID GUIDE tab with actual seven monster names, host-derived lumber costs, exact unlock wave, affordable/locked/preparing state, current target and sends remaining, own lumber production and exact capped ongoing gold income benefit. The actual send buttons show price and incremental income; own last real purchased raid receipt shows wave, target and cost. No secret enemy purchases exposed and no new network fields. Switching tabs or closing remains read-only.
- Source verifies all seven prices/unlocks/income from real host table, true earned 110-L paid raid and actual +16 income, capped gain at 59 income, exact receipt, real native guide toggle and no spend. Existing public intel and 4v4 private/offline UI tests passed.

### V1645 — Original heavy Ironclad tank animation
- New distinct original black iron and bronze tank character, nine actual idle/walk/hammer-raise/impact/recovery frames; original 1312×1199 transparent generated source, normalized 1536² runtime sheet with aligned 512px cells, enlarged 4096² archival derivative (not native 4K). Slightly larger tank silhouette preserves actual feet/HP bar. True movement/attack pose selects the atlas, same 520 HP, block-two, and actual melee strike at pose 2 (no damage/balance change).
- Actual solo combat test watched the genuine shield/hammer fighter walk, block foes, and land real melee impact at pose 2, not a projectile; Stormshot, Rune Lord and native 4v4 UI regressions passed.

### V1646 — Real King threat alert, clickable King camera, genuine combat effects
- Derived local/public approaching and attacking foe counts from exact authoritative routes and the real King attack threshold. Both clickable HP headers show own/rival King health, color and actual near/attack count; tapping focuses the respective King, mirrored across camps, clears selection and does not spend. Visible warning rings and original gold sword arc/red impact rings only occur on actual enemy/King hit effects, not on a fabricated timer. No extra wire fields or gameplay/balance change.
- Actual unopposed solo wave drove monsters to the King, observed approach and actual King damage, successful counterstrike, true alert/HP, own/rival camera and no spend. Previous 4v4/1v1 native UI, paid send guide and scout shortcuts passed.

### V1647 — Independent, authenticated Legion seasonal ranking foundation
- Server-only durable Legion ladder, separated into 1v1/4v4 × Random5/Free Pick, full 30-wave matches only. Explicit trusted fresh-match authorization is required; private rooms, offline practice and quick six never earn RP. Ledger replays verified actual terminal host outcomes, duplicate match IDs rejected, rank determined by clears, King HP, and combat time (not extra kills caused by sends). Balanced team-average Elo, abandoned player cannot gain RP from teammates and receives bounded penalty. Original classic/Vanguard profiles remain unchanged; no public deployment or ranked queue enabled yet.
- Source test completed an actual full 30-wave duel with paid raid, forfeited a real started 4v4, checked four separate mode ratings, winning-side abandonment penalty, replay/history/duplicate prevention, corrupt storage and failed file write preservation; private/quick cannot rank. Exact source proof passed.

### V1648 — Fair independent Legion matchmaking model
- Server-only pure matcher reads authenticated account entries and authoritative separate ladder ratings. Four isolated pools (solo/camps × Random/Free), deterministic oldest eligible cohort, 125 starting rating window expanded after actual wait up to 500, requires mutual compatibility, rejects duplicates/invalid entries and does not block other compatible groups behind unmatched players. Exhaustive equal-size team partition for eight players minimizes team rating gap, then worst paired lane gap, with deterministic seat order.
- Source tested real mixed pools, exact 0-gap balanced 4v4 example, separate 1v1, no policy mixing, wait expansion and duplicate/invalid account rejection. No public matchmaking host enabled; next version connects this to trusted local rank queue.

### V1649 — True local Legion ranked matchmaking, actual two/eight-client proof
- Optional explicit trusted host `--ranked-lab` on existing loopback-only Legion server enables separate durable ladder. Default still private unranked; old clients remain compatible and cannot opt into ranking without negotiated capability. Server queues authenticated players by 1v1/4v4 and draft policy, uses host-only ratings and fair balance, full30 only. No client declares winner/rating or chooses team in matchmaking. Ranked terminal host result is exactly once persisted; receipt plus public leaderboard and own recent history validated, no public hosting or classic ranking changes.
- Actual two independent connected clients queued in separate Legion ranked pool, started full30 game, real disconnect grace then forfeit produced +16/−16 and reconnect own history. Actual eight independently authenticated queued clients formed true balanced Random4v4, genuine wave and team forfeit, four winning and four losing durable rating receipts, separate ladders. Existing private 1v1, private eight-client native UI and ledger regressions passed. Ranked UI and installed Android proof remain forthcoming.

### V1650 — Native local ranked Legion queue and ladder
- The dedicated private Legion screen now exposes a ranked queue and ladder only when the trusted local host explicitly offers ranked capability. Toggle hides room code/team choice, locks full30, queues authenticated 1v1 or 4v4 by selected Random/Free pool. Actual rank status shows own RP/tier/W-L-D and streak, top10 and recent results; the real finished game reports exact host RP or unrecorded outcome. Default private screen remains unranked, existing offline and private controls unchanged. No public backend or internet ranked service is deployed.
- Native 720×1280 test used actual UI connect/register, visible capability, 1000 RP, ranked toggle, genuine matchmaking against an independent local client, paid tower, actual wave and opponent disconnect/forfeit, +16 RP result, return to real 1016 RP ladder. Existing offline 4v4 and actual private 4v4/1v1 source UI tests passed. Installed Android ranked proof forthcoming; no new APK claimed.

### V1651 — Visible Free Pick pages, corrected 1v1 installed scenario and ranked Android gates
- The V1640 Android build completed 64/65 jobs; the independent private duel test timed out because its chosen Windrunner was on Free Pick page 2, but the test never pressed NEXT. V1640 was withheld. The native build selection now always shows the actual page (1/3, 2/3, 3/3), switches immediately to an on-page choice, and cannot silently build a previously hidden role. Exact installed tests now navigate both directions to the actual desired fighter, verify the selected page and role, and require a genuine paid purchase; six-wave duel coverage is retained.
- Added two installed local-ranked scenarios: true authenticated 1v1 Free and 4v4 Random matching, full30 start, genuine paid fighter and combat, deliberately disconnected rival team after a real wave, real grace period forfeit, +16 RP and independent reconnect ledger history. Not a claim of a full30 installed playthrough or public matchmaking. Source actually exercised both external peer groups (one and seven independent real clients), their real first wave and exact persisted winning/abandoned ratings. Native pager, ranked UI, scout, raid intel and King alert focused source tests pass.
- Exact V1651 APK gates retain all prior 62 versioned scenarios and 29 server wrappers, plus the two new ranked tests (64 scenarios and 31 wrappers); require both original Stormshot and Ironclad runtime art atlases. Full source and installed Android runs must succeed before delivery. No user phone or real production server used.

### V1652 — Exact lane rally and initial attack-reach preview
- Selecting any legal own construction pad now draws a dashed line to the **actual server rally position** and highlights the initial route-progress reach (gold melee, cyan ranged, green support), rather than a misleading circular static-tower radius. The HUD says rally/reach and the marker clears on scouting another square or starting combat. This is a local read-only preview; units still physically deploy and move from the purchased pad, no spend or balance change.
- Tested every legal pad on both mirrored camps, all eight seats and both duel seats, against the authoritative board's home indices, route geometry and actual role stats; actual paid Ranger purchase lands on the previewed home. Native controls verify the preview's selection, clearing when scouting, and real combat. Prior offline, duel and scout UI regressions pass; installed visual gate forthcoming.

### V1653 — Honest army investment and economy awareness
- The combat HUD now displays actual current army investment and occupied fighter slots alongside worker/lumber and recurring gold income. INTEL lists frontline, ranged and support counts, exact legal sell return and next worker price/production. This is actual gold invested in owned warriors (base and all applied forges), not a guessed win probability, and explicitly excludes worker spending. The shared upgrade price helper retains precisely the existing Vanguard/Legion rounding and costs; no balance, server wire or rival wallet exposure.
- Source verifies all 12 roles at each of the four levels against actual paid gold, stored investment and actual resale. Real native recruit 125G, forge 150G, worker 60G and sell 165G demonstrate the HUD; opposite camp's army value remains independent. Existing Legion intel/raid, preview, offline UI and Vanguard warrior info checks passed.

### V1654 — Original fully posed Frostbow ranger
- Created original white-fur, midnight leather and crystalline teal bow winter ranger artwork via built-in image generation. Nine distinct idle/walk/aim/release/recovery poses, original transparent 1254×1254 sheet, nine isolated alpha components normalized to 1536² runtime atlas with 512px cells and aligned feet; 4096² archival master is an enlargement from original, not native 4K. No adjacent pose fragments; inspected the normalized sheet over dark game-like backing.
- Frostbow uses its own original atlas rather than reusing another guardian, movement and attack poses drawn directly from actual combat state. Source genuine paid Frostbow traversed the route, displayed three+ movement and attack poses, launched arrow on pose 2 and hit a real enemy; Stormshot, Ironclad and native Legion UI regressions passed. No role stats or combat balance changed, mobile APK visual proof pending.

### V1655 — Optional native Legion guide and clear phase HUD
- Replaced the long mode-selection explanation with a short action summary and one optional HOW TO PLAY button. Read-only native scroll guide explains exact own square, five changing choices/free roster, build and rally preview, forge/sell, workers, next-wave lumber raids, King and victory/tie rules, camera gestures and local-only multiplayer. No forced tutorial and no added mode choice. The HUD now says PREP with the actual upcoming wave, FIGHT with current wave or END, instead of showing confusing wave zero during construction.
- Source native 720×1280 checks both 1v1/4v4 and draft policies, guide button and Play/Private in view, close via both Back and button without starting a match, then real FIGHT 1/6 transition. Offline, private duel, ranked UI regressions passed.

### V1656 — Genuine showcase installed proof prepared
- Added debug Android-only exact current Intel/Raid tab and touch-control reporting, no gameplay change. Prepared installed showcase harness for real optional guide, both visible camps and owned square, rival-square/King camera, read-only Intel/Raid, exact rally marker and paid Free Pick army (Ironclad 180G, Frostbow 140G, Stormshot 160G, worker 60G, 60G remains), authentic animated atlas and pose-2 arrows plus real melee/impact. No simulated screenshot or fabricated gameplay markers.
- Source ran that actual legal 600G three-fighter formation through wave one; all three attacked, both archers produced moving projectiles/real impacts, tank delivered actual melee; guide, Intel, placement and investment regressions passed. Python harness compiles. Installed showcase job and exact package gate will be added to the next official milestone, after V1651 has resolved.

### V1657 — Installed ranked ladder evidence correction
- V1651 official source verification passed 822 tests and all APK identity/signature checks. Android 65/67 jobs passed, including the previously failing private duel. Both new ranked Android tests stopped at the initial ladder: actual screenshots show 1000 RP, zero wins/losses/draws and the right 1v1 Free / 4v4 Random pools, but the native ladder presentation did not emit the specific installed diagnostic marker. V1651 withheld.
- Native dialog now reports the exact authenticated profile it actually presents, only in Android debug diagnostics and only after the host's genuine reply and popup. Source test asserts both initial and post-match displayed wins, losses, draws and streak in addition to RP. No matcher, rating, game rules or assertion bypass. Full installed ranked scenarios remain mandatory.

### V1658 — Exact corrective Android milestone and new Legion showcase
- Retains all 64 previous installed scenarios and 31 server wrappers, with additional genuine installed tactical/animation showcase gate (65 versioned tests, 67 installed Android jobs). Exact native APK package is com.shadow.siege.nativev1658test, version 1.6.58-native-test; includes Frostbow original runtime atlas in artifact gate.
- V1657 diagnostic-enabled real native source test now emits exact 1v1 Free initial 1000 RP / 0 W, genuine first-wave forfeiture +16 and post-match 1016 RP / 1 W, plus actual separate 4v4 Random 1000 RP / 0 W. Both old installed ranked tests retained unchanged, including full real peer history/receipt gates. Source showcase, Frostbow, optional guide and private duel all pass. Exact identity 65/31, nine identity regressions and two pixel preflights pass. Android verification is required before APK delivery.

### V1659 — Cleaner private/ranked Legion lobby
- Native network lobby now honestly titles its current selection PRIVATE or RANKED LOCAL. After authentication, obsolete Connect/Register controls are hidden. Ranked hides the disabled six-wave/30-wave choices and presents one fixed Full30 fair-matchmaking notice, hides private room/team controls, and states that RP changes only in ranked. Private explicitly states that RP is unaffected. No additional options or network rules.
- Real diagnostic-enabled ranked native test toggles both ways, checks actual heading, hidden controls, ranked fixed waves and explanatory text, then runs authentic paid match, real first wave and +16 receipt. Separate 1v1 private and eight-account private UI proofs, and optional offline guide passed. Staged after V1658 milestone only; not yet official or delivered.

### V1660 — Correct mobile Back dispatch and require truly rendered two-camp views
- V1658 exact source 827/827 passed, signed Android artifact matched both architectures. Both actual ranked Android 1v1 Free and 4v4 Random jobs now passed, and their exact downloaded evidence showed genuine first-wave/forfeit +16 RP and independent histories, local-only. The new showcase failed after displaying both correct guides: second hardware Back unexpectedly returned to the overall Game Modes screen instead of closing only the guide. V1658 withheld. Its main installed test remained running at correction time.
- Legion guide, Intel and ladder modals now let the owning Android system-Back dispatcher close them; the parallel ui_cancel event consumes without also closing. Desktop Escape and visible CLOSE still work. Added fresh actual Back-close and restored control markers; installed showcase waits for each guide closure, and both ranked tests verify the actual ladder close. Source repeated hardware-style key/owner dispatch in both orders, explicit close and desktop cancel, no accidental mode exit, real raid-intel/ladder paths, paid first-wave match and all relevant native modal/render/showcase checks passed.
- Also inspected real V1658 screenshots: some 4v4 camera captures were still the previous zoomed square despite correct overview diagnostic. Strengthened the visual test to require both rendered bright camps AND the actual dark central three-cell separator. The new guard accepts a genuine installed 1v1 overview and rejects the two real stale 4v4 captures, plus synthetic hidden-camp and missing-gap cases. All six relevant installed scenarios now use a bounded wait for the actual rendered overview, not just a camera log; no change to camera controls or simulation.
- Exact V1660 identity com.shadow.siege.nativev1660test, 1.6.60-native-test, preserves 65 installed scripts, 31 wrappers, all 67 installed jobs, original Frostbow/Stormshot/Ironclad art gate. Nine identity and two visual preflight tests passed. Full exact CI and evidence still required before delivery, no physical phone claim.

### V1661 — Reproducible authentic Random5 duel and slower observer test pacing
- V1660 official Android finished 66/68 jobs. All 4v4 camps, private duel, local ranked 1v1/4v4 and the full original three-fighter showcase passed. Downloaded and verified exact screenshots: both 4v4 camps genuinely rendered, each four squares and two Kings, guide returns correctly, three original animated fighters in real combat. Withheld the APK because two other installed checks failed.
- Offline Random5 duel suffered an actual wave-three defeat after a cheap Windrunner-heavy army; it was not a missing marker. Tested stronger legal alternating sturdy melee/ranged recruitment and spent actual earned gold/forged during each prep, including wave two previously skipped. In 40 sampled authentic random drafts all own Kings survived at 320 HP, 36 reached wave six and four ended early as a real rival defeat. Additional six source runs at slower input timing (seeds 1,2,3,1751,13,14) validated four full six-wave runs including the previously failing initial roster, and two legal early victories. The installed Random5 six-wave regression now explicitly selects seed 1 via a one-shot private emulator-only debug fixture before normal Play, asserts that seed was accepted, retains changing five picks/paid raid/full six, and uses the real legal strategy. Ordinary unseeded play, full30, ranked and private network rules unchanged. Guide explains sturdy frontlines, fragility of Windrunner and spending/forging every prep.
- Historical 2v2/4v4 observer installed test reached actual own elimination and eligible marker, but the genuine match finished before the loaded Android runner could tap the observation button. Only its dedicated loopback dev server test can now pace the same fixed ticks at half wall-clock rate, never altering game tick rate, scores, actions, match rules, auth, packet validation or production service. Ordinary peer build windows remain 18 simulation seconds and peers wait until the last second rather than the last four. Installed assertions on actual ally view, draws/sounds, read-only touch, zoom/minimap, Back and result remain required. Native source observation tests and exact test-server startup verify this separately.
- V1661 exact version 1.6.61-native-test, com.shadow.siege.nativev1661test, preserves all 65 installed scenario scripts, 31 wrappers and 67 installed jobs. Added one native strategy smoke; identity 9/9, pixel 2/2, Python and shell syntax passed. Full Android test and evidence verification remain required before delivery.

### V1662 — Authentic personal Legion wave recap
- On each genuinely cleared wave, the authoritative match exposes only the local seat's earned gold (including actual recurring clear income), combat-earned lumber, living fighters, distinct foes reaching the King's combat area from that lane, shared camp leaks and actual damage dealt to the King. Counts reset each wave, never count repeated strikes as new enemies, and no receipt is fabricated on a mid-wave forfeit. The previous recap is immutable while the next wave runs.
- Compact clear notification replaces the existing status text, without adding a HUD row or menu; full recap remains in the existing Intel panel. Network extension explicitly negotiated via optional authenticated recap capability; old peers receive exact old frames, while new peers receive only their own bounded receipt. No other player's wallet, formation cost or private draft is exposed.
- Real source tests verify 4v4 lane-specific leaks and King damage, genuine native 1v1 two clear receipts and paid scout +12 income, no receipt on actual forfeit, native Intel and Back, opt-in/legacy mixed private clients through six waves and reconnect, eight-client private and ranked regressions, exact draft, raid, projection, and wire proofs. Exact V1662 Android identity rolls all 65 existing scenarios and 31 server wrappers; full installed verification remains pending.

### V1663 — Clear report at a glance, real installed receipts and launcher recovery
- V1662 official native source passed 829/829; APK signed v2/v3, ARM64 and x86_64 verified. Initial Android run passed 67/68 jobs; the historical 4v4 zoom job never reached its arena because a system Pixel Launcher ANR dialog covered the functioning Shadow Siege home, as verified from the exact installed screenshot. All six Legion focused flows and the original combat showcase passed. Only that failed job was requested again on the exact V1662 commit.
- Last actual clear now appears first in the existing Intel panel before the next-wave forecast. Compact status is mint for a held lane or warm coral when foes escaped, using the actual receipt; no extra HUD row, new mode, forced modal or changed combat rule. Normal offline Pause freezes the match while a player reads the report.
- Existing installed Random5 duel proof now verifies genuine rendered HUD receipt for clears 1 and 2, opens Intel using real touch, asserts the displayed own gold/lumber/leaks agree and detailed income is 0 then +16 after the actual paid armor raid. Captures both surfaces using the normal Pause/Resume, hardware Back and exact readonly state before resuming the original six-wave battle. No fabricated receipts or test-driven resource edits. Source real two-wave recap, actual +12 scout income, Pause freeze, native Intel and Back, leak tint, private duel/ranked UI and guide/raid regressions passed.
- Historical zoom scenario can recover only once, before any gameplay, from the explicitly identified Android system Pixel Launcher ANR overlay. Exact title/package/button ID checked through UI XML; screenshot and XML preserved. Unknown overlays, Shadow Siege ANRs and malformed or ambiguous dialogs still fail. No gameplay or assertions are skipped, and no global ANR suppression.
- Exact V1663 identity, all 65 prior installed scripts and 31 wrappers retained, 67 installed jobs. Nine identity, two pixel, three Legion harness and two narrow launcher-recovery unit tests passed; actual installed recap evidence still required.

### V1664 — Legion discoverability and explicit confirmed raid status
- V1663 exact installed gate 65/68: real offline duel displayed clear 1 (+88 G/+40 L) and clear 2 (+163 G/+55 L, including actual +16 paid Armor income), matching HUD and detailed Intel, zero leaks, actual 5/5 surviving fighters; real Android captures and exact receipt verified. APK withheld: the third-wave builder tap used the previous raid-open layout while it was changing, the private 4v4 prep expired after two paid fighters under runner load, and the showcase sampled the old same-zoom rival square before the King focus arrived.
- The existing home Game Modes button now reads LEGION & MODES without adding another button. Existing campaign and all custom games remain accessible. SEND distinguishes initial wave-2 unlock, actual minimum lumber when short, legal affordability, prep-only and exact 1/2 queued paid raids. Queued count is the authoritative own-seat per-wave receipt, not a checkmark for affordability or automatic wave spawns. Existing guide explains QUEUED. Real native two-wave legal scout/worker/army proof asserts the queued indicator appears only after an accepted purchase, persists when closed, and resets after the wave, with actual recurring gold income; native home, raid/guide, scout, showcase, private and ranked tests passed.
- Android 1v1 and 4v4 proof now verifies the real queued label, captures the actual raid panel, closes it by normal touch and waits for the fully reported new layout before continuing real build and paid actions. Recap Back waits for fresh build layout. Showcase camera waits for actual expected rival/King/my-square focus rather than arbitrary same-zoom reports. The dedicated unranked 4v4 private CI server alone can opt in to half wall-clock pacing while retaining every simulation tick, actual 30-second simulation build windows, actions, authentication, six rounds and independent peers; default and ranked server unchanged. Explicit ranked+slow flag is rejected. No altered gameplay rules, score, balance or resource injection, no removed Android gates.
- Exact V1664 identity com.shadow.siege.nativev1664test, 1.6.64-native-test, retains 65 versioned scenario scripts, 31 wrappers and 67 installed Android jobs. Four Legion harness checks, all prior identity/pixel/launcher checks and fresh source/Android gates required.

### V1665 — Stable Legion sector and King camera through native layout
- V1664 official gate 67/68: all 1v1/4v4 offline/private/ranked Legion match scenarios passed including real 1v1 and 4v4 six-wave games, authoritative Armor raid receipts (114→4 L, 116→6 L), visible SEND • 1 QUEUED, actual +16 income and two matching wave recaps. Historical tests passed. One showcase stopped on MY SQUARE after successfully rendering the rival King: initial camera x=8.17 and y=6 due to clamping against the temporary short layout, then actual return x=6 y=6. Exact final screenshot showed the correct construction square but stale “Viewing rival King” caption. Withheld V1664.
- The Legion-only camera now pins actual desired world coordinates for selected own/rival sectors and Kings, recalculating the clamped display focus on resize (including the changing HUD) instead of permanently storing a temporary clamp. User drag, pinch and manual zoom release the anchor immediately; no automatic snap-back. Actual own-square return updates the scouting caption, preserves resources, selection and ordinary clear receipts. Shared/classic camera and gameplay simulation unchanged.
- Real native smoke reproduces the 692×360 temporary field, verifies its clamped center is offset then recovers actual (6,6) on restored layout, checks free pan, pinch release, rival King target and return, no purchases, normal zoom. Android showcase now requires true initial/returned (6,6) on the portrait emulator, actual rival/King focus, fresh returned screenshot and all previous paid-army/projectile assertions. No hidden camera adjustment by test, no relaxed gameplay gate. Eight relevant native scenario checks passed.
- Exact V1665 identity, 65 scenario scripts, 31 wrappers and all 67 installed checks retained. Full exact source and Android gate required before delivery.

### V1666 — Original animated lumber crew tied to the real purchased worker count
- V1665 fully validated: exact official 829 source tests, 67 installed Android checks, signed ARM64/x86_64; actual camera initial and returned centered, rival King and fighter combat, six-wave paid-send proof. Delivered V1665 to the user via Library. No public network or physical-phone claim.
- New original transparent lumber artisan, four poses (idle, lift, carry, deposit), 1254×1254 generated original, common proportion and baseline normalization, 1024×1024 optimized WebP runtime atlas (512 cells, ~203 KiB), 4096×4096 archival enlargement explicitly not native 4K. Source, master, runtime and hashes preserved; APK gate requires the real imported runtime atlas, not the archival files.
- Real own private worker count determines visible crew on each square's road-free, non-recruitable rotated rim; right camp mirrored. Workers lift/carry/deposit with real authoritative 30 Hz match ticks, staggered per purchased worker; continue working during combat separately from the Builder. No new wallet data, income, attack, collision, road/pad occupancy or commands; zero purchased workers means zero figures. Existing base lumber rate and actual +3 per worker unchanged. Only up to six local worker sprites; no rival private worker count exposed.
- Native proof: actual 1v1 and 4v4 paid workers, zero/one/two visible, both sides and rotated sectors, real cost 60/85, +5/+8 lumber/s over 125 engine ticks, four alpha poses and actual travel, no road/pad occupancy and no other-seat disclosure. Native camera, duel, render, recap, showcase and eight-account private lobby tests passed with the asset. Installed 1v1 and 4v4 offline/private proofs require the actual paid worker render marker and genuine screenshots; showcase additionally requires actual carry and deposit during the first combat wave, not just Builder. Existing assertions and all 67 installed checks retained.
- Exact V1666 identity com.shadow.siege.nativev1666test, 1.6.66-native-test, 65 versioned scenarios and 31 wrappers; new source smoke makes 830 expected source cases. APK delivery only when exact CI and real visual evidence succeed.

### V1667 — Fit the entire actual construction square; keep a closer free zoom
- V1666 exact source passed 830/830 and verified signed ARM64/x86_64 APK. All six focused Legion installed matches and the showcase passed, including genuine paid workers and four poses. However actual Android screenshots showed the lumber artisan partly or entirely cropped on the top rim at the ordinary MY SQUARE zoom. The previous intersect-only render diagnostic was insufficient. V1666 withheld from user delivery.
- A pinned own or scout sector now fits the full 13×13 construction square using the actual current viewport; a small neutral margin is allowed at outer map edges rather than clipping the sector. Actual center remains pinned through layout changes. Panning releases the anchor without changing fitted tile size; an additional real pinch-in from the fit view opens the original closer zoom, and ordinary zoom controls and King focus still operate. No changed geometry, routes, legal pads, worker costs, lumber, authority or saves.
- The worker pose rectangle is now wholly contained at the normal square view; a debug draw marker is emitted only when the full texture destination fits inside the actual draw viewport. Native source proves entire visible worker target on both sides, stable fit during narrow/short layout, original closer pinch-in and free drag, true paid worker count and rate. Installed showcase additionally compares the actual rim pixels before and after the paid artisan, within the known road-free world region (not the HUD); rejects an unchanged/hidden crew and keeps both screenshots. Original worker art and mobile texture unchanged.
- Exact V1667 identity, 65 scenario scripts, 31 wrappers, all 67 installed jobs and 830 source cases retained. Full CI and visual inspection remain required before APK delivery.

### V1668 — Stable real-time read-only observer control while held
- V1667 exact source 830/830, signed ARM64/x86_64 verified. All Legion-focused Android scenarios passed: real entire 13×13 square, worker visible at top rim in prep and combat; before/after actual worker pixels changed 8.5% across 11 columns and 24 rows, also visible on mirrored right 4v4. Historical application tests passed. One older installed 4v4 live-observer test failed after actual ended own defense, eligible WATCH ALLY and a real touch, with no observer badge. Exact failed job alone rerun. V1667 withheld pending the full gate.
- Identified a genuine input bug: every incoming team state first assigned the ordinary aid button disabled/text, then disabled it again for a lost defense, then enabled and retitled the same control as WATCH ALLY. Verified with the actual Godot BaseButton that disabling and immediately re-enabling ends a held press before release. In a terminal team defense the observer control is now assigned only its final eligibility and caption per update, so a still-eligible touch is not cancelled during snapshots. If active allies are offline or the viewer is reconnecting, the disabled caption distinguishes this from TEAM DONE. Read-only rules, target validation, rate limits, accounts, scores, saves and simulation unchanged.
- Actual native 2v2/4v4 UI smoke holds the focused Control's normal accept press across 12 real server ticks, asserts it remains pressed, then releases, requires the real authenticated ally board/badge, projectiles/audio, gesture/return, actual scores and unchanged campaign. Bot spectator, aid-transfer, Legion worker, full sector camera and original combat scenario regressions passed. Android proof now uses a true 600 ms held touch on the real observer button and requires the genuine button-originated request before all prior observer assertions, including next ally; freshly enabled coordinates are reported only when still eligible. No Android scenarios removed.
- Exact V1668 identity com.shadow.siege.nativev1668test, 1.6.68-native-test; 65 scenario scripts, 31 wrappers, 67 installed checks, 830 source cases. Full exact Android/source verification remains required before delivery.

### V1669 — Original timber depot landmark on every actual Legion square
- V1668 exact official 830 source cases and 67 installed Android controls all succeeded, including real held observer touches, next authenticated ally, own return and both team results. Actual Legion worker sprite visible on top rim in prep and battle, pixel change 15.2%, private 4v4 mirrored artisan. Signed ARM64 APK delivered to user; local network and Android emulator only.
- Original transparent isometric timber supply rack, logs, small crate and lantern, 1478×1064 original created with image generation, visually checked; 768×576 cropped and padded runtime WebP (198584 bytes) and 4096×2949 archival enlarged derivative, explicitly not native 4K. Source, runtime, master and exact hashes retained. APK gate requires the actual imported depot texture; archival originals excluded.
- Each of the 2/8 real player squares has one immutable public depot on its non-recruitable outer rim, rotated with the seat and mirrored for the rival camp; nearby paid artisan remains separately animated. Depot exists from wave 1 prep even with zero workers, so it reveals no private worker count. Entire 4:3 draw footprint stays inside non-pad/non-road cells; no new collision, economy, attacks, geometry, path, commands or save changes. Culling offscreen sprites and full visible marker only at readable zoom.
- Real native source tests verify transparent texture, all 2/8 sector positions and full rendered bounds from actual scout camera, immutable depot placements before/after paying both workers, exact 60/85 cost and actual +5/+8 lumber/s, all original worker animation poses, no privacy leak or legal pad/road mutation. Six focused Legion engine/UI and real private client scenarios passed. Installed offline/private 4v4 and showcase require visible depot draw at their actual sector and real captures, retaining all previous paid worker pixel, combat and receipt assertions.
- Exact V1669 identity com.shadow.siege.nativev1669test, 1.6.69-native-test, 65 scenario scripts and 31 wrappers, 67 installed jobs, 830 source cases. Full Android and visual gate required before delivery.

### V1670 — Permanently visible, interactive Legion tactical minimap
- User directly reported the Legion minimap was missing after testing V1668. Actual two-camp overview was previously a separate camera mode, not an always-visible miniature. V1669 depot validation remains in progress; V1670 retains every depot and prior combat/mechanics.
- Native minimap lives in a dedicated compact tactical row beside the existing camera shortcuts, never on top of build pads or the main arena. Both real camps, eight (or two) separate actual sectors, mirrored roads, actual living fighters/enemies and both King markers; allied blue, rival red, owned sector and true clipped camera rectangle gold. No new network payload or rival wallet, draft, worker or queued raid disclosure. Mini-map persists in Full Map, preparation and combat. All existing camera and sector buttons retained, arranged compactly.
- Tap or drag on the real minimap to move the main camera at its existing zoom; from overview it enters a fitted close view. It clears stale construction selection and cannot issue purchases, movement orders, raid, placement or any host action. MY SQUARE restores the actual own full sector; manual zoom, pinch, pan and King focus preserved. Main viewport rectangle calculated from exact drawn board rect and viewport clipping, not a fake indicator.
- Added real native smoke in both 1v1 and 4v4: map outside arena and controls visible, all actual sectors/route coordinates roundtrip, actual mouse tap and touch drag, view rectangle follows camera, Full Map and Back, no gold/sequence/pad mutation, true paid fighter and live public enemy positions on both camps. Actual private right-side 1v1 client and independent peer test scouts left with touch and proves unchanged action sequence/gold/pending. Existing guide, scout camera, native 4v4 lobby, worker/depot and combat showcase regressions passed. Updated optional how-to-play guide.
- Android offline 4v4 now requires real map render and two Kings/eight sectors, real touch rival focus then drag home with no spending, actual combat enemy markers and screens; showcase requires real 1v1 minimap tap and live enemy markers; independent private 4v4 actual minimap scout preserves gold/ownership, and prior exact paid army/raid/worker pixels remain required. No previous Android checks removed. Exact package com.shadow.siege.nativev1670test version1.6.70-native-test, 65 scenario scripts, 31 wrappers, 67 installed checks, 831 native source cases. Full Android gate and real screenshots required before delivering to user.

### V1671 — Live tactical King warnings and arrived-raid distinction (source milestone)
- V1669 installed gate fully green, but superseded for delivery by the user-requested permanent minimap. V1670 exact signed ARM64/x86_64 APK source gate 831/831 and historical tests green; real Android installation scenarios still running. Do not start another complete APK matrix until the requested minimap version is verified. This is a distinct tested source improvement; existing V1670 APK identity and Android workflow intentionally unchanged.
- Minimap now distinguishes true already-arrived paid raiders using pink diamond shapes, not merely color; ordinary visible enemies remain amber circles. Queued future purchases remain private and are never shown on the tactical map. Existing public King threat projection drives a small amber ring/count when enemies approach and red ring/count when they are actually attacking, pulsing on authoritative match ticks. No ring for a destroyed King. Camera framing, touch, placement, economy, routes, competitive authority and saves unchanged. Guide and tooltip explain the symbols.
- Native actual King leak scenario verifies initial no warning, real approaching/attacking transitions, exact matching counts from both real public King snapshots, damage and camera safety. Real paid scout receipt scenario verifies nothing shown before launch, then actual arrived sent marker at exact mirrored enemy position and matching counts, existing earned income and immutable recap. 1v1/4v4 minimap controls, scout camera and optional guide regressions also passed. New artwork not needed. Actual installed visual evidence in a following APK checkpoint required before claiming Android proof for these new symbols.

### V1672 — Visible camera frame proof and real tactical alerts
- V1670 exact APK source gate 831/831, signed ARM64/x86_64 and real installed 1v1 and 4v4 minimap, private 4v4 scouting, paid raid and combat passed. Exact matrix attempt 1 finished 65/68: Crownbreaker system launcher ANR before entering game, private duel preparation expired at 60 lumber before third genuine purchase under emulator CI load, and Rune Draft job hit overall 30-minute timeout despite actual eight-wave victory, valid record and completed PASS evidence. Retried only interrupted jobs on exact V1670 before creating this next package; do not deliver until all exact required controls are green.
- The minimap camera rectangle is now bright ivory, clearly distinct from the fixed gold construction-square highlight. The map, both camps, actual viewport clipping, public combat markers, gestures and layout stay unchanged. New debug marker reports the real screen bounds of the white rectangle just drawn. Installed screenshot gate now checks all four bright outline edges at exact coordinates and waits briefly for Android's actual composited frame. Old stale rival-frame screenshot cannot pass the home-drag proof just because the camera logs updated. Synthetic unit checks reject wrong position and fixed gold border; actual Android evidence remains required.
- V1671 actual live King approaching/attacking ring and arrived paid pink-diamond raids included. Existing 4v4 offline/private proof requires actual arrived raid draw marker after a genuine paid send and READY, not planned purchase alone. Existing 1v1 showcase preserves the original full combat log, then starts an independent unbuilt duel and waits for real King approach/attack indicators, with screenshots and zero purchased fighters/workers. No fabricated state.
- Dedicated private 1v1 emulator fixture now uses the same explicit unranked half wall-clock pacing already used in 4v4 private CI, and checks its startup marker. All gameplay simulation ticks, timer duration in ticks, four legal purchases, worker, paid raid and six-wave result remain required; production/ranked behavior unchanged. Rune Draft's dedicated job timeout increased from 30 to 45 minutes to allow completed recording/results cleanup; no gameplay timeout changed. Crownbreaker can recover once from the precisely identified Pixel Launcher system ANR before gameplay using existing narrow helper; unknown/game ANRs still fail and XML/screenshot preserved.
- Six focused Godot scenarios passed (actual 1v1/4v4 minimap, King attack, paid arrived raid/recap, scout camera, private native match and showcase). Four screenshot pixel tests, four harness, nine identity and two launcher tests passed. Exact V1672 package com.shadow.siege.nativev1672test, version 1.6.72-native-test, 65 scenario scripts, 31 wrappers, 67 installed checks; 831 expected source cases. Full Android gate and actual screenshot inspection required before delivering V1672.
