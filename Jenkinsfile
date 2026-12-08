pipeline {
    agent any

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
        AWS_DEFAULT_REGION = 'us-east-1'
        AWS_SHARED_CREDENTIALS_FILE = '.jenkins-aws/credentials'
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

stage('Configure AWS Credentials') {
    steps {
        withCredentials([
            file(credentialsId: 'aws-token', variable: 'AWS_CSV_FILE')
        ]) {
            sh '''
                set +x
                mkdir -p .jenkins-aws

                python3 - "$AWS_CSV_FILE" <<'PY'
import csv
import sys

with open(sys.argv[1], newline='', encoding='utf-8-sig') as f:
    reader = csv.reader(f)
    rows = list(reader)

# First row is the header; second row contains the keys
access_key = rows[1][0].strip()
secret_key = rows[1][1].strip()

with open('.jenkins-aws/credentials', 'w') as f:
    f.write('[default]\\n')
    f.write(f'aws_access_key_id = {access_key}\\n')
    f.write(f'aws_secret_access_key = {secret_key}\\n')
PY

                chmod 600 .jenkins-aws/credentials
                aws sts get-caller-identity
            '''
        }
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
                    if terraform workspace list | sed 's/^[* ]*//' | grep -Fxq "$TF_WORKSPACE"; then
                        terraform workspace select "$TF_WORKSPACE"
                        echo "Workspace already exists"
                    else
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
            sh '''
                rm -f tfplan
                rm -rf .jenkins-aws
            '''
        }
    }
}
