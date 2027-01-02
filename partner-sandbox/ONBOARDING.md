# Play & Earn — passage du prototype aux partenaires réels

**État : 0 partenaire approuvé, 0 revenu réel, 0 retrait réel.** Aucun compte n'a été créé. Le mode démo est utilisable indépendamment. Ce document prépare les décisions, il ne déclenche aucune intégration, inscription ni communication.

## Ordre d'intégration proposé

| Priorité | Réseau | Produit à demander | Ce qui existe en test | Blocage avant réel |
|---|---|---|---|---|
| 1 | [ayeT Studios](https://www.ayetstudios.com/products/offerwall) | Jeux, apps, offres Android | Vérification HMAC et annulations | Approbation écrite, exemples signés, rapprochement |
| After launch | [BitLabs](https://developer.bitlabs.ai/docs/getting-started) | Sondages et offres | Callback d'offre stateful, pas celui des sondages | Approbation et spécification distincte des sondages |
| 3 | [Torox](https://torox.io/publisher-integration-guide/) | Offres multi-étapes | Quarantaine, jamais de crédit automatique | Signature couvrant l'événement ou rapport indépendant authentifié |
| 2 | [CPX Research](https://publisher.cpx-research.com/index.php?page=register) | Sondages | Catalogue utilisateur fictif, expiration | Confirmation récompenses monétaires et callback signé |

Les liens et les détails techniques proviennent des sources officielles déjà répertoriées dans README.md. Les conditions commerciales et l'admissibilité doivent être confirmées **sur le compte effectivement approuvé**, sans présumer qu'un réseau acceptera Play & Earn. Le marché US est le projet actuel; le Canada et le Québec demandent une validation distincte (disponibilité des offres, retraits, devise, obligations et consentement).

## Informations à obtenir avant le dossier éditeur

- Entité juridique et coordonnées professionnelles du propriétaire, domaine et contact support.
- Nom commercial vérifié, lien APK/test et captures authentiques (pas de prétendue publication Play Store).
- Pays ciblés, politique 18+, méthodes envisagées de retrait, trafic organique prévu et stratégie d'acquisition.
- Déclaration du mécanisme : partage proposé de 40 % des revenus nets **vérifiés**, pas de dépôt, aucune promesse de gain, pas de récompense monétaire pour les annonces AdMob.
- Politique de confidentialité, durée de conservation, suppression des données, obligations fiscales et légales à valider avec un professionnel compétent.
- Ne fournir aucun secret API dans le dépôt public; ne joindre aucune donnée personnelle fictive présentée comme réelle.

## Conditions de lancement (toutes encore ouvertes)

1. Validation commerciale écrite de chaque réseau : trafic incité, cash-out, plateforme Android, pays et source de trafic.
2. Endpoint HTTPS de test séparé, secrets serveur, identifiants opaques, callbacks signés couvrant montants, événements et états; valider les exemples exacts avec le fournisseur.
3. Ledger durable append-only et contrainte d'unicité transactionnelle par réseau/événement, tests concurrence, rejeu et annulation. Vérifier les doublons, montants, devise, compte et offre.
4. Rapprochement indépendant avec le rapport fournisseur et le montant réellement reçu. Conversions confirmées et recettes encaissées ne sont pas synonymes. Les événements non rapprochés restent bloqués.
5. Réserve de trésorerie, délais, seuils, frais, change et chargebacks validés avant de permettre de vrais retraits. Ne jamais payer des gains en se fondant sur une facture non encaissée. Vérifier que l'argent effectivement disponible couvre les obligations et frais.
6. Antifraude conforme aux règles de chaque partenaire : cohérence de compte et pays, règles anti-doublon, limitation de fréquence, examen humain des anomalies, pas de collecte excessive.
7. Revue indépendante de la sécurité, vérification de l'admissibilité, prestataire de paiement approuvé, test de bout en bout en environnement fermé, rapprochement et procédure d'assistance.
8. Publication et activation uniquement après autorisation explicite séparée du propriétaire.

Une simulation réussie n'est ni un accord commercial ni un feu vert de production. Les quatre modules actuels sont des fixtures isolées, pas des endpoints utilisables en ligne.

## Screening — 1 Jan 2027
BitLabs application [current qualification](https://bitlabs.ai/contact) requires a live platform and at least 50,000 monthly active users; defer until qualified. [CPX publisher sign-up](https://publisher.cpx-research.com/index.php?page=register) includes an app-in-development path; public legal policies, accurate project details, fraud prevention and cash-incentive notification are necessary. [Torox publisher FAQ](https://torox.io/faq-monetise/) describes cash redemption; not proof of acceptance of this app. Current priority is ayeT, then CPX, then Torox.

## ayeT: conditions de rapprochement et assistance
- Le [rapport éditeur](https://docs.ayetstudios.com/v/product-docs/reporting-apis/publisher-reporting-api) agrège les statistiques par jour et pays. Le [cycle de paiement et notes de crédit](https://docs.ayetstudios.com/v/product-docs/dashboard-setup/account/payments-and-billing) ne garantit pas le rapprochement individuel. Demander un exemple expurgé associant événements et annulations à une note payée et vérifier le reçu encaissé. Aucun crédit sur la seule base de totaux.
- Le [wrapper Flutter](https://docs.ayetstudios.com/v/product-docs/offerwall/sdk-wrappers-v2/flutter-wrapper-v2) documente Reward Status et impose un package correspondant au placement. Conserver les APK de démonstration numérotés; une fois autorisé, créer un package de QA stable pour un placement de test, identifiant opaque par compte, isolation après déconnexion et changement de compte.
- Le [support ayeT](https://docs.ayetstudios.com/user-support/user-support/how-can-i-submit-a-user-support-ticket-for-an-offerwall-ad) recommande d'attendre 24 heures avant un ticket via l'offre d'origine. Les offres déjà enregistrées mais en attente de règlement ne nécessitent pas un ticket automatique; les problèmes de compte et de retrait relèvent de Play & Earn. V19 simule uniquement cette orientation, aucun SDK ni ticket réel.
- Le [règlement Google Play](https://support.google.com/googleplay/android-developer/answer/9898684?hl=en) interdit les installations incitées en tant que fonctionnalité principale. Clarifier les offres autorisées et placements (Android/Play, web distinct), l'admissibilité US et Canada/Québec et les récompenses monétaires avant distribution. Aucun contournement. 
