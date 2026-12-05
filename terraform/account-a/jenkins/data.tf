data "aws_caller_identity" "current" {}

data "terraform_remote_state" "base" {
  backend = "s3"

  config = {
    bucket = "shopops-tfstate-637423405680"
    key    = "shopops/account-a/base/terraform.tfstate"
    region = "us-east-1"
  }
}

data "aws_iam_instance_profile" "jenkins" {
  name = var.instance_profile_name
}

data "aws_key_pair" "jenkins" {
  key_name = var.key_name
}
