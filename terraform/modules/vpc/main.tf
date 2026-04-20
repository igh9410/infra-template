locals {
  public_subnet_map = length(var.public_subnets) > 0 ? {
    for s in var.public_subnets : s.cidr => {
      cidr = s.cidr
      az   = s.az
      name = s.name
    }
  } : {}

  private_subnet_map = length(var.private_subnets) > 0 ? {
    for s in var.private_subnets : s.cidr => {
      cidr       = s.cidr
      az         = s.az
      enable_nat = s.enable_nat
      name       = s.name
      routes     = s.routes
    }
  } : {}

  # Flatten custom routes for for_each usage
  private_custom_routes = flatten([
    for s_cidr, s in local.private_subnet_map : [
      for r in s.routes : {
        # Create a unique key based on route table and destination
        key   = "${s_cidr}-${coalesce(r.destination_cidr_block, r.destination_ipv6_cidr_block, r.destination_prefix_list_id)}"
        rt_id = aws_route_table.private[s_cidr].id
        route = r
      }
    ]
  ])
}

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.tags, {
    Name = "${var.name}-vpc"
  })
}

resource "aws_vpc_ipv4_cidr_block_association" "this" {
  for_each = toset(var.secondary_cidr_blocks)

  vpc_id     = aws_vpc.this.id
  cidr_block = each.value
}

resource "aws_internet_gateway" "this" {
  count  = length(local.public_subnet_map) > 0 || var.nat_gateway_enabled ? 1 : 0
  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${var.name}-igw"
  })
}

resource "aws_subnet" "public" {
  for_each = local.public_subnet_map

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = true

  tags = merge(var.tags, {
    Name = coalesce(each.value.name, "${var.name}-public-${each.value.az}-${each.value.cidr}")
  })

  depends_on = [aws_vpc_ipv4_cidr_block_association.this]
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${var.name}-public-rt"
  })
}

resource "aws_route" "public_default" {
  count = length(local.public_subnet_map) > 0 ? 1 : 0

  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this[0].id
}

resource "aws_route" "public_custom" {
  for_each = {
    for r in var.public_routes :
    coalesce(r.destination_cidr_block, r.destination_ipv6_cidr_block, r.destination_prefix_list_id) => r
  }

  route_table_id              = aws_route_table.public.id
  destination_cidr_block      = each.value.destination_cidr_block
  destination_ipv6_cidr_block = each.value.destination_ipv6_cidr_block
  destination_prefix_list_id  = each.value.destination_prefix_list_id

  carrier_gateway_id        = each.value.carrier_gateway_id
  core_network_arn          = each.value.core_network_arn
  egress_only_gateway_id    = each.value.egress_only_gateway_id
  gateway_id                = each.value.gateway_id
  nat_gateway_id            = each.value.nat_gateway_id
  local_gateway_id          = each.value.local_gateway_id
  network_interface_id      = each.value.network_interface_id
  transit_gateway_id        = each.value.transit_gateway_id
  vpc_endpoint_id           = each.value.vpc_endpoint_id
  vpc_peering_connection_id = each.value.vpc_peering_connection_id
}

resource "aws_route_table_association" "public" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

resource "aws_subnet" "private" {
  for_each = local.private_subnet_map

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = merge(var.tags, {
    Name = coalesce(each.value.name, "${var.name}-private-${each.value.az}-${each.value.cidr}")
  })

  depends_on = [aws_vpc_ipv4_cidr_block_association.this]
}

resource "aws_nat_gateway" "regional" {
  count = var.nat_gateway_enabled ? 1 : 0

  vpc_id            = aws_vpc.this.id
  availability_mode = "regional" # Only supports regional NAT Gateway in auto mode

  dynamic "availability_zone_address" {
    for_each = var.nat_gateway_manual_addresses
    content {
      availability_zone = availability_zone_address.value.availability_zone
      allocation_ids    = availability_zone_address.value.allocation_ids
    }
  }

  tags = merge(var.tags, { Name = "${var.name}-nat-regional" })

  depends_on = [aws_internet_gateway.this]
}

resource "aws_route_table" "private" {
  for_each = local.private_subnet_map
  vpc_id   = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${var.name}-private-rt-${each.value.az}-${each.value.cidr}"
  })
}

resource "aws_route" "private_default" {
  for_each = {
    for k, v in local.private_subnet_map : k => v
    if v.enable_nat && var.nat_gateway_enabled
  }

  route_table_id         = aws_route_table.private[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.regional[0].id
}

resource "aws_route" "private_custom" {
  for_each = { for r in local.private_custom_routes : r.key => r }

  route_table_id              = each.value.rt_id
  destination_cidr_block      = each.value.route.destination_cidr_block
  destination_ipv6_cidr_block = each.value.route.destination_ipv6_cidr_block
  destination_prefix_list_id  = each.value.route.destination_prefix_list_id

  carrier_gateway_id        = each.value.route.carrier_gateway_id
  core_network_arn          = each.value.route.core_network_arn
  egress_only_gateway_id    = each.value.route.egress_only_gateway_id
  gateway_id                = each.value.route.gateway_id
  nat_gateway_id            = each.value.route.nat_gateway_id
  local_gateway_id          = each.value.route.local_gateway_id
  network_interface_id      = each.value.route.network_interface_id
  transit_gateway_id        = each.value.route.transit_gateway_id
  vpc_endpoint_id           = each.value.route.vpc_endpoint_id
  vpc_peering_connection_id = each.value.route.vpc_peering_connection_id
}

resource "aws_route_table_association" "private" {
  for_each       = local.private_subnet_map
  subnet_id      = aws_subnet.private[each.key].id
  route_table_id = aws_route_table.private[each.key].id
}
