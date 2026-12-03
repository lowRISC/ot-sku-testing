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
        "url": "https://github.com/lowRISC/ot-sku-testing/releases/download/PRESIGN_RELEASE_OT-SKU-TEST-RELEASE-47206498196-RUN-1/presign_perso.tar.xz",
        "digest": "sha256:506ea981ccd07dcff464b846913c2be8395a534e1cf61ea669ccbbab9b95bc2a",
    },
    "presign_rom_ext": {
        "url": "https://github.com/lowRISC/ot-sku-testing/releases/download/PRESIGN_RELEASE_OT-SKU-TEST-RELEASE-47206498196-RUN-1/presign_rom_ext.tar.xz",
        "digest": "sha256:e23193ca53cd69ec62c0e4a3834e7603a36544f54639d36af625f0def45483d7",
    },
    "perso_release": {
        "url": "https://github.com/lowRISC/ot-sku-testing/releases/download/FINAL_RELEASE_OT-SKU-TEST-RELEASE-47206498196-RUN-1/perso_release.tar.xz",
        "digest": "sha256:0d4cb025dd7ba131803c8dabc17d548dbbbeaf3ffcc048101843c0d1fe4e65aa",
    },
    "rom_ext_release": {
        "url": "https://github.com/lowRISC/ot-sku-testing/releases/download/FINAL_RELEASE_OT-SKU-TEST-RELEASE-47206498196-RUN-1/rom_ext_release.tar.xz",
        "digest": "sha256:95b597b7d7fd4cb2d8423f6e5d2544d0f4ecc5ac91bc7029d2a06ab72e4b3547",
    },
}

def _extra_impl(_mctx):
    for (name, info) in _ARCHIVES.items():
        http_archive(
            name = name,
            url = info["url"],
            sha256 = info["digest"].replace("sha256:", "", 1) if "digest" in info else "",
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
