variable "db_password" {
  description = "RDS MySQL master password (min 8 characters)"
  type        = string
  sensitive   = true
}

# --- SECURITY GROUPS (Chained Least-Privilege Firewalls) ---
resource "aws_security_group" "alb" {
  name        = "alb-sg"
  description = "Allow HTTP Port 80 from internet"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "ecs" {
  name        = "ecs-sg"
  description = "Allow Port 8000 ONLY from ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port       = 8000
    to_port         = 8000
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "rds" {
  name        = "rds-sg"
  description = "Allow MySQL Port 3306 ONLY from ECS containers"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs.id]
  }
}

# --- RDS MYSQL DATABASE (Tier 3: Isolated Subnets) ---
resource "aws_db_subnet_group" "db" {
  name       = "isolated-mysql-subnets"
  subnet_ids = aws_subnet.isolated_db[*].id
}

resource "aws_db_instance" "mysql" {
  identifier             = "three-tier-mysql"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t4g.micro"
  allocated_storage      = 20
  db_name                = "tasksdb"
  username               = "dbadmin"
  password               = var.db_password
  db_subnet_group_name   = aws_db_subnet_group.db.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false
  skip_final_snapshot    = true
}
