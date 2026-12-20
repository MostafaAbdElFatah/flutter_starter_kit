# Zsh wrapper adding build, clean, pod, version, and codegen shortcuts to `flutter`:
#
#   Codegen, Quality, Versions & Clean:
#     flutter gen               -> dart run build_runner build --delete-conflicting-outputs
#     flutter check             -> dart format . + flutter analyze + flutter test
#     flutter versions          -> print resolved iOS & Android versions from pubspec.yaml
#     flutter clean-all         -> flutter clean + flutter pub get + optional sync iOS version
#     flutter clean-ios         -> flutter clean + wipe iOS Pods/Flutter + pub get + pod install
#     flutter clean-ios-deep    -> clean-ios + wipe Xcode DerivedData + pod cache clean + --repo-update
#     flutter pods              -> flutter pub get + pod install
#     flutter pods-update       -> flutter pub get + pod install --repo-update
#     flutter pods-clean        -> flutter pub get + pod cache clean --all + pod install --repo-update
#
#   Obfuscated Release Builds (auto-resolves `versions.ios` / `versions.android` -> `version`):
#     flutter build ipa-release -> flutter build ipa --release --obfuscate --split-debug-info=build/debug-info
#     flutter build apk-stage | apk-prod | apk-dev
#     flutter build aab-stage | aab-prod | aab-dev
#     flutter build ipa-stage | ipa-prod | ipa-dev
#     flutter build ios-stage | ios-prod | ios-dev
#
# Enable permanently in zsh (run from the project root):
#   echo 'source "'"$(pwd)"'/tool/flutter_shortcuts.zsh"' >> ~/.zshrc && source ~/.zshrc

