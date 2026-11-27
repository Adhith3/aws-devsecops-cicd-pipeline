
#!/bin/bash
set -e

REGION="ap-southeast-2"
CLUSTER="devsecops-ecs-lab"
SERVICE="aws-devsecops-lab-service"
TASK_FAMILY="aws-devsecops-lab"
CONTAINER_NAME="Main"

IMAGE_URI="480214343740.dkr.ecr.${REGION}.amazonaws.com/aws-devsecops-lab:${BITBUCKET_COMMIT}"

export CONTAINER_NAME IMAGE_URI

echo "STEP 14: Finding current ECS task definition"

CURRENT_TASK_DEFINITION=$(aws ecs describe-services \
  --cluster "${CLUSTER}" \
  --services "${SERVICE}" \
  --query 'services[0].taskDefinition' \
  --output text)

echo "Current task definition: ${CURRENT_TASK_DEFINITION}"

echo "STEP 15: Retrieving current task definition configuration"

aws ecs describe-task-definition \
  --task-definition "${CURRENT_TASK_DEFINITION}" \
  --query taskDefinition \
  --output json > current-task-definition.json

echo "STEP 16: Updating container image"

python3 -c '
import json
import os

with open("current-task-definition.json") as f:
    task = json.load(f)

container_name = os.environ["CONTAINER_NAME"]
image_uri = os.environ["IMAGE_URI"]

matches = [c for c in task["containerDefinitions"] if c["name"] == container_name]
if len(matches) != 1:
    raise SystemExit("Expected exactly one container named " + container_name)

matches[0]["image"] = image_uri

for field in (
    "taskDefinitionArn", "revision", "status", "requiresAttributes",
    "compatibilities", "registeredAt", "registeredBy", "deregisteredAt"
):
    task.pop(field, None)

with open("new-task-definition.json", "w") as f:
    json.dump(task, f)
'

echo "STEP 17: Registering new ECS task definition"

NEW_TASK_DEFINITION=$(aws ecs register-task-definition \
  --cli-input-json file://new-task-definition.json \
  --query taskDefinition.taskDefinitionArn \
  --output text)

echo "Registered: ${NEW_TASK_DEFINITION}"

echo "STEP 18: Updating ECS service"

aws ecs update-service \
  --cluster "${CLUSTER}" \
  --service "${SERVICE}" \
  --task-definition "${NEW_TASK_DEFINITION}"

echo "STEP 19: Waiting for ECS service stability"

aws ecs wait services-stable \
  --cluster "${CLUSTER}" \
  --services "${SERVICE}"

echo "ECS deployment completed successfully"
