#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

COMMON_PATH := device/motorola/sm6225-common

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv7-a-neon
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := cortex-a9

# Audio
AUDIO_FEATURE_ENABLED_EXT_AMPLIFIER := true
AUDIO_FEATURE_ENABLED_EXTENDED_COMPRESS_FORMAT := true
AUDIO_FEATURE_ENABLED_GEF_SUPPORT := true
AUDIO_FEATURE_ENABLED_INSTANCE_ID := true
AUDIO_FEATURE_ENABLED_PROXY_DEVICE := true
AUDIO_FEATURE_ENABLED_SSR := true
BOARD_SUPPORTS_OPENSOURCE_STHAL := true
BOARD_SUPPORTS_SOUND_TRIGGER := true
BOARD_USES_ALSA_AUDIO := true

# Bootloader
TARGET_NO_BOOTLOADER := true

# Filesystem
TARGET_FS_CONFIG_GEN := \
    $(COMMON_PATH)/config.fs \
    $(COMMON_PATH)/mot_aids.fs

# GPS
BOARD_VENDOR_QCOM_GPS_LOC_API_HARDWARE := default

# HIDL
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += \
    hardware/motorola/vintf/device_framework_matrix.xml \
    hardware/qcom-caf/common/vendor_framework_compatibility_matrix.xml
DEVICE_MANIFEST_FILE := $(COMMON_PATH)/manifest.xml
DEVICE_MATRIX_FILE := hardware/qcom-caf/common/compatibility_matrix.xml
ODM_MANIFEST_FILES := $(COMMON_PATH)/manifest-qva.xml

# Kernel
BOARD_BOOT_HEADER_VERSION ?= 3
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_CMDLINE := \
    androidboot.console=ttyMSM0 \
    androidboot.hardware=qcom \
    androidboot.memcg=1 \
    console=ttyMSM0,115200n8 \
    earlycon=qcom_geni,0x4a90000 \
    loop.max_part=7 \
    service_locator.enable=1 \
    swiotlb=2048 \
    qcom_geni_serial.con_enabled=0 \
    firmware_class.path=/vendor/firmware_mnt/image,/vendor/firmware \
    androidboot.selinux=permissive \
    androidboot.usbcontroller=4e00000.dwc3 \
    ignore_loglevel \
    log_buf_len=4M \
    androidboot.first_stage_console=2
BOARD_KERNEL_IMAGE_NAME := Image
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_SEPARATED_DTBO := true
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
TARGET_KERNEL_CONFIG := gki_defconfig vendor/bengal_GKI.config vendor/ext_config/moto-bengal-515.config
TARGET_KERNEL_SOURCE := kernel/motorola/sm6225-5.15
TARGET_KERNEL_VERSION := 5.15
KERNEL_LTO := thin
TARGET_KERNEL_CLANG_VERSION := r596125

KERNEL_DT_MODULES_PATH := $(abspath kernel/motorola/sm6225-5.15-modules/qcom/opensource)

TARGET_KERNEL_ADDITIONAL_FLAGS += \
    TARGET_PRODUCT=$(TARGET_PRODUCT) \
    TARGET_BUILD_VARIANT=$(TARGET_BUILD_VARIANT) \
    LOCALVERSION= \
    CONFIG_MMI_QC3P_WT6670_DETECTED=y \
    CONFIG_MMI_QC3P_Z350_DETECTED=y \
    CONFIG_MMI_QC3P_TURBO_CHARGER=y \
    CONFIG_MMI_SGM41513_CHARGER=y \
    CONFIG_VIBRATOR_NOISE_CAMERA=y \
    CONFIG_TCPC_MAX_POLLING_COUNT=130 \
    CONFIG_INPUT_NOVA_DRM_PANEL=y \
    CONFIG_INPUT_NOVA_0FLASH_MMI_ENABLE_DOUBLE_TAP=y \
    CONFIG_INPUT_NOVA_0FLASH_MMI_NOTIFY_TOUCH_STATE=y \
    CONFIG_INPUT_FOCALTECH_0FLASH_MMI_ENABLE_DOUBLE_TAP=y \
    CONFIG_INPUT_FOCALTECH_0FLASH_MMI_NOTIFY_TOUCH_STATE=y \
    CONFIG_INPUT_ILI_0FLASH_MMI_ENABLE_DOUBLE_TAP=y \
    CONFIG_INPUT_ILI_0FLASH_MMI_NOTIFY_TOUCH_STATE=y \
    CONFIG_ILITEK_RESUME_BY_DDI=y \
    CONFIG_ILITEK_FW_PANEL=y \
    KBUILD_DTC_INCLUDE="$(KERNEL_DT_MODULES_PATH)/camera-kernel $(KERNEL_DT_MODULES_PATH)/audio-kernel/include $(KERNEL_DT_MODULES_PATH)/audio-kernel-devon/include"

