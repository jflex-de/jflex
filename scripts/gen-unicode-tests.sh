#!/bin/sh
#
# Copyright 2021, Régis Décamps
# SPDX-License-Identifier: BSD-3-Clause
#

set -e

# Regenerates the checked-in Unicode tests of tests/unicode from the Unicode Character
# Database, with the generators in tests/generators. Needs JDK 21+, for google-java-format.

WS=$(git rev-parse --show-toplevel)
cd "${WS}"

scripts/mvn-install-fastbuild.sh jflex-maven-plugin
./mvnw -pl tests/framework,tests/generators,tests/unicode process-classes
# Sync everything that is generated and checked in to check for changes
rsync --archive -vm \
  --include '*.java' --include='*.output' --include='*/' --exclude='*' \
  "${WS}"/tests/unicode/target/generated-unicode-tests/ "${WS}"/tests/unicode/src/test/java/

# Format the generated sources with the google-java-format of the build (needs JDK 21+),
# so that only real changes show up as a diff.
./mvnw -pl tests/unicode com.spotify.fmt:fmt-maven-plugin:format
