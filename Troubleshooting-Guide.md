# Troubleshooting Guide - Power Platform Agent Quarantine Management Connector

This guide helps resolve common issues when implementing and using the Power Platform Agent Quarantine Management custom connector.

## � **CRITICAL ISSUE #1: Microsoft Documentation Error**

**Problem**: Following Microsoft's official documentation results in 404 errors.

**Root Cause**: Microsoft's official API documentation contains **INCORRECT** base URLs.

**Microsoft Documentation Shows (WRONG)**:
```
❌ https://api.powerplatform.com/powervirtualagents/environments/{id}/bots/{id}/api/botQuarantine
```

**Actual Working Endpoints (CORRECT)**:
```
✅ https://api.powerplatform.com/copilotstudio/environments/{id}/bots/{id}/api/botQuarantine
```

**Solution**: Always use `/copilotstudio/` namespace, NOT `/powervirtualagents/`. This connector already uses the correct endpoints.

**Verification**: The swagger file in this repository has `"basePath": "/copilotstudio"` which is correct.

---

## �🔍 Other Common Issues and Solutions

### 1. Permission "CopilotStudio.AdminActions.Invoke" Not Found

**Problem**: When trying to add API permissions to your app registration, you can't find the Power Platform API or the CopilotStudio.AdminActions.Invoke permission.

**Solution**:
1. Ensure you've registered the Power Platform API service principal:
   ```powershell
   New-MgServicePrincipal -AppId 8578e004-a5c6-46e7-913e-12f58912df43 -DisplayName "Power Platform API"
   ```
2. Wait 5-10 minutes after registration for propagation
3. Refresh your browser and try again
4. Look under "APIs my organization uses" not "Microsoft APIs"

**Verification**:
- Run the provided PowerShell script `Register-PowerPlatformAPI.ps1`
- Check that the service principal exists in Azure AD > Enterprise applications

---

### 2. Authentication Failures in Custom Connector

**Problem**: Getting 401 Unauthorized or authentication errors when testing the connector.

**Possible Causes and Solutions**:

#### Missing Redirect URI
- **Fix**: Add `https://global.consent.azure-apim.net/redirect` to your app registration's redirect URIs

#### Incorrect Token Configuration
- **Fix**: In app registration Authentication settings, enable:
  - ✅ Access tokens (used for implicit flows)
  - ✅ ID tokens (used for implicit and hybrid flows)

#### Missing Admin Consent
- **Fix**: Grant admin consent for the CopilotStudio.AdminActions.Invoke permission

#### Expired Client Secret
- **Fix**: Generate a new client secret and update the custom connector configuration

#### Wrong Resource URL
- **Fix**: Ensure Resource URL in connector security settings is: `https://api.powerplatform.com/`

---

### 3. API Endpoint Errors (404 Not Found)

**Problem**: Getting 404 errors when calling the API endpoints.

**Solution**:
1. **Verify Environment ID**:
   - Get from Power Platform Admin Center
   - Format: `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`
   
2. **Verify Bot ID**:
   - Get from Copilot Studio URL or Settings
   - Format: `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`

3. **Check Base URL**:
   - Should be: `https://api.powerplatform.com/copilotstudio/`
   - NOT: `https://api.powerplatform.com/powervirtualagents/` (this is wrong in Microsoft docs)

4. **Verify API Version**:
   - Use: `2022-03-01-preview`

**How to Find IDs**:

Environment ID:
```
https://admin.powerplatform.microsoft.com/environments/{ENVIRONMENT-ID}/settings
```

Bot ID:
```
https://copilotstudio.microsoft.com/environments/{ENV-ID}/bots/{BOT-ID}/
```

---

### 4. Forbidden Errors (403)

**Problem**: Getting 403 Forbidden when calling API endpoints.

**Root Causes**:

#### Insufficient User Permissions
- **Required Role**: System Administrator in the environment
- **Fix**: Assign proper role in Power Platform Admin Center

#### Missing API Permission
- **Fix**: Ensure CopilotStudio.AdminActions.Invoke is granted and consented

#### Wrong Scope in Token Request
- **Fix**: Verify scope in connector: `https://api.powerplatform.com/CopilotStudio.AdminActions.Invoke`

---

### 5. Custom Connector Import Issues

**Problem**: Errors when importing the swagger file.

**Common Issues**:

#### Invalid JSON
- **Fix**: Validate JSON syntax using an online JSON validator
- **Check**: Ensure no trailing commas or syntax errors

#### Unsupported OpenAPI Version
- **Fix**: The swagger file uses OpenAPI 2.0 (should work with Power Platform)

#### Large File Size
- **Fix**: Remove unnecessary comments or examples if file is too large

---

