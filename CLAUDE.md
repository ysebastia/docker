# github.docker

Images de conteneurs d'outillage (`src/<outil>` : cloc, hadolint, molecule, python,
shellcheck…), construites par Jenkins en podman et publiées sur docker.io depuis `main`.

## Règles

- Construction et tests en podman, jamais docker.
- Images publiées sur docker.io : contenu UBI seul pour les images Red Hat
  (`--disablerepo='rhel-*'`), le seul redistribuable.
- Contrôles : cibles du `Makefile` (`hadolint`, `shellcheck`, `yamllint`…).
- Tâches : `TODO.md` (conventions communes : skill `taches`). Ce qui est fait est supprimé.
- Commits : `type(portée): résumé` en français ; Claude committe sur demande et propose
  toujours le message.
- Plusieurs sessions peuvent travailler sur ce dépôt : relire `git status` et `git diff`
  avant d'éditer.
