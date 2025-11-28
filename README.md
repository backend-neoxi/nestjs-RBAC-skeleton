# Novera Backend Dashboard

Enterprise-grade NestJS backend with Authentication, Authorization, and Role-Based Access Control (RBAC).

## 🚀 Features

- **Authentication & Authorization**
  - JWT-based authentication with access and refresh tokens
  - Secure password hashing with bcrypt
  - Token refresh mechanism
  - Protected routes with JWT guards

- **Role-Based Access Control (RBAC)**
  - Dynamic roles and permissions
  - Many-to-many relationships (Users ↔ Roles ↔ Permissions)
  - Fine-grained permission control at endpoint level
  - Role and permission decorators

- **User Management**
  - Complete CRUD operations for users
  - User profile management
  - Password change functionality
  - Role assignment to users
  - View user permissions

- **Role Management**
  - Create, read, update, delete roles
  - Assign permissions to roles
  - Pagination support

- **Permission Management**
  - Resource-based permissions (e.g., users:create, users:read)
  - Permission CRUD operations
  - Filter by resource

- **Database**
  - PostgreSQL with TypeORM
  - Migration support for version control
  - Database seeding for initial data

- **API Documentation**
  - Swagger/OpenAPI documentation
  - Interactive API testing
  - Authentication support in Swagger UI

- **Error Handling**
  - Global exception filters
  - Custom error responses
  - Database error handling
  - Validation error handling

- **Logging & Monitoring**
  - Request/response logging
  - Performance metrics
  - Error tracking

## 📋 Prerequisites

- Node.js (v18+ recommended)
- PostgreSQL (v14+ recommended)
- npm or yarn

## 🛠️ Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd novera.backend.dashboard
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Configure environment variables**
   ```bash
   cp .env.example .env
   ```
   
   Update `.env` with your configuration:
   ```env
   # Application
   NODE_ENV=development
   PORT=3000
   API_PREFIX=api/v1

   # Database
   DB_HOST=localhost
   DB_PORT=5432
   DB_USERNAME=postgres
   DB_PASSWORD=your_password
   DB_DATABASE=novera_dashboard

   # JWT
   JWT_SECRET=your-super-secret-jwt-key-change-this
   JWT_EXPIRATION=7d
   JWT_REFRESH_SECRET=your-super-secret-refresh-jwt-key-change-this
   JWT_REFRESH_EXPIRATION=30d

   # CORS
   CORS_ORIGIN=http://localhost:3000,http://localhost:5173

   # Security
   BCRYPT_ROUNDS=10
   ```

4. **Create PostgreSQL database**
   ```bash
   createdb novera_dashboard
   ```

5. **Run migrations**
   ```bash
   npm run migration:run
   ```

6. **Seed the database**
   ```bash
   npm run seed
   ```

   This creates:
   - **Default Admin User**: admin@novera.com / Admin@123
   - **Default Roles**: admin, manager, user
   - **Default Permissions**: CRUD permissions for users, roles, and permissions

## 🏃 Running the Application

### Development mode
```bash
npm run start:dev
```

### Production mode
```bash
npm run build
npm run start:prod
```

The application will be available at:
- **API**: http://localhost:3000/api/v1
- **Swagger Docs**: http://localhost:3000/api/docs

## 📚 API Documentation

### Authentication Endpoints

#### Register
```http
POST /api/v1/auth/register
Content-Type: application/json

{
  "email": "user@example.com",
  "firstName": "John",
  "lastName": "Doe",
  "password": "P@ssw0rd123"
}
```

#### Login
```http
POST /api/v1/auth/login
Content-Type: application/json

{
  "email": "admin@novera.com",
  "password": "Admin@123"
}

Response:
{
  "user": {
    "id": "uuid",
    "email": "admin@novera.com",
    "firstName": "Admin",
    "lastName": "User",
    "roles": [...]
  },
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

#### Refresh Token
```http
POST /api/v1/auth/refresh
Content-Type: application/json

