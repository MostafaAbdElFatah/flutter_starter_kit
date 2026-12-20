# FEATURE_TEMPLATE.md — New Feature Scaffolding

> Copy-paste, production-shaped templates for a new feature. Replace `Widget`-free
> placeholders `Thing`/`thing`/`things` with your feature's names. Mirrors
> `lib/features/auth/`. Build order + acceptance: `.agents/docs/28_feature_checklist.md`.

Assume a feature named `things` exposing "list things". Adjust nouns/verbs as needed.

---

## Folder layout

```
features/things/
├── data/
│   ├── data_sources/things_remote_data_source.dart
│   ├── models/thing_model.dart
│   ├── models/things_endpoint.dart
│   └── repository/things_repository.dart
├── domain/
│   ├── entities/thing.dart
│   ├── repository/things_repository.dart
│   └── use_cases/get_things_usecase.dart
└── presentation/
    ├── cubit/things_cubit.dart
    ├── cubit/things_state.dart
    ├── pages/things_page.dart
    └── widgets/thing_tile.dart
```

---

## 1. Entity — `domain/entities/thing.dart`

```dart
import 'package:equatable/equatable.dart';

/// A single Thing shown in the things list.
class Thing extends Equatable {
  const Thing({required this.id, required this.name});

  /// Unique identifier. Required.
  final String id;

  /// Display name. Required.
  final String name;

  Thing copyWith({String? id, String? name}) => Thing(id: id ?? this.id, name: name ?? this.name);

  @override
  List<Object?> get props => [id, name];
}
```

## 2. Repository contract — `domain/repository/things_repository.dart`

```dart
import '../entities/thing.dart';

/// Contract for reading Things. Implemented in the data layer.
abstract class ThingsRepository {
  /// Returns all Things. Throws [Failure] on error.
  Future<List<Thing>> getThings();
}
```

## 3. Use case — `domain/use_cases/get_things_usecase.dart`

```dart
import 'package:injectable/injectable.dart';
import '../../../../core/infrastructure/domain/use_cases/usecase.dart';
import '../entities/thing.dart';
import '../repository/things_repository.dart';

/// Loads the list of Things. Single business action.
@lazySingleton
class GetThingsUseCase extends AsyncUseCase<ThingsRepository, List<Thing>, NoParams> {
  GetThingsUseCase(super.repository);

  @override
  Future<List<Thing>> call(NoParams params) => repository.getThings();
}
```

## 4. Model (DTO) — `data/models/thing_model.dart`

```dart
import 'dart:convert';
import '../../domain/entities/thing.dart';

/// Data-layer representation of a Thing. Owns JSON (de)serialization + mapping.
class ThingModel {
  ThingModel({required this.id, required this.name});

  final String id;
  final String name;

  factory ThingModel.fromJson(Map<String, dynamic> json) =>
      ThingModel(id: json['id'] as String, name: (json['name'] as String? ?? '').trim());

  factory ThingModel.fromEntity(Thing e) => ThingModel(id: e.id, name: e.name);

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  Thing toEntity() => Thing(id: id, name: name);

  @override
  String toString() => jsonEncode(toJson());
}
```

## 5. Endpoints — `data/models/things_endpoint.dart`

```dart
import 'package:injectable/injectable.dart';
import '../../../../core/infrastructure/data/network/api_endpoint.dart';

/// API endpoints for the Things feature.
@lazySingleton
class ThingsEndpoints {
  /// GET /api/v1/things
  APIEndpoint list() => APIEndpoint(endpoint: '/things', method: HttpMethod.get);
}
```

## 6. Remote data source — `data/data_sources/things_remote_data_source.dart`

