# SharePoint to Azure Blob Migration Tool

This tool migrates files from SharePoint Online to Azure Blob Storage with authentication and progress tracking.

## Distribution Options

### Option 1: Self-Contained Executable (Recommended)
The self-contained version includes all dependencies and doesn't require .NET installation.

**Files included:**
- `SharePoint-Migrate-Console.exe` - Main executable
- `settings.template.json` - Configuration template
- `setup-environment.ps1` - Environment setup script
- `README-CUSTOMER.md` - This file

### Option 2: Framework-Dependent
Requires .NET 8.0 Runtime installed on target machine.

## Security & Configuration

### Configuration File Setup (Recommended)
The PowerShell setup script creates a secure `settings.json` configuration file:

1. Run the enhanced setup script: `powershell -ExecutionPolicy Bypass -File setup-environment.ps1`
2. Enter your Entra ID credentials when prompted
3. **NEW**: Simply provide your SharePoint site URL (e.g., `https://contoso.sharepoint.com/sites/mysite`)
4. The script will automatically discover the site and let you choose from available drives
5. Choose migration target:
   - **Local File System**: Copy files to a local directory
   - **Azure Blob Storage**: Upload files to Azure Blob Storage
6. Complete the configuration with target-specific details
7. Run the application: `SharePoint-Migrate-Console.exe`

The automated discovery feature uses the SharePoint URL you already know, and supports both local and cloud migration targets!

### Configuration File Method
If you prefer using a configuration file:

1. Copy `settings.template.json` to `settings.json`
2. Replace placeholder values with your actual configuration
3. **⚠️ WARNING: Never commit or share files containing real credentials**

## Required Configuration Values

| Variable | JSON Property | Description |
|----------|---------------|-------------|
| Client ID | `entra.client_id` | Azure App Registration Client ID |
| Client Secret | `entra.client_secret` | Azure App Registration Client Secret |
| Tenant ID | `entra.tenantId` | Azure AD Tenant ID |
| Site ID | `siteId` | SharePoint Site ID |
| Drive ID | `driveId` | SharePoint Drive ID |
| Target Type | `targetType` | Migration target: `"FileSystem"` or `"AzureBlob"` |
| Target Base | `targetBase` | For FileSystem: local directory path (e.g., `"C:\\SharePointMigration"`) |
| Blob Endpoint | `blobEndpointUrl` | For AzureBlob: Azure Storage Account URL |
| Blob Container | `blobContainer` | For AzureBlob: Azure Blob Container Name |
| Base Folder | `sharePointBaseFolder` | SharePoint folder to migrate. Use empty string `""` for root directory, or folder name like `"Documents"` or `"Bicep"` for specific folders |

## Usage

### Automated Setup (Recommended)
The PowerShell setup script creates a `settings.json` configuration file with automatic SharePoint discovery:

```cmd
# Run the enhanced setup script with URL-based discovery
powershell -ExecutionPolicy Bypass -File setup-environment.ps1

# The script will:
# 1. Collect your Entra ID credentials
# 2. Ask for your SharePoint site URL (e.g., https://contoso.sharepoint.com/sites/mysite)
# 3. Automatically discover the site and available drives
# 4. Let you select from the discovered drives
# 5. Choose migration target (Local File System or Azure Blob Storage)
# 6. Create a settings.json configuration file

# Run the migration
SharePoint-Migrate-Console.exe

# Clean up after migration (recommended)
Remove-Item settings.json
```

### Manual Setup (Alternative)
If you prefer to configure manually or automatic discovery fails:

```cmd
# Set up configuration file manually
powershell -ExecutionPolicy Bypass -File setup-environment.ps1
# Choose 'n' when prompted for automatic discovery

# Run the migration
SharePoint-Migrate-Console.exe
```

### Using Configuration File
```cmd
# Edit settings.json with your values
notepad settings.json

# Run the migration
SharePoint-Migrate-Console.exe
```

### Additional Options
```cmd
# Find available drives
SharePoint-Migrate-Console.exe --findDriveId

# Get help
SharePoint-Migrate-Console.exe --help
```

## Prerequisites

### Azure App Registration
1. Create an Azure App Registration
2. Grant SharePoint permissions:
   - `Sites.Read.All`
   - `Files.Read.All`
3. Note the Client ID, Client Secret, and Tenant ID

### Azure Storage Account
1. Create an Azure Storage Account
2. Create a blob container
3. Note the storage account URL and container name

### SharePoint Online
1. Identify the SharePoint site and drive
2. Use `--findDriveId` to list available drives
3. Note the Site ID and Drive ID

## Configuration Examples

### SharePoint Base Folder Settings
The `sharePointBaseFolder` setting determines which SharePoint directory to migrate:

```json
{
   "sharePointBaseFolder": ""          // Root directory (all files/folders)
}
```

```json
{
   "sharePointBaseFolder": "Documents" // Specific folder named "Documents"
}
```

```json
{
   "sharePointBaseFolder": "Bicep"     // Specific folder named "Bicep"
}
```

**Important Notes:**
- Use empty string `""` for root directory access
- Use folder name only (no leading/trailing slashes needed)
- Leading slashes are automatically handled by the application

## Output

The tool creates a `Files.txt` log file with migration progress and results.

## Troubleshooting

### Common Issues

1. **Authentication Failed**
   - Verify Client ID, Client Secret, and Tenant ID
   - Check Azure App Registration permissions

2. **No Files Found**
   - Verify Site ID and Drive ID are correct
   - Check SharePoint Base Folder configuration:
     - Use empty string `""` for root directory
     - Use folder name without slashes for specific folders (e.g., `"Documents"`, `"Bicep"`)
     - Leading/trailing slashes are automatically handled
   - Use `--findDriveId` to list available drives

3. **Upload Failures**
   - Verify Azure Storage Account URL and container name
   - Check storage account permissions
   - Ensure blob container exists

### Debug Information
The application outputs debug information including:
- Token acquisition status
- Constructed API paths
- File discovery results
- Upload attempts and results

## Security Best Practices

1. **Use Environment Variables**: Store credentials in environment variables, not files
2. **Limit Permissions**: Grant minimal required permissions to Azure App Registration
3. **Rotate Secrets**: Regularly rotate client secrets
4. **Network Security**: Run from secure networks only
5. **Log Security**: Protect log files as they may contain sensitive paths

## Support

For issues or questions, contact your system administrator or the tool provider.
