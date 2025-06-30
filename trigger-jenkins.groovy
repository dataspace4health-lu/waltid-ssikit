@Library(value="ds4h", changelog=false) _

pipeline {
    agent {label 'worker'}
    stages {
        stage('trigger IDPKIT pipeline') {
            steps {
                script {
                    triggers.triggerMicroSvcPipeline('waltid-ssikit')
                }
            }
        }
    }
}