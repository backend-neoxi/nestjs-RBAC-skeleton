#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color
BOLD='\033[1m'

# Configuration
API_BASE_URL="http://localhost:3000/api/v1"
TOKEN=""

# Function to print colored messages
print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_header() {
    echo -e "\n${BOLD}${BLUE}=== $1 ===${NC}\n"
}

# Function to login and get token
login() {
    print_header "Login"
    
    read -p "Enter admin email [admin@novera.com]: " email
    email=${email:-admin@novera.com}
    
    read -sp "Enter password [Admin@123]: " password
    password=${password:-Admin@123}
    echo ""
    
    response=$(curl -s -X POST "$API_BASE_URL/auth/login" \
        -H "Content-Type: application/json" \
        -d "{\"email\":\"$email\",\"password\":\"$password\"}")
    
    TOKEN=$(echo "$response" | grep -o '"accessToken":"[^"]*' | cut -d'"' -f4)
    
    if [ -z "$TOKEN" ]; then
        print_error "Login failed. Please check credentials."
        echo "$response"
        exit 1
    fi
    
    print_success "Login successful!"
}

# Function to list all roles
list_roles() {
    print_header "Available Roles"
    
    response=$(curl -s -X GET "$API_BASE_URL/roles?limit=100" \
        -H "Authorization: Bearer $TOKEN")
    
    echo "$response" | jq -r '.data.data[] | "\(.id) - \(.name): \(.description // "No description")"' 2>/dev/null
    
    if [ $? -ne 0 ]; then
        print_error "Failed to fetch roles"
        echo "$response"
    fi
}

# Function to list all permissions
list_permissions() {
    print_header "Available Permissions"
    
    response=$(curl -s -X GET "$API_BASE_URL/permissions?limit=100" \
        -H "Authorization: Bearer $TOKEN")
    
    echo "$response" | jq -r '.data.data[] | "\(.id) - \(.name): \(.description // "No description")"' 2>/dev/null
    
    if [ $? -ne 0 ]; then
        print_error "Failed to fetch permissions"
        echo "$response"
    fi
}

# Function to list all users
list_users() {
    print_header "All Users"
    
    read -p "Enter page number [1]: " page
    page=${page:-1}
    
    read -p "Enter limit [10]: " limit
    limit=${limit:-10}
    
    response=$(curl -s -X GET "$API_BASE_URL/users?page=$page&limit=$limit" \
        -H "Authorization: Bearer $TOKEN")
    
    echo "$response" | jq -r '.data.data[] | "ID: \(.id)\nEmail: \(.email)\nName: \(.firstName) \(.lastName)\nActive: \(.isActive)\nRoles: \([.roles[].name] | join(", "))\n---"' 2>/dev/null
    
    if [ $? -ne 0 ]; then
        print_error "Failed to fetch users"
        echo "$response"
    fi
}

# Function to create a new user
create_user() {
    print_header "Create New User"
    
    read -p "Enter email: " email
    read -p "Enter first name: " firstName
    read -p "Enter last name: " lastName
    read -sp "Enter password (min 8 chars, 1 upper, 1 lower, 1 number, 1 special): " password
    echo ""
    
    if [ -z "$email" ] || [ -z "$firstName" ] || [ -z "$lastName" ] || [ -z "$password" ]; then
        print_error "All fields are required"
        return
    fi
    
    response=$(curl -s -X POST "$API_BASE_URL/auth/register" \
        -H "Content-Type: application/json" \
        -d "{\"email\":\"$email\",\"firstName\":\"$firstName\",\"lastName\":\"$lastName\",\"password\":\"$password\"}")
    
    user_id=$(echo "$response" | jq -r '.data.user.id' 2>/dev/null)
    
    if [ "$user_id" = "null" ] || [ -z "$user_id" ]; then
        print_error "Failed to create user"
        echo "$response" | jq '.' 2>/dev/null || echo "$response"
        return
    fi
    
    print_success "User created successfully! User ID: $user_id"
    
    # Ask if user wants to assign roles
    read -p "Do you want to assign roles to this user? (y/n): " assign_roles
    
    if [ "$assign_roles" = "y" ] || [ "$assign_roles" = "Y" ]; then
        assign_roles_to_user "$user_id"
    fi
}

# Function to assign roles to user
assign_roles_to_user() {
    local user_id=$1
    
    if [ -z "$user_id" ]; then
        read -p "Enter user ID: " user_id
    fi
    
    print_header "Assign Roles to User"
    list_roles
    
    echo ""
    print_info "Enter role IDs separated by spaces (or comma)"
    read -p "Role IDs: " role_ids_input
    
    # Convert to JSON array
    role_ids=$(echo "$role_ids_input" | tr ' ,' '\n' | grep -v '^$' | sed 's/^/"/' | sed 's/$/"/' | paste -sd, - | sed 's/^/[/' | sed 's/$/]/')
    
    response=$(curl -s -X POST "$API_BASE_URL/users/$user_id/roles" \
        -H "Authorization: Bearer $TOKEN" \
        -H "Content-Type: application/json" \
        -d "{\"roleIds\":$role_ids}")
    
    if echo "$response" | grep -q '"id"'; then
        print_success "Roles assigned successfully!"
        echo "$response" | jq -r '.data | "User: \(.email)\nRoles: \([.roles[].name] | join(", "))"' 2>/dev/null
    else
        print_error "Failed to assign roles"
        echo "$response" | jq '.' 2>/dev/null || echo "$response"
    fi
}

