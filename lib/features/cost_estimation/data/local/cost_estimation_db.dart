class CityMultiplier {
  final String value;
  final String label;
  final String state;
  final double multiplier;

  const CityMultiplier({
    required this.value,
    required this.label,
    required this.state,
    required this.multiplier,
  });
}

class HospitalTypeMultiplier {
  final String value;
  final String label;
  final double multiplier;

  const HospitalTypeMultiplier({
    required this.value,
    required this.label,
    required this.multiplier,
  });
}

class BaseCost {
  final double consultation;
  final double tests;
  final double medicines;
  final double treatment;

  const BaseCost({
    required this.consultation,
    required this.tests,
    required this.medicines,
    required this.treatment,
  });
}

class OfflineCondition {
  final String key;
  final String label;
  final BaseCost baseCost;
  final List<String> recommendedTests;
  final List<String> recommendedMedicines;

  const OfflineCondition({
    required this.key,
    required this.label,
    required this.baseCost,
    this.recommendedTests = const [],
    this.recommendedMedicines = const [],
  });
}

class CostEstimationDb {
  static const List<CityMultiplier> cities = [
    // Andhra Pradesh
    CityMultiplier(value: "visakhapatnam", label: "Visakhapatnam", state: "Andhra Pradesh", multiplier: 1.05),
    CityMultiplier(value: "vijayawada", label: "Vijayawada", state: "Andhra Pradesh", multiplier: 1.0),
    CityMultiplier(value: "guntur", label: "Guntur", state: "Andhra Pradesh", multiplier: 0.9),
    // Telangana
    CityMultiplier(value: "hyderabad", label: "Hyderabad", state: "Telangana", multiplier: 1.25),
    CityMultiplier(value: "warangal", label: "Warangal", state: "Telangana", multiplier: 0.9),
    // Tamil Nadu
    CityMultiplier(value: "chennai", label: "Chennai", state: "Tamil Nadu", multiplier: 1.3),
    CityMultiplier(value: "coimbatore", label: "Coimbatore", state: "Tamil Nadu", multiplier: 1.1),
    // Karnataka
    CityMultiplier(value: "bangalore", label: "Bengaluru", state: "Karnataka", multiplier: 1.35),
    CityMultiplier(value: "mysuru", label: "Mysuru", state: "Karnataka", multiplier: 1.0),
    // Kerala
    CityMultiplier(value: "thiruvananthapuram", label: "Thiruvananthapuram", state: "Kerala", multiplier: 1.1),
    CityMultiplier(value: "kochi", label: "Kochi", state: "Kerala", multiplier: 1.15),
    // Maharashtra
    CityMultiplier(value: "mumbai", label: "Mumbai", state: "Maharashtra", multiplier: 1.6),
    CityMultiplier(value: "pune", label: "Pune", state: "Maharashtra", multiplier: 1.25),
    CityMultiplier(value: "nagpur", label: "Nagpur", state: "Maharashtra", multiplier: 1.0),
    // Delhi NCR
    CityMultiplier(value: "delhi", label: "New Delhi", state: "Delhi", multiplier: 1.5),
    CityMultiplier(value: "noida", label: "Noida", state: "Uttar Pradesh", multiplier: 1.3),
    CityMultiplier(value: "gurgaon", label: "Gurugram", state: "Haryana", multiplier: 1.4),
    // Uttar Pradesh
    CityMultiplier(value: "lucknow", label: "Lucknow", state: "Uttar Pradesh", multiplier: 0.95),
    // West Bengal
    CityMultiplier(value: "kolkata", label: "Kolkata", state: "West Bengal", multiplier: 1.15),
    // Gujarat
    CityMultiplier(value: "ahmedabad", label: "Ahmedabad", state: "Gujarat", multiplier: 1.15),
    CityMultiplier(value: "surat", label: "Surat", state: "Gujarat", multiplier: 1.1),
    // Rajasthan
    CityMultiplier(value: "jaipur", label: "Jaipur", state: "Rajasthan", multiplier: 1.05),
    // Others
    CityMultiplier(value: "bhopal", label: "Bhopal", state: "Madhya Pradesh", multiplier: 0.95),
    CityMultiplier(value: "chandigarh", label: "Chandigarh", state: "Chandigarh", multiplier: 1.15),
    CityMultiplier(value: "patna", label: "Patna", state: "Bihar", multiplier: 0.85),
    CityMultiplier(value: "bhubaneswar", label: "Bhubaneswar", state: "Odisha", multiplier: 0.9),
    CityMultiplier(value: "guwahati", label: "Guwahati", state: "Assam", multiplier: 0.9),
  ];

