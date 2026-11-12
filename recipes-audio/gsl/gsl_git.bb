SUMMARY = "Graph Service Layer"
DESCRIPTION = "This is the library used to setup and configure the graph in SPF framework."
HOMEPAGE = "https://git.codelinaro.org/"
LICENSE = "BSD-3-Clause-Clear"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/${LICENSE};md5=7a434440b651f4a472ca93716d01033a"
DEPENDS += "acdb ar-util glib-2.0 gpr spf ar-osal"

SRC_URI = "${PATH_TO_REPO}/vendor/qcom/opensource/args/.git;protocol=${PROTO};destsuffix=vendor/qcom/opensource/args;usehead=1"
SRCREV = "${AUTOREV}"

S = "${UNPACKDIR}/vendor/qcom/opensource/args/gsl"

inherit pkgconfig cmake

EXTRA_OECONF += "--with-glib"

EXTRA_OECMAKE:append:gen5 = " -DPLATFORM_LY=ON"

RDEPENDS:${PN} += "ssr-rm fastrpc-rm ar-osal"

SOLIBS = ".so"
FILES_SOLIBSDEV = ""

# GCC 15.3: discarded qualifiers and incompatible pointer types
CFLAGS:append = " -Wno-int-conversion -Wno-incompatible-pointer-types -Wno-implicit-function-declaration -Wno-discarded-qualifiers -D_GNU_SOURCE"
