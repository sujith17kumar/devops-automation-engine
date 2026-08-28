#!/usr/bin/env bash
set -euo pipefail

TIMESTAMP=$(date -u +"%y-%m-%dT%H:%M:%SZ")

TOTAL_RAM=$(free -m | awk '/^Mem:/ {print $2}')
USED_RAM=$(free -m | awk '/^Mem:/ {print $3}')
FREE_RAM=$(free -m | awk '/^Mem:/ {print $4}')

DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | tr -d '%')

CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' | cut -d',' -f1 | cut -d'.' -f1)
CPU_USAGE=$((100 - CPU_IDLE))

OPEN_PORTS=$(ss -tulpn | awk 'NR>1 {print $5}' | awk -F':' '{print $NF}' | sort -n | uniq | jq -R . | jq -s .)
REPORT_FILE="health_report.json"

cat <<EOF > "$REPORT_FILE"
{
  "timestamp": "$TIMESTAMP",
  "status": "SUCCESS",
  "metrics": {
   "memory":  {
    "total_mb": $TOTAL_RAM,
    "used_mb": $USED_RAM,
    "free_mb": $FREE_RAM
   }
   "cpu": {
     "usage_percentange": $CPU_USAGE
   },
   "disk": {
     "root_used_percentage": $DISK_USAGE
   }
  },
  "open_ports": $OPEN_PORTS
 }
 EOF
echo "Health report successfully generated at $REPORT_FILE"


#!/usr/bin/env bash
set -euo pipefail

# 1. Fetch Timestamp
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# 2. Gather Memory Metrics (in MB)
TOTAL_RAM=$(free -m | awk '/^Mem:/ {print $2}')
USED_RAM=$(free -m | awk '/^Mem:/ {print $3}')
FREE_RAM=$(free -m | awk '/^Mem:/ {print $4}')

# 3. Gather Root Disk Usage (%)
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | tr -d '%')

# 4. Gather CPU Usage (%)
CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' | cut -d',' -f1 | cut -d'.' -f1)
CPU_USAGE=$((100 - CPU_IDLE))

# 5. Gather Open Listening Ports as a JSON array
OPEN_PORTS=$(ss -tulpn | awk 'NR>1 {print $5}' | awk -F':' '{print $NF}' | sort -n | uniq | jq -R . | jq -s .)

# 6. Generate JSON Report
REPORT_FILE="health_report.json"

cat <<EOF > "$REPORT_FILE"
{
  "timestamp": "$TIMESTAMP",
  "status": "SUCCESS",
  "metrics": {
    "memory": {
      "total_mb": $TOTAL_RAM,
      "used_mb": $USED_RAM,
      "free_mb": $FREE_RAM
    },
    "cpu": {
      "usage_percentage": $CPU_USAGE
    },
    "disk": {
      "root_used_percentage": $DISK_USAGE
    }
  },
  "open_ports": $OPEN_PORTS
}
EOF

echo "Health report successfully generated at $REPORT_FILE"
