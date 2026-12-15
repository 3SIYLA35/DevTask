# DevTask — Gestion de projets informatiques

Mini-projet 01 · Développement mobile multiplateforme (Flutter) · ENIAD Berkane · Filière GINF · 2026–2027
Encadrant : Pr. Mohamed Boudchiche

## 1. Description

DevTask est une application Flutter qui permet à une équipe (chefs de projet et développeurs) de suivre ses projets informatiques et les tâches associées. L'application fonctionne **entièrement en local** : les données sont stockées en mémoire pendant l'exécution, sans serveur ni API.

Scénario d'utilisation :

1. Créer un projet avec une échéance.
2. Ajouter des tâches et les affecter à des membres.
3. Faire passer une tâche à « Terminé ».
4. Consulter la progression et filtrer les tâches restantes.

## 2. Fonctionnalités principales

- **Tableau de bord** : nombre de projets, de projets actifs, de tâches terminées et de tâches restantes.
- **Tâches restantes** : liste des tâches non terminées, filtrable par statut (À faire / En cours) et par membre.
- **Liste des projets** : recherche par nom et filtre par état (Tous / En cours / Terminés).
- **Détail d'un projet** : liste des tâches et barre de progression.
- **Formulaire de projet** : création et modification (nom obligatoire, description, date d'échéance).
- **Formulaire de tâche** : création et modification (titre obligatoire, membre assigné, priorité, heures estimées).
- **Cycle de statut** d'une tâche : À faire → En cours → Terminé.
- **Gestion des cas particuliers** : listes vides, erreurs de saisie, mise à jour automatique des écrans.

## 3. Règles métier

- **Progression d'un projet** = nombre de tâches terminées ÷ nombre total de tâches. Un projet **sans tâche** affiche **0 %**.
  Exemple : deux tâches dont une terminée → **50 %**.
- Un **titre vide** (projet ou tâche) est **refusé**.
- Une **tâche appartient toujours à un projet existant** : le Provider refuse l'ajout d'une tâche dont le projet n'existe pas.
- Le statut d'une tâche suit le cycle **À faire → En cours → Terminé**.
- La **suppression d'un projet** demande une confirmation et supprime aussi **toutes ses tâches** (suppression en cascade).
- Le tableau de bord et les listes se **mettent à jour automatiquement** après chaque modification.

## 4. Technologies utilisées

| Technologie | Usage |
|---|---|
| Flutter (Material 3) | Interface |
| Dart | Langage |
| `provider` (`ChangeNotifier`) | État partagé entre les écrans |
| `Navigator` + `NavigationBar` | Navigation entre les écrans |
| Git / GitHub | Travail en équipe (une branche par membre) |

Aucun autre package externe n'est utilisé.

## 5. Structure du projet

```
devtask/
├── lib/
│   ├── main.dart              # Point d'entrée, routes, navigation principale
│   ├── Models/                # Project, Task, Member (+ enums de statut et priorité)
│   ├── Data/                  # mock_data.dart : données de démonstration
│   ├── Providers/             # devtask_provider.dart : état partagé et règles métier
│   ├── Screens/               # dashboard, liste des projets, détail, formulaires
│   ├── Widgets/               # StatCard, ProjectCard, TaskTile, ProgressBar, EmptyStateWidget
│   ├── theme/                 # app_theme.dart : couleurs, espacements, rayons
│   └── utils/                 # labels.dart : libellés et couleurs des statuts
├── test/
└── pubspec.yaml
```

## 6. Installation

Prérequis : [Flutter SDK](https://docs.flutter.dev/get-started/install) installé et Chrome ou un émulateur Android.

```bash
git clone https://github.com/3SIYLA35/DevTask.git
cd DevTask/devtask
flutter pub get
```

## 7. Lancer l'application

```bash
# Sur Chrome
flutter run -d chrome

# Sur un émulateur ou un téléphone Android
flutter devices          # liste les appareils disponibles
flutter run
```

Pendant l'exécution : `r` = Hot Reload, `R` = Hot Restart (remet les données de démonstration à zéro).

## 8. Explication des écrans

| Écran | Rôle |
|---|---|
| Tableau de bord | Indicateurs globaux et liste filtrable des tâches restantes |
| Projets | Liste, recherche et filtre par état ; ouvre le détail ou le formulaire |
| Détail du projet | Tâches du projet, progression, changement de statut |
| Formulaire de projet | Création et modification d'un projet |
| Formulaire de tâche | Création et modification d'une tâche, affectation et priorité |

## 9. Choix techniques

- **Widgets** : composants réutilisables (`StatCard`, `ProjectCard`, `TaskTile`, `EmptyStateWidget`) qui reçoivent leurs données par paramètres.
- **Navigation** : `NavigationBar` pour les destinations principales, `Navigator.push` / `pop` pour les écrans de détail et de formulaire.
- **Modèles** : classes Dart immuables (`copyWith` pour modifier), reliées par des identifiants (`Task.projectId`, `Task.assigneeId`).
- **Gestion d'état** : un seul `DevTaskProvider` (`ChangeNotifier`) ; les écrans le lisent avec `context.watch` et appellent ses méthodes avec `context.read`.
- **Thème** : couleurs, espacements et rayons centralisés dans `app_theme.dart`.

## 10. Tests de validation

| Test | Résultat |
|---|---|
| Un titre vide est refusé | à revalider après les corrections du groupe |
| Une tâche appartient à un projet existant | à revalider après les corrections du groupe |
| La progression se recalcule après modification ou suppression | à revalider après les corrections du groupe |
| Un projet sans tâche affiche 0 % | à revalider après les corrections du groupe |
| Les statistiques du tableau de bord sont exactes | ✅ réussi |
| Les filtres renvoient les bonnes tâches | ✅ réussi |
| L'interface se met à jour après chaque modification | ✅ réussi |

## 11. Captures d'écran

Les captures se trouvent dans `devtask/docs/screenshots/` :

1. `01_dashboard.png` — tableau de bord
2. `02_dashboard_filtre.png` — tâches restantes filtrées
3. `03_liste_projets.png` — liste des projets
4. `04_detail_projet.png` — détail et progression
5. `05_formulaire_projet.png` — formulaire de projet
6. `06_formulaire_tache.png` — formulaire de tâche
7. `07_erreur_saisie.png` — titre vide refusé

## 12. Répartition du travail

| Membre | Responsabilité |
|---|---|
| Membre 1 — Ikrame oukhadjou | Liste des projets, recherche, filtre, navigation principale |
| Membre 2 — Rachid Aarag  | Formulaire de projet, suppression avec confirmation |
| Membre 3 — Mosaab houman | Détail du projet, formulaire de tâche, progression |
| Membre 4 — Fatima Hassani | Tableau de bord, filtres des tâches restantes, tests de validation, documentation |