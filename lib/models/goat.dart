class Goat {
  int? id;
  String tagNumber;
  String name;
  String gender;
  String? breed;
  DateTime birthDate;
  double weight;
  DateTime? lastDeworming;
  DateTime? lastVaccine;
  DateTime? matingDate;
  String? notes;

  Goat({
    this.id,
    required this.tagNumber,
    required this.name,
    required this.gender,
    this.breed,
    required this.birthDate,
    required this.weight,
    this.lastDeworming,
    this.lastVaccine,
    this.matingDate,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tagNumber': tagNumber,
      'name': name,
      'gender': gender,
      'breed': breed,
      'birthDate': birthDate.toIso8601String(),
      'weight': weight,
      'lastDeworming': lastDeworming?.toIso8601String(),
      'lastVaccine': lastVaccine?.toIso8601String(),
      'matingDate': matingDate?.toIso8601String(),
      'notes': notes,
    };
  }

  factory Goat.fromMap(Map<String, dynamic> map) {
    return Goat(
      id: map['id'],
      tagNumber: map['tagNumber'],
      name: map['name'],
      gender: map['gender'],
      breed: map['breed'],
      birthDate: DateTime.parse(map['birthDate']),
      weight: map['weight'],
      lastDeworming: map['lastDeworming'] != null 
          ? DateTime.parse(map['lastDeworming']) 
          : null,
      lastVaccine: map['lastVaccine'] != null 
          ? DateTime.parse(map['lastVaccine']) 
          : null,
      matingDate: map['matingDate'] != null 
          ? DateTime.parse(map['matingDate']) 
          : null,
      notes: map['notes'],
    );
  }

  int get ageInDays => DateTime.now().difference(birthDate).inDays;
  int get ageInMonths => (ageInDays / 30).floor();
  
  DateTime? get kiddingDate => matingDate != null 
      ? matingDate!.add(Duration(days: 150)) 
      : null;
  
  bool get readyForSlaughter => ageInDays >= 180 || weight >= 25;
  
  int? get daysUntilDeworming {
    if (lastDeworming == null) return null;
    final nextDate = lastDeworming!.add(Duration(days: 30));
    final daysLeft = nextDate.difference(DateTime.now()).inDays;
    return daysLeft > 0 ? daysLeft : 0;
  }
  
  double get dailyFeedKg => (weight * 0.03);
}