aws_region = "eu-north-1"

vpc_cidr = "172.16.0.0/16"
vpc_name = "main"
env      = "dev"

route_tables = {
  public = {
    cidr = "0.0.0.0/0"
    type = "public"
  }

  private = {
    cidr = "0.0.0.0/0"
    type = "private"
  }
}

subnets = {
  public1 = {
    cidr = "10.0.1.0/24"
    az   = "us-east-1a"
  }

  public2 = {
    cidr = "10.0.2.0/24"
    az   = "us-east-1b"
  }

  private1 = {
    cidr = "10.0.3.0/24"
    az   = "us-east-1a"
  }

  private2 = {
    cidr = "10.0.4.0/24"
    az   = "us-east-1b"
  }
}
