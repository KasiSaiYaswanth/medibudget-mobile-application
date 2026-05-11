class StateScheme {
  final String name;
  final double maxIncome;
  final String coverage;
  final String details;

  const StateScheme({
    required this.name,
    required this.maxIncome,
    required this.coverage,
    required this.details,
  });
}

class SchemesDb {
  static const List<String> indianStates = [
    "Andhra Pradesh",
    "Arunachal Pradesh",
    "Assam",
    "Bihar",
    "Chhattisgarh",
    "Delhi",
    "Goa",
    "Gujarat",
    "Haryana",
    "Himachal Pradesh",
    "Jammu & Kashmir",
    "Jharkhand",
    "Karnataka",
    "Kerala",
    "Madhya Pradesh",
    "Maharashtra",
    "Manipur",
    "Meghalaya",
    "Mizoram",
    "Nagaland",
    "Odisha",
    "Punjab",
    "Rajasthan",
    "Sikkim",
    "Tamil Nadu",
    "Telangana",
    "Tripura",
    "Uttar Pradesh",
    "Uttarakhand",
    "West Bengal",
  ];

  static const Map<String, List<StateScheme>> stateSchemes = {
    "Andhra Pradesh": [
      StateScheme(name: "YSR Aarogyasri", maxIncome: 500000, coverage: "₹5,00,000 per family/year", details: "Covers 2,446 procedures in empanelled hospitals. Cashless treatment for BPL & eligible families. White ration card holders eligible."),
      StateScheme(name: "NTR Vaidya Seva", maxIncome: 500000, coverage: "₹2,50,000 per family/year", details: "For unorganized sector workers and BPL families in AP. Covers hospitalization and surgeries."),
      StateScheme(name: "AP CBHIS (Employees)", maxIncome: 0, coverage: "₹2,00,000 - ₹5,00,000", details: "For AP government employees and pensioners. Cashless treatment at network hospitals."),
      StateScheme(name: "Chandranna Bima", maxIncome: 250000, coverage: "₹2,00,000 accidental + ₹5,00,000 natural death", details: "Life and accident insurance for BPL families. Covers accidental death and permanent disability."),
    ],
    "Telangana": [
      StateScheme(name: "Aarogyasri (Telangana)", maxIncome: 500000, coverage: "₹5,00,000 per family/year", details: "Covers 2,432 procedures. For families with annual income below ₹5L. White ration card required."),
      StateScheme(name: "Telangana Employees Health Scheme", maxIncome: 0, coverage: "Comprehensive healthcare", details: "For Telangana state government employees and pensioners. Cashless treatment at empanelled hospitals."),
      StateScheme(name: "KCR Kit", maxIncome: 0, coverage: "₹12,000 for delivery", details: "₹12,000 financial assistance for institutional delivery. Available at all government hospitals in Telangana."),
      StateScheme(name: "Kanti Velugu", maxIncome: 0, coverage: "Free eye screening & treatment", details: "Free eye care scheme covering screening, spectacles, and surgeries for all residents."),
    ],
    "Tamil Nadu": [
      StateScheme(name: "Chief Minister's Comprehensive Health Insurance (CMCHIS)", maxIncome: 72000, coverage: "₹5,00,000 per family/year", details: "Covers 1,027 procedures. For families with annual income up to ₹72,000. Priority card holders eligible."),
      StateScheme(name: "Muthulakshmi Reddy Maternity Benefit", maxIncome: 0, coverage: "₹18,000 maternity benefit", details: "Financial assistance for pregnant women. ₹18,000 in installments during pregnancy and after delivery."),
    ],
    "Karnataka": [
      StateScheme(name: "Yeshasvini Health Insurance", maxIncome: 0, coverage: "₹5,00,000 per family/year", details: "For cooperative society members. Covers 1,600+ surgeries at ₹710/year premium. Low-cost health insurance."),
      StateScheme(name: "Vajpayee Arogyashri", maxIncome: 150000, coverage: "₹1,50,000 per family/year", details: "For BPL families. Covers 437 types of surgeries and treatments in empanelled hospitals."),
      StateScheme(name: "Arogya Karnataka", maxIncome: 0, coverage: "Free OPD + ₹5,00,000 IPD", details: "Free OPD at government hospitals. BPL families get free treatment. APL families pay subsidized rates."),
    ],
    "Kerala": [
      StateScheme(name: "Karunya Arogya Suraksha Padhathi (KASP)", maxIncome: 300000, coverage: "₹5,00,000 per family/year", details: "Integrated with Ayushman Bharat. Covers BPL families. Cashless treatment at empanelled hospitals."),
      StateScheme(name: "CHIS Plus", maxIncome: 500000, coverage: "₹5,00,000 per family/year", details: "For APL families not covered under KASP. Affordable health insurance by Kerala government."),
    ],
    "Maharashtra": [
      StateScheme(name: "Mahatma Jyotiba Phule Jan Arogya Yojana (MJPJAY)", maxIncome: 100000, coverage: "₹1,50,000 per family/year", details: "For BPL and APL families. Covers 1,134 types of surgeries and treatments. Merged with PM-JAY."),
      StateScheme(name: "Rajiv Gandhi Jeevandayee Arogya Yojana", maxIncome: 100000, coverage: "₹2,50,000 per family/year", details: "Covers critical illnesses and surgeries. For families with yellow/orange ration card."),
    ],
    "Rajasthan": [
      StateScheme(name: "Chiranjeevi Swasthya Bima Yojana", maxIncome: 0, coverage: "₹10,00,000 per family/year", details: "₹5L general + ₹5L critical illness. ₹850/year premium for general families. Free for specified categories."),
      StateScheme(name: "Bhamashah Swasthya Bima Yojana", maxIncome: 0, coverage: "₹3,00,000 per family/year", details: "Merged into Chiranjeevi scheme. Previously covered BPL families."),
    ],
    "West Bengal": [
      StateScheme(name: "Swasthya Sathi", maxIncome: 0, coverage: "₹5,00,000 per family/year", details: "Universal health coverage for all West Bengal residents. Smart card-based. No premium for beneficiaries."),
    ],
    "Gujarat": [
      StateScheme(name: "MA Amrutam Yojana", maxIncome: 400000, coverage: "₹5,00,000 per family/year", details: "For BPL and lower middle class families. Covers 1,600+ treatments. Cashless at empanelled hospitals."),
      StateScheme(name: "MA Vatsalya Yojana", maxIncome: 400000, coverage: "₹5,00,000 per family/year", details: "Extension of MA Amrutam for middle class families. Premium subsidized by government."),
    ],
    "Punjab": [
      StateScheme(name: "Sarbat Sehat Bima Yojana", maxIncome: 0, coverage: "₹5,00,000 per family/year", details: "Integrated with Ayushman Bharat. Covers all Smart Ration Card holder families and other eligible categories."),
    ],
    "Odisha": [
      StateScheme(name: "Biju Swasthya Kalyan Yojana (BSKY)", maxIncome: 0, coverage: "₹5,00,000 (₹10,00,000 for women)", details: "Universal health assurance. Women get ₹10L coverage. Free treatment at empanelled hospitals."),
    ],
    "Uttar Pradesh": [
      StateScheme(name: "Mukhyamantri Jan Arogya Yojana", maxIncome: 180000, coverage: "₹5,00,000 per family/year", details: "For families not covered under PMJAY. Focuses on rural and urban poor."),
    ],
    "Bihar": [
      StateScheme(name: "Mukhyamantri Swasthya Bima Yojana", maxIncome: 0, coverage: "₹5,00,000 per family/year", details: "Integrated with PM-JAY. For ration card holder families in Bihar."),
    ],
    "Madhya Pradesh": [
      StateScheme(name: "Ayushman Bharat Niramayam", maxIncome: 0, coverage: "₹5,00,000 per family/year", details: "State extension of PM-JAY covering additional families. For Samagra ID holders."),
    ],
    "Chhattisgarh": [
      StateScheme(name: "Khubchand Baghel Swasthya Sahayata Yojana", maxIncome: 0, coverage: "₹5,00,000 per family/year", details: "Universal health coverage for all Chhattisgarh residents. No income limit."),
    ],
    "Jharkhand": [
      StateScheme(name: "Mukhyamantri Swasthya Bima Yojana (Jharkhand)", maxIncome: 0, coverage: "₹5,00,000 per family/year", details: "State implementation of PM-JAY with additional state coverage."),
    ],
    "Haryana": [
      StateScheme(name: "Ayushman Bharat - Chirayu Yojana", maxIncome: 180000, coverage: "₹5,00,000 per family/year", details: "State extension covering families not under PM-JAY. For families with income up to ₹1.8L/year."),
    ],
    "Himachal Pradesh": [
      StateScheme(name: "HIMCARE", maxIncome: 0, coverage: "₹5,00,000 per family/year", details: "For families not covered under PM-JAY. ₹365-₹1,000 annual premium. Cashless treatment."),
    ],
    "Uttarakhand": [
      StateScheme(name: "Atal Ayushman Uttarakhand Yojana", maxIncome: 0, coverage: "₹5,00,000 per family/year", details: "Universal health coverage integrated with PM-JAY for all ration card holders."),
    ],
    "Assam": [
      StateScheme(name: "Atal Amrit Abhiyan", maxIncome: 500000, coverage: "₹2,00,000 per patient/year", details: "Covers 6 critical diseases: cancer, heart, kidney, liver, neuro, and burns."),
    ],
    "Goa": [
      StateScheme(name: "Deen Dayal Swasthya Seva Yojana", maxIncome: 300000, coverage: "₹2,50,000 per family/year", details: "For families with income below ₹3L. Covers hospitalization at empanelled private hospitals."),
    ],
    "Delhi": [
      StateScheme(name: "Delhi Arogya Kosh", maxIncome: 300000, coverage: "Up to ₹5,00,000 per patient", details: "Financial assistance for serious illnesses. For Delhi residents below poverty line."),
    ],
    "Sikkim": [
      StateScheme(name: "Sikkim Health Care Scheme", maxIncome: 0, coverage: "Comprehensive free healthcare", details: "Free healthcare for all Sikkim residents at government facilities. Referral to outside state covered."),
    ],
    "Meghalaya": [
      StateScheme(name: "Megha Health Insurance Scheme (MHIS)", maxIncome: 0, coverage: "₹5,00,000 per family/year", details: "Universal health coverage integrated with PM-JAY for all BPL families."),
    ],
    "Tripura": [
      StateScheme(name: "Mukhyamantri Swasthya Bima Yojana (Tripura)", maxIncome: 0, coverage: "₹5,00,000 per family/year", details: "State implementation of PM-JAY for BPL and eligible APL families."),
    ],
    "Arunachal Pradesh": [
      StateScheme(name: "Chief Minister's Arogya Arunachal Yojana (CMAAY)", maxIncome: 0, coverage: "₹5,00,000 per family/year", details: "Universal health coverage for all APST card holders and other eligible families."),
    ],
    "Manipur": [
      StateScheme(name: "CMHT (Chief Minister gi Hakshelgi Tengbang)", maxIncome: 0, coverage: "₹5,00,000 per family/year", details: "State component of PM-JAY covering BPL families in Manipur."),
    ],
    "Mizoram": [
      StateScheme(name: "Mizoram State Health Care Scheme", maxIncome: 0, coverage: "₹5,00,000 per family/year", details: "For all ration card holder families. Integrated with PM-JAY."),
    ],
    "Nagaland": [
      StateScheme(name: "Nagaland Health Protection Scheme", maxIncome: 0, coverage: "₹5,00,000 per family/year", details: "PM-JAY integrated scheme for BPL families in Nagaland."),
    ],
    "Jammu & Kashmir": [
      StateScheme(name: "AB-PMJAY SEHAT", maxIncome: 0, coverage: "₹5,00,000 per family/year", details: "Universal health insurance for all J&K residents. No income criteria. Free for all."),
    ],
  };
}
