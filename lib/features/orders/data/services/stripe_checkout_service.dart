class StripeCheckoutLaunchData {
  const StripeCheckoutLaunchData({required this.sessionId, required this.checkoutUrl});

  final String sessionId;
  final String checkoutUrl;
}

class StripeCheckoutService {
  Future<StripeCheckoutLaunchData> createCheckoutSession({required String orderId}) async {
    // Real backend should call Firebase callable function here.
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return StripeCheckoutLaunchData(
      sessionId: 'demo_session_$orderId',
      checkoutUrl: 'demo://success/$orderId',
    );
  }
}
