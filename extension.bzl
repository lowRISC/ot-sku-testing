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
        "url": "https://github.com/lowRISC/ot-sku-testing/releases/download/PRESIGN_RELEASE_OT-SKU-TEST-RELEASE-48849301797-RUN-1/presign_perso.tar.xz",
        "digest": "sha256:2c9118e6cf0153f38ef0b6cb877c492db33d5315779bdb624aa57d040f73f3ad",
    },
    "presign_rom_ext": {
        "url": "https://github.com/lowRISC/ot-sku-testing/releases/download/PRESIGN_RELEASE_OT-SKU-TEST-RELEASE-48849301797-RUN-1/presign_rom_ext.tar.xz",
        "digest": "sha256:de182090591310882e16b8b7b117c528e1287926d90333f65752d908bedbe69b",
    },
    "perso_release": {
        "url": "https://github.com/lowRISC/ot-sku-testing/releases/download/FINAL_RELEASE_OT-SKU-TEST-RELEASE-48849301797-RUN-1/perso_release.tar.xz",
        "digest": "sha256:bae4f6c3f008ee683935112aaa91b2496c4a984ec5185a08e51b43cb4cfff71c",
    },
    "rom_ext_release": {
        "url": "https://github.com/lowRISC/ot-sku-testing/releases/download/FINAL_RELEASE_OT-SKU-TEST-RELEASE-48849301797-RUN-1/rom_ext_release.tar.xz",
        "digest": "sha256:d50eb915b355825603474da17873082488fd1c4b398e3cce020ba1b233f7fcca",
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
