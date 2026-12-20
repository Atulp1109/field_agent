# Field Notes

Field Notes is an offline-first visit logger for field agents. It keeps a local record of each shop visit and shows whether the visit has been sent to the sync service.

## Functionality

### Today's visits

The home screen lists visits made today, including the shop name, visit time, outcome, note, and sync state. The sync summary shows how many visits have synced. The sync button retries visits that are still pending or previously failed.

### Log a visit

Tap **Log visit** to enter a shop name, choose an outcome, and add an optional note. A visit is written to secure local storage before the app attempts to sync it. The saved visit remains available after closing and reopening the app.

### Sync and retry

A visit starts as pending. When the API service accepts the upload, its status is stored as synced. If the request fails, the visit stays on the phone with a failed status. Pending and failed visits are retried when the app starts, every 30 seconds while the app is open, and when the sync button is tapped.

The current API implementation is a local stub. It waits briefly and randomly returns success or a simulated service-unavailable response. It does not contact a real server, so “synced” currently means the stub accepted the request.

## Architecture

The project is organized feature-first. Shared infrastructure lives under `lib/core`; visit-specific code lives under `lib/features/visits`.

- `lib/core/network/api_service.dart` defines the API service contract and the fake implementation.
- `lib/core/di/injection.dart` registers the app dependencies with GetIt. It provides secure storage, the local store, API service, remote data source, repository, use cases, and a new BLoC instance.
- `lib/features/visits/domain` contains the visit entity, repository contract, and use cases. It does not depend on Flutter storage or API details.
- `lib/features/visits/data` implements the repository, stores visits in Flutter Secure Storage, and uploads through the visit remote data source.
- `lib/features/visits/presentation` contains the screens, form cubit, and visits BLoC.

A new visit follows this path:

1. The form returns its validated values to the visits screen.
2. The BLoC calls the save use case.
3. The repository writes the updated visit list to secure local storage.
4. The BLoC asks the repository to sync the visit through the remote data source and API service.
5. The repository stores the resulting sync status, and the BLoC reloads visits for the UI.

The same repository is used for reads and sync status updates. BLoC events are processed sequentially to avoid overlapping saves and retry operations.

## Run

From the project root:

    flutter pub get
    flutter run

Run the test suite with:

    flutter test

## Replacing the fake API

To connect a real backend, provide a production `ApiService` implementation and register it in `configureDependencies()` instead of `FakeApiService`. The backend must accept the visit payload and return a success response for the remote data source to mark a visit as synced. Authentication, server-side persistence, and conflict handling are not configured in this demo.

## Screen recording

A demo recording can be added at `docs/field-notes-demo.mp4`.
# field_agent
