import 'dart:convert';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';

typedef M = Map<String, dynamic>;
String money(num n) => '\u20B9${n.toStringAsFixed(2)}';
String today() => DateTime.now().toIso8601String().substring(0, 10);
double number(dynamic n) => double.tryParse('$n') ?? 0;
String uid() => DateTime.now().microsecondsSinceEpoch.toString();
List<M> maps(dynamic v) =>
    (v as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final p = await SharedPreferences.getInstance();
  runApp(Grove(p));
}

class Grove extends StatefulWidget {
  final SharedPreferences prefs;
  const Grove(this.prefs, {super.key});
  @override
  State<Grove> createState() => _Grove();
}

class _Grove extends State<Grove> {
  late M data;
  int tab = 0;
  int selected = 0;
  String query = '', filter = 'All';
  List<M> get lists => maps(data['lists']);
  List<M> get history => maps(data['history']);
  List<M> get pantry => maps(data['pantry']);
  List<String> get categories => List<String>.from(data['categories']);
  List<String> get stores => List<String>.from(data['stores']);
  M get active => lists[selected];
  List<M> get items => maps(active['items']);
  @override
  void initState() {
    super.initState();
    data = jsonDecode(widget.prefs.getString('grove') ??
        jsonEncode({
          'lists': [
            {'name': 'Weekly groceries', 'items': []}
          ],
          'history': [],
          'pantry': [],
          'categories': [
            'Vegetables',
            'Fruits',
            'Dairy',
            'Grains & staples',
            'Pulses',
            'Spices',
            'Snacks',
            'Beverages',
            'Frozen foods',
            'Personal care',
            'Household',
            'Other'
          ],
          'stores': ['Local market'],
          'budget': 0,
          'theme': 'system',
          'favorites': []
        }));
  }

  void save(VoidCallback f) {
    setState(f);
    widget.prefs.setString('grove', jsonEncode(data));
  }

  void putItems(List<M> v) {
    final l = lists;
    l[selected]['items'] = v;
    data['lists'] = l;
  }

