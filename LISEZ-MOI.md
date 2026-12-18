# LOKA V1 — Mise en route (Xcode)

1. Xcode > File > New > Project > iOS > App. Nom : **Loka**, Interface : **SwiftUI**, Langage : **Swift**.
2. Réglez le **iOS Deployment Target sur 17.0** (Target Loka > General).
3. Supprimez `ContentView.swift` et le fichier `LokaApp.swift` généré par Xcode.
4. Glissez tous les fichiers `.swift` de ce dossier dans le projet (cochez « Copy items if needed »).
5. Target Loka > **Info** > ajoutez ces deux clés (type String) :
   - `Privacy - Location When In Use Usage Description` :
     « LOKA enregistre la position des lieux où vous vous trouvez. »
   - `Privacy - Location Always and When In Use Usage Description` :
     « LOKA vous affiche vos instructions automatiquement quand vous arrivez près d'un lieu enregistré. »
6. Branchez votre iPhone, choisissez-le comme destination, onglet **Signing & Capabilities** : sélectionnez votre Apple ID (compte gratuit suffisant pour tester, l'app expire après 7 jours).
7. Lancez (▶). Acceptez les notifications et la localisation, puis dans Réglages > LOKA > Localisation, choisissez **Toujours**.

## Tester
Le simulateur gère mal le géorepérage : testez sur un vrai iPhone. Enregistrez un lieu, éloignez-vous de plus de 50 m, puis revenez.

## Limites iOS à connaître
- Détection parfois retardée de quelques secondes à minutes.
- 20 zones surveillées maximum (LOKA prend les 20 plus proches).
- Sur l'écran verrouillé, un texte long peut être raccourci : appui long sur la notification pour tout voir.
