# AWS IAM User Management Automation using Terraform

## Project Overview

This project automates AWS IAM user creation and policy assignment using Terraform and YAML configuration files.

Instead of manually creating IAM users and attaching permissions in the AWS Console, user details and roles are defined in a YAML file and Terraform automatically provisions the required resources.

## Features

- Create multiple IAM users dynamically
- Read user information from a YAML file
- Generate IAM login profiles
- Attach IAM policies based on assigned roles
- Use Infrastructure as Code (IaC) principles
- Automate IAM management with Terraform

## Technologies Used

- Terraform
- AWS IAM
- YAML
- HCL (HashiCorp Configuration Language)

## Project Structure

├── main.tf
├── users.yaml
└── README.md
## Author
Rushikesh Pawar
