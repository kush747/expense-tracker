import 'package:hive/hive.dart';

import '../models/user_model.dart';

class AuthService{
  final Box<UserModel> usersBox = Hive.box<UserModel>('usersBox');

  bool signup(String username, String email, String password) {
    final existingUser = usersBox.values.firstWhere(
      (user) => user.email == email,
      orElse: () => UserModel(username: '', email: '', password: '')
    );
    if(existingUser.email.isNotEmpty){
      return false;

    }
    final newUser = UserModel(username: username, email: email, password: password);
    usersBox.add(newUser);
    return true;
  }

  UserModel? login(String email, String password) {
    try{
      final user = usersBox.values.firstWhere(
          (user) => user.email ==email && user.password == password);
      return user;
    }catch(e) {
      return null;
    }

  }

}