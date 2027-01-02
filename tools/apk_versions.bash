#!/bin/bash
# Versions apk épinglées (paquet=version) des Dockerfile, comparées aux dépôts alpine de
# l'image de base. Code 1 si une version a disparu : la construction échouerait.
# Usage : tools/apk_versions.bash [Dockerfile...]
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

if [ $# -eq 0 ]; then
  mapfile -t fichiers < <(git ls-files 'src/*Dockerfile')
  set -- "${fichiers[@]}"
fi

rc=0
for fichier in "$@"; do
  # Une seule égalité : les « paquet==version » sont ceux de pipx.
  mapfile -t paquets < <(grep -oE '(^|[[:space:]])[a-zA-Z0-9_.+-]+=[0-9][^[:space:]]*' "${fichier}" | tr -d '[:blank:]')
  [ "${#paquets[@]}" -gt 0 ] || continue
  image=$(awk '$1 == "FROM" { print $2; exit }' "${fichier}")
  echo "${fichier} (${image})"
  # shellcheck disable=SC2016  # variables du conteneur
  podman run --rm --user 0:0 --entrypoint /bin/sh "${image}" -c '
    apk update -q || { echo "  dépôts alpine injoignables"; exit 2; }
    rc=0
    for p in "$@"; do
      nom=${p%%=*}
      versions=$(apk policy "$nom" | sed -n "s/^  \([^ ].*\):$/\1/p")
      if ! echo "$versions" | grep -qxF "${p#*=}"; then
        echo "  $p disparu, disponible : $(echo ${versions:-aucune version})"
        rc=1
      fi
    done
    exit $rc' sh "${paquets[@]}" || rc=1
done
[ "${rc}" -eq 0 ] && echo "Toutes les versions épinglées sont disponibles."
exit "${rc}"
