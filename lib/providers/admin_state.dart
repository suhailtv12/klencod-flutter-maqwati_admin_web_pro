import 'package:flutter/material.dart';
import '../models/admin_models.dart';

/// حالة لوحة التحكم الكاملة (بدون بيانات وهمية مسبقة)
class AdminState extends ChangeNotifier {
  int selectedSection = 0;
  String orderFilterStatus = 'الكل';
  String globalSearch = '';
  bool isLoggedIn = false;

  // Live API & WhatsApp Integration Settings
  String apiBaseUrl = '';
  String trackingWsUrl = '';
  String whatsappProvider = 'ultramsg';
  String whatsappApiUrl = '';
  String whatsappApiToken = '';
  double defaultDeliveryFee = 1000;
  double platformCommissionPercent = 12;
  bool autoAssignDriver = true;
  bool maintenanceMode = false;

  // Empty clean collections ready for real CRUD operations
  final List<AdminOrder> orders = [];
  final List<AdminProduct> products = [];
  final List<String> categories = [
    'قات قطف اليوم',
    'قات فاخر',
    'قات ممتاز',
    'قات بلدي',
    'علاقات المناسبات',
    'مستلزمات الجلسة',
  ];
  final List<AdminDriver> drivers = [];
  final List<AdminCustomer> customers = [];
  final List<AdminCoupon> coupons = [];
  final List<AdminRegion> regions = [];
  final List<TopUpRequest> topUpRequests = [];
  final List<Map<String, String>> pushLogs = [];

  double get todayRevenue => orders
      .where((o) => o.status != 'ملغي')
      .fold<double>(0, (sum, o) => sum + o.total);

  int get activeOrdersCount => orders
      .where((o) =>
          o.status == 'قيد الانتظار' ||
          o.status == 'قيد التجهيز' ||
          o.status == 'في الطريق')
      .length;

  int get onlineDriversCount =>
      drivers.where((d) => d.status != 'غير متصل').length;

  List<AdminOrder> get filteredOrders {
    return orders.where((o) {
      final matchesStatus =
          orderFilterStatus == 'الكل' || o.status == orderFilterStatus;
      final q = globalSearch.trim();
      final matchesQuery = q.isEmpty ||
          o.orderNumber.contains(q) ||
          o.customerName.contains(q) ||
          o.city.contains(q);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  void login() {
    isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    notifyListeners();
  }

  void setSection(int index) {
    selectedSection = index;
    notifyListeners();
  }

  void setOrderFilter(String status) {
    orderFilterStatus = status;
    notifyListeners();
  }

  void setGlobalSearch(String q) {
    globalSearch = q;
    notifyListeners();
  }

  void addCategory(String cat) {
    final trimmed = cat.trim();
    if (trimmed.isNotEmpty && !categories.contains(trimmed)) {
      categories.add(trimmed);
      notifyListeners();
    }
  }

  void updateOrderStatus(String orderId, String newStatus) {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx >= 0) {
      orders[idx].status = newStatus;
      notifyListeners();
    }
  }

  void assignDriverToOrder(String orderId, String driverName) {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx >= 0) {
      orders[idx].driverName = driverName;
      if (orders[idx].status == 'قيد الانتظار') {
        orders[idx].status = 'قيد التجهيز';
      }
      notifyListeners();
    }
  }

  void addProduct(AdminProduct p) {
    products.insert(0, p);
    if (!categories.contains(p.category)) {
      categories.add(p.category);
    }
    notifyListeners();
  }

  void toggleProductAvailability(String id) {
    final idx = products.indexWhere((p) => p.id == id);
    if (idx >= 0) {
      products[idx].isAvailable = !products[idx].isAvailable;
      notifyListeners();
    }
  }

  void deleteProduct(String id) {
    products.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void addDriver(AdminDriver d) {
    drivers.insert(0, d);
    notifyListeners();
  }

  void updateDriverStatus(String id, String status) {
    final idx = drivers.indexWhere((d) => d.id == id);
    if (idx >= 0) {
      drivers[idx].status = status;
      notifyListeners();
    }
  }

  void toggleCustomerBlock(String id) {
    final idx = customers.indexWhere((c) => c.id == id);
    if (idx >= 0) {
      customers[idx].isBlocked = !customers[idx].isBlocked;
      notifyListeners();
    }
  }

  void addCoupon(AdminCoupon c) {
    coupons.insert(0, c);
    notifyListeners();
  }

  void toggleCoupon(String id) {
    final idx = coupons.indexWhere((c) => c.id == id);
    if (idx >= 0) {
      coupons[idx].isActive = !coupons[idx].isActive;
      notifyListeners();
    }
  }

  void deleteCoupon(String id) {
    coupons.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  void addRegion(AdminRegion r) {
    regions.insert(0, r);
    notifyListeners();
  }

  void updateTopUpStatus(String id, String status) {
    final idx = topUpRequests.indexWhere((t) => t.id == id);
    if (idx >= 0) {
      topUpRequests[idx].status = status;
      notifyListeners();
    }
  }

  void sendPushNotification({required String target, required String title, required String body}) {
    pushLogs.insert(0, {
      'target': target,
      'title': title,
      'body': body,
      'time': DateTime.now().toString().substring(0, 16),
    });
    notifyListeners();
  }

  void updateIntegrationSettings({
    String? apiUrl,
    String? wsUrl,
    String? waProvider,
    String? waUrl,
    String? waToken,
  }) {
    if (apiUrl != null) apiBaseUrl = apiUrl;
    if (wsUrl != null) trackingWsUrl = wsUrl;
    if (waProvider != null) whatsappProvider = waProvider;
    if (waUrl != null) whatsappApiUrl = waUrl;
    if (waToken != null) whatsappApiToken = waToken;
    notifyListeners();
  }

  void updateSettings({
    double? deliveryFee,
    double? commission,
    bool? autoAssign,
    bool? maintenance,
  }) {
    if (deliveryFee != null) defaultDeliveryFee = deliveryFee;
    if (commission != null) platformCommissionPercent = commission;
    if (autoAssign != null) autoAssignDriver = autoAssign;
    if (maintenance != null) maintenanceMode = maintenance;
    notifyListeners();
  }
}
