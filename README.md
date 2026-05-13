# EC2 Instance Health Check Script

A comprehensive bash script to analyze and monitor the health of EC2 instances based on CPU, memory, and disk space utilization.

## Features

- **CPU Monitoring**: Tracks CPU utilization in real-time
- **Memory Analysis**: Monitors memory consumption
- **Disk Space Tracking**: Checks root partition disk usage
- **Health Classification**: Determines instance health status (HEALTHY/UNHEALTHY)
- **Threshold-based Alerts**: 60% threshold for each metric
- **Detailed Explanations**: Optional verbose mode with root cause analysis
- **Color-coded Output**: Easy-to-read results with visual indicators
- **Exit Codes**: Proper exit codes for scripting integration

## Usage

### Basic Health Check
```bash
chmod +x ec2-health-check.sh
./ec2-health-check.sh
```

### Detailed Health Report with Explanations
```bash
./ec2-health-check.sh explain
```

## Health Status Criteria

- **HEALTHY**: All metrics are below 60% threshold
- **UNHEALTHY**: Any metric is at or above 60% threshold

## Output Example

```
Analyzing EC2 instance health...

[✓] HEALTH STATUS: HEALTHY

Resource Utilization:
  CPU Usage:     35%
  Memory Usage:  45%
  Disk Usage:    52%
```

## Output with Explain Flag

```
Analyzing EC2 instance health...

[✓] HEALTH STATUS: HEALTHY

Resource Utilization:
  CPU Usage:     35%
  Memory Usage:  45%
  Disk Usage:    52%

================================
DETAILED ANALYSIS
================================

CPU Usage (35%): [OK]
  → CPU utilization is below the threshold of 60%
  → CPU performance is within acceptable limits
...
```

## Requirements

- Bash shell
- Linux/Unix system with standard utilities:
  - `top` command
  - `free` command
  - `df` command

## Installation on EC2

1. Clone or download the script to your EC2 instance
2. Make it executable:
   ```bash
   chmod +x ec2-health-check.sh
   ```
3. Run the script as needed or integrate with monitoring tools

## Automation

You can integrate this script into your monitoring workflow:

- **Cron Job**: Run periodically to check health
- **CloudWatch**: Use as a custom metric provider
- **CI/CD Pipeline**: Include in deployment health checks
- **Monitoring Tools**: Use with Prometheus, Grafana, or similar tools

## Exit Codes

- `0`: HEALTHY - All metrics below threshold
- `1`: UNHEALTHY - One or more metrics at or above threshold

## License

MIT

## Author

Created as part of AI learning journey
