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
        increment,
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
async function createSeniorProfile(
    db,
    seniorId,
    caregiverUid,
    seed = false
) {
    const batch = writeBatch(db);

    const seniorRef = doc(db, 'seniors', seniorId);

    const memberRef = doc(
        db, 'seniors', seniorId, 'members', caregiverUid
    );

    const membershipRef = doc(
        db, 'users', caregiverUid, 'memberships', seniorId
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

    if (!seed) {
        batch.update(
            doc(db, 'senior_quotas', caregiverUid),
            {
                count: increment(1),
                lastSeniorId: seniorId,
            }
        );

        batch.set(
            doc(db, 'family_quotas', seniorId),
            {
                count: 0,
                lastMemberUid: null,
            }
        );
    }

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
            await createSeniorProfile(db, 'senior-profile-a', 'caregiver-a', true);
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
        await createSeniorProfile(db, 'senior-profile-b', 'caregiver-b', true);
        await setDoc(medicineRef(db, 'medicine-a', 'senior-profile-b'), createTestMedicine('caregiver-b'));
        await setDoc(doc(db, 'seniors', 'senior-profile-b', 'doses', 'dose-pending'), createTestDose());
        await createSeniorProfile(db, 'legacy-profile', 'legacy-caregiver', true);
        await setDoc(medicineRef(db, 'medicine-a', 'legacy-profile'), createTestMedicine('legacy-caregiver'));
        await setDoc(doc(db, 'users', 'test-existing-account'), {accountType: 'caregiver', displayName: 'Existing', createdAt: Timestamp.now()});

        const hasProfileA =
            t.name !== 'Caregiver can create a senior profile with memberships';

        await setDoc(doc(db, 'senior_quotas', 'caregiver-a'), {
            count: hasProfileA ? 1 : 0,
            lastSeniorId: hasProfileA ? 'senior-profile-a' : null,
        });

        await setDoc(doc(db, 'senior_quotas', 'caregiver-b'), {
            count: 1,
            lastSeniorId: 'senior-profile-b',
        });

        await setDoc(doc(db, 'senior_quotas', 'legacy-caregiver'), {
            count: 1,
            lastSeniorId: 'legacy-profile',
        });

        if (hasProfileA) {
            await setDoc(doc(db, 'family_quotas', 'senior-profile-a'), {
                count: 1,
                lastMemberUid: 'family-a',
            });
        }

        for (const seniorId of [
            'senior-profile-b',
            'legacy-profile',
        ]) {
            await setDoc(doc(db, 'family_quotas', seniorId), {
                count: 0,
                lastMemberUid: null,
            });
        }

        for (const uid of ['caregiver-a', 'legacy-caregiver']) {
            await setDoc(doc(db, 'subscriptions', uid), {
                plan: 'premium',
                status: 'active',
                startedAt: Timestamp.now(),
                expiresAt: Timestamp.fromMillis(
                    Date.now() + 30 * 24 * 60 * 60 * 1000
                ),
            });
        }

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
    const uid = 'test-caregiver-registration';

    const db = testEnv
        .authenticatedContext(uid)
        .firestore();

    const batch = writeBatch(db);

    batch.set(doc(db, 'users', uid), {
        displayName: 'Test Caregiver',
        accountType: 'caregiver',
        createdAt: Timestamp.now(),
    });

    batch.set(doc(db, 'senior_quotas', uid), {
        count: 0,
        lastSeniorId: null,
    });

    await assertSucceeds(batch.commit());

    const quota = await assertSucceeds(
        getDoc(doc(db, 'senior_quotas', uid))
    );

    assert.equal(quota.exists(), true);
    assert.equal(quota.data().count, 0);
    assert.equal(quota.data().lastSeniorId, null);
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

// ========================================
// INVITATION SECURITY TESTS
// ========================================

const INVITE_CODE = 'A'.repeat(32);

function inviteRef(db, code = INVITE_CODE) {
    return doc(db, 'invitations', code);
}

function createTestInvitation(overrides = {}) {
    return {
        seniorId: 'senior-profile-a',
        seniorName: 'Test Senior Maria',
        role: 'family',
        createdBy: 'caregiver-a',
        createdAt: serverTimestamp(),
        expiresAt: Timestamp.fromMillis(
            Date.now() + 23 * 60 * 60 * 1000
        ),
        status: 'active',
        usedBy: null,
        usedAt: null,
        ...overrides,
    };
}

async function generateTestInvitation(overrides = {}) {
    await assertSucceeds(
        setDoc(
            inviteRef(asUser('caregiver-a')),
            createTestInvitation(overrides)
        )
    );
}

function redeemTestInvitation(
    db,
    uid,
    role = 'family',
    options = {}
) {
    const batch = writeBatch(db);

    const seniorId =
        options.seniorId ?? 'senior-profile-a';

    const code =
        options.code ?? INVITE_CODE;

    if (!options.omitMember) {
        batch.set(
            doc(db, 'seniors', seniorId, 'members', uid),
            {
                role,
                displayName: uid,
                joinedAt: serverTimestamp(),
                invitationCode: code,
            }
        );
    }

    if (!options.omitMembership) {
        batch.set(
            doc(db, 'users', uid, 'memberships', seniorId),
            {
                role,
                seniorName: 'Test Senior Maria',
                joinedAt: serverTimestamp(),
                invitationCode: code,
            }
        );
    }

    if (!options.omitInvitationUpdate) {
        batch.update(inviteRef(db, code), {
            status: 'used',
            usedBy: uid,
            usedAt: serverTimestamp(),
        });
    }

    if (role === 'family' && !options.omitQuota) {
        batch.update(
            doc(db, 'family_quotas', seniorId),
            {
                count: increment(1),
                lastMemberUid: uid,
            }
        );
    }

    return batch.commit();
}

// 150
test('Caregiver can generate Family invitation', async () => {
    await generateTestInvitation();
});

// 151
test('Caregiver can generate Senior invitation', async () => {
    await generateTestInvitation({ role: 'senior' });
});

// 152
test('Family cannot generate invitation', async () => {
    await assertFails(
        setDoc(
            inviteRef(asUser('family-a')),
            createTestInvitation({
                createdBy: 'family-a',
            })
        )
    );
});

// 153
test('Senior cannot generate invitation', async () => {
    await assertFails(
        setDoc(
            inviteRef(asUser('senior-a')),
            createTestInvitation({
                createdBy: 'senior-a',
            })
        )
    );
});

// 154
test('Unrelated caregiver cannot generate invitation', async () => {
    await assertFails(
        setDoc(
            inviteRef(asUser('caregiver-b')),
            createTestInvitation({
                createdBy: 'caregiver-b',
            })
        )
    );
});

// 155
test('Caregiver role invitation is rejected', async () => {
    await assertFails(
        setDoc(
            inviteRef(asUser('caregiver-a')),
            createTestInvitation({
                role: 'caregiver',
            })
        )
    );
});

// 156
test('Expired invitation creation is rejected', async () => {
    await assertFails(
        setDoc(
            inviteRef(asUser('caregiver-a')),
            createTestInvitation({
                expiresAt: Timestamp.fromMillis(
                    Date.now() - 60000
                ),
            })
        )
    );
});

// 157
test('Invitation exceeding 24 hours is rejected', async () => {
    await assertFails(
        setDoc(
            inviteRef(asUser('caregiver-a')),
            createTestInvitation({
                expiresAt: Timestamp.fromMillis(
                    Date.now() + 48 * 60 * 60 * 1000
                ),
            })
        )
    );
});

// 158
test('Invalid invitation code format is rejected', async () => {
    await assertFails(
        setDoc(
            inviteRef(asUser('caregiver-a'), '123456'),
            createTestInvitation()
        )
    );
});

// 159
test('Caregiver cannot invite to archived profile', async () => {
    await assertSucceeds(
        archive(asUser('caregiver-a'))
    );

    await assertFails(
        setDoc(
            inviteRef(asUser('caregiver-a')),
            createTestInvitation()
        )
    );
});

// 160
test('Caregiver can read own invitation', async () => {
    await generateTestInvitation();

    await assertSucceeds(
        getDoc(inviteRef(asUser('caregiver-a')))
    );
});

// 161
test('Family can retrieve valid Family invitation', async () => {
    await generateTestInvitation();

    await assertSucceeds(
        getDoc(inviteRef(asUser('family-b')))
    );
});

// 162
test('Senior can retrieve valid Senior invitation', async () => {
    await generateTestInvitation({ role: 'senior' });

    await assertSucceeds(
        getDoc(inviteRef(asUser('senior-b')))
    );
});

// 163
test('Family cannot retrieve Senior invitation', async () => {
    await generateTestInvitation({ role: 'senior' });

    await assertFails(
        getDoc(inviteRef(asUser('family-b')))
    );
});

// 164
test('Senior cannot retrieve Family invitation', async () => {
    await generateTestInvitation();

    await assertFails(
        getDoc(inviteRef(asUser('senior-b')))
    );
});

// 165
test('Users cannot list invitation codes', async () => {
    await generateTestInvitation();

    for (const uid of [
        'caregiver-a',
        'caregiver-b',
        'family-b',
        'senior-b',
    ]) {
        await assertFails(
            getDocs(collection(asUser(uid), 'invitations'))
        );
    }
});

// 166
test('Anonymous user cannot retrieve invitation', async () => {
    await generateTestInvitation();

    const db = testEnv
        .unauthenticatedContext()
        .firestore();

    await assertFails(
        getDoc(inviteRef(db))
    );
});

// 167
test('Family can redeem valid invitation', async () => {
    await generateTestInvitation();

    await assertSucceeds(
        redeemTestInvitation(
            asUser('family-b'),
            'family-b'
        )
    );
});

// 168
test('Senior can redeem valid invitation', async () => {
    await generateTestInvitation({ role: 'senior' });

    await assertSucceeds(
        redeemTestInvitation(
            asUser('senior-b'),
            'senior-b',
            'senior'
        )
    );
});

// 169
test('Family cannot redeem Senior invitation', async () => {
    await generateTestInvitation({ role: 'senior' });

    await assertFails(
        redeemTestInvitation(
            asUser('family-b'),
            'family-b',
            'senior'
        )
    );
});

// 170
test('Senior cannot redeem Family invitation', async () => {
    await generateTestInvitation();

    await assertFails(
        redeemTestInvitation(
            asUser('senior-b'),
            'senior-b',
            'family'
        )
    );
});

// 171
test('Family cannot redeem invitation for another UID', async () => {
    await generateTestInvitation();

    await assertFails(
        redeemTestInvitation(
            asUser('family-b'),
            'family-a'
        )
    );
});

// 172
test('Existing member cannot redeem duplicate membership', async () => {
    await generateTestInvitation();

    await assertFails(
        redeemTestInvitation(
            asUser('family-a'),
            'family-a'
        )
    );
});

// 173
test('Invitation cannot be redeemed twice', async () => {
    await generateTestInvitation();

    await assertSucceeds(
        redeemTestInvitation(
            asUser('family-b'),
            'family-b'
        )
    );

    await testEnv.withSecurityRulesDisabled(async ctx => {
        await setDoc(
            doc(ctx.firestore(), 'users', 'family-c'),
            {
                displayName: 'Family C',
                accountType: 'family',
                createdAt: Timestamp.now(),
            }
        );
    });

    await assertFails(
        redeemTestInvitation(
            asUser('family-c'),
            'family-c'
        )
    );
});

// 174
test('Expired invitation cannot be redeemed', async () => {
    await testEnv.withSecurityRulesDisabled(async ctx => {
        await setDoc(
            inviteRef(ctx.firestore()),
            createTestInvitation({
                expiresAt: Timestamp.fromMillis(
                    Date.now() - 60000
                ),
            })
        );
    });

    await assertFails(
        redeemTestInvitation(
            asUser('family-b'),
            'family-b'
        )
    );
});

// 175
test('Caregiver can revoke own invitation', async () => {
    await generateTestInvitation();

    await assertSucceeds(
        updateDoc(inviteRef(asUser('caregiver-a')), {
            status: 'revoked',
        })
    );
});

// 176
test('Unrelated caregiver cannot revoke invitation', async () => {
    await generateTestInvitation();

    await assertFails(
        updateDoc(inviteRef(asUser('caregiver-b')), {
            status: 'revoked',
        })
    );
});

// 177
test('Revoked invitation cannot be redeemed', async () => {
    await generateTestInvitation();

    await assertSucceeds(
        updateDoc(inviteRef(asUser('caregiver-a')), {
            status: 'revoked',
        })
    );

    await assertFails(
        redeemTestInvitation(
            asUser('family-b'),
            'family-b'
        )
    );
});

// 178
test('Invitation cannot link an archived profile', async () => {
    await generateTestInvitation();

    await assertSucceeds(
        archive(asUser('caregiver-a'))
    );

    await assertFails(
        redeemTestInvitation(
            asUser('family-b'),
            'family-b'
        )
    );
});

// 179
test('Redemption without senior member is rejected', async () => {
    await generateTestInvitation();

    await assertFails(
        redeemTestInvitation(
            asUser('family-b'),
            'family-b',
            'family',
            { omitMember: true }
        )
    );
});

// 180
test('Redemption without user membership is rejected', async () => {
    await generateTestInvitation();

    await assertFails(
        redeemTestInvitation(
            asUser('family-b'),
            'family-b',
            'family',
            { omitMembership: true }
        )
    );
});

// 181
test('Membership without invitation consumption is rejected', async () => {
    await generateTestInvitation();

    await assertFails(
        redeemTestInvitation(
            asUser('family-b'),
            'family-b',
            'family',
            { omitInvitationUpdate: true }
        )
    );
});

// 182
test('Invitation cannot be used for a different profile', async () => {
    await generateTestInvitation();

    await assertFails(
        redeemTestInvitation(
            asUser('family-b'),
            'family-b',
            'family',
            { seniorId: 'senior-profile-b' }
        )
    );
});

// 183
test('Caregiver cannot change invitation role', async () => {
    await generateTestInvitation();

    await assertFails(
        updateDoc(inviteRef(asUser('caregiver-a')), {
            role: 'senior',
        })
    );
});

// 184
test('Caregiver cannot extend invitation expiration', async () => {
    await generateTestInvitation();

    await assertFails(
        updateDoc(inviteRef(asUser('caregiver-a')), {
            expiresAt: Timestamp.fromMillis(
                Date.now() + 48 * 60 * 60 * 1000
            ),
        })
    );
});

// 185
test('Caregiver cannot delete invitation', async () => {
    await generateTestInvitation();

    await assertFails(
        deleteDoc(inviteRef(asUser('caregiver-a')))
    );
});

// 186
test('Family gains read-only access after redemption', async () => {
    await generateTestInvitation();

    const db = asUser('family-b');

    await assertFails(getDoc(profileRef(db)));

    await assertSucceeds(
        redeemTestInvitation(db, 'family-b')
    );

    await assertSucceeds(getDoc(profileRef(db)));
    await assertSucceeds(getDoc(medicineRef(db)));
    await assertSucceeds(getDoc(doseRef(db, 'dose-pending')));

    await assertFails(editProfile(db));
    await assertFails(editMedicine(db));

    await assertFails(
        updateDoc(
            doseRef(db, 'dose-pending'),
            markTestDoseTaken('family-b')
        )
    );
});

// 187
test('Senior gains medication recording access after redemption', async () => {
    await generateTestInvitation({ role: 'senior' });

    const db = asUser('senior-b');

    await assertFails(getDoc(profileRef(db)));

    await assertSucceeds(
        redeemTestInvitation(db, 'senior-b', 'senior')
    );

    await assertSucceeds(getDoc(profileRef(db)));
    await assertSucceeds(getDoc(medicineRef(db)));

    await assertSucceeds(
        updateDoc(
            doseRef(db, 'dose-pending'),
            markTestDoseTaken('senior-b')
        )
    );

    await assertFails(editMedicine(db));
    await assertFails(editProfile(db));
});

// 188
test('Successful redemption creates both memberships and consumes code', async () => {
    await generateTestInvitation();

    await assertSucceeds(
        redeemTestInvitation(
            asUser('family-b'),
            'family-b'
        )
    );

    await testEnv.withSecurityRulesDisabled(async ctx => {
        const db = ctx.firestore();

        const member = await getDoc(
            doc(db, 'seniors', 'senior-profile-a',
                'members', 'family-b')
        );

        const membership = await getDoc(
            doc(db, 'users', 'family-b',
                'memberships', 'senior-profile-a')
        );

        const invitation = await getDoc(inviteRef(db));

        assert.equal(member.exists(), true);
        assert.equal(membership.exists(), true);
        assert.equal(member.data().role, 'family');
        assert.equal(membership.data().role, 'family');
        assert.equal(invitation.data().status, 'used');
        assert.equal(invitation.data().usedBy, 'family-b');
    });
});

// 189
test('Failed redemption leaves no partial membership documents', async () => {
    await generateTestInvitation();

    await assertFails(
        redeemTestInvitation(
            asUser('family-b'),
            'family-b',
            'family',
            { omitMembership: true }
        )
    );

    await testEnv.withSecurityRulesDisabled(async ctx => {
        const db = ctx.firestore();

        const member = await getDoc(
            doc(db, 'seniors', 'senior-profile-a',
                'members', 'family-b')
        );

        const membership = await getDoc(
            doc(db, 'users', 'family-b',
                'memberships', 'senior-profile-a')
        );

        const invitation = await getDoc(inviteRef(db));

        assert.equal(member.exists(), false);
        assert.equal(membership.exists(), false);
        assert.equal(invitation.data().status, 'active');
        assert.equal(invitation.data().usedBy, null);
    });
});

    // ========================================
    // PERSONAL PROFILE AND ACCESSIBILITY
    // ========================================

    for (const uid of [
        'caregiver-a',
        'family-a',
        'senior-a',
        'legacy-caregiver',
    ]) {
        test(`${uid} can update own display name`, async () => {
            const db = testEnv
                .authenticatedContext(uid)
                .firestore();

            await assertSucceeds(
                updateDoc(doc(db, 'users', uid), {
                    displayName: 'Updated Name',
                })
            );
        });

        test(`${uid} can update own text size`, async () => {
            const db = testEnv
                .authenticatedContext(uid)
                .firestore();

            await assertSucceeds(
                updateDoc(doc(db, 'users', uid), {
                    textScale: 1.5,
                })
            );
        });

        test(`${uid} can update own language`, async () => {
            const db = testEnv
                .authenticatedContext(uid)
                .firestore();

            await assertSucceeds(
                updateDoc(doc(db, 'users', uid), {
                    language: 'ceb',
                })
            );
        });
    }

    const invalidProfileUpdates = [
        ['Empty display name', {
            displayName: '',
        }],
        ['Excessively long display name', {
            displayName: 'A'.repeat(101),
        }],
        ['Numeric display name', {
            displayName: 123,
        }],
        ['Invalid language', {
            language: 'invalid',
        }],
        ['Invalid text scale', {
            textScale: 10,
        }],
        ['Negative text scale', {
            textScale: -1,
        }],
        ['String text scale', {
            textScale: '1.5',
        }],
        ['Account role modification', {
            accountType: 'caregiver',
        }],
        ['Email modification', {
            email: 'changed@example.com',
        }],
        ['UID modification', {
            uid: 'caregiver-a',
        }],
        ['Creation date modification', {
            createdAt: Timestamp.now(),
        }],
        ['Unauthorized field', {
            isAdmin: true,
        }],
        ['Profile update with role escalation', {
            displayName: 'Updated Name',
            accountType: 'caregiver',
        }],
    ];

    for (const [label, changes] of invalidProfileUpdates) {
        test(`${label} is rejected`, async () => {
            const db = testEnv
                .authenticatedContext('family-a')
                .firestore();

            await assertFails(
                updateDoc(
                    doc(db, 'users', 'family-a'),
                    changes
                )
            );
        });
    }

    test('User cannot edit another user profile', async () => {
        const db = testEnv
            .authenticatedContext('family-a')
            .firestore();

        await assertFails(
            updateDoc(doc(db, 'users', 'senior-a'), {
                displayName: 'Unauthorized Name',
            })
        );
    });

    test('User cannot edit another user settings', async () => {
        const db = testEnv
            .authenticatedContext('caregiver-a')
            .firestore();

        await assertFails(
            updateDoc(doc(db, 'users', 'senior-a'), {
                language: 'fil',
                textScale: 1.5,
            })
        );
    });

    test('Unauthenticated profile update is rejected', async () => {
        const db = testEnv
            .unauthenticatedContext()
            .firestore();

        await assertFails(
            updateDoc(doc(db, 'users', 'senior-a'), {
                displayName: 'Unauthorized Name',
            })
        );
    });

    test('Multiple valid preferences can be updated together', async () => {
        const db = testEnv
            .authenticatedContext('senior-a')
            .firestore();

        await assertSucceeds(
            updateDoc(doc(db, 'users', 'senior-a'), {
                displayName: 'Updated Senior',
                language: 'fil',
                textScale: 1.3,
            })
        );
    });


// ========================================
// SUBSCRIPTION SECURITY TESTS
// ========================================

async function subSetPlan(uid, plan = 'premium',
    status = 'active', expired = false) {
    await testEnv.withSecurityRulesDisabled(async context => {
        const db = context.firestore();

        await setDoc(doc(db, 'subscriptions', uid), {
            plan,
            status,
            startedAt: Timestamp.now(),
            expiresAt: Timestamp.fromMillis(
                Date.now() + (expired ? -86400000 : 86400000)
            ),
        });
    });
}

async function subRegisterCaregiver(uid) {
    const db = asUser(uid);
    const batch = writeBatch(db);

    batch.set(doc(db, 'users', uid), {
        displayName: 'Subscription Test Caregiver',
        accountType: 'caregiver',
        createdAt: serverTimestamp(),
    });

    batch.set(doc(db, 'senior_quotas', uid), {
        count: 0,
        lastSeniorId: null,
    });

    await assertSucceeds(batch.commit());

    return db;
}

async function subCheckQuota(uid, expected) {
    const snapshot = await assertSucceeds(
        getDoc(doc(asUser(uid), 'senior_quotas', uid))
    );

    assert.equal(snapshot.data().count, expected);
}

async function subJoinFamily(uid, index) {
    const code = index.toString(16)
        .toUpperCase()
        .padStart(32, '0');

    await testEnv.withSecurityRulesDisabled(async context => {
        await setDoc(doc(context.firestore(), 'users', uid), {
            displayName: uid,
            accountType: 'family',
            createdAt: Timestamp.now(),
        });
    });

    await assertSucceeds(
        setDoc(
            doc(asUser('caregiver-a'), 'invitations', code),
            createTestInvitation()
        )
    );

    return redeemTestInvitation(
        asUser(uid),
        uid,
        'family',
        { code }
    );
}

// 219
test('Subscription: caregiver can read own plan', async () => {
    await assertSucceeds(
        getDoc(doc(asUser('caregiver-a'),
            'subscriptions', 'caregiver-a'))
    );
});

// 220
test('Subscription: caregiver cannot read another plan', async () => {
    await assertFails(
        getDoc(doc(asUser('caregiver-b'),
            'subscriptions', 'caregiver-a'))
    );
});

// 221
test('Subscription: family cannot read caregiver plan', async () => {
    await assertFails(
        getDoc(doc(asUser('family-a'),
            'subscriptions', 'caregiver-a'))
    );
});

// 222
test('Subscription: caregiver cannot activate own premium', async () => {
    await assertFails(
        setDoc(doc(asUser('caregiver-b'),
            'subscriptions', 'caregiver-b'), {
            plan: 'premium',
            status: 'active',
            expiresAt: Timestamp.fromMillis(
                Date.now() + 86400000
            ),
        })
    );
});

// 223
test('Subscription: caregiver cannot extend premium expiry', async () => {
    await assertFails(
        updateDoc(doc(asUser('caregiver-a'),
            'subscriptions', 'caregiver-a'), {
            expiresAt: Timestamp.fromMillis(
                Date.now() + 365 * 86400000
            ),
        })
    );
});

// 224
test('Subscription: caregiver cannot delete own plan', async () => {
    await assertFails(
        deleteDoc(doc(asUser('caregiver-a'),
            'subscriptions', 'caregiver-a'))
    );
});

// 225
test('Subscription: caregiver cannot list subscriptions', async () => {
    await assertFails(
        getDocs(collection(asUser('caregiver-a'),
            'subscriptions'))
    );
});

// 226
test('Subscription: free caregiver can create first senior', async () => {
    const uid = 'sub-free-new';
    const db = await subRegisterCaregiver(uid);

    await assertSucceeds(
        createSeniorProfile(db, 'sub-free-first', uid)
    );

    await subCheckQuota(uid, 1);
});

// 227
test('Subscription: free caregiver cannot create second senior', async () => {
    await assertFails(
        createSeniorProfile(
            asUser('caregiver-b'),
            'sub-free-second',
            'caregiver-b'
        )
    );

    await subCheckQuota('caregiver-b', 1);
});

// 228
test('Subscription: premium caregiver maximum is ten seniors', async () => {
    const uid = 'caregiver-a';
    const db = asUser(uid);

    for (let i = 2; i <= 10; i++) {
        await assertSucceeds(
            createSeniorProfile(db, `sub-premium-${i}`, uid)
        );
    }

    await subCheckQuota(uid, 10);

    await assertFails(
        createSeniorProfile(db, 'sub-premium-11', uid)
    );

    await subCheckQuota(uid, 10);
});

// 229
test('Subscription: expired premium applies free senior limit', async () => {
    await subSetPlan('caregiver-a', 'premium', 'active', true);

    await assertFails(
        createSeniorProfile(
            asUser('caregiver-a'),
            'sub-expired-extra',
            'caregiver-a'
        )
    );
});

// 230
test('Subscription: inactive premium applies free senior limit', async () => {
    await subSetPlan('caregiver-a', 'premium', 'inactive');

    await assertFails(
        createSeniorProfile(
            asUser('caregiver-a'),
            'sub-inactive-extra',
            'caregiver-a'
        )
    );
});

// 231
test('Subscription: archived senior still consumes quota', async () => {
    const db = asUser('caregiver-b');

    await assertSucceeds(
        updateDoc(doc(db, 'seniors', 'senior-profile-b'), {
            archived: true,
            archivedAt: serverTimestamp(),
            updatedAt: serverTimestamp(),
        })
    );

    await assertFails(
        createSeniorProfile(
            db, 'sub-archive-bypass', 'caregiver-b'
        )
    );

    await subCheckQuota('caregiver-b', 1);
});

// 232
test('Subscription: caregiver cannot reset senior quota', async () => {
    await assertFails(
        updateDoc(doc(asUser('caregiver-a'),
            'senior_quotas', 'caregiver-a'), {
            count: 0,
            lastSeniorId: null,
        })
    );
});

// 233
test('Subscription: caregiver cannot delete senior quota', async () => {
    await assertFails(
        deleteDoc(doc(asUser('caregiver-a'),
            'senior_quotas', 'caregiver-a'))
    );
});

// 234
test('Subscription: quota increment without senior is denied', async () => {
    await assertFails(
        updateDoc(doc(asUser('caregiver-a'),
            'senior_quotas', 'caregiver-a'), {
            count: increment(1),
            lastSeniorId: 'nonexistent-senior',
        })
    );
});

// 235
test('Subscription: senior creation without quota is denied', async () => {
    await assertFails(
        createSeniorProfile(
            asUser('caregiver-a'),
            'sub-missing-quota',
            'caregiver-a',
            true
        )
    );
});

// 236
test('Subscription: caregiver registration without quota is denied', async () => {
    const uid = 'sub-registration-bypass';

    await assertFails(
        setDoc(doc(asUser(uid), 'users', uid), {
            displayName: 'Quota Bypass',
            accountType: 'caregiver',
            createdAt: serverTimestamp(),
        })
    );
});

// 237
test('Subscription: simultaneous requests cannot exceed free limit', async () => {
    const uid = 'sub-concurrent';
    const db = await subRegisterCaregiver(uid);

    const results = await Promise.allSettled([
        createSeniorProfile(db, 'sub-concurrent-a', uid),
        createSeniorProfile(db, 'sub-concurrent-b', uid),
    ]);

    assert.equal(
        results.filter(r => r.status === 'fulfilled').length,
        1
    );

    assert.equal(
        results.filter(r => r.status === 'rejected').length,
        1
    );

    assert.equal(
        results.find(r => r.status === 'rejected').reason.code,
        'permission-denied'
    );

    await subCheckQuota(uid, 1);
});

// 238
test('Subscription: rejected senior batch leaves no partial records', async () => {
    const uid = 'caregiver-b';
    const seniorId = 'sub-rejected-batch';

    await assertFails(
        createSeniorProfile(asUser(uid), seniorId, uid)
    );

    await testEnv.withSecurityRulesDisabled(async context => {
        const db = context.firestore();

        const refs = [
            doc(db, 'seniors', seniorId),
            doc(db, 'seniors', seniorId, 'members', uid),
            doc(db, 'users', uid, 'memberships', seniorId),
            doc(db, 'family_quotas', seniorId),
        ];

        for (const ref of refs) {
            assert.equal((await getDoc(ref)).exists(), false);
        }
    });

    await subCheckQuota(uid, 1);
});

// 239
test('Subscription: free caregiver can link first family member', async () => {
    await assertSucceeds(
        setDoc(
            doc(asUser('caregiver-b'), 'invitations', INVITE_CODE),
            createTestInvitation({
                seniorId: 'senior-profile-b',
                createdBy: 'caregiver-b',
            })
        )
    );

    await assertSucceeds(
        redeemTestInvitation(
            asUser('family-b'),
            'family-b',
            'family',
            { seniorId: 'senior-profile-b' }
        )
    );

    const quota = await assertSucceeds(
        getDoc(doc(asUser('caregiver-b'),
            'family_quotas', 'senior-profile-b'))
    );

    assert.equal(quota.data().count, 1);
});

// 240
test('Subscription: free caregiver cannot link second family member', async () => {
    await subSetPlan('caregiver-a', 'free');

    await generateTestInvitation();

    await assertFails(
        redeemTestInvitation(asUser('family-b'), 'family-b')
    );
});

// 241
test('Subscription: premium family maximum is five members', async () => {
    for (let i = 2; i <= 5; i++) {
        await assertSucceeds(
            subJoinFamily(`sub-family-${i}`, i)
        );
    }

    await assertFails(
        subJoinFamily('sub-family-6', 6)
    );

    const quota = await assertSucceeds(
        getDoc(doc(asUser('caregiver-a'),
            'family_quotas', 'senior-profile-a'))
    );

    assert.equal(quota.data().count, 5);
});

// 242
test('Subscription: family redemption without quota is denied', async () => {
    await generateTestInvitation();

    await assertFails(
        redeemTestInvitation(
            asUser('family-b'),
            'family-b',
            'family',
            { omitQuota: true }
        )
    );
});

// 243
test('Subscription: expired premium preserves medication access', async () => {
    await subSetPlan('caregiver-a', 'premium', 'active', true);

    for (const uid of ['caregiver-a', 'family-a', 'senior-a']) {
        await assertSucceeds(
            getDoc(doc(asUser(uid),
                'seniors', 'senior-profile-a',
                'medicines', 'medicine-a'))
        );

        await assertSucceeds(
            getDoc(doseRef(asUser(uid), 'dose-pending'))
        );
    }

    await assertSucceeds(
        updateDoc(
            doseRef(asUser('senior-a'), 'dose-pending'),
            markTestDoseTaken('senior-a')
        )
    );
});


// ========================================
// PHASE 16.2 ADVANCED SECURITY TESTS
// ========================================

async function phase16PrepareFamily(
    uid,
    index,
    seniorId,
    caregiverUid
) {
    const code = index.toString(16)
        .toUpperCase()
        .padStart(32, '0');

    await testEnv.withSecurityRulesDisabled(async context => {
        await setDoc(doc(context.firestore(), 'users', uid), {
            displayName: uid,
            accountType: 'family',
            createdAt: Timestamp.now(),
        });
    });

    await assertSucceeds(
        setDoc(
            doc(asUser(caregiverUid), 'invitations', code),
            createTestInvitation({
                seniorId,
                createdBy: caregiverUid,
            })
        )
    );

    return { uid, code, seniorId };
}

async function phase16Redeem(candidate) {
    return redeemTestInvitation(
        asUser(candidate.uid),
        candidate.uid,
        'family',
        {
            code: candidate.code,
            seniorId: candidate.seniorId,
        }
    );
}

async function phase16VerifyRedemption(candidate, success) {
    await testEnv.withSecurityRulesDisabled(async context => {
        const db = context.firestore();
        const { uid, code, seniorId } = candidate;

        const member = await getDoc(
            doc(db, 'seniors', seniorId, 'members', uid)
        );

        const membership = await getDoc(
            doc(db, 'users', uid, 'memberships', seniorId)
        );

        const invitation = await getDoc(
            doc(db, 'invitations', code)
        );

        assert.equal(member.exists(), success);
        assert.equal(membership.exists(), success);

        assert.equal(
            invitation.data().status,
            success ? 'used' : 'active'
        );

        assert.equal(
            invitation.data().usedBy,
            success ? uid : null
        );

        if (!success) {
            assert.equal(invitation.data().usedAt, null);
        }
    });
}

async function phase16CheckFamilyQuota(
    caregiverUid,
    seniorId,
    expected
) {
    const snapshot = await assertSucceeds(
        getDoc(doc(
            asUser(caregiverUid),
            'family_quotas',
            seniorId
        ))
    );

    assert.equal(snapshot.data().count, expected);
}

async function phase16Race(candidates) {
    const results = await Promise.allSettled(
        candidates.map(candidate => phase16Redeem(candidate))
    );

    assert.equal(
        results.filter(r => r.status === 'fulfilled').length,
        1
    );

    assert.equal(
        results.filter(r => r.status === 'rejected').length,
        candidates.length - 1
    );

    for (let i = 0; i < results.length; i++) {
        const success = results[i].status === 'fulfilled';

        if (!success) {
            assert.equal(
                results[i].reason.code,
                'permission-denied'
            );
        }

        await phase16VerifyRedemption(candidates[i], success);
    }
}

// 244
test('Advanced: concurrent free family redemptions respect quota', async () => {
    const candidates = [];

    for (let i = 0; i < 2; i++) {
        candidates.push(await phase16PrepareFamily(
            `race-free-${i}`,
            100 + i,
            'senior-profile-b',
            'caregiver-b'
        ));
    }

    await phase16Race(candidates);

    await phase16CheckFamilyQuota(
        'caregiver-b', 'senior-profile-b', 1
    );
});

// 245
test('Advanced: concurrent premium family redemptions respect quota', async () => {
    for (let i = 2; i <= 4; i++) {
        await assertSucceeds(
            subJoinFamily(`race-existing-${i}`, 200 + i)
        );
    }

    await phase16CheckFamilyQuota(
        'caregiver-a', 'senior-profile-a', 4
    );

    const candidates = [];

    for (let i = 0; i < 2; i++) {
        candidates.push(await phase16PrepareFamily(
            `race-premium-${i}`,
            300 + i,
            'senior-profile-a',
            'caregiver-a'
        ));
    }

    await phase16Race(candidates);

    await phase16CheckFamilyQuota(
        'caregiver-a', 'senior-profile-a', 5
    );
});

// 246
test('Advanced: caregiver cannot reset family quota', async () => {
    await assertFails(
        updateDoc(doc(
            asUser('caregiver-a'),
            'family_quotas',
            'senior-profile-a'
        ), {
            count: 0,
            lastMemberUid: null,
        })
    );
});

// 247
test('Advanced: caregiver cannot delete family quota', async () => {
    await assertFails(
        deleteDoc(doc(
            asUser('caregiver-a'),
            'family_quotas',
            'senior-profile-a'
        ))
    );
});

// 248
test('Advanced: family cannot increment quota without membership', async () => {
    await assertFails(
        updateDoc(doc(
            asUser('family-b'),
            'family_quotas',
            'senior-profile-a'
        ), {
            count: increment(1),
            lastMemberUid: 'family-b',
        })
    );
});

// 249
test('Advanced: existing family member cannot increment quota again', async () => {
    await assertFails(
        updateDoc(doc(
            asUser('family-a'),
            'family_quotas',
            'senior-profile-a'
        ), {
            count: increment(1),
            lastMemberUid: 'family-a',
        })
    );
});

// 250
test('Advanced: family cannot modify another member quota identity', async () => {
    await assertFails(
        updateDoc(doc(
            asUser('family-b'),
            'family_quotas',
            'senior-profile-a'
        ), {
            count: increment(1),
            lastMemberUid: 'family-a',
        })
    );
});

// 251
test('Advanced: senior cannot modify family quota', async () => {
    await assertFails(
        updateDoc(doc(
            asUser('senior-a'),
            'family_quotas',
            'senior-profile-a'
        ), {
            count: increment(1),
            lastMemberUid: 'senior-a',
        })
    );
});

// 252
test('Advanced: unrelated caregiver cannot read family quota', async () => {
    await assertFails(
        getDoc(doc(
            asUser('caregiver-b'),
            'family_quotas',
            'senior-profile-a'
        ))
    );
});

// 253
test('Advanced: family cannot directly read family quota', async () => {
    await assertFails(
        getDoc(doc(
            asUser('family-a'),
            'family_quotas',
            'senior-profile-a'
        ))
    );
});

// 254
test('Advanced: caregiver cannot create orphan family quota', async () => {
    await assertFails(
        setDoc(doc(
            asUser('caregiver-a'),
            'family_quotas',
            'nonexistent-profile'
        ), {
            count: 0,
            lastMemberUid: null,
        })
    );
});

// 255
test('Advanced: existing caregiver cannot recreate missing senior quota', async () => {
    await testEnv.withSecurityRulesDisabled(async context => {
        await deleteDoc(doc(
            context.firestore(),
            'senior_quotas',
            'caregiver-a'
        ));
    });

    await assertFails(
        setDoc(doc(
            asUser('caregiver-a'),
            'senior_quotas',
            'caregiver-a'
        ), {
            count: 0,
            lastSeniorId: null,
        })
    );
});

async function phase16InvalidRegistration(uid, quota) {
    const db = asUser(uid);
    const batch = writeBatch(db);

    batch.set(doc(db, 'users', uid), {
        displayName: 'Invalid Quota Test',
        accountType: 'caregiver',
        createdAt: serverTimestamp(),
    });

    batch.set(doc(db, 'senior_quotas', uid), quota);

    await assertFails(batch.commit());

    await testEnv.withSecurityRulesDisabled(async context => {
        const adminDb = context.firestore();

        assert.equal(
            (await getDoc(doc(adminDb, 'users', uid))).exists(),
            false
        );

        assert.equal(
            (await getDoc(doc(adminDb, 'senior_quotas', uid))).exists(),
            false
        );
    });
}

// 256
test('Advanced: registration rejects nonzero initial quota', async () => {
    await phase16InvalidRegistration('invalid-quota-nonzero', {
        count: 5,
        lastSeniorId: null,
    });
});

// 257
test('Advanced: registration rejects negative initial quota', async () => {
    await phase16InvalidRegistration('invalid-quota-negative', {
        count: -1,
        lastSeniorId: null,
    });
});

// 258
test('Advanced: registration rejects unexpected quota fields', async () => {
    await phase16InvalidRegistration('invalid-quota-extra', {
        count: 0,
        lastSeniorId: null,
        unlimited: true,
    });
});

// 259
test('Advanced: registration rejects invalid initial senior identity', async () => {
    await phase16InvalidRegistration('invalid-quota-identity', {
        count: 0,
        lastSeniorId: 'fake-senior',
    });
});

// 260
test('Advanced: expired premium rejects family redemption atomically', async () => {
    await subSetPlan('caregiver-a', 'premium', 'active', true);

    const candidate = await phase16PrepareFamily(
        'expired-premium-family',
        500,
        'senior-profile-a',
        'caregiver-a'
    );

    await assertFails(phase16Redeem(candidate));

    await phase16VerifyRedemption(candidate, false);

    await phase16CheckFamilyQuota(
        'caregiver-a', 'senior-profile-a', 1
    );
});
