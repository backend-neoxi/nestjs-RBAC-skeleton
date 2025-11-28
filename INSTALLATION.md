# 🚀 Complete Installation Walkthrough

Follow these steps exactly to get your backend up and running.

## ✅ Step 1: Verify Prerequisites

Run the verification script:
```bash
./verify-setup.sh
```

This will check:
- ✓ Node.js (v18+)
- ✓ npm
- ✓ PostgreSQL
- ✓ Dependencies
- ✓ Configuration
- ✓ Database connection

## 📦 Step 2: Install Dependencies

```bash
npm install
```

This will install all required packages:
- NestJS framework
- TypeORM and PostgreSQL driver
- JWT and Passport for authentication
- Swagger for API documentation
- Class-validator for validation
- Bcrypt for password hashing
- And all other dependencies

## ⚙️ Step 3: Configure Environment

```bash
# Copy the example environment file
cp .env.example .env

# Open .env and update these values:
nano .env  # or use your preferred editor
```

**Required Configuration:**
```env
# Database - Update these with your PostgreSQL credentials
DB_HOST=localhost
DB_PORT=5432
DB_USERNAME=postgres          # Your PostgreSQL username
DB_PASSWORD=postgres          # Your PostgreSQL password
DB_DATABASE=novera_dashboard

# JWT Secrets - Generate strong random values for production
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
JWT_REFRESH_SECRET=your-super-secret-refresh-jwt-key-change-this-in-production

# CORS - Add your frontend URLs
CORS_ORIGIN=http://localhost:3000,http://localhost:5173
```

**Generate Strong Secrets (Optional but Recommended):**
```bash
# Generate a random secret for JWT_SECRET
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"

# Generate a random secret for JWT_REFRESH_SECRET
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

## 🗄️ Step 4: Setup Database

### Option A: Using createdb command
```bash
createdb novera_dashboard
```

### Option B: Using psql
```bash
psql -U postgres -c "CREATE DATABASE novera_dashboard;"
```

### Option C: Using PostgreSQL GUI
- Open pgAdmin or your preferred PostgreSQL client
- Create a new database named `novera_dashboard`

### Verify Database Creation
```bash
psql -U postgres -l | grep novera_dashboard
```

## 🔄 Step 5: Run Migrations

Migrations create all database tables and relationships:

```bash
npm run migration:run
```

Expected output:
```
query: SELECT * FROM current_schema()
query: SELECT version()
query: CREATE TABLE "users" ...
query: CREATE TABLE "roles" ...
query: CREATE TABLE "permissions" ...
...
Migration InitialMigration1700000000000 has been executed successfully.
```

### If Migration Fails

**Check database connection:**
```bash
psql -U postgres -d novera_dashboard -c "SELECT 1"
```

**View migration status:**
```bash
npm run typeorm migration:show
```

**Revert last migration (if needed):**
```bash
npm run migration:revert
```

## 🌱 Step 6: Seed Initial Data

This creates default roles, permissions, and admin user:

```bash
npm run seed
```

Expected output:
```
🌱 Starting database seeding...
Creating permissions...
✅ Created 12 permissions
Creating roles...
✅ Created 3 roles (admin, manager, user)
Creating default admin user...
✅ Created admin user: admin@novera.com / Admin@123
🎉 Database seeding completed successfully!

📝 Default Credentials:
   Email: admin@novera.com
   Password: Admin@123

🔐 Default Roles:
   - admin: Full system access
   - manager: User management access
   - user: Basic access
```

**What Gets Created:**

**Permissions (12 total):**
- users:create, users:read, users:update, users:delete
- roles:create, roles:read, roles:update, roles:delete
- permissions:create, permissions:read, permissions:update, permissions:delete

**Roles (3 total):**
- **admin**: All permissions
- **manager**: users:read, users:update, roles:read
- **user**: Basic access (no special permissions)

**Admin User:**
- Email: admin@novera.com
- Password: Admin@123
- Role: admin (full access)

## 🎬 Step 7: Start the Server

### Development Mode (Hot Reload)
```bash
npm run start:dev
```

Expected output:
```
[Nest] 12345  - 11/28/2025, 10:00:00 AM     LOG [NestFactory] Starting Nest application...
[Nest] 12345  - 11/28/2025, 10:00:00 AM     LOG [InstanceLoader] AppModule dependencies initialized
...
[Nest] 12345  - 11/28/2025, 10:00:01 AM     LOG [Bootstrap] 🚀 Application is running on: http://localhost:3000/api/v1
[Nest] 12345  - 11/28/2025, 10:00:01 AM     LOG [Bootstrap] 📚 Swagger documentation: http://localhost:3000/api/docs
[Nest] 12345  - 11/28/2025, 10:00:01 AM     LOG [Bootstrap] 🌍 Environment: development
```

### Production Mode
```bash
# Build the project
npm run build

