class User {
  final String name, email, phone, password, role;
  User(this.name, this.email, this.phone, this.password, this.role);
}

class Doctor {
  final String id, name, dept, nationalId, address, cv;
  final int fee;
  Doctor(this.id, this.name, this.dept, this.nationalId, this.address, this.cv, this.fee);
}

class Patient {
  final String id, name, age, nationalId, address, condition, history, plan;
  String? doctorId;
  bool cured = false;
  Patient(this.id, this.name, this.age, this.nationalId, this.address, this.condition,
      this.history, this.plan, this.doctorId);
}

class Device {
  final String name, specs;
  final int price;
  bool available;
  Device(this.name, this.specs, this.price, {this.available = true});
}

class Booking {
  final String resource, patient, dept;
  final DateTime start;
  final int price;
  Booking(this.resource, this.patient, this.dept, this.start, this.price);
}
