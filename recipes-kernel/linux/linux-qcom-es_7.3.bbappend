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


# Additional kernel configs.
SRC_URI:append = " \
    file://configs/bsp-additions.cfg \
    file://configs/disable-tee.cfg \
    file://configs/disable-qseecom.cfg \
    file://configs/disable-qce.cfg \
    file://0001-qcom_scm_addon-Enable-qcom-scm-addons.patch \
    file://0002-qcom_scm-add-qcom_scm_she_op.patch \
    file://0002-qcom_scm-add-legacy-qtee-smcinvoke-helper.patch \
    file://0003-qcom-scm-allow-qseecom-on-nord.patch \
    file://0004-qcom_scm-add-support-for-tzlog.patch \
    file://0005-qcom_scm-combined-waitq-and-skip_mutex-fixes.patch \
    file://0002-pmdomain-core-Skip-sync_state-when-pd_ignore_unused-.patch \
    file://0001-QCLINUX-iommu-arm-smmu-protect-the-dereference-of-ad.patch \
    file://0002-arm-smmu-add-qcom-secure-vmid.patch \
    file://0003-arm-smmu-qcom-enable-secure-pagetable-alloc.patch \
    file://0006-arm-smmu-qcom-zero-secure-pgtable-pages.patch  \
    file://0004-firmware-qcom_scm-add-assign_mem_regions.patch \
    file://0001-PENDING-firmware-qcom-scm-Export-dump-mode-caps-API.patch \
    file://0005-iommu-allow-fault-handler-to-coexist-with-DMA-API-domain-cookie.patch \
    file://0014-mailbox-qcom-cpucp-restructure-the-cpucp-mailbox-dri.patch \
    file://0015-scmi-support-for-scmi-vendor-protocol-and-log-driver.patch \
    file://0016-arm64-dts-qcom-nord-add-reg-names-to-cpucp-mbox-node.patch \
    file://0019-soc-qcom-socinfo-Report-SA8797P-as-QAM8797P.patch \
    file://0020-buffer-fix-NULL-pointer-deref-in-__bh_submit-for-vi.patch \
    file://0002-uapi-add-ccu_qup-header.patch \
    file://0003-uapi-add-smcinvoke-header.patch \
	file://minidump/0001-PENDING-kallsyms-Export-kallsyms_lookup_name.patch \
    file://minidump/0002-PENDING-printk-sched-Export-internal-symbols-require.patch \
"

# Enable Ethernet patch.
SRC_URI:append = " \
    file://ethernet/0001-PENDING-dt-bindings-arm64-dts-qcom-nord-add-common-Ethernet-node.patch \
    file://ethernet/0002-PENDING-net-pcs-add-Qualcomm-automotive-XPCS-driver.patch \
    file://ethernet/0003-PENDING-net-stmmac-enable-DW25GMAC-MMC-counters.patch \
    file://ethernet/0004-PENDING-net-stmmac-validate-Qualcomm-ETHQOS-match-data.patch \
    file://ethernet/0005-PENDING-net-stmmac-relocate-DWXGMAC-PPS-registers.patch \
    file://ethernet/0006-PENDING-net-stmmac-integrate-Qualcomm-automotive-PCS.patch \
    file://ethernet/0007-PENDING-net-stmmac-qcom-ethqos-read-HDMA-mapping-from-DT-and-add-CBS-POR.patch \
    file://ethernet/0008-PENDING-phy-qcom-add-SCMI-managed-Ethernet-SerDes-PHY.patch \
    file://ethernet/0009-PENDING-net-stmmac-qcom-ethqos-restore-HLOS-SCMI-setup-split-and-SCMI-suspend-resume.patch \
"

# Enable PCIe patches.
SRC_URI:append = " \
    file://pcie/0001-FROMLIST-arm64-dts-qcom-nord-Add-PCIe-firmware-manag.patch \
"

# Enable USB patches.
SRC_URI:append = " \
    file://usb/0001-FROMLIST-usb-dwc3-add-early-PHY-init-hook-for-select.patch \
    file://usb/0002-FROMLIST-usb-dwc3-qcom-add-support-for-Nord-with-ear.patch \
    file://usb/0003-FROMLIST-usb-dwc3-qcom-enable-clocks-before-cycling-.patch \
    file://usb/0004-FROMLIST-usb-dwc3-qcom-Ensure-VBUS_VALID-is-set-afte.patch \
    file://usb/0005-FROMLIST-usb-dwc3-qcom-Ensure-PIPE_UTMI_CLK_SEL-is-p.patch \
    file://usb/0006-FROMLIST-usb-host-xhci-plat-Add-support-for-XHCI_RES.patch \
    file://usb/0007-FROMLIST-usb-dwc3-host-Set-XHCI_RESET_ON_RESUME-for-.patch \
    file://usb/0008-FROMLIST-phy-qcom-qmp-usb-Call-qmp_usb_remove-during.patch \
    file://usb/0009-FROMLIST-phy-qcom-qmp-usb-Add-support-for-SA8255P.patch \
    file://usb/0010-FROMLIST-usb-dwc3-qcom-Add-support-for-sa8255p-and-s.patch \
    file://usb/0011-FROMLIST-phy-qcom-snps-femto-v2-Call-remove-and-add-.patch \
    file://usb/0012-FROMLIST-phy-qcom-phy-qcom-snps-eusb2-Add-support-fo.patch \
    file://usb/0013-FROMLIST-usb-phy-qmp-combo-Add-scmi-related-changes-.patch \
    file://usb/0014-FROMLIST-phy-core-Introduce-PHY-type-and-helper-API.patch \
    file://usb/0015-FROMLIST-phy-snps-eusb2-Set-PHY-type-for-Synopsys-eU.patch \
    file://usb/0016-FROMLIST-usb-dwc3-Program-eUSB2-UTMI-opmode-in-host-.patch \
    file://usb/0017-FROMLIST-usb-Fix-eUSB2-PHY-compliance-issues-CV9-TD-.patch \
    file://usb/0018-FROMLIST-phy-ptn3222-Add-support-to-parse-the-param-.patch \
    file://usb/0019-FROMLIST-phy-qcom-snps-femto-v2-Add-minimal-EUD-dete.patch \
    file://usb/0020-usb-dwc3-qcom-fix-NULL-deref-unify-match-data-struct.patch \
    file://usb/0021-USB-DT-changes-for-gearvm-variant.patch \
"

# Enable SELinux kernel config only when SELinux is enabled in DISTRO_FEATURES.
SRC_URI:append = " ${@bb.utils.contains('DISTRO_FEATURES', 'selinux', 'file://configs/selinux-lsm.cfg', '', d)}"

# gvm-omnix support
SRC_URI:append:gvm-omnix = " \
    file://configs/gvm-omnix.config \
    file://0004-uapi-add-habmmid-header.patch \
    file://0005-uapi-add-hab_ioctl-header.patch \
    file://0006-uapi-add-ion-header.patch \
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
