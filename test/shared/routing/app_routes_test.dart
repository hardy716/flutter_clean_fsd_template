import 'package:flutter_clean_fsd_template/shared/routing/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('order path template carries exactly one orderId parameter', () {
    expect(AppRoutes.orderPath, '/order/:orderId');
    expect(AppRoutes.order, 'order');
  });
}
