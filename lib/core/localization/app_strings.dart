import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'locale_provider.dart';

class AppStrings {
  static bool isEn(BuildContext context) =>
      context.watch<LocaleProvider>().activeLanguageCode == 'en';

  static bool isEnRead(BuildContext context) =>
      context.read<LocaleProvider>().activeLanguageCode == 'en';

  // ── Toast Defaults ───────────────────────────────────
  static String toastSuccess(BuildContext context) =>
      isEnRead(context) ? 'Success! 🎯' : 'Succès ! 🎯';
  static String toastXp(BuildContext context) =>
      isEnRead(context) ? 'Victory! ⭐' : 'Victoire ! ⭐';
  static String toastError(BuildContext context) =>
      isEnRead(context) ? 'Warning ⚠️' : 'Attention ⚠️';
  static String toastInfo(BuildContext context) =>
      isEnRead(context) ? 'Info 💡' : 'Info 💡';

  // ── Splash Screen ────────────────────────────────────
  static String splashFocusTrust(BuildContext context) => 'FOCUS & TRUST';
  static String splashMentorBadge(BuildContext context) =>
      isEn(context) ? 'AI SMART MENTOR CONNECTED' : 'IA SMART MENTOR CONNECTÉ';
  static String splashTagline(BuildContext context) => isEn(context)
      ? 'Forge your SMART goals with AI and Gamification.'
      : 'Forgez vos objectifs SMART avec l\'IA et la Gamification.';
  static List<String> splashTags(BuildContext context) => isEn(context)
      ? const ['SMART', 'XP & STREAKS', 'AI MENTOR']
      : const ['SMART', 'XP & STREAKS', 'MENTOR IA'];
  static String splashInitializing(BuildContext context) => isEn(context)
      ? 'Initializing your sanctuary...'
      : 'Initialisation de votre sanctuaire...';

  // ── Onboarding Screen ────────────────────────────────
  static String skip(BuildContext context) => isEn(context) ? 'Skip' : 'Passer';
  static String next(BuildContext context) => isEn(context) ? 'Next' : 'Suivant';
  static String getStarted(BuildContext context) =>
      isEn(context) ? 'Get Started' : 'Commencer';
  static String onboardingTitle1(BuildContext context) =>
      isEn(context) ? 'AI-Powered SMART Goals' : 'Objectifs SMART par l\'IA';
  static String onboardingDesc1(BuildContext context) => isEn(context)
      ? 'Express your ambitions in natural language. Our AI mentor shapes them into precise, personalized SMART goals.'
      : 'Exprimez vos ambitions en langage naturel. Notre mentor IA les façonne en objectifs SMART précis et personnalisés.';
  static String onboardingTitle2(BuildContext context) =>
      isEn(context) ? 'XP & Streak System' : 'XP & Système de Streaks';
  static String onboardingDesc2(BuildContext context) => isEn(context)
      ? 'Every completed action earns you XP. Build consecutive day streaks and unlock unique badges.'
      : 'Chaque action validée vous apporte des XP. Accumulez des séries de jours consécutifs et débloquez des badges uniques.';
  static String onboardingTitle3(BuildContext context) =>
      isEn(context) ? 'Discipline & Master Guidance' : 'Discipline & Conseils de Maître';
  static String onboardingDesc3(BuildContext context) => isEn(context)
      ? 'Receive guidance from a demanding yet supportive mentor to overcome every obstacle on your roadmap.'
      : 'Recevez les conseils d\'un mentor exigeant et bienveillant pour surmonter chaque obstacle de votre roadmap.';

