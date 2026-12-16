
pipeline {
    agent any

    tools {
        jdk 'Java21'
        maven 'Maven'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Checking out HabitApp source code'
                checkout scm
            }
        }

        stage('Maven Build and Test') {
            steps {
                echo 'Building and testing HabitApp'
                sh 'mvn -B clean verify'
            }

            post {
                always {
                    junit 'target/surefire-reports/*.xml'
                }

                success {
                    archiveArtifacts(
                        artifacts: 'target/*.jar',
                        fingerprint: true
                    )
                }
            }
        }
    }

    post {
        success {
            echo 'HabitApp Maven pipeline completed successfully!'
        }

        failure {
            echo 'HabitApp Maven pipeline failed. Check console output.'
        }

        always {
            echo 'Pipeline execution completed.'
        }
    }
}