flutter() {
  local _ios_clean_paths=(
    ios/Pods
    ios/Podfile.lock
    ios/.symlinks
    ios/Flutter/Flutter.framework
    ios/Flutter/engine
    ios/Flutter/Flutter.podspec
  )

  case "${1:-}" in
    gen)
      shift
      command dart run build_runner build --delete-conflicting-outputs "$@"
      return $?
      ;;
    check)
      shift
      command dart format . && command flutter analyze && command flutter test "$@"
      return $?
      ;;
    versions)
      if [[ -f ./tool/pubspec_version.sh ]]; then
        if [[ -x ./ios/scripts/sync_ios_version.sh ]]; then
          ./ios/scripts/sync_ios_version.sh || return $?
        fi
        local _ios_ver _android_ver
        _ios_ver="$(sh ./tool/pubspec_version.sh ios)" || return $?
        _android_ver="$(sh ./tool/pubspec_version.sh android)" || return $?
        echo "iOS:     ${_ios_ver}"
        echo "Android: ${_android_ver}"
        return 0
      fi
      echo "tool/pubspec_version.sh not found in current directory." >&2
      return 1
      ;;
    clean-all)
      command flutter clean && command flutter pub get || return $?
      if [[ -x ./ios/scripts/sync_ios_version.sh ]]; then
        ./ios/scripts/sync_ios_version.sh || return $?
      fi
      return 0
      ;;
    clean-ios)
      command flutter clean \
        && rm -rf "${_ios_clean_paths[@]}" \
        && command flutter pub get \
        && (cd ios && command pod install)
      return $?
      ;;
    clean-ios-deep)
      command flutter clean \
        && rm -rf "${_ios_clean_paths[@]}" ~/Library/Developer/Xcode/DerivedData/* \
        && command flutter pub get \
        && (cd ios && command pod cache clean --all && command pod install --repo-update)
      return $?
      ;;
    pods)
      command flutter pub get && (cd ios && command pod install)
      return $?
      ;;
    pods-update)
      command flutter pub get && (cd ios && command pod install --repo-update)
      return $?
      ;;
    pods-clean)
      command flutter pub get && (cd ios && command pod cache clean --all && command pod install --repo-update)
      return $?
      ;;
    build)
      local target="${2:-}"
      local -a _ver_flags=()
      local _has_build_name=0
      local _has_build_number=0
      local _is_help=0
      local _arg

      if (( $# >= 2 )); then
        for _arg in "${@:2}"; do
          case "$_arg" in
            -h|--help)
              _is_help=1
              ;;
          esac
        done
      fi

      if (( $# >= 3 )); then
        for _arg in "${@:3}"; do
          case "$_arg" in
            --build-name|--build-name=*)
              _has_build_name=1
              ;;
            --build-number|--build-number=*)
              _has_build_number=1
              ;;
          esac
        done
      fi

      if (( _is_help )); then
        case "$target" in
          ipa-release|apk-dev|apk-stage|apk-prod|aab-dev|aab-stage|aab-prod|ipa-dev|ipa-stage|ipa-prod|ios-dev|ios-stage|ios-prod)
            echo "Usage: flutter build $target [extra flutter build args]"
            return 0
            ;;
          *)
            command flutter "$@"
            return $?
            ;;
        esac
      fi

      local _platform=""
      case "$target" in
        apk|appbundle|apk-dev|apk-stage|apk-prod|aab-dev|aab-stage|aab-prod)
          _platform="android"
          ;;
        ipa|ios|ipa-release|ipa-dev|ipa-stage|ipa-prod|ios-dev|ios-stage|ios-prod)
          _platform="ios"
          if [[ -x ./ios/scripts/sync_ios_version.sh ]]; then
            ./ios/scripts/sync_ios_version.sh || return $?
          fi
          ;;
      esac

      if [[ -n "$_platform" && -f ./tool/pubspec_version.sh ]]; then
        if (( ! _has_build_name )); then
          local _bname
          _bname="$(sh ./tool/pubspec_version.sh "$_platform" --name)" || return $?
          _ver_flags+=( "--build-name=${_bname}" )
        fi
        if (( ! _has_build_number )); then
          local _bnum
          _bnum="$(sh ./tool/pubspec_version.sh "$_platform" --number)" || return $?
          _ver_flags+=( "--build-number=${_bnum}" )
        fi
      fi

      case "$target" in
        ipa-release)
          shift 2
          command flutter build ipa --release \
            --obfuscate \
            --split-debug-info=build/debug-info \
            "${_ver_flags[@]}" \
            "$@"
          return $?
          ;;
        apk-dev|apk-stage|apk-prod)
          local env="${target#apk-}"
          shift 2
          command flutter build apk --release \
            --obfuscate \
            --split-debug-info=build/debug-info \
            --dart-define="APP_ENV=${env}" \
            "${_ver_flags[@]}" \
            "$@"
          return $?
          ;;
        aab-dev|aab-stage|aab-prod)
          local env="${target#aab-}"
          shift 2
          command flutter build appbundle --release \
            --obfuscate \
            --split-debug-info=build/debug-info \
            --dart-define="APP_ENV=${env}" \
            "${_ver_flags[@]}" \
            "$@"
          return $?
          ;;
        ipa-dev|ipa-stage|ipa-prod)
          local env="${target#ipa-}"
          shift 2
          command flutter build ipa --release \
            --obfuscate \
            --split-debug-info=build/debug-info \
            --dart-define="APP_ENV=${env}" \
            "${_ver_flags[@]}" \
            "$@"
          return $?
          ;;
        ios-dev|ios-stage|ios-prod)
          local env="${target#ios-}"
          shift 2
          command flutter build ios --release \
            --obfuscate \
            --split-debug-info=build/debug-info \
            --dart-define="APP_ENV=${env}" \
            "${_ver_flags[@]}" \
            "$@"
          return $?
          ;;
        apk|appbundle|ipa|ios)
          shift 2
          command flutter build "$target" "${_ver_flags[@]}" "$@"
          return $?
          ;;
      esac
      ;;
  esac

  command flutter "$@"
}
