# Pondera

[![Contributor Covenant](https://img.shields.io/badge/Contributor%20Covenant-Code%20of%20Conduct-4B32C3)](docs/CONDUCT.md)

Pondera helps students organize group projects and gives instructors a way to review how the team divided the work. A project board brings tasks, chat, and submissions together. The effort chart weights completed tasks so that a large assignment can count more than a quick update.

[Open Pondera](https://pondera-b0av7x.flutterflow.app/) · [User guide](https://ponderaapp.github.io/guide.html) · [Developer wiki](https://github.com/Gordon-Kopecky/pondera/wiki)

## How it works

1. **Start a project.** Create or join a project, invite teammates, and upload the assignment brief.
2. **Divide the work.** Assign tasks, review estimated task weights, and use project chat to share updates and files.
3. **Review contributions.** Open the Team view to see each member’s share of completed work and the tasks behind it. Instructors can review the contribution report and adjust task weights.

## Run locally

The Flutter project lives in [src](src). Install Git and the stable Flutter SDK with Dart 3, then run these commands from the repository root:

```sh
cd src
flutter pub get
flutter run -d chrome
```

For Android or iOS, start an emulator or connect a device. Run `flutter devices` and then `flutter run -d DEVICE_ID`, replacing `DEVICE_ID` with the ID shown. Local iOS builds require macOS and Xcode.

### Firebase configuration

The exported client connects to the Pondera Firebase project (`pondera-305`). Running locally can still write to that project. Use a separate Firebase project for isolated testing and configure the client for each target platform.

The app uses Firebase Authentication for sign-in, Cloud Firestore for project data, and Cloud Storage for uploads. Task weighting and contribution reports call the deployed functions `estimateTaskWeights` and `analyzeContributions`. Running the Flutter client alone does not deploy these functions. See [API documentation](https://github.com/Gordon-Kopecky/pondera/wiki/API-Documentation) for details.

## Source guide

| Path | Contents |
| --- | --- |
| [src/lib/main.dart](src/lib/main.dart) | App startup, environment settings, and Firebase initialization |
| [src/lib/pages](src/lib/pages) | Sign-in, project dashboard, tasks, chat, and team analytics |
| [src/lib/custom_code](src/lib/custom_code) | Custom actions, contribution calculations, and widgets |
| [src/lib/backend](src/lib/backend) | Firestore records, Firebase configuration, analytics, and storage |
| [src/firebase](src/firebase) | Exported Firebase configuration, rules, indexes, and function files |
| [src/pubspec.yaml](src/pubspec.yaml) | Version, dependencies, and assets |
| [doc](doc) | Project research, metrics, test cases, and business plan |

The source in `src` comes from the [FlutterFlow export at e30bd6d](https://github.com/Gordon-Kopecky/pondera/tree/e30bd6d7f6d2247caf2b44f8ac5ad0097b5ccf48), version `1.0.0+4`.

## Team

Joshua Miller, Gordon Kopecky, Sean Hudson, and Christian Hairabedian
University of Rhode Island · CSC 305 Software Engineering · Team 13
