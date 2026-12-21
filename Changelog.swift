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
            version: "2.1",
            date: "21/12/2026",
            improvements: [
                "L'envoi d'une fiche s'accompagne d'un court message qui explique de quoi il s'agit et comment l'ouvrir avec LOKA.",
                "Le fichier envoyé s'appelle « Fiche LOKA » suivi du nom choisi pour le destinataire.",
                "Nouveau bouton « Copier le message d'explication », pour le coller dans WhatsApp si l'app ne garde que le fichier."
            ],
            fixes: []
        ),
        ChangelogEntry(
            version: "2.0",
            date: "21/12/2026",
            improvements: [
                "Partage de fiches : « Envoyer cette fiche » dans une fiche, par WhatsApp, Messages ou une autre app, sous forme de fichier LOKA ou de texte.",
                "Avant l'envoi, vous choisissez le nom que la fiche portera chez le destinataire. « Mon prénom » (dans Réglages) est proposé par défaut.",
                "À la réception d'un fichier LOKA, l'app demande confirmation puis ajoute la fiche dans « Mes lieux », ou la met à jour si elle existe déjà.",
                "Durée de validité facultative : une fiche reçue disparaît de l'app après la date choisie par l'expéditeur.",
                "Option développeur temporaire dans chaque fiche : simule la notification pour la voir sur l'écran d'accueil."
            ],
            fixes: []
        ),
        ChangelogEntry(
            version: "1.8",
            date: "20/12/2026",
            improvements: [
                "Toucher une notification ouvre directement la fiche du lieu.",
                "Les fiches ont un code d'accès (16 caractères maximum), une adresse (rue, code postal et ville, enregistrée d'après la position), un téléphone (12 caractères maximum) et des instructions en texte libre.",
                "La notification affiche toujours LOKA, le nom de la fiche et le code d'accès.",
                "Les fiches déjà enregistrées sont converties : leur texte devient le code d'accès s'il est court, sinon des instructions."
            ],
            fixes: []
        ),
        ChangelogEntry(
            version: "1.7",
            date: "20/12/2026",
            improvements: [
                "L'écran d'accueil a deux sections : « Chez moi » en haut (fiches à partager, sans alerte) et « Mes lieux » en dessous (lieux qui vous préviennent).",
                "Chaque fiche a un type, choisi à la création et modifiable dans la fiche.",
                "Vos lieux déjà enregistrés sont rangés dans « Mes lieux » et continuent de vous prévenir.",
                "Seuls les lieux de « Mes lieux » comptent dans la limite de 20 zones surveillées par iOS.",
                "Les titres de section ne sont plus forcés en majuscules."
            ],
            fixes: []
        ),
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