# Function to create a role
create_role() {
    print_header "Create New Role"
    
    read -p "Enter role name: " role_name
    read -p "Enter role description: " role_description
    
    if [ -z "$role_name" ]; then
        print_error "Role name is required"
        return
    fi
    
    # Ask if user wants to assign permissions
    read -p "Do you want to assign permissions now? (y/n): " assign_perms
    
    permission_ids="[]"
    if [ "$assign_perms" = "y" ] || [ "$assign_perms" = "Y" ]; then
        list_permissions
        echo ""
        print_info "Enter permission IDs separated by spaces (or comma)"
        read -p "Permission IDs: " perm_ids_input
        
        if [ ! -z "$perm_ids_input" ]; then
            permission_ids=$(echo "$perm_ids_input" | tr ' ,' '\n' | grep -v '^$' | sed 's/^/"/' | sed 's/$/"/' | paste -sd, - | sed 's/^/[/' | sed 's/$/]/')
        fi
    fi
    
    response=$(curl -s -X POST "$API_BASE_URL/roles" \
        -H "Authorization: Bearer $TOKEN" \
        -H "Content-Type: application/json" \
        -d "{\"name\":\"$role_name\",\"description\":\"$role_description\",\"permissionIds\":$permission_ids}")
    
    if echo "$response" | grep -q '"id"'; then
        print_success "Role created successfully!"
        echo "$response" | jq -r '.data | "ID: \(.id)\nName: \(.name)\nDescription: \(.description // "N/A")\nPermissions: \([.permissions[].name] | join(", "))"' 2>/dev/null
    else
        print_error "Failed to create role"
        echo "$response" | jq '.' 2>/dev/null || echo "$response"
    fi
}

# Function to create a permission
create_permission() {
    print_header "Create New Permission"
    
    read -p "Enter resource name (e.g., posts, comments): " resource
    read -p "Enter action (e.g., create, read, update, delete): " action
    
    if [ -z "$resource" ] || [ -z "$action" ]; then
        print_error "Resource and action are required"
        return
    fi
    
    permission_name="${resource}:${action}"
    read -p "Enter permission name [$permission_name]: " custom_name
    permission_name=${custom_name:-$permission_name}
    
    read -p "Enter description: " description
    
    response=$(curl -s -X POST "$API_BASE_URL/permissions" \
        -H "Authorization: Bearer $TOKEN" \
        -H "Content-Type: application/json" \
        -d "{\"name\":\"$permission_name\",\"resource\":\"$resource\",\"action\":\"$action\",\"description\":\"$description\"}")
    
    if echo "$response" | grep -q '"id"'; then
        print_success "Permission created successfully!"
        echo "$response" | jq -r '.data | "ID: \(.id)\nName: \(.name)\nResource: \(.resource)\nAction: \(.action)\nDescription: \(.description // "N/A")"' 2>/dev/null
    else
        print_error "Failed to create permission"
        echo "$response" | jq '.' 2>/dev/null || echo "$response"
    fi
}

# Function to view user details
view_user() {
    print_header "View User Details"
    
    read -p "Enter user ID or 'me' for current user: " user_id
    
    if [ "$user_id" = "me" ]; then
        endpoint="$API_BASE_URL/users/me"
    else
        endpoint="$API_BASE_URL/users/$user_id"
    fi
    
    response=$(curl -s -X GET "$endpoint" \
        -H "Authorization: Bearer $TOKEN")
    
    echo "$response" | jq -r '.data | "ID: \(.id)\nEmail: \(.email)\nName: \(.firstName) \(.lastName)\nActive: \(.isActive)\nEmail Verified: \(.isEmailVerified)\nLast Login: \(.lastLoginAt // "Never")\nCreated: \(.createdAt)\nRoles: \([.roles[] | .name] | join(", "))\n\nRole Details:"' 2>/dev/null
    echo "$response" | jq -r '.data.roles[] | "  - \(.name): \([.permissions[].name] | join(", "))"' 2>/dev/null
    
    if [ $? -ne 0 ]; then
        print_error "Failed to fetch user details"
        echo "$response"
    fi
}

