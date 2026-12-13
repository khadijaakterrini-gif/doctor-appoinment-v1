require('dotenv').config();
const prisma = require('../utils/db');
const bcrypt = require('bcrypt');

const AREAS = ['Mirpur', 'Uttara', 'Dhanmondi', 'Mohammadpur', 'Gulshan', 'Banani'];

const HOSPITALS = {
  Mirpur: ['Popular Diagnostic Center, Mirpur', 'Labaid Hospital, Mirpur', 'Ibn Sina Medical Center, Mirpur'],
  Uttara: ['Popular Diagnostic Center, Uttara', 'Labaid Specialized Hospital, Uttara', 'Ibn Sina Hospital, Uttara'],
  Dhanmondi: ['Labaid Specialized Hospital, Dhanmondi', 'Popular Diagnostic Center, Dhanmondi', 'Ibn Sina Medical College, Dhanmondi'],
  Mohammadpur: ['Care Medical College Hospital, Mohammadpur', 'City Hospital, Mohammadpur', 'Ibn Sina Specialized Hospital, Dhanmondi/Mohammadpur'],
  Gulshan: ['United Hospital, Gulshan', 'Cure Medical Center, Gulshan', 'Apollo Clinic, Gulshan'],
  Banani: ['Square Hospital Annex, Banani', 'Prescription Point, Banani', 'United Medical Center, Banani'],
};

const DOCTORS_DATA = [
  // Neurologists
  { name: 'Dr. Arpita Sharma', specialty: 'Neurologist', area: 'Mirpur', hospital: 'Popular Diagnostic Center, Mirpur', fee: 1200, rating: 4.9, exp: 12 },
  { name: 'Dr. Tanvir Rahman', specialty: 'Neurologist', area: 'Uttara', hospital: 'Labaid Specialized Hospital, Uttara', fee: 1500, rating: 4.8, exp: 15 },
  { name: 'Dr. Nusrat Jahan', specialty: 'Neurologist', area: 'Dhanmondi', hospital: 'Labaid Specialized Hospital, Dhanmondi', fee: 1500, rating: 4.9, exp: 14 },
  { name: 'Dr. Mahbub Hasan', specialty: 'Neurologist', area: 'Gulshan', hospital: 'United Hospital, Gulshan', fee: 1800, rating: 5.0, exp: 18 },

  // Cardiologists
  { name: 'Dr. Jahangir Kabir', specialty: 'Cardiologist', area: 'Mirpur', hospital: 'Labaid Hospital, Mirpur', fee: 1300, rating: 4.8, exp: 16 },
  { name: 'Dr. Farhana Ahmed', specialty: 'Cardiologist', area: 'Dhanmondi', hospital: 'Popular Diagnostic Center, Dhanmondi', fee: 1500, rating: 4.9, exp: 13 },
  { name: 'Dr. Shafiqul Islam', specialty: 'Cardiologist', area: 'Uttara', hospital: 'Popular Diagnostic Center, Uttara', fee: 1400, rating: 4.7, exp: 11 },
  { name: 'Dr. Aminul Islam', specialty: 'Cardiologist', area: 'Banani', hospital: 'Prescription Point, Banani', fee: 1600, rating: 4.8, exp: 15 },

  // Dermatologists
  { name: 'Dr. Rehana Parveen', specialty: 'Dermatologist', area: 'Mirpur', hospital: 'Ibn Sina Medical Center, Mirpur', fee: 1000, rating: 4.7, exp: 9 },
  { name: 'Dr. Sharmin Akter', specialty: 'Dermatologist', area: 'Mohammadpur', hospital: 'City Hospital, Mohammadpur', fee: 1100, rating: 4.8, exp: 10 },
  { name: 'Dr. Tariqul Azam', specialty: 'Dermatologist', area: 'Gulshan', hospital: 'Cure Medical Center, Gulshan', fee: 1600, rating: 4.9, exp: 14 },

  // Ophthalmologists
  { name: 'Dr. Nazmul Hoque', specialty: 'Ophthalmologist', area: 'Mirpur', hospital: 'Popular Diagnostic Center, Mirpur', fee: 1000, rating: 4.6, exp: 8 },
  { name: 'Dr. Asma Ul Hosna', specialty: 'Ophthalmologist', area: 'Dhanmondi', hospital: 'Ibn Sina Medical College, Dhanmondi', fee: 1200, rating: 4.8, exp: 12 },

  // ENT Specialists
  { name: 'Dr. Sajjad Hossain', specialty: 'ENT Specialist', area: 'Mirpur', hospital: 'Labaid Hospital, Mirpur', fee: 1000, rating: 4.7, exp: 10 },
  { name: 'Dr. Mehedi Hasan', specialty: 'ENT Specialist', area: 'Uttara', hospital: 'Ibn Sina Hospital, Uttara', fee: 1200, rating: 4.8, exp: 11 },

  // Orthopedic Specialists
  { name: 'Dr. Kazi Rafiqul Islam', specialty: 'Orthopedic Specialist', area: 'Mohammadpur', hospital: 'Care Medical College Hospital, Mohammadpur', fee: 1200, rating: 4.8, exp: 14 },
  { name: 'Dr. Moniruzzaman', specialty: 'Orthopedic Specialist', area: 'Dhanmondi', hospital: 'Labaid Specialized Hospital, Dhanmondi', fee: 1500, rating: 4.9, exp: 17 },

  // Gynecologists
  { name: 'Dr. Sultana Razia', specialty: 'Gynecologist', area: 'Mirpur', hospital: 'Popular Diagnostic Center, Mirpur', fee: 1100, rating: 4.9, exp: 15 },
  { name: 'Dr. Salma Begum', specialty: 'Gynecologist', area: 'Uttara', hospital: 'Popular Diagnostic Center, Uttara', fee: 1300, rating: 4.8, exp: 13 },

  // Pediatricians
  { name: 'Dr. Kamrul Laila', specialty: 'Pediatrician', area: 'Mohammadpur', hospital: 'City Hospital, Mohammadpur', fee: 1000, rating: 4.8, exp: 10 },
  { name: 'Dr. Anisur Rahman', specialty: 'Pediatrician', area: 'Banani', hospital: 'United Medical Center, Banani', fee: 1400, rating: 4.9, exp: 12 },

  // Dentists
  { name: 'Dr. Sabrin Khan', specialty: 'Dentist', area: 'Mirpur', hospital: 'Popular Diagnostic Center, Mirpur', fee: 800, rating: 4.7, exp: 7 },
  { name: 'Dr. Imran Chowdhury', specialty: 'Dentist', area: 'Gulshan', hospital: 'Apollo Clinic, Gulshan', fee: 1500, rating: 4.9, exp: 11 },

  // Psychiatrists
  { name: 'Dr. Helal Uddin', specialty: 'Psychiatrist', area: 'Dhanmondi', hospital: 'Popular Diagnostic Center, Dhanmondi', fee: 1500, rating: 4.9, exp: 16 },
  { name: 'Dr. Nigar Sultana', specialty: 'Psychiatrist', area: 'Uttara', hospital: 'Ibn Sina Hospital, Uttara', fee: 1400, rating: 4.8, exp: 12 },

  // Gastroenterologists
  { name: 'Dr. M A Masud', specialty: 'Gastroenterologist', area: 'Dhanmondi', hospital: 'Labaid Specialized Hospital, Dhanmondi', fee: 1500, rating: 4.9, exp: 18 },

  // Urologists
  { name: 'Dr. Golam Mowla', specialty: 'Urologist', area: 'Mirpur', hospital: 'Labaid Hospital, Mirpur', fee: 1200, rating: 4.7, exp: 13 },

  // General Physicians & Medicine Specialists
  { name: 'Dr. Faisal Ahmed', specialty: 'General Physician', area: 'Mirpur', hospital: 'Ibn Sina Medical Center, Mirpur', fee: 800, rating: 4.7, exp: 8 },
  { name: 'Dr. Rashida Khatun', specialty: 'Medicine Specialist', area: 'Uttara', hospital: 'Labaid Specialized Hospital, Uttara', fee: 1000, rating: 4.8, exp: 12 },
];

