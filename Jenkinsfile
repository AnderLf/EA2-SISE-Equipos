pipeline {
    agent any

    options {
        timestamps()
    }

    environment {
        DOCKER_HOST = 'tcp://host.docker.internal:2375'
    }

    stages {
        stage('Verificar entorno') {
            steps {
                sh 'git rev-parse --short HEAD'
                sh 'python3 --version'
                sh 'terraform -version'
                sh 'docker version'
            }
        }

        stage('Pruebas unitarias') {
            steps {
                sh 'python3 -m unittest discover -s tests -v'
            }
        }

        stage('Validar Terraform') {
            steps {
                dir('terraform') {
                    sh 'terraform init -backend=false'
                    sh 'terraform fmt -check -recursive'
                    sh 'terraform validate'
                }
            }
        }

        stage('Crear ZIP Lambda') {
            steps {
                sh '''
                    python3 -c "import zipfile; z=zipfile.ZipFile('lambda/function.zip','w',zipfile.ZIP_DEFLATED); z.write('lambda/app.py','app.py'); z.close()"
                '''
            }
        }

        stage('Construir imagen Docker') {
            steps {
                sh 'docker build -t sise-equipos-frontend:jenkins ./frontend'
            }
        }
    }

    post {
        always {
            archiveArtifacts artifacts: 'lambda/function.zip', allowEmptyArchive: true
        }
        success {
            echo 'Pipeline EA2 ejecutado correctamente.'
        }
        failure {
            echo 'Pipeline EA2: se detectó un error.'
        }
    }
}