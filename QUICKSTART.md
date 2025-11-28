# Quick Start Guide

## 1. Prerequisites Check
```bash
# Check Node.js version (should be 18+)
node --version

# Check PostgreSQL (should be 14+)
psql --version
```

## 2. Installation Steps

```bash
# Install dependencies
npm install

# Copy environment file
cp .env.example .env

# Update .env with your database credentials
```

## 3. Database Setup

```bash
# Create database
createdb novera_dashboard

# Or using psql
psql -U postgres -c "CREATE DATABASE novera_dashboard;"

# Run migrations
npm run migration:run

# Seed initial data
npm run seed
```

## 4. Start Development

```bash
# Start in development mode
npm run start:dev
```

Application will be available at:
- API: http://localhost:3000/api/v1
- Swagger: http://localhost:3000/api/docs

## 5. Test Login

Use the default admin credentials:
- **Email**: admin@novera.com
- **Password**: Admin@123

## Using Docker (Alternative)

```bash
# Build and start containers
docker-compose up -d

# Run migrations
docker-compose exec app npm run migration:run

# Seed database
docker-compose exec app npm run seed

# View logs
docker-compose logs -f app
```

## Common Commands

```bash
# Development
npm run start:dev

# Build
npm run build

# Production
npm run start:prod

# Migrations
npm run migration:run
npm run migration:revert

# Seed
npm run seed

# Tests
npm run test
npm run test:e2e
```

## Default Roles and Permissions

### Roles
- **admin**: Full system access
- **manager**: User management access (users:read, users:update, roles:read)
- **user**: Basic access

### Permissions
Created for resources: users, roles, permissions
Actions: create, read, update, delete

Format: `{resource}:{action}`
Examples: `users:create`, `roles:read`, `permissions:update`

## Troubleshooting

### Database Connection Issues
```bash
# Check if PostgreSQL is running
pg_isready -U postgres

# Verify database exists
psql -U postgres -l | grep novera_dashboard
```

### Port Already in Use
```bash
# Change PORT in .env file
PORT=3001
```

### Migration Issues
```bash
# Check migration status
npm run typeorm migration:show

# Reset database (WARNING: destroys data)
npm run migration:revert
npm run migration:run
npm run seed
```

## Next Steps

1. Review API documentation at http://localhost:3000/api/docs
2. Test endpoints using Swagger UI
3. Integrate with your React frontend
4. Customize roles and permissions for your use case
5. Add additional modules as needed

## Support

For issues, check:
1. README.md for detailed documentation
2. .env.example for configuration reference
3. Swagger docs for API reference
