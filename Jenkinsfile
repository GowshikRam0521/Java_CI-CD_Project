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

    environment {
        IMAGE_NAME = 'gowshikram/habitapp'
        GIT_BRANCH = 'main'
    }

    stages {

        // 1. Checkout
        stage('Checkout') {
            steps {
                echo 'Checking out HabitApp source code'
                checkout scm
            }
        }

        // 2. Maven Build
        stage('Maven Build') {
            steps {
                echo 'Building HabitApp'
                sh 'mvn -B clean package -DskipTests'
            }
        }

        // 3. Unit Test
        stage('Unit Test') {
            steps {
                echo 'Running unit tests'
                sh 'mvn -B test'
            }
            post {
                always {
                    junit allowEmptyResults: true,
                          testResults: 'target/surefire-reports/*.xml'
                }
            }
        }

        // 4. SonarQube Analysis
        stage('SonarQube Analysis') {
            steps {
                echo 'Starting SonarQube analysis'

                withSonarQubeEnv('SonarQube') {
                    sh '''
                        mvn -B sonar:sonar \
                        -Dsonar.projectKey=HabitApp
                    '''
                }
            }
        }

        // 5. Quality Gate
        stage('Quality Gate') {
            steps {
                timeout(time: 10, unit: 'MINUTES') {
                    script {
                        def qg = waitForQualityGate(
                            abortPipeline: true
                        )

                        echo "Quality Gate Status: ${qg.status}"
                    }
                }
            }
        }

        // 6. Docker Build
        stage('Docker Build') {
            steps {
                script {
                    env.IMAGE_TAG = sh(
                        script: 'git rev-parse --short HEAD',
                        returnStdout: true
                    ).trim()

                    echo "Building Docker image: ${IMAGE_NAME}:${IMAGE_TAG}"
                }

                sh '''
                    docker build \
                    -t ${IMAGE_NAME}:${IMAGE_TAG} .
                '''
            }
        }

        // 7. Image Versioning
        stage('Image Versioning') {
            steps {
                echo "Application image version: ${IMAGE_TAG}"

                sh '''
                    docker tag ${IMAGE_NAME}:${IMAGE_TAG} \
                    ${IMAGE_NAME}:latest
                '''
            }
        }

        // 8. Push Image
        stage('Docker Hub Push') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_TOKEN'
                    )
                ]) {
                    sh '''
                        set -e

                        echo "$DOCKER_TOKEN" | docker login \
                        -u "$DOCKER_USER" --password-stdin

                        docker push ${IMAGE_NAME}:${IMAGE_TAG}

                        docker push ${IMAGE_NAME}:latest

                        docker logout
                    '''
                }
            }
        }

        // 9. Update Helm Configuration
        stage('Update Helm Configuration') {
            steps {
                echo "Updating Helm image tag to ${IMAGE_TAG}"

                sh '''
                    sed -i "s/tag: .*/tag: \\"${IMAGE_TAG}\\"/" \
                    habitapp/values.yaml

                    echo "Updated Helm values.yaml:"
                    grep -A 4 "^image:" habitapp/values.yaml
                '''
            }
        }

        // 10. Commit Deployment Change
        stage('Commit Deployment Change') {
            steps {
                withCredentials([
                    gitUsernamePassword(
                        credentialsId: 'github-credentials',
                        gitToolName: 'Default'
                    )
                ]) {
                    sh '''
                        git config user.email "jenkins@example.com"
                        git config user.name "Jenkins"

                        git add habitapp/values.yaml

                        if git diff --cached --quiet; then
                            echo "No Helm configuration changes to commit"
                        else
                            git commit -m "Update HabitApp image to ${IMAGE_TAG}"

                            git push origin HEAD:${GIT_BRANCH}
                        fi
                    '''
                }
            }
        }
    }

    post {
        success {
            echo '''
            ==========================================
            HabitApp CI Pipeline Completed Successfully!
            Docker image built and pushed.
            Helm configuration updated.
            Git deployment change committed.
            Argo CD can now synchronize the changes.
            ==========================================
            '''
        }

        failure {
            echo 'Pipeline failed. Check Jenkins console output.'
        }

        always {
            echo 'Pipeline execution completed.'
        }
    }
}
