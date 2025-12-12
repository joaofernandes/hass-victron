# Docker Development Environment for Victron Integration

This Docker setup allows you to test the Victron integration in an isolated Home Assistant environment without affecting your production system.

## Prerequisites

- Docker installed on your system
- Docker Compose installed
- Access to a Victron GX device (or simulator) on your network

## Quick Start

### 1. Start the Development Environment

```bash
# From the repository root directory
docker-compose up -d
```

This will:
- Pull the latest Home Assistant Docker image
- Mount the Victron integration code from `custom_components/victron`
- Start Home Assistant on port 8123

### 2. Access Home Assistant

Open your browser and navigate to:
```
http://localhost:8123
```

On first startup, you'll need to create a user account.

### 3. Configure the Victron Integration

1. Go to **Settings** → **Devices & Services** → **Add Integration**
2. Search for **"victron"**
3. Enter your Victron GX device details:
   - **Host**: IP address of your Victron GX device (e.g., `192.168.1.100`)
   - **Port**: 502 (default Modbus TCP port)
   - Configure other options as needed

### 4. Test the Integration

Once configured, you can:
- View all discovered Victron entities
- Test setting the `acpowersetpoint` to different values (positive and negative)
- Monitor logs for any errors

## Viewing Logs

### Real-time logs:
```bash
docker-compose logs -f homeassistant
```

### Filter for Victron-specific logs:
```bash
docker-compose logs -f homeassistant | grep victron
```

### Access log files:
Logs are also written to `./dev-logs/` directory on your host machine.

## Development Workflow

### Making Changes to the Integration

1. Edit files in `custom_components/victron/`
2. Restart the container to apply changes:
   ```bash
   docker-compose restart homeassistant
   ```

   Or for a full restart:
   ```bash
   docker-compose down
   docker-compose up -d
   ```

3. Check logs for errors:
   ```bash
   docker-compose logs -f homeassistant
   ```

### Debugging

The development configuration has debug logging enabled for:
- `custom_components.victron` - Integration logs
- `pymodbus` - Modbus TCP communication logs

You can adjust log levels in `dev-config/configuration.yaml`.

## Stopping the Environment

### Stop the container (data is preserved):
```bash
docker-compose stop
```

### Stop and remove the container (data is preserved in dev-config):
```bash
docker-compose down
```

### Complete cleanup (removes all data):
```bash
docker-compose down -v
rm -rf dev-config/.storage dev-config/home-assistant_v2.db*
```

## Directory Structure

```
.
├── docker-compose.yml          # Docker Compose configuration
├── Dockerfile.dev              # Custom development Dockerfile (optional)
├── dev-config/                 # Home Assistant configuration (persisted)
│   ├── configuration.yaml      # Main HA configuration
│   ├── automations.yaml
│   ├── scripts.yaml
│   ├── scenes.yaml
│   └── .storage/               # HA internal storage (created on first run)
├── dev-logs/                   # Log files (persisted)
└── custom_components/victron/  # Integration code (mounted read-only)
```

## Testing the acpowersetpoint Fix

To specifically test the acpowersetpoint bug fix:

1. Navigate to the Victron device in Home Assistant
2. Find the `acpowersetpoint` number entity (e.g., `number.victron_vebus_l1_acpowersetpoint`)
3. Try setting different values:
   - **Positive values** (grid import): e.g., 100, 500, 1000
   - **Negative values** (grid export): e.g., -100, -500, -1000
   - **Zero**: 0

4. Verify:
   - The value is actually written to the device (check device display or Victron app)
   - The value doesn't reset to 0
   - Check logs for any errors:
     ```bash
     docker-compose logs -f | grep -i "acpowersetpoint\|write_register"
     ```

## Network Modes

The default configuration uses `network_mode: host` which allows the container to access devices on your local network (including your Victron GX device).

If you need to use bridge networking instead:

1. Edit `docker-compose.yml` and remove the `network_mode: host` line
2. Ensure your Victron GX device is accessible from the Docker bridge network
3. You may need to add the Docker bridge network to Victron's allowed networks

## Using a Custom Dockerfile

If you need additional dependencies or customizations:

1. Build the custom image:
   ```bash
   docker-compose build
   ```

2. Update `docker-compose.yml` to use the custom build:
   ```yaml
   services:
     homeassistant:
       build:
         context: .
         dockerfile: Dockerfile.dev
       # ... rest of the configuration
   ```

## Troubleshooting

### Cannot connect to Victron GX device

- Verify the GX device IP address is correct
- Ensure Modbus TCP is enabled on the GX device (Settings → Services → Modbus TCP)
- Check that port 502 is not blocked by a firewall
- If using bridge networking, ensure the container can reach the device

### Integration not loading

- Check logs: `docker-compose logs -f homeassistant`
- Verify the integration files are properly mounted:
  ```bash
  docker-compose exec homeassistant ls -la /config/custom_components/victron
  ```

### Changes not taking effect

- Ensure you restarted the container after making changes
- Check that the files are mounted correctly (`:ro` means read-only in docker-compose.yml)
- For significant changes, do a full restart: `docker-compose down && docker-compose up -d`

### Port 8123 already in use

If you have Home Assistant already running:
- Stop your production instance, or
- Change the port in `docker-compose.yml`:
  ```yaml
  ports:
    - "8124:8123"  # Use port 8124 on host instead
  ```
  Then access at `http://localhost:8124`

## Advanced: Testing with a Victron Simulator

If you don't have physical Victron hardware, you can use a Modbus TCP simulator:

1. Add a simulator service to `docker-compose.yml` (example included as comment)
2. Configure the integration to point to the simulator's IP/hostname
3. The simulator should implement Victron's Modbus TCP register map

## Additional Resources

- [Victron Modbus TCP FAQ](https://www.victronenergy.com/live/ccgx:modbustcp_faq)
- [Home Assistant Development Docs](https://developers.home-assistant.io/)
- [PyModbus Documentation](https://pymodbus.readthedocs.io/)

## Security Notes

⚠️ **This setup is for development/testing only!**

- The container runs in privileged mode for hardware access
- No authentication is enforced by default
- Do not expose port 8123 to the internet
- Use a separate network or VLAN for testing if possible
