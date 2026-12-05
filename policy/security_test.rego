package main

import rego.v1

good := {"resource_changes": [
	{"address": "aws_s3_bucket.a", "type": "aws_s3_bucket", "change": {"after": {}}},
	{"address": "aws_s3_bucket_server_side_encryption_configuration.a", "type": "aws_s3_bucket_server_side_encryption_configuration", "change": {"after": {}}},
	{"address": "aws_s3_bucket_public_access_block.a", "type": "aws_s3_bucket_public_access_block", "change": {"after": {}}},
	{"address": "aws_s3_bucket_versioning.a", "type": "aws_s3_bucket_versioning", "change": {"after": {}}},
]}

test_good_plan_passes if {
	count(deny) == 0 with input as good
}

test_unencrypted_bucket_fails if {
	bad := {"resource_changes": [{"address": "aws_s3_bucket.b", "type": "aws_s3_bucket", "change": {"after": {}}}]}
	count(deny) > 0 with input as bad
}

test_ssh_open_to_the_world_fails if {
	bad := {"resource_changes": [{
		"address": "aws_vpc_security_group_ingress_rule.ssh",
		"type": "aws_vpc_security_group_ingress_rule",
		"change": {"after": {"cidr_ipv4": "0.0.0.0/0", "from_port": 22}},
	}]}
	count(deny) > 0 with input as bad
}

test_https_open_to_the_world_passes if {
	ok := {"resource_changes": [{
		"address": "aws_vpc_security_group_ingress_rule.https",
		"type": "aws_vpc_security_group_ingress_rule",
		"change": {"after": {"cidr_ipv4": "0.0.0.0/0", "from_port": 443}},
	}]}
	count(deny) == 0 with input as ok
}
