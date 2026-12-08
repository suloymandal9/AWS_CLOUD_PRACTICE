# Task-029: Amazon S3 Storage Classes and Lifecycle Rules

## 1. Objective

Create an Amazon S3 bucket, upload objects using different storage classes, and configure lifecycle rules to automatically transition objects to lower-cost storage classes as they age.

## 2. AWS Services Used

- **Amazon S3:** Object storage service used to store files.
- **S3 Storage Classes:** Different storage options based on access frequency and retrieval requirements.
- **S3 Lifecycle Rules:** Automatically transition or expire objects based on predefined rules.

## 3. Environment Details

| Configuration | Value |
|---|---|
| AWS Service | Amazon S3 |
| Bucket Name | `suloy-s3` |
| Bucket Type | General Purpose |
| Region | US East (N. Virginia) – `us-east-1` |
| Encryption | Default bucket encryption |
| Public Access | Blocked |

## 4. Practical Implementation

### Step 1: Create an S3 Bucket

1. Open the AWS Management Console.
2. Search for Amazon S3.
3. Click **Create bucket**.
4. Enter the bucket name `suloy-s3`.
5. Select the AWS region.
6. Keep Block Public Access enabled.
7. Keep the default encryption settings.
8. Click **Create bucket**.

### Step 2: Upload Objects Using Different Storage Classes

1. Open the `suloy-s3` bucket.
2. Navigate to the **Objects** tab.
3. Click **Upload**.
4. Select the files to upload.
5. Open the Properties section during upload.
6. Select the required storage class.
7. Click **Upload**.

Storage classes covered:

| Storage Class | Purpose |
|---|---|
| S3 Standard | Frequently accessed data |
| S3 Intelligent-Tiering | Data with changing or unpredictable access patterns |
| S3 Standard-IA | Infrequently accessed data |
| S3 One Zone-IA | Infrequently accessed, re-creatable data stored in one Availability Zone |
| S3 Glacier Instant Retrieval | Archive data requiring milliseconds retrieval |
| S3 Glacier Flexible Retrieval | Archive data with flexible retrieval times |
| S3 Glacier Deep Archive | Long-term archival data |

**Note:** S3 Express One Zone is designed for directory buckets and is not an object storage class available for this general-purpose bucket.

### Step 3: Create a Lifecycle Rule

1. Open the `suloy-s3` bucket.
2. Navigate to the **Management** tab.
3. Find the **Lifecycle rules** section.
4. Click **Create lifecycle rule**.
5. Enter the rule name:

   `Task029-Storage-Lifecycle`

6. Configure the rule to apply to all objects in the bucket.
7. Keep the lifecycle rule enabled.

### Step 4: Configure Lifecycle Transitions

Configure the following transition schedule for current object versions:

| Target Storage Class | Object Age |
|---|---:|
| Standard-IA | 30 days |
| Glacier Flexible Retrieval | 90 days |
| Glacier Deep Archive | 180 days |

These transitions help reduce storage costs by moving older objects to more economical storage classes.

### Step 5: Configure Expiration

For this practical, expiration was left disabled.

This prevents the lifecycle rule from automatically deleting current object versions.

### Step 6: Review the Lifecycle Rule

1. Review the configured transitions.
2. Click **Create rule**.
3. Open the Lifecycle rules section.
4. Verify that `Task029-Storage-Lifecycle` appears with status **Enabled**.

### Step 7: Verify Uploaded Objects

1. Open the bucket's **Objects** tab.
2. Select an uploaded object.
3. Open its **Properties** tab.
4. Check the assigned storage class.
5. Repeat for the other uploaded objects.

## 5. Important Commands

This practical was completed through the AWS Management Console. No CLI commands were required.

Useful AWS CLI commands for future reference:

```bash
# List S3 buckets
aws s3 ls

# List objects inside a bucket
aws s3 ls s3://suloy-s3/

# Upload a file
aws s3 cp sample.txt s3://suloy-s3/

# Download a file
aws s3 cp s3://suloy-s3/sample.txt .

# Display object details
aws s3api head-object \
  --bucket suloy-s3 \
  --key sample.txt
```

## 6. Important Learnings

- Amazon S3 is an object storage service.
- Storage classes help optimize storage costs.
- S3 Standard is suitable for frequently accessed data.
- S3 Standard-IA is suitable for infrequently accessed data.
- Glacier storage classes are designed for archival data.
- Lifecycle rules automate storage management.
- Lifecycle transitions do not happen immediately; they occur when objects meet the configured age and eligibility requirements.
- Expiration rules can automatically delete objects, so they must be configured carefully.
