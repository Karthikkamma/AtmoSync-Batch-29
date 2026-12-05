import os
import subprocess
import shutil
from pathlib import Path
from datetime import datetime
import requests

ROOT = Path(__file__).resolve().parent.parent
DBT_PROJECT = ROOT / "atmosync_dbt"
configured_dbt = os.environ.get("ATMOSYNC_DBT_EXE") or shutil.which("dbt")

if not configured_dbt:
    raise SystemExit("dbt not found. Configure ATMOSYNC_DBT_EXE or activate the dbt environment.")

DBT_EXE = Path(configured_dbt)

if not DBT_EXE.is_file():
    raise SystemExit("Configured dbt executable does not exist.")

LOG_DIR = Path(os.environ["LOCALAPPDATA"]) / "AtmoSync" / "logs"
LOG_DIR.mkdir(parents=True, exist_ok=True)

result = subprocess.run(
    [str(DBT_EXE), "--no-use-colors", "run-operation",
     "fetch_container_alerts"],
    cwd=DBT_PROJECT,
    capture_output=True,
    text=True,
    encoding="utf-8",
    errors="replace"
)

if result.returncode != 0:
    print("Alert retrieval failed.")
    raise SystemExit(1)

alerts = []
expected_count = None

for line in result.stdout.splitlines():
    if "ATMOSYNC_ALERT|" in line:
        data = line.split("ATMOSYNC_ALERT|", 1)[1]
        container, status, age = data.split("|")
        alerts.append(
            f"{container}: {status} | Age: {age} minutes"
        )
    elif "ATMOSYNC_ALERT_COUNT|" in line:
        expected_count = int(
            line.split("ATMOSYNC_ALERT_COUNT|", 1)[1].strip()
        )

if expected_count is None or expected_count != len(alerts):
    print("Alert retrieval output validation failed.")
    raise SystemExit(1)

message = (
    "AtmoSync Container Alert Report\n"
    f"Time: {datetime.now():%Y-%m-%d %H:%M:%S}\n"
    f"Active alerts: {len(alerts)}\n"
)

message += "\n".join(alerts) if alerts else "No active alerts."

with (LOG_DIR / "container_alerts.log").open(
    "a", encoding="utf-8"
) as log:
    log.write(message + "\n" + "-" * 50 + "\n")

print(message)

webhook = os.environ.get("ATMOSYNC_SLACK_WEBHOOK")

state_file = LOG_DIR / "last_slack_alerts.txt"

signature = "\n".join(sorted(
    alert.split(" | Age:", 1)[0]
    for alert in alerts
))

previous = (
    state_file.read_text(encoding="utf-8")
    if state_file.exists() else ""
)

if not alerts:
    state_file.write_text("", encoding="utf-8")

if webhook and alerts and signature != previous:
    try:
        response = requests.post(
            webhook,
            json={"text": message},
            timeout=15
        )
        response.raise_for_status()
        state_file.write_text(signature, encoding="utf-8")
        print("Slack notification sent successfully.")
    except requests.RequestException:
        print("Slack notification failed. Local report saved.")
        raise SystemExit(1)
else:
    print("Slack delivery skipped. Local report saved.")