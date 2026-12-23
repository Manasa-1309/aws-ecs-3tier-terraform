
Containerised 3-Tier Web App on AWS ECS Fargate

A 3-tier web application deployed in London (eu-west-2) using Terraform, Docker, Amazon ECS Fargate, RDS MySQL, and GitHub Actions.

Architecture

[ GitHub Push ] ──▶ [ GitHub Actions CI ] ──▶ [ Amazon ECR (scanOnPush) ]
│
▼
[ Internet ] ──(Port 80)──▶ [ ALB ] ──(Port 8000)──▶ [ ECS Fargate (Private) ] ──(Port 3306)──▶ [ RDS MySQL (Isolated) ]
What I Built

• 3-Tier Network (infra/): Custom VPC across 2 Availability Zones (eu-west-2a & eu-west-2b) separating the public Load Balancer, private containers, and isolated MySQL database.
• Docker & ECR (app/): Multi-stage python:3.12-slim image running as a non-root user (appuser), stored in a private ECR repository with vulnerability scanning (scanOnPush).
• Security & Monitoring: Chained Security Groups (ALB → ECS → RDS), Zero-SSH container access via AWS Systems Manager , and CloudWatch alarms for 5xx errors and memory usage.
• CI/CD Automation (.github/workflows/): Automated Docker build and push to Amazon ECR on every push to main.
