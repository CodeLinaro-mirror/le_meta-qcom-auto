SECTION = "kernel"

DESCRIPTION = "Linux ${PV} early sample kernel for QCOM devices"
LICENSE = "GPL-2.0-only"

inherit kernel cml1

# Early-sample kernel only targets the QCOM auto boards currently bringing up ES silicon
COMPATIBLE_MACHINE = "(nord|eliza|sa8797-ride-sx|gvm-omnix|gen5)"

DEPENDS += "skales-native xxd-native"

# Share the config fragments with linux-qcom-next
FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:${THISDIR}/files:${THISDIR}/files/patches:"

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

do_configure:prepend() {
    # Use a copy of the 'defconfig' from the actual repo to merge fragments
    cp ${S}/arch/${ARCH}/configs/${KBUILD_DEFCONFIG} ${B}/.config

    # Merge fragment for QCOM value add features
    ${S}/scripts/kconfig/merge_config.sh -m -O ${B} ${B}/.config ${KBUILD_CONFIG_EXTRA} ${@" ".join(find_cfgs(d))}
}
