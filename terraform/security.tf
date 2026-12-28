#tfsec:ignore:aws-ec2-no-public-egress-sgr:Public HTTP/HTTPS egress is required for package updates.
resource "aws_security_group" "bastion" {
  name        = "linux-infrastructure-bastion"
  description = "Bastion access"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH from management IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.mgmt_cidr]
  }

  egress {
    description      = "Private network traffic"
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["10.30.0.0/16"]
    ipv6_cidr_blocks = ["fd30:30::/48"]
  }

  egress {
    description = "HTTPS for package updates"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTP for package updates"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "linux-infrastructure-bastion"
  }
}

#tfsec:ignore:aws-ec2-no-public-ingress-sgr:Public HTTPS is required for the web application.
#tfsec:ignore:aws-ec2-no-public-egress-sgr:Public HTTP/HTTPS egress is required for package updates.
resource "aws_security_group" "app" {
  name        = "linux-infrastructure-app"
  description = "Web server access"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTPS from IPv4 internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }



  ingress {
    description     = "SSH from bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  egress {
    description      = "Private network traffic"
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["10.30.0.0/16"]
    ipv6_cidr_blocks = ["fd30:30::/48"]
  }

  egress {
    description = "HTTPS for package updates"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTP for package updates"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "linux-infrastructure-app"
  }
}

resource "aws_security_group" "db" {
  name        = "linux-infrastructure-db"
  description = "Database access"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "SSH from bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  ingress {
    description     = "PostgreSQL from app"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  egress {
    description      = "Send logs to collector"
    from_port        = 6514
    to_port          = 6514
    protocol         = "tcp"
    cidr_blocks      = ["10.30.2.20/32"]
    ipv6_cidr_blocks = ["fd30:30:1:0::20/128"]
  }

  egress {
    description      = "Send database backups to logs server"
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    cidr_blocks      = ["10.30.2.20/32"]
    ipv6_cidr_blocks = ["fd30:30:1:0::20/128"]
  }

  tags = {
    Name = "linux-infrastructure-db"
  }
}

resource "aws_security_group" "logs" {
  name        = "linux-infrastructure-logs"
  description = "Log collector access"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "SSH from bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  ingress {
    description     = "Log ingestion from bastion"
    from_port       = 6514
    to_port         = 6514
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  ingress {
    description     = "Log ingestion from app"
    from_port       = 6514
    to_port         = 6514
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  ingress {
    description     = "Log ingestion from db"
    from_port       = 6514
    to_port         = 6514
    protocol        = "tcp"
    security_groups = [aws_security_group.db.id]
  }

  ingress {
    description     = "SFTP database backups from db"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.db.id]
  }

  egress {
    description      = "Private network traffic only"
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["10.30.0.0/16"]
    ipv6_cidr_blocks = ["fd30:30::/48"]
  }

  tags = {
    Name = "linux-infrastructure-logs"
  }
}
