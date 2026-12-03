# Copyright 2026 The MathWorks, Inc.

# Follow matlab-proxy integration tests: wait for /get_status, then read
# the startup_code_output.txt path printed by Proxy itself.
function Read-ProxyStartupOutput {
    param (
        [Parameter(Mandatory)]
        [string] $ContainerName,

        [ValidateRange(1, 3660)]
        [int] $TimeoutSeconds = 660
    )

    $timer = [Diagnostics.Stopwatch]::StartNew()

    while ($timer.Elapsed.TotalSeconds -lt $TimeoutSeconds) {
        $running = docker inspect --format '{{.State.Running}}' $ContainerName
        $LASTEXITCODE | Should -Be 0 -Because 'Docker must inspect the test container' -ErrorAction Stop
        $running | Should -Be 'true' -Because 'Proxy must remain running during startup' -ErrorAction Stop
        $status = $null
        try {
            $response = docker exec $ContainerName powershell -NoProfile -Command "Invoke-RestMethod -Uri 'http://127.0.0.1:8888/matlab/get_status' -TimeoutSec 5 | ConvertTo-Json -Depth 6 -Compress" 2>&1
            if ($LASTEXITCODE -eq 0) { $status = $response | ConvertFrom-Json -ErrorAction Stop }
        } catch {
            # The HTTP listener may not be available yet.
        }
        $status.error | Should -BeNullOrEmpty -Because 'Proxy must not report a startup error' -ErrorAction Stop
        if ($status.matlab.status -eq 'up') {
            $logs = docker logs $ContainerName 2>&1 | Out-String
            $outputMatch = [regex]::Match($logs, 'The results of executing MWI_MATLAB_STARTUP_SCRIPT are stored at: \s*(.*?startup_code_output\.txt)')
            if ($outputMatch.Success) {
                $outputPath = $outputMatch.Groups[1].Value.Trim()
                $output = docker exec $ContainerName powershell -NoProfile -Command "Get-Content -LiteralPath '$outputPath' -Raw -ErrorAction Stop"
                if ($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace(($output | Out-String))) {
                    return $output
                }
            }
        }
        Start-Sleep -Seconds 2
    }
    throw "MATLAB startup/output timed out after $TimeoutSeconds seconds."
}