TARGET_KERNEL_EXT_MODULE_ROOT := kernel/motorola/sm6225-5.15-modules
TARGET_KERNEL_EXT_MODULES := \
    qcom/opensource/mmrm-driver \
    qcom/opensource/mm-drivers/msm_ext_display \
    qcom/opensource/securemsm-kernel \
    qcom/opensource/dataipa/drivers/platform/msm \
    qcom/opensource/graphics-kernel \
    qcom/opensource/wlan/platform \
    qcom/opensource/datarmnet/core \
    qcom/opensource/display-drivers/msm \
    qcom/opensource/video-driver \
    qcom/opensource/camera-kernel \
    qcom/opensource/audio-kernel-devon \
    qcom/opensource/bt-kernel \
    qcom/opensource/wlan/qcacld-3.0 \
    motorola/drivers/mmi_annotate \
    motorola/drivers/sensors \
    motorola/drivers/misc/utag \
    motorola/drivers/misc/mmi_sys_temp \
    motorola/drivers/input/misc/qpnp_power_on_mmi \
    motorola/drivers/usb/typec/adapter_class \
    motorola/drivers/power/mmi_qc3p_wt6670f \
    motorola/drivers/power/cw2217b_fg_mmi \
    motorola/drivers/power/sm5602_fg_mmi \
    motorola/drivers/regulator/wl2864c \
    motorola/drivers/backlight/aw99703 \
    motorola/drivers/backlight/lm3697 \
    motorola/drivers/input/misc/fpc_fps_mmi \
    motorola/drivers/input/misc/ets_bix_mmi \
    motorola/drivers/mmi_info \
    motorola/drivers/misc/aw9610x \
    motorola/drivers/power/bq2597x_mmi_iio \
    motorola/drivers/power/mmi_discrete_turbo_charger \
    motorola/drivers/power/mmi_charger \
    motorola/drivers/misc/ldo_vibrator_mmi \
    motorola/drivers/nfc/st21nfc \
    motorola/drivers/tzlog_dump \
    motorola/drivers/watchdog_cpu_ctx \
    motorola/drivers/input/touchscreen/nova_0flash_mmi \
    motorola/drivers/input/touchscreen/focaltech_0flash_v2_mmi \
    motorola/drivers/input/touchscreen/ili9882_mmi \
    motorola/drivers/power/mmi_discrete_charger \
    motorola/drivers/power/qpnp_adaptive_charge \
    motorola/drivers/power/sgm4154x_chg_mmi \
    motorola/drivers/power/rt9471_chg_mmi \
    motorola/drivers/usb/typec/mmi_tcpc

# Partitions
-include vendor/lineage/config/BoardConfigReservedSize.mk

BOARD_FLASH_BLOCK_SIZE := 262144 # (BOARD_KERNEL_PAGESIZE * 64)
BOARD_USES_METADATA_PARTITION := true

BOARD_BOOTIMAGE_PARTITION_SIZE := 100663296
BOARD_DTBOIMG_PARTITION_SIZE := 25165824
BOARD_USERDATAIMAGE_PARTITION_SIZE ?= 118235312128

BOARD_SUPER_PARTITION_SIZE ?= 7583301632
BOARD_SUPER_PARTITION_GROUPS := moto_dynamic_partitions
BOARD_MOTO_DYNAMIC_PARTITIONS_PARTITION_LIST := system system_ext product vendor
BOARD_MOTO_DYNAMIC_PARTITIONS_SIZE ?= 7579107328 # BOARD_SUPER_PARTITION_SIZE - 4MB

BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4

TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true

TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_VENDOR := vendor

# Platform
BOARD_USES_QCOM_HARDWARE := true
TARGET_BOARD_PLATFORM := bengal

BOARD_ROOT_EXTRA_SYMLINKS := \
    /vendor/fsg:/fsg

# Power
TARGET_USES_INTERACTION_BOOST := true

# Properties
TARGET_ODM_PROP += $(COMMON_PATH)/odm.prop
TARGET_PRODUCT_PROP += $(COMMON_PATH)/product.prop
TARGET_SYSTEM_EXT_PROP += $(COMMON_PATH)/system_ext.prop
TARGET_VENDOR_PROP += $(COMMON_PATH)/vendor.prop

# RIL
ENABLE_VENDOR_RIL_SERVICE := true

# Recovery
BOARD_INCLUDE_RECOVERY_DTBO := true
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888

# Sepolicy
include device/lineage/sepolicy/libion/sepolicy.mk
include device/qcom/sepolicy_vndr/SEPolicy.mk
include hardware/motorola/sepolicy/qti/SEPolicy.mk

# Verified Boot
BOARD_AVB_ENABLE := true

ifneq (,$(AVB_CUSTOM_KEY_PATH))
BOARD_AVB_ALGORITHM := $(AVB_CUSTOM_ALGORITHM)
BOARD_AVB_KEY_PATH := $(AVB_CUSTOM_KEY_PATH)
else
AVB_CUSTOM_ALGORITHM := SHA256_RSA2048
AVB_CUSTOM_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
endif

ifneq ($(WITH_AVB),true)
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3
endif

# WiFi
BOARD_WLAN_DEVICE := qcwcn
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_WPA_SUPPLICANT_PRIVATE_LIB_EVENT := "ON"
WIFI_DRIVER_DEFAULT := qca_cld3
WIFI_DRIVER_STATE_CTRL_PARAM := "/dev/wlan"
WIFI_DRIVER_STATE_OFF := "OFF"
WIFI_DRIVER_STATE_ON := "ON"
WIFI_HIDL_FEATURE_DUAL_INTERFACE := true
WIFI_HIDL_UNIFIED_SUPPLICANT_SERVICE_RC_ENTRY := true
WPA_SUPPLICANT_VERSION := VER_0_8_X

# Inherit from the proprietary version
include vendor/motorola/sm6225-common/BoardConfigVendor.mk
