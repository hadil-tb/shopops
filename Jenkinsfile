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
    }

    stages {
        stage('Prepare') {
            steps {
                script {
                    env.AWS_ACCOUNT = sh(
                        script: 'aws sts get-caller-identity --query Account --output text',
                        returnStdout: true
                    ).trim()

                    env.ECR_REPO = "${env.AWS_ACCOUNT}.dkr.ecr.${env.AWS_REGION}.amazonaws.com/retail-ui"
                    env.IMAGE_URI = "${env.ECR_REPO}:${env.BUILD_NUMBER}"

                    echo "ECR repository: ${env.ECR_REPO}"
                    echo "Image to build: ${env.IMAGE_URI}"
                }
            }
        }

        stage('Build Docker Image') {
            steps {
                sh 'docker build -t "$IMAGE_URI" src/ui'
            }
        }

        stage('Trivy Scan') {
            steps {
                sh '''
                    trivy image --no-progress \
                        --severity HIGH,CRITICAL \
                        --exit-code 0 \
                        "$IMAGE_URI"
                '''
            }
        }

        stage('Push to ECR') {
            steps {
                sh '''
                    aws ecr get-login-password --region "$AWS_REGION" |
                        docker login --username AWS --password-stdin "$ECR_REPO"

                    docker push "$IMAGE_URI"
                '''
            }
        }

        stage('Deploy to EKS') {
            when {
                expression { params.DEPLOY }
            }
            steps {
                sh '''
                    aws eks update-kubeconfig \
                        --region "$AWS_REGION" \
                        --name "$EKS_CLUSTER"

                    kubectl set image deployment/ui \
                        ui="$IMAGE_URI" \
                        -n retail

                    if ! kubectl rollout status deployment/ui -n retail --timeout=180s; then
                        kubectl rollout undo deployment/ui -n retail
                        exit 1
                    fi
                '''
            }
        }
    }

    post {
        always {
            sh 'docker image rm -f "$IMAGE_URI" 2>/dev/null || true'
            deleteDir()
        }
    }
}
