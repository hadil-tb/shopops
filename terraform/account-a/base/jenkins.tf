# Ressources Jenkins déjà créées : Terraform les suit (pour le destroy)
# mais ne les modifie pas.
resource "aws_security_group" "jenkins" {
  name        = "shopops-jenkins-sg"
  description = "Security group for ShopOps Jenkins"
  vpc_id      = aws_vpc.main.id

  lifecycle {
    ignore_changes = all
  }
}

resource "aws_instance" "jenkins" {
  ami           = "ami-000d209a4fc9822c4"
  instance_type = "t3.small"

  lifecycle {
    ignore_changes = all
  }
}

output "jenkins_url" {
  value = "http://${aws_instance.jenkins.public_ip}:8080"
}
