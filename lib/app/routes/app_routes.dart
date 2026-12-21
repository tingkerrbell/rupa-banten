abstract final class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';

  // Buyer navigation
  static const home = '/home';
  static const productDetail = '/product-detail';
  static const cart = '/cart';
  static const checkout = '/checkout';
  static const orders = '/orders';
  static const profile = '/profile';
  static const stores = '/stores';
  static const storeDetail = '/store-detail';
  static const orderDetail = '/order-detail';
  static const notifications = '/notifications';
  static const chats = '/chats';
  static const chatRoom = '/chat-room';

  // Seller navigation
  static const sellerDashboard = '/seller-dashboard';
  static const sellerStoreForm = '/seller-store-form';
  static const sellerProducts = '/seller-products';
  static const sellerProductForm = '/seller-product-form';
  static const sellerOrders = '/seller-orders';
  static const chats = '/chats';
  static const chatRoom = '/chat-room';

  // Role-based destination
  static String homeForRole(String? role) {
    return role == 'seller' ? sellerDashboard : home;
  }
}
