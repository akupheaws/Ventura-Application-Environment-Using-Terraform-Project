
data "aws_ssm_parameter" "rds-password-parameter-data" {
  name = "rds-password-parameter"
}