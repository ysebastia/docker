#!/bin/sh
# Alertes sur la sortie standard, en JSON. Code de retour : 0 avec ou sans alerte,
# autre si un outil est en panne (hadolint : 1 = alertes, ou panne sans sortie).
# shellcheck disable=SC3040  # busybox sh
set -o pipefail
# shellcheck disable=SC2016  # variables of the inner sh
git ls-files | awk 'tolower($0) ~ /dockerfile/' | tr '\n' '\0' \
  | xargs -0 -r sh -c 'out=$(hadolint -f json "$@"); rc=$?; echo "$out"; [ $rc -eq 0 ] || { [ $rc -eq 1 ] && [ -n "$out" ]; }' sh
