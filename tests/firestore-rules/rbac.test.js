const { test, before, beforeEach, after } = require('node:test');
const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const path = require('node:path');
    const {
        initializeTestEnvironment,
        assertSucceeds,
        assertFails,
    } = require('@firebase/rules-unit-testing');
    const {
    doc,
    getDoc,
    getDocs,
    collection,
    query,
    where,
    setDoc,
    updateDoc,
    deleteDoc,
    writeBatch,
    serverTimestamp,
    Timestamp,
    } = require('firebase/firestore');
const PROJECT_ID = 'demo-pillpaalala';
let testEnv;
function createTestDose() {
return {
    medicineId: 'medicine-a',
    medicineName: 'Updated Test Medicine',
    doseNote: 'Test dosage instructions',
    scheduledAt: Timestamp.fromMillis(
    Date.now() + 60 * 60 * 1000
    ),
    status: 'pending',
    takenAt: null,
    skippedAt: null,
    skipReason: null,
    recordedBy: null,
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
};
}
function markTestDoseTaken(uid) {
return {
    status: 'taken',
    takenAt: serverTimestamp(),
    skippedAt: null,
    skipReason: null,
    recordedBy: uid,
    updatedAt: serverTimestamp(),
};
}
function markTestDoseSkipped(uid) {
return {
    status: 'skipped',
    takenAt: null,
    skippedAt: serverTimestamp(),
    skipReason: 'Test skip reason',
    recordedBy: uid,
    updatedAt: serverTimestamp(),
};
}
function doseRef(db, doseId) {
return doc(
    db,
    'seniors',
    'senior-profile-a',
    'doses',
    doseId
);
}
function createTestMedicine(caregiverUid) {
return {
    name: 'Test Medicine',
    form: 'Tablet',
    doseNote: 'Test dosage instructions',
    notes: null,
    times: ['08:00', '20:00'],
    days: [1, 2, 3, 4, 5, 6, 7],
    startDate: null,
    endDate: null,
    paused: false,
    createdBy: caregiverUid,
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
};
}
async function createSeniorProfile(db, seniorId, caregiverUid) {
const batch = writeBatch(db);
const seniorRef = doc(db, 'seniors', seniorId);
const memberRef = doc(
    db,
    'seniors',
    seniorId,
    'members',
    caregiverUid
);
const membershipRef = doc(
    db,
    'users',
    caregiverUid,
    'memberships',
    seniorId
);
batch.set(seniorRef, {
    name: 'Test Senior Maria',
    birthYear: 1955,
    notes: null,
    emergencyContact: null,
    createdBy: caregiverUid,
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    archived: false,
    archivedAt: null,
});
batch.set(memberRef, {
    role: 'caregiver',
    displayName: 'Test Caregiver',
    joinedAt: serverTimestamp(),
});
batch.set(membershipRef, {
    role: 'caregiver',
    seniorName: 'Test Senior Maria',
    joinedAt: serverTimestamp(),
});
return batch.commit();
}
// Initialize our isolated testing environment.
    before(async () => {
    testEnv = await initializeTestEnvironment({
        projectId: PROJECT_ID,
        firestore: {
        host: '127.0.0.1',
        port: 8080,
        rules: readFileSync(
            path.resolve(__dirname, '../../firestore.rules'),
            'utf8'
        ),
        },
    });
});

