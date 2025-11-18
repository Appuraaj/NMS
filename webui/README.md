# Web UI for 5G Core Management

A modern, responsive web-based user interface for managing and monitoring the 5G Core Network.

## Features

- 📊 **Dashboard**: Real-time metrics, charts, and component status
- 👥 **Subscriber Management**: Add, edit, delete, and view subscribers
- ⚙️ **Configuration Management**: Configure AMF, SMF, and UPF settings
- 📈 **Monitoring**: Real-time monitoring of CPU, memory, UEs, and sessions
- 🗺️ **Network Slices**: Manage network slices
- 🎨 **Modern UI**: Clean, responsive design with dark sidebar

## Quick Start

### Prerequisites

1. RESTCONF server must be running on port 8080
2. Python 3 with Flask and Flask-CORS installed

### Installation

```bash
# Install dependencies
pip3 install flask flask-cors

# Or use requirements.txt
pip3 install -r ../requirements.txt
```

### Running

```bash
# Start RESTCONF server (in one terminal)
cd ..
python3 restconf_server.py

# Start Web UI (in another terminal)
cd webui
python3 webui_server.py
```

Access the Web UI at: **http://localhost:5000**

## Usage

### Dashboard

The dashboard provides an overview of:
- Active UEs
- Active Sessions
- Component status
- CPU usage charts
- Memory usage charts
- Data throughput graphs

### Subscriber Management

1. Click on "Subscribers" in the sidebar
2. Click "Add Subscriber" to add a new subscriber
3. Fill in the required information (IMSI is required)
4. Click "Add Subscriber" to save

To edit or delete a subscriber:
- Click "Edit" to modify subscriber details
- Click "Delete" to remove a subscriber

### Configuration

1. Click on "Configuration" in the sidebar
2. Select the component tab (AMF, SMF, or UPF)
3. Modify the configuration values
4. Click "Save Configuration" to apply changes

### Monitoring

1. Click on "Monitoring" in the sidebar
2. View real-time metrics for each component
3. Enable/disable auto-refresh
4. Adjust refresh interval

## API Integration

The Web UI communicates with the RESTCONF API running on port 8080. The webui_server.py acts as a proxy and serves the static files.

### API Endpoints Used

- `GET /restconf/data/open5gs-config:subscribers` - Get all subscribers
- `POST /restconf/data/open5gs-config:subscribers` - Add subscriber
- `DELETE /restconf/data/open5gs-config:subscribers/subscriber={imsi}` - Delete subscriber
- `GET /restconf/data/open5gs-config:network-status` - Get network status
- `PATCH /restconf/data/open5gs-config:amf` - Update AMF configuration
- `PATCH /restconf/data/open5gs-config:smf` - Update SMF configuration
- `PATCH /restconf/data/open5gs-config:upf` - Update UPF configuration

## File Structure

```
webui/
├── templates/
│   └── index.html          # Main HTML template
├── static/
│   ├── css/
│   │   └── style.css       # Stylesheet
│   └── js/
│       └── app.js          # JavaScript application
├── webui_server.py         # Flask server
└── README.md              # This file
```

## Customization

### Changing Colors

Edit `static/css/style.css` and modify the CSS variables:

```css
:root {
    --primary-color: #3b82f6;
    --secondary-color: #10b981;
    /* ... */
}
```

### Adding Features

1. Add new pages in `templates/index.html`
2. Add navigation items in the sidebar
3. Implement functionality in `static/js/app.js`
4. Add API endpoints in `webui_server.py` if needed

## Troubleshooting

### Web UI not loading

1. Check if RESTCONF server is running: `curl http://localhost:8080/restconf/data/open5gs-config:network-status`
2. Check if Flask is installed: `python3 -c "import flask"`
3. Check for errors in the browser console (F12)

### API calls failing

1. Verify RESTCONF server is running on port 8080
2. Check CORS settings in `webui_server.py`
3. Check browser console for error messages

### Charts not updating

1. Enable auto-refresh in the Monitoring page
2. Check browser console for JavaScript errors
3. Verify metrics API is working

## Screenshots

The Web UI includes:
- Modern dark sidebar navigation
- Responsive card-based layout
- Real-time charts and graphs
- Clean forms for data entry
- Toast notifications for feedback

## Future Enhancements

- [ ] Real-time WebSocket updates
- [ ] Advanced filtering and search
- [ ] Export data to CSV/JSON
- [ ] User authentication
- [ ] Role-based access control
- [ ] Historical data visualization
- [ ] Alert management
- [ ] Network topology visualization

## License

Same as the main project.




