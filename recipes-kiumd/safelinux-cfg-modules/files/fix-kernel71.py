#!/usr/bin/env python3A
# Copyright (c) Qualcomm Technologies, Inc. and/or its subsidiaries.
# SPDX-License-Identifier: GPL-2.0-only

"""Fix safelinux-cfg-modules drivers for kernel 7.1 API changes (AU.0.3.0)."""
import re, sys, os, glob

src = sys.argv[1]  # S directory

def patch(path, fn):
    if not os.path.exists(path):
        return
    txt = open(path).read()
    new = fn(txt)
    if new != txt:
        open(path, 'w').write(new)
        print(f"Fixed: {os.path.basename(path)}")

# 1. Fix __assign_str 2-arg -> 1-arg and MODULE_IMPORT_NS quoting
for f in glob.glob(f'{src}/**/*.h', recursive=True) + glob.glob(f'{src}/**/*.c', recursive=True):
    txt = open(f).read()
    new = re.sub(r'__assign_str\(([^,)]*),\s*[^)]*\)', r'__assign_str(\1)', txt)
    new = new.replace('MODULE_IMPORT_NS(DMA_BUF)', 'MODULE_IMPORT_NS("DMA_BUF")')
    if new != txt:
        open(f, 'w').write(new)

# 2. apps_pinctrl.c: of_gpio.h removed
patch(f'{src}/drivers/apps_pinctrl.c',
    lambda t: t.replace('#include <linux/of_gpio.h>', '#include <linux/gpio/consumer.h>'))

# 3. kiumd_common.c: API rename + stub via #define (after kernel headers)
def fix_kiumd_common(txt):
    txt = txt.replace('qcom_scm_kgsl_set_smmu_aperture', 'qcom_scm_set_gpu_smmu_aperture')
    # Add stub after includes are done (after last #include line)
    # Skip if stub is already present (e.g. already added by a patch)
    if '__kiumd_set_vmid_stub' in txt:
        return txt
    stub = '\nstatic inline void __kiumd_set_vmid_stub(void *a, int b) {}\n#define qcom_scm_set_vmid_by_word(a,b) __kiumd_set_vmid_stub(a,b)\n'
    # Insert after last #include
    m = list(re.finditer(r'^#include\s+[<"][^>"]+[>"]', txt, re.MULTILINE))
    if m:
        pos = m[-1].end()
        txt = txt[:pos] + stub + txt[pos:]
    return txt

patch(f'{src}/drivers/kiumd_common.c', fix_kiumd_common)

# 4. scm_user_intf.c: comment out removed API calls
def fix_scm(txt):
    # Rename multi_kgsl_init_regs -> gpu_init_regs (1 arg)
    txt = re.sub(r'qcom_scm_multi_kgsl_init_regs\(([^,)]*),\s*[^)]*\)',
                 r'qcom_scm_gpu_init_regs(\1)', txt)
    # kgsl_set_smmu_gos_aperture(a,b) -> set_gpu_smmu_aperture(a) drop 2nd arg
    txt = re.sub(r'qcom_scm_kgsl_set_smmu_gos_aperture\(([^,)]*),\s*[^)]*\)',
                 r'qcom_scm_set_gpu_smmu_aperture(\1)', txt)
    # Comment out removed function calls that span multiple lines
    # qcom_scm_get_secure_state
    txt = re.sub(
        r'(scm_data\.ret\s*=\s*qcom_scm_get_secure_state[^;]*;)',
        r'scm_data.ret = -ENOSYS; /* kernel 7.1: removed */',
        txt, flags=re.DOTALL)
    # qcom_scm_she_op: kept — exported by linux-qcom-next 0002 patch
    return txt

patch(f'{src}/drivers/scm_user_intf.c', fix_scm)

# 5. scm_user_intf.h: avoid CAMNOC redefinition
# The issue: kernel qcom_scm.h defines QCOM_SCM_CAMERA_UPDATE_CAMNOC_QOS 0xA
# Our header also defines it 0x0A — same value, different form. Just undef ours.
def fix_scm_h(txt):
    replacement = (
        '/* kernel 7.1: defined in qcom_scm.h — use undef to avoid conflict */\n'
        '#undef QCOM_SCM_CAMERA_UPDATE_CAMNOC_QOS\n'
        '#define QCOM_SCM_CAMERA_UPDATE_CAMNOC_QOS       0x0A\n'
        '#define AVOID_CAMNOC_REDEF 1')
    if replacement in txt:
        return txt
    return txt.replace(
        '#define QCOM_SCM_CAMERA_UPDATE_CAMNOC_QOS       0x0A',
        replacement)

patch(f'{src}/include/uapi/misc/scm_user_intf.h', fix_scm_h)

# 7. qcom_io_mem.c: gpu_parent_remove int->void
def fix_io_mem(txt):
    txt = re.sub(r'static int (gpu_parent_remove\(struct platform_device \*pdev\))',
                 r'static void \1', txt)
    txt = re.sub(r'(static void gpu_parent_remove[^{]+\{[^}]*)\n\treturn 0;\n(\})',
                 r'\1\n\2', txt, flags=re.DOTALL)
    return txt

patch(f'{src}/drivers/qcom_io_mem.c', fix_io_mem)

# 8. scm_user_intf.c: the kernel's drivers/firmware/qcom/qcom_scm.h defines
# QCOM_SCM_CAMERA_UPDATE_CAMNOC_QOS unconditionally as 0xA, which collides
# with uapi/misc/scm_user_intf.h's own 0x0A (same value, different hex
# spelling) already in effect by the time <qcom_scm.h> is included here —
# -Werror=redefined turns that into a hard build failure. Undef it right
# before the include so qcom_scm.h's definition applies without conflict;
# an ifndef guard *after* the include (the previous approach) is too late,
# since the conflicting redefinition happens while parsing <qcom_scm.h>
# itself. Each insertion is idempotent so repeat do_compile runs against
# the persistent S directory don't keep stacking copies.
def fix_scm_camnoc(txt):
    before = '#undef QCOM_SCM_CAMERA_UPDATE_CAMNOC_QOS\n#include <qcom_scm.h>\n'
    if '#include <qcom_scm.h>\n' in txt and before not in txt:
        txt = txt.replace('#include <qcom_scm.h>\n', before)

    after = '#ifndef QCOM_SCM_CAMERA_UPDATE_CAMNOC_QOS\n#define QCOM_SCM_CAMERA_UPDATE_CAMNOC_QOS\t0xA\n#endif\n'
    if before in txt and after not in txt:
        txt = txt.replace(before, before + after)

    return txt

patch(f'{src}/drivers/scm_user_intf.c', fix_scm_camnoc)