  // ── Auth (Login & Register) ──────────────────────────
  static String loginTitle(BuildContext context) =>
      isEn(context) ? 'Sign in to Goalify' : 'Connexion à Goalify';
  static String loginSubtitle(BuildContext context) => isEn(context)
      ? 'Access your goals and reconnect with your mentor.'
      : 'Accédez à vos objectifs et retrouvez votre mentor.';
  static String registerTitle(BuildContext context) =>
      isEn(context) ? 'Create an Account' : 'Créer un Compte';
  static String registerSubtitle(BuildContext context) => isEn(context)
      ? 'Join Goalify and start forging your ambitions.'
      : 'Rejoignez Goalify et commencez à forger vos ambitions.';
  static String nameLabel(BuildContext context) =>
      isEn(context) ? 'Name or Username' : 'Nom ou Pseudo';
  static String enterNameError(BuildContext context) =>
      isEn(context) ? 'Enter your name' : 'Entrez votre nom';
  static String emailLabel(BuildContext context) =>
      isEn(context) ? 'Email Address' : 'Adresse Email';
  static String enterEmailError(BuildContext context) =>
      isEn(context) ? 'Enter your email' : 'Entrez votre email';
  static String invalidEmailError(BuildContext context) =>
      isEn(context) ? 'Invalid email address' : 'Email invalide';
  static String passwordLabel(BuildContext context) =>
      isEn(context) ? 'Password' : 'Mot de passe';
  static String enterPasswordError(BuildContext context) =>
      isEn(context) ? 'Enter your password' : 'Entrez votre mot de passe';
  static String createPasswordError(BuildContext context) =>
      isEn(context) ? 'Enter a password' : 'Entrez un mot de passe';
  static String minPasswordError(BuildContext context) =>
      isEn(context) ? 'Minimum 6 characters' : 'Minimum 6 caractères';
  static String minRegisterPasswordError(BuildContext context) =>
      isEn(context) ? 'Minimum 8 characters' : 'Minimum 8 caractères';
  static String signIn(BuildContext context) =>
      isEn(context) ? 'Sign In' : 'Se connecter';
  static String noAccountYet(BuildContext context) =>
      isEn(context) ? 'Don\'t have an account? ' : 'Pas encore de compte ? ';
  static String createAccount(BuildContext context) =>
      isEn(context) ? 'Create an account' : 'Créer un compte';
  static String createMyAccount(BuildContext context) =>
      isEn(context) ? 'Create my account' : 'Créer mon compte';
  static String alreadyHaveAccount(BuildContext context) =>
      isEn(context) ? 'Already have an account? ' : 'Déjà un compte ? ';
  static String continueAsGuest(BuildContext context) =>
      isEn(context) ? 'Continue as Guest' : 'Continuer en mode invité';
  static String welcomeUserToast(BuildContext context, String name) =>
      isEnRead(context) ? 'Welcome $name! 🎯' : 'Bienvenue $name ! 🎯';
  static String registerSuccessToast(BuildContext context, String name) =>
      isEnRead(context)
          ? 'Account created successfully! Welcome $name 🎯'
          : 'Compte créé avec succès ! Bienvenue $name 🎯';

  // ── Navigation & Bar ─────────────────────────────────
  static String home(BuildContext context) => isEn(context) ? 'Home' : 'Accueil';
  static String league(BuildContext context) => isEn(context) ? 'League' : 'Ligue';
  static String goals(BuildContext context) => isEn(context) ? 'Goals' : 'Objectifs';
  static String profile(BuildContext context) => isEn(context) ? 'Profile' : 'Profil';
  static String settings(BuildContext context) => isEn(context) ? 'Settings' : 'Réglages';

  // ── Dashboard ────────────────────────────────────────
  static String greeting(BuildContext context, String name) =>
      isEn(context) ? 'Hey, $name!' : 'Hey, $name !';
  static String streakShort(BuildContext context, int days) =>
      isEn(context) ? '${days}d' : '${days}j';
  static String levelShort(BuildContext context, int level) =>
      isEn(context) ? 'Lvl $level' : 'Lvl $level';
  static String mainGoal(BuildContext context) =>
      isEn(context) ? 'MAIN GOAL' : 'OBJECTIF PRINCIPAL';
  static String seeAllGoals(BuildContext context) =>
      isEn(context) ? 'SEE ALL MY GOALS' : 'VOIR TOUS MES OBJECTIFS';
  static String ambitionPath(BuildContext context) =>
      isEn(context) ? 'AMBITION PATH' : 'PARCOURS DE L\'AMBITION';
  static String currentStreak(BuildContext context) =>
      isEn(context) ? 'Current Streak' : 'Série Actuelle';
  static String bestStreak(BuildContext context) =>
      isEn(context) ? 'Best Streak' : 'Record';
  static String xpPoints(BuildContext context) =>
      isEn(context) ? 'XP Points' : 'Points XP';
  static String keepGoing(BuildContext context) =>
      isEn(context) ? 'Let\'s keep going today!' : 'Gardons le cap aujourd\'hui !';
  static String pathProgress(BuildContext context) =>
      isEn(context) ? 'Path Progress' : 'Progression du parcours';
  static String stepsProgressCount(BuildContext context, int completed, int total) =>
      isEn(context) ? '$completed/$total steps' : '$completed/$total étapes';
  static String stepNumber(BuildContext context, int index) =>
      isEn(context) ? 'Step $index' : 'Étape $index';
  static String goalStatusLabel(BuildContext context, String status) => switch (status) {
        'en_cours' => isEn(context) ? 'In Progress' : 'En cours',
        'complete' => isEn(context) ? 'Completed' : 'Complété',
        'pause' => isEn(context) ? 'Paused' : 'En pause',
        _ => status,
      };
  static String leaguesTitle(BuildContext context) =>
      isEn(context) ? 'Leagues & Competition' : 'Ligues & Compétition';
  static String leaguesSubtitle(BuildContext context) => isEn(context)
      ? 'Compete against users at your level from Bronze to Diamond. This feature is coming very soon!'
      : 'Affrontez des utilisateurs de même niveau de Bronze à Diamant. Cette fonctionnalité arrive très bientôt !';
  static String gotIt(BuildContext context) =>
      isEn(context) ? 'Got it!' : 'Compris !';

