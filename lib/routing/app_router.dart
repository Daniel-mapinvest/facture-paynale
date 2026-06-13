import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/reset_password_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/company_setup/presentation/screens/company_setup_screen.dart';
import '../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../features/clients/presentation/screens/clients_list_screen.dart';
import '../features/clients/presentation/screens/client_form_screen.dart';
import '../features/clients/presentation/screens/client_details_screen.dart';
import '../features/catalog/presentation/screens/catalog_list_screen.dart';
import '../features/catalog/presentation/screens/catalog_form_screen.dart';
import '../features/quotes/presentation/screens/quotes_list_screen.dart';
import '../features/quotes/presentation/screens/quote_form_screen.dart';
import '../features/quotes/presentation/screens/quote_details_screen.dart';
import '../features/invoices/presentation/screens/invoices_list_screen.dart';
import '../features/invoices/presentation/screens/invoice_form_screen.dart';
import '../features/invoices/presentation/screens/invoice_details_screen.dart';
import '../features/payments/presentation/screens/payment_form_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/settings/presentation/screens/company_settings_screen.dart';
import '../features/export/presentation/screens/export_screen.dart';
import '../features/collaborators/presentation/screens/collaborators_screen.dart';
import '../features/documents/presentation/screens/documents_list_screen.dart';
import '../features/documents/presentation/screens/document_form_screen.dart';
import '../features/documents/presentation/screens/document_details_screen.dart';
import '../shared/models/business_document.dart';
import '../shared/widgets/app_shell.dart';

// Route paths
class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String companySetup = '/company-setup';
  static const String dashboard = '/dashboard';
  static const String clients = '/clients';
  static const String clientNew = '/clients/new';
  static const String clientDetails = '/clients/:id';
  static const String clientEdit = '/clients/:id/edit';
  static const String catalog = '/catalog';
  static const String catalogNew = '/catalog/new';
  static const String catalogEdit = '/catalog/:id/edit';
  static const String quotes = '/quotes';
  static const String quoteNew = '/quotes/new';
  static const String quoteDetails = '/quotes/:id';
  static const String quoteEdit = '/quotes/:id/edit';
  static const String invoices = '/invoices';
  static const String invoiceNew = '/invoices/new';
  static const String invoiceDetails = '/invoices/:id';
  static const String invoiceEdit = '/invoices/:id/edit';
  static const String paymentNew = '/invoices/:invoiceId/payment/new';
  static const String settings = '/settings';
  static const String companySettings = '/settings/company';
  static const String export = '/settings/export';
  static const String collaborators = '/settings/collaborators';
  static const String deliveryNotes = '/delivery-notes';
  static const String purchaseOrders = '/purchase-orders';
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.dashboard,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final session = Supabase.instance.client.auth.currentSession;
      final isLoggedIn = session != null;
      final path = state.matchedLocation;

      final isAuthRoute = path == AppRoutes.login ||
          path == AppRoutes.register ||
          path == AppRoutes.forgotPassword ||
          path == AppRoutes.onboarding;

      // Not logged in → go to login (except auth routes)
      if (!isLoggedIn && !isAuthRoute) {
        return AppRoutes.login;
      }

      // Logged in on auth route → go to dashboard
      if (isLoggedIn && isAuthRoute) {
        return AppRoutes.dashboard;
      }

      return null;
    },
    routes: [
      // Public routes
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      // Accessible uniquement avec la session de récupération créée par le
      // lien "mot de passe oublié" (le redirect renvoie au login sinon).
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.companySetup,
        builder: (context, state) => const CompanySetupScreen(),
      ),

      // App shell with navigation
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.clients,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ClientsListScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.catalog,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: CatalogListScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.quotes,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: QuotesListScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.invoices,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: InvoicesListScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.settings,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SettingsScreen(),
            ),
          ),
        ],
      ),

      // Detail/form routes (full screen, outside shell)
      GoRoute(
        path: AppRoutes.clientNew,
        builder: (context, state) => const ClientFormScreen(),
      ),
      GoRoute(
        path: AppRoutes.clientDetails,
        builder: (context, state) => ClientDetailsScreen(
          clientId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.clientEdit,
        builder: (context, state) => ClientFormScreen(
          clientId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        path: AppRoutes.catalogNew,
        builder: (context, state) => const CatalogFormScreen(),
      ),
      GoRoute(
        path: AppRoutes.catalogEdit,
        builder: (context, state) => CatalogFormScreen(
          itemId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        path: AppRoutes.quoteNew,
        builder: (context, state) => const QuoteFormScreen(),
      ),
      GoRoute(
        path: AppRoutes.quoteDetails,
        builder: (context, state) => QuoteDetailsScreen(
          quoteId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.quoteEdit,
        builder: (context, state) => QuoteFormScreen(
          quoteId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        path: AppRoutes.invoiceNew,
        builder: (context, state) {
          final quoteId = state.uri.queryParameters['fromQuote'];
          return InvoiceFormScreen(fromQuoteId: quoteId);
        },
      ),
      GoRoute(
        path: AppRoutes.invoiceDetails,
        builder: (context, state) => InvoiceDetailsScreen(
          invoiceId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.invoiceEdit,
        builder: (context, state) => InvoiceFormScreen(
          invoiceId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        path: AppRoutes.paymentNew,
        builder: (context, state) => PaymentFormScreen(
          invoiceId: state.pathParameters['invoiceId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.companySettings,
        builder: (context, state) => const CompanySettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.export,
        builder: (context, state) => const ExportScreen(),
      ),
      GoRoute(
        path: AppRoutes.collaborators,
        builder: (context, state) => const CollaboratorsScreen(),
      ),

      // ── Bons de livraison (BL) & bons de commande (BC) ──────────────
      for (final kind in const [
        DocumentKind.deliveryNote,
        DocumentKind.purchaseOrder,
      ]) ...[
        GoRoute(
          path: '/${DocumentKind.path(kind)}',
          builder: (context, state) => DocumentsListScreen(kind: kind),
        ),
        GoRoute(
          path: '/${DocumentKind.path(kind)}/new',
          builder: (context, state) => DocumentFormScreen(kind: kind),
        ),
        GoRoute(
          path: '/${DocumentKind.path(kind)}/:id',
          builder: (context, state) => DocumentDetailsScreen(
            kind: kind,
            documentId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/${DocumentKind.path(kind)}/:id/edit',
          builder: (context, state) => DocumentFormScreen(
            kind: kind,
            documentId: state.pathParameters['id'],
          ),
        ),
      ],
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page introuvable: ${state.error}'),
      ),
    ),
  );
});
