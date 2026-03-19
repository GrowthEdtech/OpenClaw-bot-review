# GM Office Hub — PORT=3001 LaunchAgent / Cron Example

This setup keeps the hub running on port `3001` and points the healthcheck to the same port.

## Files

- LaunchAgent example: `docs/examples/com.growtheducation.gm-office-hub.3001.plist`
- Cron example: `docs/examples/gm-office-hub-healthcheck-3001.crontab`

## Install LaunchAgent

```bash
mkdir -p ~/Library/LaunchAgents
cp docs/examples/com.growtheducation.gm-office-hub.3001.plist ~/Library/LaunchAgents/
launchctl bootout gui/$(id -u) ~/Library/LaunchAgents/com.growtheducation.gm-office-hub.3001.plist 2>/dev/null || true
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.growtheducation.gm-office-hub.3001.plist
launchctl kickstart -k gui/$(id -u)/com.growtheducation.gm-office-hub.3001
```

## Install Cron Healthcheck

```bash
crontab -l > /tmp/current-crontab 2>/dev/null || true
cat docs/examples/gm-office-hub-healthcheck-3001.crontab >> /tmp/current-crontab
crontab /tmp/current-crontab
```

## Manual Verification

```bash
curl -I http://127.0.0.1:3001
curl http://127.0.0.1:3001/api/status
PORT=3001 npm run healthcheck
```

## Notes

- The healthcheck uses `LAUNCHCTL_LABEL=com.growtheducation.gm-office-hub.3001` to restart the correct LaunchAgent.
- `check-hub.sh` now supports `PORT`, `HEALTHCHECK_URL`, `HEALTHCHECK_HOST`, `HEALTHCHECK_LOG`, and `LAUNCHCTL_LABEL` overrides.
- `start-hub-prod.sh` respects `PORT`, so the LaunchAgent can set `PORT=3001` without any code change.
