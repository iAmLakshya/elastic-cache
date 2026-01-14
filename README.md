# Terraform ElastiCache

Production-ready Terraform setup for AWS ElastiCache (Redis) demonstrating bootstrap pattern, modular architecture, and secure secrets management.

## Architecture

**Bootstrap** (local state) creates the S3 bucket for state storage and outputs the IAM policy for Terraform permissions.

**Main Infrastructure** (remote state) uses the bootstrap bucket and deploys:
- Security Group for Redis access
- Secrets Manager secret with auto-generated AUTH token
- ElastiCache Redis replication group

Applications retrieve the AUTH token from Secrets Manager to connect to Redis.

## Prerequisites

- Terraform >= 1.10
- AWS CLI configured with credentials
- AWS account with appropriate permissions

## Quick Start

### 1. Bootstrap (First Time Only)

The bootstrap creates the S3 bucket for Terraform state:

```bash
cd terraform/environments/dev/bootstrap

cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

terraform init
terraform apply
```

Save the `bucket_name` output for the next step.

### 2. Configure Backend

Create `backend.conf` in `terraform/environments/dev/main/`:

```hcl
bucket = "<bucket_name from bootstrap output>"
```

### 3. Deploy Main Infrastructure

```bash
cd terraform/environments/dev/main

cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

terraform init -backend-config=backend.conf
terraform apply
```

## Directory Structure

```
terraform/
├── environments/
│   └── dev/
│       ├── bootstrap/     # State storage (local state)
│       │   └── main.tf    # Bootstrap module instantiation
│       └── main/          # Main infrastructure (remote state)
│           ├── main.tf    # Module orchestration
│           ├── variables.tf
│           ├── outputs.tf
│           └── versions.tf
└── modules/
    ├── bootstrap/         # S3 bucket, IAM policy document
    ├── security-group/    # VPC security group for Redis
    ├── secrets/           # Secrets Manager + random password
    └── elasticache/       # ElastiCache Redis cluster
```

## Modules

### bootstrap

Creates S3 bucket for Terraform state with versioning and encryption. Outputs IAM policy JSON for least-privilege Terraform execution.

| Output | Description |
|--------|-------------|
| `bucket_name` | S3 bucket name for backend configuration |
| `bucket_arn` | S3 bucket ARN |
| `bucket_region` | Bucket region |
| `terraform_policy_json` | IAM policy JSON for Terraform permissions |

### security-group

Creates a security group in the default VPC with Redis ingress rules (port 6379).

| Output | Description |
|--------|-------------|
| `security_group_id` | Security group ID |
| `vpc_id` | Default VPC ID |

### secrets

Generates a random password and stores it in AWS Secrets Manager for Redis AUTH.

| Output | Description |
|--------|-------------|
| `secret_arn` | Secret ARN for IAM policies |
| `secret_id` | Secret ID for ElastiCache reference |
| `password` | Password value (sensitive) |

### elasticache

Creates an ElastiCache Redis replication group with AUTH token and transit encryption.

| Output | Description |
|--------|-------------|
| `endpoint` | Primary endpoint address |
| `port` | Redis port (6379) |

## Main Outputs

After deploying `environments/dev/main`:

```bash
terraform output
```

| Output | Description |
|--------|-------------|
| `redis_endpoint` | Primary endpoint for connecting to Redis |
| `redis_port` | Port number (6379) |
| `redis_auth_secret_arn` | Secret ARN to retrieve AUTH token |
| `redis_security_group_id` | Security group ID |
| `vpc_id` | VPC ID where resources are deployed |

## Connecting to Redis

Applications should:
1. Retrieve the AUTH token from Secrets Manager using `redis_auth_secret_arn`
2. Connect to `redis_endpoint:redis_port` with TLS enabled
3. Authenticate using the retrieved token

Example with AWS SDK:
```python
import boto3
import redis

secrets = boto3.client('secretsmanager')
secret = secrets.get_secret_value(SecretId='<redis_auth_secret_arn>')

client = redis.Redis(
    host='<redis_endpoint>',
    port=6379,
    password=secret['SecretString'],
    ssl=True
)
```

## E2E Testing

Validate the deployed infrastructure with the included test script.

### Get Terraform Outputs

```bash
cd terraform/environments/dev/main
terraform output -json > outputs.json
```

### Set Environment Variables

```bash
export AWS_REGION="eu-west-2"
export REDIS_ENDPOINT=$(jq -r '.redis_endpoint.value' outputs.json)
export REDIS_PORT=$(jq -r '.redis_port.value' outputs.json)
export SECRET_ARN=$(jq -r '.redis_auth_secret_arn.value' outputs.json)
```

### Run the Test

```bash
cd e2e
pip install -r requirements.txt
python3 e2e_test.py
```

### Expected Output

```
Region: eu-west-2
Endpoint: master.dev-redis.xxx.euw2.cache.amazonaws.com:6379
Secret ARN: arn:aws:secretsmanager:eu-west-2:xxx:secret:dev-redis-auth-xxx

Fetching AUTH token from Secrets Manager...
PASS: Retrieved AUTH token

Testing Redis operations...
[1/3] Testing PING...
PASS: PING returned True
[2/3] Testing SET...
PASS: SET e2e_test_key
[3/3] Testing GET...
PASS: GET returned expected value

========================================
E2E TEST PASSED
========================================
```

## AWS Account Setup

See [docs/AWS_SETUP.md](docs/AWS_SETUP.md) for detailed instructions on:
- Creating an IAM user for Terraform
- Configuring minimum required permissions
- Setting up environment variables
