// =============================================
// Smart Home Controller – JavaScript Emulator
// Mirrors the Verilog RTL exactly.
// =============================================

// ---- Global state ----
let state = "NORMAL";           // NORMAL, ALARM, SAVE
let noMotionCounter = 0;
let TIMEOUT = 5;                // cycles before energy save
let intervalId = null;

// Chart.js instances
let motionChart, applianceChart;
const MAX_POINTS = 30;
let timeIndex = 0;

// Log helper
function addLog(message) {
    const container = document.getElementById('logContainer');
    const entry = document.createElement('p');
    entry.className = 'log-entry';
    entry.textContent = `[${new Date().toLocaleTimeString()}] ${message}`;
    container.prepend(entry);
    if (container.children.length > 20) {
        container.removeChild(container.lastChild);
    }
}

// ---- UI update ----
function updateUI(lightOut, fanOut, acOut, alarmOut, saveStatus) {
    // House indicators
    document.getElementById('livingLight').classList.toggle('active', lightOut);
    document.getElementById('bedFan').classList.toggle('active', fanOut);
    document.getElementById('kitchenAC').classList.toggle('active', acOut);
    const alarmLed = document.getElementById('doorAlarm');
    alarmLed.classList.toggle('active', alarmOut);
    if (alarmOut) {
        alarmLed.classList.add('alarm');
    } else {
        alarmLed.classList.remove('alarm');
    }

    // Status cards
    const lightCard = document.getElementById('lightCard');
    const lightState = document.getElementById('lightState');
    lightCard.classList.toggle('active', lightOut);
    lightState.textContent = lightOut ? 'ON' : 'OFF';
    lightState.className = 'state ' + (lightOut ? 'on' : 'off');

    const fanCard = document.getElementById('fanCard');
    const fanState = document.getElementById('fanState');
    fanCard.classList.toggle('active', fanOut);
    fanState.textContent = fanOut ? 'ON' : 'OFF';
    fanState.className = 'state ' + (fanOut ? 'on' : 'off');

    const acCard = document.getElementById('acCard');
    const acState = document.getElementById('acState');
    acCard.classList.toggle('active', acOut);
    acState.textContent = acOut ? 'ON' : 'OFF';
    acState.className = 'state ' + (acOut ? 'on' : 'off');

    const alarmCard = document.getElementById('alarmCard');
    const alarmState = document.getElementById('alarmState');
    alarmCard.classList.toggle('active', alarmOut);
    alarmState.textContent = alarmOut ? 'ALARM' : 'OFF';
    alarmState.className = 'state ' + (alarmOut ? 'alarm-on' : 'off');

    const saveCard = document.getElementById('saveCard');
    const saveState = document.getElementById('saveState');
    saveCard.classList.toggle('active', saveStatus);
    saveState.textContent = saveStatus ? 'SAVING' : 'ACTIVE';
    saveState.className = 'state ' + (saveStatus ? 'on' : 'off');
}

// ---- Main controller logic (one "clock" cycle) ----
function controllerTick() {
    // Read all inputs from switches
    const motion = document.getElementById('motionSensor').checked;
    const light = document.getElementById('lightSensor').checked;
    const temp = document.getElementById('tempHigh').checked;
    const door = document.getElementById('doorOpen').checked;
    const mlight = document.getElementById('manualLight').checked;
    const mfan = document.getElementById('manualFan').checked;
    const mac = document.getElementById('manualAC').checked;
    const malarm = document.getElementById('manualAlarm').checked;
    const security = document.getElementById('securityMode').checked;
    const energy = document.getElementById('energySave').checked;

    // ---- No-motion counter ----
    if (!motion && energy && state === "NORMAL") {
        if (noMotionCounter < TIMEOUT) {
            noMotionCounter++;
        }
    } else {
        noMotionCounter = 0;
    }
    const timeoutFlag = (noMotionCounter >= TIMEOUT);

    // ---- FSM next state ----
    let nextState = state;
    switch (state) {
        case "NORMAL":
            if (security && door) {
                nextState = "ALARM";
                addLog('⚠️ Security breach! Door open while armed – ALARM state');
            } else if (energy && timeoutFlag) {
                nextState = "SAVE";
                addLog('💤 No motion for ' + TIMEOUT + ' cycles – Entering ENERGY SAVE');
            }
            break;
        case "ALARM":
            if (!door || !security) {
                nextState = "NORMAL";
                addLog('✅ Alarm cleared – returning to NORMAL');
            }
            break;
        case "SAVE":
            if (motion || !energy || mlight || mfan || mac || malarm) {
                nextState = "NORMAL";
                addLog('▶️ Exiting Energy Save (motion or manual override)');
            }
            break;
    }

    // State change logging
    if (nextState !== state) {
        state = nextState;
    }

    // ---- Automation signals ----
    let autoLight = (state === "NORMAL" && motion && light);
    let autoFan   = (state === "NORMAL" && temp);
    let autoAC    = (state === "NORMAL" && temp);
    let autoAlarm = (state === "ALARM");

    // ---- Priority multiplexer (identical to Verilog) ----
    let lightOut = mlight ? true : (state === "SAVE" ? false : autoLight);
    let fanOut   = mfan   ? true : (state === "SAVE" ? false : autoFan);
    let acOut    = mac    ? true : (state === "SAVE" ? false : autoAC);
    let alarmOut = malarm ? true : (state === "SAVE" ? false : autoAlarm);
    let saveStatus = (state === "SAVE");

    // ---- Update UI ----
    updateUI(lightOut, fanOut, acOut, alarmOut, saveStatus);

    // ---- Chart data ----
    timeIndex++;
    addChartData(motion, light, lightOut, fanOut, acOut, alarmOut);
}

