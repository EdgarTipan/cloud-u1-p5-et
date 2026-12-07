#Region
variable "region" {
  description = "The AWS region"
  type        = string
  default     = "us-east-1"
}

#Id de la AMI
variable "ami_id" {
  description = "Id de la AMI"
  type        = string
  default     = "ami-0c230065b91270bc6"
}

#Tipo de instancia
variable "tipo_instancia" {
  description = "Tipo de instancia"
  type        = string
  default     = "t2.micro"
}

#Par de llaves
variable "nombre_llave" {
  description = "Nombre del par de llaves"
  type        = string
  default     = "mi-par-claves-elb"
}

#Numero de instancias
variable "cantidad_instancias" {
  description = "Cantidad de instancias a crear"
  type        = number
  default     = 3
}