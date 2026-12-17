# Habit Tracker – Java CI/CD DevOps Project

## Project Overview

Habit Tracker is a Spring Boot REST API with a simple web dashboard for tracking daily and weekly habits, monitoring completion status, and maintaining streaks.

This project demonstrates an end-to-end DevOps implementation by automating application build, code quality analysis, Docker image creation, and Kubernetes deployment using modern CI/CD and GitOps tools.

The application uses in-memory storage with `ConcurrentHashMap`. No external database is required.

## Tech Stack

### Application Development
- Java 21
- Spring Boot 3.3.4
- Maven
- REST API
- HTML, CSS, JavaScript

### DevOps & Cloud Tools
- Git & GitHub – Source code management
- Jenkins – CI/CD automation
- Maven – Application build
- SonarQube – Code quality and static analysis
- JaCoCo – Code coverage
- Docker – Containerization
- Docker Hub – Container image registry
- Kubernetes – Container orchestration
- Helm – Kubernetes package management
- Argo CD – GitOps continuous deployment
- AWS EC2 – Cloud infrastructure

## Application Features

- Create, update, and delete habits.
- Track daily and weekly habits.
- Mark habits as completed.
- Activate or deactivate habits.
- Track current and longest streaks.
- View completion statistics.
- Last 7-day completion rate.
- Simple web dashboard.
- REST API integration.

## Project Architecture

The project follows an automated CI/CD and GitOps workflow.

1. Developer pushes application code to GitHub.
2. Jenkins detects the code changes and triggers the pipeline.
3. Maven builds the Spring Boot application and executes tests.
4. SonarQube performs code quality analysis.
5. Docker builds the application image.
6. Docker image is pushed to Docker Hub.
7. Helm manages Kubernetes deployment configurations.
8. Updated deployment configuration is pushed to GitHub.
9. Argo CD monitors the Git repository and synchronizes changes with the Kubernetes cluster.
10. Kubernetes deploys and manages the application containers.

## CI/CD Workflow

```text
        Developer
            |
            v
         GitHub
            |
            v
         Jenkins
            |
            v
       Maven Build
            |
            v
        SonarQube
            |
            v
       Docker Build
            |
            v
        Docker Hub
            |
            v
      Helm Charts
            |
            v
         GitHub
            |
            v
         Argo CD
            |
            v
       Kubernetes
            |
            v
       Habit Tracker
```

## Project Structure

```text
HabitApp/
│
├── src/
│   ├── main/
│   │   ├── java/
│   │   └── resources/
│   │       └── static/
│   │
│   └── test/
│
├── habitapp/
│   ├── Chart.yaml
│   ├── values.yaml
│   └── templates/
│       ├── deployment.yaml
│       ├── service.yaml
│       └── ...
│
├── target/
├── Dockerfile
├── Jenkinsfile
├── pom.xml
├── sonar-project.properties
├── .dockerignore
└── README.md
```

## Requirements

- Java 21 or higher
- Maven 3.6+
- Docker
- Kubernetes cluster
- kubectl
- Helm
- Jenkins
- SonarQube
- Argo CD

## Local Application Setup

### 1. Clone the Repository

```bash
git clone <repository-url>
cd HabitApp
```

### 2. Build the Application

```bash
mvn clean package
```

### 3. Run the Application

```bash
java -jar target/habit-tracker.jar
```

Open the application in your browser:

http://localhost:8080

## REST API

| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/habits` | List all habits |
| GET | `/api/habits/{id}` | Get a single habit |
| POST | `/api/habits` | Create a habit |
| PUT | `/api/habits/{id}` | Update a habit |
| DELETE | `/api/habits/{id}` | Delete a habit |
| PATCH | `/api/habits/{id}/active` | Activate/deactivate a habit |
| POST | `/api/habits/{id}/complete` | Mark habit as completed |
| DELETE | `/api/habits/{id}/complete` | Remove completion |
| GET | `/api/habits/{id}/stats` | View habit statistics |

### Example: Create a Habit

```bash
curl -X POST http://localhost:8080/api/habits \
-H "Content-Type: application/json" \
-d '{"name":"Drink water","description":"8 glasses a day","frequency":"DAILY"}'
```

### Example: Complete a Habit

```bash
curl -X POST http://localhost:8080/api/habits/1/complete
```

## SonarQube Code Quality Analysis

SonarQube is used to analyze source code and identify bugs, vulnerabilities, code smells, and test coverage.

### Start SonarQube

```bash
docker run -d --name sonarqube \
-p 9000:9000 sonarqube:community
```

Open:

http://localhost:9000

Generate an authentication token from:

My Account → Security → Generate Token.

### Run SonarQube Analysis

```bash
mvn clean verify sonar:sonar \
-Dsonar.host.url=http://localhost:9000 \
-Dsonar.token=YOUR_GENERATED_TOKEN
```

Analysis results are available in the SonarQube dashboard.

## Docker Containerization

The application is packaged into a Docker image using a Dockerfile.

### Build Docker Image

```bash
docker build -t habitapp:latest .
```

### Run Docker Container

```bash
docker run -d -p 8080:8080 --name habitapp habitapp:latest
```

### Docker Security

- Uses Java 21 JRE base image.
- Runs the application as a non-root user.
- Uses a dedicated application user with UID 10001.
- Follows container security best practices.

## Kubernetes Deployment Using Helm

Helm is used to manage Kubernetes resources and application configuration.

### Deploy Application

```bash
helm upgrade --install habitapp ./habitapp \
--namespace habitapp \
--create-namespace
```

### Check Deployment

```bash
kubectl get pods -n habitapp

kubectl get deployments -n habitapp

kubectl get services -n habitapp
```

### Check Resource Usage

```bash
kubectl top pods -n habitapp
```

### View Application Logs

```bash
kubectl logs -f deployment/habitapp -n habitapp
```

## GitOps Deployment Using Argo CD

Argo CD is used to implement GitOps-based continuous deployment.

- Monitors the GitHub repository.
- Detects changes in Kubernetes deployment configurations.
- Synchronizes the desired state from Git with the Kubernetes cluster.
- Maintains application deployment consistency.
- Supports automated synchronization and self-healing.

Argo CD dashboard can be accessed through its configured service or port-forwarding.

## Kubernetes Security Features

The project implements Kubernetes security best practices:

- Non-root container execution.
- Kubernetes security context.
- Kubernetes Secrets for sensitive configuration.
- Resource requests and limits.
- Rolling update deployment strategy.
- Controlled container permissions.

## Monitoring and Verification

Use the following commands to monitor the application:

```bash
kubectl get nodes

kubectl get pods -n habitapp -o wide

kubectl get deployments -n habitapp

kubectl get svc -n habitapp

kubectl top pods -n habitapp
```

## Important Note About Data Storage

This application currently uses in-memory storage through `ConcurrentHashMap`.

- No external database is required.
- Data remains available only while the application process is running.
- Restarting the application clears all stored habits and completion records.
- A database can be integrated in the future by replacing the repository implementation.

## Learning Outcomes

Through this project, I gained practical experience in:

- Building and packaging Java Spring Boot applications.
- Automating CI/CD pipelines using Jenkins.
- Performing static code analysis using SonarQube.
- Containerizing applications using Docker.
- Managing Kubernetes deployments using Helm.
- Implementing GitOps using Argo CD.
- Deploying applications on AWS EC2.
- Implementing Kubernetes security best practices.
- Monitoring Kubernetes workloads and resources.

## Conclusion

This project demonstrates an end-to-end DevOps workflow for a Java Spring Boot application, covering source code management, automated builds, code quality analysis, containerization, Kubernetes orchestration, Helm-based deployment, and GitOps automation with Argo CD.

It provides hands-on experience in implementing modern CI/CD and cloud-native deployment practices.
