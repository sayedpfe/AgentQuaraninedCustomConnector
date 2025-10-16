# Power Platform API Service Principal Registration Script
# This script registers the Power Platform API service principal in your tenant
# Required for accessing CopilotStudio.AdminActions.Invoke permission

Write-Host "=== Power Platform API Service Principal Registration ===" -ForegroundColor Cyan
Write-Host ""

# Check if Microsoft.Graph module is installed
Write-Host "Checking Microsoft.Graph module..." -ForegroundColor Yellow
$graphModule = Get-Module -ListAvailable -Name Microsoft.Graph
if (-not $graphModule) {
    Write-Host "Microsoft.Graph module not found. Installing..." -ForegroundColor Yellow
    try {
        Install-Module Microsoft.Graph -Scope CurrentUser -Repository PSGallery -Force
        Write-Host "✅ Microsoft.Graph module installed successfully" -ForegroundColor Green
    }
    catch {
        Write-Host "❌ Failed to install Microsoft.Graph module: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
}
else {
    Write-Host "✅ Microsoft.Graph module is already installed" -ForegroundColor Green
}

Write-Host ""

# Connect to Microsoft Graph
Write-Host "Connecting to Microsoft Graph..." -ForegroundColor Yellow
Write-Host "Note: You'll be prompted to sign in with an account that has Global Administrator or Cloud Application Administrator permissions." -ForegroundColor Cyan

try {
    Connect-MgGraph -Scopes "Application.ReadWrite.All" -NoWelcome
    Write-Host "✅ Connected to Microsoft Graph successfully" -ForegroundColor Green
}
catch {
    Write-Host "❌ Failed to connect to Microsoft Graph: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Check if Power Platform API service principal already exists
Write-Host "Checking if Power Platform API service principal already exists..." -ForegroundColor Yellow
$powerPlatformAppId = "8578e004-a5c6-46e7-913e-12f58912df43"

try {
    $existingSP = Get-MgServicePrincipal -Filter "appId eq '$powerPlatformAppId'"
    
    if ($existingSP) {
        Write-Host "ℹ️  Power Platform API service principal already exists:" -ForegroundColor Blue
        Write-Host "   Display Name: $($existingSP.DisplayName)" -ForegroundColor Gray
        Write-Host "   App ID: $($existingSP.AppId)" -ForegroundColor Gray
        Write-Host "   Object ID: $($existingSP.Id)" -ForegroundColor Gray
        Write-Host ""
        Write-Host "✅ Service principal is ready to use. You can proceed with app registration configuration." -ForegroundColor Green
    }
    else {
        # Register the Power Platform API service principal
        Write-Host "Registering Power Platform API service principal..." -ForegroundColor Yellow
        
        $newSP = New-MgServicePrincipal -AppId $powerPlatformAppId -DisplayName "Power Platform API"
        
        Write-Host "✅ Power Platform API service principal registered successfully:" -ForegroundColor Green
        Write-Host "   Display Name: $($newSP.DisplayName)" -ForegroundColor Gray
        Write-Host "   App ID: $($newSP.AppId)" -ForegroundColor Gray
        Write-Host "   Object ID: $($newSP.Id)" -ForegroundColor Gray
        Write-Host ""
        Write-Host "⏰ Please wait 5-10 minutes before proceeding with app registration to allow for propagation." -ForegroundColor Yellow
    }
}
catch {
    Write-Host "❌ Failed to register service principal: $($_.Exception.Message)" -ForegroundColor Red
    
    # Check if it's a permissions issue
    if ($_.Exception.Message -like "*Insufficient privileges*" -or $_.Exception.Message -like "*Forbidden*") {
        Write-Host ""
        Write-Host "💡 This error usually means you need higher permissions. Please ensure you're signed in with:" -ForegroundColor Cyan
        Write-Host "   - Global Administrator role, or" -ForegroundColor Cyan
        Write-Host "   - Cloud Application Administrator role" -ForegroundColor Cyan
    }
    
    exit 1
}

Write-Host ""
Write-Host "=== Next Steps ===" -ForegroundColor Cyan
Write-Host "1. Wait 5-10 minutes for the service principal to propagate (if newly created)" -ForegroundColor White
Write-Host "2. Create your Azure AD app registration" -ForegroundColor White
Write-Host "3. Add API permissions - you should now see 'Power Platform API' in the list" -ForegroundColor White
Write-Host "4. Look for the 'CopilotStudio.AdminActions.Invoke' delegated permission" -ForegroundColor White
Write-Host "5. Grant admin consent for the permission" -ForegroundColor White
Write-Host ""
Write-Host "📚 For complete implementation guide, see Implementation-Guide.md" -ForegroundColor Cyan

# Disconnect from Microsoft Graph
Disconnect-MgGraph | Out-Null
Write-Host ""
Write-Host "🔓 Disconnected from Microsoft Graph" -ForegroundColor Gray