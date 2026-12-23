# Containerised 3-Tier Web App on AWS ECS Fargate

A 3-tier web architecture deployed in London (`eu-west-2`) using **Terraform**, **Docker**, **Amazon ECS Fargate**, and **RDS MySQL**.

## Project Structure
- `app/` — Python FastAPI application & multi-stage Dockerfile (`python:3.12-slim`, non-root user)
- `infra/` — Modular Terraform files (`1-network.tf`, `2-database.tf`, `3-ecs.tf`, `4-monitoring.tf`)
