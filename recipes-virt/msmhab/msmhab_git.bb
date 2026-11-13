SUMMARY = "HAB dlkm Modules"
DESCRIPTION = "HAB(Hypervisor ABstraction) can be used for the communication between the \
GVM(Guest Virtual Machine) and host. Here, the libuhab is a wrapper of the kernel space driver."
HOMEPAGE = "https://git.codelinaro.org"
LICENSE = "GPL-2.0-only"
LIC_FILES_CHKSUM = "file://${COREBASE}/meta/files/common-licenses/${LICENSE};md5=801f80980d171dd6425610833a22dbe6"

DEPENDS += "gunyah-drivers"

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI = "${PATH_TO_REPO}/vendor/qcom/opensource/mmhab-drv/.git;protocol=${PROTO};destsuffix=vendor/qcom/opensource/mmhab-drv;usehead=1"
SRC_URI += "file://0001-msmhab-kernel7-gcc15-compat.patch"
SRC_URI += "file://0002-hab-avoid-MM_ID_MAX-collision-with-kernel-7.patch"
SRC_URI += "file://0003-hab-export-page-list-accessor-for-cross-module-use.patch"

SRCREV = "${AUTOREV}"

S = "${UNPACKDIR}/vendor/qcom/opensource/mmhab-drv"

TECHPACK_MAKE_ARGS = "KBUILD_EXTRA_SYMBOLS=${STAGING_INCDIR}/Module.symvers"
EXTRA_OEMAKE:append = " GUNYAH_DRIVERS_SYSROOT_INCDIR=${STAGING_INCDIR}"

TECHPACK_MODULE_OUT = "${UNPACKDIR}/vendor/qcom/opensource/mmhab-drv"
TECHPACK_MODULES = "msm_hab.ko"

inherit qti-techpack

do_patch_more() {
    rm -rf ${UNPACKDIR}/vendor/qcom/opensource/mmhab-drv/vhost.h
}

addtask patch_more after do_patch before do_compile

do_install:append() {
    install -m 0755 ${UNPACKDIR}/vendor/qcom/opensource/mmhab-drv/msmhab.conf -D ${D}${libdir}/modules-load.d/msmhab.conf
    install -d ${D}${includedir}/linux
    install -m 0644 ${UNPACKDIR}/vendor/qcom/opensource/mmhab-drv/include/uapi/linux/habmmid.h ${D}${includedir}/linux
    install -m 0644 ${UNPACKDIR}/vendor/qcom/opensource/mmhab-drv/include/uapi/linux/hab_ioctl.h ${D}${includedir}/linux
    # qti-techpack.bbclass's do_install() (which this :append()s) overrides
    # module.bbclass's own do_install, so module.bbclass's automatic
    # Module.symvers staging never runs for this recipe. Stage it ourselves
    # so dependents (e.g. safelinux-cfg-modules, via KBUILD_EXTRA_SYMBOLS)
    # can resolve hab_mem_is_hab_dmabuf()/hab_mem_get_pages(). Namespaced
    # under msmhab/ (not the flat ${includedir}/Module.symvers used above
    # for gunyah-drivers' own symvers) so recipes depending on both this
    # recipe and gunyah-drivers don't hit a sysroot staging collision.
    install -Dm0644 ${S}/Module.symvers ${D}${includedir}/msmhab/Module.symvers
}

EXTRA_OECONF += "--disable-doc --disable-Werror"

RPROVIDES:${PN} += "kernel-module-msm-hab-${KERNEL_VERSION}"

FILES:${PN} += "${libdir}/modules-load.d/*"
FILES:${PN} += "${nonarch_base_libdir}/modules/*"
