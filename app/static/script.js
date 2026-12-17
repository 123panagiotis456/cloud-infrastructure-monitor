
const cpuElement = document.getElementById("cpu");
const ramElement = document.getElementById("ram");
const diskElement = document.getElementById("disk");
const uptimeElement = document.getElementById("uptime");
const statusElement = document.getElementById("status");
const lastUpdateElement = document.getElementById("last-update");

const canvas = document.getElementById("cpu-chart");
const ctx = canvas.getContext("2d");

const cpuHistory = [];
const maxHistory = 30;


// Update progress bar
function updateBar(id, value) {
    const bar = document.getElementById(id);
    bar.style.width = `${value}%`;
}


// Convert seconds to readable uptime
function formatUptime(seconds) {
    const total = Math.floor(seconds);

    const days = Math.floor(total / 86400);
    const hours = Math.floor((total % 86400) / 3600);
    const minutes = Math.floor((total % 3600) / 60);

    return `${days}d ${hours}h ${minutes}m`;
}


// Draw CPU graph
function drawChart() {
    const width = canvas.width;
    const height = canvas.height;
    const padding = 20;

    ctx.clearRect(0, 0, width, height);

    // Grid lines
    ctx.strokeStyle = "#334155";
    ctx.lineWidth = 1;

    for (let i = 0; i <= 4; i++) {
        const y = padding + i * (height - 2 * padding) / 4;

        ctx.beginPath();
        ctx.moveTo(padding, y);
        ctx.lineTo(width - padding, y);
        ctx.stroke();
    }

    if (cpuHistory.length < 2) return;

    // CPU history line
    ctx.strokeStyle = "#14b8a6";
    ctx.lineWidth = 3;
    ctx.beginPath();

    cpuHistory.forEach((value, index) => {
        const x = padding +
            index * (width - 2 * padding) / (maxHistory - 1);

        const y = height - padding -
            (value / 100) * (height - 2 * padding);

        if (index === 0) {
            ctx.moveTo(x, y);
        } else {
            ctx.lineTo(x, y);
        }
    });

    ctx.stroke();
}


// Fetch system metrics
async function updateMetrics() {
    try {
        const response = await fetch("/metrics", {
            cache: "no-store"
        });

        if (!response.ok) {
            throw new Error(`HTTP ${response.status}`);
        }

        const data = await response.json();

        const cpu = data.cpu_percent;
        const ram = data.ram_percent;
        const disk = data.disk_percent;

        cpuElement.textContent = `${cpu.toFixed(1)}%`;
        ramElement.textContent = `${ram.toFixed(1)}%`;
        diskElement.textContent = `${disk.toFixed(1)}%`;

        updateBar("cpu-bar", cpu);
        updateBar("ram-bar", ram);
        updateBar("disk-bar", disk);

        uptimeElement.textContent =
            formatUptime(data.uptime_seconds);

        lastUpdateElement.textContent =
            new Date().toLocaleTimeString();

        cpuHistory.push(cpu);

        if (cpuHistory.length > maxHistory) {
            cpuHistory.shift();
        }

        drawChart();

        statusElement.textContent = "Online";
        statusElement.className = "status online";

    } catch (error) {
        console.error("Metrics request failed:", error);

        statusElement.textContent = "Offline";
        statusElement.className = "status offline";
    }
}


// Start monitoring
async function startMonitoring() {
    await updateMetrics();
    setTimeout(startMonitoring, 2000);
}

startMonitoring();
