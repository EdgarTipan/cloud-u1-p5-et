provider "aws" {
  region = var.region
}

# SG para EC2
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-security-group-terraform-ec2"               #nombre
  description = "Security group para mi instancia de Terraform" #descripcion
  vpc_id      = "vpc-00a236095923f1d29"                         #ID del
}

# SG para ELB
resource "aws_security_group" "mi-sg-elb" {
  name        = "mi-security-group-terraform-elb"                   #nombre
  description = "Security group para mi load balancer de Terraform" #descripcion
  vpc_id      = "vpc-00a236095923f1d29"                             #ID
}

# Reglas SG Instancias EC2 ---------------

# Entrada SSH
resource "aws_vpc_security_group_ingress_rule" "entrada_ssh_ec2" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = "0.0.0.0/0"
}

# Entrada HTTP desde el ELB
resource "aws_vpc_security_group_ingress_rule" "entrada_http_desde_elb" {
  security_group_id            = aws_security_group.mi-sg-ec2.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.mi-sg-elb.id
}

# Salida a internet
resource "aws_vpc_security_group_egress_rule" "salida_internet_ec2" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}


# Reglas SG ELB ---------------

# Entrada HTTP desde internet
resource "aws_vpc_security_group_ingress_rule" "entrada_http_elb" {
  security_group_id = aws_security_group.mi-sg-elb.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

# Salida HTTP hacia las instancias EC2
resource "aws_vpc_security_group_egress_rule" "salida_http_elb_a_ec2" {
  security_group_id            = aws_security_group.mi-sg-elb.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.mi-sg-ec2.id
}

# Creación de las instancias EC2

resource "aws_instance" "mi_instancia_elb" {
  count                  = var.cantidad_instancias
  ami                    = var.ami_id
  instance_type          = var.tipo_instancia
  key_name               = var.nombre_llave
  vpc_security_group_ids = [aws_security_group.mi-sg-ec2.id]

  tags = {
    Name = "Mi Instancia ELB - ${count.index + 1}"
  }
}
