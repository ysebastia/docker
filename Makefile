all: python ansible molecule ansible-lint molecule_os other

ansible:
	podman build --no-cache src/python --build-arg HTTPS_PROXY=$(HTTP_PROXY) --build-arg HTTP_PROXY=$(HTTP_PROXY) --security-opt label=disable --target ansible -t docker.io/ysebastia/ansible:2.21.2

ansible-lint:
	podman build --no-cache src/python --build-arg HTTPS_PROXY=$(HTTP_PROXY) --build-arg HTTP_PROXY=$(HTTP_PROXY) --security-opt label=disable --target ansible-lint -t docker.io/ysebastia/ansible-lint:26.11.1

molecule:
	podman build --no-cache src/molecule --build-arg HTTPS_PROXY=$(HTTP_PROXY) --build-arg HTTP_PROXY=$(HTTP_PROXY) --security-opt label=disable -t docker.io/ysebastia/molecule:26.11.0

molecule_os:
	cd src/molecule-instance && $(MAKE) build

yamllint:
	podman build --no-cache src/python --build-arg HTTPS_PROXY=$(HTTP_PROXY) --build-arg HTTP_PROXY=$(HTTP_PROXY) --security-opt label=disable --target yamllint -t docker.io/ysebastia/yamllint:1.38.0

checkov:
	podman build --no-cache src/python --build-arg HTTPS_PROXY=$(HTTP_PROXY) --build-arg HTTP_PROXY=$(HTTP_PROXY) --security-opt label=disable --target checkov -t docker.io/ysebastia/checkov:3.4.16

pylint:
	podman build --no-cache src/python --build-arg HTTPS_PROXY=$(HTTP_PROXY) --build-arg HTTP_PROXY=$(HTTP_PROXY) --security-opt label=disable --target pylint -t docker.io/ysebastia/pylint:4.2.1

properdocs:
	podman build --no-cache src/python --build-arg HTTPS_PROXY=$(HTTP_PROXY) --build-arg HTTP_PROXY=$(HTTP_PROXY) --security-opt label=disable --target properdocs -t docker.io/ysebastia/properdocs:1.6.7

python: ansible ansible-lint checkov pylint yamllint properdocs
	

other: cloc shellcheck hadolint

shellcheck:
	podman build --no-cache src/shellcheck -t docker.io/ysebastia/shellcheck:0.11.0-1

cloc:
	podman build --no-cache src/cloc -t docker.io/ysebastia/cloc:2.12

hadolint:
	podman build --no-cache src/hadolint -t docker.io/ysebastia/hadolint:2.14.0

# Versions apk epinglees encore disponibles ? A lancer avant de pousser.
apk-versions:
	tools/apk_versions.bash
