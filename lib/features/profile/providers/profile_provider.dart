import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/profile_data.dart';

final profileProvider = AsyncNotifierProvider<ProfileNotifier, ProfileData>(ProfileNotifier.new);

class ProfileNotifier extends AsyncNotifier<ProfileData> {
  static const _key = 'profile_data';

  @override
  Future<ProfileData> build() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const ProfileData();
    try {
      return ProfileData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const ProfileData();
    }
  }

  Future<void> save(ProfileData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(data.toJson()));
    state = AsyncData(data);
  }

  Future<void> updateName(String name) async {
    final data = (state.valueOrNull ?? const ProfileData()).copyWith(name: name);
    await save(data);
  }

  Future<void> updateChurch(String church) async {
    final data = (state.valueOrNull ?? const ProfileData()).copyWith(church: church);
    await save(data);
  }

  Future<void> updateYearsPlaying(String years) async {
    final data = (state.valueOrNull ?? const ProfileData()).copyWith(yearsPlaying: years);
    await save(data);
  }

  Future<void> updateBio(String bio) async {
    final data = (state.valueOrNull ?? const ProfileData()).copyWith(bio: bio);
    await save(data);
  }

  Future<void> updateVocalRange(String vocalRange) async {
    final data = (state.valueOrNull ?? const ProfileData()).copyWith(vocalRange: vocalRange);
    await save(data);
  }

  Future<void> updateExperienceLevel(String level) async {
    final data = (state.valueOrNull ?? const ProfileData()).copyWith(experienceLevel: level);
    await save(data);
  }

  Future<void> toggleInstrument(String instrument) async {
    final current = state.valueOrNull ?? const ProfileData();
    final list = List<String>.from(current.instruments);
    if (list.contains(instrument)) {
      list.remove(instrument);
    } else {
      list.add(instrument);
    }
    await save(current.copyWith(instruments: list));
  }

  Future<void> toggleRole(String role) async {
    final current = state.valueOrNull ?? const ProfileData();
    final list = List<String>.from(current.roles);
    if (list.contains(role)) {
      list.remove(role);
    } else {
      list.add(role);
    }
    await save(current.copyWith(roles: list));
  }

  Future<void> toggleGenre(String genre) async {
    final current = state.valueOrNull ?? const ProfileData();
    final list = List<String>.from(current.genres);
    if (list.contains(genre)) {
      list.remove(genre);
    } else {
      list.add(genre);
    }
    await save(current.copyWith(genres: list));
  }
}
