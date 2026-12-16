# Publication dans les stores : fiche à copier-coller

Tout ce qu'il faut saisir dans la Google Play Console et App Store
Connect. Les longueurs indiquées respectent les limites de chaque champ.

## Identité de l'appli

| Champ | Valeur |
|---|---|
| Nom | Drink Alert |
| Identifiant Android (`applicationId`) | `com.besse.drinkalert` |
| Bundle ID iOS | `com.besse.drinkalert` |
| Version | 1.0.0 (code de version : numéro du run de CI) |
| Langue principale | Français (France) |
| Prix | Gratuit, sans publicité, sans achat intégré |
| Appareils | Téléphones Android ; iPhone uniquement (pas d'iPad) |

## Adresses web

| Champ | Adresse |
|---|---|
| Site / assistance | https://drink-alert.besse.dev/ |
| Politique de confidentialité (obligatoire) | https://drink-alert.besse.dev/confidentialite.html |
| Conditions d'utilisation | https://drink-alert.besse.dev/cgu.html |
| E-mail de contact (obligatoire sur Google Play) | à choisir, et à reporter aussi sur le site |

Le site doit être en ligne, avec les champs jaunes complétés, avant
l'envoi en validation : les deux stores vérifient le lien de
confidentialité.

## Textes

**Titre Google Play** (24/30) et **nom App Store** (24/30)

    Drink Alert : alcoolémie

**Description courte Google Play** (78/80)

    Estimez votre alcoolémie verre après verre et l'heure de retour sous le seuil.

**Sous-titre App Store** (28/30)

    Votre taux estimé, en direct

**Texte promotionnel App Store** (149/170)

    Ajoutez vos verres et vos repas : Drink Alert estime votre taux, jusqu'où il peut aller et l'heure de retour sous 0,5 g/L. Un calcul, pas une mesure.

**Mots-clés App Store** (83/100, séparés par des virgules, sans espace)

    alcool,taux,verre,soirée,seuil,légal,permis,bière,vin,unité,calcul,prévention,repas

**Description longue** (les deux stores)

    Drink Alert estime votre alcoolémie au fil de la soirée, à partir de vos verres, de vos repas et de votre profil.

    UN TAUX EN DIRECT, AVEC UNE FOURCHETTE
    Le taux le plus probable, mis à jour chaque seconde, et jusqu'où il peut aller si l'alcool passe plus vite dans le sang. Avec l'heure de retour sous le seuil légal et l'heure de retour à zéro.

    CHAQUE VERRE ET CHAQUE REPAS COMPTENT
    Chaque verre est absorbé progressivement : un verre bu plus tard fait remonter la courbe, même pendant la baisse. Un repas ralentit l'absorption et abaisse le pic. Tout s'affiche sur une courbe, prise par prise.

    UN VERRE AJOUTÉ EN UN GESTE
    Appui simple : 1 unité. Appui long puis glisser vers le haut ou le bas : la quantité s'ajuste au dixième près.

    PRÉVENU SOUS LE SEUIL
    Une notification vous prévient quand le taux estimé repasse sous 0,5 g/L (0,25 mg/L d'air), ou sous 0,2 g/L pour les permis probatoires.

    UN CALCUL ADAPTÉ À VOUS
    Sexe, âge, taille et poids (formule de Watson), grammes d'alcool par verre, vitesse d'élimination : tout se règle dans le profil.

    VOS DONNÉES RESTENT SUR LE TÉLÉPHONE
    Pas de compte, pas de serveur, pas de publicité, pas de mesure d'audience. Mode sombre automatique.

    IMPORTANT
    Drink Alert fait un calcul théorique, pas une mesure. Il ne remplace en aucun cas un éthylotest ou un éthylomètre homologué, une prise de sang, ni un avis médical. Votre taux réel peut être différent, y compris plus élevé. Ne vous en servez jamais pour décider de prendre le volant : en cas de doute, ne conduisez pas.

    Drink Alert est réservé aux personnes majeures.
    Besoin d'en parler ? Alcool Info Service : 0 980 980 930 (anonyme et non surtaxé).

## Notes de version 1.0.0 (500 caractères au maximum)

    <fr-FR>
    Première version de Drink Alert.
    - Taux d'alcool estimé en direct, avec une fourchette haute.
    - Heure de retour sous le seuil et heure de retour à zéro.
    - Courbe verre par verre ; les repas sont pris en compte.
    - Ajout d'un verre en un geste : appui long et glisser pour ajuster.
    - Notification quand le taux repasse sous le seuil.
    - Données gardées sur le téléphone, sans compte.
    Un calcul, pas une mesure : ne remplace pas un éthylotest.
    </fr-FR>

## Visuels

| Store | Fichiers |
|---|---|
| Google Play | `store/google-play/1-suivi.png` à `6-sombre.png` (1080 × 1920), `banniere-1024x500.png` (image de présentation), `icone-512.png` |
| App Store | `store/app-store/iphone-6.9/1-suivi.png` à `6-sombre.png` (1320 × 2868) |

## Classement et déclarations

**Catégorie** : Santé et remise en forme (Google Play), Santé et forme
(App Store).

**Tags Google Play** (Présence sur le Store > Paramètres du Store, 5
au maximum, choisis dans la liste proposée par la console). Par ordre de
priorité, prendre ceux qui se rapprochent le plus de :
1. suivi de santé ;
2. santé et forme ;
3. calculatrice ;
4. sécurité ou prévention ;
5. outils / suivi personnel.

Google Play n'a pas de champ de mots-clés : la recherche s'appuie sur le
titre, la description courte et la description longue, qui contiennent
déjà alcoolémie, taux, verre, seuil, repas et prévention.

**Public cible et âge**
- Google Play, « Public cible et contenu » : 18 ans et plus uniquement.
- Questionnaire de classification (IARC) : répondre oui aux références à
  l'alcool. Pas de violence, pas d'achat, pas d'échange entre
  utilisateurs.
- App Store, classification par âge : « Alcool, tabac ou drogues :
  références fréquentes », ce qui donne la tranche la plus haute (18+).

**Données (Google Play, « Sécurité des données »)**
- L'appli collecte-t-elle ou partage-t-elle des données ? Non.
- Les données restent sur l'appareil, et la version Android n'a pas
  l'autorisation d'accès à Internet.

**Confidentialité (App Store)** : « Aucune donnée collectée ».

**Autres déclarations Google Play**
- Applications de santé : oui, suivi de la consommation d'alcool. Ce
  n'est ni un dispositif médical, ni une appli réglementée.
- Publicité : non. Accès à l'appli : aucun identifiant nécessaire.
- Appli d'actualités, gouvernementale, financière : non.

**Note pour la validation Apple** (champ « Notes » de la version)

    Drink Alert estimates blood alcohol content by calculation only (Watson body water, first-order absorption, Michaelis-Menten elimination) from what the user enters. It has no sensor and makes no measurement. The app states on its main screen, in its terms and in its store description that it does not replace a certified breathalyzer or medical advice, and must never be used to decide whether to drive. No account is needed; no data leaves the device.

## Ce qu'il reste à faire

**Google Play**
1. Créer le compte développeur (25 $, une fois).
2. Générer la clé de signature et l'ajouter aux secrets GitHub (README,
   « Clé de signature »). Elle sert de clé d'importation ; activer la
   signature des applis par Google Play.
3. Récupérer l'Android App Bundle (`.aab`) : la CI le produit à chaque
   run, artefact `drink-alert-aab` (onglet Actions du dépôt), dès que les
   secrets de signature sont en place. À la première version, accepter la
   signature des applis par Google Play.
4. Pour un compte personnel récent : test fermé avec au moins 12 testeurs
   pendant 14 jours avant de pouvoir publier en production.

**App Store**
1. Inscription au programme développeur Apple (99 € par an).
2. Créer l'identifiant `com.besse.drinkalert` et la fiche dans App Store
   Connect.
3. Compiler et envoyer la version iOS depuis un Mac avec Xcode, ou
   ajouter une compilation macOS à la CI (certificats Apple nécessaires).
4. Tester avec TestFlight, puis envoyer en validation.

**Site**
- Déposer le site sur N0C et compléter les champs jaunes : éditeur,
  e-mail de contact, coordonnées de l'hébergeur.
