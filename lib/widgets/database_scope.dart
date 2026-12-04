import 'package:flutter/widgets.dart';
import 'package:giong_ba_ke/services/local_database.dart';

class DatabaseScope extends InheritedWidget {
  const DatabaseScope({
    required this.database,
    required super.child,
    super.key,
  });

  final LocalDatabase database;

  static LocalDatabase of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<DatabaseScope>();
    assert(scope != null, 'DatabaseScope is not above this widget.');
    return scope!.database;
  }

  @override
  bool updateShouldNotify(DatabaseScope oldWidget) =>
      oldWidget.database != database;
}
