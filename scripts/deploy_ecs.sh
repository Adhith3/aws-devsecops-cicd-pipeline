
#!/bin/bash
set -e

AWS_ACCOUNT_ID="${AWS_ACCOUNT_ID:?AWS_ACCOUNT_ID is not set}"
REGION="${AWS_DEFAULT_REGION:?AWS_DEFAULT_REGION is not set}"
ECR_REPOSITORY="${ECR_REPOSITORY:?ECR_REPOSITORY is not set}"
BITBUCKET_COMMIT="${BITBUCKET_COMMIT:?BITBUCKET_COMMIT is not set}"

CLUSTER="devsecops-ecs-lab"
SERVICE="aws-devsecops-lab-service"

REGISTRY="${AWS_ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"
IMAGE_URI="${REGISTRY}/${ECR_REPOSITORY}:${BITBUCKET_COMMIT}"

export IMAGE_URI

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

containers = task["containerDefinitions"]

if len(containers) != 1:
    raise SystemExit("Expected exactly one container; found " + str(len(containers)))

print("Updating container:", containers[0]["name"])
containers[0]["image"] = os.environ["IMAGE_URI"]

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
