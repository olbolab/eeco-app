import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/atlas/atlas_map_screen.dart';
import '../features/search/search_screen.dart';
import '../features/atlas/atlas_offline_screen.dart';
import '../features/atlas/atlas_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/directions/directions_screen.dart';
import '../features/osteopathy/osteopathy_screen.dart';
import '../features/pages/pages_screen.dart';
import '../features/alumni/alumni_screen.dart';
import '../features/five_elements/five_elements_screen.dart';
import '../features/news/news_screen.dart';
import '../features/onboarding/consent_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/calculators/calculators_screen.dart';
import '../features/home/home_screen.dart';
import '../features/library/library_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/seminars/seminar_detail.dart';
import '../features/seminars/seminars.dart';
import '../features/profile/contact_screen.dart';
import '../features/profile/name_screen.dart';
import '../features/profile/my_data_screen.dart';
import '../features/profile/notification_settings_screen.dart';
import '../features/profile/devices_screen.dart';
import '../features/profile/about_screen.dart';
import '../features/seminars/branch_contacts.dart' show BranchContactsScreen;
import '../features/certificates/certificate_screen.dart';
import '../features/study/study_screen.dart';
import '../features/assignments/assignments_screen.dart';
import '../features/courses/courses_screen.dart';
import '../features/quizzes/quizzes_screen.dart';
import '../features/groups/groups_screens.dart';
import '../features/teacher/teacher_screens.dart';
import '../l10n/app_localizations.dart';
import 'consent.dart';
import 'directions.dart';
import 'push.dart' show locationForAppLinkPath, locationForDeeplink;
import 'session.dart';
import 'theme.dart';

/// Стартовий екран: заставка. Тести підставляють '/home'.
final initialRouteProvider = Provider<String>((_) => '/splash');

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.listen(consentProvider, (_, _) => refresh.value++);
  return GoRouter(
    initialLocation: ref.read(initialRouteProvider),
    refreshListenable: refresh,
    redirect: (context, state) {
      // Внешняя ссылка eeco://… (из браузера, письма, другого приложения) → экран приложения.
      if (state.uri.scheme == 'eeco') return locationForDeeplink(state.uri.toString());
      // Android App Link https://<хост>/open/seminar/7 приходить у застосунок як шлях /open/seminar/7.
      final fromAppLink = locationForAppLinkPath(state.uri.path);
      if (fromAppLink != null) return fromAppLink;
      final s = ref.read(sessionProvider);
      if (s.loading) return null;
      final at = state.matchedLocation;
      if (at == '/splash') return null;
      if (!s.signedIn) return at == '/login' || at == '/onboarding' ? null : '/login';
      // Екран згод: при першому вході й після зміни версії текстів; тексти документів доступні з нього.
      final consent = ref.read(consentProvider);
      if (consent == false && at != '/consents' && !at.startsWith('/about/')) return '/consents';
      if (at == '/consents' && consent != false) return ref.read(directionProvider) == null ? '/directions' : '/home';
      if (at == '/login') return ref.read(directionProvider) == null ? '/directions' : '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/directions', builder: (_, _) => const DirectionsScreen()),
      GoRoute(path: '/osteopathy', builder: (_, _) => const OsteopathyScreen()),
      GoRoute(path: '/osteopathy/library/:category', builder: (_, st) => LibraryScreen(category: st.pathParameters['category'], title: st.extra as String?)),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/consents', builder: (_, _) => const ConsentScreen()),
      GoRoute(path: '/material/:id', builder: (_, st) => MaterialLinkScreen(id: int.tryParse(st.pathParameters['id']!) ?? 0)),
      GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
      GoRoute(path: '/notifications', builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: '/seminars/:id', builder: (_, st) => SeminarDetailScreen(id: int.parse(st.pathParameters['id']!))),
      GoRoute(path: '/news', builder: (_, _) => const NewsScreen()),
      GoRoute(path: '/news/:id', builder: (_, st) => NewsDetailScreen(id: int.parse(st.pathParameters['id']!))),
      GoRoute(path: '/five-elements', builder: (_, _) => const FiveElementsScreen()),
      GoRoute(path: '/alumni', builder: (_, _) => const AlumniScreen()),
      GoRoute(path: '/alumni/me', builder: (_, _) => const AlumniProfileScreen()),
      GoRoute(path: '/alumni/requests', builder: (_, _) => const AlumniRequestsScreen()),
      GoRoute(path: '/alumni/blocks', builder: (_, _) => const AlumniBlocksScreen()),
      GoRoute(path: '/alumni/:id', builder: (_, st) => AlumniDetailScreen(id: int.parse(st.pathParameters['id']!))),
      GoRoute(path: '/my-data', builder: (_, _) => const MyDataScreen()),
      GoRoute(path: '/settings/notifications', builder: (_, _) => const NotificationSettingsScreen()),
      GoRoute(path: '/about', builder: (_, _) => const AboutScreen()),
      GoRoute(path: '/pages/:slug', builder: (_, st) => StaticPageScreen(slug: st.pathParameters['slug']!)),
      GoRoute(path: '/about/branch-contacts', builder: (_, _) => const BranchContactsScreen()),
      GoRoute(path: '/about/privacy', builder: (_, _) => const LegalScreen(kind: 'privacy')),
      GoRoute(path: '/about/terms', builder: (_, _) => const LegalScreen(kind: 'terms')),
      GoRoute(path: '/devices', builder: (_, _) => const DevicesScreen()),
      GoRoute(path: '/contact', builder: (_, _) => const ContactScreen()),
      GoRoute(path: '/name', builder: (_, _) => const NameScreen()),
      GoRoute(path: '/teacher/presentations', builder: (_, st) => LibraryScreen(category: 'teacher_presentations', title: st.extra as String?)),
      GoRoute(path: '/teacher/materials', builder: (_, _) => const TeacherMaterialsScreen()),
      GoRoute(path: '/groups', builder: (_, _) => const MyGroupsScreen()),
      GoRoute(path: '/teacher/groups', builder: (_, _) => const TeacherGroupsScreen()),
      GoRoute(path: '/teacher/group/:id', builder: (_, st) => TeacherGroupScreen(id: int.parse(st.pathParameters['id']!))),
      GoRoute(path: '/teacher/hours', builder: (_, _) => const TeacherHoursScreen()),
      GoRoute(path: '/teacher', builder: (_, _) => const TeacherSeminarsScreen()),
      GoRoute(path: '/teacher/seminar/:id', builder: (_, st) => TeacherRosterScreen(id: int.parse(st.pathParameters['id']!))),
      GoRoute(path: '/teacher/seminar/:id/code', builder: (_, st) => AttendanceCodeScreen(id: int.parse(st.pathParameters['id']!))),
      GoRoute(path: '/teacher/seminar/:id/assignments', builder: (_, st) => TeacherAssignmentsScreen(id: int.parse(st.pathParameters['id']!))),
      GoRoute(path: '/teacher/assignment/:aid/feedback', builder: (_, st) => TeacherFeedbackScreen(assignmentId: int.parse(st.pathParameters['aid']!))),
      GoRoute(path: '/courses', builder: (_, st) => CoursesScreen(alumni: st.uri.queryParameters['audience'] == 'alumni')),
      GoRoute(path: '/courses/:id', builder: (_, st) => CourseScreen(id: int.parse(st.pathParameters['id']!))),
      GoRoute(path: '/courses/:id/lessons/:lid', builder: (_, st) => LessonScreen(courseId: int.parse(st.pathParameters['id']!), lessonId: int.parse(st.pathParameters['lid']!))),
      GoRoute(path: '/assignments', builder: (_, _) => const AssignmentsScreen()),
      GoRoute(path: '/quizzes', builder: (_, _) => const QuizzesScreen()),
      GoRoute(path: '/quizzes/:id/run', builder: (_, st) => QuizRunScreen(quizId: int.parse(st.pathParameters['id']!))),
      GoRoute(path: '/certificate/:id', builder: (_, st) => CertificateScreen(id: int.parse(st.pathParameters['id']!))),
      GoRoute(path: '/study', builder: (_, _) => const StudyScreen()),
      GoRoute(path: '/calculators', builder: (_, _) => const CalculatorsScreen()),
      GoRoute(path: '/calculators/:code', builder: (_, st) => CalculatorScreen(code: st.pathParameters['code']!)),
      GoRoute(path: '/atlas', builder: (_, _) => const AtlasScreen()),
      GoRoute(path: '/atlas/maps', builder: (_, _) => const AtlasMapsScreen()),
      GoRoute(path: '/atlas/maps/:code', builder: (_, st) => AtlasMapScreen(code: st.pathParameters['code']!)),
      GoRoute(path: '/atlas/offline', builder: (_, _) => const AtlasOfflineScreen()),
      GoRoute(path: '/atlas/favorites', builder: (_, _) => const FavoritesScreen()),
      GoRoute(path: '/atlas/meridian/:code', builder: (_, st) => AtlasScreen(meridian: st.pathParameters['code'])),
      GoRoute(path: '/atlas/point/:code', builder: (_, st) => PointScreen(code: st.pathParameters['code']!)),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/seminars', builder: (_, _) => const SeminarsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/library', builder: (_, _) => const LibraryScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen())]),
        ],
      ),
    ],
  );
});