```dart
import 'package:injectable/injectable.dart';
import '../../../../core/infrastructure/data/data_sources/remote_datasource.dart';
import '../models/thing_model.dart';
import '../models/things_endpoint.dart';

/// Contract for remote Things access.
abstract class ThingsRemoteDataSource {
  Future<List<ThingModel>> getThings();
}

/// Dio-backed implementation using the shared [RemoteDataSource] base.
@LazySingleton(as: ThingsRemoteDataSource)
class ThingsRemoteDataSourceImpl extends RemoteDataSource implements ThingsRemoteDataSource {
  ThingsRemoteDataSourceImpl({required super.apiClient, required super.connectivity, required ThingsEndpoints endpoints})
      : _endpoints = endpoints;

  final ThingsEndpoints _endpoints;

  @override
  Future<List<ThingModel>> getThings() async {
    final response = await getList<ThingModel>(target: _endpoints.list(), mapper: ThingModel.fromJson);
    if (response.isSuccess) return response.requireData;
    throw ServerException(response.errorMessage);
  }
}
```

## 7. Repository impl — `data/repository/things_repository.dart`

```dart
import 'package:injectable/injectable.dart';
import '../../domain/entities/thing.dart';
import '../../domain/repository/things_repository.dart';
import '../data_sources/things_remote_data_source.dart';

/// Coordinates data sources and maps DTOs to entities.
@LazySingleton(as: ThingsRepository)
class ThingsRepositoryImpl implements ThingsRepository {
  ThingsRepositoryImpl({required ThingsRemoteDataSource remoteDataSource}) : _remote = remoteDataSource;

  final ThingsRemoteDataSource _remote;

  @override
  Future<List<Thing>> getThings() async {
    final models = await _remote.getThings();
    return models.map((m) => m.toEntity()).toList(growable: false);
  }
}
```

## 8. State — `presentation/cubit/things_state.dart`

```dart
part of 'things_cubit.dart';

/// Lifecycle: Initial → Loading → Loaded(→ isEmpty) ↘ Error
sealed class ThingsState extends Equatable {
  const ThingsState();
  @override
  List<Object?> get props => const [];
}

final class ThingsInitial extends ThingsState { const ThingsInitial(); }
final class ThingsLoading extends ThingsState { const ThingsLoading(); }

final class ThingsLoaded extends ThingsState {
  final List<Thing> things;
  const ThingsLoaded({required this.things});
  bool get isEmpty => things.isEmpty;
  @override
  List<Object?> get props => [things];
}

final class ThingsError extends ThingsState implements FailureState {
  @override
  final String errorMessage;
  const ThingsError({required this.errorMessage});
  @override
  List<Object?> get props => [errorMessage];
}
```

## 9. Cubit — `presentation/cubit/things_cubit.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/infrastructure/domain/use_cases/usecase.dart';
import '../../../../core/infrastructure/presentation/cubits/base_cubit.dart';
import '../../../../core/infrastructure/presentation/states/failure_state.dart';
import '../../domain/entities/thing.dart';
import '../../domain/use_cases/get_things_usecase.dart';

part 'things_state.dart';

/// Operation keys for cancellation via runLatest.
enum ThingsOperation { load }

/// Manages the Things list lifecycle.
@injectable
class ThingsCubit extends BaseCubit<ThingsState> {
  ThingsCubit({required GetThingsUseCase getThings})
      : _getThings = getThings,
        super(const ThingsInitial());

  final GetThingsUseCase _getThings;

  static ThingsCubit of(BuildContext context, {bool listen = false}) => BaseCubit.of(context, listen: listen);

  /// Loads Things. Emits Loading → Loaded/Error; drops superseded loads.
  Future<void> load() async {
    emit(const ThingsLoading());
    try {
      final result = await runLatest<List<Thing>>(ThingsOperation.load, _getThings(const NoParams()));
      if (result.isCanceled) return;
      emit(ThingsLoaded(things: result.requireValue<List<Thing>>()));
    } catch (error) {
      emit(ThingsError(errorMessage: error.toString()));
    }
  }
}
```

## 10. Page — `presentation/pages/things_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/infrastructure/presentation/states/failure_state.dart';
import '../cubit/things_cubit.dart';
import '../widgets/thing_tile.dart';

