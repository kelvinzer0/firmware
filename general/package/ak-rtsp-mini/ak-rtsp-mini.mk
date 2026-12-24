################################################################################
#
# ak-rtsp-mini
#
################################################################################

AK_RTSP_MINI_VERSION = 5fafbded3f4fa2552890d78674d88aacd5cac86a
AK_RTSP_MINI_SITE = $(call github,openipc,ak3918ev200,$(AK_RTSP_MINI_VERSION))
AK_RTSP_MINI_LICENSE = MIT
AK_RTSP_MINI_LICENSE_FILES = LICENSE
AK_RTSP_MINI_DEPENDENCIES = smolrtsp anyka-osdrv-ak3918ev200

define AK_RTSP_MINI_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) CC="$(TARGET_CC)" AR="$(TARGET_AR)" build/libak3918.a
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) \
		-DSMOLRTSP_WITH_H264 \
		-I$(@D)/include -I$(STAGING_DIR)/usr/include \
		$(AK_RTSP_MINI_PKGDIR)/files/ak_rtsp_mini.c \
		$(@D)/build/libak3918.a -L$(STAGING_DIR)/usr/lib -lsmolrtsp \
		-o $(@D)/ak_rtsp_mini
endef

define AK_RTSP_MINI_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/ak_rtsp_mini $(TARGET_DIR)/usr/bin/ak_rtsp_mini
	$(INSTALL) -D -m 0755 $(AK_RTSP_MINI_PKGDIR)/files/S95akrtsp \
		$(TARGET_DIR)/etc/init.d/S95akrtsp
endef

$(eval $(generic-package))
