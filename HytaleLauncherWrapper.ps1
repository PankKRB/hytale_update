# Hytale DLT Launcher - Username + Character Customization
# Features: Username input, Random UUID, Avatar/Skin customization
# Settings are saved and loaded automatically

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$IniPath = "C:\Users\Public\Documents\OnlineFix\Hytale\OnlineFix.ini"
$LauncherPath = Join-Path $ScriptDir "HytaleLauncher.exe"
$AvatarPresetsPath = Join-Path $ScriptDir "install\release\package\game\latest\Client\Data\Game\AvatarPresets.json"
$SettingsPath = Join-Path $ScriptDir "launcher_settings.json"

#region Cosmetic Options
$BodyTypes = @("Slender.10", "Athletic.10", "Muscular.10", "Chunky.10", "Average.10")
$Faces = @("Face_Neutral", "Face_Happy", "Face_Sad", "Face_Angry", "Face_Surprised")
$EyeStyles = @("Almond_Eyes", "Round_Eyes", "Narrow_Eyes", "Wide_Eyes")
$EyeColors = @("Blue", "Green", "Brown", "Black", "Grey", "Red", "Purple", "Yellow")
$HaircutStyles = @("Slickback", "Ponytail", "ShortMessy", "LongStraight", "Mohawk", "Bald", "Afro", "Braids")
$HairColors = @("Black", "Brown", "Blond", "BlondPlatinum", "Ginger", "GreyAsh", "White", "Red", "Blue", "Purple", "Pink", "Green")
$EyebrowStyles = @("Thick", "Thin", "Arched", "Straight")
$UndertopStyles = @("VikingShirt", "TShirt", "LongSleeveShirt", "TankTop", "None")
$OvertopStyles = @("PuffyJacket", "Hoodie", "LeatherJacket", "Coat", "Vest", "None")
$PantsStyles = @("Jeans", "Shorts", "Cargo", "Sweatpants", "None")
$ShoeStyles = @("BasicBoots", "Sneakers", "Sandals", "HighBoots", "None")
$CapeStyles = @("Cape_Royal_Emissary", "Cape_Simple", "None")
$BasicColors = @("Black", "White", "Grey", "Brown", "Red", "Blue", "Green", "Yellow", "Purple", "Pink")
#endregion

#region Settings Functions
function Get-DefaultSettings {
    return @{
        Username = ""
        Body = "Muscular.10"
        Face = "Face_Neutral"
        EyeStyle = "Almond_Eyes"
        EyeColor = "Blue"
        HaircutStyle = "Slickback"
        HairColor = "Black"
        EyebrowStyle = "Thick"
        EyebrowColor = "Black"
        Undertop = "VikingShirt"
        UndertopColor = "Black"
        Overtop = "PuffyJacket"
        OvertopColor = "Red"
        Pants = "Jeans"
        PantsColor = "Blue"
        Shoes = "BasicBoots"
        ShoesColor = "Black"
        Cape = "Cape_Royal_Emissary"
        CapeColor = "Black"
    }
}

function Read-Settings {
    $settings = Get-DefaultSettings
    
    # Read username from DLT.ini
    if(Test-Path $IniPath) {
        $content = Get-Content $IniPath -Raw
        if($content -match 'Name\s*=\s*(.+)') {
            $settings.Username = $Matches[1].Trim()
        }
    }
    
    # Read cosmetic settings from launcher_settings.json
    if(Test-Path $SettingsPath) {
        try {
            $jsonContent = Get-Content $SettingsPath -Raw | ConvertFrom-Json
            foreach($prop in $jsonContent.PSObject.Properties) {
                if($settings.ContainsKey($prop.Name)) {
                    $settings[$prop.Name] = $prop.Value
                }
            }
        } catch {
            # If error reading, use defaults
        }
    }
    
    return $settings
}

function Save-Settings($settings) {
    # Save to launcher_settings.json
    $json = $settings | ConvertTo-Json
    Set-Content -Path $SettingsPath -Value $json -Encoding UTF8
}

