# TODO github.docker

Tâches des images de conteneurs d'outillage. Ce qui est fait est supprimé.
Format : `{S|M|L · P1-3 · contexte}` en fin de première ligne (skill `taches`).

## Versions des outils (relevé du 24/12/2026)

- [ ] Passer ansible-core 2.21.2 → 2.22.1 : image `ysebastia/ansible`, puis `src/molecule` (`FROM ysebastia/ansible:2.21.2`) et les images molecule par OS {M · P3 · pc}
      ansible-lint tourne déjà sur 2.22.1 : pipx installe la dernière version d'ansible-core
      dans son environnement, quel que soit l'épinglage du `pipx install ansible-core`.
- [ ] shellcheck 0.12.0 : attendre le paquet alpine (0.11.0 dans alpine 3.25) {S · P3 · pc}

## CI

- [ ] Ajouter une étape `pytest` aux pipelines, avec son image {S · P2 · pc}
      Aucun test Python dans les dépôts ; tâches dans gandi.ansible, lan.domoticz et
      lan.inventaires. Dans la même image ou à côté : `luacheck` pour lan.domoticz.
- [ ] Chercher les secrets commités avec `gitleaks`, historique compris {S · P2 · pc}
      Un jeton (expiré) a déjà été commité dans lan.ansible. Vaults chiffrés à exclure.
- [ ] Retirer `--ignore-certs` de l'installation des collections Ansible {S · P2 · pc}
      `tools/install_collections.sh` de lan.ansible et gandi.ansible : le code téléchargé
      n'est pas authentifié. Chercher d'abord la raison (proxy, autorité absente de l'image ?),
      et ajouter l'autorité à l'image au besoin.
- [ ] Figer les images par condensat et suivre leurs mises à jour avec Renovate {M · P3 · pc}
      Évite de reporter les versions à la main dans chaque dépôt ; `php:8-cli` (gandi.ansible)
      change sans prévenir. À évaluer : Renovate avec SCM-Manager.
- [ ] Évaluer `ruff` (règles et formatage) à côté de pylint ou à sa place {M · P3 · pc}
      Une configuration `pyproject.toml` commune. Essai du 01/01/2027 sur quatre dépôts :
      surtout du style, pas d'erreur grave.
