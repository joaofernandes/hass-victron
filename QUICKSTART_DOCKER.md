# Quick Start - Docker Development Environment

Test the Victron integration in 3 simple steps!

## 1. Start the Environment

```bash
./dev.sh start
```

This will:
- Pull the latest Home Assistant Docker image
- Start Home Assistant with the Victron integration pre-loaded
- Expose the web interface on http://localhost:8123

## 2. Configure the Integration

1. Open http://localhost:8123 in your browser
2. Create a user account (first time only)
3. Go to **Settings** → **Devices & Services** → **Add Integration**
4. Search for **"victron"**
5. Enter your Victron GX device details:
   - Host: `<Your Victron GX IP address>`
   - Port: `502`
   - Enable "Advanced Options" if you want to test write capabilities

## 3. Test the acpowersetpoint Fix

1. Navigate to your Victron device
2. Find the acpowersetpoint number entity
3. Try setting values:
   - Positive: 100, 500, 1000 (grid import)
   - Negative: -100, -500, -1000 (grid export)
   - Zero: 0

4. Verify the value is written correctly and doesn't reset to 0

## Common Commands

```bash
# View logs in real-time
./dev.sh logs

# Restart after code changes
./dev.sh restart

# Stop the environment
./dev.sh stop

# Complete cleanup
./dev.sh clean

# Show status
./dev.sh status
```

## Need Help?

See [DOCKER_DEVELOPMENT.md](DOCKER_DEVELOPMENT.md) for detailed documentation.

## Troubleshooting

### Can't connect to Victron GX?
- Verify the IP address is correct
- Ensure Modbus TCP is enabled on your GX device
- Check port 502 is not blocked

### Changes not applied?
```bash
./dev.sh restart
```

### Port 8123 already in use?
Edit `docker-compose.yml` and change the port mapping:
```yaml
ports:
  - "8124:8123"  # Use port 8124 instead
```
Then access at http://localhost:8124
