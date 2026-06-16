import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Available app fonts
enum AppFont { roboto, serif, monospace, cursive }

// Events
abstract class ProfileEvent extends Equatable {
  @override List<Object?> get props => [];
}
class LoadProfile extends ProfileEvent {}
class ChangeFont extends ProfileEvent {
  final AppFont font;
  ChangeFont(this.font);
  @override List<Object?> get props => [font];
}
class ToggleHolidayCountry extends ProfileEvent {
  final String countryCode;
  ToggleHolidayCountry(this.countryCode);
  @override List<Object?> get props => [countryCode];
}
class UpdateUserName extends ProfileEvent {
  final String name;
  UpdateUserName(this.name);
  @override List<Object?> get props => [name];
}

// State
class ProfileState extends Equatable {
  final AppFont font;
  final Set<String> enabledHolidayCountries;
  final String userName;

  const ProfileState({
    this.font = AppFont.roboto,
    this.enabledHolidayCountries = const {'DE'},
    this.userName = 'Michael',
  });

  ProfileState copyWith({AppFont? font, Set<String>? enabledHolidayCountries, String? userName}) {
    return ProfileState(
      font: font ?? this.font,
      enabledHolidayCountries: enabledHolidayCountries ?? this.enabledHolidayCountries,
      userName: userName ?? this.userName,
    );
  }

  @override List<Object?> get props => [font, enabledHolidayCountries, userName];
}

// BLoC
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  static const _fontKey = 'app_font';
  static const _countriesKey = 'holiday_countries';
  static const _nameKey = 'user_name';

  ProfileBloc() : super(const ProfileState()) {
    on<LoadProfile>(_onLoad);
    on<ChangeFont>(_onChangeFont);
    on<ToggleHolidayCountry>(_onToggleCountry);
    on<UpdateUserName>(_onUpdateName);
  }

  Future<void> _onLoad(LoadProfile event, Emitter<ProfileState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final fontIdx = prefs.getInt(_fontKey) ?? 0;
    final countriesJson = prefs.getString(_countriesKey);
    final name = prefs.getString(_nameKey) ?? 'Michael';
    final countries = countriesJson != null
        ? Set<String>.from(jsonDecode(countriesJson) as List)
        : {'DE'};
    emit(state.copyWith(
      font: AppFont.values[fontIdx],
      enabledHolidayCountries: countries,
      userName: name,
    ));
  }

  Future<void> _onChangeFont(ChangeFont event, Emitter<ProfileState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_fontKey, event.font.index);
    emit(state.copyWith(font: event.font));
  }

  Future<void> _onToggleCountry(ToggleHolidayCountry event, Emitter<ProfileState> emit) async {
    final current = Set<String>.from(state.enabledHolidayCountries);
    if (current.contains(event.countryCode)) {
      current.remove(event.countryCode);
    } else {
      current.add(event.countryCode);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_countriesKey, jsonEncode(current.toList()));
    emit(state.copyWith(enabledHolidayCountries: current));
  }

  Future<void> _onUpdateName(UpdateUserName event, Emitter<ProfileState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, event.name);
    emit(state.copyWith(userName: event.name));
  }
}
