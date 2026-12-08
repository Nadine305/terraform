resource "aws_route_table" "rt" {
  for_each = var.route_tables
  vpc_id   = aws_vpc.vpc.id
  route {
    cidr_block = each.value.cidr
  
    gateway_id = (
      each.value.type == "public"
      ? aws_internet_gateway.igw.id
      : null
    )

    nat_gateway_id = (
      each.value.type == "private"
      ? aws_nat_gateway.nat.id
      : null
    )

  }

  tags = {
    Name = "${var.env}-${each.key}-rt"
  }
}

resource "aws_route_table_association" "public" {
  for_each = {
    for key, subnet in aws_subnet.subnets :
    key => subnet
    if startswith(key, "public")
  }

  subnet_id      = each.value.id
  route_table_id = aws_route_table.rt["public"].id
}

resource "aws_route_table_association" "private" {
  for_each = {
    for key, subnet in aws_subnet.subnets :
    key => subnet
    if startswith(key, "private")
  }

  subnet_id      = each.value.id
  route_table_id = aws_route_table.rt["private"].id
}