# SharePoint-Migrate-Console

A .NET console application for migrating files from SharePoint Online to Azure Blob Storage or local file system.

## Features

- Lists files and calculates total file size in SharePoint folders
- Downloads files from SharePoint Online using Microsoft Graph API
- Uploads files to Azure Blob Storage with proper directory structure
- Supports both local file system and Azure Blob storage as targets
- Preserves file metadata (creation date, last modified date)
- Handles large file operations with proper error handling and logging
- Supports recursive directory traversal
- Allows folder-only listing without downloading files

## Prerequisites

💡 **TIP: The included `setup-environment.ps1` script can help automate much of this setup process!**

### Azure AD App Registration
1. Register an application in Azure AD (Entra ID)
2. Grant the following **Application permissions**:
   - `Sites.Read.All` - Required for accessing SharePoint sites and files
3. **Important**: Admin consent must be granted for these permissions
4. Create a client secret for authentication

### Azure Storage Account (for Blob storage target)
1. Create an Azure Storage Account
2. Create a container in the storage account (container names must be lowercase)
3. Grant the service principal **Storage Blob Data Contributor** role on the storage account
4. Ensure the service principal has proper RBAC permissions for blob operations

### Required Information
The setup script will help you gather this information automatically:
- ✅ **Automated discovery**: SharePoint Site ID and Drive ID (discovered from URL)
- ✅ **Manual input**: Azure tenant ID and service principal credentials
- ✅ **Guided setup**: Azure Storage account details (if using blob storage target)

## Quick Start - Automated Setup

🚀 **NEW: Use the automated setup script for easy configuration!**

Run the included PowerShell setup script to automatically configure your environment:

```powershell
.\setup-environment.ps1
```

**The setup script will:**
- ✅ Guide you through secure credential collection
- ✅ Automatically discover SharePoint sites and drives from a URL
- ✅ Present available document libraries for selection
- ✅ Configure target storage (local filesystem or Azure Blob)
- ✅ Generate a complete `settings.json` configuration file
- ✅ Validate your Entra ID credentials with Microsoft Graph API

**What you need before running the script:**
- Entra ID application credentials (Client ID, Client Secret, Tenant ID)
- SharePoint site URL (e.g., `https://contoso.sharepoint.com/sites/mysite`)
- Azure Storage details (if using blob storage target)

### 🔒 Security Features

The setup script includes several security features:
- **Secure input collection**: Client secrets are masked during entry
- **Credential validation**: Tests authentication with Microsoft Graph API before saving
- **Security warnings**: Reminds you to delete the settings file after use
- **Git exclusion**: Warns about keeping credentials out of source control

## Manual Configuration (Alternative)

If you prefer to create the `settings.json` file manually, use this template:

```json
{
   "entra": {
      "client_id": "your-app-id-here",
      "client_secret": "your-app-secret-here", 
      "tenantId": "your-tenant-id-here",
      "tokenBaseAddress": "https://login.microsoftonline.com/your-tenant-id-here/"
   },
   "logFileName": "Files.txt",
   "siteId": "your-sharepoint-site-id",
   "driveId": "your-sharepoint-drive-id",
   "sharePointBaseFolder": "Documents/",
   "targetType": "AzureBlob",
   "targetBase": "sharepoint-files",
   "blobEndpointUrl": "https://yourstorageaccount.blob.core.windows.net",
   "blobContainer": "sharepoint-files",
   "blobBaseAddress": "https://storage.azure.com/",
   "downloadFiles": true,
   "recursive": true,
   "foldersOnly": false
}
```

### Configuration Parameters - Detailed Guide

#### Entra ID (Azure AD) Configuration
| Parameter | Description | How to Find/Generate | Example |
|-----------|-------------|---------------------|---------|
| `client_id` | Azure AD App registration ID (Application ID) | Found in Azure Portal > App registrations > Your app > Overview | `12345678-1234-1234-1234-123456789abc` |
| `client_secret` | Azure AD App client secret value | Azure Portal > App registrations > Your app > Certificates & secrets > New client secret | `AbC1Q~kFxXPdIw6QBCJSNJkKJs3cGOu~wEAawcAo` |
| `tenantId` | Azure AD tenant ID (Directory ID) | Azure Portal > Azure Active Directory > Overview > Tenant ID | `87654321-4321-4321-4321-210987654321` |
| `tokenBaseAddress` | OAuth token endpoint URL | Always follows pattern: `https://login.microsoftonline.com/{tenant-id}/` | `https://login.microsoftonline.com/87654321-4321-4321-4321-210987654321/` |

