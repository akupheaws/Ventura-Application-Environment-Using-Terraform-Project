variable "project_name" {
  description = "Project short name used in resource names and tags."
  type        = string
  default     = "ventura"
}

variable "environment" {
  description = "Environment identifier (e.g., dev, test, prod)."
  type        = string
  default     = "dev"
}

variable "region" {
  description = "AWS region to deploy resources into."
  type        = string
  default     = "us-east-1"
}

variable "azs" {
  description = "Two Availability Zones to use (for HA)."
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "ssh_key_name" {
  description = "Existing EC2 key pair name for Linux instances."
  type        = string
}

variable "rdp_key_pair" {
  description = "Existing EC2 key pair name for Windows bastion; falls back to ssh_key_name if null."
  type        = string
  default     = null
}

variable "ami_web" {
  description = "AMI ID for the Web EC2 (CentOS 7 per screenshots)."
  type        = string
}

variable "ami_app" {
  description = "AMI ID for the App EC2 (CentOS 7 per screenshots)."
  type        = string
}

variable "ami_bastion" {
  description = "AMI ID for the Bastion EC2 (Windows Server 2016 per screenshots)."
  type        = string
}

variable "instance_type_web" {
  description = "Instance type for the Web EC2."
  type        = string
  default     = "t2.medium"
}

variable "instance_type_app" {
  description = "Instance type for the App EC2."
  type        = string
  default     = "t2.medium"
}

variable "instance_type_bastion" {
  description = "Instance type for the Bastion EC2."
  type        = string
  default     = "t2.small"
}

variable "web_root_volume_gb" {
  description = "Root EBS volume size (GiB) for the Web EC2."
  type        = number
  default     = 500
}

variable "app_root_volume_gb" {
  description = "Root EBS volume size (GiB) for the App EC2."
  type        = number
  default     = 250
}

variable "bastion_root_volume_gb" {
  description = "Root EBS volume size (GiB) for the Bastion EC2."
  type        = number
  default     = 30
}

variable "db_username" {
  description = "Master username for the RDS MySQL instance."
  type        = string
  default     = "venturaadmin"
}

variable "mgmt_cidr" {
  description = "CIDR allowed to access Bastion (RDP/SSH). Replace with your corporate range."
  type        = string
  default     = "0.0.0.0/0"
}

variable "tags" {
  description = "Common required tags applied to all resources."
  type        = map(string)
  default = {
    application_id            = "dmt468"
    owner                     = "developer-name"
    environment               = "dev"
    budget_code               = "cost-dev"
    patch_group               = "pg-dev"
    compliance_classification = "nist"
    data_classification       = "pii"
    LOB                       = "e-commerce"
    project_manager           = "alexander-dirus"
    project_name              = "ventura-project"
    region                    = "us-east-1"
  }
}
