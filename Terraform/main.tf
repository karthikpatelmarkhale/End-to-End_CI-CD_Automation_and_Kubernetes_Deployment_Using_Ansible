pipeline {
    agent any

    stages {

        stage('Checkout Code') {
            steps {
                echo 'Checking out source code'
                git branch: 'main',
                    url: 'https://github.com/karthikpatelmarkhale/End-to-End_CI-CD_Automation_and_Kubernetes_Deployment_Using_Ansible.git'
            }
        }

        stage('Build Jar') {
            steps {
                echo 'Running Maven build'
                sh 'cd Application && mvn clean package'
            }
        }

        stage('Sonar Scan') {
            steps {
                echo 'Running SonarQube scan'

                withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
                    sh '''
                        cd Application
                        mvn clean verify org.sonarsource.scanner.maven:sonar-maven-plugin:sonar \
                          -Dsonar.host.url=http://44.195.25.168:9000 \
                          -Dsonar.token=$SONAR_TOKEN
                    '''
                }
            }
        }

        stage('Build Docker Image') {
            steps {
                echo 'Building Docker Image'
                sh '''
                    cd Application
                    docker build -t karthikpatelmarkhale/k8s:${BUILD_NUMBER} -f Dockerfile .
                '''
            }
        }

        stage('Docker Image Scan') {
            steps {
                echo 'Scanning Docker Image using Trivy'

                sh '''
                    trivy --version
                    docker images | grep karthikpatelmarkhale/k8s

                    trivy image --timeout 2m --no-progress \
                    karthikpatelmarkhale/k8s:${BUILD_NUMBER}
                '''
            }
        }

        stage('Push Image to DockerHub') {
            steps {
                withCredentials([string(credentialsId: 'dockerhub', variable: 'DOCKERHUB_TOKEN')]) {
                    sh '''
                        echo "$DOCKERHUB_TOKEN" | docker login \
                        -u karthikpatelmarkhale --password-stdin

                        docker push karthikpatelmarkhale/k8s:${BUILD_NUMBER}
                    '''
                }
            }
        }

        stage('Update Kubernetes Deployment Manifest File') {
            environment {
                GIT_REPO_NAME = 'End-to-End_CI-CD_Automation_and_Kubernetes_Deployment_Using_Ansible'
                GIT_USER_NAME = 'karthikpatelmarkhale'
            }

            steps {
                withCredentials([string(credentialsId: 'github', variable: 'GITHUB_TOKEN')]) {
                    sh '''
                        git config user.email "karthikpatelmarkhale@gmail.com"
                        git config user.name "Karthik Patel"

                        sed -i "s|k8s:.*|k8s:${BUILD_NUMBER}|g" Ansible/k8s_deployment.yaml

                        git add Ansible/k8s_deployment.yaml

                        if ! git diff --cached --quiet; then
                            git commit -m "Update deployment image tag to version ${BUILD_NUMBER}"
                            git push https://${GITHUB_TOKEN}@github.com/${GIT_USER_NAME}/${GIT_REPO_NAME} HEAD:main
                        else
                            echo "No manifest changes to commit"
                        fi
                    '''
                }
            }
        }

        stage('K8s Deployment using Ansible') {
            steps {
                ansiblePlaybook(
                    credentialsId: 'ssh',
                    disableHostKeyChecking: true,
                    installation: 'ansible',
                    inventory: '/etc/ansible/inventory',
                    playbook: 'Ansible/ansible_k8s_deploy_playbook.yaml'
                )
            }
        }
    }
}
