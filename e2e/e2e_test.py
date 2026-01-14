#!/usr/bin/env python3
import os
import sys

import boto3
import redis


def get_auth_token(secret_arn: str, region: str) -> str:
    client = boto3.client("secretsmanager", region_name=region)
    response = client.get_secret_value(SecretId=secret_arn)
    return response["SecretString"]


def test_redis_connection(host: str, port: int, password: str) -> bool:
    client = redis.Redis(
        host=host,
        port=port,
        password=password,
        ssl=True,
        ssl_cert_reqs=None,
        decode_responses=True,
    )

    print("[1/3] Testing PING...")
    pong = client.ping()
    if not pong:
        print("FAIL: PING did not return True")
        return False
    print("PASS: PING returned True")

    print("[2/3] Testing SET...")
    client.set("e2e_test_key", "hello_from_e2e")
    print("PASS: SET e2e_test_key")

    print("[3/3] Testing GET...")
    value = client.get("e2e_test_key")
    if value != "hello_from_e2e":
        print(f"FAIL: GET returned {value!r}, expected 'hello_from_e2e'")
        return False
    print("PASS: GET returned expected value")

    client.delete("e2e_test_key")
    return True


def main() -> int:
    region = os.environ.get("AWS_REGION", "eu-west-2")
    endpoint = os.environ.get("REDIS_ENDPOINT")
    port = int(os.environ.get("REDIS_PORT", "6379"))
    secret_arn = os.environ.get("SECRET_ARN")

    if not endpoint:
        print("ERROR: REDIS_ENDPOINT environment variable required")
        return 1
    if not secret_arn:
        print("ERROR: SECRET_ARN environment variable required")
        return 1

    print(f"Region: {region}")
    print(f"Endpoint: {endpoint}:{port}")
    print(f"Secret ARN: {secret_arn}")
    print()

    print("Fetching AUTH token from Secrets Manager...")
    try:
        password = get_auth_token(secret_arn, region)
        print("PASS: Retrieved AUTH token")
    except Exception as e:
        print(f"FAIL: Could not retrieve secret: {e}")
        return 1

    print()
    print("Testing Redis operations...")
    try:
        success = test_redis_connection(endpoint, port, password)
    except Exception as e:
        print(f"FAIL: Redis connection error: {e}")
        return 1

    print()
    if success:
        print("=" * 40)
        print("E2E TEST PASSED")
        print("=" * 40)
        return 0
    else:
        print("=" * 40)
        print("E2E TEST FAILED")
        print("=" * 40)
        return 1


if __name__ == "__main__":
    sys.exit(main())
