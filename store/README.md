# Fiches des stores

Captures et visuels prêts à déposer. Textes en français, mêmes écrans
sur les deux stores.

## Google Play (`google-play/`)

| Fichier | Usage | Format |
|---|---|---|
| `1-suivi.png` … `6-sombre.png` | Captures téléphone (2 à 8) | 1080 × 1920, PNG sans transparence |
| `banniere-1024x500.png` | Image de présentation (obligatoire) | 1024 × 500 |
| `icone-512.png` | Icône de la fiche | 512 × 512 |

## App Store (`app-store/iphone-6.9/`)

`1-suivi.png` … `6-sombre.png` : captures iPhone 6,9 pouces, 1320 × 2868.
C'est la seule taille obligatoire ; l'App Store la réduit pour les autres
iPhone. L'appli est déclarée iPhone uniquement (pas d'iPad), donc pas de
captures iPad à fournir.

## Ordre et messages

1. **Suivi** : votre alcoolémie estimée, en direct (taux et « jusqu'à »).
2. **Courbe** : chaque verre et chaque repas comptent.
3. **Notification** : prévenu quand vous repassez sous le seuil.
4. **Ajout** : un verre ajouté en un geste (appui long et glisser).
5. **Profil** : un calcul adapté à vous.
6. **Mode sombre** : lisible de jour comme de nuit, données sur le téléphone.

## Régénérer

Après un changement d'écran ou de texte :

```sh
store/tools/generate.sh
```

Il faut Flutter et Node avec Playwright (`npm i -D playwright` puis
`npx playwright install chromium`). Le script :

1. rend les écrans de l'appli avec des données de démonstration (homme de
   27 ans, 4,5 unités et un repas entre 20:00 et 22:00), dans un fuseau où
   il est 22:26, pour montrer une soirée (`store_screens_test.dart`) ;
2. les place dans un cadre de téléphone sous un titre (`compose.js`,
   police Mulish du Besse Design System, licence OFL).

Écrans dans une autre langue : la variable `LOCALE` (`de_DE`, `en_US`…)
règle la langue des écrans rendus, par exemple
`LOCALE=de_DE SCENE=home OUT=home.png flutter test store/tools/store_screens_test.dart`.
Les titres de `compose.js` restent en français.

Les titres et sous-titres sont dans `compose.js` (`SHOTS`). L'heure et le
texte de la notification y sont aussi écrits en dur : à mettre à jour si
le scénario de démonstration change.
