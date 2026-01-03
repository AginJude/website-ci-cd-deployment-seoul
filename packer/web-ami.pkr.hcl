packer {
  required_plugins {
    amazon = {
      source  = "github.com/hashicorp/amazon"
      version = ">= 1.0"
    }
  }
}

source "amazon-ebs" "web" {
  region        = "ap-northeast-2"
  instance_type = "t2.micro"
  source_ami    = "ami-0b818a04bc9c2133c" # Amazon Linux 2 Seoul
  ssh_username  = "ec2-user"
  ami_name      = "ha-web-ami-{{timestamp}}"
}

build {
  sources = ["source.amazon-ebs.web"]

  provisioner "shell" {
    inline = [
      "sudo yum update -y",
      "sudo yum install nginx -y",
      "sudo systemctl enable nginx"
    ]
  }

  provisioner "file" {
    source      = "../website-files/"
    destination = "/tmp/website"
  }

  provisioner "shell" {
    inline = [
      "sudo rm -rf /usr/share/nginx/html/*",
      "sudo cp -r /tmp/website/* /usr/share/nginx/html/",
      "sudo systemctl start nginx"
    ]
  }
}

