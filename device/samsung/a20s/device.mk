#
# device/samsung/a20s/device.mk
# FOXIS OS - Custom AOSP 9.0 Pie for Samsung Galaxy A20s (SM-A207F)
# Qualcomm Snapdragon 450 (msm8953)
# Licensed under GPLv3
#

# Inherit from AOSP base
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/languages_default.mk)

# Device codename
PRODUCT_NAME := a20s
PRODUCT_DEVICE := a20s
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-A207F
PRODUCT_MANUFACTURER := samsung

# Fingerprint (use your own)
BUILD_FINGERPRINT := samsung/a20sxx/a20s:9/PPR1.180610.011/georgfoxis01:user/release-keys
PRODUCT_BUILD_FINGERPRINT := $(BUILD_FINGERPRINT)

# =====================================================================
# 1. REMOVE SAMSUNG BLOATWARE & GOOGLE SERVICES (NO GAPPS)
# =====================================================================
PRODUCT_PACKAGES_EXCLUDE := \
	SamsungCamera \
	SamsungGallery \
	SamsungWatchManager \
	SamsungCloudSync \
	SamsungFinder \
	SamsungInternet \
	GoogleFeedback \
	GoogleTTS \
	GooglePlayStore \
	GooglePlayServices \
	GooglePlayFramework

# =====================================================================
# 2. CRITICAL ANDROID FRAMEWORK (Keep for graphics & input)
# =====================================================================
PRODUCT_PACKAGES += \
	Launcher3 \
	Contacts \
	Calendar \
	Calculator \
	Settings \
	Dialer \
	Messaging

# =====================================================================
# 3. CORE SYSTEM BINARIES & LIBRARIES
# =====================================================================
PRODUCT_PACKAGES += \
	libandroid_runtime \
	libart \
	libcamera2ndk \
	libOpenSLES \
	libstagefright \
	libbinder \
	libcutils \
	libhardware \
	libhidlbase

# =====================================================================
# 4. AUDIO/VIDEO CODECS
# =====================================================================
PRODUCT_PACKAGES += \
	libstagefright_soft_aacdec \
	libstagefright_soft_aacenc \
	libstagefright_soft_amrdec \
	libstagefright_soft_amrenc \
	libstagefright_soft_flacenc \
	libstagefright_soft_h264dec \
	libstagefright_soft_h264enc \
	libstagefright_soft_mp3dec \
	libstagefright_soft_vorbisdec \
	libstagefright_soft_vp8dec \
	libstagefright_soft_vp9dec

# =====================================================================
# 5. HARDWARE MODULES (HAL)
# =====================================================================
PRODUCT_PACKAGES += \
	lights.msm8953 \
	power.msm8953 \
	audio.primary.msm8953 \
	audio.r_submix.default \
	audio.usb.default \
	sensors.msm8953 \
	hwcomposer.msm8953 \
	gralloc.msm8953 \
	memtrack.msm8953

# =====================================================================
# 6. KERNEL & RAMDISK
# =====================================================================
PRODUCT_COPY_FILES += \
	device/samsung/a20s/kernel:kernel \
	device/samsung/a20s/ramdisk.img:ramdisk.img

# =====================================================================
# 7. BUILD PROPERTIES - SECURITY DISABLED (PERMISSIVE MODE)
# =====================================================================
PRODUCT_PROPERTY_OVERRIDES += \
	ro.secure=0 \
	ro.debuggable=1 \
	ro.adb.secure=0 \
	ro.boot.selinux=permissive \
	ro.kernel.android.checkjni=0 \
	persist.sys.profiling_ms=0 \
	ro.com.google.clientidbase=android-samsung \
	ro.url.legal=http://www.google.com/intl/%s/mobile/android/basic/phone-legal.html \
	ro.url.legal.android_privacy=http://www.google.com/intl/%s/mobile/android/basic/privacy.html

# =====================================================================
# 8. DISABLE CRYPTO & VERITY
# =====================================================================
PRODUCT_PROPERTY_OVERRIDES += \
	ro.crypto.type=none \
	ro.crypto.state=unencrypted \
	ro.boot.verifiedbootstate=green \
	ro.boot.hardware=qcom

# =====================================================================
# 9. DISPLAY & GRAPHICS
# =====================================================================
PRODUCT_PROPERTY_OVERRIDES += \
	ro.opengles.version=196610 \
	ro.hardware.keystore=msm8953 \
	sys.usb.config=adb