beforeEach(async (t) => {
    await testEnv.clearFirestore();
    await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    const accounts = [
        {
        uid: 'caregiver-a',
        displayName: 'Caregiver A',
        accountType: 'caregiver',
        },
        {
        uid: 'caregiver-b',
        displayName: 'Caregiver B',
        accountType: 'caregiver',
        },
        {
        uid: 'family-a',
        displayName: 'Family A',
        accountType: 'family',
        },
        {
        uid: 'family-b',
        displayName: 'Family B',
        accountType: 'family',
        },
        {
        uid: 'senior-a',
        displayName: 'Senior A',
        accountType: 'senior',
        },
        {
        uid: 'senior-b',
        displayName: 'Senior B',
        accountType: 'senior',
        },
        {
        uid: 'legacy-caregiver',
        displayName: 'Legacy Caregiver',
        accountType: 'standard',
        },
    ];
    for (const account of accounts) {
        await setDoc(doc(db, 'users', account.uid), {
        displayName: account.displayName,
        accountType: account.accountType,
        createdAt: Timestamp.now(),
        });
    }
    });
    await testEnv.withSecurityRulesDisabled(async (context) => {
        const db = context.firestore();
        if (t.name !== 'Caregiver can create a senior profile with memberships') {
            await createSeniorProfile(db, 'senior-profile-a', 'caregiver-a');
            if (t.name !== 'Caregiver can add medicine to own senior profile') {
                await setDoc(medicineRef(db), {
                    ...createTestMedicine('caregiver-a'),
                    paused: t.name === 'Caregiver can resume medicine',
                });
            }
            if (t.name !== 'Caregiver can create pending dose records') {
                for (const id of ['dose-taken', 'dose-skipped', 'dose-future', 'dose-pending']) {
                    const completed = id === 'dose-taken' && [
                        'Caregiver cannot overwrite completed dose',
                        'Caregiver cannot delete completed dose',
                    ].includes(t.name);
                    await setDoc(doseRef(db, id), {
                        ...createTestDose(),
                        ...(completed ? markTestDoseTaken('caregiver-a') : {}),
                    });
                }
            }
            await linkMember(db, 'family-a', 'family');
            await linkMember(db, 'senior-a', 'senior');
        }
        await createSeniorProfile(db, 'senior-profile-b', 'caregiver-b');
        await setDoc(medicineRef(db, 'medicine-a', 'senior-profile-b'), createTestMedicine('caregiver-b'));
        await setDoc(doc(db, 'seniors', 'senior-profile-b', 'doses', 'dose-pending'), createTestDose());
        await createSeniorProfile(db, 'legacy-profile', 'legacy-caregiver');
        await setDoc(medicineRef(db, 'medicine-a', 'legacy-profile'), createTestMedicine('legacy-caregiver'));
        await setDoc(doc(db, 'users', 'test-existing-account'), {accountType: 'caregiver', displayName: 'Existing', createdAt: Timestamp.now()});
    });
});
// Clean up testing connections.
after(async () => {
if (testEnv) {
    await testEnv.cleanup();
}
});
// Test 1: Caregiver registration.
test('Caregiver can create own user profile', async () => {
const db = testEnv
    .authenticatedContext('test-caregiver-registration')
    .firestore();
await assertSucceeds(
    setDoc(doc(db, 'users', 'test-caregiver-registration'), {
    displayName: 'Test Caregiver',
    accountType: 'caregiver',
    createdAt: Timestamp.now(),
    })
);
});
// Test 2: Family registration.
test('Family can create own user profile', async () => {
const db = testEnv
    .authenticatedContext('test-family-registration')
    .firestore();
await assertSucceeds(
    setDoc(doc(db, 'users', 'test-family-registration'), {
    displayName: 'Test Family',
    accountType: 'family',
    createdAt: Timestamp.now(),
    })
);
});
// Test 3: Senior registration.
test('Senior can create own user profile', async () => {
const db = testEnv
    .authenticatedContext('test-senior-registration')
    .firestore();
await assertSucceeds(
    setDoc(doc(db, 'users', 'test-senior-registration'), {
    displayName: 'Test Senior',
    accountType: 'senior',
    createdAt: Timestamp.now(),
    })
);
});
// Test 4: Invalid account type.
test('Invalid account type is rejected', async () => {
const db = testEnv
    .authenticatedContext('test-invalid-role')
    .firestore();
await assertFails(
    setDoc(doc(db, 'users', 'test-invalid-role'), {
    displayName: 'Invalid User',
    accountType: 'admin',
    createdAt: Timestamp.now(),
    })
);
});
// Test 5: Legacy registration is prohibited.
test('New standard account is rejected', async () => {
const db = testEnv
    .authenticatedContext('test-legacy-registration')
    .firestore();
await assertFails(
    setDoc(doc(db, 'users', 'test-legacy-registration'), {
    displayName: 'Legacy User',
    accountType: 'standard',
    createdAt: Timestamp.now(),
    })
);
});
// Test 6: Unauthenticated access.
test('Unauthenticated user cannot read user profile', async () => {
const db = testEnv
    .unauthenticatedContext()
    .firestore();
await assertFails(
    getDoc(doc(db, 'users', 'test-existing-account'))
);
});
// ========================================
// ACCOUNT OWNERSHIP AND PRIVILEGE ESCALATION
// ========================================
// Test 7
test('Caregiver can read own user profile', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    getDoc(doc(db, 'users', 'caregiver-a'))
);
});
// Test 8
test('Family can read own user profile', async () => {
const db = testEnv
    .authenticatedContext('family-a')
    .firestore();
await assertSucceeds(
    getDoc(doc(db, 'users', 'family-a'))
);
});
// Test 9
test('Senior can read own user profile', async () => {
const db = testEnv
    .authenticatedContext('senior-a')
    .firestore();
await assertSucceeds(
    getDoc(doc(db, 'users', 'senior-a'))
);
});
// Test 10
test('Caregiver cannot read another user account', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertFails(
    getDoc(doc(db, 'users', 'caregiver-b'))
);
});
// Test 11
test('Family cannot promote itself to caregiver', async () => {
const db = testEnv
    .authenticatedContext('family-a')
    .firestore();
await assertFails(
    updateDoc(doc(db, 'users', 'family-a'), {
    accountType: 'caregiver',
    })
);
});
// Test 12
test('Senior cannot promote itself to caregiver', async () => {
const db = testEnv
    .authenticatedContext('senior-a')
    .firestore();
await assertFails(
    updateDoc(doc(db, 'users', 'senior-a'), {
    accountType: 'caregiver',
    })
);
});
// Test 13
test('Caregiver cannot change another user role', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertFails(
    updateDoc(doc(db, 'users', 'family-a'), {
    accountType: 'caregiver',
    })
);
});
// Test 14
test('User cannot create an account document for another UID', async () => {
const db = testEnv
    .authenticatedContext('family-a')
    .firestore();
await assertFails(
    setDoc(doc(db, 'users', 'unauthorized-account'), {
    displayName: 'Unauthorized Account',
    accountType: 'caregiver',
    createdAt: Timestamp.now(),
    })
);
});
// Test 15
test('User cannot delete own account document', async () => {
const db = testEnv
    .authenticatedContext('family-a')
    .firestore();
await assertFails(
    deleteDoc(doc(db, 'users', 'family-a'))
);
});
// Test 16
test('Existing legacy caregiver can read own account', async () => {
const db = testEnv
    .authenticatedContext('legacy-caregiver')
    .firestore();
await assertSucceeds(
    getDoc(doc(db, 'users', 'legacy-caregiver'))
);
});
// ========================================
// SENIOR PROFILE PERMISSIONS
// ========================================
// Test 17
test('Caregiver can create a senior profile with memberships', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    createSeniorProfile(
    db,
    'senior-profile-a',
    'caregiver-a'
    )
);
});
// Test 18
test('Caregiver can read own senior profile', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    getDoc(doc(db, 'seniors', 'senior-profile-a'))
);
});
// Test 19
test('Caregiver can query owned senior profiles', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
const seniorQuery = query(
    collection(db, 'seniors'),
    where('createdBy', '==', 'caregiver-a')
);
await assertSucceeds(getDocs(seniorQuery));
});
// Test 20
test('Caregiver can edit own senior profile', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    updateDoc(doc(db, 'seniors', 'senior-profile-a'), {
    name: 'Updated Test Senior Maria',
    updatedAt: serverTimestamp(),
    })
);
});
// Test 21
test('Caregiver cannot create senior without memberships', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertFails(
    setDoc(doc(db, 'seniors', 'incomplete-profile'), {
    name: 'Incomplete Senior',
    createdBy: 'caregiver-a',
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    archived: false,
    archivedAt: null,
    })
);
});
// Test 22
test('Family cannot create a senior profile', async () => {
const db = testEnv
    .authenticatedContext('family-a')
    .firestore();
await assertFails(
    createSeniorProfile(
    db,
    'unauthorized-family-profile',
    'family-a'
    )
);
});
// Test 23
test('Senior cannot create a senior profile', async () => {
const db = testEnv
    .authenticatedContext('senior-a')
    .firestore();
await assertFails(
    createSeniorProfile(
    db,
    'unauthorized-senior-profile',
    'senior-a'
    )
);
});
// Test 24
test('Unrelated caregiver cannot read senior profile', async () => {
const db = testEnv
    .authenticatedContext('caregiver-b')
    .firestore();
await assertFails(
    getDoc(doc(db, 'seniors', 'senior-profile-a'))
);
});
// Test 25
test('Unrelated caregiver cannot edit senior profile', async () => {
const db = testEnv
    .authenticatedContext('caregiver-b')
    .firestore();
await assertFails(
    updateDoc(doc(db, 'seniors', 'senior-profile-a'), {
    name: 'Unauthorized Update',
    updatedAt: serverTimestamp(),
    })
);
});
// Test 26
test('Caregiver cannot transfer senior ownership directly', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertFails(
    updateDoc(doc(db, 'seniors', 'senior-profile-a'), {
    createdBy: 'caregiver-b',
    updatedAt: serverTimestamp(),
    })
);
});
// Test 27
test('Caregiver cannot permanently delete senior profile', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertFails(
    deleteDoc(doc(db, 'seniors', 'senior-profile-a'))
);
});
// ========================================
// CAREGIVER MEDICINE MANAGEMENT
// ========================================
// Test 28
test('Caregiver can add medicine to own senior profile', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    setDoc(
    doc(db, 'seniors', 'senior-profile-a', 'medicines', 'medicine-a'),
    createTestMedicine('caregiver-a')
    )
);
});
// Test 29
test('Caregiver can read own senior medicine', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    getDoc(
    doc(db, 'seniors', 'senior-profile-a', 'medicines', 'medicine-a')
    )
);
});
// Test 30
test('Caregiver can list medicines for own senior', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    getDocs(
    collection(db, 'seniors', 'senior-profile-a', 'medicines')
    )
);
});
// Test 31
test('Caregiver can edit medicine information', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    updateDoc(
    doc(db, 'seniors', 'senior-profile-a', 'medicines', 'medicine-a'),
    {
        name: 'Updated Test Medicine',
        doseNote: 'Updated test instructions',
        updatedAt: serverTimestamp(),
    }
    )
);
});
// Test 32
test('Caregiver can edit medicine schedule', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    updateDoc(
    doc(db, 'seniors', 'senior-profile-a', 'medicines', 'medicine-a'),
    {
        times: ['09:00', '21:00'],
        days: [1, 3, 5],
        updatedAt: serverTimestamp(),
    }
    )
);
});
// Test 33
test('Caregiver can pause medicine', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    updateDoc(
    doc(db, 'seniors', 'senior-profile-a', 'medicines', 'medicine-a'),
    {
        paused: true,
        updatedAt: serverTimestamp(),
    }
    )
);
});
// Test 34
test('Caregiver can resume medicine', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    updateDoc(
    doc(db, 'seniors', 'senior-profile-a', 'medicines', 'medicine-a'),
    {
        paused: false,
        updatedAt: serverTimestamp(),
    }
    )
);
});
// Test 35
test('Caregiver cannot create medicine with empty name', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertFails(
    setDoc(
    doc(db, 'seniors', 'senior-profile-a', 'medicines', 'invalid-name'),
    {
        ...createTestMedicine('caregiver-a'),
        name: '',
    }
    )
);
});
// Test 36
test('Caregiver cannot create medicine with empty schedule', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertFails(
    setDoc(
    doc(db, 'seniors', 'senior-profile-a', 'medicines', 'invalid-schedule'),
    {
        ...createTestMedicine('caregiver-a'),
        times: [],
    }
    )
);
});
// Test 37
test('Caregiver cannot create medicine with invalid reminder days', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertFails(
    setDoc(
    doc(db, 'seniors', 'senior-profile-a', 'medicines', 'invalid-days'),
    {
        ...createTestMedicine('caregiver-a'),
        days: [8],
    }
    )
);
});
// Test 38
test('Caregiver cannot change medicine ownership', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertFails(
    updateDoc(
    doc(db, 'seniors', 'senior-profile-a', 'medicines', 'medicine-a'),
    {
        createdBy: 'caregiver-b',
        updatedAt: serverTimestamp(),
    }
    )
);
});
// Test 39
test('Unrelated caregiver cannot add medicine', async () => {
const db = testEnv
    .authenticatedContext('caregiver-b')
    .firestore();
await assertFails(
    setDoc(
    doc(db, 'seniors', 'senior-profile-a', 'medicines', 'unauthorized-medicine'),
    createTestMedicine('caregiver-b')
    )
);
});
// Test 40
test('Unrelated caregiver cannot edit medicine', async () => {
const db = testEnv
    .authenticatedContext('caregiver-b')
    .firestore();
await assertFails(
    updateDoc(
    doc(db, 'seniors', 'senior-profile-a', 'medicines', 'medicine-a'),
    {
        name: 'Unauthorized Update',
        updatedAt: serverTimestamp(),
    }
    )
);
});
// Test 41
test('Unrelated caregiver cannot read medicine', async () => {
const db = testEnv
    .authenticatedContext('caregiver-b')
    .firestore();
await assertFails(
    getDoc(
    doc(db, 'seniors', 'senior-profile-a', 'medicines', 'medicine-a')
    )
);
});
// Test 42
test('Caregiver cannot permanently delete medicine', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertFails(
    deleteDoc(
    doc(db, 'seniors', 'senior-profile-a', 'medicines', 'medicine-a')
    )
);
});
// ========================================
// CAREGIVER DOSE MANAGEMENT
// ========================================
// Test 43
test('Caregiver can create pending dose records', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
const doseIds = [
    'dose-taken',
    'dose-skipped',
    'dose-future',
    'dose-pending',
];
for (const doseId of doseIds) {
    await assertSucceeds(
    setDoc(doseRef(db, doseId), createTestDose())
    );
}
});
// Test 44
test('Caregiver can read own senior dose', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    getDoc(doseRef(db, 'dose-pending'))
);
});
// Test 45
test('Caregiver can list own senior doses', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    getDocs(
    collection(db, 'seniors', 'senior-profile-a', 'doses')
    )
);
});
// Test 46
test('Caregiver can mark pending dose as taken', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    updateDoc(
    doseRef(db, 'dose-taken'),
    markTestDoseTaken('caregiver-a')
    )
);
});
// Test 47
test('Caregiver can mark pending dose as skipped', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    updateDoc(
    doseRef(db, 'dose-skipped'),
    markTestDoseSkipped('caregiver-a')
    )
);
});
// Test 48
test('Caregiver cannot overwrite completed dose', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertFails(
    updateDoc(
    doseRef(db, 'dose-taken'),
    markTestDoseSkipped('caregiver-a')
    )
);
});
// Test 49
test('Caregiver cannot create an already completed dose', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertFails(
    setDoc(doseRef(db, 'invalid-completed-dose'), {
    ...createTestDose(),
    ...markTestDoseTaken('caregiver-a'),
    })
);
});
// Test 50
test('Caregiver cannot create dose for nonexistent medicine', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertFails(
    setDoc(doseRef(db, 'invalid-medicine-dose'), {
    ...createTestDose(),
    medicineId: 'nonexistent-medicine',
    })
);
});
// Test 51
test('Caregiver cannot directly change dose schedule', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertFails(
    updateDoc(doseRef(db, 'dose-pending'), {
    scheduledAt: Timestamp.fromMillis(
        Date.now() + 7200000
    ),
    updatedAt: serverTimestamp(),
    })
);
});
// Test 52
test('Caregiver cannot impersonate another dose recorder', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertFails(
    updateDoc(
    doseRef(db, 'dose-pending'),
    markTestDoseTaken('caregiver-b')
    )
);
});
// Test 53
test('Caregiver can delete future pending dose', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    deleteDoc(doseRef(db, 'dose-future'))
);
});
// Test 54
test('Caregiver cannot delete completed dose', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertFails(
    deleteDoc(doseRef(db, 'dose-taken'))
);
});
// Test 55
test('Unrelated caregiver cannot read dose', async () => {
const db = testEnv
    .authenticatedContext('caregiver-b')
    .firestore();
await assertFails(
    getDoc(doseRef(db, 'dose-pending'))
);
});
// Test 56
test('Unrelated caregiver cannot create dose', async () => {
const db = testEnv
    .authenticatedContext('caregiver-b')
    .firestore();
await assertFails(
    setDoc(
    doseRef(db, 'unauthorized-dose'),
    createTestDose()
    )
);
});
// Test 57
test('Unrelated caregiver cannot record medication intake', async () => {
const db = testEnv
    .authenticatedContext('caregiver-b')
    .firestore();
await assertFails(
    updateDoc(
    doseRef(db, 'dose-pending'),
    markTestDoseTaken('caregiver-b')
    )
);
});
// Test 58
test('Unrelated caregiver cannot delete pending dose', async () => {
const db = testEnv
    .authenticatedContext('caregiver-b')
    .firestore();
await assertFails(
    deleteDoc(doseRef(db, 'dose-pending'))
);
});
// Test 59
test('Caregiver cannot delete past pending dose', async () => {
const db = testEnv
    .authenticatedContext('caregiver-a')
    .firestore();
await assertSucceeds(
    setDoc(doseRef(db, 'dose-past'), {
    ...createTestDose(),
    scheduledAt: Timestamp.fromMillis(
        Date.now() - 3600000
    ),
    })
);
await assertFails(
    deleteDoc(doseRef(db, 'dose-past'))
);
});


