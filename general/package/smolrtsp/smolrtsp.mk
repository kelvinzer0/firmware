################################################################################
#
# smolrtsp
#
################################################################################

SMOLRTSP_VERSION = e0bd01f79d4f2ffb3074731063afedf5bc027e73
SMOLRTSP_SITE = $(call github,openipc,smolrtsp,$(SMOLRTSP_VERSION))
SMOLRTSP_LICENSE = MIT
SMOLRTSP_LICENSE_FILES = LICENSE
SMOLRTSP_INSTALL_STAGING = YES

# Only H.264 is built: no other codec exists on these cameras.
SMOLRTSP_CONF_OPTS = \
	-DSMOLRTSP_WITH_H264=ON \
	-DSMOLRTSP_WITH_H265=OFF \
	-DSMOLRTSP_WITH_H266=OFF \
	-DSMOLRTSP_WITH_AV1=OFF \
	-DSMOLRTSP_WITH_JPEG=OFF \
	-DSMOLRTSP_WITH_JPEGXS=OFF

# Header-only dependencies that upstream pulls with CMake FetchContent
# (see its CMakeLists.txt). A Buildroot build has no network, so they come
# in as EXTRA_DOWNLOADS and are pointed at with FETCHCONTENT_SOURCE_DIR_*.
SMOLRTSP_EXTRA_DOWNLOADS = \
	https://github.com/hirrolot/slice99/archive/refs/tags/v0.7.8.tar.gz \
	https://github.com/hirrolot/metalang99/archive/refs/tags/v1.13.5.tar.gz \
	https://github.com/hirrolot/datatype99/archive/refs/tags/v1.6.5.tar.gz \
	https://github.com/hirrolot/interface99/archive/refs/tags/v1.0.2.tar.gz

SMOLRTSP_CONF_OPTS += \
	-DFETCHCONTENT_SOURCE_DIR_SLICE99=$(@D)/deps/slice99-src \
	-DFETCHCONTENT_SOURCE_DIR_METALANG99=$(@D)/deps/metalang99-src \
	-DFETCHCONTENT_SOURCE_DIR_DATATYPE99=$(@D)/deps/datatype99-src \
	-DFETCHCONTENT_SOURCE_DIR_INTERFACE99=$(@D)/deps/interface99-src

define SMOLRTSP_EXTRACT_HEADER_DEPS
	mkdir -p $(@D)/deps
	tar -xf $(SMOLRTSP_DL_DIR)/v0.7.8.tar.gz -C $(@D)/deps
	mv $(@D)/deps/slice99-0.7.8 $(@D)/deps/slice99-src
	tar -xf $(SMOLRTSP_DL_DIR)/v1.13.5.tar.gz -C $(@D)/deps
	mv $(@D)/deps/metalang99-1.13.5 $(@D)/deps/metalang99-src
	tar -xf $(SMOLRTSP_DL_DIR)/v1.6.5.tar.gz -C $(@D)/deps
	mv $(@D)/deps/datatype99-1.6.5 $(@D)/deps/datatype99-src
	tar -xf $(SMOLRTSP_DL_DIR)/v1.0.2.tar.gz -C $(@D)/deps
	mv $(@D)/deps/interface99-1.0.2 $(@D)/deps/interface99-src
endef
SMOLRTSP_PRE_CONFIGURE_HOOKS += SMOLRTSP_EXTRACT_HEADER_DEPS

# Upstream's CMakeLists has no install() rules (verified: installing it
# produces no files), so the library and headers are installed here.
define SMOLRTSP_INSTALL_STAGING_CMDS
	lib=$(@D)/libsmolrtsp.a; \
	[ -f $$lib ] || lib=$(@D)/buildroot-build/libsmolrtsp.a; \
	$(INSTALL) -D -m 0644 $$lib $(STAGING_DIR)/usr/lib/libsmolrtsp.a
	$(INSTALL) -D -m 0644 $(@D)/include/smolrtsp.h \
		$(STAGING_DIR)/usr/include/smolrtsp.h
	mkdir -p $(STAGING_DIR)/usr/include/smolrtsp
	cp -r $(@D)/include/smolrtsp/* $(STAGING_DIR)/usr/include/smolrtsp/
endef

# smolrtsp's public headers include the header-only deps' headers, so a
# consumer compiling against the staged smolrtsp needs them too.
define SMOLRTSP_INSTALL_DEPS_HEADERS
	mkdir -p $(STAGING_DIR)/usr/include
	cp -r $(@D)/deps/slice99-src/*.h $(STAGING_DIR)/usr/include/
	cp -r $(@D)/deps/metalang99-src/include/* $(STAGING_DIR)/usr/include/
	cp -r $(@D)/deps/datatype99-src/*.h $(STAGING_DIR)/usr/include/
	cp -r $(@D)/deps/interface99-src/*.h $(STAGING_DIR)/usr/include/
endef
SMOLRTSP_POST_INSTALL_STAGING_HOOKS += SMOLRTSP_INSTALL_DEPS_HEADERS

$(eval $(cmake-package))
