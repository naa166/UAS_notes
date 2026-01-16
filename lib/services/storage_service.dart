import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/note_model.dart';

class StorageService {
  static const String _userKey = 'registered_users';
  static const String _loggedInKey = 'logged_in_user';

  // Simpan user baru (untuk register)
  Future<bool> saveUser(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> users = prefs.getStringList(_userKey) ?? [];
    
    // Cek apakah username sudah ada
    for (String userJson in users) {
      Map<String, dynamic> user = json.decode(userJson);
      if (user['username'] == username) {
        return false; // Username sudah terdaftar
      }
    }
    
    Map<String, dynamic> newUser = {
      'username': username,
      'password': password,
    };
    users.add(json.encode(newUser));
    return await prefs.setStringList(_userKey, users);
  }

  // Validasi login
  Future<bool> validateLogin(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> users = prefs.getStringList(_userKey) ?? [];
    
    for (String userJson in users) {
      Map<String, dynamic> user = json.decode(userJson);
      if (user['username'] == username && user['password'] == password) {
        // Simpan status login
        await prefs.setString(_loggedInKey, username);
        return true;
      }
    }
    return false;
  }

  // Cek apakah user sudah login
  Future<String?> getLoggedInUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_loggedInKey);
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_loggedInKey);
  }

  // Get notes untuk user tertentu
  Future<List<Note>> getNotes(String username) async {
    final prefs = await SharedPreferences.getInstance();
    String key = 'notes_$username';
    List<String> notesJson = prefs.getStringList(key) ?? [];
    
    return notesJson.map((noteStr) {
      return Note.fromJson(json.decode(noteStr));
    }).toList();
  }

  // Save notes
  Future<void> saveNotes(String username, List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();
    String key = 'notes_$username';
    List<String> notesJson = notes.map((note) {
      return json.encode(note.toJson());
    }).toList();
    
    await prefs.setStringList(key, notesJson);
  }
}