#!/usr/bin/env groovy


pipeline {
    agent any
    tools {
        maven 'maven-3.9'
    }
    stages {
        stage('increment version') {
            steps {
                script {
                    echo 'incrementing app version...'
                    sh 'mvn build-helper:parse-version versions:set \
                        -DnewVersion=\\\${parsedVersion.majorVersion}.\\\${parsedVersion.minorVersion}.\\\${parsedVersion.nextIncrementalVersion} \
                        versions:commit'
                    def matcher = readFile('pom.xml') =~ '<version>(.+)</version>'
                    def version = matcher[0][1]
                    env.IMAGE_NAME = "$version-$BUILD_NUMBER"
                }
            }
        }
        stage("build app") {
            steps {
                script {
                    echo "building the application"
                    sh "mvn clean package"

                }
            }
        }
        stage("build image") {
            steps {
                script {
                    echo "Building the docker image..."
                    sh "docker build -t ndorjee/maven-app:${IMAGE_NAME} ."
                    withCredentials([usernamePassword(credentialsId: "docker-creds", usernameVariable: "USER", passwordVariable: "PASS")]) {
                        sh "echo $PASS | docker login -u $USER --password-stdin"
                        sh "docker push ndorjee/maven-app:${IMAGE_NAME}"
                    }
                }
            }
        }
        stage("deploy") {
            environment {
                AWS_SECRET_ACCESS_KEY = credentials('jenkins_aws_secret_access_key')
                AWS_ACCESS_KEY_ID = credentials('jenkins_aws_access_key_id')
                AWS_REGION = 'eu-central-2'
                AWS_DEFAULT_REGION = 'eu-central-2'
                APP_NAME = 'java-maven-app'
            }
            steps {
                script {
                    echo "Deploying the Docker image..."
                    sh 'envsubst < kubernetes/deployment.yaml | kubectl apply -f -'
                    sh 'envsubst < kubernetes/service.yaml | kubectl apply -f -'

                }
            }
        }
        stage("commit version update") {
            steps {
                script {
                    withCredentials([usernamePassword(credentialsId: "gitlab-token", usernameVariable: "USER", passwordVariable: "PASS")]) {
                        sh 'git remote set-url origin "https://${USER}:${PASS}@gitlab.com/cloudbuildops/jenkins-cicd-eks-ecr.git"'
                        sh 'git add .'
                        sh 'git commit -m "ci: version bump"'
                        sh 'git push origin HEAD:jenkins-jobs'
                    }
                }
            }
        }           
    }
} 