terraform {
  required_providers {
    aws = {
      version = "6.2.0"
      source  = "hashicorp/aws"
    }
  }
  backend "s3" {
    bucket       = "group-2-assignment-akuphe"
    key          = "assignment/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }

}