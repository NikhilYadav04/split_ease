import 'package:get/get.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/account_screen.dart';
import '../../features/rooms/presentation/screens/home_screen.dart';
import '../../shared/widgets/main_shell.dart';
import '../../features/rooms/presentation/screens/create_room_screen.dart';
import '../../features/rooms/presentation/screens/room_detail_screen.dart';
import '../../features/rooms/presentation/screens/join_room_screen.dart';
import '../../features/expenses/presentation/screens/add_expense_screen.dart';
import '../../features/expenses/presentation/screens/expense_detail_screen.dart';
import '../../features/balances/presentation/screens/balance_screen.dart';
import '../../features/analytics/presentation/screens/analytics_screen.dart';
import '../../features/analytics/presentation/screens/person_split_screen.dart';
import '../../features/rooms/presentation/screens/activity_screen.dart';
import '../../features/rooms/presentation/screens/export_screen.dart';
import '../../features/auth/presentation/bindings/auth_binding.dart';
import '../../features/rooms/presentation/bindings/rooms_binding.dart';
import '../../features/expenses/presentation/bindings/expenses_binding.dart';
import '../../features/balances/presentation/bindings/balances_binding.dart';
import '../../features/analytics/presentation/bindings/analytics_binding.dart';

class AppRoutes {
  AppRoutes._();

  static const login         = '/login';
  static const register      = '/register';
  static const main          = '/main';
  static const account       = '/account';
  static const home          = '/home';
  static const createRoom    = '/create-room';
  static const joinRoom      = '/join-room';
  static const roomDetail    = '/room/:id';
  static const addExpense    = '/room/:id/add-expense';
  static const expenseDetail = '/room/:id/expense/:eid';
  static const balance       = '/room/:id/balance';
  static const analytics     = '/room/:id/analytics';
  static const personSplit   = '/room/:id/person-split';
  static const activity      = '/activity';
  static const export_       = '/room/:id/export';

  static final pages = [
    GetPage(name: login,         page: () => const LoginScreen(),         binding: AuthBinding()),
    GetPage(name: register,      page: () => const RegisterScreen(),      binding: AuthBinding()),
    GetPage(name: main,          page: () => const MainShellScreen(),     binding: RoomsBinding()),
    GetPage(name: account,       page: () => const AccountScreen(),       binding: RoomsBinding()),
    GetPage(name: home,          page: () => const HomeScreen(),          binding: RoomsBinding()),
    GetPage(name: createRoom,    page: () => const CreateRoomScreen(),    binding: RoomsBinding()),
    GetPage(name: joinRoom,      page: () => const JoinRoomScreen(),      binding: RoomsBinding()),
    GetPage(name: roomDetail,    page: () => const RoomDetailScreen(),    binding: RoomsBinding()),
    GetPage(name: addExpense,    page: () => const AddExpenseScreen(),    binding: ExpensesBinding()),
    GetPage(name: expenseDetail, page: () => const ExpenseDetailScreen(), binding: RoomsBinding()),
    GetPage(name: balance,       page: () => const BalanceScreen(),       binding: BalancesBinding()),
    GetPage(name: analytics,     page: () => const AnalyticsScreen(),     binding: AnalyticsBinding()),
    GetPage(name: personSplit,   page: () => const PersonSplitScreen()),
    GetPage(name: activity,      page: () => const ActivityScreen(),      binding: RoomsBinding()),
    GetPage(name: export_,       page: () => const ExportScreen(),        binding: RoomsBinding()),
  ];
}
