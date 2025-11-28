# Architecture & Design Decisions

## Overview

This is an enterprise-grade NestJS backend with comprehensive authentication, authorization, and role-based access control (RBAC) system. The architecture follows best practices for maintainability, scalability, and security.

## Architecture Patterns

### 1. Modular Architecture
The application is organized into feature modules:
- **Auth Module**: Authentication logic (login, register, refresh tokens)
- **Users Module**: User management operations
- **Roles Module**: Role management
- **Permissions Module**: Permission management

Benefits:
- Clear separation of concerns
- Easy to test individual modules
- Simple to scale and add new features
- Better code organization

### 2. Layered Architecture

```
Controller Layer (HTTP)
    ↓
Service Layer (Business Logic)
    ↓
Repository Layer (Data Access - TypeORM)
    ↓
Database (PostgreSQL)
```

### 3. Guard Chain Pattern

Multiple guards are applied globally in order:
1. **JwtAuthGuard**: Validates JWT tokens
2. **RolesGuard**: Checks role requirements
3. **PermissionsGuard**: Checks permission requirements

This allows fine-grained access control at the endpoint level.

## Security Best Practices

### 1. Password Security
- **Bcrypt Hashing**: Passwords are hashed with bcrypt (10 rounds by default)
- **Never Stored Plain**: Passwords never stored in plain text
- **Strong Password Policy**: Enforced via class-validator
  - Minimum 8 characters
  - Upper and lowercase letters
  - Numbers and special characters

### 2. JWT Token Strategy
- **Dual Token System**: Access token (short-lived) + Refresh token (long-lived)
- **Secure Storage**: Refresh tokens are hashed before storage
- **Token Rotation**: New tokens issued on refresh
- **Automatic Expiration**: Built-in expiration handling

### 3. Authorization
- **Role-Based**: Users assigned to roles
- **Permission-Based**: Roles contain permissions
- **Flexible**: Can check by role OR permission
- **Declarative**: Using decorators (`@Roles()`, `@Permissions()`)

### 4. Input Validation
- **Class Validator**: All DTOs validated automatically
- **Whitelist**: Unknown properties stripped
- **Transform**: Automatic type conversion
- **Custom Validators**: For complex validation rules

## Database Design

### Entity Relationships

```
Users ←→ Roles ←→ Permissions
  (M:N)      (M:N)
```

### Why Many-to-Many?
- **Flexibility**: One user can have multiple roles
- **Scalability**: Roles can have multiple permissions
- **Maintainability**: Easy to modify without data loss
- **Real-world**: Mirrors actual organizational structures

### Junction Tables
- `user_roles`: Links users to roles
- `role_permissions`: Links roles to permissions

Benefits:
- Efficient queries with eager loading
- Easy to audit relationships
- Simple to add/remove associations

## Error Handling Strategy

### 1. Global Exception Filters
- **AllExceptionsFilter**: Catches all unhandled exceptions
- **QueryFailedExceptionFilter**: Handles database errors specifically

### 2. Consistent Error Format
```json
{
  "statusCode": 400,
  "timestamp": "2024-01-01T00:00:00.000Z",
  "path": "/api/v1/users",
  "error": "Bad Request",
  "message": "Validation failed"
}
```

### 3. HTTP Status Codes
- **200**: Success
- **201**: Created
- **400**: Bad Request (validation errors)
- **401**: Unauthorized (authentication failed)
- **403**: Forbidden (insufficient permissions)
- **404**: Not Found
- **409**: Conflict (duplicate resources)
- **500**: Internal Server Error

## Response Transformation

### Standard Response Format
```json
{
  "data": { ... },
  "statusCode": 200,
  "timestamp": "2024-01-01T00:00:00.000Z",
  "path": "/api/v1/users"
}
```

Benefits:
- Consistent API responses
- Easy to parse on frontend
- Includes metadata for debugging
- Follows REST best practices

## Migration Strategy

### Why Migrations?
- **Version Control**: Database schema in git
- **Rollback**: Easy to revert changes
- **Team Collaboration**: Shared schema changes
- **Deployment**: Automated database updates

### Migration Workflow
1. Create entity/modify entity
2. Generate migration: `npm run migration:generate`
3. Review generated SQL
4. Run migration: `npm run migration:run`
5. Commit migration file

### Best Practices
- One logical change per migration
- Always test rollback
- Never edit old migrations
- Use descriptive names

## Seeding Strategy

### Purpose
- **Development**: Quick setup with test data
- **Testing**: Consistent test environment
- **Production**: Initial roles and admin user

### Default Seed Data
1. **Permissions**: CRUD for users, roles, permissions
2. **Roles**: admin, manager, user
3. **Admin User**: admin@novera.com

Benefits:
- Fast onboarding for new developers
- Consistent environments
- No manual setup required

## Scalability Considerations

### 1. Database
- **Connection Pooling**: TypeORM handles automatically
- **Indexes**: On foreign keys and frequently queried fields
- **Pagination**: All list endpoints support pagination

### 2. Caching (Future Enhancement)
- JWT tokens stateless (no database lookup)
- Can add Redis for:
  - Session storage
  - Rate limiting
  - Frequently accessed data

