
pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    parameters {
        choice(
            name: 'TF_WORKSPACE',
            choices: ['dev', 'stage', 'prod'],
            description: 'Choose Terraform environment'
        )
    }

    environment {
        AWS_ACCESS_KEY_ID = credentials('aws-access-key-id')
        AWS_SECRET_ACCESS_KEY = credentials('aws-secret-access-key')
        AWS_DEFAULT_REGION = 'YOUR_AWS_REGION'

        TF_IN_AUTOMATION = 'true'
        TF_INPUT = 'false'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Terraform Init') {
            steps {
                sh 'terraform init'
            }
        }

        stage('Select or Create Workspace') {
            steps {
                script {
                    def ws = params.TF_WORKSPACE

                    sh """
                        if terraform workspace select ${ws}; then
                            echo "Workspace ${ws} already exists"
                        else
                            echo "Workspace ${ws} does not exist"
                            terraform workspace new ${ws}
                        fi
                    """
                }
            }
        }

        stage('Terraform Plan') {
            steps {
                sh """
                    terraform plan \
                    -var-file=${params.TF_WORKSPACE}.tfvars \
                    -out=tfplan
                """
            }
        }

        stage('Manual Approval') {
            steps {
                script {
                    input(
                        message: "Review the Terraform plan for ${params.TF_WORKSPACE}. Do you want to apply?",
                        ok: 'Approve and Apply'
                    )
                }
            }
        }

        stage('Terraform Apply') {
            steps {
                sh 'terraform apply -auto-approve tfplan'
            }
        }
    }

    post {
        success {
            echo 'Terraform deployment completed successfully!'
        }

        failure {
            echo 'Pipeline failed. Check the Jenkins console output.'
        }

        aborted {
            echo 'Deployment was cancelled.'
        }

        always {
            sh 'rm -f tfplan || true'
        }
    }
}
