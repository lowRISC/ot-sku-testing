# Copyright lowRISC contributors (OpenTitan project).
# Licensed under the Apache License, Version 2.0, see LICENSE for details.
# SPDX-License-Identifier: Apache-2.0

load("@lowrisc_opentitan//rules:signing.bzl", "offline_presigning_artifacts", "offline_signature_attach")
load("@lowrisc_opentitan//rules:signing.bzl", "signature_test")
load("@rules_pkg//pkg:tar.bzl", "pkg_tar")

def standard_perso_targets(sku, cfg):
    """
    TODO document targets created
    """
    ecdsa_key = cfg["sku"]["ecdsa_key"]
    spx_key = cfg["sku"]["spx_key"]

    offline_presigning_artifacts(
        name = "provisioning_{}".format(sku),
        testonly = True,
        srcs = [
            "@lowrisc_opentitan//sw/device/silicon_creator/manuf/base:ft_personalize_{}".format(sku),
            "@lowrisc_opentitan//sw/device/silicon_creator/manuf/base:ft_flash_scramble_{}".format(sku),
        ],
        ecdsa_key = ecdsa_key,
        manifest = "@lowrisc_opentitan//sw/device/silicon_creator/manuf/base:manifest_perso",
        spx_key = spx_key,
        tags = ["manual"],
    )

    filegroup(
        name = "binaries_{}".format(sku),
        testonly = True,
        srcs = ["provisioning_{}".format(sku)],
        output_group = "binary",
        tags = ["manual"],
    )

    pkg_tar(
        name = "presign_perso_{}".format(sku),
        testonly = True,
        srcs = [
            "@provisioning_exts//shared/repo:presign_repo",
            ":provisioning_{}".format(sku),
            ":binaries_{}".format(sku),
        ],
        extension = "tar.xz",
        mode = "0644",
        tags = ["manual"],
    )

    offline_signature_attach(
        name = "signed_{}".format(sku),
        testonly = True,
        srcs = [
            "@provisioning_exts_extra//presign_perso_{}:presigned".format(sku, sku),
        ],
        ecdsa_signatures = [
            "{}:ecdsa_signatures".format(cfg["sku"]["signature_prefix"]),
        ],
        spx_signatures = [
            "{}:spx_signatures".format(cfg["sku"]["signature_prefix"]),
        ],
        tags = ["manual"],
    )

    signature_test(
        name = "signature_test_{}".format(sku),
        srcs = [
            ":signed",
        ],
        ecdsa_key = ecdsa_key,
        spx_key = spx_key
        tags = ["manual"],
    )

    pkg_tar(
        name = "perso_release_{}".format(sku),
        testonly = True,
        srcs = [
            ":signed_{}".format(sku),
            "@provisioning_exts//shared/repo:file_repo",
        ],
        extension = "tar.xz",
        mode = "0644",
        tags = ["manual"],
    )