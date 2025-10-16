# Power Automate Flow Examples - Agent Quarantine Management

This document provides practical examples of Power Automate flows using the Agent Quarantine Management custom connector.

## 📋 Flow Templates

### 1. Manual Agent Quarantine Control

**Use Case**: Allow administrators to manually quarantine/unquarantine agents through a simple flow.

**Trigger**: Manually trigger a flow

**Steps**:
1. **Manual Trigger** with inputs:
   - Environment ID (text)
   - Bot ID (text)
   - Action (choice: "Quarantine" or "Unquarantine")
   - Reason (text, optional)

2. **Condition**: Check the Action input
   - If "Quarantine": Use "Set Bot As Quarantined" action
   - If "Unquarantine": Use "Set Bot As Unquarantined" action

3. **Send Email**: Notify relevant stakeholders of the action

**Flow JSON Structure**:
```json
{
  "trigger": {
    "kind": "Button",
    "inputs": {
      "schema": {
        "environmentId": "string",
        "botId": "string", 
        "action": "choice",
        "reason": "string"
      }
    }
  }
}
```

---

### 2. Scheduled Agent Compliance Check

**Use Case**: Automatically check agent quarantine status on a schedule and report any changes.

**Trigger**: Recurrence (daily at 9 AM)

**Steps**:
1. **Initialize Array Variable**: `AgentList` with your monitored agents
2. **Apply to Each**: Loop through agent list
3. **Get Bot Quarantine Status**: For each agent
4. **Condition**: Check if status changed from expected
5. **Send Teams Message**: Alert if unexpected quarantine status
6. **Update SharePoint List**: Log status for tracking

---

### 3. Incident Response - Emergency Quarantine

**Use Case**: Quickly quarantine agents when security incidents are detected.

**Trigger**: When an item is created in SharePoint list (Security Incidents)

**Steps**:
1. **Parse Incident Details**: Extract affected environment and bot IDs
2. **Apply to Each**: For each affected agent
3. **Set Bot As Quarantined**: With incident reference as reason
4. **Send Teams Notification**: Alert security team
5. **Create Incident Log**: Document quarantine actions

---

### 4. Approval-Based Agent Unquarantine

**Use Case**: Require approval before unquarantining agents.

**Trigger**: When an item is created in SharePoint list (Unquarantine Requests)

**Steps**:
1. **Start Approval Process**: Send to designated approvers
2. **Condition**: Check approval outcome
3. **If Approved**:
   - Set Bot As Unquarantined
   - Send success notification
4. **If Rejected**:
   - Send rejection notification
   - Update request status

---

## 🛠 Configuration Details

### Required Parameters for Each Action

#### Get Bot Quarantine Status
```
Environment ID: [Environment GUID]
Bot ID: [Bot GUID]
API Version: 2022-03-01-preview
```

#### Set Bot As Quarantined
```
Environment ID: [Environment GUID]
Bot ID: [Bot GUID]
API Version: 2022-03-01-preview
Quarantine Details: {
  "reason": "Your quarantine reason here"
}
```

#### Set Bot As Unquarantined
```
Environment ID: [Environment GUID]
Bot ID: [Bot GUID]
API Version: 2022-03-01-preview
```

### Dynamic Content Usage

You can use dynamic content from triggers and previous actions:

**From SharePoint List**:
- `item()?['EnvironmentID']`
- `item()?['BotID']`
- `item()?['Reason']`

**From Manual Trigger**:
- `triggerBody()['text']` (for Environment ID input)
- `triggerBody()['text_1']` (for Bot ID input)

**From Previous Actions**:
- `body('Get_Bot_Quarantine_Status')?['isQuarantined']`
- `body('Get_Bot_Quarantine_Status')?['quarantineReason']`

---

## 📊 Response Handling

### Successful Response Example
```json
{
  "isQuarantined": true,
  "quarantineReason": "Security compliance check failed",
  "quarantineDate": "2024-10-16T10:30:00Z",
  "lastModified": "2024-10-16T10:30:00Z",
  "modifiedBy": "admin@contoso.com"
}
```

### Error Handling Best Practices

1. **Add Error Handling Scope**: Wrap actions in scopes to catch errors
2. **Configure Run After Settings**: Set actions to run after failures
3. **Parse Error Responses**: Extract meaningful error messages
4. **Implement Retry Logic**: For transient failures (429, 500 errors)

**Example Error Handling**:
```
Scope: Try
├── Get Bot Quarantine Status
└── Send Success Notification

Scope: Catch (Configure to run after 'Try' fails)
├── Compose Error Message
└── Send Error Notification
```

