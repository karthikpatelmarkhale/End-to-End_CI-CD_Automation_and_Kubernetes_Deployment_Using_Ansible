# End-to-End_CI-CD_Automation_and_Kubernetes_Deployment_Using_Ansible

## Project Overview

This project demonstrates an end-to-end DevOps workflow for building, testing, scanning, and deploying a Java application on AWS Kubernetes infrastructure.

The main objective is to automate the application delivery process using Jenkins, Maven, SonarQube, Docker, Trivy, GitHub, Terraform, and Ansible.

Terraform is used for infrastructure provisioning, while Jenkins automates the CI/CD pipeline. Ansible is used for configuration management and deployment automation.

The pipeline also updates the Kubernetes deployment manifest with the latest Docker image tag and pushes the changes back to GitHub.

## Technology Stack

| Category | Tools |
|---|---|
| Cloud Platform | AWS |
| Infrastructure as Code | Terraform |
| Version Control | Git, GitHub |
| CI/CD | Jenkins |
| Build Tool | Maven |
| Programming Language | Java |
| Code Quality | SonarQube |
| Containerization | Docker |
| Image Security Scanning | Trivy |
| Container Orchestration | Kubernetes (EKS) |
| Configuration Management | Ansible |
| Continuous Deployment | Ansible / Kubernetes |
| Automation Scripting | Shell Scripting |

## Project Architecture

The project follows this workflow:

```text
Developer
    |
    v
GitHub Repository
    |
    v
Jenkins Pipeline
    |
    v
Checkout Source Code
    |
    v
Maven Build
    |
    v
SonarQube Code Analysis
    |
    v
Build Docker Image
    |
    v
Trivy Image Scanning
    |
    v
Push Docker Image to Docker Hub
    |
    v
Update Kubernetes Deployment YAML
    |
    v
Push Updated Manifest to GitHub
    |
    v
Ansible
    |
    v
Kubernetes Deployment on AWS EKS
```

## Implementation Steps

### 1. Infrastructure Provisioning Using Terraform

Terraform is used to automate the creation of AWS infrastructure.

- Provision AWS infrastructure using Terraform.
- Configure the required networking and compute resources.
- Prepare the environment for Jenkins and other DevOps tools.
- Set up the infrastructure required for Kubernetes deployment.

Commands:

```bash
terraform init
terraform plan
terraform apply
```

To destroy Terraform-managed resources when they are no longer required:

```bash
terraform destroy
```

### 2. Environment Setup

Install and configure the required DevOps tools:

- Jenkins
- Java
- Maven
- SonarQube
- Docker
- Trivy
- Ansible
- kubectl
- eksctl

Configure the required Jenkins plugins and credentials for GitHub, Docker Hub, SonarQube, and SSH access.

### 3. Source Code Management

The application source code is maintained in GitHub.

Repository:

https://github.com/karthikpatelmarkhale/End-to-End_CI-CD_Automation_and_Kubernetes_Deployment_Using_Ansible.git

Jenkins checks out the latest application code from the main branch.

### 4. Application Build Using Maven

Maven is used to compile the Java application and generate the JAR artifact.

```bash
cd Application
mvn clean package
```

### 5. Code Quality Analysis Using SonarQube

SonarQube analyzes the application source code to identify code quality issues and potential bugs.

Jenkins sends the analysis results to the SonarQube server.

### 6. Docker Image Creation

Docker is used to package the Java application into a container image.

```bash
docker build -t karthikpatelmarkhale/k8s:${BUILD_NUMBER} -f Dockerfile .
```

The Jenkins build number is used as the Docker image tag to identify different application versions.

### 7. Docker Image Scanning Using Trivy

Trivy scans the Docker image for known security vulnerabilities.

```bash
trivy image karthikpatelmarkhale/k8s:${BUILD_NUMBER}
```

This helps identify vulnerabilities before the image is pushed to Docker Hub.

### 8. Push Docker Image to Docker Hub

After successful image scanning, Jenkins authenticates with Docker Hub and pushes the image.

```bash
docker push karthikpatelmarkhale/k8s:${BUILD_NUMBER}
```

### 9. Update Kubernetes Deployment Manifest

Jenkins automatically updates the Docker image tag in the Kubernetes deployment manifest.

Manifest file:

```text
Ansible/k8s_deployment.yaml
```

The updated manifest is committed and pushed to the GitHub repository.

This ensures that the deployment configuration contains the latest application image version.

### 10. Kubernetes Deployment Using Ansible

Ansible is used for configuration management and deployment automation.

The intended deployment workflow is:

- Configure Ansible inventory.
- Establish SSH connectivity to the target environment.
- Execute Ansible playbooks.
- Apply the updated Kubernetes deployment manifest.
- Verify the application deployment and pod status.

Example command:

```bash
ansible-playbook -i inventory Ansible/deploy.yaml
```

*Note: The provided Jenkinsfile currently implements the GitHub manifest update stage. The Ansible deployment stage needs to be integrated separately to complete the automated deployment workflow.*

## Continuous Deployment vs Continuous Delivery

This project covers the concepts of both continuous deployment and continuous delivery.

**Continuous Deployment**

Application changes are automatically deployed to lower environments after successful pipeline execution.

Typical environments:

- LAB
- Sandbox
- Staging
- UAT
- Pre-Production

**Continuous Delivery**

Production deployment follows an approval-based process.

Typical workflow:

1. Create a ServiceNow change request.
2. Schedule a CAB (Change Advisory Board) meeting.
3. Obtain the required approvals.
4. Execute the production deployment using Ansible.
5. Verify application availability.

## Jenkins Pipeline Stages

The Jenkins pipeline automates the following activities:

1. Checkout Code
2. Build JAR
3. SonarQube Scan
4. Build Docker Image
5. Docker Image Scan
6. Push Image to Docker Hub
7. Update Kubernetes Deployment Manifest

## Key Learning Outcomes

- Infrastructure provisioning using Terraform.
- Building CI/CD pipelines using Jenkins.
- Java application building using Maven.
- Code quality analysis using SonarQube.
- Docker image creation and management.
- Container vulnerability scanning using Trivy.
- GitHub integration and automated manifest updates.
- Kubernetes deployment concepts on AWS EKS.
- Configuration management and automation using Ansible.
- Understanding continuous delivery and continuous deployment.
- Managing application versions through Docker image tags.

## Conclusion

This project helped me understand how different DevOps tools work together in a real-world application delivery workflow.

By combining Terraform, Jenkins, Maven, SonarQube, Docker, Trivy, GitHub, Kubernetes, and Ansible, the project demonstrates how infrastructure provisioning, application build automation, security scanning, and deployment processes can be organized into a consistent DevOps workflow.