  // ── Daily Challenge Card ─────────────────────────────
  static String dailyChallengeBadge(BuildContext context) =>
      isEn(context) ? '⚡ DAILY CHALLENGE' : '⚡ DÉFI QUOTIDIEN';
  static String dailyChallengeCompleted(BuildContext context) =>
      isEn(context) ? 'Completed!' : 'Complété !';
  static String dailyChallengeRemaining(BuildContext context, String time) =>
      isEn(context) ? 'Remaining: $time' : 'Restant : $time';
  static String dailyChallengeEarned(BuildContext context, int xp) =>
      isEn(context) ? 'Earned: +$xp XP' : 'Gain : +$xp XP';
  static String streakShield(BuildContext context) =>
      isEn(context) ? 'Streak Shield' : 'Protection Série';
  static String completeAction(BuildContext context) =>
      isEn(context) ? 'Complete' : 'Compléter';
  static String accomplishedUpper(BuildContext context) =>
      isEn(context) ? 'ACCOMPLISHED' : 'ACCOMPLI';

  // ── Step Modal & Roadmap ─────────────────────────────
  static String defaultStepDescription(BuildContext context) => isEn(context)
      ? 'Follow this step consistently to make progress toward your main goal.'
      : 'Suivez cette étape avec régularité pour progresser vers votre objectif principal.';
  static String askMentorTip(BuildContext context) =>
      isEn(context) ? '💡 Ask mentor for a tip' : '💡 Demander une astuce au mentor';
  static String mentorAdvice(BuildContext context) =>
      isEn(context) ? 'Master\'s Advice:' : 'Conseil du Maître :';
  static String validateStepBtn(BuildContext context) =>
      isEn(context) ? 'Complete this step (+30 XP)' : 'Valider cette étape (+30 XP)';
  static String stepCompletedToast(BuildContext context) => isEnRead(context)
      ? 'Step completed! +30 XP ⭐ & Streak updated 🔥'
      : 'Étape validée ! +30 XP ⭐ & Streak mis à jour 🔥';
  static String stepCompletedLabel(BuildContext context) =>
      isEn(context) ? 'Step already completed!' : 'Étape déjà complétée !';
  static String stepLockedMessage(BuildContext context) => isEn(context)
      ? 'Step locked. Complete previous steps to unlock.'
      : 'Étape verrouillée. Validez les étapes précédentes pour y accéder.';

  // ── Profile Screen ───────────────────────────────────
  static String profileStatsTitle(BuildContext context) =>
      isEn(context) ? 'Profile & Stats' : 'Profil & Statistiques';
  static String levelBadge(BuildContext context, int lvl) => isEn(context)
      ? 'Level $lvl • Goalify Student'
      : 'Niveau $lvl • Élève Goalify';
  static String levelProgression(BuildContext context, int lvl) =>
      isEn(context) ? 'LEVEL $lvl PROGRESSION' : 'PROGRESSION NIVEAU $lvl';
  static String totalXpBadge(BuildContext context, int xp) =>
      isEn(context) ? '$xp Total XP' : '$xp XP Total';
  static String xpToNextLevel(BuildContext context, int remaining, int nextLvl) =>
      isEn(context)
          ? '$remaining XP more to reach Level $nextLvl!'
          : 'Encore $remaining XP pour le Niveau $nextLvl !';
  static String daysCount(BuildContext context, int days) => isEn(context)
      ? '$days ${days == 1 ? 'day' : 'days'}'
      : '$days ${days <= 1 ? 'jour' : 'jours'}';
  static String bestStreakSub(BuildContext context, int days) => isEn(context)
      ? 'Best: ${daysCount(context, days)}'
      : 'Record : ${daysCount(context, days)}';
  static String completedGoals(BuildContext context) =>
      isEn(context) ? 'Completed Goals' : 'Objectifs Réussis';
  static String completedGoalsValue(BuildContext context, int count) =>
      isEn(context) ? '$count completed' : '$count complétés';
  static String smartMethodTag(BuildContext context) =>
      isEn(context) ? 'SMART Method' : 'Méthode SMART';
  static String totalEarned(BuildContext context) =>
      isEn(context) ? 'Total earned' : 'Total accumulé';
  static String activeGoal(BuildContext context) =>
      isEn(context) ? 'Active Goal' : 'Objectif Actif';
  static String disciplineCalendar(BuildContext context) =>
      isEn(context) ? 'DISCIPLINE CALENDAR' : 'CALENDRIER DE DISCIPLINE';
  static String studentRole(BuildContext context) =>
      isEn(context) ? 'Goalify Student' : 'Élève Goalify';
  static String studentLevelRole(BuildContext context, int level) => isEn(context)
      ? 'Goalify Student • Level $level'
      : 'Élève Goalify • Niveau $level';
  static String validationSummary(BuildContext context, int count) => isEn(context)
      ? '$count step(s) completed over the last 8 weeks'
      : '$count étape${count > 1 ? 's' : ''} validée${count > 1 ? 's' : ''} sur les 8 dernières semaines';
  static List<String> weekDayInitials(BuildContext context) => isEn(context)
      ? const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
      : const ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
  static String calendarTooltip(BuildContext context, String dateStr, int count) =>
      isEn(context)
          ? '$dateStr: $count step(s) completed'
          : '$dateStr : $count étape(s) validée(s)';
  static String less(BuildContext context) => isEn(context) ? 'Less ' : 'Moins ';
  static String more(BuildContext context) => isEn(context) ? ' More' : ' Plus';