### 6. Power Automate Flow Failures

**Problem**: Flows using the connector fail or timeout.

**Debugging Steps**:

1. **Check Flow Run History**:
   - Look for specific error messages
   - Check which action failed

2. **Verify Connection**:
   - Test the connection in the custom connector
   - Re-authenticate if needed

3. **Parameter Validation**:
   - Ensure Environment ID and Bot ID are valid GUIDs
   - Check for extra spaces or formatting issues

4. **Rate Limiting**:
   - Add delays between multiple API calls
   - Implement retry logic for 429 errors

---

### 7. Bot Not Found Errors

**Problem**: API returns that the bot doesn't exist.

**Verification Steps**:

1. **Check Bot Exists**:
   - Verify in Copilot Studio
   - Ensure it's in the correct environment

2. **Check Bot Status**:
   - Bot might be deleted or disabled
   - Check if bot is shared with your account

3. **Environment Access**:
   - Verify you have access to the environment
   - Check environment type (default, sandbox, production)

---

### 8. Token Refresh Issues

**Problem**: Connector works initially but fails after some time.

**Solution**:
1. **Check Token Expiration**:
   - Azure AD tokens expire (usually 1 hour)
   - Custom connector should handle refresh automatically

2. **Verify Refresh Token Configuration**:
   - Ensure app registration allows refresh tokens
   - Check that offline_access scope is included if needed

3. **Re-authenticate**:
   - Delete and recreate the connection
   - Test with fresh authentication

---

## 🔧 Diagnostic Tools

### PowerShell Diagnostic Script

```powershell
# Quick diagnostic script
$tenantId = "YOUR-TENANT-ID"
$appId = "YOUR-APP-ID"
$powerPlatformAppId = "8578e004-a5c6-46e7-913e-12f58912df43"

# Check if Power Platform API service principal exists
Connect-MgGraph -TenantId $tenantId
$sp = Get-MgServicePrincipal -Filter "appId eq '$powerPlatformAppId'"
if ($sp) {
    Write-Host "✅ Power Platform API service principal exists" -ForegroundColor Green
} else {
    Write-Host "❌ Power Platform API service principal missing" -ForegroundColor Red
}

# Check app registration permissions
$app = Get-MgApplication -Filter "appId eq '$appId'"
if ($app) {
    Write-Host "✅ App registration found" -ForegroundColor Green
    # Add more checks as needed
} else {
    Write-Host "❌ App registration not found" -ForegroundColor Red
}
```

### Test API Endpoints Manually

Use tools like Postman or PowerShell to test endpoints directly:

```powershell
$headers = @{
    'Authorization' = 'Bearer YOUR-ACCESS-TOKEN'
    'Content-Type' = 'application/json'
}

$uri = "https://api.powerplatform.com/copilotstudio/environments/ENV-ID/bots/BOT-ID/api/botQuarantine?api-version=2022-03-01-preview"

try {
    $response = Invoke-RestMethod -Uri $uri -Headers $headers -Method GET
    Write-Host "✅ API call successful" -ForegroundColor Green
    $response | ConvertTo-Json
} catch {
    Write-Host "❌ API call failed: $($_.Exception.Message)" -ForegroundColor Red
    # If you get 404, check if you're using /copilotstudio/ not /powervirtualagents/
}
```

---

## 📞 Getting Help

### Before Seeking Help

1. ✅ Check this troubleshooting guide
2. ✅ Verify all prerequisites are met
3. ✅ Test with the diagnostic tools above
4. ✅ Check Power Platform service health
5. ✅ Review error messages carefully

### Information to Provide

When reporting issues, include:

- **Error Message**: Exact error text and codes
- **Steps to Reproduce**: What you were doing when the error occurred
- **Environment Details**: 
  - Tenant type (commercial, GCC, etc.)
  - Power Platform environment type
  - User roles and permissions
- **Screenshots**: Error dialogs, configuration screens
- **Timing**: When did it last work? What changed?

### Support Channels

1. **GitHub Issues**: For bugs and feature requests
2. **Power Platform Community**: For general questions
3. **Microsoft Support**: For critical production issues
4. **Organization IT Support**: For permission and access issues

---

## 🎯 Best Practices to Avoid Issues

1. **Use Service Accounts**: Create dedicated service accounts for connector authentication
2. **Monitor Expiration**: Set up alerts for client secret expiration
3. **Test Regularly**: Implement health checks for your flows
4. **Document IDs**: Keep a record of environment and bot IDs
5. **Version Control**: Track changes to your connector configuration
6. **Backup Configurations**: Export and backup your custom connector

---

**💡 Tip**: Many issues can be prevented by following the implementation guide step-by-step and not skipping the waiting periods for service principal propagation.