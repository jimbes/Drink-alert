# Drink Alert

Application mobile (Flutter, Android et iOS) pour suivre sa consommation
d'alcool et estimer son alcoolémie : taux actuel, heure de retour sous le
seuil légal, heure du retour à 0 et courbe de décroissance.

> Estimation théorique. Elle ne remplace pas un éthylotest.

## Télécharger (Android)

**[Télécharger la dernière version (drink-alert.apk)](https://github.com/jimbes/Drink-alert/releases/latest/download/drink-alert.apk)**

Ou scanner ce QR code avec le téléphone :

<img src="docs/download-qr.png" alt="QR code vers drink-alert.apk" width="180">

Ouvrir le fichier téléchargé, puis autoriser l'installation depuis cette
source si Android le demande. Toutes les versions et leurs changements :
[Releases](https://github.com/jimbes/Drink-alert/releases).

## Fonctionnalités (v1.0)

- **Profil à l'initialisation** : sexe, âge, taille, poids. Il est enregistré
  sur l'appareil et modifiable dans l'onglet Profil.
- **Ajout rapide** : un seul bouton `+1 unité`. Appui simple : 1 unité.
  Appui long puis glisser vers le haut ou le bas : la quantité change par
  pas de 0,1 (de 0,1 à 6, affichée au-dessus du pouce), ajoutée au
  relâchement ; descendre à 0 annule. Le bouton horloge
  permet de saisir une autre quantité ou une heure passée. Chaque ajout
  peut être annulé.
- **Repas** : bouton fourchette (repas maintenant) ou bouton horloge
  (repas passé). Un repas ralentit l'absorption des verres pris autour :
  pic plus bas et plus tardif. Les repas apparaissent sous la courbe et
  dans la liste, et les verres concernés sont notés « pendant un repas ».
- **Suivi** : taux actuel (g/L de sang et mg/L d'air expiré), heure de
  passage sous le seuil, heure du retour à 0, pic estimé, courbe avec
  chaque prise marquée (+1, +½) à son heure.
- **Notification « sous le seuil »** : quand le taux estimé dépasse (ou va
  dépasser) le seuil, une notification locale est programmée à l'heure du
  retour sous le seuil, puis déplacée ou annulée à chaque ajout, repas ou
  suppression. La permission est demandée au premier verre. Sur Android,
  elle n'arrive jamais en avance mais peut arriver quelques minutes plus
  tard si le téléphone est en veille.
- **Taux en direct** : recalculé chaque seconde (interpolé entre les
  minutes de la simulation), avec 2, 3 ou 4 décimales au choix (3 par
  défaut). Le seuil est affiché en g/L de sang et en mg/L d'air expiré
  (0,5 g/L = 0,25 mg/L).
- **Fourchette** : sous le taux réaliste, l'écran affiche « jusqu'à » le
  haut de la fourchette, par exemple « 0,270 g/L, jusqu'à 0,380 ». Ce
  scénario haut garde toutes les données saisies, repas compris, mais
  retient à chaque fois l'hypothèse la moins favorable : à jeun, alcool
  absorbé immédiatement (taux maximum théorique) ; pendant un repas, effet
  minimal du repas (absorption deux fois plus rapide, 5 % d'alcool dégradé
  au lieu de 15 %) ; élimination lente (0,10 g/L/h). Les heures « sous le seuil » et « retour à 0 »
  indiquent aussi « au plus tard », le graphique le montre en zone claire et
  la notification le rappelle. Le statut signale « Peut-être au-dessus du
  seuil » quand seul le haut de la fourchette le dépasse. Aucun réglage :
  les deux valeurs sont toujours visibles.
- **Réglages** dans le profil : grammes d'alcool par unité (10 g par défaut,
  verre standard en France), seuil légal (0,5 ou 0,2 g/L), vitesse
  d'élimination (0,15 g/L/h par défaut).
- Stockage **local uniquement** (`shared_preferences`), sans cloud.

## Modèle de calcul

`lib/services/bac_calculator.dart`, simulé minute par minute :

1. **Eau corporelle totale (Watson)**
   - homme : `2,447 − 0,09516 × âge + 0,1074 × taille + 0,3362 × poids`
   - femme : `−2,097 + 0,1069 × taille + 0,2466 × poids`
2. **Apport** : `grammes × 0,8 / eau corporelle` (g/L de sang). Chaque verre
   est absorbé selon une cinétique d'ordre 1 (ka = 4/h) : la moitié en
   ~10 min, ~95 % en 45 min. Une prise faite pendant la baisse fait donc
   remonter la courbe immédiatement, même pour une demi-unité.
3. **Repas** : un verre est considéré « pendant un repas » si un repas a eu
   lieu dans les 3 h avant lui ou au plus 30 min après. Son absorption est
   alors plus lente (ka = 1,5/h : moitié en ~28 min, ~95 % en 2 h) et 15 %
   de l'alcool est dégradé avant d'atteindre le sang. Pour 3 unités en
   40 min (homme, 75 kg), le pic passe de 0,38 à 0,23 g/L, ordre de grandeur
   des études (environ −35 %, Jones et Jönsson 1994).
4. **Élimination** de type Michaelis-Menten (enzymes du foie saturées
   au-dessus de ~0,2 g/L), étalonnée pour valoir exactement la vitesse du
   profil (0,15 g/L/h par défaut) à 0,5 g/L, plage où cette valeur est
   mesurée dans les études. Elle ralentit près de 0 (Km = 0,05 g/L), ce
   qui rend l'heure de retour à 0 prudente.

Chaque prise est simulée séparément (absorption propre, repas ou non) et
l'élimination s'applique au total, minute par minute. Les prises espacées,
les ajouts pendant la baisse et les repas modifient donc toute la courbe,
pas seulement un calcul de départ.

### Validation

`test/model_validation_test.dart` vérifie à chaque build :

- conservation de la masse : sans élimination, le taux final vaut
  exactement `grammes × 0,8 / eau corporelle` (× 0,85 avec repas) ;
- superposition : deux prises espacées = somme de leurs effets ;
- pente d'élimination de 0,15 g/L/h autour de 0,5 g/L ;
- pic à jeun 20 à 90 min après le dernier verre ;
- repas : pic réduit de 25 à 50 % et plus tardif ;
- invariance dans le temps.

Comparaison avec la formule « de départ » (tout l'alcool absorbé
instantanément, −0,15 g/L/h depuis le premier verre), homme de 75 kg :

| 5 verres | Formule de départ (1 h / 2 h / 3 h / 5 h) | Drink Alert |
|---|---|---|
| en 20 min, à jeun | 0,76 / 0,61 / 0,46 / 0,16 | 0,73 / 0,61 / 0,46 / 0,18 |
| espacés de 40 min | 0,21 / 0,42 / 0,46 / 0,16 | 0,20 / 0,29 / 0,46 / 0,22 |
| espacés, avec repas | 0,21 / 0,42 / 0,46 / 0,16 | 0,10 / 0,18 / 0,29 / 0,15 |

Une fois l'alcool absorbé, les deux méthodes concordent. Elles divergent là
où la formule de départ est fausse : pendant l'absorption, avec des prises
espacées et avec un repas, qu'elle ne sait pas représenter.

### Limites

La variabilité entre personnes reste de l'ordre de ±20 à 30 % (vitesse
d'élimination de 0,10 à 0,20 g/L/h, effet variable selon la taille du
repas). Le résultat est une estimation, pas une mesure.

## Langues

Interface en 9 langues : français, anglais, espagnol, portugais, italien,
allemand, néerlandais, polonais et suédois (pays ciblés sur Google Play).

- Au lancement, l'appli suit la langue du téléphone ; si elle n'est pas
  traduite, la première langue traduite de la liste du téléphone, sinon
  l'anglais. Onglet Profil > Langue pour en choisir une autre.
- Le pays du téléphone règle les formats (virgule ou point, heure sur 12 h
  aux États-Unis) et les valeurs proposées à la création du profil :
  seuil de 0,2 g/L en Pologne et en Suède ; verre standard de 14 g aux
  États-Unis, 8 g au Royaume-Uni, 12 g en Suède et en Italie, 10 g ailleurs.
  `lib/l10n/locales.dart`.
- Textes : `lib/l10n/app_<langue>.arb`, modèle `app_fr.arb`. Après une
  modification, `flutter gen-l10n` régénère `app_localizations*.dart`.
  Les traductions n'ont pas encore été relues par des locuteurs natifs.

## Design

Le thème suit le **Besse Design System** :

- `lib/theme/besse_tokens.dart` : tokens (couleurs, espacements, rayons,
  polices, durées) ;
- `lib/theme/besse_theme.dart` : thèmes clair et sombre de Material, plus
  les couleurs sémantiques via `context.besse`.

Les écrans n'utilisent aucune valeur hexadécimale en dur. Pour activer les
polices Newsreader et Mulish, déposer les fichiers `.ttf` dans
`assets/fonts/` et décommenter la section `fonts` de `pubspec.yaml`.
Sans elles, la police système est utilisée.

### Icône

Une chope de bière et un verre de vin qui trinquent, sous une jauge (vert
→ jaune → rouge) qui évoque la surveillance du taux, sur un dégradé
violet-rose. Sources dans `assets/icon/` :

- `icon.svg` / `icon.png` : icône complète (iOS, Android ancien format) ;
- `foreground.*`, `background.*` : calques de l'icône adaptative Android ;
- `monochrome.png` : icône à thème (Android 13+) ;
- `android/app/src/main/res/drawable-*/ic_stat_notify.png` : silhouette
  blanche des notifications.

Après modification des PNG : `dart run flutter_launcher_icons`, puis
annuler le changement qu'il fait dans `ios/Runner.xcodeproj/project.pbxproj`
(bug connu de l'outil).

## Lancer le projet

```bash
flutter pub get
flutter test
flutter run            # appareil Android ou iOS branché, ou émulateur
flutter build apk      # APK Android
```

Le build iOS nécessite un Mac avec Xcode.

## CI et releases (GitHub Actions)

`.github/workflows/ci.yml`, à chaque push et pull request :

1. formatage, `flutter analyze`, `flutter test` ;
2. build de l'APK release, disponible comme artefact du run (30 jours) ;
3. **release GitHub** à chaque push sur la branche par défaut, sur un tag
   `v*` ou au lancement manuel (Actions > CI > Run workflow) :
   - tag `v<version>-build.<n>` (ou le tag `v*` poussé) ;
   - notes : mode d'installation et liste des commits depuis la release
     précédente ;
   - l'APK sous deux noms : versionné, et `drink-alert.apk`, ce qui donne
     le lien fixe vers la dernière version ;
   - seules les 10 dernières releases automatiques sont gardées (les
     releases de tags `v*` restent).
4. **App Bundle Google Play** (`.aab`), signé avec la clé d'importation :
   artefact `drink-alert-aab` du run (90 jours), à télécharger depuis
   l'onglet Actions puis à envoyer dans la Play Console. Sans les secrets
   de signature, le bundle est compilé pour vérification mais pas publié.

Le numéro de build (versionCode) est le numéro du run, donc chaque APK
peut s'installer par-dessus le précédent. Pour changer de version affichée,
modifier `version:` dans `pubspec.yaml` ; pour une version « officielle »,
pousser un tag : `git tag v0.2.0 && git push origin v0.2.0`.

### Clé de signature (à faire une fois)

Sans clé, l'APK est signé avec une clé de debug qui change à chaque run.
Android refuse alors la mise à jour et il faut désinstaller l'appli, ce qui
efface le profil et les consommations. Pour une clé stable :

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias upload
base64 -w0 upload-keystore.jks   # macOS : base64 -i upload-keystore.jks
```

Puis, dans GitHub > Settings > Secrets and variables > Actions :

| Secret | Valeur |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | sortie de la commande `base64` |
| `ANDROID_KEYSTORE_PASSWORD` | mot de passe du keystore |
| `ANDROID_KEY_ALIAS` | `upload` |
| `ANDROID_KEY_PASSWORD` | mot de passe de la clé (si différent) |

Conserver `upload-keystore.jks` en lieu sûr : sans lui, impossible de
publier une mise à jour. En local, le même mécanisme lit
`android/key.properties` (ignoré par git).

Pour Google Play, cette clé est la **clé d'importation** : à la première
version, accepter la signature des applis par Google Play (Google garde
la clé de signature finale). Si la clé d'importation est perdue, le
support Google Play peut la réinitialiser. Les appareils installés depuis
Google Play et ceux installés depuis l'APK GitHub n'ont pas la même
signature : passer de l'un à l'autre demande de désinstaller l'appli.

## Site de présentation

`site/` : site statique de drink-alert.besse.dev (présentation, conditions
générales, politique de confidentialité, mentions légales), sans cookie ni
ressource tierce. Aperçu local : `python3 -m http.server -d site`.

Publication sur N0C (PlanetHoster) par le workflow `Site`, à chaque
changement de `site/` :

1. Dans N0C, créer le sous-domaine `drink-alert.besse.dev` (Domaines,
   Sous-domaines), noter son dossier et activer le certificat SSL.
2. Créer un compte FTP limité à ce dossier.
3. Dans GitHub (Settings, Secrets and variables, Actions), ajouter
   `N0C_FTP_HOST`, `N0C_FTP_USER`, `N0C_FTP_PASSWORD` et `N0C_SITE_DIR`
   (le dossier du sous-domaine, vu depuis le compte FTP).
4. Relancer le workflow `Site` (Actions, Run workflow).

Avant la mise en ligne, compléter les champs surlignés en jaune (éditeur,
contact, coordonnées de l'hébergeur) dans `mentions-legales.html`,
`cgu.html` et `confidentialite.html`.

## Fiches des stores

Captures Google Play et App Store, bannière et icône dans `store/`
(détails et régénération : `store/README.md`). L'appli iOS est déclarée
iPhone uniquement.

## Identifiants

Android (`applicationId`) et iOS (bundle) : `com.besse.drinkalert`, sur le
modèle des autres applis Besse.

## Structure

```
lib/
  main.dart, app.dart        démarrage, navigation, thème
  models/                    Profile, Drink, Meal
  services/bac_calculator.dart
  data/local_store.dart      sauvegarde locale
  state/                     AppState (ChangeNotifier) + AppScope
  screens/                   onboarding, suivi, profil
  widgets/                   formulaire de profil, courbe, ajout libre
  theme/                     tokens et thème Besse
test/                        tests du calcul + test du parcours complet
.github/workflows/ci.yml     analyse, tests, APK
```

## Pistes suivantes

- Taille du repas (collation ou repas complet).
- Types de boissons prédéfinis (bière, vin, cocktail) convertis en unités.
- Polices et composants Besse finalisés.
