// Commande dans un conteneur podman rootless sur l'agent (label 'podman') :
// --user 0:0 = utilisateur jenkins de l'hote (pas de keep-id), espace de travail
// sur /work (:Z), HOME hors de l'espace de travail ($WORKSPACE@tmp/home : garde
// ~/.ansible d'une commande a l'autre sans que find . le parcoure),
// proxy fourni par containers.conf. La commande passe par une
// variable : pas de souci de quotes.
// --timeout : conteneur bloque arrete apres 30 min, pour rendre l'executeur (pas de
// delai global : il compterait l'attente en file pendant molecule).
def podman(String image, String cmd) {
  withEnv(["PODMAN_IMAGE=${image}", "PODMAN_CMD=${cmd}"]) {
    sh '''mkdir -p "$WORKSPACE@tmp/home"
      podman run --rm --timeout 1800 --user 0:0 -v "$WORKSPACE:/work:Z" -v "$WORKSPACE@tmp/home:/podman-home:Z" \\
      -w /work -e HOME=/podman-home \\
      --entrypoint /bin/sh "$PODMAN_IMAGE" -c "$PODMAN_CMD"'''
  }
}
// Controle dont la sortie est le journal lu par warnings-ng. Pas de tuyau vers tee,
// qui masquerait le code de retour : un outil en panne doit faire echouer l'etape.
// alertes : codes de retour qui signalent de simples alertes ('1|2'), admis seulement
// si le journal n'est pas vide ; c'est alors le seuil de qualite qui decide.
def controle(String image, String cmd, String journal, String alertes) {
  podman(image, """${cmd} > ${journal}; rc=\$?
    cat ${journal}
    case \$rc in
      0) exit 0 ;;
      ${alertes}) [ -s ${journal} ] && exit 0 ;;
    esac
    echo "${journal} : outil en panne, code \$rc" >&2
    exit 1""")
}
// Image d'outil construite depuis src/<outil> du depot (equivalent de l'ancien
// agent dockerfile), taguee localement.
def localTool(String tool) {
  timeout(time: 30, unit: 'MINUTES') {
    sh "podman build --build-arg https_proxy=${env.HTTPS_PROXY} -t localhost/ci/${tool} src/${tool}"
  }
  return "localhost/ci/${tool}"
}
// Construction et publication sur docker.io. Fichier d'authentification propre a
// l'etape : les builds paralleles sur le meme agent ne partagent pas de login.
def buildPush(String image, String args) {
  withEnv(["PODMAN_IMAGE=docker.io/${image}", "PODMAN_ARGS=${args}"]) {
    timeout(time: 30, unit: 'MINUTES') {
      sh '''podman build $PODMAN_ARGS -t "$PODMAN_IMAGE"
      AUTH=$(mktemp)
      trap 'rm -f "$AUTH"' EXIT
      # podman login refuse un fichier vide (JSON invalide) : objet vide.
      echo '{}' > "$AUTH"
      echo "$DH_CREDS_PSW" | podman login --authfile "$AUTH" -u "$DH_CREDS_USR" --password-stdin docker.io
      podman push --authfile "$AUTH" "$PODMAN_IMAGE"'''
    }
  }
}
def hadolint(quality) {
  def image = localTool('hadolint')
  controle(image, '/usr/local/bin/hadolint.bash', 'hadolint.json', '0')
  recordIssues enabledForFailure: true, qualityGates: [[threshold: quality, type: 'TOTAL', unstable: false]], tools: [hadoLint(pattern: 'hadolint.json')]
  archiveArtifacts artifacts: 'hadolint.json', followSymlinks: false
  sh 'rm hadolint.json'
}
pipeline {
    // Un agent par etape (agent unique a 2 executeurs : pas d'executeur garde
    // par le pipeline pendant les etapes paralleles). Chaque agent recupere la
    // branche construite (checkout scm implicite du multibranch).
    agent none
    options {
        buildDiscarder(logRotator(numToKeepStr: '30'))
        disableConcurrentBuilds()
    }
    environment {
        DH_CREDS=credentials('docker')
        QUALITY_DOCKERFILE = "1"
        release_ansible = "ysebastia/ansible:2.21.2"
        release_ansiblelint = "ysebastia/ansible-lint:26.11.1"
        release_checkov = "ysebastia/checkov:3.4.16"
        release_cloc = "ysebastia/cloc:2.12"
        release_csslint = "ysebastia/csslint:1.0.5-1"
        release_hadolint = "ysebastia/hadolint:2.14.0"
        release_molecule = "ysebastia/molecule:26.11.0"
        release_molecule_debian = "ysebastia/molecule:debian-13.8"
        release_molecule_rhel10 = "ysebastia/molecule:rhel-10.3"
        release_molecule_rhel9 = "ysebastia/molecule:rhel-9.9"
        release_molecule_ubuntu22 = "ysebastia/molecule:ubuntu-22.04"
        release_molecule_ubuntu24 = "ysebastia/molecule:ubuntu-24.04"
        release_properdocs = "ysebastia/properdocs:1.6.7"
        release_pylint = "ysebastia/pylint:4.2.1"
        release_shellcheck = "ysebastia/shellcheck:0.11.0-1"
        release_yamllint = "ysebastia/yamllint:1.38.0"
    }
    stages {
        stage('QA') {
            parallel {
                stage ('cloc') {
                    agent { label 'podman' }
                    steps {
                        script {
                            def image = localTool('cloc')
                            sh 'mkdir -p build'
                            podman(image, 'cloc --by-file --xml --fullpath --not-match-d="(build|vendor)" --out=build/cloc.xml ./')
                        }
                        sloccountPublish encoding: '', pattern: 'build/cloc.xml'
                        archiveArtifacts artifacts: 'build/cloc.xml', followSymlinks: false
                        sh 'rm build/cloc.xml'
                    }
                    post { always { cleanWs() } }
                }
                stage ('hadolint') {
                    agent { label 'podman' }
                    steps {
                        hadolint(QUALITY_DOCKERFILE)
                    }
                    post { always { cleanWs() } }
                }
                stage ('shellcheck') {
                    agent { label 'podman' }
                    steps {
                        script {
                            def image = localTool('shellcheck')
                            controle(image, '/usr/local/bin/shellcheck.bash', 'shellcheck.xml', '0')
                        }
                        recordIssues(tools: [
                            checkStyle(pattern: 'shellcheck.xml')
                        ])
                        archiveArtifacts artifacts: 'shellcheck.xml', followSymlinks: false
                        sh 'rm shellcheck.xml'
                    }
                    post { always { cleanWs() } }
                }
            }
        }
        // Publication sur docker.io depuis main uniquement.
        stage('Build #1') {
            when { branch 'main' }
            parallel {
                stage('cloc') {
                    agent { label 'podman' }
                    steps {
                        buildPush(env.release_cloc, "--build-arg https_proxy=${env.HTTPS_PROXY} src/cloc")
                    }
                    post { always { cleanWs() } }
                }
                stage('csslint') {
                    agent { label 'podman' }
                    steps {
                        buildPush(env.release_csslint, "--build-arg https_proxy=${env.HTTPS_PROXY} src/csslint")
                    }
                    post { always { cleanWs() } }
                }
                stage('hadolint') {
                    agent { label 'podman' }
                    steps {
                        buildPush(env.release_hadolint, "--build-arg https_proxy=${env.HTTPS_PROXY} src/hadolint")
                    }
                    post { always { cleanWs() } }
                }
                stage('shellcheck') {
                    agent { label 'podman' }
                    steps {
                        buildPush(env.release_shellcheck, "--build-arg https_proxy=${env.HTTPS_PROXY} src/shellcheck")
                    }
                    post { always { cleanWs() } }
                }
            }
        }
        stage('Build #2') {
            when { branch 'main' }
            parallel {
                stage('python') {
                    agent { label 'rhel' }
                    steps {
                        timeout(time: 2, unit: 'HOURS') {
                            sh 'make python'
                        }
                        sh 'echo $DH_CREDS_PSW | podman login -u $DH_CREDS_USR --password-stdin docker.io'
                        sh "podman push docker.io/${env.release_ansible}"
                        sh "podman push docker.io/${env.release_ansiblelint}"
                        sh "podman push docker.io/${env.release_checkov}"
                        sh "podman push docker.io/${env.release_properdocs}"
                        sh "podman push docker.io/${env.release_pylint}"
                        sh "podman push docker.io/${env.release_yamllint}"
                        sh 'podman logout docker.io'
                    }
                    post { always { cleanWs() } }
                }
            }
        }
        stage('Build #3') {
            when { branch 'main' }
            parallel {
                stage('molecule') {
                    agent { label 'rhel' }
                    steps {
                        timeout(time: 2, unit: 'HOURS') {
                            sh 'make molecule molecule_os'
                        }
                        sh 'echo $DH_CREDS_PSW | podman login -u $DH_CREDS_USR --password-stdin docker.io'
                        sh "podman push docker.io/${env.release_molecule}"
                        sh "podman push docker.io/${env.release_molecule_debian}"
                        sh "podman push docker.io/${env.release_molecule_rhel10}"
                        sh "podman push docker.io/${env.release_molecule_rhel9}"
                        sh "podman push docker.io/${env.release_molecule_ubuntu22}"
                        sh "podman push docker.io/${env.release_molecule_ubuntu24}"
                        sh 'podman logout docker.io'
                    }
                    post { always { cleanWs() } }
                }
            }
        }
    }
}
