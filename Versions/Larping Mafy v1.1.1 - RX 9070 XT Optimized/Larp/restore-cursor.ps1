# Restore the configured Windows cursor scheme, without changing registry settings.
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class LarpCursorRecovery {
    [DllImport("user32.dll", SetLastError=true)] public static extern bool SystemParametersInfo(uint action, uint param, IntPtr value, uint flags);
}
'@
if (-not [LarpCursorRecovery]::SystemParametersInfo(0x0057,0,[IntPtr]::Zero,0)) { throw 'Windows could not reload the cursor scheme. Reapply your pointer scheme in Mouse Properties.' }