  // ── Settings ─────────────────────────────────────────
  static String settingsTitle(BuildContext context) =>
      isEn(context) ? 'Settings' : 'Réglages';
  static String appearanceTheme(BuildContext context) =>
      isEn(context) ? 'APPEARANCE & THEME' : 'APPARENCE & THÈME';
  static String displayMode(BuildContext context) =>
      isEn(context) ? 'Display Mode' : 'Mode d\'affichage';
  static String systemMode(BuildContext context) =>
      isEn(context) ? 'System' : 'Système';
  static String lightMode(BuildContext context) =>
      isEn(context) ? 'Light' : 'Clair';
  static String darkMode(BuildContext context) =>
      isEn(context) ? 'Dark' : 'Sombre';

  static String appLanguage(BuildContext context) =>
      isEn(context) ? 'APP LANGUAGE & MENTOR' : 'LANGUE DE L\'APPLICATION & MENTOR';
  static String languageRegion(BuildContext context) =>
      isEn(context) ? 'Language & Region' : 'Langue & Région';
  static String languageChangedToast(BuildContext context, String code) {
    if (code == 'en') return 'Language changed to English!';
    if (code == 'fr') return 'Langue modifiée en Français !';
    return isEnRead(context)
        ? 'System language enabled!'
        : 'Langue du système activée !';
  }

  static String subscriptionsOffers(BuildContext context) =>
      isEn(context) ? 'SUBSCRIPTIONS & OFFERS' : 'ABONNEMENTS & OFFRES';
  static String premiumPlans(BuildContext context) =>
      isEn(context) ? 'Premium Plans & Offers' : 'Plans & Abonnements Premium';
  static String premiumPlansSub(BuildContext context) =>
      isEn(context) ? '7-day free trial' : '7 jours gratuits';
  static String cancelSub(BuildContext context) =>
      isEn(context) ? 'Cancel Subscription' : 'Résiliation de l\'abonnement';
  static String cancelSubTitle(BuildContext context) =>
      isEn(context) ? 'Manage my active subscription' : 'Gérer mon abonnement actif';
  static String cancelSubContent(BuildContext context) => isEn(context)
      ? 'Your subscription will remain active until the end of the current billing period. Do you want to confirm cancellation?'
      : 'Votre abonnement restera actif jusqu\'à la fin de la période de facturation en cours. Souhaitez-vous confirmer la résiliation ?';
  static String keepSub(BuildContext context) =>
      isEn(context) ? 'Keep subscription' : 'Conserver l\'abonnement';
  static String confirmCancelSub(BuildContext context) =>
      isEn(context) ? 'Confirm cancellation' : 'Confirmer la résiliation';
  static String cancelSubSuccessToast(BuildContext context) => isEnRead(context)
      ? 'Cancellation request recorded.'
      : 'Demande de résiliation enregistrée.';
  static String privacyPolicy(BuildContext context) =>
      isEn(context) ? 'Privacy Policy' : 'Politique de Confidentialité';
  static String privacyPolicySub(BuildContext context) =>
      isEn(context) ? 'Data protection & GDPR' : 'Protection des données & RGPD';

  static String accountAccess(BuildContext context) =>
      isEn(context) ? 'ACCOUNT & ACCESS' : 'COMPTE & ACCÈS';
  static String switchAccount(BuildContext context) =>
      isEn(context) ? 'Switch Account' : 'Changer de compte';
  static String switchAccountSub(BuildContext context) =>
      isEn(context) ? 'Sign in with another account' : 'Se connecter avec un autre profil';
  static String logout(BuildContext context) =>
      isEn(context) ? 'Log Out' : 'Déconnexion';
  static String logoutSub(BuildContext context) =>
      isEn(context) ? 'Sign out of Goalify' : 'Se déconnecter de Goalify';
  static String logoutDialogTitle(BuildContext context) =>
      isEn(context) ? 'Log out?' : 'Se déconnecter ?';
  static String logoutDialogContent(BuildContext context) => isEn(context)
      ? 'Are you sure you want to log out of Goalify?'
      : 'Voulez-vous vraiment vous déconnecter de Goalify ?';
  static String cancel(BuildContext context) => isEn(context) ? 'Cancel' : 'Annuler';
  static String versionFooter(BuildContext context) => isEn(context)
      ? 'Goalify v1.0.0 • Sanctuary Mode'
      : 'Goalify v1.0.0 • Mode Sanctuaire';

