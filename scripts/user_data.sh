#!/bin/bash
# Enable logging for debugging user_data
exec > >(tee /var/log/user-data.log|logger -t user-data -s 2>/dev/console) 2>&1

echo "=========================================="
echo "Starting Enterprise EC2 Bootstrap Sequence"
echo "=========================================="

# 1. Update system packages and install Apache
dnf update -y
dnf install -y httpd wget json-c

# 2. Start and enable Apache service
systemctl start httpd
systemctl enable httpd

# 3. Retrieve IMDSv2 metadata
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
LOCAL_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/local-ipv4)
AVAILABILITY_ZONE=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/availability-zone)

# 4. Create a gorgeous, production-quality landing page
cat <<EOF > /var/www/html/index.html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Enterprise Multi-Tier Architecture - App Server</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;600;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --bg-color: #0b0f19;
            --card-bg: rgba(255, 255, 255, 0.03);
            --border-color: rgba(255, 255, 255, 0.08);
            --primary-glow: linear-gradient(135deg, #00f2fe 0%, #4facfe 100%);
            --accent-green: #00ff88;
            --accent-pink: #ff007f;
            --text-main: #f3f4f6;
            --text-muted: #9ca3af;
        }

        body {
            margin: 0;
            padding: 0;
            font-family: 'Outfit', sans-serif;
            background-color: var(--bg-color);
            color: var(--text-main);
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            overflow-x: hidden;
        }

        /* Ambient Glow effect background */
        .ambient-glow {
            position: absolute;
            width: 600px;
            height: 600px;
            background: radial-gradient(circle, rgba(79, 172, 254, 0.1) 0%, rgba(11, 15, 25, 0) 70%);
            top: -10%;
            left: -10%;
            z-index: 1;
        }

        .ambient-glow-2 {
            position: absolute;
            width: 600px;
            height: 600px;
            background: radial-gradient(circle, rgba(0, 242, 254, 0.07) 0%, rgba(11, 15, 25, 0) 70%);
            bottom: -10%;
            right: -10%;
            z-index: 1;
        }

        .container {
            position: relative;
            z-index: 2;
            width: 100%;
            max-width: 680px;
            padding: 24px;
        }

        .card {
            background: var(--card-bg);
            border: 1px solid var(--border-color);
            border-radius: 24px;
            backdrop-filter: blur(20px);
            padding: 48px;
            box-shadow: 0 20px 50px rgba(0, 0, 0, 0.5);
            text-align: center;
            transition: all 0.3s ease;
        }

        .card:hover {
            border-color: rgba(0, 242, 254, 0.3);
            box-shadow: 0 20px 50px rgba(0, 242, 254, 0.1);
            transform: translateY(-5px);
        }

        .status-badge {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background: rgba(0, 255, 136, 0.1);
            border: 1px solid var(--accent-green);
            color: var(--accent-green);
            padding: 6px 16px;
            border-radius: 50px;
            font-size: 0.85rem;
            font-weight: 600;
            letter-spacing: 0.05em;
            text-transform: uppercase;
            margin-bottom: 24px;
            animation: pulse 2s infinite;
        }

        @keyframes pulse {
            0% { box-shadow: 0 0 0 0 rgba(0, 255, 136, 0.4); }
            70% { box-shadow: 0 0 0 10px rgba(0, 255, 136, 0); }
            100% { box-shadow: 0 0 0 0 rgba(0, 255, 136, 0); }
        }

        h1 {
            font-size: 2.5rem;
            font-weight: 800;
            margin: 0 0 8px 0;
            letter-spacing: -0.02em;
            background: var(--primary-glow);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .subtitle {
            color: var(--text-muted);
            font-size: 1.1rem;
            margin-bottom: 40px;
        }

        .grid {
            display: grid;
            grid-template-columns: 1fr;
            gap: 16px;
            margin-bottom: 32px;
        }

        @media (min-width: 480px) {
            .grid {
                grid-template-columns: repeat(3, 1fr);
            }
        }

        .grid-item {
            background: rgba(255, 255, 255, 0.02);
            border: 1px solid var(--border-color);
            border-radius: 16px;
            padding: 20px;
            transition: background 0.2s ease;
        }

        .grid-item:hover {
            background: rgba(255, 255, 255, 0.04);
        }

        .label {
            font-size: 0.8rem;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.05em;
            margin-bottom: 8px;
            font-weight: 600;
        }

        .value {
            font-size: 1.15rem;
            font-weight: 600;
            color: #ffffff;
            word-break: break-all;
        }

        .footer {
            font-size: 0.85rem;
            color: var(--text-muted);
            border-top: 1px solid var(--border-color);
            padding-top: 24px;
            margin-top: 24px;
        }

        .architecture-tag {
            color: #4facfe;
            text-decoration: none;
            font-weight: 600;
        }
    </style>
</head>
<body>
    <div class="ambient-glow"></div>
    <div class="ambient-glow-2"></div>
    <div class="container">
        <div class="card">
            <div class="status-badge">
                <span style="display:inline-block; width:8px; height:8px; background:var(--accent-green); border-radius:50%"></span>
                Online & Healthy
            </div>
            <h1>Multi-Tier App Node</h1>
            <div class="subtitle">Private Application Tier Subnet Server</div>

            <div class="grid">
                <div class="grid-item">
                    <div class="label">Instance ID</div>
                    <div class="value">${INSTANCE_ID}</div>
                </div>
                <div class="grid-item">
                    <div class="label">Private IP</div>
                    <div class="value">${LOCAL_IP}</div>
                </div>
                <div class="grid-item">
                    <div class="label">Availability Zone</div>
                    <div class="value">${AVAILABILITY_ZONE}</div>
                </div>
            </div>

            <div class="footer">
                Designated Tier: <span class="architecture-tag">App Subnet (Isolated)</span> | Scaled via Auto Scaling Group
            </div>
        </div>
    </div>
</body>
</html>
EOF

# 5. Install and Configure CloudWatch Agent
amazon-linux-extras install -y collectd || dnf install -y collectd # Install collectd for memory monitoring if needed
wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
rpm -U ./amazon-cloudwatch-agent.rpm

# Create CloudWatch Agent config JSON
cat <<EOF > /opt/aws/amazon-cloudwatch-agent/bin/config.json
{
  "agent": {
    "metrics_collection_interval": 60,
    "run_as_user": "cwagent"
  },
  "metrics": {
    "append_dimensions": {
      "AutoScalingGroupName": "\${aws:AutoScalingGroupName}",
      "ImageId": "\${aws:ImageId}",
      "InstanceId": "\${aws:InstanceId}",
      "InstanceType": "\${aws:InstanceType}"
    },
    "metrics_collected": {
      "mem": {
        "measurement": [
          "mem_used_percent"
        ],
        "metrics_collection_interval": 60
      }
    }
  },
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/httpd/access_log",
            "log_group_name": "/aws/ec2/production-app-instances",
            "log_stream_name": "{instance_id}/apache-access",
            "timezone": "UTC"
          },
          {
            "file_path": "/var/log/httpd/error_log",
            "log_group_name": "/aws/ec2/production-app-instances",
            "log_stream_name": "{instance_id}/apache-error",
            "timezone": "UTC"
          }
        ]
      }
    }
  }
}
EOF

# Start the CloudWatch Agent
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
    -a fetch-config \
    -m ec2 \
    -c file:/opt/aws/amazon-cloudwatch-agent/bin/config.json \
    -s

echo "=========================================="
echo "EC2 Bootstrap Sequence Completed Successfully"
echo "=========================================="
