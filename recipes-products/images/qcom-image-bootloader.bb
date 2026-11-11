SUMMARY = "QCOM Bootloader Image for GVM"
DESCRIPTION = "Build GVM bootloader Image"
LICENSE = "BSD-3-Clause-Clear"

DEPENDS += "openssl-native python3-native edk2 guest-bootloader \
    dtc-native kernel-aosp-tools-native mkbootimg-native mkdtimg-native sectools-native"

IMAGE_CLASSES:remove = "qimage"
IMAGE_FEATURES:remove = "ssh-server-openssh"

DTB_FILE_LIST = "${DEPLOY_DIR_IMAGE}/dtbs/sa8797p-v2-gunyah-vm-qclv-qam.dtb"

# Same DTB offset as qclinux-gvm-gen5 (qimage-boot.bbclass), which uses the
# same sa8797p/qclv DTB; qcom-image-bootloader.bb doesn't inherit that class
# so the value isn't otherwise defined here.
DTB_OFFSET = "0x9700000"

KERNEL_BUILD_TOOLS = "${STAGING_BINDIR_NATIVE}/build/prebuilts/kernel-build-tools/"

do_make_bootloader () {
    PILTOOLS_PATH="${STAGING_BINDIR_NATIVE}/scripts/pil_tools"
    DTB_CHECK=$(find ${DEPLOY_DIR_IMAGE}/build-artifacts/dtb -name "*.dtb" | sort)
    if [ -z "${DTB_CHECK}" ]; then
        echo "No *.dtb files found in $DEPLOY_DIR_IMAGE/dtbs"
        exit 1
    else
        # Use vb-dtb.img to avoid overwriting dtbs/dtb.img used by do_makeboot.
        # dtbs/dtb.img is the full cat *.dtb result for boot.img;
        # vb-dtb.img is the mkdtimg format for PIL signing (bootloader.img).
        # DTB_FILE_LIST defines per-machine DTBs with full paths.
        ${KERNEL_BUILD_TOOLS}/linux-x86/bin/mkdtimg create \
            ${DEPLOY_DIR_IMAGE}/dtbs/vb-dtb.img \
            ${DTB_FILE_LIST}
    fi

    install -d ${DEPLOY_DIR_IMAGE}/signing
    install -d ${DEPLOY_DIR_IMAGE}/signing/bootloader

    cp ${DEPLOY_DIR_IMAGE}/LinuxLoader.efi ${DEPLOY_DIR_IMAGE}/signing
    cp ${DEPLOY_DIR_IMAGE}/FVMAIN_COMPACT.Fv ${DEPLOY_DIR_IMAGE}/signing
    cp ${DEPLOY_DIR_IMAGE}/dtbs/vb-dtb.img ${DEPLOY_DIR_IMAGE}/signing/vb-dtb.img

    cd ${DEPLOY_DIR_IMAGE}/signing

    set +e
    python3 ${PILTOOLS_PATH}/image_header.py autoghgvmlv-bootloader.elf FVMAIN_COMPACT.Fv,0x0 vb-dtb.img,${DTB_OFFSET} LinuxLoader.efi,0x9800000 --32
    set -e

    sectools secure-image autoghgvmlv-bootloader.elf --image-id GVM2 --security-profile ${STAGING_BINDIR_NATIVE}/${SECTOOLS_SECURITY_PROFILE} --sign --signing-mode TEST --outfile autoghgvmlv_signed-bootloader.elf
    sectools secure-image autoghgvmlv-bootloader.elf --inspect

    python3 ${PILTOOLS_PATH}/pil-splitter.py autoghgvmlv_signed-bootloader.elf bootloader/autoghgvmlv
    ${KERNEL_BUILD_TOOLS}/linux-x86/bin/mkuserimg_mke2fs ${DEPLOY_DIR_IMAGE}/signing/bootloader ${DEPLOY_DIR_IMAGE}/${PRODUCT}-bootloader.img ext4 / 6000000
}

do_make_bootloader[dirs] = "${DEPLOY_DIR_IMAGE}"
# LinuxLoader.efi and FVMAIN_COMPACT.Fv come from edk2's do_deploy; DEPENDS
# alone only orders build-time staging, not deploy-time artifacts.
do_make_bootloader[depends] += "edk2:do_deploy"
do_make_bootloader[depends] += "qcom-image-boot:do_make_dtb"
# Make sure native tools and vmlinux ready to create boot.img
do_make_bootloader[sstate-inputdirs] = "${DEPLOY_DIR_IMAGE}"
do_make_bootloader[sstate-outputdirs] = "${DEPLOY_DIR_IMAGE}"
do_make_bootloader[stamp-extra-info] = "${MACHINE_ARCH}"

python do_make_bootloader_setscene () {
    sstate_setscene(d)
}

addtask do_make_bootloader_setscene

addtask do_make_bootloader before do_build

do_rootfs[noexec] = "1"
do_image[noexec] = "1"
do_image_complete[noexec] = "1"
do_create_rootfs_spdx[noexec] = "1"
do_create_image_sbom_spdx[noexec] = "1"
do_create_image_spdx[noexec] = "1"
