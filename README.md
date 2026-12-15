# Highly Available AWS Three-Tier Architecture

![AWS](https://img.shields.io/badge/AWS-Cloud-orange)
![Terraform](https://img.shields.io/badge/Terraform-IaC-purple)
![Docker](https://img.shields.io/badge/Docker-Containerization-blue)
![Python](https://img.shields.io/badge/Python-Flask-green)
![Ansible](https://img.shields.io/badge/Ansible-Automation-red)

## Project Overview

A cloud infrastructure and DevOps portfolio project designed
to demonstrate a secure, scalable, multi-AZ AWS three-tier
architecture using Infrastructure as Code, containerization,
automation, monitoring and continuous integration.

## Architecture

```mermaid
flowchart TD
    U[Internet Users] --> ALB[Application Load Balancer]

    subgraph AWS[AWS VPC - Mumbai Region]
        subgraph Public[Public Subnets]
            ALB
            N1[NAT Gateway A]
            N2[NAT Gateway B]
        end

        subgraph Application[Private Application Subnets]
            E1[EC2 - Docker - AZ A]
            E2[EC2 - Docker - AZ B]
            ASG[Auto Scaling Group]
        end

        subgraph Database[Isolated Database Subnets]
            DB1[RDS MySQL Primary]
            DB2[RDS MySQL Standby]
        end

        ALB --> E1
        ALB --> E2
        ASG -.-> E1
        ASG -.-> E2
        E1 --> DB1
        E2 --> DB1
        DB1 -. Replication .-> DB2
        E1 --> N1
        E2 --> N2
    end

    ALB -. Metrics .-> CW[CloudWatch]
    CW --> SNS[SNS Alerts]
    G[GitHub Actions] --> CI[Docker Build and Testing]
```

## Technologies Used

- AWS: VPC, EC2, ALB, ASG, RDS, IAM, SSM, SNS, CloudWatch
- Terraform: Infrastructure as Code
- Docker: Application containerization
- Python Flask: Backend application
- SQLite and MySQL: Database configuration
- Ansible: Server configuration
- GitHub Actions: Continuous integration
- Linux: Automated server initialization

## Key Features

- Six subnets distributed across two Availability Zones
- Public, private and isolated network layers
- Security group-based traffic restrictions
- Multi-AZ RDS architecture configuration
- Auto Scaling with CPU-based scaling policies
- Containerized employee management application
- Automated Docker build and health checks
- Runtime database credential retrieval design
- CloudWatch alarms and SNS notification configuration
- Cost protection through Terraform feature flags

## Implementation Results

- Successfully provisioned 35 AWS network resources.
- Removed six NAT-related resources for cost optimization.
- Developed and locally tested the Flask application.
- Successfully built and tested the Docker container
  through GitHub Actions.
- Resolved a container startup readiness issue in CI.
- Successful CI execution completed in 28 seconds.
- Passed two Terraform mock tests with 12 assertions.

## Run Application Locally

```bash
cd application
python -m venv .venv
pip install -r requirements.txt
python app.py
```

Activate the virtual environment before installing dependencies.

Open http://127.0.0.1:5000

## Infrastructure Validation

```bash
cd terraform
terraform init
terraform fmt -recursive
terraform validate
terraform test
terraform plan
```

## Cost Protection

Paid resources are disabled by default:

- enable_nat_gateway = false
- enable_rds = false
- enable_compute = false
- enable_monitoring = false

Review AWS pricing before enabling these resources.

## Testing and Deployment Scope

The AWS networking layer was deployed and verified.
The application was tested locally and container testing
was completed through GitHub Actions.

RDS, EC2, ALB, Auto Scaling, monitoring and Ansible
are configured but have not been fully integration-tested
on live AWS infrastructure.

Actual application failover and continuous deployment
remain future enhancements.

This project is a learning environment and is not
production-ready.

## Author

Dhinakaran S P

AWS Cloud and DevOps Portfolio Project

## License

MIT License

