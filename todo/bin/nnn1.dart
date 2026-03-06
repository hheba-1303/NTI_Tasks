import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

var dio = Dio(BaseOptions(
    baseUrl: 'https://ntitodo-production-779a.up.railway.app/api/'));  

    String? validateNonEmpty(String input) {
  if (input.isNotEmpty) return input;
  return null;
}

T userInput<T>(T? Function(String) validator) {
  while (true) {
    String input = stdin.readLineSync() ?? "";
    T? result = validator(input);
    if (result != null) return result;
  }
}

void displayAuthMenu() {
  print('1. login');
  print('2. register');
  print('3. change password');
  print('4. exit');
}

void displayTasksMenu() {
  print('1. get tasks');
  print('2. add task');
  print('3. update task');
  print('4. delete task');
  print('5. exit');
}

class Task {
  String? createdAt;
  String? discription;
  int? id;
  String? imagePath;
  String? title;

  Task({this.createdAt, this.discription, this.id, this.imagePath, this.title});

  Task.fromJson(Map<String, dynamic> json) {
    createdAt = json['created_at'];
    discription = json['description'];
    id = json['id'];
    imagePath = json['image_path'];
    title = json['title'];
  }

  Map<String, dynamic> toJson() {
    return {
      'created_at': createdAt,
      'description': discription,
      'id': id,
      'image_path': imagePath,
      'title': title
    };
  }
}



class UserService {
  Future<Either<String, Map<String, dynamic>>> login() async {
    print("Enter username");
    String username = userInput(validateNonEmpty);
    print("Enter password");
    String password = userInput(validateNonEmpty);

    try {
      var loginResponse = await dio.post('login',
          data: FormData.fromMap({'username': username, 'password': password}));
      var successResponse = loginResponse.data as Map<String, dynamic>;
      return Right(successResponse);
    } catch (e) {
      if (e is DioException) {
        var errorResponse = e.response?.data as Map<String, dynamic>;
        return Left(errorResponse['message'] ?? 'Unknown error');
      } else {
        return Left('An Error occurred.\nTry again later');
      }
    }
  }

  Future<Either<String, String>> register() async {
    print("Enter username");
    String username = userInput(validateNonEmpty);
    print("Enter password");
    String password = userInput(validateNonEmpty);

    try {
      var registerResponse = await dio.post('register',
          data: FormData.fromMap({'username': username, 'password': password}));
      var successResponse = registerResponse.data as Map<String, dynamic>;
      return Right(successResponse['message'] ?? 'Registration successful');
    } catch (e) {
      if (e is DioException) {
        var errorResponse = e.response?.data as Map<String, dynamic>;
        return Left(errorResponse['message'] ?? 'Unknown error');
      } else {
        return Left('An Error occurred.\nTry again later');
      }
    }
  }

  Future<void> changePassword(String accessToken) async {
    print('Enter current password');
    String currentPassword = userInput(validateNonEmpty);
    print('Enter new password');
    String newPassword = userInput(validateNonEmpty);
    print('Confirm new password');
    String newPasswordConfirm = userInput(validateNonEmpty);

    try {
      var changePasswordResponse = await dio.post(
        'change_password',
        data: FormData.fromMap({
          'current_password': currentPassword,
          'new_password': newPassword,
          'new_password_confirm': newPasswordConfirm
        }),
        options: Options(
          headers: {'Authorization': 'Bearer $accessToken'},
        ),
      );
      var response = changePasswordResponse.data as Map<String, dynamic>;
      print(response['message'] ?? 'Password changed successfully');
    } catch (e) {
      if (e is DioException) {
        var errorResponse = e.response?.data as Map<String, dynamic>;
        print(errorResponse['message'] ?? 'Unknown error');
      } else {
        print(e.toString());
        print('An Error occurred.\nTry again later');
      }
    }
  }
}

class TaskService {
  Future<Either<String, List<Task>>> getTasks(String accessToken) async {
    try {
      var registerResponse = await dio.get('my_tasks',
          options: Options(headers: {'Authorization': 'Bearer $accessToken'}));
      var tasksResponse = registerResponse.data as Map<String, dynamic>;
      List<Task> tasks = [];
      for (var taskJson in tasksResponse['tasks']) {
        tasks.add(Task.fromJson(taskJson));
      }
      return Right(tasks);
    } catch (e) {
      if (e is DioException) {
        var errorResponse = e.response?.data as Map<String, dynamic>;
        return Left(errorResponse['message'] ?? 'Unknown error');
      } else {
        print(e.toString());
        return Left('An Error occurred.\nTry again later');
      }
    }
  }

  Future<Either<String, String>> addTask(String accessToken) async {
    print('Enter new task title');
    String newTitle = userInput(validateNonEmpty);
    print('Enter new task description');
    String newDescription = userInput(validateNonEmpty);
    Task newTask = Task(title: newTitle, discription: newDescription);

    try {
      var addResponse = await dio.post('new_task',
          data: FormData.fromMap(newTask.toJson()),
          options: Options(headers: {'Authorization': 'Bearer $accessToken'}));
      var response = addResponse.data as Map<String, dynamic>;
      return Right(response['message'] ?? 'Task added successfully');
    } catch (e) {
      if (e is DioException) {
        var errorResponse = e.response?.data as Map<String, dynamic>;
        return Left(errorResponse['message'] ?? 'Unknown error');
      } else {
        print(e.toString());
        return Left('An Error occurred.\nTry again later');
      }
    }
  }

