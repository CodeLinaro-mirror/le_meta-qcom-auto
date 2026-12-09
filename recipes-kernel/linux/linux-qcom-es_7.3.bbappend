SECTION = "kernel"

DESCRIPTION = "Linux ${PV} early sample kernel for QCOM devices"
LICENSE = "GPL-2.0-only"

inherit kernel cml1

# Early-sample kernel only targets the QCOM auto boards currently bringing up ES silicon
COMPATIBLE_MACHINE = "(nord|eliza|sa8797-ride-sx|gvm-omnix|gen5)"

DEPENDS += "skales-native xxd-native"

# Share the config fragments with linux-qcom-next
FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}_${LINUX_VERSION}:${THISDIR}/${PN}_${LINUX_VERSION}/patches:"

# Only pull in pahole (for BTF generation) when the openembedded-layer collection
# that provides pahole-native is present; otherwise skip BTF to avoid a missing-dependency build failure
KERNEL_PAHOLE ?= '${@bb.utils.contains("BBFILE_COLLECTIONS", "openembedded-layer", "1", "0", d)}'
do_configure[depends] += '${@oe.utils.vartrue("KERNEL_PAHOLE", "pahole-native:do_populate_sysroot", "", d)}'
EXTRA_OEMAKE += '${@oe.utils.vartrue("KERNEL_PAHOLE", "", "PAHOLE=false", d)}'

# enabled on this early-sample kernel
SRC_URI:append = " \
    file://configs/bsp-additions.cfg \
"

KBUILD_DEFCONFIG ?= "defconfig"

# Build up the config fragment list applied on top of defconfig: base hardening,
# then pruning and QCOM defaults, then debug extras when DEBUG_BUILD is enabled
KBUILD_CONFIG_EXTRA = "${S}/kernel/configs/hardening.config"
KBUILD_CONFIG_EXTRA:append = " ${S}/arch/arm64/configs/prune.config"
KBUILD_CONFIG_EXTRA:append = " ${S}/arch/arm64/configs/qcom.config"
KBUILD_CONFIG_EXTRA:append = " ${@oe.utils.vartrue('DEBUG_BUILD', '${S}/kernel/configs/debug.config', '', d)}"
KBUILD_CONFIG_EXTRA:append = " ${@oe.utils.vartrue('DEBUG_BUILD', '${S}/arch/arm64/configs/qcom_debug.config', '', d)}"

# Emit a /__symbols__ node in the base DTBs so the OOT dtbo overlay
# (nord-ride_overlay.dtbo) can be applied with fdtoverlay at merge time.
do_compile:prepend() {
    export DTC_FLAGS="-@"
}

do_deploy:append() {
    install -m 0644 ${B}/vmlinux ${DEPLOYDIR}
    install -d ${DEPLOYDIR}/build-artifacts/dtb
    for dtb in ${KERNEL_MACHINE_DTB}; do
        if [ -f ${B}/$dtb ]; then
            install -m 0644 ${B}/$dtb ${DEPLOYDIR}/build-artifacts/dtb/
        fi
    done
}

do_configure:prepend() {
    # Use a copy of the 'defconfig' from the actual repo to merge fragments
    cp ${S}/arch/${ARCH}/configs/${KBUILD_DEFCONFIG} ${B}/.config

    # Merge fragment for QCOM value add features
    ${S}/scripts/kconfig/merge_config.sh -m -O ${B} ${B}/.config ${KBUILD_CONFIG_EXTRA} ${@" ".join(find_cfgs(d))}
}

# NOTE: do NOT override do_packagedata. The oe-core do_packagedata is a Python
# function that syncs the split kernel-module package metadata (1789 modules)
# from the recipe workdir into the global PKGDATA_DIR. Overriding it with an
# empty stub breaks do_package_write_ipk (no kernel-module-*.ipk get emitted)
# and leaves the kernel-modules aggregate pkgdata missing — which in turn breaks
# early-ramdisk module loading and core-image-platform license_create_manifest.
# QLI-2.0-AUTO does not override this task; matching it produces the 1789
# kernel-module IPKs the early ramdisk needs.

# Remove SDK task dependency on kernel - not needed for image build
do_populate_sdk[noexec] = "1"
