// The checks of slkernel's main branch on Sunlight, run by the Jenkins
// Organization Folder of sunlightlinux on every branch and pull request of
// this repository that carries this file. Only main carries it: next,
// next-full and the mainline-check branches are kernel trees, merged by
// the workflows in .github/workflows, and no kernel is built here (the
// packages are built from slpkgs by sunlightlinux/ci).
//
// main holds documentation and the workflows' scripts, so that is what is
// checked: the links and quotes of the Markdown documents, and the shell
// scripts with shellcheck.
//
// The agent needs git, GNU grep and sed, and shellcheck.

// Tells ntfy how a run ended. The topic is the secret, so the whole URL
// (https://ntfy.sh/<topic>) is the Jenkins credential "ntfy-url", a secret
// text. Without the credential, or when the message cannot be sent, the
// log says so and the result of the run stays what it was.
def ntfy(String what, String priority, String tags) {
    try {
        withCredentials([string(credentialsId: 'ntfy-url', variable: 'NTFY_URL')]) {
            withEnv(["NTFY_WHAT=${what}", "NTFY_PRIORITY=${priority}", "NTFY_TAGS=${tags}"]) {
                sh '''
                    curl -fsS -m 15 -o /dev/null \
                        -H "Title: $JOB_NAME #$BUILD_NUMBER $NTFY_WHAT" \
                        -H "Priority: $NTFY_PRIORITY" -H "Tags: $NTFY_TAGS" \
                        -H "Click: $BUILD_URL" \
                        -d "$BUILD_URL" "$NTFY_URL"
                '''
            }
        }
    } catch (err) {
        echo "ntfy: not sent (${err})"
    }
}

pipeline {
    // Either build machine: nothing here touches the slpkgs trees.
    agent { label 'sunlight || sunlight2' }

    options {
        timestamps()
        timeout(time: 10, unit: 'MINUTES')
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '50'))
    }

    stages {
        stage('Documents: links, quotes') {
            steps {
                sh '.github/scripts/check-md.sh'
            }
        }

        stage('Scripts: shellcheck') {
            steps {
                sh 'shellcheck .github/scripts/*.sh'
            }
        }
    }

    // A message when a run fails, and one when the next good run follows it.
    post {
        failure {
            script { ntfy('failed', 'high', 'x') }
        }
        fixed {
            script { ntfy('is fixed', 'default', 'white_check_mark') }
        }
    }
}
