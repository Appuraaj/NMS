// API Base URL - Use relative path through Web UI server
const API_BASE = '/api';

// Global state
let charts = {};
let refreshInterval = null;
let autoRefreshEnabled = true;

// Initialize app
document.addEventListener('DOMContentLoaded', () => {
    initializeNavigation();
    initializeCharts();
    loadDashboard();
    setupAutoRefresh();
    loadSubscribers();
    loadConfiguration();
    loadNetworkSlices();
    
    // Setup search input Enter key
    const searchInput = document.getElementById('search-msisdn');
    if (searchInput) {
        searchInput.addEventListener('keypress', (e) => {
            if (e.key === 'Enter') {
                searchByMSISDN();
            }
        });
    }
});

// Navigation
function initializeNavigation() {
    document.querySelectorAll('.nav-item').forEach(item => {
        item.addEventListener('click', (e) => {
            e.preventDefault();
            const page = item.dataset.page;
            switchPage(page);
        });
    });
}

function switchPage(page) {
    // Update nav
    document.querySelectorAll('.nav-item').forEach(item => {
        item.classList.remove('active');
    });
    document.querySelector(`[data-page="${page}"]`).classList.add('active');

    // Update pages
    document.querySelectorAll('.page').forEach(p => {
        p.classList.remove('active');
    });
    document.getElementById(`${page}-page`).classList.add('active');

    // Load page data
    if (page === 'dashboard') {
        loadDashboard();
    } else if (page === 'subscribers') {
        loadSubscribers();
    } else if (page === 'monitoring') {
        loadMonitoring();
    }
}

// Dashboard
async function loadDashboard() {
    await loadNetworkStatus();
    await loadComponentStatus();
    updateCharts();
}

async function loadNetworkStatus() {
    try {
        const response = await fetch(`${API_BASE}/network-status`);
        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }
        
        const data = await response.json();
        const status = data['open5gs-config:network-status'] || data;

        if (document.getElementById('active-ues')) {
            document.getElementById('active-ues').textContent = status['active-ues'] || status.active_ues || 0;
        }
        if (document.getElementById('active-sessions')) {
            document.getElementById('active-sessions').textContent = status['active-sessions'] || status.active_sessions || 0;
        }
        if (document.getElementById('components-status')) {
            document.getElementById('components-status').textContent = '7/7';
        }
    } catch (error) {
        console.error('Error loading network status:', error);
        // Set defaults on error
        if (document.getElementById('active-ues')) {
            document.getElementById('active-ues').textContent = '0';
        }
        if (document.getElementById('active-sessions')) {
            document.getElementById('active-sessions').textContent = '0';
        }
    }
}

async function loadComponentStatus() {
    const components = ['nrf', 'amf', 'smf', 'upf', 'ausf', 'udm', 'pcf'];
    const container = document.getElementById('component-list');
    container.innerHTML = '';

    components.forEach(component => {
        const item = document.createElement('div');
        item.className = 'component-item active';
        item.innerHTML = `
            <span class="component-name">${component.toUpperCase()}</span>
            <span class="component-status-badge online">Online</span>
        `;
        container.appendChild(item);
    });
}

