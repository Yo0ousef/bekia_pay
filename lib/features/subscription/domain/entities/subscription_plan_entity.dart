class SubscriptionPlanEntity {
  final String id;
  final Map<String, dynamic> title;
  final int price;
  final Map<String, dynamic> description;
  final Map<String, dynamic> features;
  final bool isPopular;

  const SubscriptionPlanEntity({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.features,
    required this.isPopular,
  });

  static const basicPlan = SubscriptionPlanEntity(
    id: 'basic',
    title: {'en': 'Basic', 'ar': 'الأساسية'},
    price: 0,
    description: {'en': 'Free plan', 'ar': 'خطة مجانية'},
    features: {
      'en_1': '1 pickup per week',
      'ar_1': 'استلام واحد أسبوعياً',
    },
    isPopular: false,
  );
}
