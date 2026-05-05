/**
 * Seed script: Fix 8825608018 doctor + create test data for Pending, Active, Revoked tabs
 * Run: node seed-accounts.js
 */
require('dotenv').config();
const { sequelize } = require('./src/config/database');
const Profile = require('./src/models/profile.model');

async function seed() {
    try {
        await sequelize.authenticate();
        console.log('DB connected.');

        // Sync to ensure new columns (revocation_reason, updated ENUMs) exist
        await sequelize.sync({ alter: true });
        console.log('DB synced.');

        // 1. Fix existing doctor 8825608018 → make Active
        const existingDoctor = await Profile.findOne({ where: { mobile: '+91 8825608018' } });
        if (existingDoctor) {
            await existingDoctor.update({
                approval_status: 'approved',
                is_active: true,
                is_verified: true,
                status: 'active',
                is_profile_filled: true,
            });
            console.log(`✔ Fixed 8825608018 → Active (id: ${existingDoctor.id})`);
        } else {
            console.log('⚠ Doctor 8825608018 not found in DB');
        }

        // 2. Seed Pending users (is_profile_filled=true, approval_status=pending)
        const pendingUsers = [
            {
                display_name: 'Dr. Priya Sharma',
                first_name: 'Priya',
                last_name: 'Sharma',
                email: 'priya.sharma@test.com',
                mobile: '+91 9000000001',
                role: 'doctor',
                education: 'BVSc & AH',
                district: 'Chennai',
                state: 'Tamil Nadu',
                registered_number: 'TN-VET-2024-001',
                approval_status: 'pending',
                status: 'under_review',
                is_profile_filled: true,
                is_active: true,
            },
            {
                display_name: 'Ravi Kumar',
                first_name: 'Ravi',
                last_name: 'Kumar',
                email: 'ravi.kumar@test.com',
                mobile: '+91 9000000002',
                role: 'ai_practitioner',
                education: 'Diploma in AI',
                district: 'Madurai',
                state: 'Tamil Nadu',
                registered_number: 'TN-AI-2024-002',
                approval_status: 'pending',
                status: 'under_review',
                is_profile_filled: true,
                is_active: true,
            },
        ];

        // 3. Seed Active users (approved, active)
        const activeUsers = [
            {
                display_name: 'Dr. Anitha Raj',
                first_name: 'Anitha',
                last_name: 'Raj',
                email: 'anitha.raj@test.com',
                mobile: '+91 9000000003',
                role: 'doctor',
                education: 'MVSc',
                district: 'Coimbatore',
                state: 'Tamil Nadu',
                registered_number: 'TN-VET-2024-003',
                approval_status: 'approved',
                status: 'active',
                is_profile_filled: true,
                is_active: true,
                is_verified: true,
            },
            {
                display_name: 'Senthil Murugan',
                first_name: 'Senthil',
                last_name: 'Murugan',
                email: 'senthil.m@test.com',
                mobile: '+91 9000000004',
                role: 'ai_practitioner',
                education: 'Diploma in AI',
                district: 'Salem',
                state: 'Tamil Nadu',
                registered_number: 'TN-AI-2024-004',
                approval_status: 'approved',
                status: 'active',
                is_profile_filled: true,
                is_active: true,
                is_verified: true,
            },
        ];

        // 4. Seed Revoked users
        const revokedUsers = [
            {
                display_name: 'Dr. Vijay Babu',
                first_name: 'Vijay',
                last_name: 'Babu',
                email: 'vijay.babu@test.com',
                mobile: '+91 9000000005',
                role: 'doctor',
                education: 'BVSc & AH',
                district: 'Trichy',
                state: 'Tamil Nadu',
                registered_number: 'TN-VET-2024-005',
                approval_status: 'revoked',
                status: 'revoked',
                is_profile_filled: true,
                is_active: false,
                is_verified: true,
                revocation_reason: 'Repeated violation of treatment protocols and unauthorized use of restricted medications.',
            },
            {
                display_name: 'Lakshmi Devi',
                first_name: 'Lakshmi',
                last_name: 'Devi',
                email: 'lakshmi.d@test.com',
                mobile: '+91 9000000006',
                role: 'ai_practitioner',
                education: 'Diploma in AI',
                district: 'Erode',
                state: 'Tamil Nadu',
                registered_number: 'TN-AI-2024-006',
                approval_status: 'revoked',
                status: 'revoked',
                is_profile_filled: true,
                is_active: false,
                is_verified: true,
                revocation_reason: 'Failed to maintain proper AI records and missed multiple scheduled inseminations.',
            },
        ];

        // Upsert all seed users (by mobile, to avoid duplicates)
        for (const userData of [...pendingUsers, ...activeUsers, ...revokedUsers]) {
            const [user, created] = await Profile.findOrCreate({
                where: { mobile: userData.mobile },
                defaults: userData,
            });
            if (!created) {
                await user.update(userData);
                console.log(`✔ Updated: ${userData.display_name} (${userData.mobile}) → ${userData.approval_status}`);
            } else {
                console.log(`✔ Created: ${userData.display_name} (${userData.mobile}) → ${userData.approval_status}`);
            }
        }

        console.log('\n✅ Seeding complete!');
        console.log('  Pending: 2 users');
        console.log('  Active: 2 users + 8825608018');
        console.log('  Revoked: 2 users');

        process.exit(0);
    } catch (err) {
        console.error('❌ Seed error:', err);
        process.exit(1);
    }
}

seed();
