# Power Platform Agent Quarantine Management Custom Connector

A Power Platform custom connector that enables administrators to manage Copilot Studio (Power Virtual Agents) quarantine status programmatically through Power Automate flows.

## � **Why This Connector Exists - Microsoft Documentation Bug**

**The primary reason for creating this connector is to fix a critical error in Microsoft's official documentation.**

Microsoft's official API documentation shows **INCORRECT** base URLs:
```
❌ WRONG: https://api.powerplatform.com/powervirtualagents/environments/{id}/bots/{id}/api/botQuarantine
```

The **ACTUAL WORKING** endpoints use:
```
✅ CORRECT: https://api.powerplatform.com/copilotstudio/environments/{id}/bots/{id}/api/botQuarantine
```

**This connector uses the correct `/copilotstudio/` namespace that actually works, unlike the documented `/powervirtualagents/` path.**

## �🚀 Features

- **Get Quarantine Status**: Check if an agent is currently quarantined
- **Quarantine Agent**: Prevent end users from accessing an agent
- **Unquarantine Agent**: Restore agent access for end users
- **Integration Ready**: Use in Power Automate flows for automated governance

## 📋 Prerequisites

- Power Platform Administrator or Global Administrator permissions
- PowerShell with Microsoft Graph module
- Power Platform environment with Copilot Studio enabled
- Azure AD app registration with appropriate permissions

## 🎯 Use Cases

- **Automated Compliance**: Quarantine agents that don't meet organizational standards
- **Incident Response**: Quickly disable problematic agents
- **Governance Workflows**: Implement approval processes for agent deployment
- **Scheduled Maintenance**: Temporarily disable agents during updates

## 📁 Repository Contents

- `Agents-Management-Connector.swagger.json` - OpenAPI definition for the custom connector (with CORRECT endpoints)
- `Implementation-Guide.md` - Complete step-by-step implementation guide
- `Register-PowerPlatformAPI.ps1` - PowerShell script to register the Power Platform API service principal
- `Troubleshooting-Guide.md` - Common issues and solutions
- `Power-Automate-Examples.md` - Example flows and integration patterns
- `Microsoft-Documentation-Bug-Report.md` - **Detailed documentation of the Microsoft API endpoint bug**
- `README.md` - This file

## 🛠 Quick Start

1. **Register Power Platform API Service Principal**
   ```powershell
   Install-Module Microsoft.Graph -Scope CurrentUser -Repository PSGallery -Force
   Connect-MgGraph -Scopes "Application.ReadWrite.All"
   New-MgServicePrincipal -AppId 8578e004-a5c6-46e7-913e-12f58912df43 -DisplayName "Power Platform API"
   ```

2. **Create Azure AD App Registration**
   - Navigate to Azure Portal > App registrations
   - Create new registration with appropriate settings
   - Add `CopilotStudio.AdminActions.Invoke` permission

3. **Import Custom Connector**
   - Upload the swagger file to Power Platform
   - Configure OAuth 2.0 authentication
   - Test the connection

4. **Use in Power Automate**
   - Add connector actions to your flows
   - Provide environment ID and bot ID
   - Implement your governance logic

## 📚 Documentation

- **[Implementation Guide](Implementation-Guide.md)** - Complete step-by-step setup instructions
- **[Microsoft Documentation Bug Report](Microsoft-Documentation-Bug-Report.md)** - **⚠️ CRITICAL: Details about the Microsoft API documentation error**
- **[Troubleshooting Guide](Troubleshooting-Guide.md)** - Common issues and solutions  
- **[Power Automate Examples](Power-Automate-Examples.md)** - Flow templates and integration patterns
- **[PowerShell Script](Register-PowerPlatformAPI.ps1)** - Automated service principal registration

## 🔗 API Endpoints

The connector uses these Power Platform API endpoints:

| Operation | Method | Endpoint |
|-----------|--------|----------|
| Get Status | GET | `/copilotstudio/environments/{id}/bots/{id}/api/botQuarantine` |
| Quarantine | POST | `/copilotstudio/environments/{id}/bots/{id}/api/botQuarantine/SetAsQuarantined` |
| Unquarantine | POST | `/copilotstudio/environments/{id}/bots/{id}/api/botQuarantine/SetAsUnquarantined` |

> **⚠️ Note**: Microsoft's documentation incorrectly shows `/powervirtualagents/` but the working API uses `/copilotstudio/`

## ⚠️ Important Notes

- **🐛 Microsoft Documentation Bug**: The official documentation shows incorrect `/powervirtualagents/` namespace. The actual working API uses `/copilotstudio/`
- **Service Principal Required**: You must register the Power Platform API service principal before the required permission appears in app registrations
- **Admin Permissions**: This connector requires administrative permissions to manage agent quarantine status
- **Tested and Working**: This connector uses the correct API endpoints that have been verified to work

## 🔐 Security Considerations

- Only grant access to users who need to manage agent quarantine status
- Implement approval workflows for quarantine actions
- Regularly audit connector usage
- Monitor through Power Platform admin center

## 🐛 Troubleshooting

### Permission Not Found
- Ensure Power Platform API service principal is registered
- Wait a few minutes after registration before adding permissions

### Authentication Failures
- Verify redirect URI configuration
- Check admin consent is granted
- Ensure client secret is valid

### API Errors
- Verify environment ID and bot ID are correct
- Check user has appropriate permissions
- Confirm bot exists in specified environment

## 📸 Screenshots Needed

To make this guide more comprehensive, please consider adding screenshots for:

1. **Azure AD App Registration**
   - App registration creation page
   - API permissions configuration
   - Admin consent granted confirmation

2. **Custom Connector Configuration**
   - Import swagger file interface
   - Security configuration page
   - Test connection results

3. **Power Automate Integration**
   - Adding connector to flow
   - Action configuration
   - Example flow structure

4. **Agent Quarantine Experience**
   - Quarantined agent message in Copilot Studio
   - Before/after quarantine status

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙋‍♂️ Support

- Review the [Implementation Guide](Implementation-Guide.md)
- Check [Issues](../../issues) for known problems
- Submit new issues for bugs or feature requests
- Contact your Power Platform administrator for permission issues

## 🏷️ Tags

`power-platform` `copilot-studio` `power-virtual-agents` `custom-connector` `power-automate` `governance` `administration`

---

**⚡ Made with Power Platform | 🤖 For Copilot Studio Governance**