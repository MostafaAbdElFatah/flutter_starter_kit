.DEFAULT_GOAL := help

.PHONY: help gen check versions \
	clean clean-ios clean-ios-deep \
	pods pods-update pods-clean \
	ipa \
	apk-dev apk-stage apk-prod \
	aab-dev aab-stage aab-prod \
	ipa-dev ipa-stage ipa-prod \
	ios-dev ios-stage ios-prod

OBFUSCATE_FLAGS = --obfuscate --split-debug-info=build/debug-info
PUBSPEC_VERSION = sh ./tool/pubspec_version.sh
SYNC_IOS_VERSION = [ ! -x ./ios/scripts/sync_ios_version.sh ] || ./ios/scripts/sync_ios_version.sh
IOS_CLEAN_PATHS = ios/Pods ios/Podfile.lock ios/.symlinks \
	ios/Flutter/Flutter.framework ios/Flutter/engine ios/Flutter/Flutter.podspec

help:
	@echo "Flutter Starter Kit Build, Clean & Dev Shortcuts:"
	@echo ""
	@echo "  Codegen & Quality:"
	@echo "    make gen             Run build_runner (--delete-conflicting-outputs)"
	@echo "    make check           Format, analyze, and run tests"
	@echo "    make versions        Print resolved iOS & Android versions from pubspec.yaml"
	@echo ""
	@echo "  Clean & CocoaPods (reduced to 1 step each):"
	@echo "    make clean           flutter clean + flutter pub get"
	@echo "    make clean-ios       Reset Flutter + iOS Pods + pub get + pod install"
	@echo "    make clean-ios-deep  Full reset (+ Xcode DerivedData + pod cache clean --all + --repo-update)"
	@echo "    make pods            flutter pub get + pod install"
	@echo "    make pods-update     flutter pub get + pod install --repo-update"
	@echo "    make pods-clean      flutter pub get + pod cache clean --all + pod install --repo-update"
	@echo ""
	@echo "  Staging (QA):"
	@echo "    make apk-stage       Build obfuscated release APK (stage)"
	@echo "    make aab-stage       Build obfuscated release App Bundle (stage)"
	@echo "    make ipa-stage       Build obfuscated release iOS IPA (stage)"
	@echo "    make ios-stage       Prepare obfuscated iOS release for Xcode Archive (stage)"
	@echo ""
	@echo "  Production (Store):"
	@echo "    make ipa             Build obfuscated release iOS IPA (prod)"
	@echo "    make ipa-prod        Build obfuscated release iOS IPA (prod)"
	@echo "    make apk-prod        Build obfuscated release APK (prod)"
	@echo "    make aab-prod        Build obfuscated release App Bundle (prod)"
	@echo "    make ios-prod        Prepare obfuscated iOS release for Xcode Archive (prod)"
	@echo ""
	@echo "  Development:"
	@echo "    make apk-dev         Build obfuscated release APK (dev)"
	@echo "    make aab-dev         Build obfuscated release App Bundle (dev)"
	@echo "    make ipa-dev         Build obfuscated release iOS IPA (dev)"
	@echo "    make ios-dev         Prepare obfuscated iOS release for Xcode Archive (dev)"

# ================================
#       Clean & CocoaPods
# ================================

clean:
	flutter clean
	flutter pub get
	@$(SYNC_IOS_VERSION)

clean-ios:
	flutter clean
	rm -rf $(IOS_CLEAN_PATHS)
	flutter pub get
	cd ios && pod install

clean-ios-deep:
	flutter clean
	rm -rf $(IOS_CLEAN_PATHS) ~/Library/Developer/Xcode/DerivedData/*
	flutter pub get
	cd ios && pod cache clean --all && pod install --repo-update

pods:
	flutter pub get
	cd ios && pod install

pods-update:
	flutter pub get
	cd ios && pod install --repo-update

pods-clean:
	flutter pub get
	cd ios && pod cache clean --all && pod install --repo-update

# ================================
#          Staging (QA)
# ================================

apk-stage:
	ver_flags="$$($(PUBSPEC_VERSION) android --flutter-args)" && \
		flutter build apk --release $(OBFUSCATE_FLAGS) $$ver_flags --dart-define=APP_ENV=stage

aab-stage:
	ver_flags="$$($(PUBSPEC_VERSION) android --flutter-args)" && \
		flutter build appbundle --release $(OBFUSCATE_FLAGS) $$ver_flags --dart-define=APP_ENV=stage

ipa-stage:
	@$(SYNC_IOS_VERSION)
	ver_flags="$$($(PUBSPEC_VERSION) ios --flutter-args)" && \
		flutter build ipa --release $(OBFUSCATE_FLAGS) $$ver_flags --dart-define=APP_ENV=stage

ios-stage:
	@$(SYNC_IOS_VERSION)
	ver_flags="$$($(PUBSPEC_VERSION) ios --flutter-args)" && \
		flutter build ios --release $(OBFUSCATE_FLAGS) $$ver_flags --dart-define=APP_ENV=stage

# ================================
#       Production (Store)
# ================================

ipa: ipa-prod

apk-prod:
	ver_flags="$$($(PUBSPEC_VERSION) android --flutter-args)" && \
		flutter build apk --release $(OBFUSCATE_FLAGS) $$ver_flags --dart-define=APP_ENV=prod

aab-prod:
	ver_flags="$$($(PUBSPEC_VERSION) android --flutter-args)" && \
		flutter build appbundle --release $(OBFUSCATE_FLAGS) $$ver_flags --dart-define=APP_ENV=prod

ipa-prod:
	@$(SYNC_IOS_VERSION)
	ver_flags="$$($(PUBSPEC_VERSION) ios --flutter-args)" && \
		flutter build ipa --release $(OBFUSCATE_FLAGS) $$ver_flags --dart-define=APP_ENV=prod

ios-prod:
	@$(SYNC_IOS_VERSION)
	ver_flags="$$($(PUBSPEC_VERSION) ios --flutter-args)" && \
		flutter build ios --release $(OBFUSCATE_FLAGS) $$ver_flags --dart-define=APP_ENV=prod

# ================================
#          Development
# ================================

apk-dev:
	ver_flags="$$($(PUBSPEC_VERSION) android --flutter-args)" && \
		flutter build apk --release $(OBFUSCATE_FLAGS) $$ver_flags --dart-define=APP_ENV=dev

aab-dev:
	ver_flags="$$($(PUBSPEC_VERSION) android --flutter-args)" && \
		flutter build appbundle --release $(OBFUSCATE_FLAGS) $$ver_flags --dart-define=APP_ENV=dev

ipa-dev:
	@$(SYNC_IOS_VERSION)
	ver_flags="$$($(PUBSPEC_VERSION) ios --flutter-args)" && \
		flutter build ipa --release $(OBFUSCATE_FLAGS) $$ver_flags --dart-define=APP_ENV=dev

ios-dev:
	@$(SYNC_IOS_VERSION)
	ver_flags="$$($(PUBSPEC_VERSION) ios --flutter-args)" && \
		flutter build ios --release $(OBFUSCATE_FLAGS) $$ver_flags --dart-define=APP_ENV=dev

# ================================
#       Codegen & Quality
# ================================

versions:
	@$(SYNC_IOS_VERSION)
	@ios_ver="$$($(PUBSPEC_VERSION) ios)" && \
		android_ver="$$($(PUBSPEC_VERSION) android)" && \
		echo "iOS:     $$ios_ver" && \
		echo "Android: $$android_ver"

gen:
	dart run build_runner build --delete-conflicting-outputs

check:
	dart format .
	flutter analyze
	flutter test
