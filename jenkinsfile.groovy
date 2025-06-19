@Library(value="ds4h", changelog=false) _

pipeline {
    environment {
        BRANCH_NAME = "${params.branch}"
        REGISTRY = 'localhost:5000'
    }
    parameters {
        string(name: "branch", description: "Branch to pull from", defaultValue: "jenkins")
    }
    agent {label 'worker'}
    stages {
        stage("Initialization") {
            steps {
                script {
                    cleanWs()
                    utils.setEnv()
                    utils.initSetup()
                    env.TEMPLATE_PATH = "${env.WORKSPACE}/${env.SSIKIT_DIR}/html.tpl"
                }
            }
        }

        stage("Clone ssikit") {
            steps {
                script {
                    ms.setupSsiKitKitRepo()
                }
            }
        }

        stage("Build Container Image") {
           steps {
                script {
                    ms.buildSsikitImage()
                }
            }
        } 

        // stage("Code Quality and Security Tests") {
        //     parallel {
        //         stage("Sonaqube Scan") {
        //             steps {
        //                 script {
        //                     dir(env.IDPKIT_DIR) {
        //                         tests.sonarCheckVcIssuer()
        //                     }
        //                 }
        //             }
        //         }
        //         stage("kotlin Checkstyle") {
        //             steps {
        //                 script {
        //                     dir(env.IDPKIT_DIR) {
        //                         tests.kotlinCheckstyle("Kotlin")
        //                     }
        //                 }
        //             }
        //         }
        //         stage("Trivy Scan") {
        //             steps {
        //                 script {
        //                     dir(env.IDPKIT_DIR) {
        //                         tests.trivyContainerCheck(
        //                             'Dockerfile', 
        //                             "${env.ssikit_image_name}:${env.ssikit_image_tag}"
        //                         )
        //                     }
        //                 }
        //             }
        //         }
        //     }
        // }
    }
    
    post {
        always {
            script {
                ms.deleteImage(env.VC_ISSUER_IMG_FILE)
                cleanWs()
            }
        }
    }
}