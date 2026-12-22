# Task 3: ECR, ECS Fargate and VPC

Verified URL: http://13.206.185.187:3000. It is inactive after the service was scaled to zero and its task stopped. Task IPs change when tasks are recreated.

Two Docker images were built locally for linux/amd64, tested together, pushed to private ECR repositories assignment-backend and assignment-frontend, and deployed by digest. Dockerfiles are included beside each application's source. compose.yaml provides a local container demonstration.

## Architecture

The ECS cluster and service are both named aws-assignment in ap-south-1. One Fargate task runs both containers with 0.25 vCPU, 512 MiB memory, Linux/X86_64, platform 1.4.0 and awsvpc networking. The task uses the existing default VPC and public subnet subnet-060f6338f1584a5e8. An automatically assigned public IPv4 enables ECR pulls and demonstration access without a NAT gateway or load balancer.

The security group permits only public TCP 3000. Express binds 0.0.0.0:3000 and connects to Flask on 127.0.0.1:5000. Containers in a Fargate task share a network namespace. Flask's port 5000 has no public ingress rule. The frontend depends on a healthy backend; a backend health check uses Python urllib.

Both containers run as non-root users. The task execution role can get an ECR token, pull the assignment images and write the assignment log group. The app has no AWS API permissions. CloudWatch log retention is one day. Container Insights and enhanced image scanning were not enabled.

## Build, push and register

From the submission folder, with Docker and AWS CLI installed:

```sh
export AWS_PROFILE=aws-assignment
export AWS_REGION=ap-south-1
AWS_PROJECT_ID=$(aws sts get-caller-identity --query Account --output text)
REGISTRY="$AWS_PROJECT_ID.dkr.ecr.$AWS_REGION.amazonaws.com"
# Create repositories once; the deployed repositories use immutable tags.
aws ecr create-repository --repository-name assignment-backend --image-tag-mutability IMMUTABLE
aws ecr create-repository --repository-name assignment-frontend --image-tag-mutability IMMUTABLE
# Authenticate without printing the registry token.
aws ecr get-login-password | docker login --username AWS --password-stdin "$REGISTRY"
docker build --platform linux/amd64 -t "$REGISTRY/assignment-backend:submission" backend
docker build --platform linux/amd64 -t "$REGISTRY/assignment-frontend:submission" frontend
docker push "$REGISTRY/assignment-backend:submission"
docker push "$REGISTRY/assignment-frontend:submission"
aws ecs register-task-definition --cli-input-json file://deployment/ecs-task-definition.json
```

The included task definition records the exact deployed image digests and execution role. For a different project, replace the registry, digests and executionRoleArn. The full control-plane command transcript is in evidence/aws-commands-and-output.txt. This includes IAM role, log group, cluster, security group and service creation.

```sh
# Existing deployment: restart only when ready for credit-consuming usage.
aws ecs update-service --cluster aws-assignment --service aws-assignment --desired-count 1
# Find the task and its ENI, then its current public address.
aws ecs list-tasks --cluster aws-assignment
aws ecs describe-tasks --cluster aws-assignment --tasks TASK_ARN
aws ec2 describe-network-interfaces --network-interface-ids TASK_ENI
# Verify the current task address, then stop the service.
python3 tests/check_http.py http://TASK_PUBLIC_IP:3000 ecs-fargate
aws ecs update-service --cluster aws-assignment --service aws-assignment --desired-count 0
```

TASK_ARN, TASK_ENI and TASK_PUBLIC_IP are command parameters to replace with current values, not submission omissions. The actual deployed identifiers, URL, responses and final state are recorded in the evidence files.

## Verification and shutdown

Chrome verified the rendered Flask response, ecs-fargate label and refresh button. Three API checks passed with HTTP 200. See evidence/ecs/application.png, backend-response.png, http-verification.json, ECR image metadata, running task/service JSON, VPC subnet, security group and stopped-state records. The service was scaled to zero and the task explicitly stopped to prevent further compute usage.

ECR image storage and any retained logs can still consume credits. No Paid Plan upgrade, NAT gateway, load balancer or Elastic IP was used.