class _Shell extends ConsumerWidget {
  const _Shell(this.shell);
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final offline = ref.watch(offlineFlagProvider);
    final savedAt = ref.watch(offlineDateProvider);
    final pending = ref.watch(queueStateProvider.select((q) => q.pending));
    ref.listen(queueStateProvider, (_, q) {
      if (q.sent + q.rejected == 0) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text([if (q.sent > 0) l.queueSent(q.sent), if (q.rejected > 0) l.queueRejected(q.rejected)].join('. '))));
    });
    // «Назад» з будь-якої вкладки, окрім «Головної», веде на «Головну»; закриває застосунок лише вона.
    return PopScope(
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: Scaffold(
      body: Column(children: [
        Expanded(child: shell),
        if (offline || pending > 0)
          Container(
            key: const Key('offline-banner'),
            width: double.infinity,
            color: EecoColors.yellow,
            padding: const EdgeInsets.all(6),
            child: Text(
              [
                if (offline) savedAt == null ? l.offlineBanner : l.offlineBannerAt(DateFormat.yMMMd(Localizations.localeOf(context).toString()).add_Hm().format(savedAt)),
                if (pending > 0) l.queuePending(pending),
              ].join('\n'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: EecoColors.ink, fontWeight: FontWeight.w500),
            ),
          ),
      ]),
      // Чотири вкладки на вузькому екрані: підписи з дуже великим шрифтом переносяться по літері.
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.15,
        child: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), label: l.tabHome),
          NavigationDestination(icon: const Icon(Icons.event), label: l.tabSeminars),
          NavigationDestination(icon: const Icon(Icons.menu_book), label: l.tabMaterials),
          NavigationDestination(icon: const Icon(Icons.person_outline), label: l.tabProfile),
        ],
      ),
      ),
      ),
    );
  }
}
