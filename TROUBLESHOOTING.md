# Troubleshooting Guide

## Home Assistant Not Loading

### Symptom: "Unable to load the page" or connection refused on http://localhost:8123

**Solution:**
The container takes 30-90 seconds to fully start. Wait a bit and refresh.

Check container status:
```bash
docker ps | grep hass-victron-dev
```

View logs to see startup progress:
```bash
docker logs -f hass-victron-dev
```

Wait for this message in logs:
```
INFO (MainThread) [homeassistant.core] Starting Home Assistant
```

Then try accessing http://localhost:8123 again.

### Symptom: Container runs but page doesn't load after 2+ minutes

**Check if port 8123 is already in use:**
```bash
lsof -i :8123
```

If another service is using port 8123, either:
1. Stop that service, or
2. Change the port in `docker-compose.yml`:
   ```yaml
   ports:
     - "8124:8123"  # Use port 8124 instead
   ```
   Then access at http://localhost:8124

## Cannot Connect to Victron GX Device

### Symptom: Integration setup fails with "Cannot connect to device"

**On macOS/Windows:**
Docker's bridge network may not be able to reach devices on your local network.

**Solutions:**

1. **Use the host machine's IP to access the network:**
   - Find your Mac's IP address: `ipconfig getifaddr en0`
   - When configuring the integration, use your Victron's IP as seen from your Mac

2. **Ensure Victron GX Modbus TCP is enabled:**
   - On the GX device: Settings → Services → Modbus TCP
   - Should show as "Enabled"

3. **Check firewall:**
   - macOS Firewall might block incoming connections
   - System Preferences → Security & Privacy → Firewall → Firewall Options
   - Add Docker (if needed)

4. **Linux only - use host networking:**
   If you're on Linux, you can use host networking by editing `docker-compose.yml`:
   ```yaml
   services:
     homeassistant:
       network_mode: host
   ```
   Note: This doesn't work on macOS/Windows Docker.

## Integration Not Showing Up

### Symptom: Victron integration not available in "Add Integration"

**Verify integration is mounted:**
```bash
docker exec hass-victron-dev ls -la /config/custom_components/victron/
```

Should show files like `__init__.py`, `manifest.json`, etc.

**Check logs for errors:**
```bash
docker logs hass-victron-dev | grep -i victron
```

**Restart the container:**
```bash
docker-compose restart
```

## Changes Not Taking Effect

### Symptom: Modified code but behavior hasn't changed

**Always restart after making changes:**
```bash
docker-compose restart
```

**For major changes, do a full restart:**
```bash
docker-compose down
docker-compose up -d
```

**Verify the files are updated in the container:**
```bash
docker exec hass-victron-dev cat /config/custom_components/victron/number.py | grep -A5 "async_set_native_value"
```

## Permission Errors

### Symptom: "Permission denied" errors in logs

**Check file permissions:**
```bash
ls -la custom_components/victron/
```

**Ensure files are readable:**
```bash
chmod -R 644 custom_components/victron/*.py
chmod 755 custom_components/victron/
```

## Database Errors

### Symptom: "Database is locked" or similar errors

**Stop the container and remove the database:**
```bash
docker-compose down
rm dev-config/*.db*
docker-compose up -d
```

Note: This will reset all Home Assistant data.

## Container Won't Start

### Symptom: Container exits immediately

**Check logs for errors:**
```bash
docker logs hass-victron-dev
```

**Common causes:**
1. Port 8123 already in use
2. Invalid configuration.yaml
3. Corrupted database

**Nuclear option - complete cleanup:**
```bash
docker-compose down -v
rm -rf dev-config/.storage dev-config/*.db*
docker-compose up -d
```

## macOS-Specific Issues

### Docker Desktop Resource Limits

If Home Assistant is slow or unresponsive:
1. Open Docker Desktop
2. Settings → Resources
3. Increase Memory to at least 4GB
4. Increase CPUs to at least 2

### File Mounting Issues

If integration files aren't visible:
1. Ensure Docker Desktop has access to the directory
2. Docker Desktop → Settings → Resources → File Sharing
3. Add the repository directory if needed

## Viewing Debug Information

### Enable verbose logging:
Edit `dev-config/configuration.yaml`:
```yaml
logger:
  default: info
  logs:
    custom_components.victron: debug
    pymodbus: debug
    homeassistant.components.number: debug
```

Then restart:
```bash
docker-compose restart
```

### Follow filtered logs:
```bash
# Victron-specific logs
docker logs -f hass-victron-dev 2>&1 | grep -i victron

# ModbusTCP logs
docker logs -f hass-victron-dev 2>&1 | grep -i modbus

# Number entity logs (for acpowersetpoint)
docker logs -f hass-victron-dev 2>&1 | grep -i "number\|acpowersetpoint"
```

## Getting Help

If none of these solutions work:

1. **Collect information:**
   ```bash
   docker ps -a
   docker logs hass-victron-dev > ha-logs.txt
   cat dev-config/configuration.yaml
   ```

2. **Create an issue** with:
   - Your operating system (macOS/Linux/Windows)
   - Docker version: `docker --version`
   - Error messages from logs
   - Steps to reproduce

3. **Check existing issues:**
   - Main repo: https://github.com/sfstar/hass-victron/issues
