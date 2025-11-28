import * as bcrypt from 'bcrypt';
import { config } from 'dotenv';
import { DataSource } from 'typeorm';
import { dataSourceOptions } from '../../config/typeorm.config';

config();

const seedDatabase = async () => {
  const dataSource = new DataSource(dataSourceOptions);
  await dataSource.initialize();

  console.log('🌱 Starting database seeding...');

  // Create permissions
  const permissionsData = [
    // User permissions
    { name: 'users:create', resource: 'users', action: 'create', description: 'Create new users' },
    { name: 'users:read', resource: 'users', action: 'read', description: 'View users' },
    { name: 'users:update', resource: 'users', action: 'update', description: 'Update users' },
    { name: 'users:delete', resource: 'users', action: 'delete', description: 'Delete users' },
    
    // Role permissions
    { name: 'roles:create', resource: 'roles', action: 'create', description: 'Create new roles' },
    { name: 'roles:read', resource: 'roles', action: 'read', description: 'View roles' },
    { name: 'roles:update', resource: 'roles', action: 'update', description: 'Update roles' },
    { name: 'roles:delete', resource: 'roles', action: 'delete', description: 'Delete roles' },
    
    // Permission permissions
    { name: 'permissions:create', resource: 'permissions', action: 'create', description: 'Create new permissions' },
    { name: 'permissions:read', resource: 'permissions', action: 'read', description: 'View permissions' },
    { name: 'permissions:update', resource: 'permissions', action: 'update', description: 'Update permissions' },
    { name: 'permissions:delete', resource: 'permissions', action: 'delete', description: 'Delete permissions' },
  ];

  console.log('Creating permissions...');
  const permissions = [];
  for (const permData of permissionsData) {
    const permission = await dataSource.query(
      `INSERT INTO permissions (name, resource, action, description) 
       VALUES ($1, $2, $3, $4) 
       ON CONFLICT (name) DO NOTHING
       RETURNING id`,
      [permData.name, permData.resource, permData.action, permData.description]
    );
    if (permission.length > 0) {
      permissions.push({ ...permData, id: permission[0].id });
    } else {
      const existing = await dataSource.query(
        `SELECT id FROM permissions WHERE name = $1`,
        [permData.name]
      );
      permissions.push({ ...permData, id: existing[0].id });
    }
  }
  console.log(`✅ Created ${permissions.length} permissions`);

  // Create roles
  console.log('Creating roles...');
  
  // Admin role - full access
  const adminRole = await dataSource.query(
    `INSERT INTO roles (name, description) 
     VALUES ($1, $2) 
     ON CONFLICT (name) DO NOTHING
     RETURNING id`,
    ['admin', 'Administrator with full system access']
  );
  
  let adminRoleId;
  if (adminRole.length > 0) {
    adminRoleId = adminRole[0].id;
  } else {
    const existing = await dataSource.query(`SELECT id FROM roles WHERE name = 'admin'`);
    adminRoleId = existing[0].id;
  }

  // Assign all permissions to admin
  for (const perm of permissions) {
    await dataSource.query(
      `INSERT INTO role_permissions (role_id, permission_id) 
       VALUES ($1, $2) 
       ON CONFLICT DO NOTHING`,
      [adminRoleId, perm.id]
    );
  }

  // Manager role - can manage users
  const managerRole = await dataSource.query(
    `INSERT INTO roles (name, description) 
     VALUES ($1, $2) 
     ON CONFLICT (name) DO NOTHING
     RETURNING id`,
    ['manager', 'Manager with user management access']
  );

  let managerRoleId;
  if (managerRole.length > 0) {
    managerRoleId = managerRole[0].id;
  } else {
    const existing = await dataSource.query(`SELECT id FROM roles WHERE name = 'manager'`);
    managerRoleId = existing[0].id;
  }

  // Assign user and role read permissions to manager
  const managerPermissions = permissions.filter(p => 
    ['users:read', 'users:update', 'roles:read'].includes(p.name)
  );
  
  for (const perm of managerPermissions) {
    await dataSource.query(
      `INSERT INTO role_permissions (role_id, permission_id) 
       VALUES ($1, $2) 
       ON CONFLICT DO NOTHING`,
      [managerRoleId, perm.id]
    );
  }

  // User role - basic access
  const userRole = await dataSource.query(
    `INSERT INTO roles (name, description) 
     VALUES ($1, $2) 
     ON CONFLICT (name) DO NOTHING
     RETURNING id`,
    ['user', 'Standard user with basic access']
  );

  let userRoleId;
  if (userRole.length > 0) {
    userRoleId = userRole[0].id;
  } else {
    const existing = await dataSource.query(`SELECT id FROM roles WHERE name = 'user'`);
    userRoleId = existing[0].id;
  }

  console.log('✅ Created 3 roles (admin, manager, user)');

  // Create admin user
  console.log('Creating default admin user...');
  const hashedPassword = await bcrypt.hash('Admin@123', 10);
  
  const adminUser = await dataSource.query(
    `INSERT INTO users (email, "firstName", "lastName", password, "isActive", "isEmailVerified") 
     VALUES ($1, $2, $3, $4, $5, $6) 
     ON CONFLICT (email) DO NOTHING
     RETURNING id`,
    ['admin@novera.com', 'Admin', 'User', hashedPassword, true, true]
  );

  if (adminUser.length > 0) {
    const adminUserId = adminUser[0].id;
    await dataSource.query(
      `INSERT INTO user_roles (user_id, role_id) 
       VALUES ($1, $2) 
       ON CONFLICT DO NOTHING`,
      [adminUserId, adminRoleId]
    );
    console.log('✅ Created admin user: admin@novera.com / Admin@123');
  } else {
    console.log('ℹ️  Admin user already exists');
  }

  console.log('🎉 Database seeding completed successfully!');
  console.log('\n📝 Default Credentials:');
  console.log('   Email: admin@novera.com');
  console.log('   Password: Admin@123');
  console.log('\n🔐 Default Roles:');
  console.log('   - admin: Full system access');
  console.log('   - manager: User management access');
  console.log('   - user: Basic access');

  await dataSource.destroy();
};

seedDatabase().catch((error) => {
  console.error('❌ Error seeding database:', error);
  process.exit(1);
});
