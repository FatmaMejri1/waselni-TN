
const { initializeApp, applicationDefault, deleteApp } = require('firebase-admin/app');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');

// ------------------------------------
// FIREBASE INITIALIZATION
// ------------------------------------

const app = initializeApp({
    credential: applicationDefault(),
    projectId: 'waselni-8bc57',
});

const db = getFirestore(app);

// ------------------------------------
// TUNISIAN SAMPLE STATIONS
// Names and locations are illustrative.
// ------------------------------------

const stations = [
    {
        id: 'tn-station-tunis-marine',
        name: 'Tunis Marine',
        latitude: 36.8008,
        longitude: 10.1900,
    },
    {
        id: 'tn-station-place-barcelone',
        name: 'Place Barcelone',
        latitude: 36.7985,
        longitude: 10.1800,
    },
    {
        id: 'tn-station-bab-alioua',
        name: 'Bab Alioua',
        latitude: 36.7888,
        longitude: 10.1830,
    },
    {
        id: 'tn-station-mohamed-manachou',
        name: 'Mohamed Manachou',
        latitude: 36.7825,
        longitude: 10.1870,
    },
    {
        id: 'tn-station-13-aout',
        name: '13 Août',
        latitude: 36.7755,
        longitude: 10.1900,
    },
    {
        id: 'tn-station-el-mourouj',
        name: 'El Mourouj 2',
        latitude: 36.7380,
        longitude: 10.2050,
    },
    {
        id: 'tn-station-le-bac',
        name: 'Le Bac',
        latitude: 36.8170,
        longitude: 10.3050,
    },
    {
        id: 'tn-station-la-goulette',
        name: 'La Goulette',
        latitude: 36.8180,
        longitude: 10.3020,
    },
    {
        id: 'tn-station-carthage',
        name: 'Carthage Hannibal',
        latitude: 36.8530,
        longitude: 10.3300,
    },
    {
        id: 'tn-station-sidi-bou-said',
        name: 'Sidi Bou Said',
        latitude: 36.8700,
        longitude: 10.3470,
    },
    {
        id: 'tn-station-la-marsa',
        name: 'La Marsa',
        latitude: 36.8780,
        longitude: 10.3250,
    },
    {
        id: 'tn-station-ariana',
        name: 'Ariana',
        latitude: 36.8620,
        longitude: 10.1950,
    },
];

// ------------------------------------
// TUNISIAN SAMPLE TRANSPORT LINES
// Route associations are illustrative,
// not verified official itineraries.
// ------------------------------------

const lines = [
    {
        id: 'tn-line-metro-01',
        name: 'Métro léger - Ligne 1',
        code: 'M1',
        transportType: 'metro',
        description:
            'Sample route inspired by the Tunis light metro network. Stops and route data are illustrative.',
        stationIds: [
            'tn-station-tunis-marine',
            'tn-station-place-barcelone',
            'tn-station-bab-alioua',
            'tn-station-mohamed-manachou',
            'tn-station-13-aout',
            'tn-station-el-mourouj',
        ],
    },
    {
        id: 'tn-line-tgm',
        name: 'TGM - Tunis Marine / La Marsa',
        code: 'TGM',
        transportType: 'tgm',
        description:
            'Sample TGM route using Tunisian station names. Stop sequence is illustrative.',
        stationIds: [
            'tn-station-tunis-marine',
            'tn-station-le-bac',
            'tn-station-la-goulette',
            'tn-station-carthage',
            'tn-station-sidi-bou-said',
            'tn-station-la-marsa',
        ],
    },
    {
        id: 'tn-line-bus-01',
        name: 'Bus - Tunis / Ariana',
        code: 'BUS-01',
        transportType: 'bus',
        description:
            'Fictional bus route for application testing. Not an official bus itinerary.',
        stationIds: [
            'tn-station-place-barcelone',
            'tn-station-bab-alioua',
            'tn-station-ariana',
        ],
    },
];

// ------------------------------------
// SAMPLE SCHEDULES
// ALL TIMES ARE FICTIONAL.
// Monday = 1 ... Sunday = 7.
// ------------------------------------

