#!/bin/sh
# Starship APK device acceptance test (ImmortalWrt/OpenWrt 25.12+, apk-tools 3).
#
# Usage: sh verify-device.sh /tmp/starship-1.28.0-r1.apk
#
# Installs the package, checks the binary, runs the Bash hook, uninstalls and
# verifies that no shell configuration was touched. A non-zero exit from
# "apk add/del" is only a warning when starship itself was installed/removed
# correctly: apk also recalculates the whole world, and an unrelated broken
# world entry from a third-party feed must not fail this test.
set -u

APK="${1:-}"
if [ -z "$APK" ] || [ ! -f "$APK" ]; then
  echo "usage: $0 /path/to/starship-*.apk" >&2
  exit 2
fi

FAIL=0
ok() { echo "OK: $1"; }
fail() { echo "FAIL: $1"; FAIL=1; }
say() { printf "\n== %s\n" "$*"; }
sha() { sha256sum "$1" 2>/dev/null | awk "{print \$1}"; }
snapshot() {
  for f in /etc/profile /etc/bash.bashrc "$HOME/.bashrc" "$HOME/.profile" /etc/config/system; do
    if [ -f "$f" ]; then
      printf "%s  %s\n" "$(sha "$f")" "$f"
    else
      printf "MISSING  %s\n" "$f"
    fi
  done
}

say system
uname -a
grep -E "^DISTRIB_(ID|RELEASE|TARGET|ARCH)=" /etc/openwrt_release 2>/dev/null || true
apk --version || true

say pre-install-state
BEFORE="$(snapshot)"
printf "%s\n" "$BEFORE"
USER_CFG_BEFORE=""
if [ -f "$HOME/.config/starship.toml" ]; then
  USER_CFG_BEFORE="$(sha "$HOME/.config/starship.toml")"
fi

say install
apk add --allow-untrusted "$APK"
ADD_RC=$?
if [ "$ADD_RC" -ne 0 ]; then
  echo "WARN: apk add exited $ADD_RC (unrelated world/feed problem? see output above)"
fi
if apk info -e starship >/dev/null 2>&1; then ok "package registered"; else fail "package registered"; fi

say verify-installation
if [ -x /usr/bin/starship ]; then ok "binary at /usr/bin/starship"; else fail "binary at /usr/bin/starship"; fi
if [ "$(command -v starship 2>/dev/null)" = "/usr/bin/starship" ]; then
  ok "command -v starship -> /usr/bin/starship"
else
  fail "command -v starship -> /usr/bin/starship"
fi
starship --version || fail "starship --version"

say package-contents
apk info -L starship 2>/dev/null || apk info --contents starship 2>/dev/null || true
if [ -f /usr/share/licenses/starship/LICENSE ]; then ok "license installed"; else fail "license installed"; fi

say bash-init
if command -v bash >/dev/null 2>&1; then
  bash -c 'eval "$(starship init bash)"; echo "OK: starship init bash"' || fail "starship init bash"
else
  echo "SKIP: bash is not installed on this image"
fi

say shell-config-untouched
AFTER="$(snapshot)"
if [ "$BEFORE" = "$AFTER" ]; then ok "profile/bashrc/config unchanged after install"; else fail "profile/bashrc/config unchanged after install"; fi

say uninstall
apk del starship
DEL_RC=$?
if [ "$DEL_RC" -ne 0 ]; then
  echo "WARN: apk del exited $DEL_RC (unrelated world/feed problem?)"
fi
if [ ! -e /usr/bin/starship ]; then ok "binary removed"; else fail "binary removed"; fi
if [ ! -e /usr/share/licenses/starship/LICENSE ]; then ok "license removed"; else fail "license removed"; fi
AFTER_DEL="$(snapshot)"
if [ "$BEFORE" = "$AFTER_DEL" ]; then ok "profile/bashrc/config unchanged after removal"; else fail "profile/bashrc/config unchanged after removal"; fi
if [ -n "$USER_CFG_BEFORE" ]; then
  if [ "$(sha "$HOME/.config/starship.toml")" = "$USER_CFG_BEFORE" ]; then
    ok "user starship.toml preserved"
  else
    fail "user starship.toml preserved"
  fi
fi

say reinstall
apk add --allow-untrusted "$APK"
RE_RC=$?
if [ "$RE_RC" -ne 0 ]; then
  echo "WARN: apk add exited $RE_RC (unrelated world/feed problem?)"
fi
if [ -x /usr/bin/starship ]; then ok "reinstalled binary works"; else fail "reinstalled binary works"; fi
starship --version || fail "starship --version after reinstall"

if [ "$FAIL" -ne 0 ]; then
  echo "SOME CHECKS FAILED"
  exit 1
fi
echo "ALL CHECKS PASSED"
