// Builds the WAR, packages it as a Docker image, and checks that every page answers.
// Jenkins needs: JDK 'jdk21' and Maven 'maven3' under Manage Jenkins > Tools, and Docker on the agent.

pipeline {
    agent any

    tools {
        jdk 'jdk21'
        maven 'maven3'
    }

    options {
        timestamps()
        timeout(time: 20, unit: 'MINUTES')
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '20'))
    }

    environment {
        IMAGE     = "prime-app:${env.BUILD_NUMBER}"
        CONTAINER = "prime-smoke-${env.BUILD_NUMBER}"
    }

    stages {
        stage('Build WAR') {
            steps {
                sh 'mvn -B clean package'
                archiveArtifacts artifacts: 'target/*.war', fingerprint: true
            }
            post {
                always {
                    junit 'target/surefire-reports/*.xml'
                }
            }
        }

        stage('Docker image') {
            steps {
                sh 'docker build -t "$IMAGE" .'
            }
        }

        stage('Smoke test') {
            steps {
                // Runs curl inside the container, so the test needs no free port on the agent.
                sh '''
                    docker run -d --name "$CONTAINER" "$IMAGE"
                    docker exec "$CONTAINER" curl -fsS -o /dev/null --retry 20 --retry-delay 3 --retry-all-errors http://localhost:8080/
                    for page in /home /browse "/details?id=1" "/watch?id=1" "/search?q=reacher" /profile; do
                        docker exec "$CONTAINER" curl -fsS "http://localhost:8080$page" | grep -q '</html>'
                        echo "OK $page"
                    done
                '''
            }
            post {
                failure {
                    sh 'docker logs --tail 50 "$CONTAINER" || true'
                }
                always {
                    sh 'docker rm -f "$CONTAINER" || true'
                }
            }
        }
    }

    post {
        always {
            cleanWs()
        }
    }
}