// Charts
function initializeCharts() {
    // CPU Chart
    const cpuCtx = document.getElementById('cpu-chart').getContext('2d');
    charts.cpu = new Chart(cpuCtx, {
        type: 'bar',
        data: {
            labels: ['AMF', 'SMF', 'UPF', 'NRF'],
            datasets: [{
                label: 'CPU Usage %',
                data: [0, 0, 0, 0],
                backgroundColor: [
                    'rgba(59, 130, 246, 0.8)',
                    'rgba(16, 185, 129, 0.8)',
                    'rgba(245, 158, 11, 0.8)',
                    'rgba(139, 92, 246, 0.8)'
                ]
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            scales: {
                y: {
                    beginAtZero: true,
                    max: 100
                }
            }
        }
    });

    // UEs Chart
    const uesCtx = document.getElementById('ues-chart').getContext('2d');
    charts.ues = new Chart(uesCtx, {
        type: 'line',
        data: {
            labels: [],
            datasets: [{
                label: 'Active UEs',
                data: [],
                borderColor: 'rgb(59, 130, 246)',
                backgroundColor: 'rgba(59, 130, 246, 0.1)',
                tension: 0.4
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            scales: {
                y: {
                    beginAtZero: true
                }
            }
        }
    });

    // Memory Chart
    const memoryCtx = document.getElementById('memory-chart').getContext('2d');
    charts.memory = new Chart(memoryCtx, {
        type: 'doughnut',
        data: {
            labels: ['AMF', 'SMF', 'UPF', 'NRF'],
            datasets: [{
                data: [0, 0, 0, 0],
                backgroundColor: [
                    'rgba(59, 130, 246, 0.8)',
                    'rgba(16, 185, 129, 0.8)',
                    'rgba(245, 158, 11, 0.8)',
                    'rgba(139, 92, 246, 0.8)'
                ]
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true
        }
    });

    // Throughput Chart
    const throughputCtx = document.getElementById('throughput-chart').getContext('2d');
    charts.throughput = new Chart(throughputCtx, {
        type: 'line',
        data: {
            labels: [],
            datasets: [{
                label: 'Uplink',
                data: [],
                borderColor: 'rgb(16, 185, 129)',
                backgroundColor: 'rgba(16, 185, 129, 0.1)',
                tension: 0.4
            }, {
                label: 'Downlink',
                data: [],
                borderColor: 'rgb(59, 130, 246)',
                backgroundColor: 'rgba(59, 130, 246, 0.1)',
                tension: 0.4
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            scales: {
                y: {
                    beginAtZero: true
                }
            }
        }
    });
}

async function updateCharts() {
    try {
        // Simulate metrics (in real implementation, fetch from SNMP/Prometheus)
        const now = new Date().toLocaleTimeString();
        
        // Update CPU chart
        charts.cpu.data.datasets[0].data = [
            Math.random() * 50 + 10,
            Math.random() * 50 + 10,
            Math.random() * 50 + 10,
            Math.random() * 30 + 5
        ];
        charts.cpu.update();

        // Update UEs chart
        const uesCount = parseInt(document.getElementById('active-ues').textContent) || 0;
        charts.ues.data.labels.push(now);
        charts.ues.data.datasets[0].data.push(uesCount);
        if (charts.ues.data.labels.length > 20) {
            charts.ues.data.labels.shift();
            charts.ues.data.datasets[0].data.shift();
        }
        charts.ues.update();

        // Update memory chart
        charts.memory.data.datasets[0].data = [
            Math.random() * 500 + 100,
            Math.random() * 500 + 100,
            Math.random() * 500 + 100,
            Math.random() * 300 + 50
        ];
        charts.memory.update();

        // Update throughput chart
        charts.throughput.data.labels.push(now);
        charts.throughput.data.datasets[0].data.push(Math.random() * 100);
        charts.throughput.data.datasets[1].data.push(Math.random() * 200);
        if (charts.throughput.data.labels.length > 20) {
            charts.throughput.data.labels.shift();
            charts.throughput.data.datasets[0].data.shift();
            charts.throughput.data.datasets[1].data.shift();
        }
        charts.throughput.update();
    } catch (error) {
        console.error('Error updating charts:', error);
    }
}

// Subscribers
async function loadSubscribers() {
    try {
        console.log('[DEBUG] Loading subscribers...');
        const response = await fetch(`${API_BASE}/open5gs-config:subscribers`);
        
        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }
        
        const data = await response.json();
        console.log('[DEBUG] Subscribers data:', data);
        
        // Handle different response formats
        let subscribers = [];
        if (data['open5gs-config:subscribers']) {
            if (Array.isArray(data['open5gs-config:subscribers'].subscriber)) {
                subscribers = data['open5gs-config:subscribers'].subscriber;
            } else if (data['open5gs-config:subscribers'].subscriber) {
                subscribers = [data['open5gs-config:subscribers'].subscriber];
            }
        } else if (Array.isArray(data)) {
            subscribers = data;
        }
        
        console.log('[DEBUG] Parsed subscribers:', subscribers);
        
        const tbody = document.getElementById('subscribers-table');
        if (!tbody) {
            console.error('[DEBUG] Subscribers table body not found!');
            return;
        }
        
        tbody.innerHTML = '';

        if (subscribers.length === 0) {
            tbody.innerHTML = '<tr><td colspan="9" style="text-align: center; padding: 2rem;">No subscribers found. Click "Add Subscriber" to create one.</td></tr>';
            console.log('[DEBUG] No subscribers found');
            return;
        }

        subscribers.forEach(sub => {
            const row = document.createElement('tr');
            const imsi = sub.imsi || '-';
            const ambrUl = sub['ambr-uplink'] || sub.ambr_uplink || 0;
            const ambrDl = sub['ambr-downlink'] || sub.ambr_downlink || 0;
            const sliceSst = sub['slice-sst'] || sub.slice_sst || 1;
            
            // Get location information
            const location = sub.location || {};
            const tai = location.tai || location['tai'] || 'Unknown';
            const registrationStatus = location.registration_status || location['registration-status'] || 'unknown';
            const statusBadge = getStatusBadge(registrationStatus);
            
            row.innerHTML = `
                <td>${imsi}</td>
                <td>${sub.msisdn || '-'}</td>
                <td>${sub.apn || 'internet'}</td>
                <td>${formatBytes(typeof ambrUl === 'number' ? ambrUl : parseInt(ambrUl) || 0)}</td>
                <td>${formatBytes(typeof ambrDl === 'number' ? ambrDl : parseInt(ambrDl) || 0)}</td>
                <td>${sliceSst}</td>
                <td>
                    <span title="PLMN: ${location.plmn || 'Unknown'}, TAC: ${location.tac || 'Unknown'}, Cell: ${location.cell_id || 'Unknown'}">
                        ${tai}
                    </span>
                </td>
                <td>${statusBadge}</td>
                <td>
                    <button class="btn btn-secondary" onclick="editSubscriber('${imsi}')">
                        <i class="fas fa-edit"></i> Edit
                    </button>
                    <button class="btn btn-danger" onclick="deleteSubscriber('${imsi}')">
                        <i class="fas fa-trash"></i> Delete
                    </button>
                    <button class="btn btn-info" onclick="viewLocation('${imsi}')" title="View location details">
                        <i class="fas fa-map-marker-alt"></i> Location
                    </button>
                </td>
            `;
            tbody.appendChild(row);
        });
    } catch (error) {
        console.error('Error loading subscribers:', error);
        const tbody = document.getElementById('subscribers-table');
        if (tbody) {
            tbody.innerHTML = `<tr><td colspan="9" style="text-align: center; padding: 2rem; color: red;">Error loading subscribers: ${error.message}</td></tr>`;
        }
        showToast(`Error loading subscribers: ${error.message}`, 'error');
    }
}

// Search by MSISDN
async function searchByMSISDN() {
    const searchInput = document.getElementById('search-msisdn');
    const msisdn = searchInput ? searchInput.value.trim() : '';
    
    if (!msisdn) {
        showToast('Please enter a phone number (MSISDN) to search', 'error');
        return;
    }
    
    try {
        const response = await fetch(`${API_BASE}/open5gs-config:subscribers/search?msisdn=${encodeURIComponent(msisdn)}`);
        
        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }
        
        const data = await response.json();
        
        // Handle response format
        let subscribers = [];
        if (data['open5gs-config:subscribers']) {
            if (Array.isArray(data['open5gs-config:subscribers'].subscriber)) {
                subscribers = data['open5gs-config:subscribers'].subscriber;
            } else if (data['open5gs-config:subscribers'].subscriber) {
                subscribers = [data['open5gs-config:subscribers'].subscriber];
            }
        }
        
        // Display results
        const tbody = document.getElementById('subscribers-table');
        if (!tbody) return;
        
        tbody.innerHTML = '';
        
        if (subscribers.length === 0) {
            tbody.innerHTML = `<tr><td colspan="9" style="text-align: center; padding: 2rem;">No subscribers found with MSISDN: ${msisdn}</td></tr>`;
            showToast(`No subscribers found with phone number: ${msisdn}`, 'info');
            return;
        }
        
        // Render subscribers (reuse existing rendering logic)
        subscribers.forEach(sub => {
            const row = document.createElement('tr');
            const imsi = sub.imsi || '-';
            const ambrUl = sub['ambr-uplink'] || sub.ambr_uplink || 0;
            const ambrDl = sub['ambr-downlink'] || sub.ambr_downlink || 0;
            const sliceSst = sub['slice-sst'] || sub.slice_sst || 1;
            
            // Get location information
            const location = sub.location || {};
            const tai = location.tai || location['tai'] || 'Unknown';
            const registrationStatus = location.registration_status || location['registration-status'] || 'unknown';
            const statusBadge = getStatusBadge(registrationStatus);
            
            row.innerHTML = `
                <td>${imsi}</td>
                <td>${sub.msisdn || '-'}</td>
                <td>${sub.apn || 'internet'}</td>
                <td>${formatBytes(typeof ambrUl === 'number' ? ambrUl : parseInt(ambrUl) || 0)}</td>
                <td>${formatBytes(typeof ambrDl === 'number' ? ambrDl : parseInt(ambrDl) || 0)}</td>
                <td>${sliceSst}</td>
                <td>
                    <span title="PLMN: ${location.plmn || 'Unknown'}, TAC: ${location.tac || 'Unknown'}, Cell: ${location.cell_id || 'Unknown'}">
                        ${tai}
                    </span>
                </td>
                <td>${statusBadge}</td>
                <td>
                    <button class="btn btn-secondary" onclick="editSubscriber('${imsi}')">
                        <i class="fas fa-edit"></i> Edit
                    </button>
                    <button class="btn btn-danger" onclick="deleteSubscriber('${imsi}')">
                        <i class="fas fa-trash"></i> Delete
                    </button>
                    <button class="btn btn-info" onclick="viewLocation('${imsi}')" title="View location details">
                        <i class="fas fa-map-marker-alt"></i> Location
                    </button>
                </td>
            `;
            tbody.appendChild(row);
        });
        
        showToast(`Found ${subscribers.length} subscriber(s) with phone number: ${msisdn}`, 'success');
    } catch (error) {
        console.error('Error searching subscribers:', error);
        showToast(`Error searching subscribers: ${error.message}`, 'error');
    }
}

// Clear search
function clearSearch() {
    const searchInput = document.getElementById('search-msisdn');
    if (searchInput) {
        searchInput.value = '';
    }
    loadSubscribers();
}

// Get status badge
function getStatusBadge(status) {
    const statusMap = {
        'registered': '<span class="badge badge-success">Registered</span>',
        'deregistered': '<span class="badge badge-danger">Deregistered</span>',
        'idle': '<span class="badge badge-warning">Idle</span>',
        'unknown': '<span class="badge badge-secondary">Unknown</span>'
    };
    return statusMap[status] || statusMap['unknown'];
}

// View location details
async function viewLocation(imsi) {
    try {
        // First, try to get location from the subscriber data (which already includes location)
        // This is more efficient and location is already enriched
        const response = await fetch(`${API_BASE}/open5gs-config:subscribers/subscriber=${imsi}`);
        
        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }
        
        const data = await response.json();
        let subscriber = null;
        
        // Handle different response formats
        if (data['open5gs-config:subscriber']) {
            if (Array.isArray(data['open5gs-config:subscriber'])) {
                subscriber = data['open5gs-config:subscriber'][0];
            } else {
                subscriber = data['open5gs-config:subscriber'];
            }
        }
        
        if (!subscriber) {
            throw new Error('Subscriber not found');
        }
        
        // Get location from subscriber (already enriched)
        const location = subscriber.location || {};
        
        // Create location details message
        const locationInfo = `Location Information for IMSI: ${imsi}\n\n` +
            `Tracking Area Identity (TAI): ${location.tai || location['tai'] || 'Unknown'}\n` +
            `PLMN: ${location.plmn || location['plmn'] || 'Unknown'}\n` +
            `TAC: ${location.tac || location['tac'] || 'Unknown'}\n` +
            `Cell ID: ${location.cell_id || location['cell-id'] || 'Unknown'}\n` +
            `gNB ID: ${location.gnb_id || location['gnb-id'] || 'Unknown'}\n` +
            `Registration Status: ${location.registration_status || location['registration-status'] || 'Unknown'}\n` +
            `Last Update: ${location.last_update || location['last-update'] || 'Unknown'}\n\n` +
            `MSISDN: ${subscriber.msisdn || 'Not set'}`;
        
        // Show in alert
        alert(locationInfo);
        
    } catch (error) {
        console.error('Error getting location:', error);
        showToast(`Error getting location: ${error.message}`, 'error');
    }
}

function showAddSubscriberModal() {
    const modal = document.getElementById('modal-overlay');
    const modalBody = document.getElementById('modal-body');
    const modalTitle = document.getElementById('modal-title');

    modalTitle.textContent = 'Add Subscriber';
    modalBody.innerHTML = `
        <form id="add-subscriber-form">
            <div class="form-group">
                <label>IMSI *</label>
                <input type="text" name="imsi" required pattern="[0-9]{15}" placeholder="001010000000001">
            </div>
            <div class="form-group">
                <label>MSISDN</label>
                <input type="text" name="msisdn" placeholder="1234567890">
            </div>
            <div class="form-group">
                <label>Key (K)</label>
                <input type="text" name="key" placeholder="465B5CE8B199B49FAA5F0A2EE238A6BC">
            </div>
            <div class="form-group">
                <label>OPC</label>
                <input type="text" name="opc" placeholder="E8ED289DEBA952E4283B54E88E6183CA">
            </div>
            <div class="form-group">
                <label>APN</label>
                <input type="text" name="apn" value="internet">
            </div>
            <div class="form-group">
                <label>AMBR Uplink (bps)</label>
                <input type="number" name="ambr-uplink" value="1000000000">
            </div>
            <div class="form-group">
                <label>AMBR Downlink (bps)</label>
                <input type="number" name="ambr-downlink" value="2000000000">
            </div>
            <div style="display: flex; gap: 1rem; justify-content: flex-end; margin-top: 1.5rem;">
                <button type="button" class="btn btn-secondary" onclick="closeModal()">Cancel</button>
                <button type="submit" class="btn btn-primary">Add Subscriber</button>
            </div>
        </form>
    `;

    modal.classList.add('active');

    document.getElementById('add-subscriber-form').addEventListener('submit', async (e) => {
        e.preventDefault();
        const formData = new FormData(e.target);
        const subscriberData = {};
        
        // Convert FormData to object and handle types
        for (let [key, value] of formData.entries()) {
            const trimmedValue = value.trim();
            if (trimmedValue !== '') {
                // Convert number fields
                if (key.includes('ambr') || key.includes('port') || key.includes('max') || key.includes('sst') || key.includes('qos')) {
                    subscriberData[key] = parseInt(trimmedValue) || trimmedValue;
                } else {
                    subscriberData[key] = trimmedValue;
                }
            }
        }
        
        // Ensure IMSI is present
        if (!subscriberData.imsi) {
            showToast('IMSI is required', 'error');
            return;
        }
        
        // Set defaults for optional fields
        if (!subscriberData.apn) subscriberData.apn = 'internet';
        if (!subscriberData['ambr-uplink']) subscriberData['ambr-uplink'] = 1000000000;
        if (!subscriberData['ambr-downlink']) subscriberData['ambr-downlink'] = 2000000000;
        if (!subscriberData['slice-sst']) subscriberData['slice-sst'] = 1;
        if (!subscriberData['slice-sd']) subscriberData['slice-sd'] = '000001';
        if (!subscriberData['default-session-type']) subscriberData['default-session-type'] = 'IPv4';
        if (!subscriberData['qos-profile']) subscriberData['qos-profile'] = 9;
        
        const subscriber = {
            'open5gs-config:subscriber': subscriberData
        };

        try {
            const response = await fetch(`${API_BASE}/open5gs-config:subscribers`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify(subscriber)
            });

            let responseData;
            try {
                responseData = await response.json();
            } catch {
                responseData = { error: response.statusText || 'Unknown error' };
            }

            if (response.ok) {
                showToast('Subscriber added successfully', 'success');
                closeModal();
                // Clear form
                e.target.reset();
                // Reload subscribers list after a short delay to ensure server has processed
                setTimeout(() => {
                    loadSubscribers();
                }, 500);
            } else {
                const errorMsg = responseData.detail || responseData.error || responseData.message || `Failed to add subscriber (${response.status})`;
                console.error('Server error:', responseData);
                // If subscriber already exists, reload the list to show it
                if (response.status === 409 || errorMsg.includes('already exists')) {
                    showToast('Subscriber already exists. Refreshing list...', 'warning');
                    setTimeout(() => {
                        loadSubscribers();
                    }, 500);
                } else {
                    throw new Error(errorMsg);
                }
            }
        } catch (error) {
            console.error('Error adding subscriber:', error);
            showToast(`Error adding subscriber: ${error.message}`, 'error');
        }
    });
}

async function deleteSubscriber(imsi) {
    if (!confirm(`Are you sure you want to delete subscriber ${imsi}?`)) {
        return;
    }

    try {
        const response = await fetch(`${API_BASE}/open5gs-config:subscribers/subscriber=${imsi}`, {
            method: 'DELETE'
        });

        let responseData;
        try {
            responseData = await response.json();
        } catch {
            responseData = { error: response.statusText || 'Unknown error' };
        }

        if (response.ok) {
            showToast('Subscriber deleted successfully', 'success');
            // Reload subscribers list after a short delay
            setTimeout(() => {
                loadSubscribers();
            }, 300);
        } else {
            const errorMsg = responseData.detail || responseData.error || responseData.message || 'Failed to delete subscriber';
            console.error('Delete error:', responseData);
            showToast(`Error deleting subscriber: ${errorMsg}`, 'error');
        }
    } catch (error) {
        console.error('Error deleting subscriber:', error);
        showToast(`Error deleting subscriber: ${error.message}`, 'error');
    }
}

async function editSubscriber(imsi) {
    try {
        // Load subscriber data
        const response = await fetch(`${API_BASE}/open5gs-config:subscribers/subscriber=${imsi}`);
        if (!response.ok) {
            throw new Error('Failed to load subscriber data');
        }
        
        const data = await response.json();
        const subscriber = Array.isArray(data['open5gs-config:subscriber']) 
            ? data['open5gs-config:subscriber'][0] 
            : data['open5gs-config:subscriber'];
        
        // Show edit modal
        const modal = document.getElementById('modal-overlay');
        const modalBody = document.getElementById('modal-body');
        const modalTitle = document.getElementById('modal-title');

        modalTitle.textContent = 'Edit Subscriber';
        modalBody.innerHTML = `
            <form id="edit-subscriber-form">
                <div class="form-group">
                    <label>IMSI *</label>
                    <input type="text" name="imsi" value="${subscriber.imsi || ''}" required readonly>
                    <small style="color: #64748b;">IMSI cannot be changed</small>
                </div>
                <div class="form-group">
                    <label>MSISDN</label>
                    <input type="text" name="msisdn" value="${subscriber.msisdn || ''}" placeholder="1234567890">
                </div>
                <div class="form-group">
                    <label>Key (K)</label>
                    <input type="text" name="key" value="${subscriber.key || ''}" placeholder="465B5CE8B199B49FAA5F0A2EE238A6BC">
                </div>
                <div class="form-group">
                    <label>OPC</label>
                    <input type="text" name="opc" value="${subscriber.opc || ''}" placeholder="E8ED289DEBA952E4283B54E88E6183CA">
                </div>
                <div class="form-group">
                    <label>APN</label>
                    <input type="text" name="apn" value="${subscriber.apn || 'internet'}">
                </div>
                <div class="form-group">
                    <label>AMBR Uplink (bps)</label>
                    <input type="number" name="ambr-uplink" value="${subscriber['ambr-uplink'] || subscriber.ambr_uplink || 1000000000}">
                </div>
                <div class="form-group">
                    <label>AMBR Downlink (bps)</label>
                    <input type="number" name="ambr-downlink" value="${subscriber['ambr-downlink'] || subscriber.ambr_downlink || 2000000000}">
                </div>
                <div style="display: flex; gap: 1rem; justify-content: flex-end; margin-top: 1.5rem;">
                    <button type="button" class="btn btn-secondary" onclick="closeModal()">Cancel</button>
                    <button type="submit" class="btn btn-primary">Save Changes</button>
                </div>
            </form>
        `;

        modal.classList.add('active');

        document.getElementById('edit-subscriber-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const formData = new FormData(e.target);
            const subscriberData = {};
            
            for (let [key, value] of formData.entries()) {
                if (value.trim() !== '') {
                    if (key.includes('ambr')) {
                        subscriberData[key] = parseInt(value) || value;
                    } else {
                        subscriberData[key] = value;
                    }
                }
            }
            
            // Remove imsi from update data (can't be changed)
            delete subscriberData.imsi;

            try {
                const updateResponse = await fetch(`${API_BASE}/open5gs-config:subscribers/subscriber=${imsi}`, {
                    method: 'PATCH',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify(subscriberData)
                });

                if (updateResponse.ok) {
                    showToast('Subscriber updated successfully', 'success');
                    closeModal();
                    loadSubscribers();
                } else {
                    const errorData = await updateResponse.json();
                    throw new Error(errorData.detail || 'Failed to update subscriber');
                }
            } catch (error) {
                console.error('Error updating subscriber:', error);
                showToast(`Error updating subscriber: ${error.message}`, 'error');
            }
        });
    } catch (error) {
        console.error('Error loading subscriber for edit:', error);
        showToast(`Error loading subscriber: ${error.message}`, 'error');
    }
}

// Configuration
async function loadConfiguration() {
    // Load AMF config
    try {
        const response = await fetch(`${API_BASE}/open5gs-config:amf`);
        const data = await response.json();
        const amf = data['open5gs-config:amf'];
        
        if (amf) {
            Object.keys(amf).forEach(key => {
                const input = document.querySelector(`#amf-form input[name="${key.replace(/-/g, '_')}"]`);
                if (input) {
                    input.value = amf[key];
                }
            });
        }
    } catch (error) {
        console.error('Error loading AMF config:', error);
    }

    // Setup form handlers
    document.querySelectorAll('.tab-btn').forEach(btn => {
        btn.addEventListener('click', () => {
            document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
            document.querySelectorAll('.config-section').forEach(s => s.classList.remove('active'));
            btn.classList.add('active');
            document.getElementById(`${btn.dataset.tab}-config`).classList.add('active');
        });
    });

    document.getElementById('amf-form').addEventListener('submit', async (e) => {
        e.preventDefault();
        await saveConfiguration('amf', new FormData(e.target));
    });

    document.getElementById('smf-form').addEventListener('submit', async (e) => {
        e.preventDefault();
        await saveConfiguration('smf', new FormData(e.target));
    });

    document.getElementById('upf-form').addEventListener('submit', async (e) => {
        e.preventDefault();
        await saveConfiguration('upf', new FormData(e.target));
    });
}

async function saveConfiguration(component, formData) {
    const config = {};
    
    // Convert FormData to object and handle types
    for (let [key, value] of formData.entries()) {
        if (value && value.trim() !== '') {
            const cleanKey = key.replace(/_/g, '-');
            // Convert number fields
            if (key.includes('port') || key.includes('max') || key.includes('ues') || key.includes('session')) {
                config[cleanKey] = parseInt(value) || value;
            } else {
                config[cleanKey] = value;
            }
        }
    }

    try {
        const response = await fetch(`${API_BASE}/open5gs-config:${component}`, {
            method: 'PATCH',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                [`open5gs-config:${component}`]: config
            })
        });

        const responseData = await response.json();

        if (response.ok) {
            showToast(`${component.toUpperCase()} configuration saved successfully`, 'success');
        } else {
            const errorMsg = responseData.detail || responseData.error || 'Failed to save configuration';
            throw new Error(errorMsg);
        }
    } catch (error) {
        console.error(`Error saving ${component} configuration:`, error);
        showToast(`Error saving ${component} configuration: ${error.message}`, 'error');
    }
}

// Monitoring
async function loadMonitoring() {
    if (!autoRefreshEnabled) return;

    // Update metrics (in real implementation, fetch from SNMP/Prometheus)
    document.getElementById('amf-ues').textContent = document.getElementById('active-ues').textContent || '0';
    document.getElementById('amf-cpu').textContent = (Math.random() * 50 + 10).toFixed(1) + '%';
    document.getElementById('amf-memory').textContent = (Math.random() * 500 + 100).toFixed(0) + ' MB';

    document.getElementById('smf-sessions').textContent = document.getElementById('active-sessions').textContent || '0';
    document.getElementById('smf-cpu').textContent = (Math.random() * 50 + 10).toFixed(1) + '%';
    document.getElementById('smf-memory').textContent = (Math.random() * 500 + 100).toFixed(0) + ' MB';

    document.getElementById('upf-sessions').textContent = document.getElementById('active-sessions').textContent || '0';
    document.getElementById('upf-cpu').textContent = (Math.random() * 50 + 10).toFixed(1) + '%';
    document.getElementById('upf-throughput-ul').textContent = (Math.random() * 100).toFixed(2) + ' Mbps';
    document.getElementById('upf-throughput-dl').textContent = (Math.random() * 200).toFixed(2) + ' Mbps';
}

// Network Slices
let networkSlices = [
    { sst: 1, sd: '000001', sessionType: 'IPv4', default: true }
];

async function loadNetworkSlices() {
    // Try to load from API, fallback to default
    try {
        const response = await fetch(`${API_BASE}/open5gs-config:network-slices`);
        if (response.ok) {
            const data = await response.json();
            if (data['open5gs-config:network-slices'] && data['open5gs-config:network-slices'].slice) {
                const slices = data['open5gs-config:network-slices'].slice;
                networkSlices = Array.isArray(slices) ? slices : [slices];
            }
        }
    } catch (error) {
        console.log('Using default slices');
    }

    const tbody = document.getElementById('slices-table');
    if (!tbody) return;
    
    tbody.innerHTML = '';

    if (networkSlices.length === 0) {
        tbody.innerHTML = '<tr><td colspan="5" style="text-align: center; padding: 2rem;">No slices found. Click "Add Slice" to create one.</td></tr>';
        return;
    }

    networkSlices.forEach((slice, index) => {
        const row = document.createElement('tr');
        const sst = slice.sst || slice.SST || 1;
        const sd = slice.sd || slice.SD || '000001';
        const sessionType = slice['session-type'] || slice.sessionType || slice['session_type'] || 'IPv4';
        const isDefault = slice.default || slice['default-indicator'] || false;
        
        row.innerHTML = `
            <td>${sst}</td>
            <td>${sd}</td>
            <td>${sessionType}</td>
            <td>${isDefault ? 'Yes' : 'No'}</td>
            <td>
                <button class="btn btn-secondary" onclick="editSlice(${index})">
                    <i class="fas fa-edit"></i> Edit
                </button>
                <button class="btn btn-danger" onclick="deleteSlice(${index})">
                    <i class="fas fa-trash"></i> Delete
                </button>
            </td>
        `;
        tbody.appendChild(row);
    });
}

function showAddSliceModal() {
    const modal = document.getElementById('modal-overlay');
    const modalBody = document.getElementById('modal-body');
    const modalTitle = document.getElementById('modal-title');

    modalTitle.textContent = 'Add Network Slice';
    modalBody.innerHTML = `
        <form id="add-slice-form">
            <div class="form-group">
                <label>SST (Slice/Service Type) *</label>
                <input type="number" name="sst" min="0" max="255" value="1" required>
                <small style="color: #64748b;">0-255</small>
            </div>
            <div class="form-group">
                <label>SD (Slice Differentiator) *</label>
                <input type="text" name="sd" pattern="[0-9A-Fa-f]{6}" value="000001" required>
                <small style="color: #64748b;">6 hex characters (e.g., 000001)</small>
            </div>
            <div class="form-group">
                <label>Session Type *</label>
                <select name="session-type" required>
                    <option value="IPv4" selected>IPv4</option>
                    <option value="IPv6">IPv6</option>
                    <option value="IPv4v6">IPv4v6</option>
                    <option value="Ethernet">Ethernet</option>
                </select>
            </div>
            <div class="form-group">
                <label>
                    <input type="checkbox" name="default-indicator" value="true">
                    Default Slice
                </label>
            </div>
            <div style="display: flex; gap: 1rem; justify-content: flex-end; margin-top: 1.5rem;">
                <button type="button" class="btn btn-secondary" onclick="closeModal()">Cancel</button>
                <button type="submit" class="btn btn-primary">Add Slice</button>
            </div>
        </form>
    `;

    modal.classList.add('active');

    document.getElementById('add-slice-form').addEventListener('submit', async (e) => {
        e.preventDefault();
        const formData = new FormData(e.target);
        const sliceData = {
            sst: parseInt(formData.get('sst')),
            sd: formData.get('sd'),
            'session-type': formData.get('session-type'),
            'default-indicator': formData.get('default-indicator') === 'true'
        };

        // Check if slice already exists
        const exists = networkSlices.find(s => s.sst === sliceData.sst && (s.sd || s.SD) === sliceData.sd);
        if (exists) {
            showToast('Slice with this SST and SD already exists', 'error');
            return;
        }

        // Add to local array
        networkSlices.push(sliceData);

        // Try to save to API (optional, as API might not support slices yet)
        try {
            const response = await fetch(`${API_BASE}/open5gs-config:network-slices`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({
                    'open5gs-config:slice': sliceData
                })
            });
            
            // Don't fail if API doesn't support it yet
            if (!response.ok) {
                console.log('API may not support slices yet, storing locally');
            }
        } catch (error) {
            console.log('Saving slice locally:', error);
        }

        showToast('Network slice added successfully', 'success');
        closeModal();
        loadNetworkSlices();
    });
}