  // ── Privacy Policy Screen ────────────────────────────
  static String privacyHeaderTitle(BuildContext context) =>
      isEn(context) ? 'Protection & GDPR Compliance' : 'Protection & Conformité RGPD';
  static String privacyHeaderSub(BuildContext context) => isEn(context)
      ? 'Your data is encrypted with AES-256 and is never sold.'
      : 'Vos données sont chiffrées en AES-256 et ne sont jamais revendues.';
  static String privacySec1Title(BuildContext context) =>
      isEn(context) ? '1. Commitment & Privacy' : '1. Engagement & Vie Privée';
  static String privacySec1Body(BuildContext context) => isEn(context)
      ? 'Protecting your personal data is a top priority for Goalify. We only collect the information necessary to operate the service and personalize your SMART goals.'
      : 'La protection de vos données personnelles est une priorité absolue pour Goalify. Nous collectons uniquement les informations nécessaires au fonctionnement du service et à la personnalisation de vos objectifs SMART.';
  static String privacySec2Title(BuildContext context) =>
      isEn(context) ? '2. Data Collected' : '2. Données Collectées';
  static String privacySec2Body(BuildContext context) => isEn(context)
      ? '• Account: Username and email (AES-256-GCM encrypted in our database).\n• Password: Securely hashed with bcrypt.\n• Progress: Goals, completed steps, XP, and discipline streaks.\n• AI Dialogue: Exchanges transmitted via SSL/TLS encryption and never sold.'
      : '• Compte : Pseudonyme et e-mail (chiffré en AES-256-GCM en BDD).\n• Mot de passe : Hashé de façon sécurisée avec bcrypt.\n• Progression : Objectifs, étapes validées, XP et streaks de discipline.\n• Dialogue IA : Échanges transmis de façon chiffrée SSL/TLS sans revente de données.';
  static String privacySec3Title(BuildContext context) =>
      isEn(context) ? '3. Payments & Banking Data' : '3. Paiements & Données Bancaires';
  static String privacySec3Body(BuildContext context) => isEn(context)
      ? 'Goalify does NOT collect or store any banking or payment card information. All subscription transactions are processed directly by Google Play Store and Apple App Store (PCI-DSS Level 1 certified).'
      : 'Goalify ne collecte et ne conserve AUCUNE donnée bancaire. Toutes les transactions d\'abonnement sont traitées directement par Google Play Store et Apple App Store (certifiés PCI-DSS Level 1).';
  static String privacySec4Title(BuildContext context) =>
      isEn(context) ? '4. No Data Selling' : '4. Absence de Revente';
  static String privacySec4Body(BuildContext context) => isEn(context)
      ? 'Your personal data is NEVER sold, rented, or shared with third parties for advertising purposes.'
      : 'Vos données personnelles ne sont JAMAIS vendues, louées ou partagées avec des tiers à des fins publicitaires.';
  static String privacySec5Title(BuildContext context) =>
      isEn(context) ? '5. Your Rights (GDPR)' : '5. Vos Droits (RGPD)';
  static String privacySec5Body(BuildContext context) => isEn(context)
      ? 'You have the right to access, rectify, export, and permanently delete your data ("Right to be forgotten"). To exercise your rights, contact: goalifysmart@gmail.com.'
      : 'Vous disposez d\'un droit d\'accès, de rectification, de portabilité et de suppression définitive de vos données ("Droit à l\'oubli"). Pour exercer vos droits, contactez : goalifysmart@gmail.com.';
  static String privacyFooter(BuildContext context) => isEn(context)
      ? 'Last updated: December 1, 2026\nGoalify Inc. • All rights reserved'
      : 'Dernière mise à jour : 1er Décembre 2026\nGoalify Inc. • Tous droits réservés';

  // ── Goals Screen ─────────────────────────────────────
  static String myGoalsTitle(BuildContext context) =>
      isEn(context) ? 'My Goals' : 'Mes Objectifs';
  static String newSmartGoal(BuildContext context) =>
      isEn(context) ? 'New SMART Goal' : 'Nouvel Objectif SMART';
  static String filterAll(BuildContext context, int count) =>
      isEn(context) ? 'All ($count)' : 'Tous ($count)';
  static String filterActive(BuildContext context) =>
      isEn(context) ? 'In Progress' : 'En cours';
  static String filterCompleted(BuildContext context) =>
      isEn(context) ? 'Completed' : 'Complétés';
  static String setAsMainToast(BuildContext context) => isEnRead(context)
      ? 'Set as Main Goal! 🎯'
      : 'Déclaré comme Objectif Principal ! 🎯';
  static String noGoalsFound(BuildContext context) =>
      isEn(context) ? 'No goals found' : 'Aucun objectif trouvé';
  static String noGoalsSubtitle(BuildContext context) => isEn(context)
      ? 'Create a new goal by chatting with your SMART AI mentor!'
      : 'Créez un nouvel objectif en discutant avec votre mentor IA SMART !';
  static String createGoalBtn(BuildContext context) =>
      isEn(context) ? 'Create a goal' : 'Créer un objectif';
  static String goalAchievedTitle(BuildContext context) =>
      isEn(context) ? 'Goal Achieved!' : 'Objectif Accompli !';
  static String xpEarnedBadge(BuildContext context, int xp) =>
      isEn(context) ? '+$xp XP Earned!' : '+$xp XP Gagnés !';
  static String celebrationQuote(BuildContext context) => isEn(context)
      ? '"Glorious achievement, student! Discipline is the bridge between your aspirations and your victories. Keep forging your destiny."'
      : '« Glorieux accomplissement, élève ! La discipline est le pont entre tes aspirations et tes victoires. Continue de forger ton destin. »';
  static String gloryContinueBtn(BuildContext context) =>
      isEn(context) ? 'Claim Glory & Continue!' : 'Gloire & Continuer !';
  static String deleteGoalTitle(BuildContext context) =>
      isEn(context) ? 'Delete goal?' : 'Supprimer l\'objectif ?';
  static String deleteGoalContent(BuildContext context) => isEn(context)
      ? 'Are you sure you want to delete this goal? This action cannot be undone.'
      : 'Voulez-vous vraiment supprimer cet objectif ? Cette action est irréversible.';
  static String deleteAction(BuildContext context) =>
      isEn(context) ? 'Delete' : 'Supprimer';
  static String mainBadge(BuildContext context) =>
      isEn(context) ? '★ MAIN' : '★ PRINCIPAL';
  static String setAsMainMenu(BuildContext context) =>
      isEn(context) ? 'Set as main goal' : 'Définir comme principal';
  static String markInProgressMenu(BuildContext context) =>
      isEn(context) ? 'Mark as in progress' : 'Marquer en cours';
  static String markCompletedMenu(BuildContext context, int xp) => isEn(context)
      ? 'Mark as completed (+$xp XP)'
      : 'Marquer comme terminé (+$xp XP)';
  static String progressLabel(BuildContext context) =>
      isEn(context) ? 'Progress' : 'Progression';
  static String pinToDashboard(BuildContext context) =>
      isEn(context) ? 'Pin to Dashboard' : 'Activer sur le Dashboard';
  static String reopenAction(BuildContext context) =>
      isEn(context) ? 'Reopen' : 'Rouvrir';
  static String finishAction(BuildContext context) =>
      isEn(context) ? 'Complete' : 'Terminer';