{
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

#### Get Profile
```http
GET /api/v1/auth/profile
Authorization: Bearer {accessToken}
```

#### Logout
```http
POST /api/v1/auth/logout
Authorization: Bearer {accessToken}
```

### User Management Endpoints

#### Get All Users
```http
GET /api/v1/users?page=1&limit=10
Authorization: Bearer {accessToken}
```
**Required Permission**: `users:read`

#### Get Current User
```http
GET /api/v1/users/me
Authorization: Bearer {accessToken}
```

#### Get User by ID
```http
GET /api/v1/users/{id}
Authorization: Bearer {accessToken}
```
**Required Permission**: `users:read`

#### Update User
```http
PATCH /api/v1/users/{id}
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "firstName": "John",
  "lastName": "Smith",
  "isActive": true,
  "roleIds": ["role-uuid-1", "role-uuid-2"]
}
```
**Required Permission**: `users:update`

#### Delete User
```http
DELETE /api/v1/users/{id}
Authorization: Bearer {accessToken}
```
**Required Role**: `admin`

#### Change Password
```http
POST /api/v1/users/change-password
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "currentPassword": "OldP@ssw0rd123",
  "newPassword": "NewP@ssw0rd123"
}
```

#### Assign Roles to User
```http
POST /api/v1/users/{id}/roles
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "roleIds": ["role-uuid-1", "role-uuid-2"]
}
```
**Required Permission**: `users:update`

#### Get User Permissions
```http
GET /api/v1/users/{id}/permissions
Authorization: Bearer {accessToken}
```
**Required Permission**: `users:read`

### Role Management Endpoints

#### Create Role
```http
POST /api/v1/roles
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "name": "editor",
  "description": "Editor role with content management access",
  "permissionIds": ["permission-uuid-1", "permission-uuid-2"]
}
```
**Required Role**: `admin`

#### Get All Roles
```http
GET /api/v1/roles?page=1&limit=10
Authorization: Bearer {accessToken}
```
**Required Permission**: `roles:read`

#### Get Role by ID
```http
GET /api/v1/roles/{id}
Authorization: Bearer {accessToken}
```
**Required Permission**: `roles:read`

#### Update Role
```http
PATCH /api/v1/roles/{id}
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "name": "editor",
  "description": "Updated description",
  "permissionIds": ["permission-uuid-1"]
}
```
**Required Role**: `admin`

#### Delete Role
```http
DELETE /api/v1/roles/{id}
Authorization: Bearer {accessToken}
```
**Required Role**: `admin`

#### Assign Permissions to Role
```http
POST /api/v1/roles/{id}/permissions
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "permissionIds": ["permission-uuid-1", "permission-uuid-2"]
}
```
**Required Role**: `admin`

### Permission Management Endpoints

#### Create Permission
```http
POST /api/v1/permissions
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "name": "posts:create",
  "resource": "posts",
  "action": "create",
  "description": "Permission to create blog posts"
}
```
**Required Role**: `admin`

#### Get All Permissions
```http
GET /api/v1/permissions?page=1&limit=10
Authorization: Bearer {accessToken}
```
**Required Permission**: `permissions:read`

#### Get Permissions by Resource
```http
GET /api/v1/permissions/resource/{resource}
Authorization: Bearer {accessToken}
```
**Required Permission**: `permissions:read`

## 🔐 Security Best Practices

### Password Requirements
- Minimum 8 characters
- At least one uppercase letter
- At least one lowercase letter
- At least one number
- At least one special character

### JWT Configuration
- Access tokens expire in 7 days (configurable)
- Refresh tokens expire in 30 days (configurable)
- Tokens are signed with strong secrets
- Refresh tokens are hashed before storage

### Database Security
- Passwords are hashed using bcrypt with 10 rounds
- Sensitive fields are excluded from responses
- SQL injection protection via TypeORM
- Foreign key constraints for data integrity

## 🏗️ Project Structure

```
src/
├── common/
│   ├── decorators/         # Custom decorators (Roles, Permissions, GetUser)
│   ├── filters/            # Exception filters
│   ├── guards/             # Authorization guards
│   └── interceptors/       # Logging and transform interceptors
├── config/
│   ├── app.config.ts       # Application configuration
│   ├── database.config.ts  # Database configuration
│   ├── jwt.config.ts       # JWT configuration
│   └── typeorm.config.ts   # TypeORM configuration for migrations
├── database/
│   ├── migrations/         # Database migrations
│   └── seeds/              # Database seeders
└── modules/
    ├── auth/
    │   ├── dto/            # Data transfer objects
    │   ├── guards/         # JWT authentication guards
    │   ├── strategies/     # Passport strategies
    │   ├── auth.controller.ts
    │   ├── auth.module.ts
    │   └── auth.service.ts
    ├── users/
    │   ├── dto/
    │   ├── entities/
    │   ├── users.controller.ts
    │   ├── users.module.ts
    │   └── users.service.ts
    ├── roles/
    │   ├── dto/
    │   ├── entities/
    │   ├── roles.controller.ts
    │   ├── roles.module.ts
    │   └── roles.service.ts
    └── permissions/
        ├── dto/
        ├── entities/
        ├── permissions.controller.ts
        ├── permissions.module.ts
        └── permissions.service.ts
```

## 🗄️ Database Schema

### Users Table
- `id` (UUID, PK)
- `email` (Unique)
- `firstName`
- `lastName`
- `password` (Hashed)
- `isActive`
- `isEmailVerified`
- `refreshToken` (Hashed)
- `createdAt`
- `updatedAt`
- `lastLoginAt`

### Roles Table
- `id` (UUID, PK)
- `name` (Unique)
- `description`
- `isActive`
- `createdAt`
- `updatedAt`

### Permissions Table
- `id` (UUID, PK)
- `name` (Unique)
- `resource`
- `action`
- `description`
- `isActive`
- `createdAt`
- `updatedAt`

### Relationships
- Users ↔ Roles (Many-to-Many via `user_roles`)
- Roles ↔ Permissions (Many-to-Many via `role_permissions`)

## 🔄 Database Migrations

### Create a new migration
```bash
npm run migration:create -- src/database/migrations/MigrationName
```

### Generate migration from entities
```bash
npm run migration:generate -- src/database/migrations/MigrationName
```

### Run migrations
```bash
npm run migration:run
```

### Revert last migration
```bash
npm run migration:revert
```

## 🌐 React.js Frontend Integration

### Setup Axios Instance
```typescript
import axios from 'axios';

const api = axios.create({
  baseURL: 'http://localhost:3000/api/v1',
  headers: {
    'Content-Type': 'application/json',
  },
});

// Request interceptor to add token
api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('accessToken');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => Promise.reject(error)
);

// Response interceptor to handle token refresh
api.interceptors.response.use(
  (response) => response,
  async (error) => {
    const originalRequest = error.config;

    if (error.response?.status === 401 && !originalRequest._retry) {
      originalRequest._retry = true;

      try {
        const refreshToken = localStorage.getItem('refreshToken');
        const response = await axios.post(
          'http://localhost:3000/api/v1/auth/refresh',
          { refreshToken }
        );

        const { accessToken } = response.data;
        localStorage.setItem('accessToken', accessToken);

        originalRequest.headers.Authorization = `Bearer ${accessToken}`;
        return api(originalRequest);
      } catch (refreshError) {
        // Redirect to login
        localStorage.removeItem('accessToken');
        localStorage.removeItem('refreshToken');
        window.location.href = '/login';
        return Promise.reject(refreshError);
      }
    }

    return Promise.reject(error);
  }
);

export default api;
```

### Authentication Service
```typescript
import api from './api';

export const authService = {
  async login(email: string, password: string) {
    const response = await api.post('/auth/login', { email, password });
    const { accessToken, refreshToken, user } = response.data.data;
    
    localStorage.setItem('accessToken', accessToken);
    localStorage.setItem('refreshToken', refreshToken);
    localStorage.setItem('user', JSON.stringify(user));
    
    return response.data.data;
  },

  async register(data: RegisterData) {
    const response = await api.post('/auth/register', data);
    const { accessToken, refreshToken, user } = response.data.data;
    
    localStorage.setItem('accessToken', accessToken);
    localStorage.setItem('refreshToken', refreshToken);
    localStorage.setItem('user', JSON.stringify(user));
    
    return response.data.data;
  },

  async logout() {
    await api.post('/auth/logout');
    localStorage.removeItem('accessToken');
    localStorage.removeItem('refreshToken');
    localStorage.removeItem('user');
  },

  async getProfile() {
    const response = await api.get('/auth/profile');
    return response.data.data;
  },

  isAuthenticated() {
    return !!localStorage.getItem('accessToken');
  },

  getCurrentUser() {
    const user = localStorage.getItem('user');
    return user ? JSON.parse(user) : null;
  },
};
```

### Protected Route Component
```typescript
import { Navigate } from 'react-router-dom';
import { authService } from '../services/authService';

interface ProtectedRouteProps {
  children: React.ReactNode;
  requiredRole?: string;
  requiredPermission?: string;
}

export const ProtectedRoute: React.FC<ProtectedRouteProps> = ({
  children,
  requiredRole,
  requiredPermission,
}) => {
  if (!authService.isAuthenticated()) {
    return <Navigate to="/login" replace />;
  }

  const user = authService.getCurrentUser();

  if (requiredRole) {
    const hasRole = user.roles.some((role: any) => role.name === requiredRole);
    if (!hasRole) {
      return <Navigate to="/unauthorized" replace />;
    }
  }

  if (requiredPermission) {
    const permissions = user.roles.flatMap((role: any) =>
      role.permissions.map((p: any) => p.name)
    );
    if (!permissions.includes(requiredPermission)) {
      return <Navigate to="/unauthorized" replace />;
    }
  }

  return <>{children}</>;
};
```

### Usage Example
```typescript
import { BrowserRouter, Routes, Route } from 'react-router-dom';
import { ProtectedRoute } from './components/ProtectedRoute';

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/login" element={<Login />} />
        <Route path="/register" element={<Register />} />
        
        <Route
          path="/dashboard"
          element={
            <ProtectedRoute>
              <Dashboard />
            </ProtectedRoute>
          }
        />
        
        <Route
          path="/users"
          element={
            <ProtectedRoute requiredPermission="users:read">
              <UsersList />
            </ProtectedRoute>
          }
        />
        
        <Route
          path="/admin"
          element={
            <ProtectedRoute requiredRole="admin">
              <AdminPanel />
            </ProtectedRoute>
          }
        />
      </Routes>
    </BrowserRouter>
  );
}
```

## 🧪 Testing

```bash
# Unit tests
npm run test

# E2E tests
npm run test:e2e

# Test coverage
npm run test:cov
```

## 📝 License

MIT

## 👥 Support

For issues and questions, please open an issue on the repository.

## 🙏 Acknowledgments

Built with:
- [NestJS](https://nestjs.com/)
- [TypeORM](https://typeorm.io/)
- [PostgreSQL](https://www.postgresql.org/)
- [Passport](http://www.passportjs.org/)
- [Swagger](https://swagger.io/)