function Save-AvatarPreset($settings) {
    $haircut = if($settings.HaircutStyle -eq "Bald" -or $settings.HaircutStyle -eq "None") { "null" } else { "`"$($settings.HaircutStyle).$($settings.HairColor).Regular`"" }
    $undertop = if($settings.Undertop -eq "None") { "null" } else { "`"$($settings.Undertop).$($settings.UndertopColor)`"" }
    $overtop = if($settings.Overtop -eq "None") { "null" } else { "`"$($settings.Overtop).$($settings.OvertopColor)`"" }
    $pants = if($settings.Pants -eq "None") { "null" } else { "`"$($settings.Pants).$($settings.PantsColor)`"" }
    $shoes = if($settings.Shoes -eq "None") { "null" } else { "`"$($settings.Shoes).$($settings.ShoesColor)`"" }
    $cape = if($settings.Cape -eq "None") { "null" } else { "`"$($settings.Cape).$($settings.CapeColor).Neck_Piece`"" }
    
    $json = @"
[
    {
        "bodyCharacteristic": "$($settings.Body)",
        "face": "$($settings.Face)",
        "eyes": "$($settings.EyeStyle).$($settings.EyeColor)",
        "haircut": $haircut,
        "facialHair": null,
        "eyebrows": "$($settings.EyebrowStyle).$($settings.EyebrowColor)",
        "undertop": $undertop,
        "overtop": $overtop,
        "pants": $pants,
        "overpants": null,
        "shoes": $shoes,
        "headAccessory": null,
        "faceAccessory": null,
        "earAccessory": null,
        "skinFeature": null,
        "gloves": null,
        "cape": $cape
    }
]
"@
    Set-Content -Path $AvatarPresetsPath -Value $json -Encoding UTF8
}
#endregion

#region Create Main Form
$form = New-Object System.Windows.Forms.Form
$form.Text = "Hytale Launcher"
$form.Size = New-Object System.Drawing.Size(550, 650)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedDialog"
$form.MaximizeBox = $false
$form.BackColor = [System.Drawing.Color]::FromArgb(25, 25, 35)

$currentSettings = Read-Settings

# Title
$titleLabel = New-Object System.Windows.Forms.Label
$titleLabel.Text = "HYTALE LAUNCHER"
$titleLabel.Location = New-Object System.Drawing.Point(150, 15)
$titleLabel.Size = New-Object System.Drawing.Size(300, 30)
$titleLabel.Font = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)
$titleLabel.ForeColor = [System.Drawing.Color]::FromArgb(255, 200, 100)
$form.Controls.Add($titleLabel)

# Username Section
$usernameLabel = New-Object System.Windows.Forms.Label
$usernameLabel.Text = "Username:"
$usernameLabel.Location = New-Object System.Drawing.Point(30, 60)
$usernameLabel.Size = New-Object System.Drawing.Size(120, 25)
$usernameLabel.Font = New-Object System.Drawing.Font("Segoe UI", 10)
$usernameLabel.ForeColor = [System.Drawing.Color]::White
$form.Controls.Add($usernameLabel)

$usernameBox = New-Object System.Windows.Forms.TextBox
$usernameBox.Location = New-Object System.Drawing.Point(150, 58)
$usernameBox.Size = New-Object System.Drawing.Size(250, 28)
$usernameBox.Font = New-Object System.Drawing.Font("Segoe UI", 11)
$usernameBox.Text = $currentSettings.Username
$form.Controls.Add($usernameBox)

# Character Customization Header
$charLabel = New-Object System.Windows.Forms.Label
$charLabel.Text = "CHARACTER CUSTOMIZATION"
$charLabel.Location = New-Object System.Drawing.Point(30, 100)
$charLabel.Size = New-Object System.Drawing.Size(400, 25)
$charLabel.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
$charLabel.ForeColor = [System.Drawing.Color]::FromArgb(100, 200, 255)
$form.Controls.Add($charLabel)

# Helper function to create dropdown rows
function Add-DropdownRow($labelText, $yPos, $items, $selectedItem, $colorItems, $selectedColor) {
    $label = New-Object System.Windows.Forms.Label
    $label.Text = $labelText
    $label.Location = New-Object System.Drawing.Point(30, $yPos)
    $label.Size = New-Object System.Drawing.Size(120, 25)
    $label.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $label.ForeColor = [System.Drawing.Color]::LightGray
    $form.Controls.Add($label)
    
    $combo = New-Object System.Windows.Forms.ComboBox
    $combo.Location = New-Object System.Drawing.Point(150, ($yPos - 2))
    $combo.Size = New-Object System.Drawing.Size(150, 25)
    $combo.DropDownStyle = "DropDownList"
    $combo.Items.AddRange($items)
    $idx = [Array]::IndexOf($items, $selectedItem)
    if($idx -ge 0) { $combo.SelectedIndex = $idx } else { $combo.SelectedIndex = 0 }
    $form.Controls.Add($combo)
    
    $colorCombo = $null
    if($null -ne $colorItems) {
        $colorCombo = New-Object System.Windows.Forms.ComboBox
        $colorCombo.Location = New-Object System.Drawing.Point(310, ($yPos - 2))
        $colorCombo.Size = New-Object System.Drawing.Size(100, 25)
        $colorCombo.DropDownStyle = "DropDownList"
        $colorCombo.Items.AddRange($colorItems)
        $colorIdx = [Array]::IndexOf($colorItems, $selectedColor)
        if($colorIdx -ge 0) { $colorCombo.SelectedIndex = $colorIdx } else { $colorCombo.SelectedIndex = 0 }
        $form.Controls.Add($colorCombo)
    }
    
    return @{ Main = $combo; Color = $colorCombo }
}

$yStart = 135
$yStep = 35

$bodyRow = Add-DropdownRow "Body Type:" $yStart $BodyTypes $currentSettings.Body $null $null
$yStart += $yStep

$faceRow = Add-DropdownRow "Face:" $yStart $Faces $currentSettings.Face $null $null
$yStart += $yStep

$eyeRow = Add-DropdownRow "Eyes:" $yStart $EyeStyles $currentSettings.EyeStyle $EyeColors $currentSettings.EyeColor
$yStart += $yStep

$hairRow = Add-DropdownRow "Haircut:" $yStart $HaircutStyles $currentSettings.HaircutStyle $HairColors $currentSettings.HairColor
$yStart += $yStep

$eyebrowRow = Add-DropdownRow "Eyebrows:" $yStart $EyebrowStyles $currentSettings.EyebrowStyle $BasicColors $currentSettings.EyebrowColor
$yStart += $yStep

$undertopRow = Add-DropdownRow "Undertop:" $yStart $UndertopStyles $currentSettings.Undertop $BasicColors $currentSettings.UndertopColor
$yStart += $yStep

$overtopRow = Add-DropdownRow "Overtop:" $yStart $OvertopStyles $currentSettings.Overtop $BasicColors $currentSettings.OvertopColor
$yStart += $yStep

$pantsRow = Add-DropdownRow "Pants:" $yStart $PantsStyles $currentSettings.Pants $BasicColors $currentSettings.PantsColor
$yStart += $yStep

$shoesRow = Add-DropdownRow "Shoes:" $yStart $ShoeStyles $currentSettings.Shoes $BasicColors $currentSettings.ShoesColor
$yStart += $yStep

$capeRow = Add-DropdownRow "Cape:" $yStart $CapeStyles $currentSettings.Cape $BasicColors $currentSettings.CapeColor
$yStart += $yStep + 20

# Status Label
$statusLabel = New-Object System.Windows.Forms.Label
$statusLabel.Text = "Ready to play! Settings will be saved."
$statusLabel.Location = New-Object System.Drawing.Point(30, $yStart)
$statusLabel.Size = New-Object System.Drawing.Size(480, 25)
$statusLabel.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$statusLabel.ForeColor = [System.Drawing.Color]::LightGreen
$form.Controls.Add($statusLabel)
$yStart += 35

# PLAY Button
$playButton = New-Object System.Windows.Forms.Button
$playButton.Text = "PLAY HYTALE"
$playButton.Location = New-Object System.Drawing.Point(150, $yStart)
$playButton.Size = New-Object System.Drawing.Size(220, 50)
$playButton.Font = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Bold)
$playButton.BackColor = [System.Drawing.Color]::FromArgb(50, 180, 80)
$playButton.ForeColor = [System.Drawing.Color]::White
$playButton.FlatStyle = "Flat"
$playButton.Cursor = [System.Windows.Forms.Cursors]::Hand

$playButton.Add_Click({
    $username = $usernameBox.Text.Trim()
    
    if([string]::IsNullOrEmpty($username)) {
        $statusLabel.Text = "Please enter a username!"
        $statusLabel.ForeColor = [System.Drawing.Color]::Orange
        return
    }
    
    $statusLabel.Text = "Saving settings..."
    $statusLabel.ForeColor = [System.Drawing.Color]::Yellow
    $form.Refresh()
    
    $uuid = [guid]::NewGuid().ToString()
    
    # Save to DLT.ini
    $iniContent = "[User]`r`nUUID = $uuid`r`nName = $username`r`n"
    Set-Content -Path $IniPath -Value $iniContent -Encoding UTF8
    
    # Collect all settings
    $avatarSettings = @{
        Username = $username
        Body = $bodyRow.Main.SelectedItem
        Face = $faceRow.Main.SelectedItem
        EyeStyle = $eyeRow.Main.SelectedItem
        EyeColor = $eyeRow.Color.SelectedItem
        HaircutStyle = $hairRow.Main.SelectedItem
        HairColor = $hairRow.Color.SelectedItem
        EyebrowStyle = $eyebrowRow.Main.SelectedItem
        EyebrowColor = $eyebrowRow.Color.SelectedItem
        Undertop = $undertopRow.Main.SelectedItem
        UndertopColor = $undertopRow.Color.SelectedItem
        Overtop = $overtopRow.Main.SelectedItem
        OvertopColor = $overtopRow.Color.SelectedItem
        Pants = $pantsRow.Main.SelectedItem
        PantsColor = $pantsRow.Color.SelectedItem
        Shoes = $shoesRow.Main.SelectedItem
        ShoesColor = $shoesRow.Color.SelectedItem
        Cape = $capeRow.Main.SelectedItem
        CapeColor = $capeRow.Color.SelectedItem
    }
    
    # Save settings for next time
    Save-Settings $avatarSettings
    
    # Save to AvatarPresets.json
    Save-AvatarPreset $avatarSettings
    
    $statusLabel.Text = "Settings saved! Launching game..."
    $statusLabel.ForeColor = [System.Drawing.Color]::LightGreen
    $form.Refresh()
    
    Start-Sleep -Milliseconds 500
    $form.Close()
    Start-Process -FilePath $LauncherPath -WorkingDirectory $ScriptDir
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
