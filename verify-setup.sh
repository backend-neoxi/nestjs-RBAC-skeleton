#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "🔍 Novera Backend Dashboard - Setup Verification"
echo "=================================================="
echo ""

# Check Node.js
echo -n "Checking Node.js... "
if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version)
    echo -e "${GREEN}✓${NC} Found $NODE_VERSION"
else
    echo -e "${RED}✗${NC} Node.js not found. Please install Node.js 18+"
    exit 1
fi

# Check npm
echo -n "Checking npm... "
if command -v npm &> /dev/null; then
    NPM_VERSION=$(npm --version)
    echo -e "${GREEN}✓${NC} Found v$NPM_VERSION"
else
    echo -e "${RED}✗${NC} npm not found"
    exit 1
fi

# Check PostgreSQL
echo -n "Checking PostgreSQL... "
if command -v psql &> /dev/null; then
    PG_VERSION=$(psql --version | awk '{print $3}')
    echo -e "${GREEN}✓${NC} Found v$PG_VERSION"
else
    echo -e "${YELLOW}⚠${NC} PostgreSQL not found (or not in PATH)"
fi

# Check if node_modules exists
echo -n "Checking dependencies... "
if [ -d "node_modules" ]; then
    echo -e "${GREEN}✓${NC} Dependencies installed"
else
    echo -e "${YELLOW}⚠${NC} Dependencies not installed. Run: npm install"
fi

# Check .env file
echo -n "Checking .env file... "
if [ -f ".env" ]; then
    echo -e "${GREEN}✓${NC} .env file exists"
else
    echo -e "${YELLOW}⚠${NC} .env file not found. Run: cp .env.example .env"
fi

# Check database connection
echo -n "Checking database connection... "
if [ -f ".env" ]; then
    source .env
    if command -v psql &> /dev/null; then
        if PGPASSWORD=$DB_PASSWORD psql -h $DB_HOST -U $DB_USERNAME -d $DB_DATABASE -c "SELECT 1" &> /dev/null; then
            echo -e "${GREEN}✓${NC} Database connection successful"
        else
            echo -e "${RED}✗${NC} Cannot connect to database"
            echo -e "  ${YELLOW}→${NC} Make sure PostgreSQL is running"
            echo -e "  ${YELLOW}→${NC} Create database: createdb $DB_DATABASE"
        fi
    else
        echo -e "${YELLOW}⚠${NC} Cannot verify (psql not available)"
    fi
else
    echo -e "${YELLOW}⚠${NC} Skipped (.env not found)"
fi

echo ""
echo "📋 Setup Steps:"
echo "==============="
echo ""

if [ ! -d "node_modules" ]; then
    echo -e "${YELLOW}1.${NC} Install dependencies:"
    echo "   npm install"
    echo ""
fi

if [ ! -f ".env" ]; then
    echo -e "${YELLOW}2.${NC} Create .env file:"
    echo "   cp .env.example .env"
    echo "   # Update .env with your database credentials"
    echo ""
fi

echo -e "${YELLOW}3.${NC} Create database (if not exists):"
echo "   createdb novera_dashboard"
echo ""

echo -e "${YELLOW}4.${NC} Run migrations:"
echo "   npm run migration:run"
echo ""

echo -e "${YELLOW}5.${NC} Seed initial data:"
echo "   npm run seed"
echo ""

echo -e "${YELLOW}6.${NC} Start development server:"
echo "   npm run start:dev"
echo ""

echo "📚 Documentation:"
echo "================="
echo "• README.md         - Complete documentation"
echo "• QUICKSTART.md     - Quick setup guide"
echo "• API_EXAMPLES.md   - API usage examples"
echo "• ARCHITECTURE.md   - Architecture details"
echo "• PROJECT_SUMMARY.md - Project overview"
echo ""

echo "🔗 After starting the server:"
echo "============================="
echo "• API:     http://localhost:3000/api/v1"
echo "• Swagger: http://localhost:3000/api/docs"
echo ""

echo "🔐 Default Admin Credentials:"
echo "=============================="
echo "• Email:    admin@novera.com"
echo "• Password: Admin@123"
echo ""

echo -e "${GREEN}Setup verification complete!${NC}"