const DEFAULT_TIME_SLOTS = [
  { day: 'Monday', startTime: '09:00', endTime: '13:00' },
  { day: 'Monday', startTime: '16:00', endTime: '20:00' },
  { day: 'Wednesday', startTime: '09:00', endTime: '13:00' },
  { day: 'Wednesday', startTime: '16:00', endTime: '20:00' },
  { day: 'Friday', startTime: '10:00', endTime: '14:00' },
  { day: 'Saturday', startTime: '15:00', endTime: '19:00' },
];

async function main() {
  console.log('Seeding doctors and time slots...');
  const passwordHash = await bcrypt.hash('password123', 10);

  for (let i = 0; i < DOCTORS_DATA.length; i++) {
    const doc = DOCTORS_DATA[i];
    const email = `doctor_${doc.specialty.toLowerCase().replace(/[^a-z0-9]/g, '')}_${i + 1}@lifeline.com`;

    const user = await prisma.user.upsert({
      where: { email },
      update: { isVerified: true },
      create: {
        email,
        password: passwordHash,
        role: 'doctor',
        isVerified: true,
      },
    });

    await prisma.doctor.upsert({
      where: { userId: user.id },
      update: {
        name: doc.name,
        specialty: doc.specialty,
        hospital: doc.hospital,
        area: doc.area,
        location: `${doc.hospital}, ${doc.area}`,
        consultationFee: doc.fee,
        rating: doc.rating,
        experienceYears: doc.exp,
        bio: `${doc.specialty} with over ${doc.exp} years of clinical experience at ${doc.hospital}. Specialist in diagnosing and treating complex cases.`,
      },
      create: {
        userId: user.id,
        name: doc.name,
        specialty: doc.specialty,
        hospital: doc.hospital,
        area: doc.area,
        location: `${doc.hospital}, ${doc.area}`,
        consultationFee: doc.fee,
        rating: doc.rating,
        experienceYears: doc.exp,
        bio: `${doc.specialty} with over ${doc.exp} years of clinical experience at ${doc.hospital}. Specialist in diagnosing and treating complex cases.`,
      },
    });

    // Add default time slots
    await prisma.timeSlot.deleteMany({ where: { doctorId: user.id } });
    await prisma.timeSlot.createMany({
      data: DEFAULT_TIME_SLOTS.map((slot) => ({
        doctorId: user.id,
        day: slot.day,
        startTime: slot.startTime,
        endTime: slot.endTime,
      })),
    });
  }

  console.log(`Successfully seeded ${DOCTORS_DATA.length} doctors across areas: ${AREAS.join(', ')}`);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