# =====================================================================
# 10. PARTITIONS & FILESYSTEM
# =====================================================================
PRODUCT_PACKAGES += \
	e2fsprogs \
	mkfs.f2fs \
	libext2_blkid

# =====================================================================
# 11. VENDOR BLOBS (MSM8953 specific)
# =====================================================================
PRODUCT_COPY_FILES += \
	vendor/samsung/a20s/proprietary/lib64/libqdmetadata.so:system/lib64/libqdmetadata.so \
	vendor/samsung/a20s/proprietary/lib64/libc2dcolorconvert.so:system/lib64/libc2dcolorconvert.so \
	vendor/samsung/a20s/proprietary/lib/libc2dcolorconvert.so:system/lib/libc2dcolorconvert.so

# =====================================================================
# 12. INIT SCRIPTS
# =====================================================================
PRODUCT_COPY_FILES += \
	device/samsung/a20s/init.rc:root/init.rc \
	device/samsung/a20s/init.a20s.rc:root/init.a20s.rc \
	device/samsung/a20s/ueventd.rc:root/ueventd.rc

# =====================================================================
# 13. RECOVERY (Optional)
# =====================================================================
PRODUCT_COPY_FILES += \
	device/samsung/a20s/recovery.fstab:recovery.fstab

# =====================================================================
# 14. SEPOLICY & SELINUX
# =====================================================================
BOARD_SEPOLICY_DIRS += device/samsung/a20s/sepolicy
BOARD_SEPOLICY_M4DEFS += BOARD_PLAT_PUBLIC_SEPOLICY_DIR=$(PLAT_PUBLIC_SEPOLICY_DIR)

# =====================================================================
# 15. BOOTLOADER & ANDROID BOOT IMAGE
# =====================================================================
PRODUCT_PACKAGES += \
	bootloader

# Target emulation for build
TARGET_BOARD_PLATFORM := msm8953
TARGET_BOOTLOADER_BOARD_NAME := MSM8953

# Board flags
BOARD_KERNEL_CMDLINE := \
	console=ttyHSL0,115200n8 \
	androidboot.hardware=qcom \
	androidboot.selinux=permissive \
	msm_rtb.filter=0x3F ehci-hcd.park=3 \
	lpm_levels.sleep_disabled=1 \
	cma=16M@0-0xffffffff

BOARD_KERNEL_BASE := 0x80000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_MKBOOTIMG_ARGS := --kernel_offset 0x00008000 --ramdisk_offset 0x01000000 --tags_offset 0x00000100

# =====================================================================
# 16. STORAGE
# =====================================================================
TARGET_USERIMAGES_USE_EXT4 := true
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 3221225472
BOARD_USERDATAIMAGE_PARTITION_SIZE := 11605360640
BOARD_CACHEIMAGE_PARTITION_SIZE := 268435456
BOARD_PERSISTIMAGE_PARTITION_SIZE := 33554432

# Use f2fs if needed
PRODUCT_PACKAGES += \
	f2fstat

# =====================================================================
# 17. AUDIO
# =====================================================================
BOARD_USES_ALSA_AUDIO := true
AUDIO_FEATURE_ENABLED_PROXY_DEVICE := true

# =====================================================================
# 18. WIFI & BLUETOOTH
# =====================================================================
WPA_SUPPLICANT_VERSION := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_HOSTAPD_DRIVER := NL80211

BOARD_HAVE_BLUETOOTH := true
BOARD_HAVE_BLUETOOTH_QCOM := true
BLUETOOTH_HCI_USE_MCT := true

# =====================================================================
# 19. USB
# =====================================================================
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
	persist.sys.usb.config=adb

# =====================================================================
# 20. DALVIK/ART
# =====================================================================
PRODUCT_PROPERTY_OVERRIDES += \
	ro.dalvik.vm.appimageformat=lz4 \
	ro.dalvik.vm.dex2oat-cpu-set=0,1,2,3 \
	ro.dalvik.vm.dex2oat-threads=4 \
	ro.sys.usb.config=adb

# =====================================================================
# FINAL: Inherit from common
# =====================================================================
$(call inherit-product-if-exists, device/samsung/a20s/vendor.mk)
