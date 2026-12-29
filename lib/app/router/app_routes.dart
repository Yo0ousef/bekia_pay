enum AppRoutes {
  home("/home"),
  gate("/gate"),
  auth("/auth"),
  shop("/shop"),
  cart("/cart"),
  materials("/materials"),
  orders("/orders"),
  onBoarding("/onBoarding"),
  favourites("/favourites"),
  offerDetails("/offerDetails"),
  orderDetails("/orderDetails"),
  pickup("/pickup"),
  subscription("/subscription");

  final String route;

  const AppRoutes(this.route);

  static AppRoutes? fromRoute(String? route) {
    for (AppRoutes value in AppRoutes.values) {
      if (value.route == route) return value;
    }
    return null;
  }
}