const schedules = [
    {
        id: 'tn-schedule-metro-01',
        lineId: 'tn-line-metro-01',
        departureTime: '07:00',
        days: [1, 2, 3, 4, 5],
    },
    {
        id: 'tn-schedule-metro-02',
        lineId: 'tn-line-metro-01',
        departureTime: '08:30',
        days: [1, 2, 3, 4, 5, 6],
    },
    {
        id: 'tn-schedule-metro-03',
        lineId: 'tn-line-metro-01',
        departureTime: '17:00',
        days: [1, 2, 3, 4, 5],
    },
    {
        id: 'tn-schedule-tgm-01',
        lineId: 'tn-line-tgm',
        departureTime: '07:30',
        days: [1, 2, 3, 4, 5, 6],
    },
    {
        id: 'tn-schedule-tgm-02',
        lineId: 'tn-line-tgm',
        departureTime: '09:00',
        days: [1, 2, 3, 4, 5, 6, 7],
    },
    {
        id: 'tn-schedule-tgm-03',
        lineId: 'tn-line-tgm',
        departureTime: '18:00',
        days: [1, 2, 3, 4, 5],
    },
    {
        id: 'tn-schedule-bus-01',
        lineId: 'tn-line-bus-01',
        departureTime: '06:45',
        days: [1, 2, 3, 4, 5, 6],
    },
    {
        id: 'tn-schedule-bus-02',
        lineId: 'tn-line-bus-01',
        departureTime: '08:15',
        days: [1, 2, 3, 4, 5],
    },
    {
        id: 'tn-schedule-bus-03',
        lineId: 'tn-line-bus-01',
        departureTime: '16:30',
        days: [1, 2, 3, 4, 5, 6],
    },
];

// ------------------------------------
// SAVE COLLECTION
// ------------------------------------

async function seedCollection(collectionName, documents) {
    const timestamp = Timestamp.now();

    for (let start = 0; start < documents.length; start += 450) {
        const batch = db.batch();
        const chunk = documents.slice(start, start + 450);

        for (const document of chunk) {
            const { id, ...fields } = document;

            batch.set(
                db.collection(collectionName).doc(id),
                {
                    id,
                    ...fields,
                    isActive: true,
                    createdAt: timestamp,
                    updatedAt: timestamp,
                    isDemo: true,
                },
            );
        }

        await batch.commit();
    }

    console.log(
        `Saved ${documents.length} documents in ${collectionName}.`,
    );
}

// ------------------------------------
// SAVE SCHEDULES
// ------------------------------------

async function seedSchedules() {
    const timestamp = Timestamp.now();

    const batch = db.batch();

    for (const schedule of schedules) {
        batch.set(
            db.collection('schedules').doc(schedule.id),
            {
                ...schedule,
                source: 'community',
                status: 'approved',
                submittedBy: 'seed-script',
                reviewedBy: 'seed-script',
                createdAt: timestamp,
                updatedAt: timestamp,
                isDemo: true,
            },
        );
    }

    await batch.commit();

    console.log(`Saved ${schedules.length} sample schedules.`);
}

// ------------------------------------
// REMOVE OLD DEMO RECORDS
// ------------------------------------

async function removeOldDemoData() {
    const oldIds = {
        stations: [
            'demo-station-01',
            'demo-station-02',
            'demo-station-03',
            'demo-station-04',
        ],
        lines: [
            'demo-bus-01',
            'demo-metro-01',
            'demo-train-01',
            'demo-tgm-01',
        ],
        schedules: [
            'demo-schedule-01',
            'demo-schedule-02',
            'demo-schedule-03',
            'demo-schedule-04',
        ],
    };

    for (const [collectionName, ids] of Object.entries(oldIds)) {
        const batch = db.batch();

        for (const id of ids) {
            batch.delete(
                db.collection(collectionName).doc(id),
            );
        }

        await batch.commit();
    }

    console.log('Previous demo records removed.');
}

// ------------------------------------
// MAIN
// ------------------------------------

async function main() {
    try {
        console.log('Starting Waselni Tunisian sample data seed...');
        console.log('WARNING: Routes and timetables are illustrative.');

        await seedCollection('stations', stations);
        await seedCollection('lines', lines);
        await seedSchedules();

        await removeOldDemoData();

        console.log('');
        console.log('Waselni sample data seed completed!');
        console.log(`Stations: ${stations.length}`);
        console.log(`Lines: ${lines.length}`);
        console.log(`Schedules: ${schedules.length}`);
        console.log('');
        console.log('All imported records are marked isDemo: true.');
    } catch (error) {
        console.error('Firestore seed failed:', error);
        process.exitCode = 1;
    } finally {
        await deleteApp(app);
    }
}

main();
