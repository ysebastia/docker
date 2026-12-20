# TODO github.docker

Tâches des images de conteneurs d'outillage. Ce qui est fait est supprimé.
Format : `{S|M|L · P1-3 · contexte}` en fin de première ligne (skill `taches`).

## CI

- [ ] Ajouter une cible `make` de contrôle des versions apk épinglées : comparer les `paquet=version` des Dockerfile à base `alpine` à `apk policy` dans l'image de base, pour corriger avant que Jenkins casse (builds 10 et 11 de décembre 2026 : python3, python3-dev, openssl retirés du dépôt alpine 3.24) {S · P2 · pc}
