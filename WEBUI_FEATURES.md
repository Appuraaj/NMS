# Web UI Features

## 🎨 Modern User Interface

The 5G Core Management Web UI provides a modern, responsive, and user-friendly interface for managing and monitoring your 5G core network.

## 📊 Dashboard

### Real-Time Metrics
- **Active UEs**: Current number of registered user equipment
- **Active Sessions**: Number of active data sessions
- **Components Online**: Status of all 5G core components
- **Throughput**: Current data throughput in Mbps

### Interactive Charts
- **CPU Usage**: Bar chart showing CPU usage per component (AMF, SMF, UPF, NRF)
- **Active UEs Over Time**: Line chart tracking UE registrations
- **Memory Usage**: Doughnut chart showing memory consumption
- **Data Throughput**: Line chart showing uplink and downlink throughput

### Component Status
- Real-time status of all 5G core components
- Visual indicators (online/offline)
- Component health monitoring

## 👥 Subscriber Management

### Features
- **View All Subscribers**: Table view with all subscriber information
- **Add Subscriber**: Modal form to add new subscribers
  - IMSI (required, 15 digits)
  - MSISDN (optional)
  - Authentication keys (K, OPC)
  - APN configuration
  - AMBR settings (uplink/downlink)
  - QoS profiles
- **Edit Subscriber**: Modify subscriber parameters
- **Delete Subscriber**: Remove subscribers from the database

### Table Columns
- IMSI
- MSISDN
- APN
- AMBR Uplink
- AMBR Downlink
- Slice SST
- Actions (Edit/Delete)

## ⚙️ Configuration Management

### AMF Configuration
- SBI Server Address/Port
- NGAP Address/Port
- Maximum UEs
- GUAMI settings

### SMF Configuration
- SBI Server Address/Port
- PFCP Address/Port
- Session maximum
- DNS settings
- UPF mapping

### UPF Configuration
- SBI Server Address
- PFCP Address/Port
- Subnet configuration
- Maximum sessions

### Features
- Tabbed interface for different components
- Form-based configuration
- Real-time updates
- Save/apply configuration

## 📈 Monitoring

### Real-Time Metrics
- **AMF Metrics**:
  - Active UEs
  - CPU Usage (%)
  - Memory Usage (MB)

- **SMF Metrics**:
  - Active Sessions
  - CPU Usage (%)
  - Memory Usage (MB)

- **UPF Metrics**:
  - Active Sessions
  - CPU Usage (%)
  - Throughput Uplink (Mbps)
  - Throughput Downlink (Mbps)

### Auto-Refresh
- Enable/disable auto-refresh
- Configurable refresh interval (5s, 10s, 30s, 60s)
- Real-time updates without page reload

## 🗺️ Network Slices

### Features
- View all network slices
- Add new slices
- Edit slice configuration
- Delete slices

### Slice Information
- SST (Slice/Service Type)
- SD (Slice Differentiator)
- Session Type (IPv4/IPv6/IPv4v6)
- Default indicator

## 🎨 User Experience

### Design Features
- **Dark Sidebar**: Modern dark theme for navigation
- **Responsive Design**: Works on desktop, tablet, and mobile
- **Clean Layout**: Card-based design with shadows
- **Smooth Animations**: Transitions and hover effects
- **Toast Notifications**: User feedback for actions
- **Modal Dialogs**: Clean popup forms

### Navigation
- Fixed sidebar navigation
- Icon-based menu items
- Active page highlighting
- Smooth page transitions

### Color Scheme
- Primary: Blue (#3b82f6)
- Success: Green (#10b981)
- Danger: Red (#ef4444)
- Warning: Orange (#f59e0b)
- Dark Background: Navy (#0f172a)

## 🔧 Technical Features

### API Integration
- RESTCONF API integration
- Real-time data fetching
- Error handling
- Loading states

### Charts
- Chart.js integration
- Multiple chart types (bar, line, doughnut)
- Real-time updates
- Responsive charts

### Data Formatting
- Bytes to human-readable format
- Percentage formatting
- Date/time formatting
- Number formatting

## 📱 Responsive Design

### Desktop
- Full sidebar navigation
- Multi-column layouts
- Large charts and tables

### Tablet
- Collapsible sidebar
- Responsive grids
- Adjusted spacing

### Mobile
- Icon-only sidebar
- Single column layout
- Stacked cards
- Touch-friendly buttons

## 🚀 Performance

### Optimizations
- Efficient API calls
- Chart update optimization
- Lazy loading
- Caching strategies

### Features
- Auto-refresh with configurable interval
- Real-time updates
- Smooth animations
- Fast page loads

## 🔐 Security Considerations

### Current Implementation
- CORS enabled for API access
- No authentication (development mode)
- Input validation
- Error handling

### Future Enhancements
- User authentication
- Role-based access control
- HTTPS support
- API key management

## 🎯 Use Cases

### For Students
- Learn 5G core network management
- Understand subscriber management
- Monitor network performance
- Configure network components

### For Administrators
- Manage subscribers efficiently
- Monitor network health
- Configure components
- View real-time metrics

### For Developers
- Test RESTCONF API
- Debug network issues
- Monitor performance
- Manage configurations

## 📚 Documentation

### In-UI Help
- Tooltips (future)
- Help modals (future)
- Contextual help (future)

### External Documentation
- README.md
- API documentation
- Configuration guides

## 🔄 Future Enhancements

### Planned Features
- [ ] User authentication
- [ ] Role-based access control
- [ ] Advanced filtering and search
- [ ] Export data (CSV/JSON)
- [ ] Historical data visualization
- [ ] Alert management
- [ ] Network topology visualization
- [ ] WebSocket for real-time updates
- [ ] Dark mode toggle
- [ ] Internationalization (i18n)
- [ ] Keyboard shortcuts
- [ ] Bulk operations
- [ ] Advanced analytics
- [ ] Custom dashboards
- [ ] Report generation

## 🐛 Known Limitations

1. **Metrics**: Some metrics are simulated (throughput, session success rate)
2. **Authentication**: No user authentication (development mode)
3. **Real-time**: Uses polling instead of WebSocket
4. **Edit**: Edit subscriber functionality is coming soon
5. **Network Slices**: Add slice functionality is coming soon

## 📞 Support

For issues or questions:
1. Check the main README.md
2. Review the Web UI README.md
3. Check browser console for errors
4. Verify RESTCONF server is running
5. Check API connectivity

---

**Enjoy managing your 5G Core Network with the modern Web UI!** 🚀




