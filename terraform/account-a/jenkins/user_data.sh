#!/bin/bash
set -euxo pipefail

exec > >(tee /var/log/user-data.log) 2>&1

# Create 2 GB swap
fallocate -l 2G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab

# Update packages
dnf update -y

# Install required tools
dnf install -y git docker jq curl wget java-21-amazon-corretto

# Start Docker
systemctl enable docker
systemctl start docker

# Install kubectl for future use
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
rm -f kubectl

# Install Trivy
rpm --import https://aquasecurity.github.io/trivy-repo/rpm/public.key

cat > /etc/yum.repos.d/trivy.repo <<'TRIVY'
[trivy]
name=Trivy repository
baseurl=https://aquasecurity.github.io/trivy-repo/rpm/releases/$releasever/$basearch/
gpgcheck=1
enabled=1
gpgkey=https://aquasecurity.github.io/trivy-repo/rpm/public.key
TRIVY

dnf install -y trivy

# Install Jenkins repository
wget -O /etc/yum.repos.d/jenkins.repo \
  https://pkg.jenkins.io/redhat-stable/jenkins.repo

rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key

dnf install -y jenkins

# Allow Jenkins to run Docker commands
usermod -aG docker jenkins

# Start Jenkins
systemctl enable jenkins
systemctl start jenkins
