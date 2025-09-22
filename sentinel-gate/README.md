# Sentinel Gate - Guardian Vault Contract

An enterprise-grade access control list (ACL) smart contract built on Stacks blockchain using Clarity language. The Guardian Vault contract provides hierarchical role-based access control with time-limited permissions, comprehensive logging, and emergency controls.

## Overview

Sentinel Gate revolutionizes access management in decentralized applications by providing a flexible, secure, and auditable permission system. Whether you're building a DeFi protocol, corporate system, or gaming platform, Guardian Vault offers the sophisticated access controls you need.

## Features

### 🛡️ Hierarchical Role System
- **5-Tier Role Structure**: Admin (1) → Moderator (2) → User (3) → Viewer (4) → Guest (5)
- **Permission Inheritance**: Lower numbers have higher privileges
- **Role-based Access**: Each resource specifies minimum required role level

### ⏰ Time-based Access Control
- **Automatic Expiry**: All role assignments have configurable expiration times
- **Flexible Duration**: Grant access for hours, days, months, or years
- **No Manual Cleanup**: Expired permissions are automatically invalid

### 🏢 Multi-tier Administration
- **Contract Owner**: Ultimate authority with emergency controls
- **Global Admins**: Can manage all resources and grant roles
- **Resource Owners**: Can manage their specific resources

### 🔍 Complete Audit Trail
- **Access Logging**: Every access attempt is recorded with timestamp
- **Permission Changes**: All role grants and revocations are logged
- **Success/Failure Tracking**: Monitor both authorized and unauthorized access attempts

### 🚨 Emergency Controls
- **Emergency Mode**: Contract owner can instantly lock down all access
- **Resource Deactivation**: Individual resources can be disabled
- **Admin Management**: Add/remove global administrators as needed

## Role Hierarchy

| Role Level | Name | Value | Permissions |
|------------|------|-------|-------------|
| 1 | Admin | `role-admin` | Full access to all resources |
| 2 | Moderator | `role-moderator` | Can access Admin+ and Moderator+ resources |
| 3 | User | `role-user` | Can access Admin+, Moderator+, and User+ resources |
| 4 | Viewer | `role-viewer` | Can access Admin+, Moderator+, User+, and Viewer+ resources |
| 5 | Guest | `role-guest` | Can access any resource (lowest privilege) |

## Contract Functions

### Resource Management

#### `create-resource(name, description, required-role)`
Create a new protected resource
- **Parameters**: 
  - `name`: Resource identifier (max 50 chars)
  - `description`: Resource description (max 200 chars)
  - `required-role`: Minimum role level needed (1-5)
- **Requires**: Global admin privileges
- **Returns**: Resource ID

#### `deactivate-resource(resource-id)`
Disable access to a specific resource
- **Requires**: Global admin or resource owner
- **Effect**: Blocks all access attempts until reactivated

### Permission Management

#### `grant-role(user, resource-id, role, duration-hours)`
Grant a role to a user for a specific resource
- **Parameters**:
  - `user`: Principal to grant access to
  - `resource-id`: Target resource
  - `role`: Role level to grant (1-5)
  - `duration-hours`: How long the role remains valid
- **Requires**: Global admin or resource owner
- **Restrictions**: Cannot grant role if user already has one for this resource

#### `revoke-role(user, resource-id)`
Remove a user's role for a specific resource
- **Requires**: Global admin or resource owner
- **Effect**: Immediately removes access

#### `access-resource(resource-id, action)`
Attempt to access a protected resource
- **Parameters**:
  - `resource-id`: Resource to access
  - `action`: Action being performed (for logging)
- **Returns**: Success if user has sufficient permissions
- **Logs**: All attempts (successful and failed)

### Administration

#### `add-global-admin(admin)` / `remove-global-admin(admin)`
Manage global administrator privileges
- **Requires**: Contract owner only
- **Effect**: Grants/removes admin status

#### `toggle-emergency-mode()`
Enable or disable emergency lockdown
- **Requires**: Contract owner only
- **Effect**: When enabled, blocks all resource access

### Read-Only Functions

#### `check-access(user, resource-id)`
Check if a user can access a resource without attempting access
- **Returns**: Access status, user role, and required role

#### `get-resource-details(resource-id)`
Get complete information about a resource

#### `get-user-permissions(user, resource-id)`
Get a user's current role assignment for a resource

#### `is-admin(user)`
Check if a user has global admin privileges

#### `get-emergency-status()`
Check if emergency mode is currently active

## Usage Examples

