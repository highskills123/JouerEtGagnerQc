# Play & Earn — US V27 Reward Hub

V27 : identifiants opaques distincts par partenaire pour les scénarios locaux; vérification des callbacks et rapprochement sans exposer l’identifiant interne. Aucun partenaire connecté.

V26 : écran de statut du compte, contrôle explicite de réinitialisation locale des récompenses de pratique. Aucune suppression de compte réel.

V25 : les RPC refusent les sessions absentes ou révoquées et celles d’un autre compte. Contrat à vérifier sur PostgreSQL CI; aucun compte réel ni backend déployé.

V24 : session en mémoire, renouvellement limité au même compte, données distantes effacées sur échec d’accès et absence de répétition automatique des opérations monétaires. Tests avec transport simulé, aucun véritable compte connecté.

V23 : accès direct à un écran dédié à l’historique des retraits, navigation Wallet conservée et filtres en haut de l’écran. Données de livraison toujours masquées.

V22 : rapprochement hors ligne de trois preuves synthétiques (callback, détail de compte et reçu encaissé); toute incohérence bloque le lot, aucun crédit réellement exécuté.

V21 : six scénarios de concurrence en CI PostgreSQL isolé (retraits simultanés, destination partagée, crédit doublon, annulation avant/après crédit, rapprochement de deux comptes). Le test exige un blocage réel par une deuxième connexion; aucun accès à un projet actif.

V20 : accueil orienté offres, catégories visibles avant le guide et le seuil de retrait, éléments compacts sur téléphone, boutons du catalogue rapprochés. Aucun changement financier.

V19 : aide guidée en simulation, suivi absent, attente de revue et problèmes de compte/retrait séparés. Pas de ticket envoyé au partenaire.

V18 : historique des retraits, états de révision / paiement / refus, restitution visible et date de résolution locale. Les données de destination ne sont pas affichées, les anciens retraits ne reçoivent aucune date inventée. Aucun paiement réel.

V17 : accueil des nouveaux utilisateurs avec guide facultatif et accès rapide aux offres, reprise du guide depuis le profil, aucun crédit créé par le tutoriel. Capture d’écran instrumentée prévue en CI Android, à vérifier avant diffusion.

V16 : rapprochement indépendant obligatoire avant crédit, preuves privées de règlement, annulations terminales et blocage de compte après annulation d’un gain déjà crédité. Schéma et tests isolés uniquement; aucun service, intégration ni argent réel activé.

V15 : choix PayPal ou exemples de cartes-cadeaux à montant fixe, catalogue US/USD uniquement. Canada indiqué non disponible jusqu’à un catalogue CAD distinct approuvé. Aucun code ni paiement réel. Prévision de réserve isolée, voir partner-sandbox/payout-capacity.cjs.

V14 : connexion par courriel vérifié, contrôle serveur de l’état du compte, blocages privés des récompenses/retraits suspects et contrôle de destinataire PayPal partagé. Nouveau schéma de test dédié uniquement; aucune migration ni activation sur serveur réel. Les versions antérieures de serveur sont bloquées par le client. Voir backend/SECURITY.md.

V13 : illustrations vectorielles originales par catégorie et historique daté des transitions des offres, sans dates fabriquées pour les anciennes données. Voir le plan de raccordement partenaires dans partner-sandbox/ONBOARDING.md. Aucun partenaire réel ou paiement actif.

V12 : favoris locaux avec liste filtrée, reprise des offres commencées sur le tableau de bord, contrôle accessible de sauvegarde. Aucun changement de solde, aucun partenaire réel.

V11 : tickets d’aide locaux pour offres déjà commencées (motifs structurés, ouverture et fermeture, aucun envoi externe), et catalogue CPX Research fictif lié à l’utilisateur, expiration 120 s, validation du lien sans l’exposer. 56 tests JavaScript réussis. Le scénario Android vérifie aussi ticket et recherche; pas encore exécuté pour V11. Aucun revenu réel.