### 3. Horizontal Scaling
- Stateless application design
- No in-memory state
- Can run multiple instances
- Database is single source of truth

## Testing Strategy

### Unit Tests
- Service layer logic
- Business rule validation
- Mock dependencies

### Integration Tests
- API endpoint testing
- Database interactions
- Authentication flow

### E2E Tests
- Complete user journeys
- Multi-step workflows
- Real database

## Monitoring & Logging

### Logging Interceptor
- Request/response logging
- Performance metrics (response time)
- Error tracking
- User agent and IP tracking

### Production Recommendations
- Use structured logging (JSON)
- Integrate with logging service (e.g., Winston, Pino)
- Set up error tracking (e.g., Sentry)
- Monitor performance (e.g., New Relic, DataDog)

## Environment Configuration

### Configuration Layers
1. `.env` file (local development)
2. Environment variables (production)
3. Default values (fallback)

### Why ConfigService?
- Type-safe configuration
- Environment-specific settings
- Easy to test with mocked config
- Centralized configuration management

## API Versioning

### Current Strategy
- URL versioning: `/api/v1/`
- Configured via `API_PREFIX` environment variable

### Future Versions
When breaking changes needed:
1. Create `/api/v2/` endpoints
2. Maintain `/api/v1/` for backward compatibility
3. Communicate deprecation timeline
4. Document migration guide

## Frontend Integration Best Practices

### Token Management
1. Store tokens in localStorage/sessionStorage
2. Include token in Authorization header
3. Implement token refresh logic
4. Clear tokens on logout

### Error Handling
1. Handle 401: Redirect to login
2. Handle 403: Show "No permission" message
3. Handle 400: Display validation errors
4. Handle 500: Show generic error

### State Management
1. Store user data after login
2. Check permissions before rendering UI
3. Validate locally before API calls
4. Implement optimistic updates

## Performance Optimizations

### 1. Database Queries
- **Eager Loading**: Load relations when needed
- **Select Specific Fields**: Don't load unnecessary data
- **Indexes**: On frequently queried columns
- **Pagination**: Limit result sets

### 2. Response Size
- **Class Transformer**: Exclude sensitive fields
- **Pagination**: Don't return all records
- **Field Selection**: Allow clients to specify needed fields

### 3. Validation
- **Early Validation**: At DTO level
- **Fail Fast**: Return errors immediately
- **Cached Rules**: Validation rules compiled once

## Deployment Checklist

### Before Production
- [ ] Change JWT secrets to strong random values
- [ ] Update CORS origin to production domain
- [ ] Set NODE_ENV=production
- [ ] Enable HTTPS
- [ ] Set up database backups
- [ ] Configure logging service
- [ ] Set up monitoring/alerts
- [ ] Review and update rate limiting
- [ ] Test all critical paths
- [ ] Document deployment process

### Production Settings
```env
NODE_ENV=production
JWT_SECRET=<strong-random-64-char-string>
JWT_REFRESH_SECRET=<different-strong-random-64-char-string>
BCRYPT_ROUNDS=12
CORS_ORIGIN=https://yourdomain.com
```

## Extending the System

### Adding New Resource

1. **Create Entity**
   ```typescript
   @Entity('posts')
   export class Post {
     @PrimaryGeneratedColumn('uuid')
     id: string;
     // ... fields
   }
   ```

2. **Create DTOs**
   - CreatePostDto
   - UpdatePostDto

3. **Create Service**
   - Business logic
   - Database operations

4. **Create Controller**
   - HTTP endpoints
   - Add guards and decorators

5. **Create Module**
   - Register in app.module.ts

6. **Add Permissions**
   - posts:create
   - posts:read
   - posts:update
   - posts:delete

### Adding Custom Guard

```typescript
@Injectable()
export class CustomGuard implements CanActivate {
  canActivate(context: ExecutionContext): boolean {
    const request = context.switchToHttp().getRequest();
    // Your logic here
    return true;
  }
}
```

## Common Pitfalls & Solutions

### 1. Circular Dependencies
**Problem**: Module A imports Module B, which imports Module A

**Solution**: Use forwardRef() or restructure modules

### 2. Missing Relations
**Problem**: Data not loaded from database

**Solution**: Add `relations: ['role', 'permissions']` to query

### 3. Token Expiration
**Problem**: User logged out unexpectedly

**Solution**: Implement token refresh mechanism

### 4. Permission Confusion
**Problem**: Users can't access endpoints they should

**Solution**: Check role has required permissions, verify guard order

## Maintenance Guidelines

### Regular Tasks
- Update dependencies monthly
- Review and rotate JWT secrets
- Audit user permissions quarterly
- Clean up inactive users
- Monitor error logs
- Performance profiling

### Code Standards
- Follow NestJS conventions
- Use TypeScript strictly
- Write unit tests for business logic
- Document complex algorithms
- Keep services focused (single responsibility)

## Resources & References

- [NestJS Documentation](https://docs.nestjs.com/)
- [TypeORM Documentation](https://typeorm.io/)
- [JWT Best Practices](https://tools.ietf.org/html/rfc8725)
- [OWASP Security Guidelines](https://owasp.org/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
