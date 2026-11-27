# Copyright lowRISC contributors (OpenTitan project).
# Licensed under the Apache License, Version 2.0, see LICENSE for details.
# SPDX-License-Identifier: Apache-2.0

load("//:cfg.bzl", "STANDARD_SKUS")
load("//open/perso:defs.bzl", "perso_targets")

package(default_visibility = ["//visibility:public"])

[
    standard_perso_targets(sku, cfg)
    for (sku, cfg) in STANDARD_SKUS.items()
]