  // ── Goal Details ─────────────────────────────────────
  static String performanceTracker(BuildContext context) =>
      isEn(context) ? 'PERFORMANCE TRACKER' : 'SUIVI DE PERFORMANCE';
  static String goalDetails(BuildContext context) =>
      isEn(context) ? 'Goal Details' : 'Détails de l\'Objectif';
  static String shareLinkToast(BuildContext context) => isEnRead(context)
      ? 'Share link generated! 🚀'
      : 'Lien de partage généré ! 🚀';
  static String globalProgress(BuildContext context) =>
      isEn(context) ? 'GLOBAL PROGRESS' : 'PROGRESSION GLOBALE';
  static String smartMethod(BuildContext context) =>
      isEn(context) ? 'S.M.A.R.T. METHOD' : 'MÉTHODE S.M.A.R.T.';
  static String smartMethodSub(BuildContext context) => isEn(context)
      ? 'Operational alignment & key metrics'
      : 'Alignement opérationnel et indicateurs clés';
  static String fourOfFourValid(BuildContext context) =>
      isEn(context) ? '4 / 4 valid' : '4 / 4 validés';
  static String dailyInsight(BuildContext context) =>
      isEn(context) ? 'DAILY INSIGHT' : 'INSIGHT QUOTIDIEN';
  static String dailyInsightBody(BuildContext context) => isEn(context)
      ? 'You are in the top 5% of practitioners this week. Maintain this rigor.'
      : 'Vous figurez dans le top 5% des pratiquants cette semaine. Maintenez cette rigueur.';
  static String heroFocusBadge(BuildContext context) =>
      isEn(context) ? 'IN PROGRESS • FOCUS' : 'EN COURS • FOCUS';
  static String defaultGoalSubtitle(BuildContext context) => isEn(context)
      ? 'Daily discipline & SMART tracking'
      : 'Discipline quotidienne & suivi SMART';
  static String recordDailyCheckIn(BuildContext context) => isEn(context)
      ? 'RECORD TODAY\'S CHECK-IN (+30 XP)'
      : 'ENREGISTRER LE CHECK-IN DU JOUR (+30 XP)';
  static String dailyCheckInSuccessToast(BuildContext context) =>
      isEnRead(context)
          ? 'Today\'s session completed! +30 XP ⭐ & Streak updated 🔥'
          : 'Session du jour validée ! +30 XP ⭐ & Streak mis à jour 🔥';
  static String allStepsCompletedToast(BuildContext context) => isEnRead(context)
      ? 'All current steps are already completed! 🎉'
      : 'Toutes les étapes actuelles sont déjà complétées ! 🎉';
  static String recentHistory(BuildContext context) =>
      isEn(context) ? 'RECENT HISTORY' : 'HISTORIQUE RÉCENT';
  static String recentHistorySub(BuildContext context, int count) => isEn(context)
      ? '$count step(s) completed on path'
      : '$count étape${count > 1 ? 's' : ''} validée${count > 1 ? 's' : ''} sur le parcours';
  static String seeAllShort(BuildContext context) =>
      isEn(context) ? 'See All >' : 'Voir Tout >';
  static String noCompletedStepsYet(BuildContext context) => isEn(context)
      ? 'No steps completed yet. Start your first session!'
      : 'Aucune étape validée pour l\'instant. Commencez votre première session !';
  static String stepCompletedDefaultDesc(BuildContext context) => isEn(context)
      ? 'Step completed successfully'
      : 'Étape validée avec succès';

