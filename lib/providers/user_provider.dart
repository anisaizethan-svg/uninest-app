import 'package:flutter/foundation.dart';

import '../models/user_model.dart';

class UserProvider extends ChangeNotifier {
  UserProvider(this._currentUser);

  UserModel _currentUser;

  UserModel get currentUser => _currentUser;

  void setCurrentUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  void updateProfile(UserModel updatedUser) => setCurrentUser(updatedUser);
}
