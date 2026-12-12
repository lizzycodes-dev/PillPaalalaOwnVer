const {
    initializeApp,
    applicationDefault,
} = require('firebase-admin/app');

const {
    getFirestore,
} = require('firebase-admin/firestore');

const PROJECT_ID = 'pillpaalala';
const APPLY = process.argv.includes('--apply');

if (process.env.FIRESTORE_EMULATOR_HOST) {
    throw new Error('Unexpected emulator configuration.');
}

initializeApp({
    credential: applicationDefault(),
    projectId: PROJECT_ID,
});

const db = getFirestore();

async function main() {
    console.log('====================================');
    console.log('PillPaalala Quota Migration');
    console.log('Project:', PROJECT_ID);
    console.log('Mode:', APPLY ? 'APPLY' : 'DRY RUN');
    console.log('====================================');

    const users = await db.collection('users').get();
    const seniors = await db.collection('seniors').get();

    const caregivers = users.docs.filter(doc =>
        ['caregiver', 'standard'].includes(
            doc.data().accountType
        )
    );

    const caregiverIds = new Set(
        caregivers.map(doc => doc.id)
    );

    const pending = [];
    let existing = 0;
    let mismatches = 0;

    async function prepare(ref, data) {
        const snapshot = await ref.get();

        if (snapshot.exists) {
            existing++;

            if (snapshot.data().count !== data.count) {
                mismatches++;
                console.warn(
                    '[MISMATCH]',
                    ref.path,
                    'Stored:', snapshot.data().count,
                    'Actual:', data.count
                );
            } else {
                console.log('[EXISTS]', ref.path);
            }

            return;
        }

        pending.push({ ref, data });

        console.log(
            '[MISSING]',
            ref.path,
            JSON.stringify(data)
        );
    }

    for (const caregiver of caregivers) {
        const owned = seniors.docs.filter(
            senior =>
                senior.data().createdBy === caregiver.id
        );

        await prepare(
            db.collection('senior_quotas').doc(caregiver.id),
            {
                count: owned.length,
                lastSeniorId: owned.length
                    ? owned[owned.length - 1].id
                    : null,
            }
        );
    }

    for (const senior of seniors.docs) {
        if (!caregiverIds.has(senior.data().createdBy)) {
            mismatches++;
            console.warn('[INVALID OWNER]', senior.id);
            continue;
        }

        const members = await senior.ref
            .collection('members')
            .where('role', '==', 'family')
            .get();

        await prepare(
            db.collection('family_quotas').doc(senior.id),
            {
                count: members.size,
                lastMemberUid: members.empty
                    ? null
                    : members.docs[members.size - 1].id,
            }
        );
    }

    console.log('\n========== SUMMARY ==========');
    console.log('Total users:', users.size);
    console.log('Caregivers:', caregivers.length);
    console.log('Senior profiles:', seniors.size);
    console.log('Existing quotas:', existing);
    console.log('Missing quotas:', pending.length);
    console.log('Mismatches:', mismatches);

    if (mismatches > 0) {
        throw new Error(
            'Migration blocked: investigate mismatches first.'
        );
    }

    if (!APPLY) {
        console.log('\nDRY RUN COMPLETE.');
        console.log('No documents were written.');
        return;
    }

    let created = 0;

    for (let i = 0; i < pending.length; i += 400) {
        const batch = db.batch();
        const chunk = pending.slice(i, i + 400);

        for (const { ref, data } of chunk) {
            batch.create(ref, data);
        }

        await batch.commit();
        created += chunk.length;
    }

    console.log('\nMIGRATION COMPLETE.');
    console.log('Quota documents created:', created);
}

main()
    .catch(error => {
        console.error('Migration failed:', error.message);
        process.exitCode = 1;
    })
    .finally(async () => {
        await db.terminate();
    });
