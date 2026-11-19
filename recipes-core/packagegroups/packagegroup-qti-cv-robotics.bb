SUMMARY = "QTI package group for robotics"
HOMEPAGE = "https://git.codelinaro.org"
LICENSE = "BSD-3-Clause-Clear"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/${LICENSE};md5=7a434440b651f4a472ca93716d01033a"

PACKAGE_ARCH = "${MACHINE_ARCH}"

inherit packagegroup

PACKAGES = "\
    packagegroup-qti-cv-robotics \
    "

ALLOW_EMPTY:${PN} = "1"

RDEPENDS:${PN} += "libeigen-dev"