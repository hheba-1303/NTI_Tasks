// booked => true
// empty => false

import 'dart:io';

void displayOptions() {
  print("Please Choose An Option:");
  print("1. Display Seats");
  print("2. Book a Seat");
  print("3. Display Bookings");
  print("4. Exit");
}

int userInput() {
  return int.parse(stdin.readLineSync()!);
}

void displaySeats(List<List<bool>> seats) {
  print('Seats Status:');
  for (int b = 0; b < 5; b++) {
    for (int e = 0; e < 5; e++) {
        stdout.write(seats[b][e] ? 'B ' : 'E ');
      
    }
  }
  print(' ');
}

void newBook(
    List<List<bool>> seats, Map<List<int>, Map<String, String>> bookings) {
  print('Please Enter Row Number (1-5):');
  int row = userInput() - 1;
  print('Please Enter Seat Number (1-5):');
  int seat = userInput() - 1;
  if (row >= 1 && row <= 5 && seat >= 1 && seat <= 5) {
    if (!seats[row][seat]) {
      print('Please Enter Your Name:');
      String name = stdin.readLineSync()!;
      print('Please Enter Your Phone Number:');
      String phone = stdin.readLineSync()!;
      bookings[[row, seat]] = {'name': name, 'phone': phone};
      seats[row][seat] = true;
      print('Seat Booked Successfully!');
    } else if (seats[row][seat]) {
      print('Sorry, This Seat is Already Booked.');
    }
  } else {
    print('Invalid Row or Seat Number. Please Try Again.');
  }
}

void displayBookings(Map<List<int>, Map<String, String>> booking) {
  if (booking.isEmpty) {
    print('No Bookings Yet.');
  } else {
    print('Current Bookings:');
    booking.forEach((key, value) {
      print(
          'Row: ${key[0]}, Seat: ${key[1]}, Name: ${value['name']}, Phone: ${value['phone']}');
    });
  }
}
