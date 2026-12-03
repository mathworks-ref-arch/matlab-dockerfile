# Copyright 2025-2026 The MathWorks, Inc.
# Requires v5.0 of Pester

param (
    [Parameter(Mandatory)]
    [string] $ImageName,

    [string] $Token,

    [Parameter(Mandatory)]
    [string] $Release,

    [string] $LicenseFilePath,

    [ValidateRange(1, 3600)]
    [int] $TimeoutSeconds = 600
)

Describe "MATLAB Docker Container Tests (Batch)" -Tag 'Batch' {
    BeforeAll {
        if ([string]::IsNullOrWhiteSpace($Token)) {
            throw 'Batch tests require -Token.'
        }
    }

    It "Runs rand() via matlab-batch and returns expected output" {
        $result = docker run --isolation=hyperv -e "MLM_LICENSE_TOKEN=$Token" --rm $ImageName matlab-batch.exe "'rand()'"
        $LASTEXITCODE | Should -Be 0
        $result -join "`n" | Should -Match "0.8147"
    }

    It "Runs ver via matlab-batch and includes release string" {
        $result = docker run --isolation=hyperv -e "MLM_LICENSE_TOKEN=$Token" --rm $ImageName matlab-batch.exe "'ver'"
        $LASTEXITCODE | Should -Be 0
        $result -join "`n" | Should -Match $Release
    }

    It "Runs peaks via matlab-batch and returns expected expression" {
        $result = docker run --isolation=hyperv -e "MLM_LICENSE_TOKEN=$Token" --rm $ImageName matlab-batch.exe "'peaks'"
        $LASTEXITCODE | Should -Be 0
        $result -join "`n" | Should -Match "z =  3\*\(1-x\)\.\^2\.\*exp\(-\(x\.\^2\) - \(y\+1\)\.\^2\)"
    }

    It "Creates a plot via matlab-batch and confirms file existence" {
        $result = docker run --isolation=hyperv -e "MLM_LICENSE_TOKEN=$Token" --rm $ImageName matlab-batch.exe "'figure; annotation(''ellipse'', [.2 .2 .2 .2]); saveas(gcf, ''plot.png''); isfile(''plot.png'')'"
        $LASTEXITCODE | Should -Be 0
        $result -join "`n" | Should -BeLike "*ans =*logical*1*"
    }
}

