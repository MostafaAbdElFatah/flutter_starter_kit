# 25 — CI/CD

> Continuous integration and delivery for SaudiGuide across GitHub Actions and
> Azure DevOps, with Fastlane for Android and iOS distribution. Codegen, analyze,
> test, and flavor-aware builds are first-class pipeline steps.

---

## Introduction

CI/CD automates quality gates and delivery. Every PR must pass formatting, static
analysis, codegen freshness, and tests before merge; releases are built per flavor
and shipped via Fastlane to Google Play and TestFlight/App Store. This document
provides reference pipelines for GitHub Actions and Azure DevOps plus Fastlane
lanes.

---

## Theory

A pipeline is the executable definition of "done": it enforces the same checks for
every contributor and every AI-generated change, removes "works on my machine," and
makes releases reproducible. Because SaudiGuide relies on code generation
(injectable, json_serializable, hive_ce, envied) and flavors, the pipeline must run
`build_runner` and inject env secrets.

---

## Architecture — pipeline stages

```
PR pipeline (must pass to merge)
  ├─ setup (Flutter SDK, cache pub)
  ├─ pub get
  ├─ inject env (.env.<flavor> from secrets)
  ├─ build_runner build --delete-conflicting-outputs
  ├─ dart format --set-exit-if-changed
  ├─ flutter analyze
  └─ flutter test --coverage

Release pipeline (on tag / protected branch)
  ├─ all PR steps
  ├─ build (flavor-specific): apk/appbundle + ipa
  ├─ sign (keystore / provisioning profile from secrets)
  └─ deploy (Fastlane → Play / TestFlight)
```

---

## Required quality gates

| Gate | Command | Blocks merge |
|------|---------|--------------|
| Format | `dart format --set-exit-if-changed .` | ✅ |
| Codegen fresh | `dart run build_runner build --delete-conflicting-outputs` then no diff | ✅ |
| Analyze | `flutter analyze` | ✅ |
| Tests | `flutter test` | ✅ |
| Build | `flutter build appbundle --flavor prod` (release lane) | ✅ (release) |

---

## GitHub Actions — CI (reference)

`.github/workflows/ci.yml`:

```yaml
name: CI
on:
  pull_request:
    branches: [main, dev]
  push:
    branches: [main, dev]

jobs:
  analyze-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          channel: stable
          cache: true
      - name: Inject env files
        run: |
          mkdir -p env
          printf '%s' "${{ secrets.ENV_DEV }}" > env/.env.dev
          printf '%s' "${{ secrets.ENV_STAGE }}" > env/.env.stage
          printf '%s' "${{ secrets.ENV_PROD }}" > env/.env.prod
      - run: flutter pub get
      - run: dart run build_runner build --delete-conflicting-outputs
      - run: dart format --set-exit-if-changed .
      - run: flutter analyze
      - run: flutter test --coverage
      - uses: actions/upload-artifact@v4
        with: { name: coverage, path: coverage/lcov.info }
```

---

## GitHub Actions — Release (reference)

`.github/workflows/release.yml` (triggered on `v*` tags):

```yaml
name: Release
on:
  push:
    tags: ['v*']

jobs:
  android:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with: { channel: stable, cache: true }
      - run: |
          mkdir -p env
          printf '%s' "${{ secrets.ENV_PROD }}" > env/.env.prod
      - run: flutter pub get
      - run: dart run build_runner build --delete-conflicting-outputs
      - run: flutter build appbundle --release --flavor prod --dart-define=FLAVOR=prod
      - name: Fastlane deploy (Play internal)
        working-directory: android
        run: bundle exec fastlane deploy_internal
        env:
          PLAY_JSON_KEY: ${{ secrets.PLAY_JSON_KEY }}

  ios:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with: { channel: stable, cache: true }
      - run: |
          mkdir -p env
          printf '%s' "${{ secrets.ENV_PROD }}" > env/.env.prod
      - run: flutter pub get
      - run: dart run build_runner build --delete-conflicting-outputs
      - name: Fastlane beta (TestFlight)
        working-directory: ios
        run: bundle exec fastlane beta
        env:
          APP_STORE_CONNECT_KEY: ${{ secrets.ASC_KEY }}
          MATCH_PASSWORD: ${{ secrets.MATCH_PASSWORD }}
```

---

## Azure DevOps — pipeline (reference)

`azure-pipelines.yml`:

```yaml
trigger:
  branches: { include: [main, dev] }

pool: { vmImage: 'ubuntu-latest' }

steps:
  - task: FlutterInstall@0
    inputs: { channel: 'stable' }
  - script: |
      mkdir -p env
      echo "$(ENV_DEV)" > env/.env.dev
      echo "$(ENV_PROD)" > env/.env.prod
    displayName: Inject env
  - script: flutter pub get
    displayName: Pub get
  - script: dart run build_runner build --delete-conflicting-outputs
    displayName: Codegen
  - script: dart format --set-exit-if-changed .
    displayName: Format check
  - script: flutter analyze
    displayName: Analyze
  - script: flutter test --coverage
    displayName: Test
  - task: PublishBuildArtifacts@1
    inputs: { PathtoPublish: 'coverage/lcov.info', ArtifactName: 'coverage' }
```

