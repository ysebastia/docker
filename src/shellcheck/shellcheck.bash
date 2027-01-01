#!/bin/sh
# Alertes sur la sortie standard, au format checkstyle. Code de retour : 0 avec ou
# sans alerte, autre si un outil est en panne (shellcheck : 1 = alertes).
# shellcheck disable=SC3040  # busybox sh
set -o pipefail
git ls-files | file -i -F "::" -f - | awk -v FILETYPE="text/x-shellscript;"  -F"::" '$2 ~ FILETYPE { print $1 }' \
  | tr '\n' '\0' | xargs -0 -r sh -c 'shellcheck -f checkstyle "$@"; [ $? -le 1 ]' sh
