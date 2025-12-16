import 'package:go_router/go_router.dart';
import 'package:healthconnect_front/appointments/pages/appointments_page.dart';
import 'package:healthconnect_front/doctors/pages/doctors_page.dart';
import 'package:healthconnect_front/patient/pages/patient_page.dart';
import 'package:healthconnect_front/specialty/pages/specialty_list_page.dart';
import 'package:healthconnect_front/user/pages/user_login.dart';

final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/appointments', builder: (context, state) => const AppointmentsPage()),
    GoRoute(path: '/doctors', builder: (context, state) => const DoctorsPage()),
    GoRoute(
      path: '/patients',
      builder: (context, state) => const PatientsPage(),
    ),
    GoRoute(
      path: '/specialties',
      builder: (context, state) => const SpecialtiesPage(),
    ),
  ],
);
