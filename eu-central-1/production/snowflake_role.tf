resource "aws_iam_role" "elite_snowflake_s3_role" {
  name        = "elite-snowflake-role"
  description = "Allow Snowflake storage integration to assume role for S3 access"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowSnowflakeAssume"
        Effect = "Allow"
        Action = "sts:AssumeRole"
        Principal = {
          AWS = [
            "arn:aws:iam::650012445037:user/0trs1000-s",
            "arn:aws:iam::465573888563:user/vrpv1000-s",
            "arn:aws:iam::269657857787:user/lw0u1000-s",
            "arn:aws:iam::465573888563:user/sspv1000-s",
            "arn:aws:iam::217508029465:user/jba32000-s"
          ]
        }
        Condition = {
          StringEquals = {
            "sts:ExternalId" = [
              "SQ35311_SFCRole=5_+0fH4prUkj3DW/Sd1ptZfnCLB/E=",
              "DE99622_SFCRole=241_MYyQ/L0U1q/kn2pduUMF9PpfH/U=",
              "VL00901_SFCRole=121_d9i6/fwg6l03qBKOJJ8j3ICX33w=",
              "SQ35311_SFCRole=3241_N1K8Ci5Pwp3XCRp5LObc8Pn5QrM=",
              "SQ35311_SFCRole=3241_JR3SANnMUKEyOieohU5Aw52DekU=",
              "DE99622_SFCRole=241_cuTmBmy+nJCw0nae4+uaOeAkBBo=",
              "GG68509_SFCRole=1141_/ri80DSyEc0ptGFVSVmdWzDkzKU=",
              "VV30470_SFCRole=571_mOh5EI+BatWVIDxdIC6bdBqnkdU=",
              "VV30470_SFCRole=3_dhg680qcnRfDKWvmuI47yymVlas=",

            ]
          }
        }
      }
    ]
  })
}

resource "aws_iam_policy" "elite_snowflake_s3_policy" {
  name        = "elite-snowflake-policy"
  description = "Allow Snowflake to read from S3 buckets"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Read"
        Effect = "Allow"
        Action = [
          "s3:GetBucketLocation",
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::lone-star-assurance-lake",
          "arn:aws:s3:::lone-star-assurance-lake/*",
          "arn:aws:s3:::kings-county-raw-ingestion",
          "arn:aws:s3:::kings-county-raw-ingestion/*",
          "arn:aws:s3:::angel-city-health-data",
          "arn:aws:s3:::angel-city-health-data/*",
          "arn:aws:s3:::ambergrid-iot-telemetry-lake",
          "arn:aws:s3:::ambergrid-iot-telemetry-lake/*",
          "arn:aws:s3:::solaz-supplychain-lake",
          "arn:aws:s3:::solaz-supplychain-lake/*",
          "arn:aws:s3:::urbanroute-telemetry-lake",
          "arn:aws:s3:::urbanroute-telemetry-lake/*",
          "arn:aws:s3:::rheinsafe-iot-telemetry-data-lake",
          "arn:aws:s3:::rheinsafe-iot-telemetry-data-lake/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "elite_snowflake_s3_attachment" {
  role       = aws_iam_role.elite_snowflake_s3_role.name
  policy_arn = aws_iam_policy.elite_snowflake_s3_policy.arn
}