La correction native V9.1 (ressources embarquées et CSP par hachage, diagnostics du test Android) est intégrée. Correction de l’assertion texte V9.2 également intégrée (CSS majuscules). En attente de la validation complète sur émulateur V9.2 avant publication V10.

V10 ajoute la recherche par titre, catégorie, description et durée des offres, combinable aux filtres existants. Préparation Torox : les callbacks à signature partielle restent obligatoirement en quarantaine jusqu’à réconciliation indépendante; aucun crédit. 52 tests JavaScript réussis. Scénario Android hérité de V9 non exécuté localement. Aucun gain réel.

V9 bloque visuellement les retraits lorsque le solde disponible est insuffisant ou qu’une demande est déjà en attente; plafond affiché selon le solde. 47 tests JavaScript réussis. Nouveau scénario d’intégration Flutter/Android 14 sur émulateur x86_64 (ouverture de la vraie WebView, offres simulées, validation, retrait simulé, verrou, aide). Le scénario est préparé mais pas encore exécuté; l’APK ARM64 livré reste distinct du build instrumenté x86_64. Aucun partenaire ni retrait réel activé.

V8 ajoute les compteurs et filtres par état du suivi des missions, et un adaptateur serveur de test des offres BitLabs avec validation de signature, états pending/completed/reconciled, rejet des conflits et annulations terminales. 46 tests JavaScript réussis. Aucun gain réel ni accès partenaire activé. APK V8 à compiler. Voir `partner-sandbox/README.md`.

V7 ajoute un centre d’aide dans l’app et un adaptateur de callbacks ayeT uniquement pour tests serveur : vérification HMAC, anti-doublons, détection de conflits, annulations et calcul du partage en centimes. Voir `partner-sandbox/README.md`. Aucun compte réel, partenaire raccordé, paiement ou base de production modifiée. 41 tests JavaScript réussis. APK V7 non encore compilé. Les indications V6 restent historiques.

La V6 est une refonte indépendante de Shadow Siege. Accueil orienté offres, catalogue filtrable et triable, suivi des tâches, vérification simulée par le tableau admin, portefeuille USD séparé des jetons arcades. Les cinq offres sont fictives. Aucune somme réelle, API de partenaire ou service de paiement n’est activé. Les offres en attente ne sont pas retirables. Les données de démo V5 sont conservées dans un même profil WebView; les APK de test utilisent des identifiants distincts. Le code de version 6 est réservé au test. Les sections historiques V5 ci-dessous documentent les fonctionnalités conservées.

Tests : `node --test tests/*.test.cjs` (35 tests réussis localement). Le test navigateur et la compilation Android doivent être exécutés dans un environnement équipé; aucune validation d’émulateur ou de téléphone n’a encore été effectuée pour V6.
Reconstruction américaine de Jouer et Gagner. Identifiant Android conservé : **com.bproy.joueretgagner**.
Nouveau nom affiché proposé : Play & Earn (nom commercial provisoire, disponibilité non vérifiée).

## Essayer
1. Extraire le ZIP dans un **nouveau dossier**. Ne pas écraser l'ancien projet.
2. Double-cliquer sur **PREVIEW_US.html** : aperçu autonome, sans installation ni serveur. Selon le navigateur, le stockage des fichiers locaux peut être restreint; APERCU_WEB.cmd offre une alternative avec Python 3 et un serveur local.
3. Pour Android, lancer **INSTALLER_ANDROID.cmd** sur ton ordinateur Windows avec Flutter stable 3.38.1+ (Dart 3.10+) et Android SDK installés, Flutter et ADB dans le PATH. Le script génère le dossier Android, conserve le package officiel, ajoute la nouvelle icône, lance flutter analyze, compile un APK debug et installe l'APK via ADB si un seul appareil est connecté et que l'ancien package n'est pas installé.
4. APK : build/app/outputs/flutter-apk/app-debug.apk. Ne désinstalle pas l'application précédente sans sauvegarder ses données. Pour une publication ultérieure, utiliser le bon numéro de version supérieur à celui enregistré et la bonne clé de signature. Le code de version 5 est provisoire; la V5 n'est pas un AAB de production signé.

