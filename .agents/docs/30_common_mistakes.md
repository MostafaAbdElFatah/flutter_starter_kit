# 30 — Common Mistakes

> A catalog of the mistakes that most often break SaudiGuide's architecture, each
> with the wrong pattern, the correct pattern, and a fix. Use this as a fast
> lookup during development and review.

---

## Introduction

Most defects and most architectural erosion come from a small set of recurring
mistakes: skipping the domain, leaking DTOs, putting I/O in the wrong layer, and
emitting stale state. This document enumerates them so humans and AI agents can
recognize and avoid them instantly.

---

## Theory

Anti-patterns are usually shortcuts that "work" locally but violate a boundary. The
cost is deferred: coupling, untestability, and bugs that surface later. Recognizing
the wrong shape is faster than reasoning from first principles each time.

---

## The mistake catalog

### 1. UI calls Dio directly

```
Wrong:   UI → Dio
Correct: UI → Cubit → UseCase → Repository → DataSource → APIClient
```

Fix: move the call behind a use case and a data source. No feature imports Dio.

### 2. Entity knows JSON

```
Wrong:   class User { factory User.fromJson(...) }
Correct: class UserModel { factory UserModel.fromJson(...); User toEntity(); }
```

Fix: serialization lives on the DTO in `data/models`, not the entity.

### 3. Cubit calls Firebase/Hive/Dio

```
Wrong:   Cubit → FirebaseMessaging.instance / Hive / Dio
Correct: Cubit → UseCase → Repository → FirebaseService / DataSource
```

Fix: Cubits orchestrate use cases only; I/O lives in data/services.

### 4. Cubit injects a repository

```
Wrong:   AuthCubit(AuthRepository repo)
Correct: AuthCubit(LoginUseCase login, ...)
```

Fix: inject use cases; the repository is a data-layer detail.

### 5. Model leaks to domain/presentation

```
Wrong:   Future<UserModel> login();  // in repository contract
Correct: Future<User> login();       // returns entity
```

Fix: map `model.toEntity()` at the repository boundary.

### 6. Raw exception reaches UI

```
Wrong:   catch (e) { emit(Error(e /* DioException */)); }
Correct: repo: catch (e) { throw Failure.handle(e); }  → cubit: emit(Error(e.toString()))
```

Fix: normalize at the data edge with `Failure.handle`; UI shows localized `Failure`.

### 7. Emit after await without cancellation guard

```
Wrong:   final u = await _loginUseCase(creds); emit(Authenticated(u));
Correct: final r = await runLatest(AuthOperation.login, _loginUseCase(creds));
         if (r.isCanceled) return; emit(Authenticated(r.requireValue<User>()));
```

Fix: use `runLatest` and check `isCanceled` (prevents stale emits, races).

### 8. `BlocBuilder` at the top of a big tree

```
Wrong:   BlocBuilder over the whole page for one flag
Correct: BlocSelector<Cubit, State, bool>(selector: (s) => s is Loading, ...)
```

Fix: scope rebuilds with `BlocSelector` + `const` sub-widgets.

### 9. Hardcoded strings/colors/routes

```
Wrong:   Text('Login'); Color(0xFF222222); Navigator.pushNamed('/login')
Correct: Text(LocalizationKeys.login.tr()); context.colorScheme.*; context.goToLogin()
```

Fix: centralize localization, theme, and routes.

### 10. Tokens/secrets in the wrong place

```
Wrong:   Hive.put('token', t); print('token=$t'); const apiKey = '...'
Correct: SecureStorageService.saveToken(t); EnviedField(obfuscate: true)
```

Fix: tokens → secure storage; secrets → envied; never log them.

### 11. Business logic in `build`

```
Wrong:   build() { final result = compute(); ... }
Correct: compute in the Cubit; build renders state only.
```

Fix: keep `build` pure; move logic to the Cubit/use case.

### 12. Inline endpoint URLs

```
Wrong:   apiClient.get('/api/v1/login')
Correct: AuthEndpoints.login(creds) → APIEndpoint(endpoint: '/login', ...)
```

Fix: centralize endpoints in the feature's `*_endpoint.dart`.

### 13. Manual DI graph / global lookup in widgets

```
Wrong:   AuthRepositoryImpl(remote: ..., local: ...) ; GetIt.I<Cubit>() in build
Correct: @LazySingleton(as: ...) + constructor injection; di.get in route builder
```

Fix: annotate and inject; resolve Cubits in route builders.

### 14. Hand-editing generated files

```
Wrong:   edit injection.config.dart / *.g.dart
Correct: change source + run build_runner
```

Fix: regenerate; never hand-edit generated output.

### 15. God use case / god class

