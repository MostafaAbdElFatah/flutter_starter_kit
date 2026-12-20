# 20 — Testing

> What to test, how, and where. Unit-test use cases, repositories, and data
> sources; bloc-test Cubits; widget-test pages. Mock external systems with
> `mockito`; use `hive_ce_test` for storage.

---

## Introduction

Testing in SaudiGuide targets **business behavior**, not implementation trivia. The
Clean Architecture design makes each layer testable in isolation via its
contract: mock a repository to test a use case or Cubit; mock data sources to test a
repository; mock the `APIClient` to test a data source. Tests live under `test/`,
mirroring `lib/`.

---

## Theory

Tests are executable specifications of behavior. Because dependencies flow through
abstractions, we can substitute fakes at each boundary and assert outcomes
(returned entities, emitted states, thrown failures) without a device or network.
The test pyramid: many fast unit tests, fewer widget tests, few integration tests.

---

## Architecture

```
test/
└── features/<feature>/
    ├── domain/use_cases/<x>_usecase_test.dart      # mock repository
    ├── data/repository/<x>_repository_impl_test.dart # mock data sources
    ├── data/data_sources/<x>_remote_ds_test.dart   # mock APIClient
    └── presentation/cubit/<x>_cubit_test.dart      # mock use cases (bloc_test)

test/core/... mirrors core infrastructure where useful
```

Tooling: `flutter_test`, `mockito` (+ generated mocks), `bloc_test`, `hive_ce_test`.

---

## Test matrix (what to test per layer)

| Layer | Test | Mock |
|-------|------|------|
| Use case | delegates to repo, transforms result | `AuthRepository` |
| Repository impl | orchestration, mapping, caching policy, error wrap | remote + local data sources |
| Remote data source | endpoint used, success→model, non-success→`ServerException`, offline→`FailureType.noInternetConnection` | `APIClient`, `NetworkConnectivity` |
| Local data source | key usage, serialization | storage services (`hive_ce_test`) |
| Cubit | emitted state sequence, cancellation | use cases |
| Widget/Page | per-state rendering, intent dispatch | Cubit |

---

## Use case test

```dart
class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;
  late LoginUseCase useCase;
  final creds = LoginCredentials(email: 'a@b.com', password: 'x');
  final user = const User(id: '1', email: 'a@b.com', isVerified: true);

  setUp(() { repo = MockAuthRepository(); useCase = LoginUseCase(repo); });

  test('delegates to repository.login', () async {
    when(() => repo.login(creds)).thenAnswer((_) async => user);
    expect(await useCase(creds), user);
    verify(() => repo.login(creds)).called(1);
  });
}
```

---

## Repository test

```dart
test('login caches token + user and returns entity', () async {
  when(() => remote.login(any())).thenAnswer((_) async => loginUserModel);
  when(() => device.getDeviceModel()).thenAnswer((_) async => 'Pixel');
  final result = await repo.login(creds);
  verify(() => local.saveToken(loginUserModel.token)).called(1);
  verify(() => local.saveUser(loginUserModel.user)).called(1);
  expect(result, loginUserModel.user.toEntity());
});

test('wraps errors as Failure', () async {
  when(() => remote.login(any())).thenThrow(DioException(requestOptions: ro));
  expect(() => repo.login(creds), throwsA(isA<Failure>()));
});
```

---

## Data source test

```dart
test('non-success throws ServerException', () async {
  when(() => apiClient.fetch<TypedAPIResponse<LoginUserModel>>(target: any(named: 'target'), mapper: any(named: 'mapper')))
      .thenAnswer((_) async => TypedAPIResponse(statusCode: 422, message: 'bad'));
  when(() => connectivity.isConnected).thenAnswer((_) async => true);
  expect(() => dataSource.login(creds), throwsA(isA<ServerException>()));
});

test('offline throws noInternetConnection', () async {
  when(() => connectivity.isConnected).thenAnswer((_) async => false);
  expect(() => dataSource.login(creds), throwsA(FailureType.noInternetConnection));
});
```

---

## Cubit test

```dart
blocTest<AuthCubit, AuthState>(
  'emits [Loading, Authenticated] on success',
  build: () => AuthCubit(loginUseCase: login, registerUseCase: register, logoutUseCase: logout,
      isLoggedInUseCase: isLoggedIn, deleteAccountUseCase: del, getAuthenticatedUserUseCase: getUser),
  setUp: () => when(() => login(any())).thenAnswer((_) async => user),
  act: (c) => c.login(email: 'a@b.com', password: 'x'),
  expect: () => [isA<AuthLoading>(), isA<AuthAuthenticated>()],
);

blocTest<AuthCubit, AuthState>(
  'emits [Loading, Error] on failure',
  build: () => authCubit,
  setUp: () => when(() => login(any())).thenThrow(const ServerException('bad')),
  act: (c) => c.login(email: 'a@b.com', password: 'x'),
  expect: () => [isA<AuthLoading>(), isA<AuthError>()],
);
```

