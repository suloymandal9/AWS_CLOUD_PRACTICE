# Amazon S3 Object Versioning and Recovery

## 1. Objective

Enable versioning on an existing Amazon S3 bucket, upload a file, modify its content, upload it again, and restore the original content using S3 object versioning.

## 2. AWS Services Used

- **Amazon S3:** Object storage service.
- **S3 Versioning:** Maintains multiple versions of the same object and helps recover previous versions.

## 3. Environment Details

| Configuration | Value |
|---|---|
| AWS Service | Amazon S3 |
| Bucket Name | `suloy-s3` |
| Bucket Type | General Purpose |
| Region | US East (N. Virginia) – `us-east-1` |
| Test File | `version-demo.txt` |
| Versioning | Enabled |

## 4. Practical Implementation

### Step 1: Enable Bucket Versioning

1. Open the AWS Management Console.
2. Search for Amazon S3.
3. Open the existing bucket `suloy-s3`.
4. Navigate to the **Properties** tab.
5. Find the **Bucket Versioning** section.
6. Click **Edit**.
7. Select **Enable**.
8. Save the changes.

**Result:** Bucket versioning was successfully enabled.

### Step 2: Create and Upload the First Version

Created a text file named:

`version-demo.txt`

File content:

```text
This is Version 1 of my S3 file.
```

Uploaded the file to the `suloy-s3` bucket.

**Result:** The first version of the object was stored in S3.

### Step 3: Modify the File and Upload Again

Modified the same file without changing its filename.

Updated content:

```text
This is Version 2 of my S3 file.
I have modified the original content.
```

Uploaded the modified file again using the same object key:

`version-demo.txt`

**Result:** S3 stored the modified content as a new version instead of permanently replacing the previous version.

### Step 4: View Object Versions

1. Open the bucket's **Objects** tab.
2. Enable **Show versions**.
3. Locate `version-demo.txt`.
4. Verify the different versions and their Version IDs.

**Result:** Both the original and modified versions were visible in the bucket.

### Step 5: Download the Previous Version

1. Keep **Show versions** enabled.
2. Locate the older version of `version-demo.txt`.
3. Select Version 1.
4. Download the selected version.
5. Open the downloaded file and verify its original content.

Verified content:

```text
This is Version 1 of my S3 file.
```

### Step 6: Restore the Previous Version

The Copy action was unavailable in the console for the selected object version.

Therefore, used an alternative restoration method:

1. Downloaded the original Version 1.
2. Returned to the S3 bucket.
3. Clicked **Upload**.
4. Selected the downloaded original file.
5. Uploaded it using the same object key, `version-demo.txt`.

**Result:** S3 created a new version containing the original content. The previous versions remained preserved.

### Step 7: Verify the Restored Version

1. Opened the bucket's **Objects** tab.
2. Enabled **Show versions**.
3. Located `version-demo.txt`.
4. Verified the three versions.
5. Downloaded the latest version.
6. Checked that it contained the original Version 1 content.

Expected version history:

| Version | Content | Status |
|---|---|---|
| Version 1 | Original content | Previous version |
| Version 2 | Modified content | Previous version |
| Version 3 | Restored original content | Latest version |

## 5. Commands Used

This practical was completed through the AWS Management Console. No CLI commands were required.

Useful AWS CLI commands for future reference:

```bash
# List S3 buckets
aws s3 ls

# List objects in the bucket
aws s3 ls s3://suloy-s3/

# List all versions of an object
aws s3api list-object-versions \
  --bucket suloy-s3 \
  --prefix version-demo.txt

# Download the latest object
aws s3 cp s3://suloy-s3/version-demo.txt .

# Download a specific version
aws s3api get-object \
  --bucket suloy-s3 \
  --key version-demo.txt \
  --version-id YOUR_VERSION_ID \
  restored-file.txt
```

Replace `YOUR_VERSION_ID` with the actual Version ID shown in the S3 console.

## 6. Important Learnings

- S3 Versioning helps maintain multiple versions of the same object.
- Every new upload using the same object key creates a new version when versioning is enabled.
- Each object version has a unique Version ID.
- Previous versions are preserved even when the latest object is modified.
- The **Show versions** option helps view previous object versions.
- A previous version can be downloaded to recover its original content.
- Uploading the recovered file with the same object key creates a new latest version.
- Versioning helps protect against accidental overwrites and supports recovery.
