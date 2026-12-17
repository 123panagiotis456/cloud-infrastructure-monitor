
import psutil
import time
import os


def get_system_metrics():

    cpu = psutil.cpu_percent(interval=0.1)

    ram = psutil.virtual_memory().percent

    disk = psutil.disk_usage(
        os.path.abspath(os.sep)
    ).percent

    uptime = time.time() - psutil.boot_time()

    return {
        "cpu_percent": cpu,
        "ram_percent": ram,
        "disk_percent": disk,
        "uptime_seconds": round(uptime, 2)
    }
