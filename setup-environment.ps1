# SharePoint to Blob Migration - Environment Setup Script
# This script helps set up a settings.json configuration file with secure credential collection
# and provides automatic SharePoint site/drive discovery

Write-Host "SharePoint to Blob Migration - Environment Setup" -ForegroundColor Green
Write-Host "=================================================" -ForegroundColor Green

# Check for existing settings.json file
if (Test-Path ".\settings.json") {
    Write-Host "`nExisting settings.json file found." -ForegroundColor Yellow
    $overwrite = Read-Host "Do you want to overwrite it? (y/n, default: y)"
    if (-not [string]::IsNullOrEmpty($overwrite) -and $overwrite.ToLower() -eq "n") {
        Write-Host "Setup cancelled. Existing settings.json file preserved." -ForegroundColor Yellow
        exit 0
    }
}

# Function to securely prompt for input
function Get-SecureInput {
    param(
        [string]$Prompt,
        [bool]$IsSecret = $false
    )
    
    if ($IsSecret) {
        $secureInput = Read-Host -Prompt $Prompt -AsSecureString
        return [System.Runtime.InteropServices.Marshal]::PtrToStringAuto([System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureInput))
    } else {
        return Read-Host -Prompt $Prompt
    }
}

# Function to get OAuth token for Graph API
function Get-GraphToken {
    param(
        [string]$ClientId,
        [string]$ClientSecret,
        [string]$TenantId
    )
    
    $tokenUrl = "https://login.microsoftonline.com/$TenantId/oauth2/v2.0/token"
    $body = @{
        client_id = $ClientId
        client_secret = $ClientSecret
        scope = "https://graph.microsoft.com/.default"
        grant_type = "client_credentials"
    }
    
    try {
        $response = Invoke-RestMethod -Uri $tokenUrl -Method Post -Body $body -ContentType "application/x-www-form-urlencoded"
        return $response.access_token
    }
    catch {
        Write-Host "Error getting OAuth token: $($_.Exception.Message)" -ForegroundColor Red
        return $null
    }
}

# Function to get SharePoint site ID from URL
function Get-SharePointSiteFromUrl {
    param(
        [string]$SharePointUrl,
        [string]$AccessToken
    )
    
    try {
        # Extract hostname and site path from URL
        $uri = [System.Uri]$SharePointUrl
        $hostname = $uri.Host
        $sitePath = $uri.AbsolutePath.TrimEnd('/')
        
        # Construct Graph API URL
        $graphUrl = "https://graph.microsoft.com/v1.0/sites/${hostname}:${sitePath}"
        
        $headers = @{
            "Authorization" = "Bearer $AccessToken"
            "Content-Type" = "application/json"
        }
        
        $site = Invoke-RestMethod -Uri $graphUrl -Method Get -Headers $headers
        return $site
    }
    catch {
        Write-Host "Error getting site information: $($_.Exception.Message)" -ForegroundColor Red
        return $null
    }
}

# Function to get drives for a SharePoint site
function Get-SharePointDrives {
    param(
        [string]$SiteId,
        [string]$AccessToken
    )
    
    try {
        $graphUrl = "https://graph.microsoft.com/v1.0/sites/$SiteId/drives"
        
        $headers = @{
            "Authorization" = "Bearer $AccessToken"
            "Content-Type" = "application/json"
        }
        
        $response = Invoke-RestMethod -Uri $graphUrl -Method Get -Headers $headers
        return $response.value
    }
    catch {
        Write-Host "Error getting drives: $($_.Exception.Message)" -ForegroundColor Red
        return $null
    }
}

# Function to discover SharePoint site and drives from URL
function Discover-SharePointFromUrl {
    param(
        [string]$ClientId,
        [string]$ClientSecret,
        [string]$TenantId,
        [string]$SharePointUrl
    )
    
    Write-Host "`nDiscovering SharePoint site and drives from URL..." -ForegroundColor Yellow
    
    # Get OAuth token
    $accessToken = Get-GraphToken -ClientId $ClientId -ClientSecret $ClientSecret -TenantId $TenantId
    if (-not $accessToken) {
        return $null
    }
    
    # Get site information
    $site = Get-SharePointSiteFromUrl -SharePointUrl $SharePointUrl -AccessToken $accessToken
    if (-not $site) {
        return $null
    }
    
    Write-Host "Found SharePoint site: $($site.displayName)" -ForegroundColor Green
    Write-Host "Site ID: $($site.id)" -ForegroundColor Gray
    
    # Get drives for the site
    $drives = Get-SharePointDrives -SiteId $site.id -AccessToken $accessToken
    if (-not $drives -or $drives.Count -eq 0) {
        Write-Host "No drives found for this site." -ForegroundColor Yellow
        return @{
            SiteId = $site.id
            DriveId = ""
        }
    }
    
    return @{
        Site = $site
        Drives = $drives
    }
}

