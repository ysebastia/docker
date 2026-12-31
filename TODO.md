# TODO github.docker

Tâches des images de conteneurs d'outillage. Ce qui est fait est supprimé.
Format : `{S|M|L · P1-3 · contexte}` en fin de première ligne (skill `taches`).

## Versions des outils (relevé du 24/12/2026)

- [ ] Reporter les nouveaux tags (ansible-lint 26.11.1, checkov 3.4.16, pylint 4.2.1, cloc 2.12) dans les Jenkinsfile {M · P2 · pc}
      Encore sur les anciens : `lan.ansible`, `github.ansible_collections`, `gandi.ansible`,
      `lan.domoticz`, `lan.inventaires`, `lan.plans`, `lan.intranet` (cloc). ansible-lint 26.11
      peut signaler de nouvelles règles : lancer un build par dépôt.
- [ ] Passer ansible-core 2.21.2 → 2.22.1 : image `ysebastia/ansible`, puis `src/molecule` (`FROM ysebastia/ansible:2.21.2`) et les images molecule par OS {M · P3 · pc}
      ansible-lint tourne déjà sur 2.22.1 : pipx installe la dernière version d'ansible-core
      dans son environnement, quel que soit l'épinglage du `pipx install ansible-core`.
- [ ] shellcheck 0.12.0 : attendre le paquet alpine (0.11.0 dans alpine 3.25) {S · P3 · pc}

## CI

- [ ] Ajouter une cible `make` de contrôle des versions apk épinglées : comparer les `paquet=version` des Dockerfile à base `alpine` à `apk policy` dans l'image de base, pour corriger avant que Jenkins casse (builds 10 et 11 de décembre 2026 : python3, python3-dev, openssl retirés du dépôt alpine 3.24) {S · P2 · pc}
