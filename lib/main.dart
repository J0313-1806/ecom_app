import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'controllers/app_controller.dart';
import 'models/account.dart';
import 'models/order_item.dart';
import 'models/product.dart';
import 'models/saved_address.dart';
import 'models/saved_card.dart';
import 'views/app_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(AccountAdapter());
  Hive.registerAdapter(ProductAdapter());
  Hive.registerAdapter(OrderItemAdapter());
  Hive.registerAdapter(SavedAddressAdapter());
  Hive.registerAdapter(SavedCardAdapter());
  await Hive.openBox<Account>('accountBox');
  await Hive.openBox<Product>('wishlistBox');
  await Hive.openBox<OrderItem>('ordersBox');
  await Hive.openBox<SavedAddress>('addressesBox');
  await Hive.openBox<SavedCard>('savedCardsBox');
  await Hive.openBox('sessionBox');

  Get.put(AppController());
  runApp(const EcommerceApp());
}
