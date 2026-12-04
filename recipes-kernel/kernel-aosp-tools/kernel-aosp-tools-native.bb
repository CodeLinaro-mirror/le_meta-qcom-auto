SUMMARY = "AOSP Build Tools"
DESCRIPTION = "Kernel AOSP build Tools for create boot image"
HOMEPAGE = "https://git.codelinaro.org"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/${LICENSE};md5=89aea4e17d99a7cacdbeed46a0096b10"

BASE_GIT_PATH = "${@'${PATH_TO_REPO}/kernel/kernel-%s/kernel_platform' % d.getVar('PREFERRED_VERSION_linux-msm') if d.getVar('PREFERRED_VERSION_linux-msm') else '${PATH_TO_REPO}/kernel_platform'}"
BASE_PATH = "${@'kernel/kernel-%s/kernel_platform' % d.getVar('PREFERRED_VERSION_linux-msm') if d.getVar('PREFERRED_VERSION_linux-msm') else 'kernel_platform'}"

SRC_URI = "${BASE_GIT_PATH}/build/kernel/.git;protocol=${PROTO};destsuffix=${BASE_PATH}/build/kernel;name=kernel \
           ${BASE_GIT_PATH}/prebuilts/kernel-build-tools/.git;protocol=${PROTO};destsuffix=${BASE_PATH}/prebuilts/kernel-build-tools;name=kernel-build-tools \
           "

SRCREV_kernel = "${AUTOREV}"
SRCREV_kernel-build-tools = "${AUTOREV}"
SRCREV_FORMAT = "kernel_kernel-build-tools"

SRC_URI:gen5 = "${PATH_TO_REPO}/kernel/kernel_platform/prebuilts/kernel-build-tools/.git;protocol=${PROTO};destsuffix=kernel/kernel_platform/prebuilts/kernel-build-tools"
SRC_URI:gvm-omnix = "${PATH_TO_REPO}/kernel_platform/prebuilts/kernel-build-tools/.git;protocol=${PROTO};destsuffix=kernel_platform/prebuilts/kernel-build-tools"

SRCREV = "${AUTOREV}"

S = "${UNPACKDIR}"

# These prebuilts are self-contained PyInstaller executables with a Python
# interpreter and its stdlib zip-appended after the ELF sections (e.g.
# mkuserimg_mke2fs). Running the system strip on them corrupts that trailing
# archive, so at runtime they fail with "Fatal Python error: Failed to
# import encodings module".
INHIBIT_SYSROOT_STRIP = "1"

# uninative_changeinterp (added to SSTATEPOSTUNPACKFUNCS by uninative.bbclass
# for every native/cross recipe) rewrites the ELF interpreter of every
# dynamic executable under the sysroot via patchelf-uninative. That rewrite
# shifts program headers and corrupts the same PyInstaller-appended archive,
# breaking these prebuilts the same way strip does. They already run fine
# against the host's own ld.so, so skip the relink for this recipe.
SSTATEPOSTUNPACKFUNCS:remove = "uninative_changeinterp"

inherit deploy native

do_configure[noexec] = "1"
do_compile[noexec] = "1"

do_install () {
    cd ${S}/${BASE_PATH}/build/kernel/android
    install -d ${D}/${bindir}/build/android/

    for SC_FILE in `ls *.py *.sh`; do
        install -D ${S}/${BASE_PATH}/build/kernel/android/${SC_FILE} ${D}/${bindir}/build/android/
    done

    install -d ${D}/${bindir}/build/prebuilts
    cp -rf ${S}/${BASE_PATH}/prebuilts/kernel-build-tools ${D}/${bindir}/build/prebuilts
}

do_install:gen5() {
    :
}

do_install:gvm-omnix() {
    install -d ${D}/${bindir}/build/prebuilts
    cp -rf ${S}/kernel_platform/prebuilts/kernel-build-tools ${D}/${bindir}/build/prebuilts
}

do_deploy() {
    :
}

do_deploy:append:gen5() {
    install -d ${DEPLOYDIR}/kernel-tools
    install -m 0755 ${S}/kernel/kernel_platform/prebuilts/kernel-build-tools/linux-x86/bin/mke2fs ${DEPLOYDIR}/kernel-tools
    install -m 0755 ${S}/kernel/kernel_platform/prebuilts/kernel-build-tools/linux-x86/bin/e2fsdroid ${DEPLOYDIR}/kernel-tools
}

do_deploy:append:gvm-omnix() {
    install -d ${DEPLOYDIR}/kernel-tools
    install -m 0755 ${S}/kernel_platform/prebuilts/kernel-build-tools/linux-x86/bin/mke2fs ${DEPLOYDIR}/kernel-tools
    install -m 0755 ${S}/kernel_platform/prebuilts/kernel-build-tools/linux-x86/bin/e2fsdroid ${DEPLOYDIR}/kernel-tools
}

addtask do_deploy after do_install

MACHINEOVERRIDES:class-native = "${MACHINE}:${SOC_FAMILY}"
