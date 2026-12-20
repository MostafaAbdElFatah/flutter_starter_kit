# PROMPTS.md — Reusable Prompts for SaudiGuide

> Copy-paste prompts that already encode the architecture. Use them to drive AI
> agents so output matches the codebase. Every prompt assumes the agent has read
> `.agents/rules/AGENTS.md` and `.agents/rules/PROJECT_CONTEXT.md`.

---

## Preamble (prepend to any prompt)

```
You are working in the SaudiGuide Flutter repo. Obey .agents/rules/AGENTS.md and
.agents/rules/PROJECT_CONTEXT.md. Clean Architecture, feature-first. State = Cubit on
BaseCubit with runLatest. DI = get_it + injectable. Errors = Failure/FailureType +
FailureState (no Either). Models = equatable + hand-written/json_serializable (no
Freezed). Presentation folder is pages/. Mirror lib/features/auth/. Do not invent
endpoints or packages. Ask if requirements are ambiguous. Run build_runner if DI/
models change; ensure flutter analyze + flutter test pass.
```

---

## New feature

```
Add a new feature `<name>` that <capability>.

Follow .agents/docs/28_feature_checklist.md build order (domain → data → presentation →
route → codegen → tests). Deliver:
- domain: entities (Equatable, no JSON), <Name>Repository contract, use cases
  (AsyncUseCase, one action each, @lazySingleton).
- data: <Name>Model (fromJson/toJson/fromEntity/toEntity), <Name>Endpoints
  (@lazySingleton, APIEndpoint), remote data source (extends RemoteDataSource),
  repo impl (@LazySingleton(as: <Name>Repository), maps to entities, Failure.handle).
- presentation: @injectable <Name>Cubit (BaseCubit, runLatest + isCanceled guard),
  sealed <Name>State (Initial/Loading/Loaded/Empty/Error implements FailureState),
  <Name>Page, feature widgets (const, ≤150 lines).
- router: <name>_routes.dart part file (Routes + Router + GoRouter extension),
  registered in AppRouter.
- tests: use case, repo, data source, cubit (bloc_test) incl. error/empty/cancel.
- localization: add LocalizationKeys and .tr() usage.

The API endpoints are: <list or "ask me">. Run build_runner. Report changes.
```

---

## Add a use case

```
Add a use case `<Verb><Noun>UseCase` to feature `<name>`: one business action,
extends AsyncUseCase<<Name>Repository, <ReturnEntity>, <Params>> (or UseCase for
sync), @lazySingleton, delegates to the repository. Add the repository method to
both the domain contract and the data impl (mapping to entity, Failure.handle).
Wire it into <Name>Cubit via runLatest. Add tests. Run build_runner.
```

---

## Add an endpoint + data call

```
Add endpoint `<name>` to <Name>Endpoints returning APIEndpoint(endpoint: '<path>',
method: HttpMethod.<verb>, body/queryParameters: ...). Add a method to
<Name>RemoteDataSource(Impl) using getSingle/getList/fetch with <Model>.fromJson,
throwing ServerException(response.errorMessage) on non-success. Expose it through
the repository (contract + impl, return entity). Do not touch Dio directly.
```

---

## Wire a screen to a Cubit

```
Create <Name>Page in features/<name>/presentation/pages. The router (in
<name>_routes.dart) provides <Name>Cubit via BlocProvider(create: di.get). In the
page: install buildErrorListener<<Name>Cubit, <Name>State>(); render with
BlocSelector/BlocBuilder over sealed states; dispatch intents via
context.read<<Name>Cubit>(); navigate via GoRouter extensions. No I/O in the page.
Localize all strings; theme all styles.
```

---

## Fix a bug

```
Bug: <symptom>. Follow .agents/rules/BUGFIX_WORKFLOW.md: reproduce, find root cause, identify
the owning layer, write a failing test, fix minimally, verify (analyze + test +
drive the flow), and report root cause + fix. Do not fix symptoms in the UI if the
cause is in data/domain.
```

---

## Refactor

```
Refactor <target> per .agents/rules/REFACTOR_GUIDE.md. No behavior change. Keep the diff to
the refactor only (separate from any feature work). Preserve public behavior; keep
tests green; add tests if coverage is missing around the change.
```

---

## Review my change

```
Review this diff against .agents/rules/REVIEW_CHECKLIST.md and .agents/docs/27_code_review.md, in
priority order: architecture/boundaries, correctness/error-handling, state/
concurrency, security, tests, naming/docs. Cite the specific doc for each blocking
finding. Report findings most-severe first.
```

---

## Write tests

```
Add tests for <target> per .agents/docs/20_testing.md. Mock at contracts (repo for use
case; data sources for repo; APIClient for data source; use cases for cubit via
bloc_test). Cover success, error (ServerException/Failure), empty, offline, and
cancellation. Ensure flutter test passes.
```

---

## Convert a stub to the real pattern

```
The <Name>Cubit currently returns hardcoded/mocked data (and/or has the real
use-case call commented out). Replace it with the real flow: call
_<name>UseCase(...) through runLatest keyed by <Name>Operation.<op>, guard
isCanceled, emit Loaded/Error. Ensure the use case → repository → data source →
endpoint chain exists; add missing pieces. Remove the placeholder + Future.delayed.
```

---

## Prompting tips

- Always name the feature and the exact layer(s) you want touched.
- Provide the endpoint/contract, or explicitly tell the agent to ask.
- Ask for the plan first on non-trivial tasks; approve before implementation.
- Require `build_runner` + `flutter analyze`/`flutter test` in the deliverable.
- Point the agent at `lib/features/auth/` as the reference when unsure.
