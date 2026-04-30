aws_region := "us-east-2"

[group('aws')]
create-bucket name:
    #!/bin/bash
    set -euo pipefail
    salt="$(whoami)-$(date +%s)-$RANDOM"
    hash="$(printf '%s' "$salt" | sha256sum | cut -c1-12)"
    bucket=$(
      printf "{{ name }}-%s" $hash \
        | tr '[:upper:]' '[:lower:]' \
        | tr -cd 'a-z0-9-\n' \
        | sed -E 's/-+/-/g; s/^-+|-+$//g'
    )
    aws s3api create-bucket --bucket $bucket --region {{ aws_region }} --profile personal --create-bucket-configuration LocationConstraint={{ aws_region }}
    echo "Bucket \"$bucket\" created"

[group('aws')]
show-mfa:
    @aws iam list-mfa-devices --profile personal
