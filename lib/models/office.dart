class Office {
  final String name;
  final String location;
  final String manager;
  final String password;

  Office({
    required this.name,
    required this.location,
    required this.manager,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'location': location,
    'manager': manager,
    'password': password,
  };

  factory Office.fromJson(Map<String, dynamic> json) => Office(
    name: json['name'],
    location: json['location'],
    manager: json['manager'],
    password: json['password'],
  );
}