// Additional RBAC tests. Each test gets a fresh emulator fixture.
function medicineRef(db, id = 'medicine-a', seniorId = 'senior-profile-a') {
    return doc(db, 'seniors', seniorId, 'medicines', id);
}
function profileRef(db, id = 'senior-profile-a') {
    return doc(db, 'seniors', id);
}
function asUser(uid) {
    return testEnv.authenticatedContext(uid).firestore();
}
async function linkMember(db, uid, role) {
    const batch = writeBatch(db);
    batch.set(doc(db, 'seniors', 'senior-profile-a', 'members', uid), {
        role, displayName: uid, joinedAt: serverTimestamp(),
    });
    batch.set(doc(db, 'users', uid, 'memberships', 'senior-profile-a'), {
        role, seniorName: 'Test Senior Maria', joinedAt: serverTimestamp(),
    });
    await batch.commit();
}
function allow(name, uid, operation) {
    test(name, async () => { await assertSucceeds(operation(asUser(uid))); });
}
function deny(name, uid, operation) {
    test(name, async () => { await assertFails(operation(asUser(uid))); });
}
function editProfile(db) {
    return updateDoc(profileRef(db), {name: 'Changed name', updatedAt: serverTimestamp()});
}
function editMedicine(db) {
    return updateDoc(medicineRef(db), {name: 'Changed medicine', updatedAt: serverTimestamp()});
}
function settings(db, gracePeriodMinutes = 15) {
    return updateDoc(profileRef(db), {reminderSettings: {enabled: true, gracePeriodMinutes}, updatedAt: serverTimestamp()});
}
function archive(db, archived = true) {
    return updateDoc(profileRef(db), {archived, archivedAt: archived ? serverTimestamp() : null, updatedAt: serverTimestamp()});
}

