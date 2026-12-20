#!/bin/sh
# Resolves platform-specific version name and build number from pubspec.yaml.
#
# Precedence for <platform> in {ios, android}:
#   1. versions.<platform>  (e.g. versions: -> ios: 1.2.0+5)
#   2. version              (top-level fallback, e.g. version: 1.0.0+1)
#   3. 1.0.0+1              (default if neither is defined)
#
# If versions.<platform> omits "+<build>", the build number falls back to the
# top-level `version` build number (or 1).
#
# Usage:
#   tool/pubspec_version.sh <ios|android> [--full|--name|--number|--flutter-args] [--pubspec <path>]

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
PUBSPEC_PATH="$REPO_ROOT/pubspec.yaml"
PLATFORM=""
MODE="full"

while [ "$#" -gt 0 ]; do
  case "$1" in
    ios|android)
      PLATFORM="$1"
      shift
      ;;
    --full)
      MODE="full"
      shift
      ;;
    --name)
      MODE="name"
      shift
      ;;
    --number)
      MODE="number"
      shift
      ;;
    --flutter-args)
      MODE="flutter-args"
      shift
      ;;
    --pubspec)
      if [ "$#" -lt 2 ]; then
        echo "Missing path after --pubspec" >&2
        exit 1
      fi
      PUBSPEC_PATH="$2"
      shift 2
      ;;
    --pubspec=*)
      PUBSPEC_PATH="${1#--pubspec=}"
      shift
      ;;
    -h|--help)
      echo "Usage: $0 <ios|android> [--full|--name|--number|--flutter-args] [--pubspec <path>]"
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

if [ -z "$PLATFORM" ]; then
  echo "Platform required: specify 'ios' or 'android'." >&2
  exit 1
fi

if [ ! -f "$PUBSPEC_PATH" ]; then
  echo "pubspec.yaml not found at: $PUBSPEC_PATH" >&2
  exit 1
fi

awk -v target_platform="$PLATFORM" -v mode="$MODE" '
function trim(s) {
  sub(/^[ \t\r\n]+/, "", s)
  sub(/[ \t\r\n]+$/, "", s)
  return s
}

function unquote(s, first, last) {
  s = trim(s)
  if (length(s) >= 2) {
    first = substr(s, 1, 1)
    last = substr(s, length(s), 1)
    if ((first == "\"" && last == "\"") || (first == "\047" && last == "\047")) {
      s = trim(substr(s, 2, length(s) - 2))
    }
  }
  return s
}

BEGIN {
  in_versions = 0
  versions_indent = -1
  fallback_raw = ""
  platform_raw = ""
}

{
  sub(/\r$/, "", $0)
  line = $0
  sub(/#.*/, "", line)
  if (line ~ /^[ \t]*$/) {
    next
  }

  is_indented = (line ~ /^[ \t]/)
  if (!is_indented) {
    in_versions = 0
    versions_indent = -1
    if (line ~ /^version[ \t]*:/) {
      val = line
      sub(/^version[ \t]*:/, "", val)
      val = unquote(val)
      if (val != "") {
        fallback_raw = val
      }
    } else if (line ~ /^versions[ \t]*:[ \t]*$/) {
      in_versions = 1
    }
  } else if (in_versions) {
    match(line, /^[ \t]+/)
    indent = RLENGTH
    if (versions_indent < 0 || indent < versions_indent) {
      versions_indent = indent
    }
    if (indent == versions_indent) {
      trimmed = trim(line)
      if (trimmed ~ ("^" target_platform "[ \t]*:")) {
        val = trimmed
        sub("^" target_platform "[ \t]*:", "", val)
        val = unquote(val)
        if (val != "") {
          platform_raw = val
        }
      }
    }
  }
}

END {
  if (fallback_raw == "") {
    fallback_raw = "1.0.0+1"
  }

  plus_idx = index(fallback_raw, "+")
  if (plus_idx > 0) {
    fallback_name = trim(substr(fallback_raw, 1, plus_idx - 1))
    fallback_num = trim(substr(fallback_raw, plus_idx + 1))
    if (fallback_num == "") {
      print "Invalid empty build number after \047+\047 in pubspec.yaml version: " fallback_raw > "/dev/stderr"
      exit 2
    }
  } else {
    fallback_name = trim(fallback_raw)
    fallback_num = "1"
  }

  if (fallback_name == "") {
    fallback_name = "1.0.0"
  }

  if (platform_raw == "") {
    res_name = fallback_name
    res_num = fallback_num
  } else {
    p_idx = index(platform_raw, "+")
    if (p_idx > 0) {
      res_name = trim(substr(platform_raw, 1, p_idx - 1))
      res_num = trim(substr(platform_raw, p_idx + 1))
      if (res_name == "") {
        res_name = fallback_name
      }
      if (res_num == "") {
        print "Invalid empty build number after \047+\047 in pubspec.yaml versions." target_platform ": " platform_raw > "/dev/stderr"
        exit 2
      }
    } else {
      res_name = trim(platform_raw)
      res_num = fallback_num
    }
  }

  if (target_platform == "ios" && res_name !~ /^[0-9]+(\.[0-9]+){0,2}$/) {
    print "Invalid iOS version name (CFBundleShortVersionString must be 1-3 dot-separated integers): " res_name > "/dev/stderr"
    exit 2
  }

  if (target_platform == "android" && res_name !~ /^[0-9]+(\.[0-9]+){0,2}(-[0-9A-Za-z.-]+)?$/) {
    print "Invalid Android version name: " res_name > "/dev/stderr"
    exit 2
  }

  if (target_platform == "android" && (res_num !~ /^[0-9]+$/ || res_num + 0 <= 0)) {
    print "Invalid Android build number (must be a positive integer): " res_num > "/dev/stderr"
    exit 2
  }

  if (target_platform == "ios" && res_num !~ /^[0-9]+(\.[0-9]+)*$/) {
    print "Invalid iOS build number (CFBundleVersion must be numeric or dot-numeric): " res_num > "/dev/stderr"
    exit 2
  }

  if (mode == "name") {
    print res_name
  } else if (mode == "number") {
    print res_num
  } else if (mode == "flutter-args") {
    print "--build-name=" res_name " --build-number=" res_num
  } else {
    print res_name "+" res_num
  }
}
' "$PUBSPEC_PATH"