## Tes images générées avec Waifu Addiction Studio
Dépose les fichiers WebP dans `assets/web/art/` (voir README.txt du dossier).
Slots : hero, memory, math, sequence, word, color, trivia, missions, profile, sponsors, tower, td-map-0/1/2, td-blade/frost/spirit/nova et portraits td-scout/swift/armor/boss.
Sans images, l'interface utilise des graphismes manga abstraits maison. Les illustrations de personnages ne sont pas fournies. Utilise tes personnages originaux, non explicites et adaptés à Google Play. Relancer l'installateur après modification. Pour prévisualiser tes images locales, utiliser APERCU_WEB.cmd.

## AdMob — les six blocs existants
Le SDK Google Mobile Ads Flutter 9.3.0 est intégré dans le code Android. L'installation debug utilise exclusivement l'app ID et les blocs de démonstration Google. L'UMP demande le consentement avant les requêtes; un choix de confidentialité est disponible dans Profile. Aucune publicité n'est simulée dans l'aperçu web.
| Nom dans ton AdMob | Config JSON | Emplacement |
|---|---|---|
| bande pub | banner | Accueil / Arcade, bandeau séparé de l'interface |
| Monteniveau | interstitial | Retour à Arcade toutes les 3 victoires, pause minimale de 120 s |
| Video Reward | rewarded | Bonus stage, option explicite, 20 coins |
| Rewardsurre… | rewardedInterstitial | Bonus stage, opt-in avec retour sans publicité |
| aiads | native | Bonus stage, petit modèle natif Google |
| reviens | appOpen | Retour après au moins 30 s en arrière-plan, désactivé par défaut |
Dans Bonus stage, les coins sont non transférables et non encaissables. Limite 5 crédits par jour, temporisation native de 120 s entre les annonces plein écran. Une vidéo ignorée ou sans annonce ne donne rien. Les tests n'alimentent jamais le compte réel.
La production demande les sept identifiants complets (app ID et six blocs), l'examen AdMob, la configuration des messages de consentement et un compte correctement configuré. Recopie les IDs dans config.json; **ne pas activer productionReady avant validation**. PREPARER_RELEASE.ps1 valide les IDs et prépare la commande Flutter release. Il ne compile, ne signe et ne publie rien automatiquement. Configurer au préalable la signature officielle et le versionCode supérieur à celui enregistré dans la Play Console. Les adresses de test Google ne génèrent pas de revenus.
Le crédit vidéo du compte connecté a des limites SQL mais repose sur le signal client; une intégration SSV AdMob authentifiée est recommandée avant production. Il ne peut jamais modifier le solde en USD.
Backend : si un projet US V2 existe déjà, sauvegarder puis appliquer `backend/migrate_v2_to_v3.sql` (une fois), au lieu de refaire setup.sql. Puis appliquer `backend/migrate_v3_to_v4.sql` (une fois). Si la V3 existe déjà, appliquer uniquement le script V3 vers V4. Si nouveau projet, utiliser directement setup.sql. La part des nouveaux revenus nets confirmés devient 40 % joueur / 60 % propriétaire; aucun ancien solde n'est modifié. Les partenaires réels et le paiement ne sont pas raccordés.

