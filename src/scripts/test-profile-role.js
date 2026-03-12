const { Profile } = require('../models');
const ProfileService = require('../services/profile.service');

async function runTest() {
    try {
        console.log("--- TEST: Create AI Practitioner Profile ---");
        const aiData = {
            display_name: 'Test AI Tech',
            first_name: 'Test',
            last_name: 'Tech',
            email: `testai${Date.now()}@example.com`,
            mobile: `+91 ${Math.floor(1000000000 + Math.random() * 9000000000)}`,
            registered_number: `AIT${Date.now()}`,
            role: 'ai_practitioner',
            education: ' Diploma in Animal Husbandry ', // Test leading/trailing spaces
            employed_in: ' Private Inseminator '      // Test leading/trailing spaces
        };

        const created = await ProfileService.createProfile(aiData);
        console.log("Created Profile Role:", created.role); // Should be 'ai_practitioner'
        console.log("Created Profile Education:", created.profile.education); // Should be 'Diploma in Animal Husbandry'
        console.log("Created Profile Employed In:", created.profile.employed_in); // Should be 'Private Inseminator'
        console.log("Was education trimmed?", created.profile.education === 'Diploma in Animal Husbandry');
        console.log("Was employed_in trimmed?", created.profile.employed_in === 'Private Inseminator');

        console.log("\n--- TEST: Update Profile ---");
        const updateData = {
            education: ' B.V.SC.,& A.H.   ',
            employed_in: '   Private Practitioner '
        };

        // Assuming we update the profile we just created
        const updatedProfile = await ProfileService.updateProfile(created.profile.id, updateData);
        console.log("Updated Profile Education:", updatedProfile.education); // Should be trimmed
        console.log("Updated Profile Employed In:", updatedProfile.employed_in); // Should be trimmed

        // Explicitly testing stripping role from update
        const updateWithRoleData = {
            role: 'admin' // Attempting to escalate privileges
        };

        let beforeRole = updatedProfile.role;
        const profileAfterRoleAttempt = await ProfileService.updateProfile(created.profile.id, updateWithRoleData);
        console.log("Attempted to update role. Before:", beforeRole, "After:", profileAfterRoleAttempt.role);
        console.log("Did role update fail as expected?", beforeRole === profileAfterRoleAttempt.role);


    } catch (err) {
        console.error("Test Error:", err);
    } finally {
        process.exit(0);
    }
}

runTest();
