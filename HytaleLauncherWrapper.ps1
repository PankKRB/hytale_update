# Hytale Launcher - Username Configuration
# Features: Username input, Random UUID, OnlineFix.ini configuration

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$IniPath = "C:\Users\Public\Documents\OnlineFix\Hytale\OnlineFix.ini"
$LauncherPath = Join-Path $ScriptDir "HytaleLauncher.exe"

#region Settings
function Get-Username {
    # Read username from OnlineFix.ini if it exists
    if(Test-Path $IniPath) {
        $content = Get-Content $IniPath -Raw
        if($content -match 'Name\s*=\s*(.+)') {
            return $Matches[1].Trim()
        }
    }
    return ""
}
#endregion

#region Create Main Form
$form = New-Object System.Windows.Forms.Form
$form.Text = "Hytale Launcher"
$form.Size = New-Object System.Drawing.Size(460, 250)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedDialog"
$form.MaximizeBox = $false
$form.BackColor = [System.Drawing.Color]::FromArgb(25, 25, 35)

$currentUsername = Get-Username

# Title
$titleLabel = New-Object System.Windows.Forms.Label
$titleLabel.Text = "HYTALE LAUNCHER"
$titleLabel.Location = New-Object System.Drawing.Point(0, 20)
$titleLabel.Size = New-Object System.Drawing.Size(445, 30)
$titleLabel.TextAlign = "MiddleCenter"
$titleLabel.Font = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)
$titleLabel.ForeColor = [System.Drawing.Color]::FromArgb(255, 200, 100)
$form.Controls.Add($titleLabel)

# Username Section
$usernameLabel = New-Object System.Windows.Forms.Label
$usernameLabel.Text = "Enter Username:"
$usernameLabel.Location = New-Object System.Drawing.Point(30, 70)
$usernameLabel.Size = New-Object System.Drawing.Size(120, 25)
$usernameLabel.Font = New-Object System.Drawing.Font("Segoe UI", 10)
$usernameLabel.ForeColor = [System.Drawing.Color]::White
$form.Controls.Add($usernameLabel)

$usernameBox = New-Object System.Windows.Forms.TextBox
$usernameBox.Location = New-Object System.Drawing.Point(150, 68)
$usernameBox.Size = New-Object System.Drawing.Size(250, 28)
$usernameBox.Font = New-Object System.Drawing.Font("Segoe UI", 11)
$usernameBox.Text = $currentUsername
$form.Controls.Add($usernameBox)

# Status Label
$statusLabel = New-Object System.Windows.Forms.Label
$statusLabel.Text = ""
$statusLabel.Location = New-Object System.Drawing.Point(0, 105)
$statusLabel.Size = New-Object System.Drawing.Size(445, 25)
$statusLabel.TextAlign = "MiddleCenter"
$statusLabel.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$statusLabel.ForeColor = [System.Drawing.Color]::LightGreen
$form.Controls.Add($statusLabel)

# PLAY Button
$playButton = New-Object System.Windows.Forms.Button
$playButton.Text = "PLAY GAME"
$playButton.Location = New-Object System.Drawing.Point(130, 140)
$playButton.Size = New-Object System.Drawing.Size(200, 45)
$playButton.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
$playButton.BackColor = [System.Drawing.Color]::FromArgb(50, 180, 80)
$playButton.ForeColor = [System.Drawing.Color]::White
$playButton.FlatStyle = "Flat"
$playButton.Cursor = [System.Windows.Forms.Cursors]::Hand

$playButton.Add_Click({
    $username = $usernameBox.Text.Trim()
    
    if([string]::IsNullOrEmpty($username)) {
        $statusLabel.Text = "Please enter a valid username!"
        $statusLabel.ForeColor = [System.Drawing.Color]::Orange
        return
    }
    
    $statusLabel.Text = "Launching..."
    $statusLabel.ForeColor = [System.Drawing.Color]::Yellow
    $form.Refresh()
    
    $uuid = [guid]::NewGuid().ToString()
    
    # Save to OnlineFix.ini
    try {
        # Ensure directory exists if needed, though usually OnlineFix handles it.
        # But here valid path is assumed existing or writable.
        $iniContent = "[User]`r`nUUID = $uuid`r`nName = $username`r`n"
        Set-Content -Path $IniPath -Value $iniContent -Encoding UTF8 -Force
    } catch {
        $statusLabel.Text = "Error saving config: $_"
        return
    }
    
    Start-Sleep -Milliseconds 500
    $form.Close()
    
    if(Test-Path $LauncherPath) {
        Start-Process -FilePath $LauncherPath -WorkingDirectory $ScriptDir
    } else {
        [System.Windows.Forms.MessageBox]::Show("Could not find HytaleLauncher.exe", "Error", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
    }
})

$form.Controls.Add($playButton)

$usernameBox.Add_KeyDown({
    param($sender, $e)
    if($e.KeyCode -eq [System.Windows.Forms.Keys]::Enter) {
        $playButton.PerformClick()
    }
})

$form.Add_Shown({ $usernameBox.Focus() })
[void]$form.ShowDialog()
#endregion
