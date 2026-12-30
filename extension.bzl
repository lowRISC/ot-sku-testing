# Copyright lowRISC contributors (OpenTitan project).
# Licensed under the Apache License, Version 2.0, see LICENSE for details.
# SPDX-License-Identifier: Apache-2.0

load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_archive")

def _hub_repo_impl(rctx):
    for folder_name, spoke_file in rctx.attr.repo_mapping.items():
        # Get the absolute path to the spoke repository's root
        # using the label of a file in the root of the spoke repository.
        spoke_path = rctx.path(spoke_file).dirname

        # Symlink the entire spoke repo to a top-level folder in the hub
        rctx.symlink(spoke_path, folder_name)

    # Create a root BUILD file so Bazel recognizes these as packages
    rctx.file("BUILD.bazel", "# Hub Root")

hub_repo = repository_rule(
    implementation = _hub_repo_impl,
    attrs = {"repo_mapping": attr.string_keyed_label_dict(
        doc = "Map hub symlink names to spoke repositories.  The spoke repo should be the label of a file in the root of the spoke repo (e.g. BUILD.bazel)",
    )},
)

# Important note: this dictionary is read and modified by the release script (script/release.py).
# Therefore, it needs to remain a constant dictionary which can be parsed by the python ast module.
_ARCHIVES = {
    "presign_perso": {
        "url": "https://github.com/lowRISC/ot-sku-testing/releases/download/PRESIGN_RELEASE_OT-SKU-TEST-RELEASE-52758002224-RUN-1/presign_perso.tar.xz",
        "digest": "sha256:e3a3ea07b8b6ec0cbcafd5a00462edff7177978202e4561cf83ba1c8e0d99146",
    },
    "presign_rom_ext": {
        "url": "https://github.com/lowRISC/ot-sku-testing/releases/download/PRESIGN_RELEASE_OT-SKU-TEST-RELEASE-52758002224-RUN-1/presign_rom_ext.tar.xz",
        "digest": "sha256:ae7c51157495eb9602fcac9caada2e9e87580412173930855fe56e792665f9ad",
    },
    "perso_release": {
        "url": "https://github.com/lowRISC/ot-sku-testing/releases/download/FINAL_RELEASE_OT-SKU-TEST-RELEASE-52758002224-RUN-1/perso_release.tar.xz",
        "digest": "sha256:6a7f1770cf0f9e77fc46cc73b31d102d2492c7c0fd5d772bb35350904aed2323",
    },
    "rom_ext_release": {
        "url": "https://github.com/lowRISC/ot-sku-testing/releases/download/FINAL_RELEASE_OT-SKU-TEST-RELEASE-52758002224-RUN-1/rom_ext_release.tar.xz",
        "digest": "sha256:d700a8057ea5e1c4bebaa54c29512ba021371bda2e217444b2397bf308612893",
    },
}

def _extra_impl(_mctx):
    for (name, info) in _ARCHIVES.items():
        # Copy the dict (excluding digest) otherise we'll modify _ARCHIVES
        info_args = {k: v for k, v in info.items() if k != "digest"}

        if "digest" in info:
            # We have a digest, check it's formatting
            first_part, sep, second_part = info["digest"].partition(":")

            if sep and first_part != "sha256":
                # Hash prefix is specified but not valid
                fail("Bad hash type in ARCHIVES list: '{}' is not supported".format(first_part))
            else:
                # Grab the digest value
                # Also support sha256 digests with value and no hash-type prefix
                info_args["sha256"] = second_part if sep else first_part

        http_archive(
            name = name,
            **info_args
        )
    hub_repo(
        name = "provisioning_exts_extra",
        repo_mapping = {
            name: "@{}//:BUILD.bazel".format(name)
            for name in _ARCHIVES
        },
    )

extra = module_extension(
    implementation = _extra_impl,
)
