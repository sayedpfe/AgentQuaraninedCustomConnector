# Power Platform Agent Quarantine Management Custom Connector - Implementation Guide

This guide provides step-by-step instructions for implementing a custom connector to manage Power Virtual Agents (Copilot Studio) quarantine status in your tenant.

## ⚠️ **CRITICAL: Microsoft Documentation Error**

**Important Notice**: The official Microsoft documentation for these APIs contains incorrect base URLs. The documentation shows endpoints like:

❌ **WRONG (from Microsoft Docs)**:
```
https://api.powerplatform.com/powervirtualagents/environments/{EnvironmentId}/bots/{BotId}/api/botQuarantine
```

✅ **CORRECT (actual working endpoints)**:
```
https://api.powerplatform.com/copilotstudio/environments/{EnvironmentId}/bots/{BotId}/api/botQuarantine
```

**The correct namespace is `copilotstudio`, NOT `powervirtualagents`.** This connector uses the correct endpoints that actually work.

## Overview

This custom connector allows you to:
- Check the quarantine status of Copilot Studio agents
- Quarantine agents to prevent end-user access
- Unquarantine agents to restore end-user access

## Prerequisites

- Power Platform Administrator or Global Administrator permissions
- PowerShell with Microsoft Graph module
- Power Platform environment with Copilot Studio enabled

## Step 1: Register Power Platform API Service Principal

The Power Platform API service principal must be registered in your tenant before you can use the required permissions.

### 1.1 Install Microsoft Graph PowerShell Module

```powershell
# Install the Microsoft Graph PowerShell SDK module
Install-Module Microsoft.Graph -Scope CurrentUser -Repository PSGallery -Force
```

### 1.2 Connect and Register Service Principal

```powershell
# Connect to Microsoft Graph
Connect-MgGraph -Scopes "Application.ReadWrite.All"

# Register the Power Platform API service principal
New-MgServicePrincipal -AppId 8578e004-a5c6-46e7-913e-12f58912df43 -DisplayName "Power Platform API"
```

**Expected Output:**
```
DisplayName: Power Platform API
AppId: 8578e004-a5c6-46e7-913e-12f58912df43
```

## Step 2: Create App Registration