## La V5
- Toutes les interfaces en anglais américain, dates en-US, solde exprimé en USD.
- Nouvelle identité manga rose/indigo avec motifs de bande dessinée, nouvelle icône Android et navigation Home / Arcade / Earn / Wallet / Profile.
- Sept jeux : Shadow Siege (tower defense), Memory Match, Number Rush, Next Up, Word Shuffle, Color Clash, USA Quiz. Récompense non monétaire de 25 arcade coins pour une victoire (10 à 15 vagues de Shadow Siege, 3 réponses justes sur 5 ou toutes les paires).
- Bonus de connexion de 50 coins par jour et streak; défi quotidien de 3 jeux réussis pour 75 coins, limitation de 20 jeux récompensés par jour. Réinitialisation à minuit UTC, pas au fuseau local.
- Niveaux, 5 achievements, 4 thèmes cosmétiques, équipement et débits du nombre de coins sans lien avec les retraits.
- Cinq missions de pratique fictives : sondages, découverte d'app, jalon de jeu et autres offres. Filtres, détail et formulaire de simulation. Les chiffres sont des exemples fictifs, et aucune conversion ou publicité réelle n'a lieu.
- Portefeuille séparé : solde disponible, montant réservé, retraits, historique filtrable; test PayPal et carte-cadeau (carte-cadeau exclusivement en mode démo, PayPal manuel pour le futur compte réel).
- Admin : revenus confirmés, récompenses attribuées, marge brute avant frais, retraits et statuts filtrables. Les paiements ne sont jamais exécutés par l'app.

## Shadow Siege — ASCENSION
Ouvrir Arcade > Shadow Siege. Les 3 cartes historiques sont toujours disponibles. Trois nouvelles cartes se débloquent en terminant la précédente : Frozen Peaks, Spirit Forest, Void Citadel. Six campagnes totalisent 69 vagues, chacune rejouable en Story, Elite ou Nightmare (18 combinaisons carte/difficulté).
- Choisir Akira (Dragon Slash), Yuki (Frozen Realm) ou Ren (Stormfall). Le héros combat automatiquement, progresse jusqu'au niveau 5, peut être déplacé, et dispose d'un pouvoir ciblé avec recharge.
- Six gardiens : Blade, Frost, Spirit, Nova, Thunder et Flame. Chaque tour a 5 niveaux; après le niveau 3, choisir Focus (dégâts et pénétration) ou Spread (portée et cadence). Choix de cible : premier, puissant, proche, faible. Revendre à 60 % du coût.
- Sept types d'ennemis, dont sentinelles avec bouclier, shamans soigneurs, wraiths résistants au ralentissement, et boss qui s'enrage. Vagues Iron Legion, Shadow Rush et Boss Escort, terrains avec traits spécifiques.
- Choisir un des trois reliques après chaque 3e vague. Les reliques modifient les statistiques pendant la bataille. Médailles locales au meilleur score par carte/difficulté, utilisables dans Training pour des talents permanents (dégâts, or initial, vies).
- Sauvegarde locale de la préparation avant chaque vague : reprendre via Resume. Si tu quittes au milieu d'une vague, la reprise revient au dernier checkpoint. La V4 web conserve ses records convertis en médailles. Le nouvel APK de test s'installe séparément ; les données privées d'un ancien APK ne sont pas transférées automatiquement.
- Graphismes de combat originaux : personnages chibi animés, effets de sorts, barres de bouclier et de boss, terrain illustré. Toutes les images WebP optionnelles restent personnalisables dans assets/web/art/.
- Une victoire complète rapporte 25 jetons d'arcade cosmétiques (plafond existant), pas d'argent. Aucune annonce ajoutée durant une vague, AdMob reste en mode test. Pas de changement de schéma Supabase depuis V4. 

## Essai rapide
1. Réclamer le bonus quotidien. Réussir 3 parties puis réclamer le défi.
2. Profil > Theme shop : acheter Mint Rush pour 200 jetons, puis sélectionner un thème déjà acquis gratuitement.
3. Earn > Try demo : remplir les 5 missions simulées, jusqu'à 8,20 $ US fictifs.
4. Wallet > Cash out : demander 5 $ fictifs (utiliser uniquement les données de démo).
5. Profile > Admin dashboard : tester Decline (remboursement du montant réservé) ou Simulate paid.
6. Profile > Reset demo data : remettre l'état initial. La V1 CAD n'est jamais importée comme USD.