// ---- Charts ----
function initCharts() {
    const motionCtx = document.getElementById('motionChart').getContext('2d');
    motionChart = new Chart(motionCtx, {
        type: 'line',
        data: {
            labels: [],
            datasets: [
                {
                    label: 'Motion',
                    data: [],
                    borderColor: '#3b82f6',
                    backgroundColor: 'rgba(59,130,246,0.1)',
                    fill: true,
                    tension: 0.2,
                    pointRadius: 0
                },
                {
                    label: 'Low Light',
                    data: [],
                    borderColor: '#eab308',
                    borderDash: [5,5],
                    pointRadius: 0,
                    tension: 0.2
                }
            ]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            scales: {
                y: { beginAtZero: true, max: 1.2, ticks: { stepSize: 1, callback: v => v===1?'ON':'OFF' } }
            },
            plugins: { legend: { position: 'top' } }
        }
    });

    const appCtx = document.getElementById('applianceChart').getContext('2d');
    applianceChart = new Chart(appCtx, {
        type: 'line',
        data: {
            labels: [],
            datasets: [
                { label: 'Light', data: [], borderColor: '#facc15' },
                { label: 'Fan', data: [], borderColor: '#22c55e' },
                { label: 'AC', data: [], borderColor: '#38bdf8' },
                { label: 'Alarm', data: [], borderColor: '#ef4444', borderWidth: 2 }
            ]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            scales: {
                y: { beginAtZero: true, max: 1.2, ticks: { stepSize: 1, callback: v => v===1?'ON':'OFF' } }
            }
        }
    });
}

function addChartData(motion, light, lightOut, fanOut, acOut, alarmOut) {
    if (motionChart.data.labels.length > MAX_POINTS) {
        motionChart.data.labels.shift();
        motionChart.data.datasets[0].data.shift();
        motionChart.data.datasets[1].data.shift();

        applianceChart.data.labels.shift();
        applianceChart.data.datasets.forEach(ds => ds.data.shift());
    }
    motionChart.data.labels.push(timeIndex);
    motionChart.data.datasets[0].data.push(motion ? 1 : 0);
    motionChart.data.datasets[1].data.push(light ? 1 : 0);
    motionChart.update();

    applianceChart.data.labels.push(timeIndex);
    applianceChart.data.datasets[0].data.push(lightOut ? 1 : 0);
    applianceChart.data.datasets[1].data.push(fanOut ? 1 : 0);
    applianceChart.data.datasets[2].data.push(acOut ? 1 : 0);
    applianceChart.data.datasets[3].data.push(alarmOut ? 1 : 0);
    applianceChart.update();
}

// ---- Clock control ----
function startSimulation(speed) {
    if (intervalId) clearInterval(intervalId);
    intervalId = setInterval(controllerTick, speed);
    document.getElementById('speedValue').textContent = speed + 'ms';
}

// ---- Initialisation ----
window.onload = function() {
    initCharts();

    // Default clock speed 500ms
    let speed = parseInt(document.getElementById('clockSpeed').value);
    startSimulation(speed);

    document.getElementById('clockSpeed').addEventListener('input', function(e) {
        speed = parseInt(e.target.value);
        startSimulation(speed);
    });
};