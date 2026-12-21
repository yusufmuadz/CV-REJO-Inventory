class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl =
      "https://server3.andiglobalsoft.com/cvrejo/api/";

  // Auth
  static const String login = "auth/login";
  static const String refreshToken = "auth/refresh"; // API TIDAK ADA

  // User
  static const String users = "users"; // API TIDAK ADA
  static const String userDetail = "user/details";
  static const String logout = "auth/logout"; // API TIDAK ADA
  static const String getUsers = "user/getpicking";

  // Home
  static const String home = "main/getinfo";

  // Checking Version
  static const String checkVersion = "main/latestversion";

  // Transaction
  static const String fetchHistoryTransaction = "transaction/history/get";
  static const String getItemProduct = "items/get";
  static const String getDistrict = "city/getcity";
  static const String fetchTransactionTracking = "transaction/leader/get";
  static const String changeTransportation = "loader/changearmada";
  static const String fetchRITSisipan = "sisipan/listrit";
  static const String fetchTransactionSisipan = "sisipan/listtransaction";
  static const String addAssistantSisipan = "sisipan/loader";
  static const String saveSortingSisipan = "sisipan/urutan";
  static String fetchTransactionAll(String url) => "transaction/$url";
  static String takeItTransaction(String role) => "$role/claim";
  static String saveQty(String role) => "$role/scan/multiple";
  static String completeOrder(String role) => "$role/complete";
  static String pendingOrder(String role) => "$role/cancel";
  // static String addAssistant(String role) => "$role/claimcoba";
  static String takeItRIT(String role) => "$role/tugas";
  static String getRit(String url) => "rit/$url";

  // Retur
  static const String getItemOrder = "retur/checktransaction";
  static const String postRetur = "retur/submitretur";
  static const String postReturTidakTerkait = "retur/submitreturcatatan";

  // PICKING TRANSACTION
  // static const String pendingSO = "picking/cancel";

  // DRIVER TRANSACTION
  static const String saveQtyDriver = "deliverynew/scan1";
  static const String takeItTransactionDriver = "deliverynew/claiminvoice";
  static const String saveDataDriver = "deliverynew/reporttruck1";
  static const String saveDataDriverPenagihan =
      "deliverynew/reportTruckWithCollector";
  static const String trouble = "deliverynew/trouble";
  static const String finishScanOrder = "deliverynew/finishscan";
  static const String arriveFirstCustomer = "deliverynew/delivery";
  static const String arriveItemCustomer = "deliverynew/unload";
  static const String arriveHandoverCustomer = "deliverynew/confirmdelivery";
  static const String arrivePaymentCustomer = "deliverynew/payment";
  static const String arriveAtOffice = "deliverynew/handover";
  static const String arriveAtOfficeDriverCollector =
      "deliverynew/handoverWithCollector";
  static const String isiBbm = "deliverynew/gasstation";
  static const String getRitBbm = "rit/bbm";
  static const String getListBbm = "transaction/bbm/get";
  static const String getPaymentMethod = "bayar/listjenisbayar";
  static const String changeDriver = "switchdelivery/switchover";
  static const String driverPaymentCollector =
      "deliverynew/paymentForCollector";
  static const String arriveFirstCustomerDriverCollector =
      "deliverynew/arriveWithCollector";

  // COLLECTOR TRANSACTION
  static const String getRouteCollector = "kolektor/listpenugasan";
  static const String getInvCollector = "kolektor/listtranspenugasan";
  static const String saveDataCollector = "kolektor/submitkeberangkatan";
  static const String arriveAtOfficeCollector = "kolektor/submitkepulangan";
  static const String arriveCollector = "kolektor/submittiba";
  static const String paymentCollector = "kolektor/submitpelunasan";
  // static const String historyRouteCollector = "kolektor/historypenugasan";
  static const String historyCollector = "kolektor/history";

  static String getDetailTransactionCollector(String? idDetail) =>
      "kolektor/detailtransaksi?id_detail=$idDetail";

  static String getDetailTransaction(String? invoice) =>
      "transaction/get?invoice=$invoice";
  static String getScanProduct(String role) => "$role/scan";
  static String getTransportations(String search) =>
      "vehicle/getloader?q=$search";
  static String getLoaderTransportations(String search) =>
      "vehicle/gettruck?q=$search";

  static const String hubungiAdmin = "https://wa.me/628112936865";
  static const String privacyPolicy =
      "http://lite2.indopustakaplus.com/admin/privacy_policy.html";
  static const String termsAndCondition =
      "https://lite2.indopustakaplus.com/admin/terms_and_condition.html";

  static String maps(String query) =>
      "https://www.google.com/maps/search/?api=1&query=$query";

  // API TEST
  static const String saveQtyTest = "picking/scan/multipletest";
  static const String arriveAtOfficeCollectorTest =
      "kolektor/submitKepulanganTest";
}
