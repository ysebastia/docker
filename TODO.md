# TODO github.docker

Tâches des images de conteneurs d'outillage. Ce qui est fait est supprimé.
Format : `{S|M|L · P1-3 · contexte}` en fin de première ligne (skill `taches`).

## Versions des outils (relevé du 24/12/2026)

- [ ] Reconstruire les images d'outillage sur alpine 3.25.1 et les dernières versions : ansible-lint 26.6.0 → 26.11.1, checkov 3.2.495 → 3.4.16, pylint 4.0.4 → 4.2.1, cloc 2.08 → 2.12 {M · P2 · pc}
      `src/python/Dockerfile` et `src/cloc/Dockerfile`
      (`cloc=2.12-r0` dans alpine 3.25). yamllint 1.38.0, ansible-lint-junit et yamllint-junit
      sont à jour. shellcheck 0.12.0 est sorti, mais alpine 3.25 n'a que 0.11.0-r2 : garder la
      0.11.0 et rafraîchir seulement l'épinglage apk. Passer à alpine 3.25 change aussi les
      autres paquets épinglés : voir la cible de contrôle apk ci-dessous.
  - [ ] Reporter les nouveaux tags dans les Jenkinsfile qui utilisent ces images :
        `github.docker`, `lan.ansible`, `github.ansible_collections`, `lan.intranet`, `www.asso-gve.fr`.
        ansible-lint 26.11 peut signaler de nouvelles règles : lancer un build par dépôt.
  - [ ] Passer ansible-core 2.21.2 → 2.22.1 : image `ysebastia/ansible`, puis `src/molecule` (`FROM ysebastia/ansible:2.21.2`) et les images molecule par OS {M · P3 · pc}
        Lot séparé de la reconstruction du 24/12/2026, où ansible-core est resté en 2.21.2.
        ansible-lint tourne déjà sur 2.22.1 : pipx installe la dernière version d'ansible-core
        dans son environnement, quel que soit l'épinglage du `pipx install ansible-core`.

## CI

- [ ] Ajouter une cible `make` de contrôle des versions apk épinglées : comparer les `paquet=version` des Dockerfile à base `alpine` à `apk policy` dans l'image de base, pour corriger avant que Jenkins casse (builds 10 et 11 de décembre 2026 : python3, python3-dev, openssl retirés du dépôt alpine 3.24) {S · P2 · pc}