# Start production server
npm run start:prod
```

## ✅ Step 8: Verify Installation

### 1. Check API Health
```bash
curl http://localhost:3000/api/v1/auth/login
```

Should return method not allowed (needs POST), which means server is running!

### 2. Open Swagger Documentation
```
http://localhost:3000/api/docs
```

You should see the interactive API documentation.

### 3. Test Login
```bash
curl -X POST http://localhost:3000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@novera.com",
    "password": "Admin@123"
  }'
```

Should return access token and user data.

### 4. Test Swagger UI
1. Go to http://localhost:3000/api/docs
2. Find `POST /api/v1/auth/login`
3. Click "Try it out"
4. Enter:
   ```json
   {
     "email": "admin@novera.com",
     "password": "Admin@123"
   }
   ```
5. Click "Execute"
6. Copy the `accessToken` from response
7. Click "Authorize" button (🔒 icon at top)
8. Paste token in format: `Bearer YOUR_TOKEN`
9. Click "Authorize"
10. Now you can test all protected endpoints!

## 🐳 Alternative: Using Docker

If you prefer Docker:

```bash
# Start containers (PostgreSQL + App)
docker-compose up -d

# Wait for database to be ready (about 10 seconds)
sleep 10

# Run migrations
docker-compose exec app npm run migration:run

# Seed database
docker-compose exec app npm run seed

# View logs
docker-compose logs -f app

# Stop containers
docker-compose down
```

Access the API at the same URLs:
- API: http://localhost:3000/api/v1
- Swagger: http://localhost:3000/api/docs

## 🎯 Next Steps After Installation

### 1. Explore the API
- Open http://localhost:3000/api/docs
- Login with admin credentials
- Test various endpoints
- Create new users, roles, permissions

### 2. Understand the Structure
```bash
# View the project structure
tree -L 3 src/

# Read documentation
cat README.md
cat ARCHITECTURE.md
```

### 3. Create Your First Custom User
```bash
curl -X POST http://localhost:3000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "your.email@example.com",
    "firstName": "Your",
    "lastName": "Name",
    "password": "YourP@ssw0rd123"
  }'
```

### 4. Integrate with Frontend
- Copy the Axios setup from README.md
- Implement authentication service
- Create protected routes
- Add role/permission checks

### 5. Customize for Your Needs
- Add new modules
- Create custom permissions
- Define business-specific roles
- Extend user model

## 🆘 Troubleshooting

### Port Already in Use
```bash
# Check what's using port 3000
lsof -i :3000

# Kill the process
kill -9 <PID>

# Or change port in .env
PORT=3001
```

### Database Connection Failed
```bash
# Check if PostgreSQL is running
pg_isready

# Start PostgreSQL (macOS with Homebrew)
brew services start postgresql@14

# Start PostgreSQL (Linux)
sudo systemctl start postgresql

# Check PostgreSQL status
pg_isready -U postgres
```

### Migration Already Exists
```bash
# View migration status
npm run typeorm migration:show

# Revert if needed
npm run migration:revert

# Run again
npm run migration:run
```

### Cannot Find Module Errors
```bash
# Clean install
rm -rf node_modules package-lock.json
npm install
```

### TypeORM Errors
```bash
# Make sure TypeORM CLI has access to compiled files
npm run build

# Then run migration commands
```

## 📚 Additional Resources

- **README.md** - Complete documentation
- **QUICKSTART.md** - Quick reference
- **API_EXAMPLES.md** - cURL examples
- **ARCHITECTURE.md** - Design decisions
- **PROJECT_SUMMARY.md** - What's included

## 🎓 Learning Path

1. **Day 1**: Setup and explore Swagger docs
2. **Day 2**: Understand authentication flow
3. **Day 3**: Learn role and permission system
4. **Day 4**: Integrate with frontend
5. **Day 5**: Customize and extend

## ✅ Installation Checklist

- [ ] Node.js 18+ installed
- [ ] PostgreSQL 14+ installed
- [ ] Dependencies installed (`npm install`)
- [ ] .env file created and configured
- [ ] Database created
- [ ] Migrations run successfully
- [ ] Data seeded
- [ ] Server starts without errors
- [ ] Swagger docs accessible
- [ ] Login test successful
- [ ] Ready to develop! 🚀

## 🎉 Success!

If you can:
1. ✓ Access http://localhost:3000/api/docs
2. ✓ Login with admin@novera.com / Admin@123
3. ✓ See your JWT token
4. ✓ Test protected endpoints

**Congratulations! Your backend is fully operational!** 🎊

You now have a production-ready, enterprise-grade authentication and authorization system. Happy coding! 🚀
