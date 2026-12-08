variable "env" {
  description = "Environment name"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
}

variable "vpc_name" {
  type = string

}

variable "subnets" {
  type = map(object({
    cidr = string
    az   = string
  }))
}

variable "route_tables" {
  type = map(object({
    cidr = string
    type = string
  }))
}
