# 29 — Release Process

> How SaudiGuide ships: versioning, flavor builds, signing, store submission, and
> post-release verification. Executed through CI/CD + Fastlane
> ([25_ci_cd.md](25_ci_cd.md)).

---

## Introduction

The release process turns a green `dev` into a production build on Google Play and
the App Store, reproducibly and traceably. It covers version bumping, tagging,
flavor-aware release builds, signing, store submission via Fastlane, and staged
rollout with monitoring.

---

## Theory

Releases must be reproducible (same commit → same artifact), traceable (a build maps
to a tag and changelog), and reversible (staged rollout + rollback plan). Automating
the pipeline removes human variance and makes releases boring — which is the goal.

---

## Versioning

`pubspec.yaml` `version: <semver>+<build>` (currently `1.0.0+1`).

- `MAJOR.MINOR.PATCH` semver for the user-facing version.
- `+<build>` is the monotonically increasing build number (must increase for every
  store upload).
- Bump in a `chore(release): vX.Y.Z` commit; tag `vX.Y.Z` on `main`.

```
version: 1.2.0+15   # 1.2.0 user-facing, build 15
```

---

## Release flow

```
dev (green) ─► PR to main ─► merge ─► tag vX.Y.Z
   ─► Release pipeline:
        ├─ inject env/.env.prod (secrets)
        ├─ build_runner
        ├─ flutter build appbundle --flavor prod --dart-define=FLAVOR=prod
        ├─ flutter build ipa --flavor prod --dart-define=FLAVOR=prod
        ├─ sign (keystore / provisioning)
        └─ Fastlane: Play internal track + TestFlight
   ─► QA on internal/TestFlight ─► promote to production (staged rollout)
   ─► monitor ─► full rollout or rollback
```

---

## Pre-release checklist

- [ ] `dev` is green (CI: format, codegen, analyze, test).
- [ ] Version + build number bumped in `pubspec.yaml`.
- [ ] Changelog/release notes prepared.
- [ ] `env/.env.prod` secrets available in CI (not committed).
- [ ] Prod flavor config correct (Android `productFlavors`, iOS scheme,
      Firebase config per flavor).
- [ ] Store assets (screenshots, descriptions) current if changed.
- [ ] Smoke test on a prod-flavor build (login, home, search, offers, notifications).

---

## Build & sign

- Android: `flutter build appbundle --release --flavor prod --dart-define=FLAVOR=prod`;
  sign with the Play upload key (from CI secrets); AAB for Play.
- iOS: `flutter build ipa --release --flavor prod --dart-define=FLAVOR=prod`;
  sign via `match`/provisioning; upload to TestFlight.
- Build numbers must increase; never reuse.

---

## Store submission (Fastlane)

- `bundle exec fastlane deploy_internal` (Android → Play internal track).
- `bundle exec fastlane beta` (iOS → TestFlight).
- After QA sign-off, promote Android to production with a **staged rollout**
  (e.g. 10% → 50% → 100%) and submit iOS for review.

---

## Post-release verification

- [ ] Install the store build (internal/TestFlight) and run smoke tests.
- [ ] Verify prod base URL + API key are active (correct flavor).
- [ ] Watch crash-free rate and key funnels (Crashlytics/Analytics once added —
      [23_firebase.md](23_firebase.md)).
- [ ] Confirm push notifications deliver end to end.
- [ ] Tag confirmed-good; keep the previous build ready for rollback.

---

## Rollback plan

- **Android:** halt the staged rollout; roll back to the previous production release
  in Play Console.
- **iOS:** expedite a hotfix build (Apple has no instant rollback); if severe, remove
  from sale and submit a fixed build.
- Always keep the last known-good AAB/IPA and its tag.

---

## Dependency Graph

```
pubspec version+build ─► tag vX.Y.Z ─► Release pipeline (flavor=prod) ─► Fastlane ─► stores
env/.env.prod (secrets) ─► envied ─► AppConfig(prod) ─► build targets prod backend
```

## ASCII Diagram — staged rollout

```
tag ─► build+sign ─► internal/TestFlight QA ─► prod 10% ─► monitor ─► 50% ─► 100%
                                                   │ regression
                                                   └► halt + rollback to previous
```

## Real-world Example

A `v1.2.0` tag triggers the release pipeline: it injects prod secrets, regenerates
DI, builds the prod flavor for both platforms, and Fastlane uploads to Play internal
and TestFlight. After QA, Android goes to a 10% staged rollout while crash-free rate
is watched before widening.

## Best Practices

- Automate the whole path; no local release builds.
- Always increase the build number.
- Stage Android rollouts; monitor before widening.
- Keep the previous build for rollback.
- Release from `main` only, on a tag.

## Anti-patterns

- Manual store uploads from a laptop.
- Reusing build numbers.
- Full 100% rollout with no monitoring.
- Shipping from `dev` or a feature branch.

## Do / Don't

| Do | Don't |
|----|-------|
| Tag `main`, build in CI | Build/upload locally |
| Bump `+build` every upload | Reuse build numbers |
| Staged rollout | Instant 100% |
| Prod flavor via `--dart-define` | Hand-edit env binding |

## Bad Example

Uploading a debug-signed, dev-flavor APK to the Play production track from a
developer machine — wrong signing, wrong backend, unreproducible.

## Refactoring Example

Replace a manual release with the tagged CI + Fastlane flow: bump version, tag,
let the pipeline build/sign/upload, then stage the rollout.

## Interview Notes

- Reproducible + traceable + reversible = the three release invariants.
- Build number monotonicity is a store requirement.

## Performance Notes

Run Android and iOS release jobs in parallel; cache SDK/pub/Gradle to keep release
builds fast.

## Security Notes

- Prod secrets and signing keys live only in the CI vault.
- Verify the shipped build targets the prod backend (correct `AppConfig`).
- Restrict release pipelines to protected `main` + required approvals.
- See [22_security.md](22_security.md).

## Testing Notes

- Smoke test the actual store build before promoting.
- Include integration/smoke tests in the release lane where valuable.

## PR / Release Checklist

- [ ] Version + build bumped; tagged on `main`.
- [ ] Prod flavor + env verified.
- [ ] Signed via CI secrets; uploaded via Fastlane.
- [ ] Post-release smoke + monitoring done; rollback ready.

## Architecture Checklist

- [ ] Build targets prod `AppConfig`.
- [ ] Generated files fresh.
- [ ] No secrets in artifacts.

## References

- [25_ci_cd.md](25_ci_cd.md) · [24_flavors.md](24_flavors.md) · [26_git_workflow.md](26_git_workflow.md) · [22_security.md](22_security.md) · [23_firebase.md](23_firebase.md)

## Decision Notes

- **DN-29** Releases are tag-driven from protected `main`, built per flavor with
  injected prod secrets, distributed via Fastlane, and rolled out in stages with a
  rollback plan.

## Summary

Ship by bumping version + build, tagging `main`, and letting CI + Fastlane build the
signed prod flavor for both platforms with injected secrets. Distribute to
internal/TestFlight for QA, promote to production via staged rollout, verify with
smoke tests and monitoring, and keep the previous build ready for rollback.