/// Displays the list of Things. Cubit is provided by the router.
class ThingsPage extends StatelessWidget {
  const ThingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<ThingsCubit, ThingsState>(
        listener: (context, state) {
          if (state is FailureState) context.openFailureDialog((state as FailureState).errorMessage);
        },
        child: BlocBuilder<ThingsCubit, ThingsState>(
          builder: (context, state) => switch (state) {
            ThingsInitial() || ThingsLoading() => const Center(child: CircularProgressIndicator()),
            ThingsLoaded(:final things) when things.isEmpty => const _ThingsEmpty(),
            ThingsLoaded(:final things) => ListView.builder(
                itemCount: things.length,
                itemBuilder: (context, i) => ThingTile(thing: things[i]),
              ),
            ThingsError() => const SizedBox.shrink(), // dialog handled by listener
          },
        ),
      ),
    );
  }
}

class _ThingsEmpty extends StatelessWidget {
  const _ThingsEmpty();
  @override
  Widget build(BuildContext context) => const Center(child: Text('—')); // localize
}
```

> Note: `context.openFailureDialog` comes from the context navigator extension used
> by `buildErrorListener`. You can replace the manual listener with
> `buildErrorListener<ThingsCubit, ThingsState>()`.

## 11. Widget — `presentation/widgets/thing_tile.dart`

```dart
import 'package:flutter/material.dart';
import '../../domain/entities/thing.dart';

/// A single Thing row. Purely presentational.
class ThingTile extends StatelessWidget {
  const ThingTile({super.key, required this.thing});

  /// The Thing to render. Required.
  final Thing thing;

  @override
  Widget build(BuildContext context) => ListTile(title: Text(thing.name));
}
```

## 12. Route — `core/router/things_routes.dart` (`part of app_router.dart`)

```dart
part of 'app_router.dart';

class ThingsRoutes {
  ThingsRoutes._();
  static const things = '/things';
}

class ThingsRouter {
  ThingsRouter._();
  static List<RouteBase> routes = [
    GoRoute(
      path: ThingsRoutes.things,
      builder: (context, state) => BlocProvider(
        create: (_) => di.get<ThingsCubit>(),
        child: const ThingsPage(),
      ),
    ),
  ];
}

extension GoRouterThingsRoutesExtension on GoRouter {
  void goToThings() => go(ThingsRoutes.things);
  void pushThings() => push(ThingsRoutes.things);
}
```

Register in `app_router.dart`:
```dart
part 'things_routes.dart';
// ...
routes: [ ...AuthRouter.routes, ...ThingsRouter.routes, /* … */ ],
```
And load the page when needed: `context.read<ThingsCubit>().load();` (e.g. in the
page's `initState` via a `StatefulWidget`, or on a trigger).

## 13. Codegen

```bash
dart run build_runner build --delete-conflicting-outputs
```

## 14. Tests (mirror `.agents/docs/20_testing.md`)

```dart
// use case
test('GetThingsUseCase delegates to repository', () async {
  when(() => repo.getThings()).thenAnswer((_) async => const [Thing(id: '1', name: 'A')]);
  expect(await GetThingsUseCase(repo)(const NoParams()), const [Thing(id: '1', name: 'A')]);
});

// cubit
blocTest<ThingsCubit, ThingsState>(
  'emits [Loading, Loaded]',
  build: () => ThingsCubit(getThings: getThings),
  setUp: () => when(() => getThings(const NoParams())).thenAnswer((_) async => const [Thing(id: '1', name: 'A')]),
  act: (c) => c.load(),
  expect: () => [isA<ThingsLoading>(), isA<ThingsLoaded>()],
);
```

---

## Final checklist (run `.agents/rules/TASK_CHECKLIST.md`)

- [ ] All 12 code files created in the right folders.
- [ ] `build_runner` run; DI resolves `ThingsCubit`.
- [ ] Route registered; `goToThings()` works.
- [ ] Tests green; `flutter analyze` clean; strings localized.
- [ ] Mirrors `auth`; no boundary violations.