### 2.1 Navigate to Azure Portal
1. Go to [Azure Portal](https://portal.azure.com)
2. Navigate to **Azure Active Directory** > **App registrations**
3. Click **New registration**

### 2.2 Configure App Registration
- **Name**: `Copilot Studio Agent Management Connector`
- **Supported account types**: `Accounts in this organizational directory only`
- **Redirect URI**: Leave empty for now
- Click **Register**

### 2.3 Note Important Values
After registration, copy these values:
- **Application (client) ID**
- **Directory (tenant) ID**

## Step 3: Configure API Permissions

### 3.1 Add Required Permissions
1. In your app registration, go to **API permissions**
2. Click **Add a permission**
3. Select **APIs my organization uses**
4. Search for **Power Platform API** (should now appear after Step 1)
5. Select **Power Platform API**
6. Choose **Delegated permissions**
7. Select **CopilotStudio.AdminActions.Invoke**
8. Click **Add permissions**

### 3.2 Grant Admin Consent
1. Click **Grant admin consent for [Your Tenant]**
2. Confirm by clicking **Yes**

## Step 4: Configure Authentication

### 4.1 Add Redirect URI
1. Go to **Authentication** in your app registration
2. Click **Add a platform**
3. Select **Web**
4. Add redirect URI: `https://global.consent.azure-apim.net/redirect`
5. Click **Configure**

### 4.2 Configure Token Settings
1. In the **Authentication** section, check:
   - ✅ **Access tokens (used for implicit flows)**
   - ✅ **ID tokens (used for implicit and hybrid flows)**

## Step 5: Create Custom Connector

### 5.1 Import Swagger Definition
1. Go to [Power Platform Admin Center](https://admin.powerplatform.microsoft.com)
2. Select your environment
3. Go to **Custom Connectors** in the left navigation
4. Click **New custom connector** > **Import an OpenAPI file**
5. Upload the `Agents-Management-Connector.swagger.json` file
6. Provide a name: `Agent Quarantine Management`

### 5.2 Configure Security
1. In the **Security** tab:
   - **Authentication type**: `OAuth 2.0`
   - **Identity Provider**: `Azure Active Directory`
   - **Client ID**: Your app registration client ID from Step 2.3
   - **Client secret**: Generate a new client secret in your app registration
   - **Resource URL**: `https://api.powerplatform.com/`
   - **Scope**: `https://api.powerplatform.com/CopilotStudio.AdminActions.Invoke`

### 5.3 Test the Connector
1. Go to the **Test** tab
2. Create a new connection
3. Authenticate with your admin account
4. Test one of the operations (you'll need a valid environment ID and bot ID)

## Step 6: Use in Power Automate Flow

### 6.1 Create a New Flow
1. Go to [Power Automate](https://make.powerautomate.com)
2. Create a new **Instant cloud flow**
3. Choose a trigger (e.g., "Manually trigger a flow")

### 6.2 Add Connector Actions
1. Add a new step
2. Search for your custom connector: "Agent Quarantine Management"
3. Choose one of the available actions:
   - **Get Bot Quarantine Status**
   - **Set Bot As Quarantined**
   - **Set Bot As Unquarantined**

### 6.3 Configure Action Parameters
For each action, you'll need to provide:
- **Environment ID**: The GUID of your Power Platform environment
- **Bot ID**: The GUID of your Copilot Studio agent
- **API Version**: Use `2022-03-01-preview`

## Step 7: Finding Environment and Bot IDs

### 7.1 Environment ID
1. Go to [Power Platform Admin Center](https://admin.powerplatform.microsoft.com)
2. Select **Environments**
3. Click on your environment
4. Copy the **Environment ID** from the URL or environment details

### 7.2 Bot ID
1. Go to [Copilot Studio](https://copilotstudio.microsoft.com)
2. Select your agent
3. Go to **Settings** > **General**
4. Copy the **Bot ID** from the details

Alternatively, you can find the Bot ID in the URL when editing an agent:
`https://copilotstudio.microsoft.com/environments/{environmentId}/bots/{botId}/...`

## API Endpoints

**🚨 IMPORTANT**: The Microsoft documentation shows incorrect base URLs. Use these CORRECT endpoints:

### Get Quarantine Status
```
GET https://api.powerplatform.com/copilotstudio/environments/{EnvironmentId}/bots/{BotId}/api/botQuarantine?api-version=2022-03-01-preview
```

### Set Bot As Quarantined
```
POST https://api.powerplatform.com/copilotstudio/environments/{EnvironmentId}/bots/{BotId}/api/botQuarantine/SetAsQuarantined?api-version=2022-03-01-preview
```

### Set Bot As Unquarantined
```
POST https://api.powerplatform.com/copilotstudio/environments/{EnvironmentId}/bots/{BotId}/api/botQuarantine/SetAsUnquarantined?api-version=2022-03-01-preview
```

**Note**: Microsoft's official documentation incorrectly shows `/powervirtualagents/` in the path, but the actual working API uses `/copilotstudio/`.

## Expected Agent Maker Experience

When an agent is quarantined, the agent maker will see a message in Copilot Studio indicating that the agent is not available for end users. This helps administrators control agent availability across the organization.

## Troubleshooting

### Common Issues and Solutions

1. **Permission Not Found Error**
   - Ensure you've completed Step 1 to register the Power Platform API service principal
   - Wait a few minutes after registration before attempting to add permissions

2. **Authentication Failures**
   - Verify the redirect URI is correctly configured
   - Ensure admin consent has been granted for the API permissions
   - Check that the client secret hasn't expired

3. **404 Not Found Errors**
   - Verify the environment ID and bot ID are correct
   - Ensure the bot exists in the specified environment
   - Confirm you have the necessary permissions to manage the bot

4. **403 Forbidden Errors**
   - Check that the user account has appropriate permissions
   - Verify the CopilotStudio.AdminActions.Invoke permission is granted

## Security Considerations

- Only grant access to users who need to manage agent quarantine status
- Regularly review and audit the usage of this connector
- Consider implementing approval workflows for quarantine actions
- Monitor the connector usage through Power Platform admin center

## Additional Resources

- [Power Platform API Documentation](https://learn.microsoft.com/rest/api/power-platform/)
- [Custom Connectors Documentation](https://learn.microsoft.com/connectors/custom-connectors/)
- [Copilot Studio Admin Documentation](https://learn.microsoft.com/microsoft-copilot-studio/admin-and-governance)

## Support

For issues or questions:
1. Check the troubleshooting section above
2. Review Power Platform service health
3. Contact your organization's Power Platform administrator
4. Submit issues to this GitHub repository

---

**Note**: This connector requires administrative permissions and should be used responsibly. Quarantining agents will prevent end users from accessing them, which may impact business operations.