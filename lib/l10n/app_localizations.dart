import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// Frase corta de bienvenida en la pantalla inicial.
  ///
  /// In es, this message translates to:
  /// **'Entrena con tu gimnasio, a tu ritmo.'**
  String get appTagline;

  /// No description provided for @startupBody.
  ///
  /// In es, this message translates to:
  /// **'La base visual ya esta lista. Las pantallas de socios y administradores se agregaran en los siguientes pasos.'**
  String get startupBody;

  /// No description provided for @themeModeLabel.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get themeModeLabel;

  /// No description provided for @themeModeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeModeDark;

  /// No description provided for @themeModeSystemHint.
  ///
  /// In es, this message translates to:
  /// **'Sigue el tema del dispositivo'**
  String get themeModeSystemHint;

  /// No description provided for @designGalleryTitle.
  ///
  /// In es, this message translates to:
  /// **'Galeria de diseno'**
  String get designGalleryTitle;

  /// No description provided for @designGallerySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Componentes base en tema claro y oscuro.'**
  String get designGallerySubtitle;

  /// No description provided for @designSectionBrand.
  ///
  /// In es, this message translates to:
  /// **'Marca'**
  String get designSectionBrand;

  /// No description provided for @designSectionButtons.
  ///
  /// In es, this message translates to:
  /// **'Botones'**
  String get designSectionButtons;

  /// No description provided for @designSectionFields.
  ///
  /// In es, this message translates to:
  /// **'Campos'**
  String get designSectionFields;

  /// No description provided for @designSectionCards.
  ///
  /// In es, this message translates to:
  /// **'Tarjetas y niveles'**
  String get designSectionCards;

  /// No description provided for @designSectionFeedback.
  ///
  /// In es, this message translates to:
  /// **'Estados'**
  String get designSectionFeedback;

  /// No description provided for @designSectionNavigation.
  ///
  /// In es, this message translates to:
  /// **'Navegacion'**
  String get designSectionNavigation;

  /// No description provided for @designSectionTheme.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get designSectionTheme;

  /// No description provided for @primaryAction.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get primaryAction;

  /// No description provided for @secondaryAction.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get secondaryAction;

  /// No description provided for @emailLabel.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el correo con el que te registro el gimnasio'**
  String get emailHint;

  /// No description provided for @emailHelper.
  ///
  /// In es, this message translates to:
  /// **'Usa el correo que te asigno tu gimnasio.'**
  String get emailHelper;

  /// No description provided for @emailError.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un correo valido.'**
  String get emailError;

  /// No description provided for @passwordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contrasena'**
  String get passwordLabel;

  /// No description provided for @passwordHelper.
  ///
  /// In es, this message translates to:
  /// **'Minimo 8 caracteres.'**
  String get passwordHelper;

  /// No description provided for @showPassword.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contrasena'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contrasena'**
  String get hidePassword;

  /// No description provided for @sampleCardTitle.
  ///
  /// In es, this message translates to:
  /// **'Rutina de tren superior'**
  String get sampleCardTitle;

  /// No description provided for @sampleCardBody.
  ///
  /// In es, this message translates to:
  /// **'Calentamiento, fuerza y vuelta a la calma. Pensada para 45 minutos.'**
  String get sampleCardBody;

  /// No description provided for @levelBeginner.
  ///
  /// In es, this message translates to:
  /// **'Principiante'**
  String get levelBeginner;

  /// No description provided for @levelIntermediate.
  ///
  /// In es, this message translates to:
  /// **'Intermedio'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In es, this message translates to:
  /// **'Avanzado'**
  String get levelAdvanced;

  /// No description provided for @emptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavia no hay rutinas'**
  String get emptyTitle;

  /// No description provided for @emptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Cuando tu gimnasio publique rutinas, apareceran aqui.'**
  String get emptyMessage;

  /// No description provided for @emptyAction.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get emptyAction;

  /// No description provided for @errorTitle.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar la informacion'**
  String get errorTitle;

  /// No description provided for @errorMessage.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu conexion e intentalo de nuevo.'**
  String get errorMessage;

  /// No description provided for @retryAction.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retryAction;

  /// No description provided for @loadingLabel.
  ///
  /// In es, this message translates to:
  /// **'Cargando contenido'**
  String get loadingLabel;

  /// No description provided for @sectionAction.
  ///
  /// In es, this message translates to:
  /// **'Ver todo'**
  String get sectionAction;

  /// No description provided for @navHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHome;

  /// No description provided for @navRoutines.
  ///
  /// In es, this message translates to:
  /// **'Rutinas'**
  String get navRoutines;

  /// No description provided for @navMeetups.
  ///
  /// In es, this message translates to:
  /// **'Quedadas'**
  String get navMeetups;

  /// No description provided for @navProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get navProfile;

  /// No description provided for @themePreviewLight.
  ///
  /// In es, this message translates to:
  /// **'Tema claro'**
  String get themePreviewLight;

  /// No description provided for @themePreviewDark.
  ///
  /// In es, this message translates to:
  /// **'Tema oscuro'**
  String get themePreviewDark;

  /// No description provided for @disabledLabel.
  ///
  /// In es, this message translates to:
  /// **'Deshabilitado'**
  String get disabledLabel;

  /// No description provided for @loadingButton.
  ///
  /// In es, this message translates to:
  /// **'Guardando'**
  String get loadingButton;

  /// No description provided for @loginTitle.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesion'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Usa el correo con el que te registro tu gimnasio.'**
  String get loginSubtitle;

  /// No description provided for @loginAction.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get loginAction;

  /// No description provided for @forgotPasswordAction.
  ///
  /// In es, this message translates to:
  /// **'Olvide mi contrasena'**
  String get forgotPasswordAction;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In es, this message translates to:
  /// **'Recuperar contrasena'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordBody.
  ///
  /// In es, this message translates to:
  /// **'Te enviaremos un enlace si el correo esta registrado. Por seguridad no confirmamos si existe.'**
  String get forgotPasswordBody;

  /// No description provided for @sendResetAction.
  ///
  /// In es, this message translates to:
  /// **'Enviar enlace'**
  String get sendResetAction;

  /// No description provided for @backToLoginAction.
  ///
  /// In es, this message translates to:
  /// **'Volver al inicio de sesion'**
  String get backToLoginAction;

  /// No description provided for @createPasswordTitle.
  ///
  /// In es, this message translates to:
  /// **'Crea tu contrasena'**
  String get createPasswordTitle;

  /// No description provided for @createPasswordBody.
  ///
  /// In es, this message translates to:
  /// **'Es tu primer ingreso. Elige una contrasena nueva antes de continuar.'**
  String get createPasswordBody;

  /// No description provided for @newPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Nueva contrasena'**
  String get newPasswordLabel;

  /// No description provided for @newPasswordHelper.
  ///
  /// In es, this message translates to:
  /// **'Minimo 10 caracteres, con una mezcla razonable.'**
  String get newPasswordHelper;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contrasena'**
  String get confirmPasswordLabel;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contrasena actual'**
  String get currentPasswordLabel;

  /// No description provided for @savePasswordAction.
  ///
  /// In es, this message translates to:
  /// **'Guardar contrasena'**
  String get savePasswordAction;

  /// No description provided for @passwordStrengthEmpty.
  ///
  /// In es, this message translates to:
  /// **'Escribe una contrasena'**
  String get passwordStrengthEmpty;

  /// No description provided for @passwordStrengthWeak.
  ///
  /// In es, this message translates to:
  /// **'Fortaleza: debil'**
  String get passwordStrengthWeak;

  /// No description provided for @passwordStrengthMedium.
  ///
  /// In es, this message translates to:
  /// **'Fortaleza: media'**
  String get passwordStrengthMedium;

  /// No description provided for @passwordStrengthStrong.
  ///
  /// In es, this message translates to:
  /// **'Fortaleza: fuerte'**
  String get passwordStrengthStrong;

  /// No description provided for @gymSelectorTitle.
  ///
  /// In es, this message translates to:
  /// **'En cual quieres entrar?'**
  String get gymSelectorTitle;

  /// No description provided for @noGymTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin gimnasio activo'**
  String get noGymTitle;

  /// No description provided for @noGymMessage.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta no tiene una membresia activa. Pide ayuda en recepcion.'**
  String get noGymMessage;

  /// No description provided for @roleAdmin.
  ///
  /// In es, this message translates to:
  /// **'Administrador'**
  String get roleAdmin;

  /// No description provided for @roleMember.
  ///
  /// In es, this message translates to:
  /// **'Socio'**
  String get roleMember;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In es, this message translates to:
  /// **'Restablecer contrasena'**
  String get resetPasswordTitle;

  /// No description provided for @changePasswordTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar contrasena'**
  String get changePasswordTitle;

  /// No description provided for @signOutAction.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesion'**
  String get signOutAction;

  /// No description provided for @memberHomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu espacio de entrenamiento'**
  String get memberHomeTitle;

  /// No description provided for @memberHomeBody.
  ///
  /// In es, this message translates to:
  /// **'Pronto vas a registrar entrenamientos, ver rutinas y unirte a quedadas.'**
  String get memberHomeBody;

  /// No description provided for @createMemberAction.
  ///
  /// In es, this message translates to:
  /// **'Dar de alta socio'**
  String get createMemberAction;

  /// No description provided for @createMemberTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo socio'**
  String get createMemberTitle;

  /// No description provided for @displayNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre visible'**
  String get displayNameLabel;

  /// No description provided for @initialPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contrasena inicial (opcional)'**
  String get initialPasswordLabel;

  /// No description provided for @initialPasswordHelper.
  ///
  /// In es, this message translates to:
  /// **'Si la dejas vacia, la app genera una segura.'**
  String get initialPasswordHelper;

  /// No description provided for @initialPasswordOnce.
  ///
  /// In es, this message translates to:
  /// **'Entrega esta contrasena una sola vez. No se volvera a mostrar.'**
  String get initialPasswordOnce;

  /// No description provided for @noMembersTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavia no hay socios'**
  String get noMembersTitle;

  /// No description provided for @noMembersMessage.
  ///
  /// In es, this message translates to:
  /// **'Cuando des de alta a alguien, aparecera en esta lista.'**
  String get noMembersMessage;

  /// No description provided for @backAction.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get backAction;

  /// No description provided for @routineSearchLabel.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get routineSearchLabel;

  /// No description provided for @routineSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Titulo, objetivo o descripcion'**
  String get routineSearchHint;

  /// No description provided for @filterAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get filterAll;

  /// No description provided for @filterAllGoals.
  ///
  /// In es, this message translates to:
  /// **'Todos los objetivos'**
  String get filterAllGoals;

  /// No description provided for @filterAllDurations.
  ///
  /// In es, this message translates to:
  /// **'Cualquier duracion'**
  String get filterAllDurations;

  /// No description provided for @durationUpTo40.
  ///
  /// In es, this message translates to:
  /// **'Hasta 40 min'**
  String get durationUpTo40;

  /// No description provided for @duration41to50.
  ///
  /// In es, this message translates to:
  /// **'41 a 50 min'**
  String get duration41to50;

  /// No description provided for @duration51to60.
  ///
  /// In es, this message translates to:
  /// **'51 a 60 min'**
  String get duration51to60;

  /// No description provided for @durationOver60.
  ///
  /// In es, this message translates to:
  /// **'Mas de 60 min'**
  String get durationOver60;

  /// No description provided for @goalStrength.
  ///
  /// In es, this message translates to:
  /// **'Fuerza'**
  String get goalStrength;

  /// No description provided for @goalHypertrophy.
  ///
  /// In es, this message translates to:
  /// **'Hipertrofia'**
  String get goalHypertrophy;

  /// No description provided for @goalEndurance.
  ///
  /// In es, this message translates to:
  /// **'Resistencia'**
  String get goalEndurance;

  /// No description provided for @goalFatLoss.
  ///
  /// In es, this message translates to:
  /// **'Perdida de grasa'**
  String get goalFatLoss;

  /// No description provided for @routineMinutes.
  ///
  /// In es, this message translates to:
  /// **'{minutes} min'**
  String routineMinutes(int minutes);

  /// No description provided for @routineExerciseCount.
  ///
  /// In es, this message translates to:
  /// **'{count} ejercicios'**
  String routineExerciseCount(int count);

  /// No description provided for @routineFilterEmpty.
  ///
  /// In es, this message translates to:
  /// **'Ninguna rutina coincide con esos filtros.'**
  String get routineFilterEmpty;

  /// No description provided for @routineDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Rutina'**
  String get routineDetailTitle;

  /// No description provided for @routineTitleLabel.
  ///
  /// In es, this message translates to:
  /// **'Titulo'**
  String get routineTitleLabel;

  /// No description provided for @routineDescriptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Descripcion'**
  String get routineDescriptionLabel;

  /// No description provided for @routineExerciseMeta.
  ///
  /// In es, this message translates to:
  /// **'{sets} series · {reps} reps · {rest}s descanso'**
  String routineExerciseMeta(int sets, int reps, int rest);

  /// No description provided for @startWorkoutAction.
  ///
  /// In es, this message translates to:
  /// **'Empezar entrenamiento'**
  String get startWorkoutAction;

  /// No description provided for @saveAsMineAction.
  ///
  /// In es, this message translates to:
  /// **'Guardar como mi rutina'**
  String get saveAsMineAction;

  /// No description provided for @editRoutineAction.
  ///
  /// In es, this message translates to:
  /// **'Editar mi rutina'**
  String get editRoutineAction;

  /// No description provided for @saveRoutineAction.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get saveRoutineAction;

  /// No description provided for @workoutStarted.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento iniciado.'**
  String get workoutStarted;

  /// No description provided for @routineSaved.
  ///
  /// In es, this message translates to:
  /// **'Tu rutina se actualizo.'**
  String get routineSaved;

  /// No description provided for @exerciseDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio'**
  String get exerciseDetailTitle;

  /// No description provided for @exerciseMuscleLabel.
  ///
  /// In es, this message translates to:
  /// **'Musculo'**
  String get exerciseMuscleLabel;

  /// No description provided for @exerciseEquipmentLabel.
  ///
  /// In es, this message translates to:
  /// **'Equipo'**
  String get exerciseEquipmentLabel;

  /// No description provided for @exerciseNoEquipment.
  ///
  /// In es, this message translates to:
  /// **'Sin equipo'**
  String get exerciseNoEquipment;

  /// No description provided for @exerciseVideoLabel.
  ///
  /// In es, this message translates to:
  /// **'Video'**
  String get exerciseVideoLabel;

  /// No description provided for @exerciseNoMedia.
  ///
  /// In es, this message translates to:
  /// **'Este ejercicio no tiene video ni imagen.'**
  String get exerciseNoMedia;

  /// No description provided for @exerciseMediaError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos mostrar la imagen.'**
  String get exerciseMediaError;

  /// No description provided for @decreaseSets.
  ///
  /// In es, this message translates to:
  /// **'Quitar una serie'**
  String get decreaseSets;

  /// No description provided for @increaseSets.
  ///
  /// In es, this message translates to:
  /// **'Agregar una serie'**
  String get increaseSets;

  /// No description provided for @myLevelLabel.
  ///
  /// In es, this message translates to:
  /// **'Mi nivel'**
  String get myLevelLabel;

  /// No description provided for @myLevelHelper.
  ///
  /// In es, this message translates to:
  /// **'Usamos tu nivel para ordenar las rutinas del gimnasio.'**
  String get myLevelHelper;

  /// No description provided for @myLevelUnset.
  ///
  /// In es, this message translates to:
  /// **'Sin definir'**
  String get myLevelUnset;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