  // SMART Grid Tiles in Goal Detail
  static String smartSpecificLabel(BuildContext context) =>
      isEn(context) ? 'SPECIFIC' : 'SPÉCIFIQUE';
  static String smartSpecificTitle(BuildContext context) =>
      isEn(context) ? 'Precise Focus' : 'Cap Précis';
  static String smartSpecificSub(BuildContext context) =>
      isEn(context) ? 'Tailored for action' : 'Taillé pour l\'action';
  static String smartMeasurableLabel(BuildContext context) =>
      isEn(context) ? 'MEASURABLE' : 'MESURABLE';
  static String smartMeasurableTitle(BuildContext context) =>
      isEn(context) ? 'XP & Steps Metric' : 'Métriques XP & Étapes';
  static String smartMeasurableSub(BuildContext context, int total) =>
      isEn(context) ? '$total milestones' : '$total jalons';
  static String smartAchievableLabel(BuildContext context) =>
      isEn(context) ? 'ACHIEVABLE' : 'ATTEIGNABLE';
  static String smartAchievableTitle(BuildContext context) =>
      isEn(context) ? 'Calibrated Level' : 'Niveau Calibré';
  static String smartAchievableSub(BuildContext context) =>
      isEn(context) ? 'Progressive roadmap' : 'Feuille de route progressive';
  static String smartTimeBoundLabel(BuildContext context) =>
      isEn(context) ? 'TIME-BOUND' : 'TEMPOREL';
  static String smartTimeBoundTitle(BuildContext context) =>
      isEn(context) ? 'Target Deadline' : 'Échéance Cible';
  static String smartTimeBoundSub(BuildContext context) =>
      isEn(context) ? '30 days discipline' : '30 jours de discipline';

  // ── AI Mentor Chat & Smart Result ────────────────────
  static String mentorStrategy(BuildContext context) =>
      isEn(context) ? 'Mentor & Strategy' : 'Mentor & Stratégie';
  static String initiaticDialogue(BuildContext context) =>
      isEn(context) ? 'GUIDED DIALOGUE' : 'DIALOGUE INITIATIQUE';
  static String masterAndStudent(BuildContext context) =>
      isEn(context) ? 'Master & Student' : 'Maître & Élève';
  static String masterStrategist(BuildContext context) =>
      isEn(context) ? 'MASTER STRATEGIST' : 'MAÎTRE STRATÈGE';
  static String executiveMentor(BuildContext context) =>
      isEn(context) ? 'Your Executive Mentor' : 'Ton Mentor Exécutif';
  static String mentorHeaderSubtitle(BuildContext context) => isEn(context)
      ? 'Let\'s shape an unshakable ambition together.'
      : 'Façonnons ensemble une ambition inébranlable.';
  static String typeAnswer(BuildContext context) =>
      isEn(context) ? 'Answer your mentor...' : 'Réponds à ton mentor...';
  static String goalGeneratedHint(BuildContext context) =>
      isEn(context) ? 'Goal generated ✓' : 'Objectif généré ✓';
  static String generateSmartVision(BuildContext context) => isEn(context)
      ? 'Ready? Generate SMART vision & Roadmap 🎯'
      : 'Prêt ? Générer la vision SMART & la Roadmap 🎯';
  static String smartGenerationErrorToast(BuildContext context) =>
      isEnRead(context)
          ? 'Error generating goal. Please try again.'
          : 'Erreur lors de la génération. Réessayez.';
  static String smartSavedToast(BuildContext context) => isEnRead(context)
      ? 'SMART goal & Roadmap saved successfully! 🎯'
      : 'Objectif SMART & Roadmap enregistrés avec succès ! 🎯';
  static String smartGoalBadge(BuildContext context) =>
      isEn(context) ? 'S.M.A.R.T. GOAL' : 'OBJECTIF S.M.A.R.T.';
  static String smartCritSpecific(BuildContext context) =>
      isEn(context) ? 'Specific' : 'Spécifique';
  static String smartCritMeasurable(BuildContext context) =>
      isEn(context) ? 'Measurable' : 'Mesurable';
  static String smartCritAchievable(BuildContext context) =>
      isEn(context) ? 'Achievable' : 'Atteignable';
  static String smartCritRelevant(BuildContext context) =>
      isEn(context) ? 'Relevant' : 'Réaliste';
  static String smartCritTimeBound(BuildContext context) =>
      isEn(context) ? 'Time-bound' : 'Temporel';
  static String adjustAction(BuildContext context) =>
      isEn(context) ? 'Adjust' : 'Ajuster';
  static String letsGoAction(BuildContext context) =>
      isEn(context) ? 'Let\'s go! 🚀' : 'C\'est parti ! 🚀';

