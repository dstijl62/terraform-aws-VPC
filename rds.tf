
# Tạo DB Subnet Group

resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "db-subnet-group"
  subnet_ids = [
    aws_subnet.private1.id,
    aws_subnet.private2.id
  ]

  tags = {
    Name = "db-subnet-group"
  }
}

# Tạo Security Group

resource "aws_security_group" "rds_sg" {
  name        = "rds-sg"
  description = "Security group for RDS"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "MySQL from EC2"
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    security_groups = [
      aws_security_group.web_sg.id
    ]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "rds-sg"
  }
}

# Tạo RDS Multi‑AZ (HA) - MySQL 8.0

resource "aws_db_instance" "rds" {
  identifier              = "mydb"
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"

  allocated_storage       = 20
  storage_type            = "gp3"

  username                = "admin"
  password                = "123456"
  db_subnet_group_name    = aws_db_subnet_group.db_subnet_group.name

  vpc_security_group_ids  = [aws_security_group.rds_sg.id]

  multi_az                = true
  publicly_accessible     = false
  skip_final_snapshot     = true

  tags = {
    Name = "my-rds"
  }
}