---

## Widget test

```dart
testWidgets('shows spinner on Loading', (tester) async {
  final cubit = MockCategoriesCubit();
  whenListen(cubit, Stream.value(const CategoriesLoading()), initialState: const CategoriesInitial());
  await tester.pumpWidget(MaterialApp(home: BlocProvider<CategoriesCubit>.value(value: cubit, child: const CategoriesListPage())));
  expect(find.byType(CategoriesShimmer), findsOneWidget);
});
```

---

## Storage test (Hive)

Use `hive_ce_test` to run against an in-memory box; assert `putJson`/`getJson`
round-trips and key usage. Never hit the real device keychain in unit tests — mock
`SecureStorageService`.

---

## Dependency Graph (testability)

```
UseCaseTest ─mocks─► AuthRepository
RepoTest    ─mocks─► Remote/Local DataSource, DeviceServices
DSTest      ─mocks─► APIClient, NetworkConnectivity
CubitTest   ─mocks─► UseCases
WidgetTest  ─mocks─► Cubit
```

## ASCII Diagram — test boundaries

```
[Widget]──mock──►[Cubit]──mock──►[UseCase]──mock──►[Repository]──mock──►[DataSource]──mock──►[APIClient]
   each arrow is a seam you can cut to isolate the unit under test
```

## Real-world Example

To test that a rapid double-login doesn't emit a stale `AuthAuthenticated`, drive
two `login` calls in a `blocTest` `act` and assert the emitted sequence contains a
single terminal state — exercising `runLatest` cancellation.

## Best Practices

- **Write a test for every file.** Each new or changed file gets a matching test
  under `test/` (mirroring `lib/`) covering its behavior — widgets included.
- Test behavior (outputs/emitted states/thrown failures), not private methods.
- One logical assertion focus per test.
- Use builders/fixtures for entities and models.
- Regenerate mocks with `build_runner` when signatures change.
- Cover the error and empty paths, not just happy paths.

## Anti-patterns

- Testing framework/generated code.
- Over-mocking value objects (use real entities).
- Snapshotting entire widget trees without asserting behavior.
- Network/disk in unit tests.

## Do / Don't

| Do | Don't |
|----|-------|
| Mock at contracts | Mock concrete impls |
| Assert emitted states | Assert internal fields |
| `hive_ce_test` for storage | Real keychain/box in unit tests |
| Cover error/empty paths | Only happy path |

## Bad Example

```dart
// ❌ hits real network, no isolation, asserts nothing meaningful
test('login', () async { final c = AuthCubit(...real deps...); await c.login(...); });
```

## Refactoring Example

Replace real dependencies with mocks, drive the intent, and assert the emitted
sequence via `blocTest`.

## Interview Notes

- Clean Architecture's payoff is testability: every seam is a mock point.
- `bloc_test` asserts state sequences declaratively.

## Performance Notes

Unit tests run in-process, in milliseconds; keep them free of I/O and timers where
possible (avoid `Future.delayed` in production code paths under test).

## Security Notes

Never embed real secrets/tokens in tests; use fakes. Assert tokens are stored via
secure storage (mocked), not Hive.

## Testing Notes (meta)

Run locally and in CI:

```bash
flutter analyze
flutter test --coverage
```

Coverage is a signal, not a target; prioritize business-critical paths (auth,
payments-adjacent flows, data integrity).

## PR Checklist

- [ ] New/changed use cases, repos, data sources have unit tests.
- [ ] Cubits have `bloc_test` coverage for success + failure.
- [ ] Critical UI flows have widget tests.
- [ ] Mocks regenerated; `flutter test` passes.

## Architecture Checklist

- [ ] Tests mock at contracts.
- [ ] Error/empty/cancellation paths covered.
- [ ] No real I/O in unit tests.

## References

- [06_domain_layer.md](06_domain_layer.md) · [09_repository_pattern.md](09_repository_pattern.md) · [10_bloc_guidelines.md](10_bloc_guidelines.md) · [14_error_handling.md](14_error_handling.md)

## Decision Notes

- **DN-20** Tooling is `flutter_test` + `mockito` + `hive_ce_test`; `bloc_test` is
  the recommended Cubit/Bloc harness. `test/` mirrors `lib/`.

## Summary

Test each layer in isolation through its contract: use cases against mocked repos,
repos against mocked data sources, data sources against a mocked `APIClient`, Cubits
via `bloc_test`, and pages via widget tests with mocked Cubits. Cover error, empty,
and cancellation paths. Mock external systems; never touch real network or keychain
in unit tests.
