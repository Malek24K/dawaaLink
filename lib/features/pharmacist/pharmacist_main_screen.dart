import 'package:flutter/material.dart';
import '../../firebase_service.dart';
import '../../models.dart';
import '../../core/errors.dart';
import '../../core/helpers.dart';
import '../../core/widgets/app_notice.dart';
import '../../core/widgets/async_data.dart';
import '../../core/widgets/filter_results_layout.dart';
import '../../core/widgets/dawaa_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/reservation_card.dart';
import '../profile/profile_screen.dart';
import 'inventory_tab.dart';

class PharmacistMainScreen extends StatelessWidget {
  final String pharmacyId;
  const PharmacistMainScreen({super.key, required this.pharmacyId});
  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('إدارة الصيدلية'),
        actions: [
          IconButton(
            tooltip: 'حسابي والإعدادات',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
            icon: const Icon(Icons.person_outline),
          ),
        ],
        bottom: TabBar(
          tabs: [Tab(height: 50 + MediaQuery.textScalerOf(context).scale(15) * 1.4, icon: const Icon(Icons.receipt_long_outlined), text: 'الطلبات'),
            Tab(height: 50 + MediaQuery.textScalerOf(context).scale(15) * 1.4, icon: const Icon(Icons.inventory_2_outlined), text: 'المخزون'),
            Tab(height: 50 + MediaQuery.textScalerOf(context).scale(15) * 1.4, icon: const Icon(Icons.local_pharmacy_outlined), text: 'الصيدلية')],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: AsyncData<Pharmacy?>(
            sourceKey: pharmacyId,
            streamFactory: () => FirebaseService.getPharmacistPharmacy(pharmacyId),
            builder: (context, pharmacy) {
              if (pharmacy == null) {
                return const EmptyState(
                  title: 'ملف الصيدلية غير موجود',
                  message: 'تواصل مع مسؤول المنصة لإصلاح ارتباط الحساب بالصيدلية.',
                );
              }
              if (pharmacy.ownerId != FirebaseService.userId) {
                return const EmptyState(title: 'لا تملك صلاحية هذه الصيدلية');
              }
              return TabBarView(
                children: [
                  _PharmacyOrders(pharmacyId: pharmacyId),
                  InventoryTab(pharmacy: pharmacy),
                  _PharmacySettings(pharmacy: pharmacy),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _PharmacyOrders extends StatefulWidget {
  final String pharmacyId;
  const _PharmacyOrders({required this.pharmacyId});
  @override
  State<_PharmacyOrders> createState() => _PharmacyOrdersState();
}

class _PharmacyOrdersState extends State<_PharmacyOrders> {
  ReservationStatus? _status;
  bool _activeOnly = true;
  @override
  Widget build(BuildContext context) => AsyncData<List<Reservation>>(
    sourceKey: widget.pharmacyId,
    streamFactory: () => FirebaseService.getPharmacyOrders(widget.pharmacyId),
    builder: (context, orders) {
      final rows = orders
          .where((o) => _status != null
          ? o.status == _status
          : !_activeOnly || o.status.isActive)
          .toList();
      return FilterResultsLayout(
        filters: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ChoiceChip(
                    label: Text('نشطة (${orders.where((o) => o.status.isActive).length})'),
                    selected: _activeOnly && _status == null,
                    onSelected: (_) => setState(() {
                      _activeOnly = true;
                      _status = null;
                    }),
                  ),
                  for (final status in [
                    ReservationStatus.reserved,
                    ReservationStatus.preparing,
                    ReservationStatus.ready,
                  ])
                    ChoiceChip(
                      label: Text(status.label),
                      selected: _status == status,
                      onSelected: (_) => setState(() {
                        _status = status;
                        _activeOnly = false;
                      }),
                    ),
                  ChoiceChip(
                    label: const Text('السجل الكامل'),
                    selected: !_activeOnly && _status == null,
                    onSelected: (_) => setState(() {
                      _activeOnly = false;
                      _status = null;
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
        results: rows.isEmpty
            ? const EmptyState(title: 'لا توجد طلبات في هذا القسم')
            : ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          itemCount: rows.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, index) => _PharmacistOrderCard(
            key: ValueKey(rows[index].id),
            order: rows[index],
          ),
        ),
      );
    },
  );
}

class _PharmacistOrderCard extends StatefulWidget {
  final Reservation order;
  const _PharmacistOrderCard({super.key, required this.order});
  @override
  State<_PharmacistOrderCard> createState() => _PharmacistOrderCardState();
}

class _PharmacistOrderCardState extends State<_PharmacistOrderCard> {
  bool _busy = false;
  Future<void> _change(ReservationStatus next) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      bool confirmed = true;
      if (next == ReservationStatus.rejected || next == ReservationStatus.delivered) {
        confirmed = await confirmAction(
          context,
          title: next == ReservationStatus.rejected
              ? 'الاعتذار عن الطلب؟'
              : 'تأكيد استلام العميل',
          message: next == ReservationStatus.rejected
              ? 'سيُحفظ الاعتذار في السجل وتُعاد الكمية التي خصمها النظام إلى المخزون.'
              : widget.order.requiresPrescription
              ? 'أؤكد أنني تحققت من الوصفة وصلاحية الصرف، وأن العميل استلم الطلب فعلياً.'
              : 'هل استلم العميل الطلب فعلياً؟',
          confirmLabel: next == ReservationStatus.rejected
              ? 'تأكيد الاعتذار'
              : 'تأكيد الاستلام',
        );
      }
      if (!confirmed || !mounted) return;
      await FirebaseService.updateReservationStatus(
        widget.order.id,
        next,
        prescriptionVerified: next == ReservationStatus.delivered &&
            widget.order.requiresPrescription,
      );
    } catch (error) {
      if (mounted) showError(context, friendlyError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return ReservationCard(
      order: order,
      showCustomer: true,
      actions: [
        if (order.userPhone != null && order.userPhone!.isNotEmpty)
          OutlinedButton.icon(
            onPressed: _busy ? null : () => callPhone(context, order.userPhone!),
            icon: const Icon(Icons.phone_outlined),
            label: const Text('اتصال بالعميل'),
          ),
        if (order.status == ReservationStatus.reserved)
          FilledButton(
            onPressed: _busy ? null : () => _change(ReservationStatus.preparing),
            child: Text(_busy ? 'جارٍ التنفيذ…' : 'قبول وتجهيز'),
          ),
        if (order.status == ReservationStatus.preparing)
          FilledButton(
            onPressed: _busy ? null : () => _change(ReservationStatus.ready),
            child: Text(_busy ? 'جارٍ التنفيذ…' : 'جاهز للاستلام'),
          ),
        if (order.status == ReservationStatus.ready)
          FilledButton(
            onPressed: _busy ? null : () => _change(ReservationStatus.delivered),
            child: Text(_busy ? 'جارٍ التنفيذ…' : 'تأكيد الاستلام'),
          ),
        if (order.status.isActive)
          OutlinedButton(
            onPressed: _busy ? null : () => _change(ReservationStatus.rejected),
            child: const Text('اعتذار عن الطلب'),
          ),
      ],
    );
  }
}

class _PharmacySettings extends StatefulWidget {
  final Pharmacy pharmacy;
  const _PharmacySettings({required this.pharmacy});
  @override
  State<_PharmacySettings> createState() => _PharmacySettingsState();
}

class _PharmacySettingsState extends State<_PharmacySettings> {
  bool _busy = false;
  String? _error;
  Future<void> _update({bool? isOpen, bool? hasDelivery}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await FirebaseService.updatePharmacyStatus(
        widget.pharmacy.id,
        isOpen: isOpen,
        hasDelivery: hasDelivery,
      );
    } catch (error) {
      if (mounted) setState(() => _error = friendlyError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      DawaaHero(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const ExcludeSemantics(child: Icon(Icons.local_pharmacy_outlined, size: 40)),
        const SizedBox(height: 16),
        Text(widget.pharmacy.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
        const SizedBox(height: 8),
        Text(widget.pharmacy.area),
      ])),
      const SizedBox(height: 20),
      DawaaCard(
        child: Column(
          children: [
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('استقبال حجوزات جديدة'),
              subtitle: Text(widget.pharmacy.isOpen
                  ? 'الصيدلية ظاهرة كمفتوحة'
                  : 'الصيدلية ظاهرة كمغلقة'),
              value: widget.pharmacy.isOpen,
              onChanged: _busy ? null : (v) => _update(isOpen: v),
            ),
            const Divider(),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('التوصيل بالتنسيق هاتفياً'),
              subtitle: const Text(
                  'لا ينشئ هذا الخيار طلب توصيل أو عنواناً داخل التطبيق.'),
              value: widget.pharmacy.hasDelivery,
              onChanged: _busy ? null : (v) => _update(hasDelivery: v),
            ),
          ],
        ),
      ),
      if (_busy)
        const Padding(
          padding: EdgeInsets.all(20),
          child: LinearProgressIndicator(semanticsLabel: 'جارٍ حفظ التغيير'),
        ),
      if (_error != null) ...[
        const SizedBox(height: 16),
        AppNotice(_error!, isError: true),
      ],
      const SizedBox(height: 20),
      const AppNotice(
          'يُخصم المخزون عند الحجز. لا تُعد خصمه عند التجهيز أو الاستلام. يُعاد تلقائياً عند الاعتذار عن حجز خصمه النظام.'),
      const SizedBox(height: 20),
      OutlinedButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProfileScreen()),
        ),
        icon: const Icon(Icons.manage_accounts_outlined),
        label: const Text('الحساب والإعدادات'),
      ),
    ],
  );
}