```
Wrong:   AuthUseCase.loginRegisterLogout(...)
Correct: LoginUseCase, RegisterUseCase, LogoutUseCase
```

Fix: one action per use case; ≤200-line classes.

---

## Dependency Graph (correct shape to memorize)

```
Widget → Cubit(@injectable) → UseCase(@lazySingleton) → Repository(contract)
                                                            ▲
                                             RepositoryImpl(@LazySingleton as)
                                                → RemoteDataSource → APIClient(Dio)
                                                → LocalDataSource → Storage/Secure
errors: Failure.handle at data edge → FailureState in UI
async:  runLatest + isCanceled guard
```

## ASCII Diagram — mistake vs fix

```
❌ UI ─Dio─► API                      ✅ UI ─►Cubit─►UseCase─►Repo─►DataSource─►API
❌ Entity.fromJson                    ✅ Model.fromJson → toEntity
❌ Cubit(repo)                        ✅ Cubit(useCase)
❌ emit after await                   ✅ runLatest + isCanceled
❌ Hive token / print token           ✅ SecureStorage token, no logs
```

## Real-world Example

The `categories` Cubit currently contains a hardcoded placeholder list and a
`Future.delayed`, with the real `_getCategoriesUseCase(...)` call commented out.
That's a stub, not the target shape — the correct pattern (uncommented) is:

```dart
final result = await runLatest<List<Category>>(
  CategoriesOperation.loadCategories, _getCategoriesUseCase(const NoParams()));
if (result.isCanceled) return;
emit(CategoriesLoaded(categories: result.requireValue<List<Category>>()));
```

## Best Practices

- When unsure, compare against the `auth` feature.
- Ask "which layer owns this?" before writing I/O.
- Prefer reuse of base classes/components over new abstractions.

## Anti-patterns

See the 15 entries above — each is an anti-pattern with its fix.

## Do / Don't (master table)

| Do | Don't |
|----|-------|
| UI→Cubit→UseCase→Repo→DataSource | UI→Dio |
| `Model.fromJson` | `Entity.fromJson` |
| Inject use cases | Inject repositories |
| Return entities | Return models |
| `Failure.handle` | Raw exceptions |
| `runLatest` + guard | Unguarded emit |
| `BlocSelector` | Top-level `BlocBuilder` |
| Localize/theme/route centrally | Hardcode strings/colors/paths |
| Secure storage + envied | Hive tokens / source secrets |
| Regenerate codegen | Hand-edit generated files |

## Bad Example

```dart
// ❌ collects five mistakes at once
class ProfilePage extends StatefulWidget { ... }
class _S extends State<ProfilePage> {
  void initState() {
    Dio().get('/api/v1/me').then((r) => setState(() => user = User.fromJson(r.data))); // 1,2,11,12
  }
}
```

## Refactoring Example

Fix the above: create `Profile` entity + `ProfileRepository` + `GetProfileUseCase`,
a `ProfileModel` with `fromJson/toEntity`, a `ProfileEndpoints` provider, a remote
data source extending `RemoteDataSource`, a `@LazySingleton(as: ProfileRepository)`
impl, and a `ProfileCubit` using `runLatest`; render with `BlocBuilder`.

## Interview Notes

- Every mistake here is a boundary violation or a stale-state bug.
- The fix is always "move it to the layer that owns it" or "guard the emit."

## Performance / Security / Testing Notes

- **Performance:** #7 and #8 are the common perf/correctness bugs.
- **Security:** #10 is the critical security mistake.
- **Testing:** mistakes #1–#6 are prevented by testing at contracts.

## PR Checklist

- [ ] None of the 15 mistakes present.
- [ ] Matches the `auth` reference shape.
- [ ] Codegen fresh; analyze + tests green.

## Architecture Checklist

- [ ] Correct layer ownership for all I/O.
- [ ] Entities in, models hidden; errors typed; emits guarded.

## References

- [05_dependency_rule.md](05_dependency_rule.md) · [14_error_handling.md](14_error_handling.md) · [10_bloc_guidelines.md](10_bloc_guidelines.md) · [22_security.md](22_security.md) · [27_code_review.md](27_code_review.md)

## Decision Notes

- **DN-30** This catalog is the fast-lookup companion to the deeper docs; when a
  reviewer or AI agent spots one of these shapes, they cite this file plus the
  detailed doc.

## Summary

The recurring mistakes are boundary violations (I/O in the wrong layer, DTO/entity
leaks, injecting repositories) and stale-state bugs (unguarded emits, top-level
`BlocBuilder`), plus security slips (tokens/secrets misplaced) and codegen misuse.
Each has a one-line fix: move it to the owning layer, guard the emit, or centralize
the resource. When in doubt, mirror `auth`.