  static const List<HospitalTypeMultiplier> hospitalTypes = [
    HospitalTypeMultiplier(value: "government", label: "Government Hospital", multiplier: 0.3),
    HospitalTypeMultiplier(value: "private", label: "Private Hospital", multiplier: 1.0),
    HospitalTypeMultiplier(value: "corporate", label: "Corporate Hospital", multiplier: 1.8),
    HospitalTypeMultiplier(value: "trust", label: "Trust / Charitable Hospital", multiplier: 0.5),
  ];

  static const List<OfflineCondition> conditions = [
    OfflineCondition(
      key: "fever",
      label: "Fever / Common Cold",
      baseCost: BaseCost(consultation: 300, tests: 500, medicines: 200, treatment: 0),
      recommendedTests: ["Complete Blood Count (CBC)", "ESR", "Widal Test", "Dengue NS1 Antigen", "Malaria Parasite Test"],
      recommendedMedicines: ["Paracetamol 500mg", "Cetirizine 10mg", "Azithromycin 500mg", "Vitamin C tablets"],
    ),
    OfflineCondition(
      key: "fracture",
      label: "Bone Fracture",
      baseCost: BaseCost(consultation: 500, tests: 2000, medicines: 800, treatment: 15000),
      recommendedTests: ["X-Ray (affected area)", "CT Scan (if complex)", "Bone Density Test"],
      recommendedMedicines: ["Diclofenac 50mg", "Calcium + Vitamin D3", "Combiflam"],
    ),
    OfflineCondition(
      key: "cardiac",
      label: "Cardiac Check-up",
      baseCost: BaseCost(consultation: 800, tests: 5000, medicines: 1500, treatment: 0),
      recommendedTests: ["ECG", "2D Echocardiography", "Lipid Profile", "Troponin T", "TMT (Treadmill Test)"],
      recommendedMedicines: ["Aspirin 75mg", "Atorvastatin 10mg", "Metoprolol 25mg"],
    ),
    OfflineCondition(
      key: "bypass",
      label: "Heart Bypass Surgery",
      baseCost: BaseCost(consultation: 1500, tests: 15000, medicines: 5000, treatment: 200000),
      recommendedTests: ["Coronary Angiography", "ECG", "2D Echo", "Chest X-Ray", "Coagulation Profile"],
      recommendedMedicines: ["Aspirin 75mg", "Clopidogrel 75mg", "Atorvastatin 40mg", "Enoxaparin injection"],
    ),
    OfflineCondition(
      key: "angioplasty",
      label: "Angioplasty / Stent",
      baseCost: BaseCost(consultation: 1000, tests: 10000, medicines: 3000, treatment: 150000),
      recommendedTests: ["Coronary Angiography", "ECG", "2D Echo", "Lipid Profile"],
      recommendedMedicines: ["Aspirin 150mg", "Ticagrelor 90mg", "Rosuvastatin 20mg"],
    ),
    OfflineCondition(
      key: "dental",
      label: "Dental Treatment",
      baseCost: BaseCost(consultation: 400, tests: 800, medicines: 300, treatment: 5000),
      recommendedTests: ["Dental X-Ray (OPG)", "IOPA X-Ray"],
      recommendedMedicines: ["Amoxicillin 500mg", "Ibuprofen 400mg", "Chlorhexidine Mouthwash"],
    ),
    OfflineCondition(
      key: "eye",
      label: "Eye Check-up / Cataract",
      baseCost: BaseCost(consultation: 500, tests: 1500, medicines: 600, treatment: 25000),
      recommendedTests: ["Visual Acuity Test", "Slit Lamp Examination", "Tonometry (IOP)"],
      recommendedMedicines: ["Moxifloxacin Eye Drops", "Carboxymethylcellulose Drops"],
    ),
    OfflineCondition(
      key: "maternity",
      label: "Normal Delivery",
      baseCost: BaseCost(consultation: 1000, tests: 5000, medicines: 2000, treatment: 25000),
      recommendedTests: ["Ultrasound (USG)", "CBC", "Blood Group & Rh", "TSH"],
      recommendedMedicines: ["Iron + Folic Acid tablets", "Calcium supplements", "Progesterone"],
    ),
    OfflineCondition(
      key: "csection",
      label: "C-Section Delivery",
      baseCost: BaseCost(consultation: 1500, tests: 6000, medicines: 3000, treatment: 50000),
      recommendedTests: ["Ultrasound (USG)", "CBC", "Coagulation Profile", "NST (Non-Stress Test)"],
      recommendedMedicines: ["Ceftriaxone 1g injection", "Metronidazole IV", "Iron + Folic Acid"],
    ),
    OfflineCondition(
      key: "kidney",
      label: "Kidney Treatment / Dialysis",
      baseCost: BaseCost(consultation: 800, tests: 8000, medicines: 3000, treatment: 50000),
      recommendedTests: ["Serum Creatinine", "eGFR", "Kidney USG", "Electrolytes (Na/K/Ca/P)"],
      recommendedMedicines: ["Telmisartan 40mg", "Furosemide 40mg", "Erythropoietin injection"],
    ),
    OfflineCondition(
      key: "skin",
      label: "Skin / Dermatology",
      baseCost: BaseCost(consultation: 400, tests: 1000, medicines: 500, treatment: 2000),
      recommendedTests: ["Skin Biopsy", "Patch Test (Allergy)", "IgE Levels"],
      recommendedMedicines: ["Fluconazole 150mg", "Cetirizine 10mg", "Betamethasone Cream"],
    ),
    OfflineCondition(
      key: "appendix",
      label: "Appendicitis Surgery",
      baseCost: BaseCost(consultation: 500, tests: 3000, medicines: 1000, treatment: 30000),
      recommendedTests: ["Ultrasound Abdomen", "CT Abdomen", "CRP"],
      recommendedMedicines: ["Ceftriaxone 1g", "Metronidazole 500mg", "Tramadol 50mg"],
    ),
    OfflineCondition(
      key: "hernia",
      label: "Hernia Surgery",
      baseCost: BaseCost(consultation: 500, tests: 3000, medicines: 1000, treatment: 35000),
      recommendedTests: ["Ultrasound Abdomen", "CBC", "Chest X-Ray"],
      recommendedMedicines: ["Ceftriaxone 1g", "Diclofenac 50mg", "Lactulose Syrup"],
    ),
    OfflineCondition(
      key: "knee",
      label: "Knee Replacement",
      baseCost: BaseCost(consultation: 1000, tests: 8000, medicines: 3000, treatment: 200000),
      recommendedTests: ["X-Ray Knee (AP & Lateral)", "MRI Knee", "Vitamin D & Calcium"],
      recommendedMedicines: ["Enoxaparin injection", "Celecoxib 200mg", "Calcium + Vitamin D3"],
    ),
    OfflineCondition(
      key: "spine",
      label: "Spine Surgery",
      baseCost: BaseCost(consultation: 1500, tests: 10000, medicines: 5000, treatment: 300000),
      recommendedTests: ["MRI Spine", "Nerve Conduction Study", "CT Spine"],
      recommendedMedicines: ["Pregabalin 75mg", "Gabapentin 300mg", "Diclofenac 50mg"],
    ),
    OfflineCondition(
      key: "diabetes",
      label: "Diabetes Management (monthly)",
      baseCost: BaseCost(consultation: 500, tests: 2000, medicines: 1500, treatment: 0),
      recommendedTests: ["Fasting Blood Sugar", "HbA1c", "Lipid Profile"],
      recommendedMedicines: ["Metformin 500mg", "Glimepiride 1mg", "Insulin Glargine"],
    ),
    OfflineCondition(
      key: "thyroid",
      label: "Thyroid Treatment",
      baseCost: BaseCost(consultation: 400, tests: 1500, medicines: 500, treatment: 0),
      recommendedTests: ["TSH", "Free T3 & T4", "Anti-TPO Antibodies"],
      recommendedMedicines: ["Levothyroxine 50mcg", "Calcium + Vitamin D3"],
    ),
    OfflineCondition(
      key: "neuro",
      label: "Neurological Consultation",
      baseCost: BaseCost(consultation: 800, tests: 5000, medicines: 2000, treatment: 0),
      recommendedTests: ["MRI Brain", "EEG", "Nerve Conduction Study"],
      recommendedMedicines: ["Levetiracetam 500mg", "Pregabalin 75mg", "Amitriptyline 10mg"],
    ),
  ];
}