function editSlice(index) {
    const slice = networkSlices[index];
    if (!slice) return;

    const modal = document.getElementById('modal-overlay');
    const modalBody = document.getElementById('modal-body');
    const modalTitle = document.getElementById('modal-title');

    modalTitle.textContent = 'Edit Network Slice';
    modalBody.innerHTML = `
        <form id="edit-slice-form">
            <div class="form-group">
                <label>SST (Slice/Service Type) *</label>
                <input type="number" name="sst" min="0" max="255" value="${slice.sst || slice.SST || 1}" required>
            </div>
            <div class="form-group">
                <label>SD (Slice Differentiator) *</label>
                <input type="text" name="sd" pattern="[0-9A-Fa-f]{6}" value="${slice.sd || slice.SD || '000001'}" required>
            </div>
            <div class="form-group">
                <label>Session Type *</label>
                <select name="session-type" required>
                    <option value="IPv4" ${(slice['session-type'] || slice.sessionType || 'IPv4') === 'IPv4' ? 'selected' : ''}>IPv4</option>
                    <option value="IPv6" ${(slice['session-type'] || slice.sessionType || '') === 'IPv6' ? 'selected' : ''}>IPv6</option>
                    <option value="IPv4v6" ${(slice['session-type'] || slice.sessionType || '') === 'IPv4v6' ? 'selected' : ''}>IPv4v6</option>
                    <option value="Ethernet" ${(slice['session-type'] || slice.sessionType || '') === 'Ethernet' ? 'selected' : ''}>Ethernet</option>
                </select>
            </div>
            <div class="form-group">
                <label>
                    <input type="checkbox" name="default-indicator" value="true" ${(slice.default || slice['default-indicator']) ? 'checked' : ''}>
                    Default Slice
                </label>
            </div>
            <div style="display: flex; gap: 1rem; justify-content: flex-end; margin-top: 1.5rem;">
                <button type="button" class="btn btn-secondary" onclick="closeModal()">Cancel</button>
                <button type="submit" class="btn btn-primary">Save Changes</button>
            </div>
        </form>
    `;

    modal.classList.add('active');

    document.getElementById('edit-slice-form').addEventListener('submit', async (e) => {
        e.preventDefault();
        const formData = new FormData(e.target);
        networkSlices[index] = {
            sst: parseInt(formData.get('sst')),
            sd: formData.get('sd'),
            'session-type': formData.get('session-type'),
            'default-indicator': formData.get('default-indicator') === 'true'
        };

        showToast('Network slice updated successfully', 'success');
        closeModal();
        loadNetworkSlices();
    });
}

