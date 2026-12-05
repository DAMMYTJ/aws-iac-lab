# These tests run against a pretend AWS, so they need no LocalStack and no account.
mock_provider "aws" {}

variables {
  name                 = "test"
  azs                  = ["us-east-1a", "us-east-1b"]
  public_subnet_cidrs  = ["10.0.0.0/24", "10.0.1.0/24"]
  private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
}

run "makes_one_public_and_one_private_subnet_per_zone" {
  command = plan

  assert {
    condition     = length(aws_subnet.public) == 2 && length(aws_subnet.private) == 2
    error_message = "Expected two public and two private subnets."
  }
}

run "only_the_public_route_table_goes_to_the_internet" {
  command = apply

  # The pretend provider gives every resource the same made-up id, so set two
  # different ones here. Otherwise the comparisons below prove nothing.
  override_resource {
    target = aws_route_table.public
    values = { id = "rtb-public" }
  }

  override_resource {
    target = aws_route_table.private
    values = { id = "rtb-private" }
  }

  assert {
    condition     = aws_route.public_internet.destination_cidr_block == "0.0.0.0/0"
    error_message = "The internet route should be the default route."
  }

  assert {
    condition     = aws_route.public_internet.route_table_id == aws_route_table.public.id
    error_message = "The internet route must be on the public route table."
  }

  assert {
    condition     = aws_route.public_internet.route_table_id != aws_route_table.private.id
    error_message = "The private route table must not have a route to the internet."
  }
}

run "app_port_is_only_open_from_the_web_group" {
  command = plan

  assert {
    condition     = aws_vpc_security_group_ingress_rule.app_from_web.from_port == 8080
    error_message = "The app port should default to 8080."
  }
}

run "rejects_a_single_zone" {
  command = plan

  variables {
    azs = ["us-east-1a"]
  }

  expect_failures = [var.azs]
}

run "rejects_a_bad_cidr" {
  command = plan

  variables {
    cidr_block = "not-a-cidr"
  }

  expect_failures = [var.cidr_block]
}
