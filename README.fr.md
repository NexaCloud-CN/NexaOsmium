# NexaOsmium for HarmonyOS NEXT

[English](README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | **Français** | [Deutsch](README.de.md) | [Español](README.es.md) | [Русский](README.ru.md) | [Português](README.pt.md)

**NexaOsmium** est un projet communautaire tiers pour Osmium, dédié à créer le meilleur client Osmium pour HarmonyOS NEXT. Construit avec **ArkTS** et **ArkUI**, il se connecte aux comptes et services de signalisation officiels d’Osmium. L’application elle-même est exploitée et maintenue par **NexaCloud**, le noyau est maintenu par **Osmium Team**, et le projet participe à la **SinoFlare NorthStar Initiative**.

- Nom de l’application : **NexaOsmium**
- Version du client : **1.1.0**
- Version du noyau : **1.3.1.0**
- Version du protocole : **1.3.1.0**
- GitHub officiel : [github.com/NexaCloud-CN/NexaOsmium](https://github.com/NexaCloud-CN/NexaOsmium)
- Site officiel : aucun
- Exploitation et maintenance : **NexaCloud** (application) · **Osmium Team** (noyau)
- Retours et aide : **support@nexacloud.cn** ou [GitHub Issues](https://github.com/NexaCloud-CN/NexaOsmium/issues)
- Licence : **Licence non commerciale NexaOsmium 1.0** (voir [LICENSE](LICENSE))
- Projet participant à la **SinoFlare NorthStar Initiative**

## Fonctionnalités

- **Premier lancement guidé** : choix de la langue (boutons radio circulaires façon HarmonyOS, avec recherche, 10 langues) → choix de la forme d’appareil (téléphone, tri-fold, ordinateur, ordinateur pliable, tablette). Le choix est persisté et modifiable dans les paramètres ; aucune animation de démarrage ni page de bienvenue n’est affichée au lancement.
- **Adaptation à la forme d’appareil** : les ordinateurs et ordinateurs pliables utilisent une disposition de style Windows (barre latérale + barre de titre) ; les tri-fold, tablettes et téléphones se réorganisent selon la largeur de fenêtre et l’état de pliage.
- **Design visuel** : style éditorial monochrome Ink & Paper — thèmes double charbon chaud `#111110` / papier chaud `#F1EFE9` ; aucune couleur d’accentuation saturée ; les actions principales sont des boutons plats à inversion d’encre (fond ivoire avec texte sombre en thème sombre, fond quasi noir avec texte papier en thème clair), avec bordures filaires et rayons resserrés (boutons 10, puces 6, cartes 12), seules des couleurs sémantiques atténuées restant pour les points d’état et les erreurs ; logo géométrique « N » et jeu complet d’icônes ; toutes les icônes utilisent `SymbolGlyph` (`sys.symbol.*`, mappé via `Icons.ets`).
- **Parcours de compte réels** : connexion, inscription, codes de vérification par e-mail, réinitialisation du mot de passe, authentification à deux facteurs (2FA), connexion par clé d’accès, gestion des clés d’accès et défis CAPTCHA, tous adossés aux API officielles d’Osmium.
- **Liaison et connexion tierces** : connexion avec Google / QQ / WeChat, et liaison ou dissociation de comptes tiers dans « Moi » ; l’autorisation s’effectue dans le navigateur système et l’application interroge automatiquement le résultat. L’état de liaison et les fournisseurs disponibles proviennent en direct du serveur.
- **Diffusion réelle** : signalisation WSS, transport UDP, médias chiffrés AES-256-GCM et décodage vidéo natif ; découverte d’appareils, appairage, historique de connexion et lancement rapide utilisent de vraies données officielles. La session offre un centre de contrôle (préréglages de qualité, transfert audio, déconnexion) et une barre d’outils inférieure (contrôle tactile, clavier, demande de rafraîchissement des images clés, contrôles, déconnexion).
- **Verrouillage de l’application** : désactivé par défaut, activable dans les paramètres. Le code PIN à 4 chiffres est stocké uniquement sur l’appareil et n’est jamais envoyé. Les clés sont dérivées avec PBKDF2-SHA256 (100 000 itérations) et un sel aléatoire, avec limitation des échecs, verrouillage temporisé et mise à niveau automatique des anciens hachages.
- **Détection de pression du stylet** : « Paramètres → Contrôles et entrée → Pression du stylet » propose une zone de test basée sur les événements tactiles natifs HarmonyOS, affichant en temps réel la source d’entrée (stylet / doigt / souris / autre), la pression normalisée et son pic, la pression brute, l’inclinaison et les coordonnées, avec une épaisseur de trait variant selon la pression. La pression réelle dépend de l’appareil et d’un stylet compatible ; le protocole de diffusion Osmium ne définit pas encore de champ de pression.
- **Scan QR** : aperçu caméra et reconnaissance depuis la galerie via HarmonyOS Scan Kit, plus la saisie manuelle du code d’appareil.
- **Multilingue** : 简体中文, 繁體中文, English, 日本語, 한국어, Français, Deutsch, Español, Русский, Português — le changement est immédiat.

## Informations de version

| Composant | Version |
| --- | --- |
| NexaOsmium | 1.1.0 |
| Noyau Osmium | 1.3.1.0 |
| Version du protocole | 1.3.1.0 |
| Licence | Licence non commerciale NexaOsmium 1.0 |

## Journal des modifications

### 1.1.0

1. Nouvelle identité NexaOsmium avec nouveau logo, nom d’application, écran de démarrage et page de connexion.
2. Refonte de l’interface de toutes les pages et unification du langage visuel clair / sombre.
3. Ajout du premier lancement guidé : choix de la langue mondiale → choix de la forme d’appareil.
4. Adaptation des interfaces à la forme d’appareil ; la forme ordinateur utilise une barre latérale et une barre de titre de style Windows.
5. Optimisation du verrouillage de l’application et renforcement de la sécurité (PBKDF2-SHA256, limitation des tentatives et verrouillage temporisé).
6. Portage des parcours d’inscription, de réinitialisation de mot de passe, de 2FA et de clés d’accès de la version Android GitHub (API réelles).
7. Ajout de la liaison de comptes tiers et de la connexion tierce (Google / QQ / WeChat, véritables flux OAuth).
8. Composants de style HarmonyOS Design : contrôles système, séparateurs filaires, barre d’onglets inférieure plate pleine largeur, thèmes clair / sombre et pages secondaires unifiés.
9. Mise à jour des informations du projet et des textes multilingues.
10. Correction du chevauchement de la navigation inférieure : hauteur sûre réservée à la zone gestuelle système et marge basse pour les quatre onglets, la barre restant toujours visible sans masquer le contenu.
11. Visuel monochrome noir pur / blanc pur : canevas sombre `#000000`, clair `#FFFFFF`, cartes grises neutres et séparateurs filaires, un unique accent cobalt réservé aux boutons, interrupteurs et liens ; suppression de tous les dégradés décoratifs, lueurs, formes floues et ombres colorées ; navigation inférieure transformée en barre d’onglets plate pleine largeur.
12. La page d’inscription affiche une explication claire lorsque l’inscription est fermée côté serveur et propose la connexion Google (le serveur n’active actuellement que Google OAuth ; l’API d’inscription par e-mail renvoie fermé).
13. Navigation entre onglets par balayage horizontal ; barre inférieure fixe et synchronisée en temps réel avec l’état sélectionné ; le contenu évite automatiquement la zone gestuelle système.
14. Ajout de la page de détection « Pression du stylet » (Paramètres → Contrôles et entrée) : identification de la source via les événements tactiles ArkUI, affichage en temps réel du pourcentage de pression, du pic, de la pression brute (0–65535), de l’inclinaison X/Y et des coordonnées, avec épaisseur de trait dynamique ; le doigt dessine normalement et signale l’absence de stylet. Le protocole Osmium n’ayant pas de champ de pression, la détection reste locale.
15. Refonte visuelle et interactive : suppression de l’animation de démarrage et de la page de bienvenue ; nouvelle palette charbon chaud / papier chaud avec accent orange braise, nouveau logo « N » géométrique et jeu d’icônes ; refonte de la feuille d’actions d’appareil (« Se connecter à l’appareil » en action principale + actions secondaires groupées), de la barre latérale et de la barre supérieure ; refonte du HUD de session, du centre de contrôle, de la barre d’outils, de la barre de saisie clavier et des écrans connexion / erreur / déconnexion ; remplacement de l’entrée « Capture d’écran » non implémentée par « Actualiser » (redemande d’images clés à l’hôte) ; suppression des interrupteurs factices micro / presse-papiers sans implémentation ; accents des interrupteurs unifiés en orange braise ; suppression des bleus froids codés en dur.
16. Troisième refonte visuelle « Ink & Paper » : suppression complète de l’orange braise et des accents saturés et dégradés ; interface éditoriale monochrome ; actions principales unifiées en boutons plats à inversion d’encre (texte aligné à gauche + flèche finale ; fond ivoire en thème sombre, quasi noir en thème clair) ; cartes et feuilles resserrées à des rayons de 10–12 avec bordures filaires ; interrupteurs, curseurs, contrôles segmentés, boutons radio, étapes et états actifs de la navigation passés à l’encre neutre ; messages d’erreur / succès en barres encadrées neutres avec icônes sémantiques atténuées ; Paramètres, Moi, À propos, Connexion, Inscription, Mot de passe oublié, 2FA, Clés d’accès, Verrouillage, Scan QR, Hôte, Pression du stylet et Centre de messages convertis en monochrome ; liens GitHub de « À propos » et de l’aide mis à jour vers `github.com/NexaCloud-CN/NexaOsmium`.
17. Mise à jour de la licence et de la documentation : passage de MIT à la **Licence non commerciale NexaOsmium 1.0** (utilisation, modification et redistribution non commerciales autorisées sous réserve de conserver les mentions ; publication ou distribution via toute boutique d’applications, place de marché, gestionnaire de paquets, site de partage logiciel ou canal similaire interdite sans autorisation écrite distincte de NexaCloud ; la restriction supplémentaire prévaut en cas de conflit avec toute autre clause). Ajout d’un README multilingue avec l’anglais par défaut et 10 langues, mise à jour de la page À propos et des textes de licence multilingues dans l’application.
18. Mise à jour des informations du projet : le dépôt officiel devient github.com/NexaCloud-CN/NexaOsmium ; précision que NexaOsmium est un projet communautaire tiers pour Osmium visant à être le meilleur client Osmium pour HarmonyOS NEXT, que l’application est exploitée et maintenue par NexaCloud, le noyau par Osmium Team, et que le projet participe à la SinoFlare NorthStar Initiative ; suppression de l’entrée site officiel et ajout d’une boîte de dialogue « Aide et retours » (e-mail support@nexacloud.cn ou GitHub Issues) ; ajout du lien de soutien Afdian uniquement dans le README (non affiché dans l’application) ; extension de la restriction supplémentaire de la licence à APK, HAP, IPA, APPX/MSIX et tout autre paquet d’installation ainsi qu’aux sites de partage logiciel, et précision que toute mise en ligne sur un magasin d’applications sans autorisation de NexaCloud est interdite.

## Environnement de compilation

- HarmonyOS NEXT SDK 6.0.2 (API 22) ou version ultérieure
- Outils de compilation en ligne de commande HarmonyOS (hvigor)
- Node.js 18+

## Compilation

```bash
hvigorw assembleHap --mode module -p product=default -p module=entry@default --no-daemon
```

Le paquet non signé est généré dans :

```text
entry/build/default/outputs/default/entry-default-unsigned.hap
```

Signez le paquet avec votre propre certificat de signature HarmonyOS et votre profil avant de l’installer sur un appareil.

## Structure du projet

```text
AppScope/                     Configuration et ressources d’icônes de l’application
entry/src/main/ets/
  common/                     Thème, mappage d’icônes, i18n, mise en page adaptative
  components/                 Composants UI partagés et premier lancement guidé
  models/                     Modèles de données compte, appareil, session et API
  pages/                      Pages (accueil, session, paramètres, à propos, langue, verrouillage, ...)
  services/                   API Osmium, identité d’appareil, contrôle de session et services hôte
  services/proto/             Implémentation du protocole (wire, crypto, UDP, signalisation)
  views/                      Vues des onglets principaux
entry/src/main/resources/     Icônes et ressources statiques
docs/                         Documentation du protocole et de l’hôte
```

## Sécurité et confidentialité

- Le dépôt ne contient aucun identifiant de compte, jeton d’accès, clé d’appareil, nom d’hôte ni code d’appareil.
- L’état de connexion et les clés d’appairage sont générés à l’exécution et stockés uniquement dans le bac à sable de l’application (HarmonyOS Preferences).
- Le code PIN de verrouillage est stocké uniquement sous forme de hachage dérivé salé sur l’appareil et n’est jamais envoyé.
- Le client se connecte uniquement aux points de terminaison officiels d’Osmium et n’inclut ni télémétrie ni analyse tierce.

## Développement et exploitation

- **NexaCloud** — exploitation et maintenance de l’application — [github.com/NexaCloud-CN/NexaOsmium](https://github.com/NexaCloud-CN/NexaOsmium)
- **Osmium Team** — maintenance du noyau
- Projet participant à la **SinoFlare NorthStar Initiative**

## Aide et retours

- E-mail : [support@nexacloud.cn](mailto:support@nexacloud.cn)
- GitHub Issues : [github.com/NexaCloud-CN/NexaOsmium/issues](https://github.com/NexaCloud-CN/NexaOsmium/issues)
- Soutenir le projet : [Afdian — ifdian.net/a/singapore](https://ifdian.net/a/singapore) (uniquement dans le README, non affiché dans l’application)

## Licence

Ce projet est distribué sous la **NexaOsmium Noncommercial License 1.0**. Le texte complet en anglais figure dans [LICENSE](LICENSE).

- L’utilisation, la modification et la redistribution non commerciales sont autorisées, à condition de conserver les mentions de copyright et de licence.
- **Restriction supplémentaire — distribution via les boutiques d’applications, places de marché, gestionnaires de paquets et sites de partage logiciel** : nonobstant toute autre disposition de cette licence, vous ne pouvez pas publier, distribuer ni mettre à disposition le logiciel ou toute œuvre dérivée sous quelque forme que ce soit — y compris, sans s’y limiter, APK, HAP, IPA, APPX/MSIX ou tout autre paquet d’installation — via toute boutique d’applications, place de marché, gestionnaire de paquets, site de partage logiciel, portail de téléchargement, dépôt ou canal de distribution similaire. Cette interdiction comprend, sans s’y limiter :
  - Huawei AppGallery
  - Google Play Store
  - Apple App Store
  - F-Droid
  - Amazon Appstore
  - Tout site tiers d’hébergement de paquets APK, HAP, IPA ou autres, site de partage logiciel, portail de téléchargement, dépôt ou place de marché (y compris les sites de partage logiciel gratuits et payants)
- Cette interdiction s’applique que la distribution soit gratuite ou commerciale. Toute distribution via ces canaux nécessite une autorisation écrite distincte de NexaCloud (le titulaire des droits). Aux fins de cette restriction supplémentaire, le titulaire des droits est NexaCloud. Sans autorisation de NexaCloud, la mise en ligne de ce projet sur toute boutique d’applications est interdite.
- Primauté : en cas de conflit entre cette restriction supplémentaire et toute autre disposition de cette licence, cette restriction supplémentaire prévaut.

## Avertissement

NexaOsmium est un client communautaire de l’écosystème Osmium. Utilisez-le uniquement pour accéder à des appareils et comptes que vous possédez ou êtes explicitement autorisé à utiliser.
