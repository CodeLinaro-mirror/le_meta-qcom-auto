SUMMARY = "Real-Time Linux Analysis tools"
DESCRIPTION = "The rtla is a meta-tool that includes a set of commands that aims \
to analyze the real-time properties of Linux. But instead of testing Linux as a \
black box, rtla leverages kernel tracing capabilities to provide precise \
information about the properties and root causes of unexpected results."
HOMEPAGE = "https://www.kernel.org/doc/html/v6.1/tools/rtla/index.html"

LICENSE = "GPL-2.0-only"

DEPENDS += "\
    libtracefs \
    libtraceevent \
"

B = "${WORKDIR}/${BPN}-${PV}"

inherit kernelsrc kernel-arch pkgconfig

PROVIDES = "virtual/rtla"

do_configure[depends] += "virtual/kernel:do_shared_workdir"

do_populate_lic[depends] += "virtual/kernel:do_shared_workdir"

EXTRA_OEMAKE = "V=1 -C ${S}/tools/tracing/rtla O=${B} CROSS_COMPILE=${TARGET_PREFIX} \
    CC="${CC} ${DEBUG_PREFIX_MAP} -D_GNU_SOURCE" LD="${LD}" AR=${AR} ARCH=${ARCH} \
    EXTRA_CFLAGS="${CFLAGS}" BUILD_BPF_SKEL=0"

do_compile() {
    # Kernels older than 6.9 do not honor O= and build in the shared source tree.
    rm -f ${S}/tools/tracing/rtla/rtla
    rm -f ${S}/tools/tracing/rtla/src/*.o

    export EXTRA_LDFLAGS="${LDFLAGS}"
    oe_runmake
}

do_install() {
    install -d ${D}${bindir}

    rtla_bin="${B}/rtla"
    [ -f "${rtla_bin}" ] || rtla_bin="${S}/tools/tracing/rtla/rtla"
    install -m 0755 "${rtla_bin}" ${D}${bindir}/rtla

    ln -s rtla ${D}${bindir}/osnoise
    ln -s rtla ${D}${bindir}/hwnoise
    ln -s rtla ${D}${bindir}/timerlat
}

PACKAGE_ARCH = "${MACHINE_ARCH}"
