# Hermes Desktop Recovery

Self-recovery workaround scripts for Hermes Desktop on Windows.

## When to use

If `hermes desktop` shows:

```text
Error occurred in handler for 'hermes:api': Error: read ECONNRESET
Error occurred in handler for 'hermes:api': Error: Timed out connecting to Hermes backend after 15000ms
```

...even though Hermes itself starts, run this script to perform a clean reset of the desktop app, related processes, localhost ports, and local Hermes state.

## Script

### `clean-hermes-desktop.ps1`

Steps performed:
1. Quit the Hermes Desktop app (`Hermes.exe`)
2. Stop obvious Hermes-related Python/Node processes
3. Clear local Hermes desktop/runtime state folders
4. Free common Hermes localhost ports
5. Restart Hermes Desktop

### Usage

In PowerShell:

```powershell
& "C:\Users\Marti\clean-hermes-desktop.ps1"
```

## Related upstream issue

If this problem recurs, see:
https://github.com/NousResearch/hermes-agent/issues/62698

## Notes

- This is a local workaround, not a fix.
- If the issue is fixed upstream, this repo may be archived.