### Creating a Protected System

```clarity
;; Create a high-security admin panel (requires admin role)
(contract-call? .guardian-vault create-resource 
    "admin-panel" 
    "System administration interface" 
    u1) ;; Requires admin role

;; Create a user dashboard (requires user role or higher)
(contract-call? .guardian-vault create-resource 
    "user-dashboard" 
    "User account management" 
    u3) ;; Requires user role
```

### Granting Access

```clarity
;; Grant moderator access for 30 days (720 hours)
(contract-call? .guardian-vault grant-role 
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    u1      ;; resource-id
    u2      ;; moderator role
    u720)   ;; 30 days

;; Grant temporary user access for 24 hours
(contract-call? .guardian-vault grant-role 
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    u2      ;; resource-id  
    u3      ;; user role
    u24)    ;; 24 hours
```

### Accessing Resources

```clarity
;; Access the admin panel
(contract-call? .guardian-vault access-resource u1 "login")

;; Perform maintenance action
(contract-call? .guardian-vault access-resource u1 "system-update")
```

### Checking Permissions

```clarity
;; Check if user can access resource before attempting
(contract-call? .guardian-vault check-access 
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 
    u1)
;; Returns: {has-access: true, user-role: u2, required-role: u1}
```

## Deployment

### Prerequisites
- Stacks CLI installed
- Testnet/Mainnet STX for deployment
- Clarinet for local testing (recommended)

### Deploy Steps

```bash
# Deploy to testnet
stx deploy_contract guardian-vault guardian-vault.clar --testnet

# Deploy to mainnet  
stx deploy_contract guardian-vault guardian-vault.clar --mainnet
```

### Initial Setup

```clarity
;; Add global administrators
(contract-call? .guardian-vault add-global-admin 'SP...)

;; Create your first protected resource
(contract-call? .guardian-vault create-resource 
    "main-system" 
    "Primary application access" 
    u3)
```

## Use Cases

### 🏦 DeFi Protocol
- **Admin Panel**: Protocol upgrades and emergency controls (Admin role)
- **Governance**: Proposal creation and voting (User role)  
- **Trading**: Advanced trading features (Moderator role)
- **Public Interface**: Basic token swaps (Viewer role)

### 🏢 Corporate System
- **Executive Dashboard**: C-level metrics and controls (Admin role)
- **Manager Portal**: Team management and reports (Moderator role)
- **Employee Access**: Personal tools and resources (User role)
- **Public Information**: Company news and basic info (Guest role)

### 🎮 Gaming Platform
- **Game Master**: Full game control and moderation (Admin role)
- **Moderators**: Player management and support (Moderator role)
- **Premium Players**: Exclusive content and features (User role)
- **Standard Players**: Basic game access (Viewer role)
- **Trial Users**: Limited demo access (Guest role)

### 🏛️ DAO Management
- **Core Team**: Protocol development and treasury (Admin role)
- **Council Members**: Major governance decisions (Moderator role)
- **Token Holders**: Voting on proposals (User role)
- **Community**: Forum access and discussions (Viewer role)

## Security Features

### Time-based Security
- **Automatic Expiry**: No permanent access grants
- **Configurable Duration**: Tailor access periods to needs
- **No Manual Cleanup**: System handles expired permissions

### Administrative Controls
- **Emergency Lockdown**: Instant system-wide access suspension
- **Role Revocation**: Immediate permission removal
- **Audit Trail**: Complete history of all access and changes

### Permission Validation
- **Real-time Checking**: Permissions validated on every access
- **Hierarchical Inheritance**: Intuitive role-based model
- **Resource-specific**: Granular control over individual resources

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Operation requires contract owner |
| u101 | `err-unauthorized` | Insufficient permissions |
| u102 | `err-invalid-role` | Role value outside valid range (1-5) |
| u103 | `err-resource-not-found` | Resource doesn't exist |
| u104 | `err-access-expired` | User's access has expired |
| u105 | `err-role-already-assigned` | User already has role for resource |
| u106 | `err-invalid-duration` | Duration must be greater than 0 |

## Project Structure

```
sentinel-gate/
├── contracts/
│   └── guardian-vault.clar       # Main ACL contract
├── tests/
│   ├── guardian-vault.test.ts    # Comprehensive test suite
│   └── utils.ts                  # Test utilities
├── scripts/
│   ├── deploy.ts                 # Deployment automation
│   ├── setup.ts                  # Initial configuration
│   └── admin.ts                  # Admin utilities
├── frontend/
│   ├── src/
│   │   ├── components/           # Access control UI components
│   │   ├── hooks/                # Permission checking hooks
│   │   └── utils/                # Frontend utilities
│   └── public/                   # Static assets
├── docs/
│   ├── api.md                    # API documentation
│   ├── examples.md               # Usage examples
│   └── security.md               # Security guidelines
└── README.md
```

