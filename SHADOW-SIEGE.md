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

## Jalons suivants

- V23–30 : décors, héros, gardiens et animations du boss.
- V31–40 : combat, pouvoirs, gardiens et boss.
- V41–50 : cartes, campagnes et mécaniques stratégiques.
- V51–60 : équipements, compétences et progression.
- V61–70 : modes, événements et défis.
- V71–80 : interface, son et ambiance.
- V81–90 : équilibrage, performances et sauvegardes.
- V91–99 : tests sur mobile, corrections et finition.
- V100 : APK Android testé et téléchargeable.
