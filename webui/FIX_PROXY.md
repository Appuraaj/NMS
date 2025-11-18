# Fix for 404 Errors in Web UI

## The Problem

The Web UI is getting 404 errors because the Flask proxy route isn't correctly handling paths with colons.

## The Fix

The proxy function now correctly constructs URLs by:
1. Detecting if the path contains a colon
2. Properly building the full RESTCONF URL
3. Adding debug logging to help troubleshoot

## Test It

After restarting the Web UI server, you should see debug messages like:
```
[DEBUG] GET /api/open5gs-config:subscribers -> http://localhost:8080/restconf/data/open5gs-config:subscribers
```

If you see connection errors, make sure the RESTCONF server is running on port 8080.

## Next Steps

1. Restart Web UI server
2. Hard refresh browser (Ctrl+F5)
3. Check the browser console for any remaining errors
4. Check Web UI server console for debug messages




