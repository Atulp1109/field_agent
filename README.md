

https://github.com/user-attachments/assets/ee3c1f8b-df20-4872-9357-352591f2ca82



# Field Notes

Field Notes is an offline-first visit logger for field agents. It keeps visits on the phone and shows whether each visit has been accepted by the sync service.

## Functionality

### Today's visits

The home screen lists today's shops with each visit's time, outcome, note, optional photo, and sync status. A summary shows how many visits are synced. Use the sync button to retry pending or failed visits. Edit and delete buttons at the bottom right of a visit card let the agent update the visit or remove it after confirmation. Editing preserves the visit time, lets the agent replace or remove its photo, and marks the changed visit for sync again. Deleting removes the local record and its saved photo file. The edit and delete buttons at the bottom right of each visit card let the agent update a visit or remove it after confirmation.

### Log a visit

Tap **Log visit** to enter the shop name, choose an outcome, and optionally add a note and take a shop-front photo. The photo is copied from the camera's temporary file into the app's documents directory, and its path is stored with the visit. It remains available after the app restarts. The visit data and photo are stored separately: visit fields and photo path in secure storage, image bytes in the app documents directory.

### Sync and retry

A visit is saved locally before sync is attempted. It begins as pending. The repository changes its status to synced when the API accepts the payload or failed when the request fails. Pending and failed visits are retried on app launch, every 30 seconds while the app is open, and from the sync button.

The API implementation is currently a local stub. It waits briefly and randomly returns success or a simulated service-unavailable response; it does not contact a server. The stub receives the photo path as part of the visit payload, but uploading photo bytes to a real backend is not implemented.

## Architecture

The project is feature-first. Shared infrastructure is in `lib/core`; visit-specific code is in `lib/features/visits`.

- `lib/core/network/api_service.dart` defines the API contract, response, exception, and fake implementation.
- `lib/core/di/injection.dart` registers dependencies with GetIt, including storage, photo capture, API/data sources, repository, use cases, and BLoCs.
- `lib/features/visits/domain` contains the visit model, repository contracts, and use cases.
- `lib/features/visits/data` contains the secure visit store, photo capture and file-copy source, remote data source, and repository implementation.
- `lib/features/visits/presentation` contains the visit list, visit form, and BLoCs.

When a visit is logged, the form returns its validated fields and optional saved photo path. The visits BLoC calls the save use case; the repository writes the visit to secure storage. It then attempts the remote upload and persists the resulting sync status. The list reloads from the repository so it reflects the latest status. Visit BLoC events are processed sequentially to avoid overlapping saves and retries.

## Run

From the project root:

    flutter pub get
    flutter run

## Tests

The visit serialization test checks fields and photo path. The sync retry test makes the first sync fail, triggers a retry, and checks that the visit becomes synced.

    flutter test

## Replacing the fake API

To connect a real backend, provide a production `ApiService` implementation and register it in `configureDependencies()` instead of `FakeApiService`. The backend must accept visit data and return a success response. Photo byte upload, authentication, server-side persistence, and conflict handling still need to be implemented for a real service.