---

## 🔄 Common Flow Patterns

### Pattern 1: Bulk Operations
```
Initialize Variable: Agent List
├── Apply to Each: Agent in Agent List
    ├── Get Bot Quarantine Status
    ├── Condition: Status Check
    └── Action Based on Condition
└── Send Summary Report
```

### Pattern 2: Approval Workflow
```
Trigger: Request Created
├── Start Approval
├── Condition: Approval Outcome
    ├── Branch: Approved
    │   ├── Execute Action
    │   └── Send Success Notification
    └── Branch: Rejected
        └── Send Rejection Notification
```

### Pattern 3: Monitoring and Alerting
```
Trigger: Scheduled
├── Get Current Status
├── Compare with Expected Status
├── Condition: Status Changed
    ├── Send Alert
    └── Log Incident
└── Update Monitoring Dashboard
```

---

## 📱 Teams Integration Examples

### Simple Status Message
```
Title: Agent Quarantine Status Update
Message: 
Agent: @{variables('AgentName')}
Environment: @{variables('EnvironmentName')}
Status: @{if(body('Get_Bot_Quarantine_Status')?['isQuarantined'], 'Quarantined', 'Active')}
Reason: @{body('Get_Bot_Quarantine_Status')?['quarantineReason']}
Modified: @{body('Get_Bot_Quarantine_Status')?['lastModified']}
```

### Adaptive Card for Rich Notifications
```json
{
  "type": "AdaptiveCard",
  "version": "1.3",
  "body": [
    {
      "type": "TextBlock",
      "text": "Agent Quarantine Alert",
      "weight": "Bolder",
      "size": "Medium"
    },
    {
      "type": "FactSet",
      "facts": [
        {
          "title": "Agent Name:",
          "value": "@{variables('AgentName')}"
        },
        {
          "title": "Status:",
          "value": "@{if(body('Get_Bot_Quarantine_Status')?['isQuarantined'], '🔒 Quarantined', '✅ Active')}"
        },
        {
          "title": "Reason:",
          "value": "@{body('Get_Bot_Quarantine_Status')?['quarantineReason']}"
        }
      ]
    }
  ]
}
```

---

## 📈 Monitoring and Logging

### SharePoint Tracking List Schema
```
Columns:
- AgentName (Single line of text)
- EnvironmentID (Single line of text)
- BotID (Single line of text)
- PreviousStatus (Choice: Active/Quarantined)
- CurrentStatus (Choice: Active/Quarantined)
- ChangeDate (Date and Time)
- ChangedBy (Person)
- Reason (Multiple lines of text)
- FlowRunID (Single line of text)
```

### Power BI Dashboard Integration
Create a Power BI report using the SharePoint tracking list to visualize:
- Agent quarantine status over time
- Frequency of quarantine actions
- Reasons for quarantine
- Environment-wise distribution

---

## 🚀 Advanced Scenarios

### Integration with Service Now
```
Trigger: ServiceNow Incident Created
├── Parse Incident Details
├── Extract Affected Agents
├── Apply to Each: Quarantine Agents
├── Update ServiceNow Ticket
└── Send Status Update
```

### Azure DevOps Integration
```
Trigger: Work Item Updated (Security Bug)
├── Check if Agent-Related
├── Get Agent Details from Work Item
├── Quarantine Agent with Bug Reference
└── Update Work Item Status
```

### Power Apps Integration
Create a Power App that uses the flows for:
- Agent status dashboard
- Quick quarantine actions
- Approval interface for unquarantine requests

---

## 🔒 Security Considerations

1. **Limit Flow Permissions**: Only allow authorized users to run quarantine flows
2. **Audit Trail**: Log all quarantine actions with user details
3. **Approval Gates**: Require approval for critical operations
4. **Environment Separation**: Use different connections for prod vs. test environments
5. **Regular Review**: Periodically review and validate quarantine policies

---

## 📝 Testing Your Flows

### Test Checklist
- ✅ Test with valid Environment and Bot IDs
- ✅ Test with invalid IDs (should handle gracefully)
- ✅ Test error scenarios (permissions, network issues)
- ✅ Verify notifications are sent correctly
- ✅ Check logging and audit trail
- ✅ Test approval workflows end-to-end
- ✅ Validate bulk operations don't exceed limits

### Test Environments
1. **Development**: Use test bots for initial testing
2. **Staging**: Validate with production-like data
3. **Production**: Start with limited scope and monitor closely

---

**💡 Pro Tip**: Start with simple manual flows and gradually add automation and approval processes as you gain confidence with the connector.