# Function to select drive from discovered drives
function Select-SharePointDrive {
    param(
        [object]$Site,
        [array]$Drives
    )
    
    if ($Drives.Count -eq 0) {
        Write-Host "No drives found for this site." -ForegroundColor Yellow
        return @{
            SiteId = $Site.id
            DriveId = ""
        }
    }
    
    Write-Host "`nAvailable Drives for $($Site.displayName):" -ForegroundColor Cyan
    for ($i = 0; $i -lt $Drives.Count; $i++) {
        $driveType = if ($Drives[$i].driveType) { $Drives[$i].driveType } else { "Unknown" }
        Write-Host "  [$($i + 1)] $($Drives[$i].name) ($driveType)" -ForegroundColor White
    }
    
    do {
        $driveChoice = Read-Host "`nSelect a drive by number (1-$($Drives.Count))"
        $driveIndex = [int]$driveChoice - 1
    } while ($driveIndex -lt 0 -or $driveIndex -ge $Drives.Count)
    
    $selectedDrive = $Drives[$driveIndex]
    Write-Host "Selected drive: $($selectedDrive.name)" -ForegroundColor Green
    
    return @{
        SiteId = $Site.id
        DriveId = $selectedDrive.id
    }
}

# Collect basic configuration values
Write-Host "`nEnter your Entra ID configuration:" -ForegroundColor Yellow

$clientId = Get-SecureInput -Prompt "Enter Entra Client ID"
$clientSecret = Get-SecureInput -Prompt "Enter Entra Client Secret" -IsSecret $true
$tenantId = Get-SecureInput -Prompt "Enter Tenant ID"

# Ask user if they want to discover SharePoint resources automatically
$discover = Read-Host "`nWould you like to automatically discover SharePoint site and drives from a URL? (y/n, default: y)"
if ([string]::IsNullOrEmpty($discover) -or $discover.ToLower() -eq "y") {
    $sharePointUrl = Get-SecureInput -Prompt "Enter SharePoint Site URL (e.g., https://contoso.sharepoint.com/sites/mysite)"
    
    $discoveryResult = Discover-SharePointFromUrl -ClientId $clientId -ClientSecret $clientSecret -TenantId $tenantId -SharePointUrl $sharePointUrl
    
    if ($discoveryResult -and $discoveryResult.Site) {
        $siteId = $discoveryResult.Site.id
        
        if ($discoveryResult.Drives -and $discoveryResult.Drives.Count -gt 0) {
            $selection = Select-SharePointDrive -Site $discoveryResult.Site -Drives $discoveryResult.Drives
            $driveId = $selection.DriveId
        }
        else {
            Write-Host "No drives found for this site." -ForegroundColor Yellow
            $driveId = ""
        }
    }
    else {
        Write-Host "Discovery failed. Please enter values manually." -ForegroundColor Yellow
        $siteId = Get-SecureInput -Prompt "Enter SharePoint Site ID"
        $driveId = Get-SecureInput -Prompt "Enter SharePoint Drive ID"
    }
}
else {
    $siteId = Get-SecureInput -Prompt "Enter SharePoint Site ID"
    $driveId = Get-SecureInput -Prompt "Enter SharePoint Drive ID"
}

# Collect remaining configuration values
Write-Host "`nChoose migration target:" -ForegroundColor Yellow
Write-Host "1. Local File System" -ForegroundColor White
Write-Host "2. Azure Blob Storage" -ForegroundColor White

do {
    $targetChoice = Read-Host "Select target type (1 or 2, default: 2)"
    if ([string]::IsNullOrEmpty($targetChoice)) {
        $targetChoice = "2"
    }
} while ($targetChoice -ne "1" -and $targetChoice -ne "2")