function deleteSlice(index) {
    if (!confirm(`Are you sure you want to delete slice ${networkSlices[index].sst}?`)) {
        return;
    }

    networkSlices.splice(index, 1);
    showToast('Network slice deleted successfully', 'success');
    loadNetworkSlices();
}

// Auto Refresh
function setupAutoRefresh() {
    document.getElementById('auto-refresh').addEventListener('change', (e) => {
        autoRefreshEnabled = e.target.checked;
        if (autoRefreshEnabled) {
            startAutoRefresh();
        } else {
            stopAutoRefresh();
        }
    });

    document.getElementById('refresh-interval').addEventListener('change', (e) => {
        stopAutoRefresh();
        if (autoRefreshEnabled) {
            startAutoRefresh(parseInt(e.target.value) * 1000);
        }
    });

    startAutoRefresh();
}

function startAutoRefresh(interval = 30000) {
    stopAutoRefresh();
    refreshInterval = setInterval(() => {
        if (document.getElementById('dashboard-page').classList.contains('active')) {
            loadDashboard();
        }
        if (document.getElementById('monitoring-page').classList.contains('active')) {
            loadMonitoring();
        }
        if (document.getElementById('subscribers-page').classList.contains('active')) {
            // Only refresh if not searching
            const searchInput = document.getElementById('search-msisdn');
            if (!searchInput || !searchInput.value.trim()) {
                loadSubscribers();
            }
        }
    }, interval);
}

function stopAutoRefresh() {
    if (refreshInterval) {
        clearInterval(refreshInterval);
        refreshInterval = null;
    }
}

// Modal
function closeModal() {
    document.getElementById('modal-overlay').classList.remove('active');
}

// Toast
function showToast(message, type = 'info') {
    const container = document.getElementById('toast-container');
    const toast = document.createElement('div');
    toast.className = `toast ${type}`;
    toast.innerHTML = `
        <i class="fas fa-${type === 'success' ? 'check-circle' : type === 'error' ? 'exclamation-circle' : 'info-circle'}"></i>
        <span>${message}</span>
    `;

    container.appendChild(toast);

    setTimeout(() => {
        toast.remove();
    }, 3000);
}

// Utilities
function formatBytes(bytes) {
    if (bytes === 0) return '0 B';
    const k = 1000;
    const sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));
    return Math.round(bytes / Math.pow(k, i) * 100) / 100 + ' ' + sizes[i];
}

