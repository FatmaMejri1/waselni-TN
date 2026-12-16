// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Waselni';

  @override
  String get login => 'Connexion';

  @override
  String get loginRequired =>
      'Veuillez vous connecter pour effectuer cette action.';

  @override
  String get signup => 'Créer un compte';

  @override
  String get email => 'Adresse e-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get logout => 'Déconnexion';

  @override
  String get home => 'Accueil';

  @override
  String get chooseLanguage => 'Choisir la langue';

  @override
  String get english => 'Anglais';

  @override
  String get french => 'Français';

  @override
  String get arabic => 'Arabe';

  @override
  String get notifications => 'Notifications';

  @override
  String get account => 'Compte';

  @override
  String get signingOut => 'Déconnexion en cours...';

  @override
  String get signOutError => 'Impossible de se déconnecter. Réessayez.';

  @override
  String get schedules => 'Horaires';

  @override
  String get transportSchedules => 'Horaires des transports';

  @override
  String get scheduleDescription =>
      'Les horaires des bus, du métro, des trains et du TGM apparaîtront ici.';

  @override
  String get favorites => 'Favoris';

  @override
  String get yourFavorites => 'Vos favoris';

  @override
  String get favoritesDescription =>
      'Vos itinéraires et lignes de transport enregistrés apparaîtront ici.';

  @override
  String get accountInformation => 'Informations du compte';

  @override
  String welcome(String name) {
    return 'Bienvenue, $name !';
  }

  @override
  String get traveler => 'voyageur';

  @override
  String get journeyStarts => 'Votre voyage commence ici.';

  @override
  String get travelSmarter => 'Voyagez plus intelligemment';

  @override
  String get travelDescription =>
      'Trouvez des informations sur les transports et aidez les autres voyageurs.';

  @override
  String get transport => 'Transports';

  @override
  String get bus => 'Bus';

  @override
  String get metro => 'Métro';

  @override
  String get train => 'Train';

  @override
  String get tgm => 'TGM';

  @override
  String get community => 'Communauté';

  @override
  String get reportProblem => 'Signaler un problème';

  @override
  String get reportDescription =>
      'Signalez les retards, l\'affluence ou les interruptions.';

  @override
  String get transportUpdates => 'Actualités des transports';

  @override
  String get updatesDescription => 'Restez informé de vos trajets.';

  @override
  String get sectionUnavailable =>
      'Cette section n\'est pas encore connectée aux données de transport.';

  @override
  String comingSoon(String feature) {
    return '$feature sera disponible dans une prochaine mise à jour.';
  }

  @override
  String get busSchedules => 'Horaires des bus';

  @override
  String get metroSchedules => 'Horaires du métro';

  @override
  String get trainSchedules => 'Horaires des trains';

  @override
  String get tgmSchedules => 'Horaires du TGM';

  @override
  String get communityReports => 'Signalements de la communauté';

  @override
  String get noSchedulesAvailable => 'Aucun horaire disponible pour le moment.';

  @override
  String get scheduleLoadError =>
      'Impossible de charger les horaires. Veuillez réessayer.';

  @override
  String get reportLoadError =>
      'Impossible de charger les incidents. Veuillez réessayer.';

  @override
  String get departureTime => 'Heure de départ';

  @override
  String get operatingDays => 'Jours de circulation';

  @override
  String get monday => 'Lundi';

  @override
  String get tuesday => 'Mardi';

  @override
  String get wednesday => 'Mercredi';

  @override
  String get thursday => 'Jeudi';

  @override
  String get friday => 'Vendredi';

  @override
  String get saturday => 'Samedi';

  @override
  String get sunday => 'Dimanche';

  @override
  String get officialSchedule => 'Horaire officiel';

  @override
  String get submitSchedule => 'Proposer un horaire';

  @override
  String get selectLine => 'Sélectionnez une ligne de transport';

  @override
  String get noActiveLines => 'Aucune ligne de transport active disponible.';

  @override
  String get selectDepartureTime => 'Choisissez l\'heure de départ';

  @override
  String get selectAtLeastOneDay =>
      'Sélectionnez au moins un jour de circulation.';

  @override
  String get scheduleSubmitted =>
      'Votre proposition d\'horaire a été envoyée avec succès.';

  @override
  String get scheduleSubmitError =>
      'Impossible d\'envoyer votre proposition. Veuillez réessayer.';

  @override
  String get transportLines => 'Lignes de transport';

  @override
  String get noLinesAvailable => 'Aucune ligne de transport disponible.';

  @override
  String get linesLoadError =>
      'Impossible de charger les lignes. Veuillez réessayer.';

  @override
  String get retry => 'Réessayer';

  @override
  String stationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stations',
      one: '1 station',
      zero: 'Aucune station',
    );
    return '$_temp0';
  }

  @override
  String get transportStations => 'Stations de transport';

  @override
  String get noStationsAvailable => 'Aucune station disponible.';

  @override
  String get stationsLoadError =>
      'Impossible de charger les stations. Veuillez réessayer.';

  @override
  String get coordinates => 'Coordonnées';

  @override
  String get lineDetails => 'Détails de la ligne';

  @override
  String get stationDetails => 'Détails de la station';

  @override
  String get stationsOnLine => 'Stations desservies';

  @override
  String get noStationsOnLine => 'Aucune station associée à cette ligne.';

  @override
  String get linesServingStation => 'Lignes desservant cette station';

  @override
  String get noLinesServingStation => 'Aucune ligne ne dessert cette station.';

  @override
  String get activeStatus => 'Active';

  @override
  String get inactiveStatus => 'Inactive';

  @override
  String get noFavorites => 'Aucun favori pour le moment.';

  @override
  String get favoriteLines => 'Lignes favorites';

  @override
  String get favoriteStations => 'Stations favorites';

  @override
  String get addedToFavorites => 'Ajouté aux favoris';

  @override
  String get removedFromFavorites => 'Retiré des favoris';

  @override
  String get profile => 'Profil';

  @override
  String get editName => 'Modifier le nom';

  @override
  String get chooseAvatar => 'Choisir un avatar';

  @override
  String get nameUpdated => 'Nom mis à jour avec succès';

  @override
  String get role => 'Rôle';

  @override
  String get passenger => 'Passager';

  @override
  String get admin => 'Administrateur';

  @override
  String get reputationPoints => 'Points de réputation';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get theme => 'Thème';

  @override
  String get confirmSignOut => 'Êtes-vous sûr de vouloir vous déconnecter ?';

  @override
  String get reportProblemTitle => 'Signaler un problème';

  @override
  String get transportType => 'Type de transport';

  @override
  String get affectedLine => 'Ligne concernée';

  @override
  String get selectLineHint => 'Sélectionnez la ligne';

  @override
  String get noActiveLinesForType =>
      'Aucune ligne active pour ce type de transport.';

  @override
  String lineLabel(String name, String code) {
    return 'Ligne $name ($code)';
  }

  @override
  String get incidentType => 'Type d\'incident';

  @override
  String get descriptionOptional => 'Précisions (optionnel)';

  @override
  String get descriptionHint =>
      'Ex : Plus de 20 min d\'attente à la station République...';

  @override
  String get publishReport => 'Publier le signalement';

  @override
  String get submitting => 'Envoi en cours...';

  @override
  String get reportShared => 'Signalement partagé avec la communauté !';

  @override
  String reportError(String error) {
    return 'Erreur lors de l\'envoi : $error';
  }

  @override
  String get pleaseSelectLine => 'Veuillez sélectionner une ligne';

  @override
  String get pleaseChooseLine => 'Veuillez choisir une ligne';

  @override
  String get anonymousTraveler => 'Voyageur anonyme';

  @override
  String get defaultAuthorName => 'Voyageur Waselni';

  @override
  String linesLoadingError(String error) {
    return 'Erreur de chargement des lignes : $error';
  }

  @override
  String get reportTypeDelay => 'Retard / Attente';

  @override
  String get reportTypeCrowded => 'Forte affluence';

  @override
  String get reportTypeBreakdown => 'Panne / Incident';

  @override
  String get reportTypeInterruption => 'Interruption';

  @override
  String get reportTypeOther => 'Autre';

  @override
  String get justNow => 'À l\'instant';

  @override
  String minutesAgo(int count) {
    return 'Il y a $count min';
  }

  @override
  String hoursAgo(int count) {
    return 'Il y a $count h';
  }

  @override
  String get liveMapTab => 'Carte en direct';

  @override
  String get stationsTab => 'Stations';

  @override
  String get schedulesTab => 'Horaires';

  @override
  String get noVehiclesOnLine =>
      'Aucun véhicule en circulation sur cette ligne actuellement.';

  @override
  String etaArrivingIn(int minutes) {
    return 'Arrive dans ~$minutes min';
  }

  @override
  String get etaAtStop => 'À l\'arrêt';

  @override
  String get nextStop => 'Prochain arrêt';

  @override
  String estimatedArrival(String time) {
    return 'Arrivée prévue à $time';
  }

  @override
  String get remainingWaitTime => 'Temps d\'attente restant';

  @override
  String get stopPassed => 'Déjà desservi';

  @override
  String incomingVehicleEta(int minutes, String time) {
    return 'Dans ~$minutes min ($time)';
  }

  @override
  String get searchLinesHint => 'Rechercher une ligne (nom, code)...';

  @override
  String get searchStationsHint => 'Rechercher une station...';

  @override
  String noSearchResults(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get tripPlanner => 'Itinéraire';

  @override
  String get tripPlannerTitle => 'Calculateur d\'itinéraire';

  @override
  String get departureStation => 'Station de départ';

  @override
  String get arrivalStation => 'Station d\'arrivée';

  @override
  String get selectDeparture => 'Sélectionner le départ';

  @override
  String get selectArrival => 'Sélectionner l\'arrivée';

  @override
  String get swapStations => 'Inverser départ et arrivée';

  @override
  String get findRoute => 'Rechercher l\'itinéraire';

  @override
  String get directRoute => 'Direct';

  @override
  String transferCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count correspondances',
      one: '1 correspondance',
      zero: 'Direct',
    );
    return '$_temp0';
  }

  @override
  String transferAt(String station) {
    return 'Correspondance à $station';
  }

  @override
  String boardLine(String type, String code, String destination) {
    return 'Prendre $type $code vers $destination';
  }

  @override
  String getOffAt(String station) {
    return 'Descendre à $station';
  }

  @override
  String stopsDuration(int stops, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      stops,
      locale: localeName,
      other: '$stops arrêts (~$minutes min)',
      one: '1 arrêt (~$minutes min)',
    );
    return '$_temp0';
  }

  @override
  String get noRouteFound => 'Aucun itinéraire trouvé entre ces deux stations.';

  @override
  String get sameStationSelected => 'Le départ et l\'arrivée sont identiques.';

  @override
  String get selectBothStations =>
      'Veuillez sélectionner une station de départ et d\'arrivée.';

  @override
  String get adminDashboard => 'Espace Administration';

  @override
  String get adminDashboardSubtitle =>
      'Modération des horaires et des signalements';

  @override
  String get pendingSchedules => 'Horaires en attente';

  @override
  String get noPendingSchedules => 'Aucun horaire en attente de modération';

  @override
  String get approve => 'Approuver';

  @override
  String get reject => 'Rejeter';

  @override
  String get scheduleApproved => 'Horaire approuvé avec succès';

  @override
  String get scheduleRejected => 'Horaire rejeté';

  @override
  String get reportsModeration => 'Signalements d\'incidents';

  @override
  String get noReportsToModerate => 'Aucun signalement actif';

  @override
  String get dismissReport => 'Supprimer';

  @override
  String get reportDismissed => 'Signalement supprimé';

  @override
  String get accessDenied => 'Accès réservé aux administrateurs.';

  @override
  String submittedBy(String name) {
    return 'Proposé par $name';
  }

  @override
  String get waselniAdmin => 'WASELNI ADMIN';

  @override
  String get welcomeAdministrator => 'Bienvenue, Administrateur';

  @override
  String get awaitingReview => 'En attente de révision';

  @override
  String get requireAttention => 'Nécessite votre attention';

  @override
  String get moderationCenter => 'Centre de modération';

  @override
  String get scheduleModeration => 'Modération des horaires';

  @override
  String get scheduleModerationDesc =>
      'Valider les horaires proposés par la communauté';

  @override
  String get incidentModeration => 'Modération des incidents';

  @override
  String get incidentModerationDesc =>
      'Gérer les retards, pannes et perturbations';

  @override
  String get userManagement => 'Gestion des utilisateurs';

  @override
  String get userManagementDesc => 'Consulter les comptes et gérer leur statut';

  @override
  String get rejectionReason => 'Motif du refus';

  @override
  String get rejectionReasonHint => 'Ex : Horaire inexact, doublon...';

  @override
  String get rejectScheduleDialogTitle => 'Rejeter la proposition d\'horaire';

  @override
  String get confirmReject => 'Confirmer le rejet';

  @override
  String get active => 'Actif';

  @override
  String get inactive => 'Désactivé';

  @override
  String get searchUsersHint => 'Rechercher par nom ou email...';

  @override
  String get reputation => 'Réputation';

  @override
  String get deactivateAccount => 'Désactiver';

  @override
  String get activateAccount => 'Activer';

  @override
  String get userStatusUpdated => 'Statut utilisateur mis à jour';

  @override
  String get all => 'Tous';

  @override
  String get filterStatus => 'Filtrer par statut';

  @override
  String get pending => 'En attente';

  @override
  String get approved => 'Approuvé';

  @override
  String get rejected => 'Rejeté';

  @override
  String get switchToPassenger => 'Mode Voyageur';

  @override
  String itemsPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en attente',
      one: '1 en attente',
      zero: '0 en attente',
    );
    return '$_temp0';
  }

  @override
  String usersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count utilisateurs',
      one: '1 utilisateur',
      zero: '0 utilisateur',
    );
    return '$_temp0';
  }

  @override
  String get liveIncidentsTab => 'Incidents';

  @override
  String get noIncidentsOnLine => 'Aucun incident signalé sur cette ligne.';

  @override
  String get trafficFluid => 'Trafic normal et fluide';

  @override
  String get reportIncidentForLine => 'Signaler un incident sur cette ligne';

  @override
  String lineIncidentsActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count incidents en cours sur cette ligne',
      one: '1 incident en cours sur cette ligne',
    );
    return '$_temp0';
  }

  @override
  String get adminNotificationCenter => 'Centre des notifications';

  @override
  String get adminNotificationCenterDesc =>
      'Diffuser des annonces générales ou ciblées aux voyageurs';

  @override
  String notificationsBroadcastsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count annonces',
      one: '1 annonce',
      zero: '0 annonce',
    );
    return '$_temp0';
  }

  @override
  String get history => 'Historique';

  @override
  String get newBroadcast => 'Nouvelle annonce';

  @override
  String get broadcastAudience => 'Audience ciblée';

  @override
  String get audienceAll => 'Tous les voyageurs';

  @override
  String get audienceLine => 'Par ligne spécifique';

  @override
  String get broadcastTitle => 'Titre de l\'annonce';

  @override
  String get broadcastTitleHint => 'Ex: Travaux sur le réseau, alerte météo...';

  @override
  String get broadcastBody => 'Message de l\'annonce';

  @override
  String get broadcastBodyHint => 'Détails pour les voyageurs...';

  @override
  String get previewNotification => 'Aperçu de la notification';

  @override
  String get sendBroadcast => 'Diffuser l\'annonce';

  @override
  String get confirmBroadcastTitle => 'Confirmer la diffusion';

  @override
  String get confirmBroadcastMessage =>
      'Êtes-vous sûr de vouloir envoyer cette notification push ?';

  @override
  String get broadcastSentSuccess => 'Annonce diffusée avec succès';

  @override
  String get noBroadcasts => 'Aucune annonce administrative diffusée';

  @override
  String deliveredCount(int count) {
    return '$count reçues';
  }

  @override
  String failedCount(int count) {
    return '$count échecs';
  }

  @override
  String get requiredField => 'Ce champ est obligatoire';

  @override
  String get loading => 'Chargement...';
}
