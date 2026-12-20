import Foundation

struct ChangelogEntry: Identifiable {
    let version: String
    let date: String
    let improvements: [String]
    let fixes: [String]
    var id: String { version }
}

enum Changelog {
    /// La plus récente en premier.
    /// À chaque nouvelle version : ajouter une entrée EN HAUT de cette liste.
    static let entries: [ChangelogEntry] = [
        ChangelogEntry(
            version: "1.6",
            date: "20/12/2026",
            improvements: [],
            fixes: [
                "Le logo LOKA (repère avec les lettres LK) est de nouveau bien intégré à l'app : il s'affiche sur l'écran d'accueil et à gauche des notifications."
            ]
        ),
        ChangelogEntry(
            version: "1.5",
            date: "19/12/2026",
            improvements: [
                "Nouveau logo LOKA : un repère avec les lettres LK et les cercles de détection, affiché à gauche des notifications et sur l'écran d'accueil.",
                "Notifications retravaillées : « LOKA » en première ligne, le nom du lieu en dessous, puis les instructions."
            ],
            fixes: [
                "Une même notification n'est plus répétée avant 5 minutes (doublons observés à 30 secondes d'intervalle)."
            ]
        ),
        ChangelogEntry(
            version: "1.4",
            date: "19/12/2026",
            improvements: [
                "Version complète regroupant toutes les fonctions précédentes : choix de la position sur une carte, menu Réglages avec numéro de version et historique, rayon de détection réglable."
            ],
            fixes: []
        ),
        ChangelogEntry(
            version: "1.3",
            date: "19/12/2026",
            improvements: [
                "Choix du lieu sur une carte : touchez la ligne « Position » pour placer le repère à la main ou rechercher une adresse, utile pour préparer un lieu où vous ne vous trouvez pas.",
                "Dans la fiche d'un lieu, la position peut aussi être consultée et modifiée sur la carte."
            ],
            fixes: []
        ),
        ChangelogEntry(
            version: "1.2",
            date: "19/12/2026",
            improvements: [
                "Nouveau réglage « Rayon de détection » dans le menu Réglages : 30, 50, 100, 150 ou 200 m."
            ],
            fixes: []
        ),
        ChangelogEntry(
            version: "1.1",
            date: "19/12/2026",
            improvements: [
                "Nouveau menu Réglages (icône engrenage) qui affiche le numéro de version.",
                "Historique des versions avec le détail des améliorations et des corrections."
            ],
            fixes: []
        ),
        ChangelogEntry(
            version: "1.0",
            date: "18/12/2026",
            improvements: [
                "Enregistrement d'un lieu à votre position GPS actuelle, avec un nom et un texte libre.",
                "Notification automatique avec le texte complet à l'arrivée dans un rayon de 50 m.",
                "Modification, remplacement de la position et suppression des lieux.",
                "Stockage local sur l'iPhone, sans compte ni connexion Internet."
            ],
            fixes: []
        )
    ]

    static var currentVersion: String { entries.first?.version ?? "?" }
}