  double total(List<M> v, {bool actual = false}) => v.fold(
      0.0,
      (s, e) =>
          s +
          number(e['qty']) *
              number(actual ? (e['actual'] ?? e['price']) : e['price']));
  List<M> get past => history
      .expand((h) => maps(h['items'])
          .map((e) => {...e, 'date': h['date'], 'store': h['store']}))
      .toList();
  bool match(M e) =>
      '${e['name']} ${e['cat'] ?? ''}'
          .toLowerCase()
          .contains(query.toLowerCase()) &&
      (filter == 'All' || e['cat'] == filter);
  void toast(BuildContext c, String s) =>
      ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(s)));
  Future<String?> ask(BuildContext c, String title,
      {String initial = '', bool numeric = false}) async {
    String value = initial;
    return showDialog<String>(
        context: c,
        builder: (d) => AlertDialog(
                title: Text(title),
                content: TextFormField(
                    initialValue: initial,
                    autofocus: true,
                    keyboardType: numeric
                        ? const TextInputType.numberWithOptions(decimal: true)
                        : TextInputType.text,
                    onChanged: (v) => value = v),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(d),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(d, value.trim()),
                      child: const Text('Save'))
                ]));
  }

  Future<bool> confirm(BuildContext c, String s) async =>
      await showDialog<bool>(
          context: c,
          builder: (d) => AlertDialog(title: Text(s), actions: [
                TextButton(
                    onPressed: () => Navigator.pop(d, false),
                    child: const Text('Cancel')),
                FilledButton(
                    onPressed: () => Navigator.pop(d, true),
                    child: const Text('Confirm'))
              ])) ??
      false;
  Future<M?> editor(
    BuildContext c, {
    M? item,
    bool stock = false,
  }) async {
    final e = <String, dynamic>{
      'id': uid(),
      'name': '',
      'qty': 1.0,
      'unit': 'pc',
      'cat': 'Other',
      'price': 0.0,
      'done': false,
      'note': '',
      'priority': false,
      'expiry': '',
      'low': 1.0,
      ...?item,
    };

    if (!categories.contains(e['cat'])) {
      e['cat'] = 'Other';
    }

    final form = GlobalKey<FormState>();

    final units = [
      'pc',
      'kg',
      'g',
      'L',
      'ml',
      'pack',
      'dozen',
      'bottle',
    ];

    if (!units.contains(e['unit'])) {
      units.add(e['unit']);
    }

    String? validateNumber(
      String? value, {
      bool positive = false,
      bool optional = false,
    }) {
      if (optional && (value == null || value.trim().isEmpty)) {
        return null;
      }

      final n = double.tryParse(value ?? '');

      if (n == null || !n.isFinite || n < 0 || (positive && n == 0)) {
        return 'Enter a valid number';
      }

      return null;
    }

    return showGeneralDialog<M>(
      context: c,
      barrierDismissible: true,
      barrierLabel: 'Close editor',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 280),
      transitionBuilder: (context, animation, secondary, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );

        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(
              begin: 0.94,
              end: 1,
            ).animate(curved),
            child: child,
          ),
        );
      },
      pageBuilder: (context, animation, secondary) {
        return StatefulBuilder(
          builder: (d, ss) {
            final theme = Theme.of(d);
            final scheme = theme.colorScheme;

            Widget heading(String title) {
              return Padding(
                padding: const EdgeInsets.only(
                  top: 8,
                  bottom: 12,
                ),
                child: Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
              );
            }

            InputDecoration decoration(
              String label,
              IconData icon,
            ) {
              return InputDecoration(
                labelText: label,
                prefixIcon: Icon(icon, size: 20),
              );
            }

            return AlertDialog(
              insetPadding: const EdgeInsets.all(20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      stock
                          ? Icons.inventory_2_outlined
                          : Icons.shopping_basket_outlined,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item != null
                          ? 'Edit item'
                          : stock
                              ? 'Add pantry item'
                              : 'Add grocery item',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 420,
                child: Form(
                  key: form,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        heading('Product details'),
                        TextFormField(
                          initialValue: e['name'],
                          textCapitalization: TextCapitalization.words,
                          decoration: decoration(
                            'Product name',
                            Icons.shopping_bag_outlined,
                          ),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Enter product name'
                              : null,
                          onSaved: (v) => e['name'] = v!.trim(),
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          value: e['cat'],
                          isExpanded: true,
                          borderRadius: BorderRadius.circular(18),
                          decoration: decoration(
                            'Category',
                            Icons.category_outlined,
                          ),
                          items: categories.map((x) {
                            return DropdownMenuItem(
                              value: x,
                              child: Text(
                                x,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (v) => ss(() => e['cat'] = v),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                initialValue: '${e['qty']}',
                                decoration: const InputDecoration(
                                  labelText: 'Quantity',
                                ),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                validator: (v) => validateNumber(
                                  v,
                                  positive: true,
                                ),
                                onSaved: (v) => e['qty'] = number(v),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: e['unit'],
                                isExpanded: true,
                                borderRadius: BorderRadius.circular(18),
                                decoration: const InputDecoration(
                                  labelText: 'Unit',
                                ),
                                items: units.map((x) {
                                  return DropdownMenuItem(
                                    value: x,
                                    child: Text(x),
                                  );
                                }).toList(),
                                onChanged: (v) => ss(() => e['unit'] = v),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        heading('Pricing'),
                        TextFormField(
                          initialValue: '${e['price']}',
                          decoration: const InputDecoration(
                            labelText: 'Estimated unit price',
                            prefixText: '\u20B9 ',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          validator: (v) => validateNumber(v),
                          onSaved: (v) => e['price'] = number(v),
                        ),
                        if (!stock) ...[
                          const SizedBox(height: 14),
                          TextFormField(
                            initialValue: e['actual']?.toString() ?? '',
                            decoration: const InputDecoration(
                              labelText: 'Actual unit price',
                              prefixText: '\u20B9 ',
                              helperText: 'Optional',
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            validator: (v) => validateNumber(
                              v,
                              optional: true,
                            ),
                            onSaved: (v) => e['actual'] =
                                v == null || v.trim().isEmpty
                                    ? null
                                    : number(v),
                          ),
                        ],
                        const SizedBox(height: 20),
                        heading('Additional details'),
                        TextFormField(
                          initialValue: e['note'],
                          maxLines: 2,
                          decoration: decoration(
                            'Notes',
                            Icons.notes_outlined,
                          ),
                          onSaved: (v) => e['note'] = v,
                        ),
                        if (!stock) ...[
                          const SizedBox(height: 12),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            secondary: const Icon(Icons.flag_outlined),
                            title: const Text('Priority item'),
                            subtitle: const Text('Important purchase'),
                            value: e['priority'] == true,
                            onChanged: (v) => ss(() => e['priority'] = v),
                          ),
                        ],
                        if (stock) ...[
                          const SizedBox(height: 14),
                          TextFormField(
                            initialValue: '${e['low']}',
                            decoration: decoration(
                              'Low stock threshold',
                              Icons.warning_amber_rounded,
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            validator: (v) => validateNumber(v),
                            onSaved: (v) => e['low'] = number(v),
                          ),
                          const SizedBox(height: 14),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: e['expiry'] == ''
                                  ? scheme.surfaceContainerHighest
                                  : scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: ListTile(
                              leading: const Icon(
                                Icons.calendar_month_outlined,
                              ),
                              title: Text(
                                e['expiry'] == ''
                                    ? 'Set expiry date'
                                    : e['expiry'],
                              ),
                              trailing: e['expiry'] == ''
                                  ? const Icon(Icons.chevron_right)
                                  : IconButton(
                                      icon: const Icon(Icons.close),
                                      onPressed: () => ss(
                                        () => e['expiry'] = '',
                                      ),
                                    ),
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: d,
                                  initialDate: DateTime.tryParse(
                                        e['expiry'].toString(),
                                      ) ??
                                      DateTime.now(),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2100),
                                );

                                if (date != null && d.mounted) {
                                  ss(() {
                                    e['expiry'] =
                                        date.toIso8601String().substring(0, 10);
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(d),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Save item'),
                  onPressed: () {
                    if (form.currentState!.validate()) {
                      form.currentState!.save();
                      Navigator.pop(d, e);
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> add(BuildContext c, {M? seed, bool stock = false}) async {
    final e = await editor(c,
        item: seed == null
            ? null
            : {...seed, 'id': uid(), 'done': false, 'actual': null},
        stock: stock);
    if (e != null)
      save(() {
        if (stock) {
          data['pantry'] = [...pantry, e];
        } else {
          putItems([...items, e]);
        }
      });
  }

  Future<void> edit(BuildContext c, M e, {bool stock = false}) async {
    final v = await editor(c, item: e, stock: stock);
    if (v != null)
      save(() {
        final a = stock ? pantry : items;
        final i = a.indexWhere((x) => x['id'] == e['id']);
        if (i >= 0) a[i] = v;
        if (stock) {
          data['pantry'] = a;
        } else {
          putItems(a);
        }
      });
  }

  void update(M e, M changes, {bool stock = false}) => save(() {
        final a = stock ? pantry : items;
        final i = a.indexWhere((x) => x['id'] == e['id']);
        if (i >= 0) a[i] = {...a[i], ...changes};
        if (stock) {
          data['pantry'] = a;
        } else {
          putItems(a);
        }
      });
  Future<void> checkout(BuildContext c) async {
    final bought = items.where((e) => e['done'] == true).toList();
    if (bought.isEmpty) {
      toast(c, 'Check off purchased items first');
      return;
    }
    String store = stores.isEmpty ? 'Local market' : stores.first,
        date = today();
    bool stock = false;
    final ok = await showDialog<bool>(
        context: c,
        builder: (d) => StatefulBuilder(
            builder: (d, ss) => AlertDialog(
                    title: const Text('Complete shopping trip'),
                    content: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(
                          '${bought.length} items \u00B7 ${money(total(bought, actual: true))}'),
                      TextFormField(
                          initialValue: store,
                          decoration: const InputDecoration(labelText: 'Store'),
                          onChanged: (v) => store = v),
                      ListTile(
                          title: Text(date),
                          onTap: () async {
                            final x = await showDatePicker(
                                context: d,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime.now());
                            if (x != null)
                              ss(() =>
                                  date = x.toIso8601String().substring(0, 10));
                          }),
                      SwitchListTile(
                          title: const Text('Add to pantry'),
                          value: stock,
                          onChanged: (v) => ss(() => stock = v))
                    ]),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(d, false),
                          child: const Text('Cancel')),
                      FilledButton(
                          onPressed: () => Navigator.pop(d, true),
                          child: const Text('Complete'))
                    ])));
    if (ok == true)
      save(() {
        store = store.trim().isEmpty ? 'Local market' : store.trim();
        data['stores'] = {...stores, store}.toList();
        data['history'] = [
          {
            'id': uid(),
            'date': date,
            'store': store,
            'name': active['name'],
            'items': bought
          },
          ...history
        ];
        if (stock)
          data['pantry'] = [
            ...pantry,
            ...bought.map((e) => {
                  ...e,
                  'id': uid() + e['id'].toString(),
                  'expiry': '',
                  'low': 1
                })
          ];
        putItems(items.where((e) => e['done'] != true).toList());
      });
  }

  Widget card(Widget child) =>
      Card(child: Padding(padding: const EdgeInsets.all(16), child: child));
  Widget searchBox() => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
          onChanged: (v) => setState(() => query = v),
          decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search), hintText: 'Search products')));
  Widget empty(String s) => Padding(
      padding: const EdgeInsets.all(28),
      child: Center(child: Text(s, textAlign: TextAlign.center)));
  Widget itemTile(
    BuildContext c,
    M e, {
    bool stock = false,
  }) {
    final theme = Theme.of(c);
    final scheme = theme.colorScheme;

    final done = !stock && e['done'] == true;
    final qty = number(e['qty']);
    final price = number(e['price']);

    final expiry = (e['expiry'] ?? '').toString();

    final low = stock && qty <= number(e['low']);

    final expired =
        stock && expiry.isNotEmpty && expiry.compareTo(today()) <= 0;

    final favourite = List<String>.from(data['favorites']).contains(e['name']);

    void changeQuantity(double change) {
      final next = qty + change;

      if (next < (stock ? 0 : 0.01)) return;
      HapticFeedback.selectionClick();
      update(
        e,
        {'qty': next},
        stock: stock,
      );
    }

    Widget quantityButton(
      IconData icon,
      VoidCallback callback,
    ) {
      return IconButton(
        visualDensity: VisualDensity.compact,
        iconSize: 19,
        onPressed: callback,
        icon: Icon(icon),
      );
    }

    Widget tag(String label, Color color) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 9,
          vertical: 5,
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return AnimatedContainer(
      key: ValueKey(e['id']),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: done ? scheme.surfaceContainerLow : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: done
              ? scheme.primary.withOpacity(0.35)
              : scheme.outlineVariant.withOpacity(0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (!stock)
                Checkbox(
                  value: done,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  onChanged: (v) => update(e, {'done': v}),
                ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                      expired ? scheme.errorContainer : scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Icon(
                    done
                        ? Icons.check_rounded
                        : expired
                            ? Icons.warning_amber_rounded
                            : stock
                                ? Icons.inventory_2_outlined
                                : Icons.shopping_bag_outlined,
                    key: ValueKey('$done-$expired'),
                    color: expired
                        ? scheme.onErrorContainer
                        : scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => edit(c, e, stock: stock),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 220),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color:
                              done ? scheme.onSurfaceVariant : scheme.onSurface,
                          decoration: done
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                        child: Text(e['name']),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${money(price)}/${e['unit']}',
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (favourite)
                const Icon(
                  Icons.favorite,
                  color: Colors.redAccent,
                  size: 17,
                ),
              PopupMenuButton<String>(
                onSelected: (v) async {
                  if (v == 'delete') {
                    if (await confirm(
                      c,
                      'Delete ${e['name']}?',
                    )) {
                      save(() {
                        final a = (stock ? pantry : items)
                            .where(
                              (x) => x['id'] != e['id'],
                            )
                            .toList();

                        if (stock) {
                          data['pantry'] = a;
                        } else {
                          putItems(a);
                        }
                      });
                    }
                  } else if (v == 'favorite') {
                    save(() {
                      final a = List<String>.from(
                        data['favorites'],
                      );

                      if (a.contains(e['name'])) {
                        a.remove(e['name']);
                      } else {
                        a.add(e['name']);
                      }

                      data['favorites'] = a;
                    });
                  } else if (v == 'list') {
                    await add(c, seed: e);
                  } else {
                    await edit(c, e, stock: stock);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit item'),
                  ),
                  const PopupMenuItem(
                    value: 'favorite',
                    child: Text('Toggle favourite'),
                  ),
                  if (stock)
                    const PopupMenuItem(
                      value: 'list',
                      child: Text('Add to shopping list'),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete item'),
                  ),
                ],
              ),
            ],
          ),
          if (low || expired || e['priority'] == true || expiry.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (e['priority'] == true) tag('Priority', Colors.orange),
                if (low) tag('Low stock', Colors.orange),
                if (expired) tag('Expired / due', scheme.error),
                if (expiry.isNotEmpty) tag('Expiry: $expiry', scheme.primary),
              ],
            ),
          ],
          if ((e['note'] ?? '').toString().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              e['note'],
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 10),
          const Divider(),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    quantityButton(
                      Icons.remove,
                      () => changeQuantity(-1),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: animation,
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        '${qty % 1 == 0 ? qty.toInt() : qty} '
                        '${e['unit']}',
                        key: ValueKey(qty),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    quantityButton(
                      Icons.add,
                      () => changeQuantity(1),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Text(
                    money(
                      qty *
                          number(
                            done ? e['actual'] ?? e['price'] : e['price'],
                          ),
                    ),
                    key: ValueKey(
                      '$qty-$price-$done-${e['actual']}',
                    ),
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget shopping(BuildContext c) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
              child: DropdownButtonFormField<int>(
                  borderRadius: BorderRadius.circular(18),
                  decoration: const InputDecoration(
                    labelText: 'Shopping list',
                    prefixIcon: Icon(Icons.shopping_basket_outlined),
                  ),
                  isExpanded: true,
                  value: selected,
                  items: List.generate(
                      lists.length,
                      (i) => DropdownMenuItem(
                          value: i, child: Text(lists[i]['name']))),
                  onChanged: (v) => setState(() => selected = v!))),
          IconButton(
              onPressed: () async {
                final n = await ask(c, 'New shopping list');
                if (n != null && n.isNotEmpty)
                  save(() {
                    data['lists'] = [
                      ...lists,
                      {'name': n, 'items': []}
                    ];
                    selected = lists.length - 1;
                  });
              },
              icon: const Icon(Icons.add)),
          PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'rename') {
                  final n =
                      await ask(c, 'Rename list', initial: active['name']);
                  if (n != null && n.isNotEmpty)
                    save(() {
                      final a = lists;
                      a[selected]['name'] = n;
                      data['lists'] = a;
                    });
                } else if (v == 'share') {
                  await Share.share(items
                      .map((e) =>
                          '${e['done'] == true ? '\u2713' : '\u25CB'} ${e['name']} \u2014 ${e['qty']} ${e['unit']}')
                      .join('\n'));
                } else if (lists.length > 1 &&
                    await confirm(c, 'Delete this list?'))
                  save(() {
                    final a = lists;
                    a.removeAt(selected);
                    data['lists'] = a;
                    selected = 0;
                  });
              },
              itemBuilder: (_) => const [
                    PopupMenuItem(value: 'rename', child: Text('Rename')),
                    PopupMenuItem(value: 'share', child: Text('Share list')),
                    PopupMenuItem(value: 'delete', child: Text('Delete list'))
                  ])
        ]),
        card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('ESTIMATED TOTAL'),
          Text(money(total(items)),
              style: Theme.of(c).textTheme.headlineMedium),
          const SizedBox(height: 12),
          LinearProgressIndicator(
              value: items.isEmpty
                  ? 0
                  : items.where((e) => e['done'] == true).length /
                      items.length),
          Text(
              '${items.where((e) => e['done'] == true).length} of ${items.length} purchased')
        ])),
        searchBox(),
        DropdownButtonFormField<String>(
            isExpanded: true,
            borderRadius: BorderRadius.circular(18),
            decoration: const InputDecoration(
              labelText: 'Filter by category',
              prefixIcon: Icon(Icons.filter_list_rounded),
            ),
            value: filter,
            items: ['All', ...categories]
                .map((x) => DropdownMenuItem(value: x, child: Text(x)))
                .toList(),
            onChanged: (v) => setState(() => filter = v!)),
        if (items.isEmpty)
          empty('Your basket is empty. Add your first grocery item.'),
        for (final cat in categories)
          if (items.any((e) => e['cat'] == cat && match(e))) ...[
            Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Text(cat.toUpperCase(),
                    style: Theme.of(c).textTheme.labelLarge)),
            ...items
                .where((e) => e['cat'] == cat && match(e))
                .map((e) => itemTile(c, e))
          ],
        FilledButton.icon(
            onPressed: () => checkout(c),
            icon: const Icon(Icons.check),
            label: const Text('Complete shopping')),
        const SizedBox(height: 16),
        Text('Quick add', style: Theme.of(c).textTheme.titleLarge),
        Wrap(
            spacing: 8,
            children: suggestions
                .take(15)
                .map((e) => ActionChip(
                    label: Text(e['name']),
                    avatar: const Icon(Icons.add, size: 16),
                    onPressed: () => add(c, seed: e)))
                .toList())
      ]);
  List<M> get suggestions {
    final by = <String, M>{};
    final counts = <String, int>{};
    for (final e in [...past, ...lists.expand((l) => maps(l['items']))]) {
      final k = e['name'].toString().toLowerCase();
      by.putIfAbsent(k, () => e);
      counts[k] = (counts[k] ?? 0) + 1;
    }
    final fav = List<String>.from(data['favorites']);
    final a = by.values.toList();
    a.sort((x, y) {
      final f =
          (fav.contains(y['name']) ? 1 : 0) - (fav.contains(x['name']) ? 1 : 0);
      return f != 0
          ? f
          : counts[y['name'].toString().toLowerCase()]!
              .compareTo(counts[x['name'].toString().toLowerCase()]!);
    });
    return a;
  }

  Widget historyPage(BuildContext c) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        searchBox(),
        if (history.isEmpty) empty('Completed shopping trips appear here.'),
        for (final h in history.where((h) =>
            '${h['store']} ${h['date']} ${h['items']}'
                .toLowerCase()
                .contains(query.toLowerCase())))
          Card(
              child: ExpansionTile(
                  title: Text(
                      '${h['store']} \u00B7 ${money(total(maps(h['items']), actual: true))}'),
                  subtitle: Text(
                      '${h['date']} \u00B7 ${maps(h['items']).length} items'),
                  children: [
                for (final e in maps(h['items']))
                  ListTile(
                      title: Text(e['name']),
                      subtitle: Text('${e['qty']} ${e['unit']}'),
                      trailing: Text(money(number(e['qty']) *
                          number(e['actual'] ?? e['price']))),
                      onTap: () async {
                        final v = await editor(c, item: e);
                        if (v != null)
                          save(() {
                            final a = history;
                            final trip =
                                a.firstWhere((x) => x['id'] == h['id']);
                            final b = maps(trip['items']);
                            b[b.indexWhere((x) => x['id'] == e['id'])] = v;
                            trip['items'] = b;
                            data['history'] = a;
                          });
                      }),
                Wrap(children: [
                  TextButton(
                      onPressed: () => save(() {
                            data['lists'] = [
                              ...lists,
                              {
                                'name': '${h['name']} (copy)',
                                'items': maps(h['items'])
                                    .map((e) => {
                                          ...e,
                                          'id': uid() + e['id'].toString(),
                                          'done': false,
                                          'actual': null
                                        })
                                    .toList()
                              }
                            ];
                            selected = lists.length - 1;
                            tab = 1;
                            query = '';
                          }),
                      child: const Text('Reuse list')),
                  TextButton(
                      onPressed: () async {
                        if (await confirm(c, 'Delete purchase record?'))
                          save(() => data['history'] = history
                              .where((x) => x['id'] != h['id'])
                              .toList());
                      },
                      child: const Text('Delete trip'))
                ])
              ]))
      ]);
  Widget insights(BuildContext c) {
    final month = today().substring(0, 7);
    final p =
        past.where((e) => e['date'].toString().startsWith(month)).toList();
    final spent = total(p, actual: true), budget = number(data['budget']);
    final groups = <String, double>{};
    for (final e in p) {
      final k = e['cat'].toString();
      groups[k] = (groups[k] ?? 0) +
          number(e['qty']) * number(e['actual'] ?? e['price']);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('THIS MONTH \u00B7 $month'),
        Text(money(spent), style: Theme.of(c).textTheme.headlineLarge),
        if (budget > 0) ...[
          LinearProgressIndicator(
              value: (spent / budget).clamp(0, 1).toDouble()),
          Text('${money(budget - spent)} remaining')
        ],
        TextButton(
            onPressed: () async {
              final v = await ask(c, 'Monthly budget (\u20B9)',
                  initial: '$budget', numeric: true);
              if (v != null && number(v) >= 0)
                save(() => data['budget'] = number(v));
            },
            child: const Text('Set budget'))
      ])),
      card(Column(children: [
        for (final days in [1, 7, 30, 365])
          ListTile(
              title: Text('Last $days day${days == 1 ? '' : 's'}'),
              trailing: Text(money(total(
                  past
                      .where((e) =>
                          e['date'].toString().compareTo(DateTime.now()
                              .subtract(Duration(days: days - 1))
                              .toIso8601String()
                              .substring(0, 10)) >=
                          0)
                      .toList(),
                  actual: true))))
      ])),
      Text('Category spending', style: Theme.of(c).textTheme.titleLarge),
      for (final e in groups.entries)
        Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${e.key} \u00B7 ${money(e.value)}'),
              LinearProgressIndicator(value: spent == 0 ? 0 : e.value / spent)
            ])),
      const SizedBox(height: 16),
      Text('Product price history', style: Theme.of(c).textTheme.titleLarge),
      searchBox(),
      for (final e in suggestions.where((e) => match(e)))
        Card(
            child: ExpansionTile(title: Text(e['name']), children: [
          for (final x in past.where((x) =>
              x['name'].toString().toLowerCase() ==
              e['name'].toString().toLowerCase()))
            ListTile(
                title: Text('${x['store']} \u00B7 ${x['date']}'),
                trailing: Text(
                    '${money(number(x['actual'] ?? x['price']))}/${x['unit']}'))
        ]))
    ]);
  }

  Widget pantryPage(BuildContext c) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        searchBox(),
        if (pantry.isEmpty)
          empty('Track what is at home, including expiry and low stock.'),
        ...pantry.where(match).map((e) => itemTile(c, e, stock: true))
      ]);
  Future<void> export(BuildContext c, bool backup) async {
    try {
      final dir = await getTemporaryDirectory();
      final f = File('${dir.path}/grove_${today()}.${backup ? 'json' : 'csv'}');
      String csv(dynamic v) => '"${v.toString().replaceAll('"', '""')}"';
      await f.writeAsString(backup
          ? jsonEncode(data)
          : [
              [
                'Date',
                'Store',
                'Product',
                'Category',
                'Quantity',
                'Unit',
                'Unit price',
                'Total'
              ],
              ...past.map((e) => [
                    e['date'],
                    e['store'],
                    e['name'],
                    e['cat'],
                    e['qty'],
                    e['unit'],
                    e['actual'] ?? e['price'],
                    number(e['qty']) * number(e['actual'] ?? e['price'])
                  ])
            ].map((r) => r.map(csv).join(',')).join('\n'));
      await Share.shareXFiles([XFile(f.path)]);
    } catch (e) {
      if (c.mounted) toast(c, 'Export failed: $e');
    }
  }

  Future<void> restore(BuildContext c) async {
    try {
      final r = await FilePicker.platform.pickFiles(
          type: FileType.custom, allowedExtensions: ['json'], withData: true);
      if (r == null) return;
      final f = r.files.single;
      final m = Map<String, dynamic>.from(jsonDecode(f.bytes != null
          ? utf8.decode(f.bytes!)
          : await File(f.path!).readAsString()));
      for (final k in [
        'lists',
        'history',
        'pantry',
        'categories',
        'stores',
        'favorites'
      ]) {
        if (m[k] is! List) throw const FormatException('Invalid backup');
      }
      if (maps(m['lists']).isEmpty ||
          !List<String>.from(m['categories']).contains('Other'))
        throw const FormatException('Invalid backup');
      for (final l in [...maps(m['lists']), ...maps(m['history'])]) {
        maps(l['items']);
      }
      maps(m['pantry']);
      if (!c.mounted) return;
      if (await confirm(c, 'Replace all current Grove data?'))
        save(() {
          data = m;
          selected = 0;
          filter = 'All';
          query = '';
        });
    } catch (e) {
      if (c.mounted) toast(c, 'Restore failed: $e');
    }
  }

  Widget settings(BuildContext c) => Column(children: [
        ListTile(
            title: const Text('Appearance'),
            trailing: DropdownButton<String>(
                value: data['theme'],
                items: ['system', 'light', 'dark']
                    .map((x) => DropdownMenuItem(value: x, child: Text(x)))
                    .toList(),
                onChanged: (v) => save(() => data['theme'] = v))),
        ExpansionTile(title: const Text('Categories'), children: [
          for (final x in categories)
            ListTile(
                title: Text(x),
                trailing: x == 'Other'
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          if (await confirm(c, 'Move items in $x to Other?'))
                            save(() {
                              data['categories'] =
                                  categories.where((v) => v != x).toList();
                              for (final key in ['lists', 'history']) {
                                final a = maps(data[key]);
                                for (final l in a) {
                                  final b = maps(l['items']);
                                  for (final e in b) {
                                    if (e['cat'] == x) e['cat'] = 'Other';
                                  }
                                  l['items'] = b;
                                }
                                data[key] = a;
                              }
                              final a = pantry;
                              for (final e in a) {
                                if (e['cat'] == x) e['cat'] = 'Other';
                              }
                              data['pantry'] = a;
                              filter = 'All';
                            });
                        })),
          TextButton(
              onPressed: () async {
                final v = await ask(c, 'New category');
                if (v != null && v.isNotEmpty && v != 'All')
                  save(() => data['categories'] = {...categories, v}.toList());
              },
              child: const Text('Add category'))
        ]),
        ExpansionTile(title: const Text('Stores'), children: [
          for (final s in stores) ListTile(title: Text(s)),
          TextButton(
              onPressed: () async {
                final v = await ask(c, 'New store');
                if (v != null && v.isNotEmpty)
                  save(() => data['stores'] = {...stores, v}.toList());
              },
              child: const Text('Add store'))
        ]),
        ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: const Text('Export purchase CSV'),
            onTap: () => export(c, false)),
        ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: const Text('Share JSON backup'),
            onTap: () => export(c, true)),
        ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Restore backup'),
            onTap: () => restore(c))
      ]);

  Widget home(BuildContext c) {
    final theme = Theme.of(c);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final completed = items
        .where(
          (e) => e['done'] == true,
        )
        .length;

    final lowStock = pantry
        .where(
          (e) => number(e['qty']) <= number(e['low']),
        )
        .length;

    final month = today().substring(0, 7);

    final monthlyPurchases = past
        .where(
          (e) => e['date'].toString().startsWith(month),
        )
        .toList();

    final spent = total(monthlyPurchases, actual: true);
    final budget = number(data['budget']);

    final progress = items.isEmpty ? 0.0 : completed / items.length;

    void navigate(int index) {
      setState(() {
        tab = index;
        query = '';
        filter = 'All';
      });
    }

    Widget statCard({
      required String title,
      required String value,
      required String subtitle,
      required IconData icon,
      required Color color,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.13),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    value,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Welcome header
        const SizedBox(height: 12),

        Text(
          'YOUR EVERYDAY ESSENTIALS',
          style: TextStyle(
            color: scheme.primary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Fresh starts here.',
          style: theme.textTheme.headlineMedium,
        ),

        const SizedBox(height: 6),

        Text(
          'Shop smarter. Waste less. Stay organised.',
          style: TextStyle(
            color: scheme.onSurfaceVariant,
            fontSize: 14,
          ),
        ),

        const SizedBox(height: 24),

        // Main shopping basket card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [
                      Color(0xFF254D30),
                      Color(0xFF17351F),
                    ]
                  : const [
                      Color(0xFFDAEDD7),
                      Color(0xFFBBDCB9),
                    ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'CURRENT BASKET',
                    style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? const Color(0xFFC3DEC1)
                          : const Color(0xFF386641),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.shopping_basket_outlined,
                      color: isDark ? Colors.white : const Color(0xFF285535),
                      size: 28,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                money(total(items)),
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -2,
                  color: isDark ? Colors.white : const Color(0xFF173B22),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${items.length} items in ${active['name']}',
                style: TextStyle(
                  color: isDark
                      ? const Color(0xFFC3DEC1)
                      : const Color(0xFF426B48),
                ),
              ),
              const SizedBox(height: 22),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor: Colors.black.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDark ? const Color(0xFFA5D6A7) : const Color(0xFF38754A),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$completed of ${items.length} items purchased',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? const Color(0xFFC3DEC1)
                      : const Color(0xFF426B48),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => navigate(1),
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: const Text('Open shopping list'),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 26),

        // Quick overview
        Text(
          'Your overview',
          style: theme.textTheme.titleLarge,
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            statCard(
              title: 'Pantry',
              value: '${pantry.length}',
              subtitle: '$lowStock low stock',
              icon: Icons.inventory_2_outlined,
              color: const Color(0xFF609966),
              onTap: () => navigate(4),
            ),
            const SizedBox(width: 12),
            statCard(
              title: 'Shopping trips',
              value: '${history.length}',
              subtitle: 'Purchase history',
              icon: Icons.receipt_long_outlined,
              color: const Color(0xFFC28B42),
              onTap: () => navigate(2),
            ),
          ],
        ),

        const SizedBox(height: 22),

        // Spending card
        Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => navigate(3),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.account_balance_wallet_outlined,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Monthly spending',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    money(spent),
                    style: theme.textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  if (budget > 0) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: (spent / budget).clamp(0.0, 1.0).toDouble(),
                        minHeight: 7,
                        color:
                            spent > budget ? Colors.redAccent : scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      spent > budget
                          ? '${money(spent - budget)} over budget'
                          : '${money(budget - spent)} remaining',
                      style: TextStyle(
                        color: spent > budget
                            ? Colors.redAccent
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ] else
                    Text(
                      'Set a monthly budget to track spending.',
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 26),

        // Frequently purchased
        Text(
          'Frequently purchased',
          style: theme.textTheme.titleLarge,
        ),

        const SizedBox(height: 4),

        Text(
          'Quickly add your everyday favourites.',
          style: TextStyle(
            color: scheme.onSurfaceVariant,
          ),
        ),

        const SizedBox(height: 12),

        if (suggestions.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 30,
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.eco_outlined,
                      size: 32,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nothing here yet',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Complete your first shopping trip and '
                    'your favourite products will appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => navigate(1),
                    icon: const Icon(Icons.add),
                    label: const Text('Start shopping'),
                  ),
                ],
              ),
            ),
          ),

        for (final e in suggestions.take(10))
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 5,
              ),
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.shopping_bag_outlined,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              title: Text(
                e['name'],
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                '${e['cat']} \u00B7 '
                '${money(number(e['price']))}/${e['unit']}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.add_circle_outline),
                color: scheme.primary,
                onPressed: () => add(c, seed: e),
              ),
            ),
          ),

        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Grove',
      themeMode: data['theme'] == 'dark'
          ? ThemeMode.dark
          : data['theme'] == 'light'
              ? ThemeMode.light
              : ThemeMode.system,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      home: Builder(
        builder: (c) {
          final scheme = Theme.of(c).colorScheme;

          final pages = [
            home,
            shopping,
            historyPage,
            insights,
            pantryPage,
            settings,
          ];

          return Scaffold(
            appBar: AppBar(
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.eco_outlined,
                      color: scheme.onPrimaryContainer,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'grove.',
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.5,
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Settings',
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () {
                    setState(() {
                      tab = 5;
                      query = '';
                      filter = 'All';
                    });
                  },
                ),
                const SizedBox(width: 8),
              ],
            ),
            body: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 650,
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    reverseDuration: const Duration(milliseconds: 180),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.035),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: ListView(
                      key: ValueKey(tab),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        8,
                        20,
                        100,
                      ),
                      children: [
                        pages[tab](c),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            floatingActionButton: tab == 1 || tab == 4
                ? FloatingActionButton.extended(
                    onPressed: () => add(
                      c,
                      stock: tab == 4,
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Add item'),
                  )
                : null,
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: scheme.outlineVariant,
                    width: 0.6,
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 650,
                    ),
                    child: NavigationBar(
                      selectedIndex: tab == 5 ? 0 : tab,
                      onDestinationSelected: (v) {
                        setState(() {
                          tab = v;
                          query = '';
                          filter = 'All';
                        });
                      },
                      destinations: const [
                        NavigationDestination(
                          icon: Icon(Icons.home_outlined),
                          selectedIcon: Icon(Icons.home_rounded),
                          label: 'Home',
                        ),
                        NavigationDestination(
                          icon: Icon(
                            Icons.shopping_basket_outlined,
                          ),
                          selectedIcon: Icon(
                            Icons.shopping_basket,
                          ),
                          label: 'List',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.history_outlined),
                          selectedIcon: Icon(Icons.history),
                          label: 'History',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.bar_chart_outlined),
                          selectedIcon: Icon(Icons.bar_chart),
                          label: 'Insights',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.inventory_2_outlined),
                          selectedIcon: Icon(Icons.inventory_2),
                          label: 'Pantry',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  ThemeData theme(Brightness b) {
    final isDark = b == Brightness.dark;

    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF38754A),
      brightness: b,
      surface: isDark ? const Color(0xFF111812) : const Color(0xFFF7F9F5),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          isDark ? const Color(0xFF111812) : const Color(0xFFF7F9F5),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 64,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark ? const Color(0xFF1D281F) : Colors.white,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: isDark ? const Color(0xFF304034) : const Color(0xFFE4EAE2),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF19221B) : Colors.white,
        indicatorColor:
            isDark ? const Color(0xFF34583B) : const Color(0xFFD7EBD6),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF30683F),
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: const Color(0xFF30683F),
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF202C23) : const Color(0xFFEDF2EB),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: scheme.primary,
            width: 1.5,
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.5,
        ),
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          height: 1.4,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 0.7,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