if ($targetChoice -eq "1") {
    $targetType = "FileSystem"
    Write-Host "`nEnter local file system configuration:" -ForegroundColor Yellow
    $targetBase = Get-SecureInput -Prompt "Enter local directory path (e.g., C:\SharePointMigration)"
    $blobEndpoint = ""
    $blobContainer = ""
    $blobBaseAddress = ""
}
else {
    $targetType = "AzureBlob"
    Write-Host "`nEnter Azure Blob Storage configuration:" -ForegroundColor Yellow
    $blobEndpoint = Get-SecureInput -Prompt "Enter Blob Storage Endpoint URL"
    $blobContainer = Get-SecureInput -Prompt "Enter Blob Container Name"
    $blobBaseAddress = Get-SecureInput -Prompt "Enter Blob Base Address (default: https://storage.azure.com/)"
    if ([string]::IsNullOrEmpty($blobBaseAddress)) {
        $blobBaseAddress = "https://storage.azure.com/"
    }
    $targetBase = ""
}

Write-Host "`nEnter SharePoint folder configuration:" -ForegroundColor Yellow
Write-Host "Note: Leave blank for root folder access" -ForegroundColor Gray
$baseFolder = Get-SecureInput -Prompt "Enter SharePoint Base Folder (default: root)"

if ([string]::IsNullOrEmpty($baseFolder)) {
    $baseFolder = ""
}

Write-Host "`nEnter additional configuration:" -ForegroundColor Yellow
$logFileName = Get-SecureInput -Prompt "Enter log file name (default: Files.txt)"
if ([string]::IsNullOrEmpty($logFileName)) {
    $logFileName = "Files.txt"
}

# Create settings.json file
Write-Host "`nCreating settings.json configuration file..." -ForegroundColor Yellow

$settingsPath = ".\settings.json"

# Create the configuration object
$config = @{
    entra = @{
        client_id = $clientId
        client_secret = $clientSecret
        tenantId = $tenantId
        tokenBaseAddress = "https://login.microsoftonline.com/$tenantId/"
    }
    logFileName = $logFileName
    siteId = $siteId
    driveId = $driveId
    sharePointBaseFolder = $baseFolder
    targetType = $targetType
    targetBase = $targetBase
    blobEndpointUrl = $blobEndpoint
    blobContainer = $blobContainer
    blobBaseAddress = $blobBaseAddress
    downloadFiles = $true
    recursive = $true
    foldersOnly = $false
}

# Convert to JSON with proper formatting
$jsonContent = $config | ConvertTo-Json -Depth 3

try {
    # Write the JSON file
    $jsonContent | Out-File -FilePath $settingsPath -Encoding UTF8
    Write-Host "settings.json file created successfully!" -ForegroundColor Green
}
catch {
    Write-Host "Error creating settings.json file: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "`nConfiguration Summary:" -ForegroundColor Cyan
Write-Host "  Client ID: $($clientId.Substring(0, [Math]::Min(8, $clientId.Length)))..." -ForegroundColor White
Write-Host "  Tenant ID: $($tenantId.Substring(0, [Math]::Min(8, $tenantId.Length)))..." -ForegroundColor White
Write-Host "  Site ID: $($siteId.Substring(0, [Math]::Min(20, $siteId.Length)))..." -ForegroundColor White
Write-Host "  Drive ID: $($driveId.Substring(0, [Math]::Min(20, $driveId.Length)))..." -ForegroundColor White
Write-Host "  Target Type: $targetType" -ForegroundColor White
if ($targetType -eq "FileSystem") {
    Write-Host "  Local Directory: $targetBase" -ForegroundColor White
} else {
    Write-Host "  Blob Endpoint: $blobEndpoint" -ForegroundColor White
    Write-Host "  Blob Container: $blobContainer" -ForegroundColor White
    Write-Host "  Blob Base Address: $blobBaseAddress" -ForegroundColor White
}
Write-Host "  Base Folder: $(if ([string]::IsNullOrEmpty($baseFolder)) { '(root)' } else { $baseFolder })" -ForegroundColor White
Write-Host "  Log File: $logFileName" -ForegroundColor White
Write-Host "  Configuration file: $((Get-Item $settingsPath).FullName)" -ForegroundColor White

Write-Host "`nYou can now run the SharePoint-Migrate-Console.exe" -ForegroundColor Green
Write-Host "`nIMPORTANT SECURITY NOTES:" -ForegroundColor Yellow
Write-Host "  • The settings.json file contains sensitive credentials" -ForegroundColor Red
Write-Host "  • Delete the file after migration: Remove-Item settings.json" -ForegroundColor Red
Write-Host "  • Never commit this file to source control" -ForegroundColor Red
Write-Host "  • Consider using .gitignore to exclude settings.json" -ForegroundColor Red

Write-Host "`nPress any key to continue..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
