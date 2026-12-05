package main

import rego.v1

# These rules read the plan as JSON (see scripts/plan-json.sh) and fail the check
# before anything is applied.

module_of(rc) := object.get(rc, "module_address", "")

has_companion(bucket, companion_type) if {
	some rc in input.resource_changes
	rc.type == companion_type
	module_of(rc) == module_of(bucket)
}

deny contains msg if {
	some rc in input.resource_changes
	rc.type == "aws_s3_bucket"
	not has_companion(rc, "aws_s3_bucket_server_side_encryption_configuration")
	msg := sprintf("%s: S3 bucket has no encryption setting", [rc.address])
}

deny contains msg if {
	some rc in input.resource_changes
	rc.type == "aws_s3_bucket"
	not has_companion(rc, "aws_s3_bucket_public_access_block")
	msg := sprintf("%s: S3 bucket has no public access block", [rc.address])
}

deny contains msg if {
	some rc in input.resource_changes
	rc.type == "aws_s3_bucket"
	not has_companion(rc, "aws_s3_bucket_versioning")
	msg := sprintf("%s: S3 bucket has no versioning", [rc.address])
}

open_ports := {80, 443}

deny contains msg if {
	some rc in input.resource_changes
	rc.type == "aws_vpc_security_group_ingress_rule"
	rc.change.after.cidr_ipv4 == "0.0.0.0/0"
	not rc.change.after.from_port in open_ports
	msg := sprintf("%s: opens port %v to the whole internet (only 80 and 443 are allowed)", [rc.address, rc.change.after.from_port])
}

deny contains msg if {
	some rc in input.resource_changes
	rc.type == "aws_kms_key"
	rc.change.after.enable_key_rotation != true
	msg := sprintf("%s: KMS key rotation is off", [rc.address])
}

deny contains msg if {
	some rc in input.resource_changes
	rc.type == "aws_dynamodb_table"
	not rc.change.after.point_in_time_recovery[0].enabled
	msg := sprintf("%s: DynamoDB table has no point-in-time recovery", [rc.address])
}
