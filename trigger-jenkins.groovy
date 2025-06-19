@Library(value="ds4h", changelog=false) _

pipeline {
    agent {label 'worker'}
    parameters {
        string(name: "branch", description: "Branch to trigger", defaultValue: "main")
    }
    stages {
        stage('Trigger WaltID SSIKit Pipeline') {
            steps {
                script {
                    triggers.triggerMicroSvcPipeline('vc-issuer')
                }
            }
        }
        stage('Trigger Wallet Identity Pipeline') {
            steps {
                script {
                    triggers.triggerMicroSvcPipeline('wallet-identity')
                }
            }
        }
    }
}