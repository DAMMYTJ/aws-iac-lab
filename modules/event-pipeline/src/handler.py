import json
import os
import time

import boto3

table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])


def handler(event, context):
    # SQS hands over a batch of messages. Each one is saved as a row in the table.
    for record in event["Records"]:
        body = json.loads(record["body"])
        table.put_item(
            Item={
                "id": record["messageId"],
                "received_at": int(time.time()),
                "payload": body,
            }
        )
    return {"saved": len(event["Records"])}