## Development

### Local Testing with Clarinet

```bash
# Initialize project
clarinet new sentinel-gate
cd sentinel-gate

# Add contract
cp guardian-vault.clar contracts/

# Run tests
clarinet test

# Check contract syntax
clarinet check
```

### Testing Scenarios

```bash
# Test role assignment
clarinet console
> (contract-call? .guardian-vault grant-role 'ST1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE u1 u2 u24)

# Test access control
> (contract-call? .guardian-vault access-resource u1 "test-action")

# Test emergency mode
> (contract-call? .guardian-vault toggle-emergency-mode)
```

## Frontend Integration

### React Hook Example

```javascript
import { useContractCall } from '@stacks/connect-react';

const useAccessControl = (resourceId) => {
  const { doContractCall } = useContractCall();
  
  const checkAccess = async (user) => {
    return doContractCall({
      contractAddress: 'SP...',
      contractName: 'guardian-vault',
      functionName: 'check-access',
      functionArgs: [standardPrincipalCV(user), uintCV(resourceId)]
    });
  };
  
  const accessResource = async (action) => {
    return doContractCall({
      contractAddress: 'SP...',
      contractName: 'guardian-vault', 
      functionName: 'access-resource',
      functionArgs: [uintCV(resourceId), stringAsciiCV(action)]
    });
  };
  
  return { checkAccess, accessResource };
};
```

### Permission Gate Component

```javascript
const PermissionGate = ({ resourceId, children, fallback }) => {
  const [hasAccess, setHasAccess] = useState(false);
  const { checkAccess } = useAccessControl(resourceId);
  
  useEffect(() => {
    checkAccess(userSession.loadUserData().profile.stxAddress.testnet)
      .then(result => setHasAccess(result.value.data['has-access']));
  }, [resourceId]);
  
  return hasAccess ? children : fallback || <div>Access Denied</div>;
};
```

## Best Practices

### Role Assignment
- **Principle of Least Privilege**: Grant minimum necessary access
- **Time Limits**: Use appropriate expiration periods
- **Regular Audits**: Review and cleanup unused permissions
- **Documentation**: Maintain records of why access was granted

### Resource Design
- **Granular Resources**: Create specific resources for different functions
- **Clear Naming**: Use descriptive resource names and descriptions
- **Appropriate Levels**: Set realistic required role levels
- **Regular Review**: Audit resource access requirements

### Emergency Procedures
- **Emergency Contacts**: Ensure contract owner access is secure
- **Response Plan**: Document emergency mode procedures
- **Recovery Process**: Plan for returning to normal operations
- **Communication**: Notify users during emergency situations

## Roadmap

- [ ] **Role Hierarchies**: Custom role inheritance chains
- [ ] **Batch Operations**: Grant/revoke multiple permissions at once
- [ ] **Approval Workflows**: Multi-signature permission grants
- [ ] **Resource Groups**: Manage collections of related resources
- [ ] **Usage Analytics**: Detailed access pattern analysis
- [ ] **Integration SDKs**: Client libraries for popular frameworks
- [ ] **Mobile Support**: Native mobile app integration

## Contributing

We welcome contributions! Here's how to get started:

1. **Fork the Repository**: Create your own copy
2. **Create Feature Branch**: `git checkout -b feature/amazing-feature`
3. **Make Changes**: Implement your improvements
4. **Add Tests**: Ensure your code is well tested
5. **Submit PR**: Create a detailed pull request

### Development Guidelines
- Follow Clarity coding standards
- Include comprehensive tests
- Update documentation
- Add usage examples

## Security Considerations

- **Admin Key Security**: Secure storage of contract owner private key
- **Role Validation**: Always verify permissions before sensitive operations
- **Time Synchronization**: Be aware of block height vs. real time differences
- **Emergency Procedures**: Have plans for various emergency scenarios

## Support

Need help? Here's how to get support:

- **GitHub Issues**: Bug reports and feature requests
- **Documentation**: Check our comprehensive docs
- **Discord**: Join our developer community
- **Email**: security@sentinel-gate.io (security issues only)

*Sentinel Gate: Securing the decentralized future, one permission at a time.*