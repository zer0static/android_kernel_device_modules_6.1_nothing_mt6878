# SPDX-License-Identifier: GPL-2.0-only

"""
Defines a flat dist directory with only the files that a device needs.
"""

load("//build/bazel_common_rules/dist:dist.bzl", "copy_to_dist_dir")

def define_mgk_dist(name, project, files, common_modules, common_user_modules, gki_modules_load = None):
    base = ":{}_kernel_aarch64.user".format(project)
    device = ":{}.user".format(project)

    srcs = [
        base,
        device,
        ":{}_customer_modules_install.user".format(project),
    ] + ["{}/{}".format(base, m) for m in common_modules] + [
        "{}/{}".format(device, m) for m in common_user_modules if m not in common_modules
    ]
    if gki_modules_load:
        srcs.append(gki_modules_load)

    native.genrule(
        name = "{}_dist_files".format(name),
        srcs = srcs,
        outs = ["{}_dist_files/{}".format(name, f) for f in files],
        cmd = """
            for f in $(SRCS); do
                case "$(OUTS) " in
                    *"/$${{f##*/}} "*) cp $$f $(RULEDIR)/{}_dist_files/ ;;
                esac
            done
        """.format(name),
    )

    copy_to_dist_dir(
        name = "{}_dist".format(name),
        data = [":{}_dist_files".format(name)],
        flat = True,
    )

    native.alias(
        name = "{}_uapi_headers_dist".format(name),
        actual = ":{}_customer_uapi_headers_dist".format(project),
    )
