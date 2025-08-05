using System.Formats.Tar;
using System.Text;
using System.Text.Json;

public class SharePointConfig {
    public EntraInfo entra {get;set;} = new();
    public string logFileName {get;set;} = "";
    public string siteId {get;set;} = "";
    public string driveId {get;set;} = "";
    public string sharePointBaseFolder {get;set;} = "";
    public string targetType {get;set;} = "";
    public string targetBase {get;set;} = "";
    public string blobEndpointUrl {get;set;} = "";
    public string blobContainer {get;set;} = "";
    public string blobBaseAddress {get;set;} = "";
    public bool downloadFiles {get;set;}
    public bool recursive {get;set;}
    public bool foldersOnly {get;set;}

    static public SharePointConfig GetConfig() {
        var options = new JsonSerializerOptions
        {
            PropertyNameCaseInsensitive = true
        };
        options.TypeInfoResolver = new System.Text.Json.Serialization.Metadata.DefaultJsonTypeInfoResolver();
        SharePointConfig sharePointConfig = JsonSerializer.Deserialize<SharePointConfig>(string.Join("",File.ReadAllLines("settings.json",Encoding.UTF8)), options)!;
        
        // Override with environment variables if they exist
        if (!string.IsNullOrEmpty(Environment.GetEnvironmentVariable("ENTRA_CLIENT_ID")))
            sharePointConfig.entra.client_id = Environment.GetEnvironmentVariable("ENTRA_CLIENT_ID")!;
        if (!string.IsNullOrEmpty(Environment.GetEnvironmentVariable("ENTRA_CLIENT_SECRET")))
            sharePointConfig.entra.client_secret = Environment.GetEnvironmentVariable("ENTRA_CLIENT_SECRET")!;
        if (!string.IsNullOrEmpty(Environment.GetEnvironmentVariable("ENTRA_TENANT_ID")))
            sharePointConfig.entra.tenantId = Environment.GetEnvironmentVariable("ENTRA_TENANT_ID")!;
        if (!string.IsNullOrEmpty(Environment.GetEnvironmentVariable("SHAREPOINT_SITE_ID")))
            sharePointConfig.siteId = Environment.GetEnvironmentVariable("SHAREPOINT_SITE_ID")!;
        if (!string.IsNullOrEmpty(Environment.GetEnvironmentVariable("SHAREPOINT_DRIVE_ID")))
            sharePointConfig.driveId = Environment.GetEnvironmentVariable("SHAREPOINT_DRIVE_ID")!;
        if (!string.IsNullOrEmpty(Environment.GetEnvironmentVariable("BLOB_ENDPOINT_URL")))
            sharePointConfig.blobEndpointUrl = Environment.GetEnvironmentVariable("BLOB_ENDPOINT_URL")!;
        if (!string.IsNullOrEmpty(Environment.GetEnvironmentVariable("BLOB_CONTAINER")))
            sharePointConfig.blobContainer = Environment.GetEnvironmentVariable("BLOB_CONTAINER")!;
        if (!string.IsNullOrEmpty(Environment.GetEnvironmentVariable("SHAREPOINT_BASE_FOLDER")))
            sharePointConfig.sharePointBaseFolder = Environment.GetEnvironmentVariable("SHAREPOINT_BASE_FOLDER")!;
        
        switch(sharePointConfig.targetType) {
            case "FileSystem":
                sharePointConfig.targetType = "FileSystem";
                break;
            case "AzureBlob":
                sharePointConfig.targetType = "AzureBlob";
                break;
            default: {
                sharePointConfig.targetType = "FileSystem";
                break;
            }    
        }
        return sharePointConfig;
    }
}

public class EntraInfo {
    public string client_id {get;set;} = "";
    public string client_secret {get;set;} = "";
    public string tenantId {get;set;} = "";
    public string tokenBaseAddress {get;set;} = "";
}