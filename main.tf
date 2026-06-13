# Terraform ko bataya ja raha hai ki AWS provider use karna hai
terraform {
  required_providers {

    # AWS provider configuration
    aws = {
      source  = "hashicorp/aws"  # Provider kaha se download hoga
      version = "6.49.0"         # Provider ka version
    }
  }
}

# AWS account se connect karne ke liye provider block
provider "aws" {

  # Mumbai Region
  region = "ap-south-1"
}

locals {

  # users.yaml file read karo
  # yamldecode() YAML ko Terraform object me convert karta hai
  #
  # Example:
  # users:
  #   - username: john
  #     roles:
  #       - AmazonS3ReadOnlyAccess
  #       - AmazonEC2ReadOnlyAccess
  #
  # Result:
  # local.user_data me users ki list aa jayegi
  user_data = yamldecode(file("./users.yaml")).users


  # Har user ke har role ko alag object me convert karo
  #
  # Example:
  # john -> S3
  # john -> EC2
  # alice -> Lambda
  #
  # flatten() nested list ko single list bana deta hai
  user_roll_pair = flatten([

    # Har user ke liye loop
    for user in local.user_data : [

      # User ke roles par loop
      for role in user.roles : {

        # Username store karo
        username = user.username

        # Role store karo
        role = role
      }
    ]
  ])
}

# Output dekhne ke liye
output "output" {

  # Terraform plan/apply me ye list show hogi
  value = local.user_roll_pair
}

#################################################
# IAM USER CREATION
#################################################

resource "aws_iam_user" "users" {

  # Sab usernames ki set banao
  #
  # Example:
  # ["john","alice"]
  #
  # Terraform do IAM users create karega
  for_each = toset(local.user_data[*].username)

  # User ka naam
  name = each.value
}

#################################################
# IAM LOGIN PROFILE
#################################################

resource "aws_iam_user_login_profile" "profile" {

  # Har IAM user ke liye login profile create karo
  for_each = aws_iam_user.users

  # User ka naam
  user = each.value.name

  # Random password length
  password_length = 12

  lifecycle {

    # In changes ko Terraform ignore karega
    ignore_changes = [
      password_length,
      password_reset_required,
      pgp_key,
    ]
  }
}

#################################################
# POLICY ATTACHMENT
#################################################

resource "aws_iam_user_policy_attachment" "main" {

  # Unique key banana zaroori hai
  #
  # Example:
  # john-AmazonS3ReadOnlyAccess
  # john-AmazonEC2ReadOnlyAccess
  #
  # alice-AWSLambda_FullAccess
  #
  # Har key ke against pair object store hoga
  for_each = {

    for pair in local.user_roll_pair :

    "${pair.username}-${pair.role}" => pair
  }

  #################################################
  # USER
  #################################################

  # User lookup karo
  #
  # Example:
  # aws_iam_user.users["john"]
  #
  # uska name nikalo
  user = aws_iam_user.users[each.value.username].name


  #################################################
  # POLICY
  #################################################

  # Policy ARN dynamically banao
  #
  # Example:
  # role = AmazonS3ReadOnlyAccess
  #
  # ARN:
  # arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess
  #
  policy_arn = "arn:aws:iam::aws:policy/${each.value.role}"
}