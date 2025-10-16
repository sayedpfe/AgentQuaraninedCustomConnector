# Microsoft Documentation Bug Report - Power Platform API Endpoints

## 🐛 Critical Issue: Incorrect API Endpoints in Official Microsoft Documentation

This document reports a critical error in Microsoft's official Power Platform API documentation that prevents developers from successfully implementing bot quarantine management functionality.

## 📍 Problem Location

**Affected Documentation Pages:**
- [Bots - Get Bot Quarantine Status](https://learn.microsoft.com/rest/api/power-platform/powervirtualagents/bots/get-bot-quarantine-status)
- [Bots - Set Bot As Quarantined](https://learn.microsoft.com/rest/api/power-platform/powervirtualagents/bots/set-bot-as-quarantined)  
- [Bots - Set Bot As Unquarantined](https://learn.microsoft.com/rest/api/power-platform/powervirtualagents/bots/set-bot-as-unquarantined)

## ❌ What Microsoft Documentation Shows (INCORRECT)

```
GET https://api.powerplatform.com/powervirtualagents/environments/{EnvironmentId}/bots/{BotId}/api/botQuarantine?api-version=2022-03-01-preview

POST https://api.powerplatform.com/powervirtualagents/environments/{EnvironmentId}/bots/{BotId}/api/botQuarantine/SetAsQuarantined?api-version=2022-03-01-preview

POST https://api.powerplatform.com/powervirtualagents/environments/{EnvironmentId}/bots/{BotId}/api/botQuarantine/SetAsUnquarantined?api-version=2022-03-01-preview
```

## ✅ Actual Working Endpoints (CORRECT)

```
GET https://api.powerplatform.com/copilotstudio/environments/{EnvironmentId}/bots/{BotId}/api/botQuarantine?api-version=2022-03-01-preview

POST https://api.powerplatform.com/copilotstudio/environments/{EnvironmentId}/bots/{BotId}/api/botQuarantine/SetAsQuarantined?api-version=2022-03-01-preview

POST https://api.powerplatform.com/copilotstudio/environments/{EnvironmentId}/bots/{BotId}/api/botQuarantine/SetAsUnquarantined?api-version=2022-03-01-preview
```

## 🔍 The Issue

**Incorrect Namespace**: `/powervirtualagents/` → **Should be**: `/copilotstudio/`

## 💥 Impact

Following the official Microsoft documentation results in:
- **HTTP 404 Not Found** errors
- Failed custom connector implementations
- Wasted development time
- Confused developers
- Non-functional Power Automate flows

## 🧪 Verification

You can verify this issue by testing both endpoints:

### Test the Documented (Wrong) Endpoint
```powershell
# This will return 404 Not Found
$uri = "https://api.powerplatform.com/powervirtualagents/environments/YOUR-ENV-ID/bots/YOUR-BOT-ID/api/botQuarantine?api-version=2022-03-01-preview"
Invoke-RestMethod -Uri $uri -Headers $headers -Method GET
```

### Test the Correct Endpoint  
```powershell
# This will work correctly
$uri = "https://api.powerplatform.com/copilotstudio/environments/YOUR-ENV-ID/bots/YOUR-BOT-ID/api/botQuarantine?api-version=2022-03-01-preview"
Invoke-RestMethod -Uri $uri -Headers $headers -Method GET
```

## 📅 Discovery Timeline

- **Issue Discovered**: During custom connector implementation
- **Root Cause Identified**: Namespace mismatch between documentation and actual API
- **Workaround Created**: This repository with correct endpoints
- **Status**: Microsoft documentation still incorrect as of October 2024

## 🔄 Historical Context

This appears to be related to the rebranding from "Power Virtual Agents" to "Copilot Studio". While the product was renamed, the API namespace was updated to `/copilotstudio/`, but the documentation was not updated to reflect this change.

## 💡 Workaround Solution

This repository provides a working custom connector with the correct endpoints:
- ✅ Uses `/copilotstudio/` namespace
- ✅ Tested and verified to work
- ✅ Complete implementation guide
- ✅ Troubleshooting documentation

## 📞 Recommendation for Microsoft

**Immediate Action Required**:
1. Update all affected documentation pages to use `/copilotstudio/` namespace
2. Add redirection from old endpoints to new ones (if possible)
3. Update any code samples in documentation
4. Test all documented endpoints before publication
5. Add validation process to prevent similar issues

## 🤝 Community Impact

**Why This Matters**:
- Developers rely on accurate documentation
- Incorrect documentation breaks automation scenarios
- Time wasted on troubleshooting reduces productivity
- Affects enterprise customers implementing governance

## 📋 Evidence for Microsoft Support

**Error Response from Documented Endpoint**:
```json
{
  "error": {
    "code": "NotFound",
    "message": "The requested resource was not found."
  }
}
```

**Successful Response from Correct Endpoint**:
```json
{
  "isQuarantined": false,
  "quarantineReason": null,
  "quarantineDate": null,
  "lastModified": "2024-10-16T10:30:00Z",
  "modifiedBy": "admin@contoso.com"
}
```

## 🎯 How to Report This to Microsoft

1. **GitHub Issues**: Report on Microsoft Learn documentation repository
2. **Microsoft Q&A**: Post in Power Platform community
3. **Support Ticket**: Create official support request
4. **UserVoice**: Submit feedback for documentation improvement

## 📝 Related Issues

This documentation bug may affect other Power Platform APIs that underwent similar rebranding. Developers should verify all endpoints when working with Copilot Studio (formerly Power Virtual Agents) APIs.

---

**⚡ Quick Fix**: Use this repository's custom connector which has the correct endpoints and works immediately.

**📚 Long-term**: Microsoft needs to fix their documentation to prevent this issue for other developers.

---

*This document serves as evidence and reference for the Microsoft documentation bug. Feel free to reference it when reporting the issue to Microsoft or helping other developers who encounter the same problem.*