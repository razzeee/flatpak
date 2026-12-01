#!/bin/bash
#
# Copyright (C) 2021 Matthew Leeds <mwleeds@protonmail.com>
#
# SPDX-License-Identifier: LGPL-2.0-or-later

set -euo pipefail

# shellcheck source=tests/libtest.sh
. "$(dirname "$0")/libtest.sh"

setup_repo
${FLATPAK} ${U} install -y test-repo org.test.Hello >&2

rm ${FL_DIR}/repo/objects/32/528a71363ad13e31c767c1a9fec19e0d26713dab1b577ede2c43d1cd977220.file

${FLATPAK} ${U} repair --dry-run >&2
assert_not_has_file ${FL_DIR}/repo/objects/32/528a71363ad13e31c767c1a9fec19e0d26713dab1b577ede2c43d1cd977220.file

${FLATPAK} ${U} repair >&2
assert_has_file ${FL_DIR}/repo/objects/32/528a71363ad13e31c767c1a9fec19e0d26713dab1b577ede2c43d1cd977220.file

${FLATPAK} ${U} list -d > list-log
assert_file_has_content list-log "org\.test\.Hello/"

ok "repair command handles missing files"

# Test that flatpak repair --reinstall-all does not change pin state
# https://github.com/flatpak/flatpak/issues/6565
# Reuse the repo and installation from the previous test.

${FLATPAK} ${U} pin --remove "runtime/org.test.Platform/$ARCH/master" &>/dev/null || true

${FLATPAK} ${U} pin > pins-before
${FLATPAK} ${U} repair --reinstall-all >&2
${FLATPAK} ${U} pin > pins-after

diff -q pins-before pins-after >/dev/null || \
    assert_not_reached "repair --reinstall-all changed pin state"
rm pins-before pins-after

${FLATPAK} ${U} uninstall -y org.test.Platform org.test.Hello >&2
${FLATPAK} ${U} remote-delete test-repo >&2

ok "repair --reinstall-all preserves pin state"

done_testing