# Function to update user
update_user() {
    print_header "Update User"
    
    read -p "Enter user ID: " user_id
    
    if [ -z "$user_id" ]; then
        print_error "User ID is required"
        return
    fi
    
    echo "Leave fields empty to keep current values"
    read -p "Enter new email: " email
    read -p "Enter new first name: " firstName
    read -p "Enter new last name: " lastName
    read -p "Set active status (true/false): " isActive
    
    # Build JSON
    json="{"
    [ ! -z "$email" ] && json="$json\"email\":\"$email\","
    [ ! -z "$firstName" ] && json="$json\"firstName\":\"$firstName\","
    [ ! -z "$lastName" ] && json="$json\"lastName\":\"$lastName\","
    [ ! -z "$isActive" ] && json="$json\"isActive\":$isActive,"
    json="${json%,}}"
    
    if [ "$json" = "{}" ]; then
        print_warning "No fields to update"
        return
    fi
    
    response=$(curl -s -X PATCH "$API_BASE_URL/users/$user_id" \
        -H "Authorization: Bearer $TOKEN" \
        -H "Content-Type: application/json" \
        -d "$json")
    
    if echo "$response" | grep -q '"id"'; then
        print_success "User updated successfully!"
        echo "$response" | jq -r '.data | "Email: \(.email)\nName: \(.firstName) \(.lastName)\nActive: \(.isActive)"' 2>/dev/null
    else
        print_error "Failed to update user"
        echo "$response" | jq '.' 2>/dev/null || echo "$response"
    fi
}

# Function to delete user
delete_user() {
    print_header "Delete User"
    
    read -p "Enter user ID: " user_id
    
    if [ -z "$user_id" ]; then
        print_error "User ID is required"
        return
    fi
    
    read -p "Are you sure you want to delete this user? (yes/no): " confirm
    
    if [ "$confirm" != "yes" ]; then
        print_warning "Deletion cancelled"
        return
    fi
    
    response=$(curl -s -X DELETE "$API_BASE_URL/users/$user_id" \
        -H "Authorization: Bearer $TOKEN")
    
    if echo "$response" | grep -q '"message"'; then
        print_success "User deleted successfully!"
    else
        print_error "Failed to delete user"
        echo "$response" | jq '.' 2>/dev/null || echo "$response"
    fi
}

# Function to view user permissions
view_user_permissions() {
    print_header "View User Permissions"
    
    read -p "Enter user ID: " user_id
    
    if [ -z "$user_id" ]; then
        print_error "User ID is required"
        return
    fi
    
    response=$(curl -s -X GET "$API_BASE_URL/users/$user_id/permissions" \
        -H "Authorization: Bearer $TOKEN")
    
    echo "$response" | jq -r '.data | "User: \(.email)\n\nRoles:"' 2>/dev/null
    echo "$response" | jq -r '.data.roles[] | "  - \(.name)"' 2>/dev/null
    echo -e "\nPermissions:"
    echo "$response" | jq -r '.data.permissions[] | "  - \(.name): \(.description // "N/A")"' 2>/dev/null
    
    if [ $? -ne 0 ]; then
        print_error "Failed to fetch user permissions"
        echo "$response"
    fi
}

# Main menu
show_menu() {
    echo -e "\n${BOLD}${BLUE}╔════════════════════════════════════════╗${NC}"
    echo -e "${BOLD}${BLUE}║   Novera User Management System       ║${NC}"
    echo -e "${BOLD}${BLUE}╚════════════════════════════════════════╝${NC}\n"
    
    echo "User Management:"
    echo "  1) Create new user"
    echo "  2) List all users"
    echo "  3) View user details"
    echo "  4) Update user"
    echo "  5) Delete user"
    echo "  6) Assign roles to user"
    echo "  7) View user permissions"
    echo ""
    echo "Role Management:"
    echo "  8) Create new role"
    echo "  9) List all roles"
    echo ""
    echo "Permission Management:"
    echo " 10) Create new permission"
    echo " 11) List all permissions"
    echo ""
    echo "Other:"
    echo " 12) Re-login"
    echo "  0) Exit"
    echo ""
}

# Check if jq is installed
if ! command -v jq &> /dev/null; then
    print_warning "jq is not installed. Output will be raw JSON."
    print_info "Install jq for better formatting: brew install jq (macOS) or apt install jq (Linux)"
    echo ""
fi

# Main program
clear
echo -e "${BOLD}${BLUE}"
cat << "EOF"
╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║    _   _                                                  ║
║   | \ | | _____   _____ _ __ __ _                        ║
║   |  \| |/ _ \ \ / / _ \ '__/ _` |                       ║
║   | |\  | (_) \ V /  __/ | | (_| |                       ║
║   |_| \_|\___/ \_/ \___|_|  \__,_|                       ║
║                                                           ║
║           User Management System                         ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

# Login first
login

# Main loop
while true; do
    show_menu
    read -p "Enter your choice: " choice
    
    case $choice in
        1) create_user ;;
        2) list_users ;;
        3) view_user ;;
        4) update_user ;;
        5) delete_user ;;
        6) assign_roles_to_user "" ;;
        7) view_user_permissions ;;
        8) create_role ;;
        9) list_roles ;;
        10) create_permission ;;
        11) list_permissions ;;
        12) login ;;
        0)
            echo ""
            print_success "Goodbye!"
            exit 0
            ;;
        *)
            print_error "Invalid choice. Please try again."
            ;;
    esac
    
    echo ""
    read -p "Press Enter to continue..."
done
