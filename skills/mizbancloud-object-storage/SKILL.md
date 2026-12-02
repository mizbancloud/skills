---
name: mizbancloud-object-storage
description: Use for MizbanCloud Object Storage («فضای ابری», S3-compatible) — endpoints and credentials, configuring rclone, AWS CLI, s3cmd, boto3 or Laravel, buckets, presigned URLs, CORS, bucket policy and ACL, versioning, lifecycle, object lock, static website hosting and CDN delivery.
---

# MizbanCloud Object Storage (S3-compatible)

Docs: https://docs.mizbancloud.com/storage/overview · S3 clients: https://docs.mizbancloud.com/storage/s3-clients ·
Panel API: https://docs.mizbancloud.com/api/storage (base `/v1/object-storage`, needs `datacenter_id`).

## Connection settings

| Setting | Value |
|---|---|
| Endpoint, Saba data centre | `https://s3.ir-thr-saba01.mizbanstorage.com` |
| Endpoint, Shahin data centre | `https://s3.ir-thr-sh01.mizbanstorage.com` |
| Region | `us-east-1` |
| Addressing | **path-style** (`force_path_style` / `addressing_style = path`) |
| Signature | V4 |

Each data centre has its own buckets, keys, plan and usage — key and endpoint must belong to the same data centre.
Access keys (primary and secondary, rotatable) come from the panel; API tokens can be limited to chosen buckets.
**Never print or commit the secret key**; put it in the tool's credential store or environment.

```ini
# rclone.conf
[mizban-saba]
type = s3
provider = Other
endpoint = https://s3.ir-thr-saba01.mizbanstorage.com
region = us-east-1
force_path_style = true
access_key_id = <access key>
secret_access_key = <secret key>
```

```sh
# AWS CLI profile
aws configure set region us-east-1 --profile mizban
aws configure set s3.addressing_style path --profile mizban
aws --profile mizban --endpoint-url https://s3.ir-thr-saba01.mizbanstorage.com s3 ls
```

boto3: `boto3.client("s3", endpoint_url=…, region_name="us-east-1", config=Config(signature_version="s3v4", s3={"addressing_style": "path"}))`.
Laravel: `s3` disk with `endpoint`, `region=us-east-1`, `use_path_style_endpoint=true`.

## Features and plans

- Objects are **private by default**; per-object ACL; presigned URLs for download or direct browser upload (PUT),
  valid from 1 hour up to 7 days; CORS per bucket; multipart upload; upload from a URL up to 5 GB; tags.
- Bucket policy from the Economy plan. Versioning and lifecycle (automatic delete) from Business. Object Lock from
  Professional (chosen when the bucket is created). Static website hosting from Economy. CDN delivery from Business;
  edge cache 1 min–30 days, minify, WebP and image resize (`?width=`) from Professional. Custom domain and replication
  from Professional. Firewall per bucket (path, IP, country) on all plans.
- Storage classes: standard (HDD) and fast (SSD), depending on the data centre.
- Billing: pay-as-you-go (per GB-month stored + per GB downloaded, no request fees) or monthly plans with a hard storage
  cap (uploads are refused when full). If the wallet runs out the service is suspended but **files are not deleted**.

## Tools

MCP: `list_buckets` and `get_storage_usage` (both need `datacenter_id`), `api_get` for other reads. The `mizban` CLI has
no storage commands yet — use an S3 client for objects and the panel API for buckets, keys and settings.
Deleting a bucket or objects, making objects public or changing a bucket policy needs the user's explicit approval.

## Recipes worth suggesting

- Backups: `restic -r s3:https://s3.ir-thr-saba01.mizbanstorage.com/<bucket>/server1 backup /etc /var/www`,
  ideally into the data centre that does **not** host the server. Enable versioning (Business+) against accidental deletes.
- Selling files / private videos: keep objects private, generate short presigned links per request.
- Static site: build locally, `aws s3 sync dist/ s3://<bucket>/ --delete`, enable static hosting (Economy+), serve via CDN.
