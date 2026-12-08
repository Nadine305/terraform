
pipeline {

    agent {
        docker {
            image 'zenika/terraform-aws-cli:latest'
            args '-u 0:0'
        }
    }

    options {
        timestamps()
        disableConcurrentBuilds()
        skipDefaultCheckout(true)
    }

    parameters {
        choice(
            name: 'TF_WORKSPACE',
            choices: ['dev', 'stage', 'prod'],
            description: 'Select Terraform Workspace'
        )
    }

    environment {
        AWS_ACCESS_KEY_ID = credentials('aws-access-key-id')
        AWS_SECRET_ACCESS_KEY = credentials('aws-secret-access-key')
        AWS_DEFAULT_REGION = 'us-east-1'

        TF_IN_AUTOMATION = 'true'
        TF_INPUT = 'false'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Check Tools') {
            steps {
                sh '''
                    terraform --version
                    aws --version
                    git --version
                '''
            }
        }

        stage('Terraform Init') {
            steps {
                sh 'terraform init -input=false'
            }
        }

        stage('Select or Create Workspace') {
            steps {
                sh '''
                    if terraform workspace select "$TF_WORKSPACE"; then
                        echo "Workspace already exists"
                    else
                        echo "Creating workspace: $TF_WORKSPACE"
                        terraform workspace new "$TF_WORKSPACE"
                    fi

                    terraform workspace show
                '''
            }
        }

        stage('Terraform Plan') {
            steps {
                sh '''
                    terraform plan \
                    -input=false \
                    -var-file="${TF_WORKSPACE}.tfvars" \
                    -out=tfplan
                '''
            }
        }

        stage('Manual Approval') {
            steps {
                script {
                    timeout(time: 30, unit: 'MINUTES') {
                        input(
                            message: "Apply Terraform changes to ${params.TF_WORKSPACE}?",
                            ok: 'Approve Apply'
                        )
                    }
                }
            }
        }

        stage('Terraform Apply') {
            steps {
                sh '''
                    terraform apply \
                    -input=false \
                    -auto-approve \
                    tfplan
                '''
            }
        }
    }

    post {
        success {
            echo 'Terraform deployment successful!'
        }

        failure {
            echo 'Terraform deployment failed!'
        }

        aborted {
            echo 'Deployment aborted or approval timed out!'
        }

        always {
            sh 'rm -f tfplan || true'
        }
    }
}
