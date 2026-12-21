// HospitalDB - run with:  mongosh hospital.js
db = db.getSiblingDB("HospitalDB");

// ---- Step 1 - Create the database and collections ----
printjson(db.createCollection("patients"));
printjson(db.createCollection("doctors"));
printjson(db.createCollection("appointments"));

// ---- Step 2 - Insert documents (5 or more per collection) ----
printjson(db.patients.insertMany([
  { patient_id: 1, name: "Ramesh Gupta",  age: 54, gender: "Male",   city: "Indore" },
  { patient_id: 2, name: "Kavita Mishra", age: 8,  gender: "Female", city: "Bhopal" },
  { patient_id: 3, name: "Suresh Patil",  age: 37, gender: "Male",   city: "Indore" },
  { patient_id: 4, name: "Neelam Joshi",  age: 29, gender: "Female", city: "Ujjain" },
  { patient_id: 5, name: "Imran Khan",    age: 61, gender: "Male",   city: "Indore" },
  { patient_id: 6, name: "Sunita Verma",  age: 45, gender: "Female", city: "Dewas" }
]));
printjson(db.doctors.insertMany([
  { doctor_id: 1, name: "Dr. Anil Kulkarni", specialization: "Cardiology",  experience_years: 18 },
  { doctor_id: 2, name: "Dr. Sunita Rao",    specialization: "Pediatrics",  experience_years: 12 },
  { doctor_id: 3, name: "Dr. Vikram Shah",   specialization: "Orthopedics", experience_years: 15 },
  { doctor_id: 4, name: "Dr. Pooja Nair",    specialization: "Dermatology", experience_years: 8 },
  { doctor_id: 5, name: "Dr. Ravi Menon",    specialization: "Neurology",   experience_years: 20 }
]));
printjson(db.appointments.insertMany([
  { appointment_id: 101, patient_id: 1, doctor_id: 1, date: ISODate("2026-02-02T10:00:00Z"), status: "Completed", fee: 800 },
  { appointment_id: 102, patient_id: 2, doctor_id: 2, date: ISODate("2026-02-02T11:30:00Z"), status: "Completed", fee: 500 },
  { appointment_id: 103, patient_id: 3, doctor_id: 3, date: ISODate("2026-02-03T09:45:00Z"), status: "Completed", fee: 700 },
  { appointment_id: 104, patient_id: 4, doctor_id: 4, date: ISODate("2026-02-03T14:00:00Z"), status: "Cancelled", fee: 600 },
  { appointment_id: 105, patient_id: 5, doctor_id: 1, date: ISODate("2026-02-04T16:15:00Z"), status: "Completed", fee: 800 },
  { appointment_id: 106, patient_id: 1, doctor_id: 5, date: ISODate("2026-02-05T12:00:00Z"), status: "Scheduled", fee: 1000 },
  { appointment_id: 107, patient_id: 6, doctor_id: 1, date: ISODate("2026-02-06T10:30:00Z"), status: "Completed", fee: 800 }
]));

// ---- Step 3 - Retrieve documents with find() ----
printjson(db.patients.find({}, { _id: 0 }).toArray());
printjson(db.patients.find({ city: "Indore" }, { _id: 0, name: 1, age: 1 }).toArray());
printjson(db.patients.find({ age: { $gt: 40 }, gender: "Male" }, { _id: 0, name: 1, age: 1 }).sort({ age: -1 }).toArray());
printjson(db.patients.findOne({ patient_id: 3 }, { _id: 0 }));
printjson(db.patients.countDocuments({ gender: "Female" }));

// ---- Step 4 - Update and delete documents ----
printjson(db.patients.updateOne({ patient_id: 2 }, { $set: { city: "Indore" } }));
printjson(db.doctors.updateMany({ experience_years: { $gte: 15 } }, { $inc: { experience_years: 1 } }));
printjson(db.patients.find({ patient_id: 2 }, { _id: 0 }).toArray());
printjson(db.appointments.deleteOne({ appointment_id: 104 }));
printjson(db.appointments.deleteMany({ status: "Cancelled" }));
printjson(db.appointments.countDocuments());

// ---- Step 5 - Aggregation framework ----
printjson(db.appointments.aggregate([
  { $match: { status: "Completed" } },
  { $group: { _id: "$doctor_id", total_appointments: { $sum: 1 }, total_fee: { $sum: "$fee" } } },
  { $sort: { total_fee: -1 } }
]).toArray());
printjson(db.appointments.aggregate([
  { $match: { status: "Completed" } },
  { $group: { _id: "$doctor_id", appointments: { $sum: 1 }, revenue: { $sum: "$fee" } } },
  { $lookup: { from: "doctors", localField: "_id", foreignField: "doctor_id", as: "doc" } },
  { $unwind: "$doc" },
  { $project: { _id: 0, doctor: "$doc.name", specialization: "$doc.specialization", appointments: 1, revenue: 1 } },
  { $sort: { revenue: -1 } }
]).toArray());
printjson(db.patients.aggregate([
  { $group: { _id: "$gender", patients: { $sum: 1 }, avg_age: { $avg: "$age" }, oldest: { $max: "$age" } } },
  { $sort: { _id: 1 } }
]).toArray());
