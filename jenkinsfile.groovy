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
                    env.TEMPLATE_PATH = "${env.WORKSPACE}/${env.WALLETID_DIR}/html.tpl"
                }
            }
        }

        stage("Clone waltid ssikit Repo") {
            steps {
                script {
                    ms.setupVcIssuerRepo()
                }
            }
        }

        stage("Build Container Image") {
           steps {
                script {
                    ms.buildVCIssuerImage()
                }
            }
        } 

        stage("Code Quality and Security Tests") {
            parallel {
                stage("Sonaqube Scan") {
                    steps {
                        script {
                            dir(env.VC_ISSUER_DIR) {
                                tests.sonarCheckVcIssuer()
                            }
                        }
                    }
                }
                stage("Java Checkstyle") {
                    steps {
                        script {
                            dir(env.VC_ISSUER_DIR) {
                                tests.mavenCheckstyle("VC-Issuer")
                            }
                        }
                    }
                }
                stage("Trivy Scan") {
                    steps {
                        script {
                            dir(env.VC_ISSUER_DIR) {
                                tests.trivyContainerCheck(
                                    'deploy/Dockerfile-init', 
                                    "${env.vc_issuer_image_name}:${env.vc_issuer_image_tag}"
                                )
                            }
                        }
                    }
                }
            }
        }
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