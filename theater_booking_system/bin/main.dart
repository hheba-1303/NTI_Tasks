import 'functions.dart';
void main() {
  print("Welcome To Our Theater");
  
  List<List<bool>> seats =
      List.generate(5, (int index) => List.filled(5, false));

  Map<List<int>, Map<String, String>> bookings = {};

  bool flag = true;
  while (flag) {
    displayOptions();
    int choice = userInput();
    switch (choice) {
      case 1:
        displaySeats(seats);
      case 2:
        newBook(seats, bookings.cast<List<int>, Map<String, String>>());
      case 3:
        displayBookings(bookings.cast<List<int>, Map<String, String>>());
      case 4:
        flag = false;
        print("See You Back");
      default:
        print("Invalid Option.");
    }
  }
}