Describe "MATLAB Docker Container Tests (Proxy)" -Tag 'Proxy' {
    BeforeAll {
        . "$PSScriptRoot\Read-ProxyStartupOutput.ps1"

        $logDirectory = Join-Path $PSScriptRoot 'logs'
        $null = New-Item -ItemType Directory -Path $logDirectory -Force -ErrorAction Stop

        if ([string]::IsNullOrWhiteSpace($LicenseFilePath)) {
            throw 'Proxy tests require -LicenseFilePath.'
        }
        $licenseFile = Get-Item -LiteralPath $LicenseFilePath -ErrorAction Stop
        if ($licenseFile.PSIsContainer -or $licenseFile.Length -eq 0) {
            throw 'LicenseFilePath must identify a nonempty license file.'
        }
    }

    BeforeEach {
        $containerName = 'matlab-proxy-test-' + [guid]::NewGuid().ToString('N')
    }

    AfterEach {
        $logPath = Join-Path $logDirectory "$containerName.log"
        try {
            # Windows PowerShell can treat native stderr as an error; preserve it as log text.
            & {
                $ErrorActionPreference = 'Continue'
                docker logs $containerName 2>&1 | ForEach-Object { $_.ToString() }
            } | Set-Content -LiteralPath $logPath -Encoding UTF8 -ErrorAction Stop
            Write-Host "Proxy log: $logPath"
        } catch {
            Write-Warning "Could not save Proxy logs: $($_.Exception.Message)"
        } finally {
            $null = docker rm --force $containerName
            if ($LASTEXITCODE -ne 0) { Write-Warning "Could not remove $containerName." }
        }
    }

    It "Runs rand() via matlab-proxy and returns expected output" {
        $null = docker run -d --isolation=hyperv --name $containerName `
            --mount "type=bind,source=$($licenseFile.DirectoryName),target=C:\ci-license,readonly" `
            --env "MLM_LICENSE_FILE=C:\ci-license\$($licenseFile.Name)" `
            --env "MWI_PROCESS_START_TIMEOUT=$TimeoutSeconds" `
            --env "MWI_MATLAB_STARTUP_SCRIPT=rng('default'); rand()" $ImageName matlab-proxy-app.exe
        $LASTEXITCODE | Should -Be 0
        $result = Read-ProxyStartupOutput -ContainerName $containerName -TimeoutSeconds ($TimeoutSeconds + 60)
        $result -join "`n" | Should -Not -Match "An error occurred in the following code:"
        $result -join "`n" | Should -Match "0.8147"
    }

    It "Runs ver via matlab-proxy and includes release string" {
        $null = docker run -d --isolation=hyperv --name $containerName `
            --mount "type=bind,source=$($licenseFile.DirectoryName),target=C:\ci-license,readonly" `
            --env "MLM_LICENSE_FILE=C:\ci-license\$($licenseFile.Name)" `
            --env "MWI_PROCESS_START_TIMEOUT=$TimeoutSeconds" `
            --env "MWI_MATLAB_STARTUP_SCRIPT=ver" $ImageName matlab-proxy-app.exe
        $LASTEXITCODE | Should -Be 0
        $result = Read-ProxyStartupOutput -ContainerName $containerName -TimeoutSeconds ($TimeoutSeconds + 60)
        $result -join "`n" | Should -Not -Match "An error occurred in the following code:"
        $result -join "`n" | Should -Match $Release
    }

    It "Runs peaks via matlab-proxy and returns expected expression" {
        $null = docker run -d --isolation=hyperv --name $containerName `
            --mount "type=bind,source=$($licenseFile.DirectoryName),target=C:\ci-license,readonly" `
            --env "MLM_LICENSE_FILE=C:\ci-license\$($licenseFile.Name)" `
            --env "MWI_PROCESS_START_TIMEOUT=$TimeoutSeconds" `
            --env "MWI_MATLAB_STARTUP_SCRIPT=peaks" $ImageName matlab-proxy-app.exe
        $LASTEXITCODE | Should -Be 0
        $result = Read-ProxyStartupOutput -ContainerName $containerName -TimeoutSeconds ($TimeoutSeconds + 60)
        $result -join "`n" | Should -Not -Match "An error occurred in the following code:"
        $result -join "`n" | Should -Match "z =  3\*\(1-x\)\.\^2\.\*exp\(-\(x\.\^2\) - \(y\+1\)\.\^2\)"
    }

    It "Creates a plot via matlab-proxy and confirms file existence" {
        $null = docker run -d --isolation=hyperv --name $containerName `
            --mount "type=bind,source=$($licenseFile.DirectoryName),target=C:\ci-license,readonly" `
            --env "MLM_LICENSE_FILE=C:\ci-license\$($licenseFile.Name)" `
            --env "MWI_PROCESS_START_TIMEOUT=$TimeoutSeconds" `
            --env "MWI_MATLAB_STARTUP_SCRIPT=evalc('figure; annotation(''ellipse'', [.2 .2 .2 .2]); saveas(gcf, ''plot.png'');'); isfile('plot.png')" $ImageName matlab-proxy-app.exe
        $LASTEXITCODE | Should -Be 0
        $result = Read-ProxyStartupOutput -ContainerName $containerName -TimeoutSeconds ($TimeoutSeconds + 60)
        $result -join "`n" | Should -Not -Match "An error occurred in the following code:"
        $result -join "`n" | Should -BeLike "*ans =*logical*1*"
    }
}
