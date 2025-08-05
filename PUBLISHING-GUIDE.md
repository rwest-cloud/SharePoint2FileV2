# Publishing Commands for SharePoint Migration Tool

## Option 1: Single-File Self-Contained (Recommended for Customer Distribution)

### Windows x64 (Most Common) - Recommended
```cmd
dotnet publish -c Release -r win-x64 --self-contained -p:PublishSingleFile=true -o ./publish/win-x64
```
**Result**: Single 65MB executable with all dependencies included. **This is the recommended option.**

### Windows x86 (32-bit)
```cmd
dotnet publish -c Release -r win-x86 --self-contained -p:PublishSingleFile=true -o ./publish/win-x86
```

### Windows ARM64
```cmd
dotnet publish -c Release -r win-arm64 --self-contained -p:PublishSingleFile=true -o ./publish/win-arm64
```

## Option 2: Framework-Dependent Single-File (Requires .NET 8.0 Runtime)

### Framework-Dependent (Smaller file size - ~10MB)
```cmd
dotnet publish -c Release -r win-x64 -p:PublishSingleFile=true -o ./publish/framework-dependent
```
**Result**: Single 10MB executable that requires .NET 8.0 runtime on target machine.

## Option 3: Multi-File Deployment (Development/Testing)
```cmd
dotnet publish -c Release -r win-x64 --self-contained -o ./publish/multi-file
```
**Result**: Multiple DLL files with all dependencies included.

## What Gets Published

### Single-File Self-Contained (Option 1) - **RECOMMENDED**
- **Single executable file** (~65MB)
- **No .NET runtime required** on target machine
- **Includes:** All dependencies, runtime, and application code
- **Files needed:** `Sharepoint-Migrate-Console.exe` + `settings.json`
- **Best for:** Customer distribution, isolated environments
- **Tested and working:** ✅ No dependency issues

### Framework-Dependent Single-File (Option 2)
- **Smaller executable** (~10MB)
- **Requires .NET 8.0 Runtime** on target machine
- **Includes:** Application code and dependencies only
- **Files needed:** `Sharepoint-Migrate-Console.exe` + `settings.json`
- **Best for:** Environments with .NET already installed

### Multi-File Deployment (Option 3)
- **Multiple files** (DLLs and executable)
- **Requires no additional runtime** (self-contained)
- **Includes:** Application code as separate files
- **Best for:** Development and testing

## Files to Include in Distribution

### For Customers (Single-File Self-Contained) - RECOMMENDED
```
📁 SharePoint-Migration-Tool/
├── Sharepoint-Migrate-Console.exe     # Main executable (~65MB)
├── settings.template.json             # Configuration template
├── setup-environment.ps1              # Environment setup script
├── README-CUSTOMER.md                 # Customer documentation
└── LICENSE                            # License file (if applicable)
```

### For Framework-Dependent Single-File
```
📁 SharePoint-Migration-Tool/
├── Sharepoint-Migrate-Console.exe     # Main executable (~10MB)
├── settings.template.json             # Configuration template
├── setup-environment.ps1              # Environment setup script
├── README-CUSTOMER.md                 # Customer documentation
├── install-dotnet.ps1                 # .NET installation script
└── LICENSE                            # License file (if applicable)
```

### For Multi-File Deployment
```
📁 SharePoint-Migration-Tool/
├── Sharepoint-Migrate-Console.exe     # Main executable
├── *.dll                              # Dependencies (multiple files)
├── settings.template.json             # Configuration template
├── setup-environment.ps1              # Environment setup script
├── README-CUSTOMER.md                 # Customer documentation
└── LICENSE                            # License file (if applicable)
```

## Security Considerations

### Variables Handling in Published App

1. **Environment Variables (Recommended)**
   - Credentials stored in OS environment variables
   - Not included in published files
   - Customer sets using `setup-environment.ps1`

2. **Configuration File**
   - Template provided (`settings.template.json`)
   - Customer creates `settings.json` with their values
   - **Never include actual credentials in published package**

3. **Command Line Arguments** (Future Enhancement)
   - Could add support for passing credentials via command line
   - Use SecureString for sensitive parameters

## Distribution Package Creation

### Create Customer Package (Recommended Method)
```cmd
# 1. Publish the single-file self-contained executable
dotnet publish -c Release -r win-x64 --self-contained -p:PublishSingleFile=true -o ./publish/customer-package

# 2. Copy additional files
copy settings.template.json ./publish/customer-package/
copy setup-environment.ps1 ./publish/customer-package/
copy README-CUSTOMER.md ./publish/customer-package/

# 3. Create ZIP file
powershell Compress-Archive -Path ./publish/customer-package/* -DestinationPath SharePoint-Migration-Tool.zip
```

### Create Internal Package (with real settings)
```cmd
# 1. Publish the application
dotnet publish -c Release -r win-x64 --self-contained -p:PublishSingleFile=true -o ./publish/internal-package

# 2. Copy your configured settings.json
copy settings.json ./publish/internal-package/

# 3. Create ZIP file
powershell Compress-Archive -Path ./publish/internal-package/* -DestinationPath SharePoint-Migration-Tool-Internal.zip
```

## Known Issues and Solutions

### JSON Serialization Error (Fixed in v2.0+)
**Problem**: `System.InvalidOperationException: Reflection-based serialization has been disabled`

**Solution**: This has been fixed in the codebase by configuring `JsonSerializerOptions` with `DefaultJsonTypeInfoResolver`. The fix is included in all publishing options.

**Workaround** (if using older versions): Use the multi-file deployment instead of single-file.

## Publishing Best Practices

1. **Use Single-File Self-Contained**: Always use the recommended single-file self-contained option for customer distribution
2. **Test First**: Always test published executable on clean machine
3. **Verify Dependencies**: Ensure all required files are included
4. **Check File Sizes**: Single-file builds are larger (~65MB) but more portable and reliable
5. **Security Review**: Never include real credentials in distributed packages
6. **Documentation**: Provide clear setup instructions for customers
7. **Version Control**: Tag releases and maintain version history

## Quick Start for Customer Distribution

**Best practice command for customer distribution:**
```cmd
dotnet publish -c Release -r win-x64 --self-contained -p:PublishSingleFile=true -o ./publish/customer-release
```

This creates a single `Sharepoint-Migrate-Console.exe` file (~65MB) that works on any Windows x64 machine without requiring .NET installation.
