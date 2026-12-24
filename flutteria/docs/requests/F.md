# Demandes de l'agent F (fondation) au coordinateur

## Police Grand Hotel pour le logo (pubspec.yaml)

`SpotShareLogo` (`lib/core/widgets/spotshare_logo.dart`) utilise `fontFamily: 'GrandHotel'`. Tant que la police n'est pas déclarée, Flutter applique le repli prévu : italique de la police par défaut.
Pour obtenir le rendu de la maquette :

1. télécharger `GrandHotel-Regular.ttf` (Google Fonts, licence OFL) dans `flutteria/assets/fonts/` ;
2. ajouter dans `pubspec.yaml`, sous `flutter:` :

```yaml
  fonts:
    - family: GrandHotel
      fonts:
        - asset: assets/fonts/GrandHotel-Regular.ttf
```

Le code n'a pas à changer.

## App Links Android (serveur)

Pour que `https://hainu.fr/spotshare/spot/<id>` ouvre l'app sans passer par le choix « ouvrir avec » (`android:autoVerify="true"`), il faut servir `https://hainu.fr/.well-known/assetlinks.json` avec le package `fr.hainu.flutteria` et l'empreinte SHA-256 du certificat de signature (`keytool -list -v -keystore ~/.android/debug.keystore` pour la clé de debug). Sans ce fichier, les liens fonctionnent quand même, après le choix de l'app.