  Future<Either<String, Map<String, dynamic>>> updateTask(String accessToken) async {
    print('Enter task id');
    int taskId = userInput((String input) {
      int? choice = int.tryParse(input);
      if (choice != null) {
        if (choice > 0) return choice;
      }
      return null;
    });
    print('Enter title to update');
    String newTitle = userInput(validateNonEmpty);
    print('Enter new description to update');
    String newDescription = userInput(validateNonEmpty);

    try {
      var updateResponse = await dio.put('tasks/$taskId',
          data: FormData.fromMap({'title': newTitle, 'description': newDescription}),
          options: Options(headers: {'Authorization': 'Bearer $accessToken'}));
      return Right(updateResponse.data as Map<String, dynamic>);
    } catch (e) {
      if (e is DioException) {
        var errorResponse = e.response?.data as Map<String, dynamic>;
        return Left(errorResponse['message'] ?? 'Unknown error');
      } else {
        print(e.toString());
        return Left('An Error occurred.\nTry again later');
      }
    }
  }

  Future<Either<String, String>> deleteTask(String accessToken) async {
    print('Enter task id to delete');
    int taskId = userInput((String input) {
      int? choice = int.tryParse(input);
      if (choice != null) {
        if (choice > 0) return choice;
      }
      return null;
    });
    try {
      var deletetasksResponse = await dio.delete(
        'tasks/$taskId',
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      var tasksResponse = deletetasksResponse.data as Map<String, dynamic>;
      return Right(tasksResponse['message'] ?? 'Task deleted successfully');
    } catch (e) {
      if (e is DioException) {
        var errorResponse = e.response?.data as Map<String, dynamic>;
        return Left(errorResponse['message'] ?? 'Unknown error');
      } else {
        print(e.toString());
        return Left('An Error occurred.\nTry again later');
      }
    }
  }
}



Future<Map<String, dynamic>> auth() async {
  Map<String, dynamic> userData = {};
  UserService userService = UserService();

  while (true) {
    displayAuthMenu();
    int authChoice = userInput((String input) {
      int? choice = int.tryParse(input);
      if (choice != null && choice >= 1 && choice <= 4) return choice;
      return null;
    });

    if (authChoice == 1) {
      var result = await userService.login();
      bool loggedInFlag = false;
      result.fold((String errorMsg) {
        print("Login Failed: $errorMsg");
      }, (Map<String, dynamic> userResponse) {
        loggedInFlag = true;
        userData = userResponse;
      });
      if (loggedInFlag) {
        print("Login successful");
        break;
      }
    } else if (authChoice == 2) {
      var result = await userService.register();
      result.fold((String errorMsg) {
        print("Registration Failed: $errorMsg");
      }, (String successMsg) {
        print(successMsg);
      });
    } else if (authChoice == 3) {
      print('you must login to change password');
      var result = await userService.login();
      bool loggedInFlag = false;
      result.fold((String errorMsg) {
        print("Login Failed: $errorMsg");
      }, (Map<String, dynamic> userResponse) {
        loggedInFlag = true;
        userData = userResponse;
      });
      if (loggedInFlag) {
        print("Login successful");
        await userService.changePassword(userData['access_token']);
      }
    } else if (authChoice == 4) {
      print("See you later!");
      exit(0);
    }
  }
  return userData;
}

void main() async {
  Map<String, dynamic> userData = await auth();
  print(userData.toString());

  TaskService taskService = TaskService();

  while (true) {
    displayTasksMenu();
    int mainChoice = userInput((String input) {
      int? choice = int.tryParse(input);
       if (choice != null) {
        if (choice >= 1 && choice <= 5) {
          return choice;
        }
      }
      return null;
    });

    if (mainChoice == 1) {
      var tasksResponse = await taskService.getTasks(userData['access_token']);
      tasksResponse.fold((String errorMsg) {
        print("Failed to fetch tasks: $errorMsg");
      }, (List<Task> tasks) {
        for (var task in tasks) {
          print(task.id);
          print(task.title);
          print(task.discription);
          print(task.imagePath);
          print(task.createdAt);
          print('----------------');
        }
      });
    } else if (mainChoice == 2) {
      var addTaskResponse = await taskService.addTask(userData['access_token']);
      addTaskResponse.fold((String errorMsg) {
        print("Failed to add task: $errorMsg");
      }, (String successMsg) {
        print(successMsg);
      });
    } else if (mainChoice == 3) {
      var updateTaskResponse = await taskService.updateTask(userData['access_token']);
      updateTaskResponse.fold((String errorMsg) {
        print("Failed to update task: $errorMsg");
      }, (Map<String, dynamic> updatedTask) {
        print(updatedTask.toString());
      });
    } else if (mainChoice == 4) {
      var deleteTaskResponse = await taskService.deleteTask(userData['access_token']);
      deleteTaskResponse.fold((String errorMsg) {
        print("Failed to delete task: $errorMsg");
      }, (String successMsg) => print(successMsg));
    } else if (mainChoice == 5) {
      print("See you later!");
      exit(0);
    }
  }
}