  // ── Paywall Strings ──────────────────────────────────
  static String paywallSocialProof(BuildContext context) =>
      isEn(context) ? '4.9/5 • 2,400+ Members' : '4.9/5 • +2 400 Membres';
  static String paywallTitle(BuildContext context) =>
      isEn(context) ? 'Unlock Your Full Potential' : 'Libérez votre Plein Potentiel';
  static String paywallSubtitle(BuildContext context) => isEn(context)
      ? 'Go Premium and unlock unlimited guidance from the Master Strategist.'
      : 'Passez au Premium et recevez l\'accompagnement illimité du Maître Stratège.';
  static String protectProgress(BuildContext context) =>
      isEn(context) ? 'Protect your progress' : 'Protégez vos acquis';
  static String protectProgressSub(BuildContext context, int level, int xp, int streak) =>
      isEn(context)
          ? 'Level $level · $xp XP earned · ${streak}d Streak'
          : 'Niveau $level · $xp XP accumulés · Streak ${streak}j';
  static String paywallFeature1(BuildContext context) => isEn(context)
      ? 'Unlimited AI SMART goal crafting'
      : 'Reformulation SMART par IA illimitée';
  static String paywallFeature2(BuildContext context) => isEn(context)
      ? 'Psychological DNA analysis PDF report'
      : 'Rapport d\'analyse ADN psychologique en PDF';
  static String paywallFeature3(BuildContext context) => isEn(context)
      ? '1 Streak Shield & Protection per month'
      : '1 Protection de Série & Bouclier par mois';
  static String paywallFeature4(BuildContext context) => isEn(context)
      ? 'Custom AI Quests & Arcs (30 to 90 days)'
      : 'Quêtes & Arcs IA personnalisés (30 à 90 jours)';
  static String paywallFeature5(BuildContext context) => isEn(context)
      ? 'Priority access to new AI features'
      : 'Accès prioritaire aux nouveautés IA';
  static String chooseYourPlan(BuildContext context) =>
      isEn(context) ? 'CHOOSE YOUR PLAN' : 'SÉLECTIONNEZ VOTRE FORMULE';
  static String annualPlan(BuildContext context) =>
      isEn(context) ? 'Annual Plan' : 'Formule Annuelle';
  static String annualPrice(BuildContext context) =>
      isEn(context) ? '€59.99 / year' : '59,99 € / an';
  static String annualPriceShort(BuildContext context) =>
      isEn(context) ? '€59.99/yr' : '59,99€/an';
  static String monthlyPlan(BuildContext context) =>
      isEn(context) ? 'Monthly Plan' : 'Formule Mensuelle';
  static String monthlyPrice(BuildContext context) =>
      isEn(context) ? '€7.99 / month' : '7,99 € / mois';
  static String monthlyPriceShort(BuildContext context) =>
      isEn(context) ? '€7.99/mo' : '7,99€/mois';
  static String billedMonthly(BuildContext context) =>
      isEn(context) ? 'Billed monthly' : 'Facturé chaque mois';
  static String billedAnually(BuildContext context) =>
      isEn(context) ? 'Equivalent to €5.00 / month' : 'soit 5,00 € / mois';
  static String discountBadge(BuildContext context) =>
      isEn(context) ? '37% OFF' : '-37% RÉDUCTION';
  static String freeTrialBanner(BuildContext context) => isEn(context)
      ? '7-day free trial • Cancel anytime'
      : '7 jours gratuits • Annulable à tout moment';
  static String activateFreeTrial(BuildContext context, String plan) => isEn(context)
      ? 'Start my 7-day free trial ($plan)'
      : 'Activer mes 7 jours gratuits ($plan)';
  static String trialActivatedToast(BuildContext context, bool isAnnual) =>
      isEnRead(context)
          ? (isAnnual
              ? '7-day free trial activated on the Annual Plan! 💎'
              : '7-day free trial activated on the Monthly Plan! 💎')
          : (isAnnual
              ? '7 jours gratuits activés sur l\'offre Annuelle ! 💎'
              : '7 jours gratuits activés sur l\'offre Mensuelle ! 💎');
  static String subscriptionActiveTitle(BuildContext context) =>
      isEnRead(context) ? 'Subscription Active 💎' : 'Abonnement Actif 💎';
  static String paymentsNotConfiguredToast(BuildContext context) => isEnRead(context)
      ? 'In-app subscriptions are not yet configured for this build.'
      : 'Les abonnements in-app ne sont pas encore configurés pour cette version.';
  static String purchaseFailedToast(BuildContext context) => isEnRead(context)
      ? 'Purchase canceled or unavailable.'
      : 'Achat annulé ou indisponible.';
  static String restoreSuccessToast(BuildContext context) => isEnRead(context)
      ? 'Purchases restored successfully! 💎'
      : 'Achats restaurés avec succès ! 💎';
  static String restoreNoneToast(BuildContext context) => isEnRead(context)
      ? 'No active subscription found to restore.'
      : 'Aucun abonnement actif trouvé à restaurer.';
  static String restorePurchases(BuildContext context) =>
      isEn(context) ? 'Restore purchases' : 'Restaurer mes achats';
  static String termsPrivacy(BuildContext context) =>
      isEn(context) ? 'Terms & Privacy' : 'Conditions & Confidentialité';
}
