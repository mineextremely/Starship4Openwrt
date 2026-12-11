# SPDX-License-Identifier: MIT
#
# Starship for OpenWrt / ImmortalWrt
#
# This package wraps the official Starship prebuilt static musl binary.
# No Rust toolchain is required: the upstream release asset is downloaded
# at build time and verified against its SHA256.
#
include $(TOPDIR)/rules.mk

PKG_NAME:=starship
PKG_VERSION:=1.28.0
PKG_RELEASE:=1

PKG_SOURCE:=starship-aarch64-unknown-linux-musl.tar.gz
PKG_SOURCE_URL:=https://github.com/starship/starship/releases/download/v$(PKG_VERSION)
PKG_HASH:=d29296faadd11db877086492dca0a3e8bb042ddaf9c3501323102a35ea20a499

PKG_BUILD_DIR:=$(BUILD_DIR)/$(PKG_NAME)-$(PKG_VERSION)

PKG_MAINTAINER:=mineextremely
PKG_LICENSE:=ISC

# The upstream release asset is already a stripped static binary. Keep it
# byte-identical to the official file instead of re-running the SDK strip step
# (scripts/rstrip.sh), so the packaged binary hash can be compared against it.
RSTRIP:=:

include $(INCLUDE_DIR)/package.mk

define Package/starship
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=The minimal, blazing-fast, and infinitely customizable prompt
  URL:=https://starship.rs/
  DEPENDS:=
endef

define Package/starship/description
 Starship is a minimal, blazing-fast and infinitely customizable prompt
 for any shell.
 .
 This package installs the official prebuilt static musl binary for
 AArch64 (aarch64-unknown-linux-musl). It does not modify any shell
 configuration.
endef

define Build/Prepare
	rm -rf $(PKG_BUILD_DIR)
	$(INSTALL_DIR) $(PKG_BUILD_DIR)
	$(TAR) -xzf $(DL_DIR)/$(PKG_SOURCE) -C $(PKG_BUILD_DIR) --no-same-owner
endef

define Build/Compile
endef

define Package/starship/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/starship $(1)/usr/bin/starship
	$(INSTALL_DIR) $(1)/usr/share/licenses/starship
	$(INSTALL_DATA) ./LICENSE $(1)/usr/share/licenses/starship/LICENSE
endef

$(eval $(call BuildPackage,starship))