## Backend Supabase US
**Ne jamais transformer l'ancienne base CAD en USD par simple changement d'affichage.** V5 a ses propres fonctions jg_us_* et un schéma privé jg_us_private. Créer un projet de développement Supabase séparé; exécuter backend/setup.sql UNE seule fois dans ce nouveau projet. Ne pas exposer le schéma privé dans le Data API. Auth email / mot de passe, confirmation de courriel, connexions anonymes désactivées.
- Copier config.example.json vers config.json; renseigner l'URL HTTPS du nouveau projet et sa clé **publique** sb_publishable_. Jamais de clé service_role, secrète ou privée. Lancer l'installateur pour générer config.js et compiler.
- Dans Profile > Sign in to live account, créer un compte puis confirmer le courriel. L'application refuse un backend qui ne renvoie pas les marqueurs US et USD.
- L'opérateur de la base désigne un administrateur de test :
  INSERT INTO jg_us_private.admins(uid) VALUES ('UUID-ADMIN');
  Utiliser un UUID réel vérifié dans Auth > Users, jamais un compte joueur arbitraire.
- Les jeux, objectifs et thèmes sont enregistrés côté serveur (score du jeu non vérifié de manière inviolable; limite de crédits et aucune conversion possible en cash).
- Le programme monétaire est **désactivé par défaut**. Pour toute future activation, prévoir un contrôle d'admissibilité documenté (âge, territoire, éligibilité aux récompenses), un réseau explicitement autorisé et une revue de sécurité. L'opérateur devra vérifier les utilisateurs et renseigner jg_us_private.eligible_users ainsi que les partenaires autorisés dans jg_us_private.approved_providers. Ces tables ne sont pas accessibles aux joueurs.
- Les conversions manuelles sont des enregistrements administrateur de revenus NETS effectivement confirmés par un partenaire. La part prévue est 40 % des cents USD confirmés (arrondi inférieur) avant autres frais; aucune rentabilité garantie. L'identifiant de conversion est unique par partenaire. Il faut intégrer les postbacks authentifiés, rapprochements, annulations et chargebacks avec le fournisseur réel avant lancement.
- Le retrait réel PayPal sera traité EN DEHORS de l'application par un administrateur autorisé; l'app enregistre et rapproche une référence externe déjà payée, ou restitue un refus. Pas d'API PayPal ni de fournisseur de cartes-cadeaux intégrés. Le backend vérifie l'état du programme, l'admissibilité approuvée, le solde, les doublons et le statut de la demande.
- Les offres de production affichent uniquement les activités inscrites par un opérateur. Aucun lancement externe, lien d'affiliation ou SDK offerwall n'est raccordé dans V5. La démo est indépendante.

## Avant publication US
Choisir et contractualiser des partenaires compatibles avec le modèle. Les annonces ordinaires ne doivent pas être récompensées en argent. Les jeux donnent des coins cosmétiques; les missions partenaires autorisées peuvent donner des récompenses séparées après vérification. Ne jamais déployer des récompenses financées par du trafic publicitaire artificiel.
Préparer la politique de confidentialité, les conditions d'utilisation, critères d'âge et de résidence, procédure de suppression de compte / données, support, règles de paiement, fiscalité et contrôle des abus. Vérifier la disponibilité commerciale du nom et les politiques Google Play, nationales et locales. La V5 ne constitue pas une validation juridique ou Google Play.
Utiliser STORE_US_DRAFT.md comme ébauche marketing uniquement quand les fonctions décrites sont effectivement disponibles.

## Tests et limites
- Commande : node --test tests/*.test.cjs : 33 tests réussis (mécanique, sept jeux via événements, six campagnes tower defense et difficulté Nightmare, double crédit, streak, défis, thèmes, simulation de missions, retraits, admin, isolation CAD/USD, assertions statiques SQL).
- Le test Playwright tests/ui_test.py est prêt pour l'exécution sur une machine avec Chromium/Playwright. Pas de navigateur headless exécutable dans cet environnement, donc pas de vérification visuelle réelle.
- Pas de SDK Flutter ni de serveur PostgreSQL local disponibles ici : compilation Android, SQL exécuté sur Supabase, intégration réseau et sécurité de production restent à tester. Rien n'a été publié ni modifié dans la Play Console.
