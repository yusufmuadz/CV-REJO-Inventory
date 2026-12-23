abstract class HiveKeys {
  // Authentication
  static const token = 'auth.token';
  static const user = 'auth.user';
  static const isLogin = 'auth.is_login';

  // Application
  static const theme = 'app.theme';
  static const lastSync = 'app.last_sync';

  // Logistics
  static const currentRit = 'logistics.current_rit';
  static const transaction = 'logistics.transaction';
  static const customer = 'logistics.customer';

  // Ending Order
  static const endingOrder = 'order.ending_order';

  // DRIVER
  static const firstArriveDriver = 'rit.first_arrive_driver';
  static const paramsRitDriver =
      'rit.params_rit_driver'; // Simpan Data Keberangkatan & Handover Driver
}
