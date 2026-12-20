import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';

import '../../features/visits/data/repositories/local_visit_repository.dart';
import '../../features/visits/data/sources/local_visit_store.dart';
import '../../features/visits/data/sources/local_visit_photo_data_source.dart';
import '../../features/visits/data/sources/visit_remote_data_source.dart';
import '../../features/visits/domain/repositories/visit_repository.dart';
import '../../features/visits/domain/repositories/visit_photo_repository.dart';
import '../../features/visits/domain/use_cases/visit_use_cases.dart';
import '../../features/visits/presentation/visits_bloc.dart';
import '../network/api_service.dart';

final GetIt getIt = GetIt.instance;

void configureDependencies() {
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    ),
  );
  getIt.registerLazySingleton<ImagePicker>(() => ImagePicker());
  getIt.registerLazySingleton<VisitPhotoRepository>(
    () => LocalVisitPhotoDataSource(getIt<ImagePicker>()),
  );
  getIt.registerLazySingleton<CaptureShopFrontPhoto>(
    () => CaptureShopFrontPhoto(getIt<VisitPhotoRepository>()),
  );

  getIt.registerLazySingleton<LocalVisitStore>(
    () => LocalVisitStore(getIt<FlutterSecureStorage>()),
  );

  getIt.registerLazySingleton<ApiService>(() => FakeApiService());
  getIt.registerLazySingleton<VisitRemoteDataSource>(
    () => ApiVisitRemoteDataSource(getIt<ApiService>()),
  );

  getIt.registerLazySingleton<VisitRepository>(
    () => LocalVisitRepository(
      getIt<LocalVisitStore>(),
      getIt<VisitRemoteDataSource>(),
    ),
  );

  getIt.registerLazySingleton(() => GetVisits(getIt<VisitRepository>()));
  getIt.registerLazySingleton(() => SaveVisit(getIt<VisitRepository>()));
  getIt.registerLazySingleton(() => UpdateVisit(getIt<VisitRepository>()));
  getIt.registerLazySingleton(() => DeleteVisit(getIt<VisitRepository>()));
  getIt.registerLazySingleton(() => SyncVisit(getIt<VisitRepository>()));
  getIt.registerFactory(
    () => VisitsBloc(
      getVisits: getIt<GetVisits>(),
      saveVisit: getIt<SaveVisit>(),
      updateVisit: getIt<UpdateVisit>(),
      deleteVisit: getIt<DeleteVisit>(),
      syncVisit: getIt<SyncVisit>(),
    ),
  );
}
