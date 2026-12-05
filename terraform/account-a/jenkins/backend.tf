terraform {
  required_version = ">= 1.11.0"

  backend "s3" {
    bucket       = "shopops-tfstate-637423405680"
    key          = "shopops/account-a/jenkins/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
