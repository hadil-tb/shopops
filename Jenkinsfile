
pipeline {
    agent any

    triggers {
        githubPush()
    }

    parameters {
        booleanParam(
            name: 'DEPLOY',
            defaultValue: false,
            description: 'Deploy to EKS (enable only in Session 4b)'
        )
    }

    environment {
        AWS_REGION = 'us-east-1'
        EKS_CLUSTER = 'eks-shopops'
        AWS_ACCESS_KEY_ID     = credentials('aws_access_key_id')
        AWS_SECRET_ACCESS_KEY = credentials('aws_secret_access_key')
        AWS_SESSION_TOKEN     = credentials('aws_session_token')
        AWS_DEFAULT_REGION    = 'us-east-1'
    }

    stages {
        stage('Prepare') {
            steps {
                script {
                    env.AWS_ACCOUNT = bat(
                        script: '@aws sts get-caller-identity --query Account --output text',
                        returnStdout: true
                    ).trim().readLines().last()

                    env.ECR_REPO = "${env.AWS_ACCOUNT}.dkr.ecr.${env.AWS_REGION}.amazonaws.com/retail-ui"
                    env.IMAGE_URI = "${env.ECR_REPO}:${env.BUILD_NUMBER}"

                    echo "ECR repository: ${env.ECR_REPO}"
                    echo "Image to build: ${env.IMAGE_URI}"
                }
            }
        }

        stage('Build Docker Image') {
            steps {
                bat 'docker build -t "%IMAGE_URI%" src/ui'
            }
        }

        stage('Trivy Scan') {
            steps {
                bat '''
                    trivy image --no-progress ^
                        --severity HIGH,CRITICAL ^
                        --exit-code 0 ^
                        "%IMAGE_URI%"
                '''
            }
        }

        stage('Push to ECR') {
            steps {
                bat '''
                    aws ecr get-login-password --region "%AWS_REGION%" > ecr-password.txt
                    docker login --username AWS --password-stdin "%ECR_REPO%" < ecr-password.txt
                    del ecr-password.txt

                    docker push "%IMAGE_URI%"
                '''
            }
        }

        stage('Deploy to EKS') {
            when {
                expression { params.DEPLOY }
            }
            steps {
                bat '''
                    aws eks update-kubeconfig --region "%AWS_REGION%" --name "%EKS_CLUSTER%"

                    kubectl set image deployment/ui ui="%IMAGE_URI%" -n retail

                    kubectl rollout status deployment/ui -n retail --timeout=180s

                    if errorlevel 1 (
                        kubectl rollout undo deployment/ui -n retail
                        exit /b 1
                    )
                '''
            }
        }
    }

    post {
        always {
            bat 'docker image rm -f "%IMAGE_URI%" 2>nul || exit /b 0'
            deleteDir()
        }
    }
}