#### SharePoint Configuration
| Parameter | Description | How to Find | Example |
|-----------|-------------|-------------|---------|
| `siteId` | SharePoint site unique identifier | Use Graph Explorer or PowerShell: `Get-PnPSite` | `a1b2c3d4-e5f6-7890-abcd-ef1234567890` |
| `driveId` | SharePoint document library drive ID | Use `--findDriveId` option or Graph API | `b!v-GQ4IP1yk2AtBNtgskxOvLIV9_bsFhAvRXXCkK4dfmm9BLKU-TVT5ovPVs41yId` |
| `sharePointBaseFolder` | Source folder path within SharePoint | Navigate to desired folder, copy path after `/sites/sitename/` | `Shared Documents/Projects/` or `/` for root |

#### Target Configuration
| Parameter | Description | Options/Format | Example |
|-----------|-------------|----------------|---------|
| `targetType` | Destination storage type | `FileSystem` or `AzureBlob` | `AzureBlob` |
| `targetBase` | Base path/container for target | For FileSystem: full path<br/>For AzureBlob: container name | `C:\SharePointFiles` or `my-container` |
| `logFileName` | Name of log file created in app directory | Any valid filename | `migration-log.txt` |

#### Azure Blob Storage Configuration (Required only when targetType = "AzureBlob")
| Parameter | Description | How to Find/Format | Example |
|-----------|-------------|-------------------|---------|
| `blobEndpointUrl` | Storage account blob endpoint | Azure Portal > Storage account > Properties > Primary Blob service endpoint | `https://mystorageaccount.blob.core.windows.net` |
| `blobContainer` | Target container name | Must exist in storage account (case-sensitive) | `sharepoint-backup` |
| `blobBaseAddress` | Azure Storage service URI | For Azure Public Cloud: `https://storage.azure.com/`<br/>For other clouds: check documentation | `https://storage.azure.com/` |

#### Processing Options
| Parameter | Description | Values | Use Case |
|-----------|-------------|--------|----------|
| `downloadFiles` | Whether to actually download/copy files | `true` or `false` | Set to `false` for listing/counting files only |
| `recursive` | Process subdirectories | `true` or `false` | Set to `false` to only process files in the specified folder |
| `foldersOnly` | List folders without processing files | `true` or `false` | Set to `true` for directory structure analysis |

### Important Configuration Notes

1. **Folder Path Format**: 
   - Use forward slashes (`/`) for SharePoint paths
   - Always end folder paths with `/` (e.g., `Documents/Projects/`)
   - Use `/` for root directory of the drive

2. **Container Naming**: 
   - Azure Blob container names must be lowercase
   - Can contain letters, numbers, and hyphens
   - Must be 3-63 characters long
   - Cannot start or end with hyphens

3. **Cloud Environment Considerations**:
   - `tokenBaseAddress` may differ for sovereign clouds (e.g., Azure Government, Azure China)
   - `blobBaseAddress` varies by cloud environment
   - Adjust endpoints accordingly for your cloud environment

4. **Security Best Practices**:
   - Never commit `settings.json` with real credentials to source control
   - Use environment variables or Azure Key Vault for production deployments
   - Rotate client secrets regularly
   - Use least privilege principle for permissions

### Finding Required IDs

#### SharePoint Site ID
```powershell
# Using PnP PowerShell
Connect-PnPOnline -Url "https://yourtenant.sharepoint.com/sites/yoursite"
Get-PnPSite | Select-Object Id
```

#### SharePoint Drive ID
```bash
# Using the application
dotnet run -- --findDriveId
```

#### Azure Storage Account Information
```bash
# Using Azure CLI
az storage account show --name yourstorageaccount --resource-group yourresourcegroup --query "{name:name,endpoint:primaryEndpoints.blob}"
```

## Usage

### Basic Usage
```cmd
dotnet run
```

### Command Line Options
You can override settings.json values using command line arguments:

```cmd
dotnet run -- --downloadFiles true --recursive false --foldersOnly false
```

### Discover Drive IDs
To find all Drive IDs in your SharePoint environment:

```cmd
dotnet run -- --findDriveId
```

Note: `--findDriveId` only requires the `entra` section of settings.json to be configured.

## Troubleshooting

### Common Issues

#### 1. "Upload Blob Failure: ContainerNotFound"
**Cause**: The specified Azure Storage container doesn't exist.

**Solution**: Create the container using Azure CLI or Azure Portal:
```bash
az storage container create --name your-container-name --account-name yourstorageaccount --auth-mode login
```

#### 2. Authentication Errors
**Cause**: Missing permissions or admin consent not granted.

**Solutions**:
- Ensure `Sites.Read.All` application permission is granted in Azure AD
- Verify admin consent has been provided for the application
- Check that the service principal has `Storage Blob Data Contributor` role on the storage account
- Confirm the client secret hasn't expired

