# API Examples

## Authentication Flow

### 1. Register New User
```bash
curl -X POST http://localhost:3000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john.doe@example.com",
    "firstName": "John",
    "lastName": "Doe",
    "password": "P@ssw0rd123"
  }'
```

### 2. Login
```bash
curl -X POST http://localhost:3000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@novera.com",
    "password": "Admin@123"
  }'
```

Response:
```json
{
  "data": {
    "user": {
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "email": "admin@novera.com",
      "firstName": "Admin",
      "lastName": "User",
      "isActive": true,
      "roles": [
        {
          "id": "role-uuid",
          "name": "admin",
          "permissions": [...]
        }
      ]
    },
    "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  },
  "statusCode": 200,
  "timestamp": "2024-01-01T00:00:00.000Z",
  "path": "/api/v1/auth/login"
}
```

### 3. Get Profile
```bash
curl -X GET http://localhost:3000/api/v1/auth/profile \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

### 4. Refresh Token
```bash
curl -X POST http://localhost:3000/api/v1/auth/refresh \
  -H "Content-Type: application/json" \
  -d '{
    "refreshToken": "YOUR_REFRESH_TOKEN"
  }'
```

### 5. Logout
```bash
curl -X POST http://localhost:3000/api/v1/auth/logout \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

## User Management

### Get All Users (with pagination)
```bash
curl -X GET "http://localhost:3000/api/v1/users?page=1&limit=10" \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

### Get Current User
```bash
curl -X GET http://localhost:3000/api/v1/users/me \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

### Get User by ID
```bash
curl -X GET http://localhost:3000/api/v1/users/USER_ID \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

### Update User
```bash
curl -X PATCH http://localhost:3000/api/v1/users/USER_ID \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Jane",
    "lastName": "Smith",
    "isActive": true,
    "roleIds": ["role-uuid-1"]
  }'
```

### Delete User
```bash
curl -X DELETE http://localhost:3000/api/v1/users/USER_ID \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

### Change Password
```bash
curl -X POST http://localhost:3000/api/v1/users/change-password \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "currentPassword": "OldP@ssw0rd123",
    "newPassword": "NewP@ssw0rd456"
  }'
```

### Assign Roles to User
```bash
curl -X POST http://localhost:3000/api/v1/users/USER_ID/roles \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "roleIds": ["role-uuid-1", "role-uuid-2"]
  }'
```

### Get User Permissions
```bash
curl -X GET http://localhost:3000/api/v1/users/USER_ID/permissions \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

## Role Management

### Create Role
```bash
curl -X POST http://localhost:3000/api/v1/roles \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "editor",
    "description": "Content editor with limited access",
    "permissionIds": ["permission-uuid-1", "permission-uuid-2"]
  }'
```

### Get All Roles
```bash
curl -X GET "http://localhost:3000/api/v1/roles?page=1&limit=10" \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

### Get Role by ID
```bash
curl -X GET http://localhost:3000/api/v1/roles/ROLE_ID \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

### Update Role
```bash
curl -X PATCH http://localhost:3000/api/v1/roles/ROLE_ID \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "editor",
    "description": "Updated description",
    "isActive": true,
    "permissionIds": ["permission-uuid-1"]
  }'
```

### Delete Role
```bash
curl -X DELETE http://localhost:3000/api/v1/roles/ROLE_ID \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

### Assign Permissions to Role
```bash
curl -X POST http://localhost:3000/api/v1/roles/ROLE_ID/permissions \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "permissionIds": ["permission-uuid-1", "permission-uuid-2"]
  }'
```

## Permission Management

### Create Permission
```bash
curl -X POST http://localhost:3000/api/v1/permissions \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "posts:create",
    "resource": "posts",
    "action": "create",
    "description": "Permission to create blog posts"
  }'
```

### Get All Permissions
```bash
curl -X GET "http://localhost:3000/api/v1/permissions?page=1&limit=10" \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

### Get Permissions by Resource
```bash
curl -X GET http://localhost:3000/api/v1/permissions/resource/users \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

### Get Permission by ID
```bash
curl -X GET http://localhost:3000/api/v1/permissions/PERMISSION_ID \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

### Update Permission
```bash
curl -X PATCH http://localhost:3000/api/v1/permissions/PERMISSION_ID \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "posts:create",
    "description": "Updated description",
    "isActive": true
  }'
```

### Delete Permission
```bash
curl -X DELETE http://localhost:3000/api/v1/permissions/PERMISSION_ID \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

## Testing Flow

### Complete User Journey
```bash
# 1. Login as admin
LOGIN_RESPONSE=$(curl -s -X POST http://localhost:3000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@novera.com","password":"Admin@123"}')

ACCESS_TOKEN=$(echo $LOGIN_RESPONSE | jq -r '.data.accessToken')

# 2. Create a new role
ROLE_RESPONSE=$(curl -s -X POST http://localhost:3000/api/v1/roles \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "moderator",
    "description": "Moderator role"
  }')

ROLE_ID=$(echo $ROLE_RESPONSE | jq -r '.data.id')

# 3. Create a new permission
PERM_RESPONSE=$(curl -s -X POST http://localhost:3000/api/v1/permissions \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "posts:moderate",
    "resource": "posts",
    "action": "moderate",
    "description": "Moderate posts"
  }')

PERM_ID=$(echo $PERM_RESPONSE | jq -r '.data.id')

# 4. Assign permission to role
curl -X POST "http://localhost:3000/api/v1/roles/$ROLE_ID/permissions" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"permissionIds\":[\"$PERM_ID\"]}"

# 5. Register new user
USER_RESPONSE=$(curl -s -X POST http://localhost:3000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "moderator@example.com",
    "firstName": "Mod",
    "lastName": "User",
    "password": "P@ssw0rd123"
  }')

USER_ID=$(echo $USER_RESPONSE | jq -r '.data.user.id')

# 6. Assign role to user
curl -X POST "http://localhost:3000/api/v1/users/$USER_ID/roles" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"roleIds\":[\"$ROLE_ID\"]}"

# 7. View user permissions
curl -X GET "http://localhost:3000/api/v1/users/$USER_ID/permissions" \
  -H "Authorization: Bearer $ACCESS_TOKEN"
```

## Error Responses

### 400 Bad Request
```json
{
  "statusCode": 400,
  "timestamp": "2024-01-01T00:00:00.000Z",
  "path": "/api/v1/auth/register",
  "error": "Bad Request",
  "message": [
    "email must be an email",
    "password must be at least 8 characters long"
  ]
}
```

### 401 Unauthorized
```json
{
  "statusCode": 401,
  "timestamp": "2024-01-01T00:00:00.000Z",
  "path": "/api/v1/auth/login",
  "error": "Unauthorized",
  "message": "Invalid credentials"
}
```

### 403 Forbidden
```json
{
  "statusCode": 403,
  "timestamp": "2024-01-01T00:00:00.000Z",
  "path": "/api/v1/users",
  "error": "Forbidden",
  "message": "Insufficient permissions"
}
```

### 404 Not Found
```json
{
  "statusCode": 404,
  "timestamp": "2024-01-01T00:00:00.000Z",
  "path": "/api/v1/users/invalid-id",
  "error": "Not Found",
  "message": "User with ID invalid-id not found"
}
```

### 409 Conflict
```json
{
  "statusCode": 409,
  "timestamp": "2024-01-01T00:00:00.000Z",
  "path": "/api/v1/auth/register",
  "error": "Conflict",
  "message": "User with this email already exists"
}
```
