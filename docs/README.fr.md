<p align="center">
  <img src="../.github/assets/icon.png" width="128" height="128" alt="KeyBrush">
</p>

<h1 align="center">KeyBrush</h1>

<p align="center">Verrouillez le clavier, la souris et le trackpad de votre Mac pendant que vous les nettoyez.</p>

<p align="center"><a href="../README.md">English</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <b>Français</b> · <a href="README.pt-BR.md">Português (Brasil)</a></p>

<p align="center"><img src="../.github/assets/demo.gif" width="720" alt="Écran de verrouillage de KeyBrush sur un MacBook"></p>

## Ce que fait l’app

- Verrouille le clavier (raccourcis, touches multimédia et F compris), la souris et le trackpad, ainsi que la Touch Bar sur les Mac qui en ont une.
- Affiche un écran de verrouillage : bleu translucide, ou entièrement noir pour bien voir la poussière.
- Se déverrouille tout seul après 15 secondes à 5 minutes. Un verrouillage se termine toujours de lui-même.
- Déverrouiller plus tôt : maintenez le bouton de la souris, ou ⌘ gauche + ⌘ droite, pendant 3 secondes. Touch ID est en option.
- Vit dans la barre des menus et dans une petite fenêtre. Peut s’ouvrir à la connexion et lancer un nettoyage aussitôt.
- Disponible en anglais, turc, allemand, espagnol, français et portugais (Brésil).

## Configuration requise

- macOS 15.6 ou ultérieur, Mac avec puce Apple.
- Une seule autorisation : **Accessibilité** (macOS 15.6–26) ou **Contrôle de l’appareil et accès aux données** (macOS 27). Le premier lancement vous guide.

## Installation

Téléchargez la dernière version sur **[oemurlu.dev/keybrush](https://oemurlu.dev/keybrush/)**, ouvrez le DMG et faites glisser KeyBrush dans Applications. L’app est signée et notarisée par Apple. Les nouvelles versions arrivent directement dans l’app.

Pour la compiler vous-même, ouvrez `KeyBrush.xcodeproj` dans Xcode et lancez le schéma **KeyBrush**.

## Confidentialité

KeyBrush utilise son autorisation uniquement pour bloquer les touches et les clics pendant le nettoyage. Il ne lit pas ce que vous tapez et ne collecte aucune donnée. Sa seule requête réseau est une recherche de mises à jour, une fois par jour. Elle n’a jamais lieu pendant un verrouillage, n’envoie aucune information sur votre Mac et peut être désactivée dans les Réglages.

## Licence

MIT — voir [LICENSE](../LICENSE). Créé par [@oemurlu](https://github.com/oemurlu).