// Family and Senior: shared read access, distinct write permissions.
for (const [label, uid] of [['Family', 'family-a'], ['Senior', 'senior-a']]) {
    allow(`${label} can read linked senior profile`, uid, db => getDoc(profileRef(db)));
    allow(`${label} can read linked medicine`, uid, db => getDoc(medicineRef(db)));
    allow(`${label} can list linked medicines`, uid, db => getDocs(collection(db, 'seniors', 'senior-profile-a', 'medicines')));
    allow(`${label} can read linked dose`, uid, db => getDoc(doseRef(db, 'dose-pending')));
    allow(`${label} can list linked doses`, uid, db => getDocs(collection(db, 'seniors', 'senior-profile-a', 'doses')));
    allow(`${label} can list own memberships`, uid, db => getDocs(collection(db, 'users', uid, 'memberships')));
    deny(`${label} cannot edit senior profile`, uid, editProfile);
    deny(`${label} cannot archive senior profile`, uid, db => archive(db));
    deny(`${label} cannot add medicine`, uid, db => setDoc(medicineRef(db, 'new-medicine'), createTestMedicine(uid)));
    deny(`${label} cannot edit medicine`, uid, editMedicine);
    deny(`${label} cannot pause medicine`, uid, db => updateDoc(medicineRef(db), {paused: true, updatedAt: serverTimestamp()}));
    deny(`${label} cannot delete medicine`, uid, db => deleteDoc(medicineRef(db)));
    deny(`${label} cannot create dose`, uid, db => setDoc(doseRef(db, 'new-dose'), createTestDose()));
    deny(`${label} cannot delete pending dose`, uid, db => deleteDoc(doseRef(db, 'dose-pending')));
    deny(`${label} cannot change dose schedule`, uid, db => updateDoc(doseRef(db, 'dose-pending'), {scheduledAt: Timestamp.now(), updatedAt: serverTimestamp()}));
    deny(`${label} cannot change reminder settings`, uid, db => settings(db));
    deny(`${label} cannot read unrelated profile`, uid, db => getDoc(profileRef(db, 'senior-profile-b')));
    deny(`${label} cannot read unrelated medicine`, uid, db => getDoc(medicineRef(db, 'medicine-a', 'senior-profile-b')));
    deny(`${label} cannot read unrelated dose`, uid, db => getDoc(doc(db, 'seniors', 'senior-profile-b', 'doses', 'dose-pending')));
    deny(`${label} cannot list all senior profiles`, uid, db => getDocs(collection(db, 'seniors')));
}
deny('Family cannot mark dose taken', 'family-a', db => updateDoc(doseRef(db, 'dose-pending'), markTestDoseTaken('family-a')));
deny('Family cannot mark dose skipped', 'family-a', db => updateDoc(doseRef(db, 'dose-pending'), markTestDoseSkipped('family-a')));
allow('Senior can mark dose taken', 'senior-a', db => updateDoc(doseRef(db, 'dose-pending'), markTestDoseTaken('senior-a')));
allow('Senior can mark dose skipped', 'senior-a', db => updateDoc(doseRef(db, 'dose-pending'), markTestDoseSkipped('senior-a')));
deny('Senior cannot impersonate caregiver recorder', 'senior-a', db => updateDoc(doseRef(db, 'dose-pending'), markTestDoseTaken('caregiver-a')));
test('Senior cannot overwrite completed dose', async () => {
    const db = asUser('senior-a');
    await assertSucceeds(updateDoc(doseRef(db, 'dose-pending'), markTestDoseTaken('senior-a')));
    await assertFails(updateDoc(doseRef(db, 'dose-pending'), markTestDoseSkipped('senior-a')));
});
for (const uid of ['family-b', 'senior-b']) {
    deny(`${uid} cannot read unlinked profile`, uid, db => getDoc(profileRef(db)));
    deny(`${uid} cannot list unlinked medicines`, uid, db => getDocs(collection(db, 'seniors', 'senior-profile-a', 'medicines')));
    deny(`${uid} cannot list unlinked doses`, uid, db => getDocs(collection(db, 'seniors', 'senior-profile-a', 'doses')));
    deny(`${uid} cannot record unlinked dose`, uid, db => updateDoc(doseRef(db, 'dose-pending'), markTestDoseTaken(uid)));
    deny(`${uid} cannot forge membership`, uid, db => setDoc(doc(db, 'users', uid, 'memberships', 'senior-profile-a'), {role: 'caregiver', seniorName: 'Test', joinedAt: serverTimestamp()}));
    deny(`${uid} cannot forge member role`, uid, db => setDoc(doc(db, 'seniors', 'senior-profile-a', 'members', uid), {role: 'senior', displayName: uid, joinedAt: serverTimestamp()}));
}
deny('Family cannot change existing membership role', 'family-a', db => updateDoc(doc(db, 'users', 'family-a', 'memberships', 'senior-profile-a'), {role: 'caregiver'}));
deny('Family cannot change existing member role', 'family-a', db => updateDoc(doc(db, 'seniors', 'senior-profile-a', 'members', 'family-a'), {role: 'senior'}));
deny('Caregiver cannot directly grant membership before invitation feature', 'caregiver-a', db => linkMember(db, 'family-b', 'family'));
allow('Caregiver can list profile members', 'caregiver-a', db => getDocs(collection(db, 'seniors', 'senior-profile-a', 'members')));
deny('Family cannot read another user memberships', 'family-a', db => getDocs(collection(db, 'users', 'senior-a', 'memberships')));
test('Mismatched account and member roles cannot grant access', async () => {
    await testEnv.withSecurityRulesDisabled(async ctx => {
        await linkMember(ctx.firestore(), 'family-b', 'senior');
    });
    await assertFails(getDoc(profileRef(asUser('family-b'))));
    await assertFails(updateDoc(doseRef(asUser('family-b'), 'dose-pending'), markTestDoseTaken('family-b')));
});
// Archived profiles: owner can view and restore, but active-only writes are blocked.
allow('Caregiver can archive profile', 'caregiver-a', db => archive(db));
test('Caregiver can restore archived profile', async () => {
    const db = asUser('caregiver-a');
    await assertSucceeds(archive(db));
    await assertSucceeds(archive(db, false));
    assert.equal((await getDoc(profileRef(db))).data().archived, false);
});
function archivedTest(name, uid, operation, allowed = false) {
    test(name, async () => {
        await assertSucceeds(archive(asUser('caregiver-a')));
        await (allowed ? assertSucceeds : assertFails)(operation(asUser(uid)));
    });
}
archivedTest('Owner can read archived profile', 'caregiver-a', db => getDoc(profileRef(db)), true);
archivedTest('Owner can read archived medicine', 'caregiver-a', db => getDoc(medicineRef(db)), true);
archivedTest('Owner cannot edit archived profile', 'caregiver-a', editProfile);
archivedTest('Owner cannot edit archived medicine', 'caregiver-a', editMedicine);
archivedTest('Owner cannot add archived medicine', 'caregiver-a', db => setDoc(medicineRef(db, 'new-medicine'), createTestMedicine('caregiver-a')));
archivedTest('Owner cannot create archived dose', 'caregiver-a', db => setDoc(doseRef(db, 'new-dose'), createTestDose()));
archivedTest('Owner cannot record archived dose', 'caregiver-a', db => updateDoc(doseRef(db, 'dose-pending'), markTestDoseTaken('caregiver-a')));
archivedTest('Owner cannot delete archived pending dose', 'caregiver-a', db => deleteDoc(doseRef(db, 'dose-pending')));
archivedTest('Owner cannot edit archived reminder settings', 'caregiver-a', db => settings(db));
for (const uid of ['family-a', 'senior-a']) {
    archivedTest(`${uid} cannot read archived profile`, uid, db => getDoc(profileRef(db)));
    archivedTest(`${uid} cannot read archived medicine`, uid, db => getDoc(medicineRef(db)));
    archivedTest(`${uid} cannot read archived dose`, uid, db => getDoc(doseRef(db, 'dose-pending')));
}
archivedTest('Senior cannot record archived dose', 'senior-a', db => updateDoc(doseRef(db, 'dose-pending'), markTestDoseTaken('senior-a')));
// Legacy compatibility and reminder settings.
allow('Legacy caregiver can create profile', 'legacy-caregiver', db => createSeniorProfile(db, 'legacy-new', 'legacy-caregiver'));
allow('Legacy caregiver can read own profile', 'legacy-caregiver', db => getDoc(profileRef(db, 'legacy-profile')));
allow('Legacy caregiver can add medicine', 'legacy-caregiver', db => setDoc(medicineRef(db, 'new-medicine', 'legacy-profile'), createTestMedicine('legacy-caregiver')));
deny('Legacy caregiver cannot read unrelated profile', 'legacy-caregiver', db => getDoc(profileRef(db)));
allow('Owner can update reminder settings', 'caregiver-a', db => settings(db));
deny('Owner cannot set invalid grace period', 'caregiver-a', db => settings(db, 99));
deny('Unrelated caregiver cannot change reminder settings', 'caregiver-b', db => settings(db));
test('Anonymous cannot read senior profile', async () => {
    await assertFails(getDoc(profileRef(testEnv.unauthenticatedContext().firestore())));
});