Store `ENV_DEV`/`ENV_PROD`, signing keys, and Fastlane creds as pipeline secret
variables / secure files.

---

## Fastlane — Android (`android/fastlane/Fastfile`)

```ruby
default_platform(:android)
platform :android do
  desc "Build + upload prod bundle to Play internal track"
  lane :deploy_internal do
    sh("flutter build appbundle --release --flavor prod --dart-define=FLAVOR=prod")
    upload_to_play_store(
      track: "internal",
      aab: "../build/app/outputs/bundle/prodRelease/app-prod-release.aab",
      json_key: ENV["PLAY_JSON_KEY"],
      skip_upload_metadata: true, skip_upload_images: true
    )
  end
end
```

## Fastlane — iOS (`ios/fastlane/Fastfile`)

```ruby
default_platform(:ios)
platform :ios do
  desc "Build + upload to TestFlight"
  lane :beta do
    match(type: "appstore", readonly: true)
    sh("flutter build ipa --release --flavor prod --dart-define=FLAVOR=prod --export-options-plist=ExportOptions.plist")
    upload_to_testflight(ipa: "../build/ios/ipa/saudi_guide.ipa", skip_waiting_for_build_processing: true)
  end
end
```

---

## Dependency Graph

```
PR ─► CI (format, codegen, analyze, test) ─► merge gate
tag ─► Release ─► build(flavor) ─► Fastlane ─► Play / TestFlight
secrets(env, signing, store keys) ─► injected at runtime
```

## ASCII Diagram — commit to store

```
push branch ──► CI checks ──► PR review ──► merge to main
tag v1.2.0  ──► release build (prod flavor) ──► sign ──► Fastlane ──► Play internal / TestFlight
```

## Real-world Example

A PR that forgets to regenerate DI fails the "codegen fresh" gate: CI runs
`build_runner`, the working tree now differs from the committed
`injection.config.dart`, and the pipeline flags the diff — preventing a broken
graph from merging.

## Best Practices

- Cache the pub and build_runner outputs to speed pipelines.
- Fail on format/analyze/test; treat warnings as errors.
- Inject `.env.*` from secrets; never commit them.
- Version bumps drive tags; tags drive releases.
- Keep Fastlane the single deploy mechanism per platform.

## Anti-patterns

- Building releases from a local machine.
- Committing secrets or signing keys.
- Skipping codegen in CI (stale generated files).
- Manual store uploads.

## Do / Don't

| Do | Don't |
|----|-------|
| `--dart-define=FLAVOR=prod` | hardcode env in CI code |
| Secrets in CI vault | secrets in repo |
| Fastlane lanes | manual `gradlew`/Xcode uploads |
| `--set-exit-if-changed` | ignore formatting drift |

## Bad Example

```yaml
# ❌ no codegen, no env injection, no format/analyze gate
steps:
  - run: flutter build apk
```

## Refactoring Example

Add env injection, `build_runner`, `dart format --set-exit-if-changed`,
`flutter analyze`, and `flutter test` before any build step.

## Interview Notes

- CI enforces "done"; codegen freshness is a required gate here.
- Fastlane standardizes signing + distribution across platforms.

## Performance Notes

Cache SDK + pub + Gradle to keep PR CI under a few minutes; run Android/iOS release
jobs in parallel.

## Security Notes

- All secrets via CI vault/secure files.
- Signing keys never in the repo.
- Restrict release pipelines to protected branches/tags and required approvals.
- See [22_security.md](22_security.md).

## Testing Notes

- CI runs `flutter test --coverage`; publish coverage as an artifact.
- Add smoke/integration tests to release lanes where valuable.

## PR Checklist

- [ ] CI green (format, codegen, analyze, test).
- [ ] No secrets committed.
- [ ] Generated files committed and fresh.
- [ ] Release notes/version updated when tagging.

## Architecture Checklist

- [ ] Flavor-aware builds via `--dart-define`.
- [ ] Env injected from secrets.
- [ ] Deploy via Fastlane only.

## References

- [24_flavors.md](24_flavors.md) · [29_release_process.md](29_release_process.md) · [26_git_workflow.md](26_git_workflow.md) · [22_security.md](22_security.md)

## Decision Notes

- **DN-25** Two CI providers are documented (GitHub Actions and Azure DevOps) so
  teams can adopt either; Fastlane is the canonical deploy tool for both platforms.
  Env files are injected at runtime from secrets, matching the `envied` design.

## Summary

Every PR passes format, codegen, analyze, and test; releases build per flavor with
env secrets injected and ship via Fastlane to Play and TestFlight. Reference
pipelines are provided for GitHub Actions and Azure DevOps. Generated files must be
fresh, secrets must come from the CI vault, and deployment goes through Fastlane
only.