#### 3. "The specified container does not exist" 
**Cause**: Container name in settings.json doesn't match actual container name.

**Solution**: 
- Verify container name matches exactly (case-sensitive)
- Ensure container exists in the specified storage account
- Check that the storage account URL is correct

#### 4. Path Construction Issues
**Cause**: Double slashes or incorrect path formatting.

**Solution**: 
- Ensure folder paths end with `/` in settings.json
- Use forward slashes for SharePoint paths
- The application automatically handles path normalization

#### 5. SharePoint Access Denied
**Cause**: Insufficient permissions to access SharePoint site or drive.

**Solution**:
- Verify the service principal has access to the SharePoint site
- Check that `Sites.Read.All` permission is granted and consented
- Ensure the site ID and drive ID are correct
- Confirm the SharePoint base folder path exists

#### 6. Token Expiration or Invalid Credentials
**Cause**: Client secret expired or incorrect credentials.

**Solution**:
- Generate a new client secret if the current one expired
- Verify client ID and tenant ID are correct
- Check that the token base address matches your tenant
- Ensure the application registration is active

### Logging and Debugging

The application creates a detailed log file that includes:
- **File Processing**: Individual file upload attempts with full URLs
- **Authentication**: Token acquisition and validation details
- **Error Details**: HTTP status codes and Azure service error messages
- **Request/Response**: Full request URLs and response content for debugging

**Log File Location**: Created in the same directory as the executable with the name specified in `logFileName` setting.

**Understanding Log Entries**:
```
Upload Attempt: filename.ext -> /container/path/filename.ext
Full URL: https://storageaccount.blob.core.windows.net/container/path/filename.ext
Token Length: 1535 chars
Upload Blob HTTP Error: filename.ext - Status: NotFound (404)
Error Content: <XML error details>
```

### Performance Considerations

- **Large SharePoint Sites**: May experience thread timeouts with thousands of files
- **File Existence Check**: Application checks if files exist before downloading to avoid duplicates
- **Incremental Processing**: Only downloads files that are newer than existing copies
- **Resume Capability**: Safe to re-run the application - it will resume where it left off
- **Timeout Configuration**: HTTP client timeout set to 10 minutes for large files

### Network and Connectivity Issues

- **Firewall/Proxy**: Ensure outbound HTTPS access to SharePoint and Azure Storage endpoints
- **DNS Resolution**: Verify that SharePoint and Azure Storage URLs resolve correctly
- **Regional Endpoints**: Some organizations may use regional or sovereign cloud endpoints
- **VPN/Network**: Corporate networks may require specific routing for cloud services

## Authentication Flow

The application uses the following authentication flow:
1. **SharePoint Access**: OAuth 2.0 client credentials flow with `Sites.Read.All` scope
2. **Azure Storage**: OAuth 2.0 with `https://storage.azure.com/.default` scope
3. **Token Management**: Automatic token refresh and caching

## File Structure

- `Program.cs` - Main entry point and argument parsing
- `Sharepoint.cs` - SharePoint API integration and file processing
- `AzureBlob.cs` - Azure Blob Storage upload functionality  
- `FileSystem.cs` - Local file system operations
- `GetConfig.cs` - Configuration file handling
- `settings.json` - Application configuration

## Security Notes

- Store client secrets securely (consider Azure Key Vault for production)
- Use least privilege principle for permissions
- Regularly rotate client secrets
- Monitor application permissions and usage
- Ensure proper RBAC roles are assigned

## Known Issues and Future Features

### Current Known Issues

1. **Thread Timeout Issues**: When running against SharePoint environments with large numbers of files, processing threads may timeout without completing file downloads.

2. **Container Must Exist**: Azure Storage containers must be created manually before running the application - they are not created automatically.

3. **Path Normalization**: The application handles path construction issues but may require manual verification of folder path formats.

4. **Large File Handling**: Very large files (>100MB) may require additional timeout configuration.

### Future Features

- Automatic container creation for Azure Blob Storage
- Improved error recovery and retry mechanisms
- Progress reporting and estimated completion times
- Support for additional cloud storage providers
- Batch processing optimization for large file sets
- Configuration validation and setup wizard

### Contributing

This project is a work in progress. When contributing:

1. Test with small file sets first
2. Verify all authentication and permissions are properly configured
3. Check logs for detailed error information
4. Ensure Azure Storage containers exist before testing blob uploads

### Console Output Variations

Different console outputs will be displayed depending on the settings.json configuration:
- File listing mode vs. download mode
- Recursive vs. single-directory processing
- Folder-only vs. file processing modes