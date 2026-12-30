import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../services/app_state.dart';

class TripSearchRequest {
  final String fromCity;
  final String toCity;
  final DateTime travelDate;
  final bool isOneWay;

  const TripSearchRequest({
    required this.fromCity,
    required this.toCity,
    required this.travelDate,
    required this.isOneWay,
  });
}

class TripSearchScreen extends StatefulWidget {
  final ValueChanged<TripSearchRequest> onSearch;
  final VoidCallback onHomePressed;
  final VoidCallback onTicketsPressed;
  final VoidCallback onAccountPressed;
  final VoidCallback onLogout;

  const TripSearchScreen({
    super.key,
    required this.onSearch,
    required this.onHomePressed,
    required this.onTicketsPressed,
    required this.onAccountPressed,
    required this.onLogout,
  });

  @override
  State<TripSearchScreen> createState() => _TripSearchScreenState();
}

class _TripSearchScreenState extends State<TripSearchScreen> {
  static const List<String> _cities = albrakCities;

  static const List<_PopularRoute> _popularRoutes = [
    _PopularRoute(fromCity: 'حلب', toCity: 'إدلب', price: '٣٩'),
    _PopularRoute(fromCity: 'حلب', toCity: 'دمشق', price: '٨٩'),
  ];

  static const List<String> _weekdays = [
    'الأحد',
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
  ];

  static const List<String> _months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const String _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

  late String _fromCity = _cities.first;
  late String _toCity = _cities[1];
  late DateTime _travelDate;
  bool _isOneWay = true;

  @override
  void initState() {
    super.initState();
    _travelDate = context.read<AppState>().sampleTravelDate;
  }

  String _formatDate(DateTime date) {
    final weekday = _weekdays[date.weekday % 7];
    final day = date.day
        .toString()
        .split('')
        .map((digit) => _arabicDigits[int.parse(digit)])
        .join();
    return '$weekday، $day ${_months[date.month - 1]}';
  }

  Future<void> _selectCity({required bool isOrigin}) async {
    final selectedCity = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 20),
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 8,
                end: 8,
                bottom: 8,
              ),
              child: Text(
                isOrigin ? 'اختر مدينة الانطلاق' : 'اختر مدينة الوصول',
                style: const TextStyle(
                  color: AppTheme.darkText,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ..._cities.map(
              (city) => ListTile(
                title: Text(city),
                trailing: city == (isOrigin ? _fromCity : _toCity)
                    ? const Icon(Icons.check, color: AppTheme.primary)
                    : null,
                onTap: () => Navigator.pop(context, city),
              ),
            ),
          ],
        ),
      ),
    );

    if (selectedCity == null || !mounted) return;
    setState(() {
      if (isOrigin) {
        _fromCity = selectedCity;
      } else {
        _toCity = selectedCity;
      }
    });
  }

  Future<void> _selectDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selectedDate = await showDatePicker(
      context: context,
      locale: const Locale('ar'),
      initialDate: _travelDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 180)),
    );

    if (selectedDate == null || !mounted) return;
    setState(() => _travelDate = selectedDate);
  }

  void _searchTrips() {
    if (_fromCity == _toCity) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('اختر مدينتين مختلفتين')));
      return;
    }

    widget.onSearch(
      TripSearchRequest(
        fromCity: _fromCity,
        toCity: _toCity,
        travelDate: _travelDate,
        isOneWay: _isOneWay,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppTheme.primary,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ColoredBox(
                color: AppTheme.primary,
                child: SizedBox(height: 23, width: double.infinity),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _WelcomeHeader(onLogout: widget.onLogout),
                            _TripSearchPanel(
                              fromCity: _fromCity,
                              toCity: _toCity,
                              travelDateLabel: _formatDate(_travelDate),
                              isOneWay: _isOneWay,
                              onFromCityTap: () => _selectCity(isOrigin: true),
                              onToCityTap: () => _selectCity(isOrigin: false),
                              onDateTap: _selectDate,
                              onJourneyTypeChanged: (value) {
                                setState(() => _isOneWay = value);
                              },
                              onSwapCities: () {
                                setState(() {
                                  final previousFrom = _fromCity;
                                  _fromCity = _toCity;
                                  _toCity = previousFrom;
                                });
                              },
                              onSearch: _searchTrips,
                            ),
                            _PopularRoutes(routes: _popularRoutes),
                            const _TravelReassurance(),
                            const Spacer(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _BottomNavigation(
                onHomePressed: widget.onHomePressed,
                onTicketsPressed: widget.onTicketsPressed,
                onAccountPressed: widget.onAccountPressed,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  final VoidCallback onLogout;

  const _WelcomeHeader({required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 168,
      color: AppTheme.primary,
      padding: const EdgeInsetsDirectional.fromSTEB(24, 14, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            textDirection: TextDirection.ltr,
            children: [
              IconButton(
                onPressed: onLogout,
                tooltip: 'تسجيل الخروج',
                constraints: const BoxConstraints.tightFor(
                  width: 36,
                  height: 36,
                ),
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.logout, color: Colors.white, size: 19),
              ),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SvgIcon('assets/icons/spark.svg', size: 15),
                  const SizedBox(width: 8),
                  const Text(
                    'البراق للسفريات',
                    style: TextStyle(
                      color: Color(0xFFD7ECE4),
                      fontSize: 12,
                      height: 1.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          const FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              'إلى أين رحلتك؟',
              maxLines: 1,
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                height: 1.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const Text(
            'احجز مقعدك وسافر بين المدن بسهولة.',
            textAlign: TextAlign.end,
            style: TextStyle(
              color: Color(0xFFD7ECE4),
              fontSize: 14,
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _TripSearchPanel extends StatelessWidget {
  final String fromCity;
  final String toCity;
  final String travelDateLabel;
  final bool isOneWay;
  final VoidCallback onFromCityTap;
  final VoidCallback onToCityTap;
  final VoidCallback onDateTap;
  final ValueChanged<bool> onJourneyTypeChanged;
  final VoidCallback onSwapCities;
  final VoidCallback onSearch;

  const _TripSearchPanel({
    required this.fromCity,
    required this.toCity,
    required this.travelDateLabel,
    required this.isOneWay,
    required this.onFromCityTap,
    required this.onToCityTap,
    required this.onDateTap,
    required this.onJourneyTypeChanged,
    required this.onSwapCities,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppTheme.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1212352D),
              blurRadius: 16,
              offset: Offset(0, 5),
            ),
          ],
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(14, 13, 14, 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _JourneyTypeChip(
                      label: 'ذهاب فقط',
                      selected: isOneWay,
                      onTap: () => onJourneyTypeChanged(true),
                    ),
                    const SizedBox(width: 8),
                    _JourneyTypeChip(
                      label: 'ذهاب وعودة',
                      selected: !isOneWay,
                      onTap: () => onJourneyTypeChanged(false),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 9),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  children: [
                    _SearchField(
                      label: 'من مدينة',
                      value: fromCity,
                      iconPath: 'assets/icons/target.svg',
                      onTap: onFromCityTap,
                    ),
                    const SizedBox(height: 6),
                    _SearchField(
                      label: 'إلى مدينة',
                      value: toCity,
                      iconPath: 'assets/icons/pin.svg',
                      onTap: onToCityTap,
                    ),
                  ],
                ),
                Positioned(
                  left: 52,
                  top: 38,
                  child: Material(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(color: Color(0xFFC0DCD2)),
                    ),
                    child: InkWell(
                      onTap: onSwapCities,
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 34,
                        height: 34,
                        child: Center(
                          child: _SvgIcon('assets/icons/swap.svg', size: 16),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            _SearchField(
              label: 'تاريخ السفر',
              value: travelDateLabel,
              iconPath: 'assets/icons/calendar.svg',
              onTap: onDateTap,
            ),
            const SizedBox(height: 9),
            SizedBox(
              height: 50,
              child: FilledButton(
                onPressed: onSearch,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('بحث عن الرحلات'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JourneyTypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _JourneyTypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppTheme.paleGreen : AppTheme.background,
      borderRadius: BorderRadius.circular(100),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(100),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppTheme.primary : AppTheme.mutedText,
              fontSize: 11,
              height: 1.55,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final String label;
  final String value;
  final String iconPath;
  final VoidCallback onTap;

  const _SearchField({
    required this.label,
    required this.value,
    required this.iconPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 52,
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            textDirection: TextDirection.ltr,
            children: [
              _SvgIcon('assets/icons/down.svg', size: 16),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      style: const TextStyle(
                        color: AppTheme.mutedText,
                        fontSize: 10,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.darkText,
                        fontSize: 14,
                        height: 1.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _SvgIcon(iconPath, size: 19),
            ],
          ),
        ),
      ),
    );
  }
}

class _PopularRoute {
  final String fromCity;
  final String toCity;
  final String price;

  const _PopularRoute({
    required this.fromCity,
    required this.toCity,
    required this.price,
  });
}

class _PopularRoutes extends StatelessWidget {
  final List<_PopularRoute> routes;

  const _PopularRoutes({required this.routes});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'وجهات شائعة',
            textAlign: TextAlign.end,
            style: TextStyle(
              color: AppTheme.darkText,
              fontSize: 19,
              height: 1.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            textDirection: TextDirection.ltr,
            children: [
              for (var index = 0; index < routes.length; index++) ...[
                if (index > 0) const SizedBox(width: 10),
                Expanded(child: _PopularRouteCard(route: routes[index])),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _PopularRouteCard extends StatelessWidget {
  final _PopularRoute route;

  const _PopularRouteCard({required this.route});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 74,
      padding: const EdgeInsetsDirectional.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            textDirection: TextDirection.ltr,
            children: [
              Flexible(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsetsDirectional.fromSTEB(6, 2, 6, 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0CC),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'من ${route.price} ر.س',
                        style: const TextStyle(
                          color: Color(0xFF77521D),
                          fontSize: 10,
                          height: 1.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 27,
                height: 27,
                decoration: BoxDecoration(
                  color: AppTheme.paleGreen,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: _SvgIcon('assets/icons/bus.svg', size: 15),
              ),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                route.fromCity,
                style: const TextStyle(
                  color: AppTheme.darkText,
                  fontSize: 13,
                  height: 1.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 5),
              _SvgIcon('assets/icons/arrow.svg', size: 12),
              const SizedBox(width: 5),
              Text(
                route.toCity,
                style: const TextStyle(
                  color: AppTheme.darkText,
                  fontSize: 13,
                  height: 1.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TravelReassurance extends StatelessWidget {
  const _TravelReassurance();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 0),
      child: Container(
        height: 61,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: AppTheme.paleGreen,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsetsDirectional.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: _SvgIcon('assets/icons/shield.svg', size: 22),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'تذكرتك معك دائمًا',
                    maxLines: 1,
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 14,
                      height: 1.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'احجز الآن واعرض رمز الصعود من جوالك.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 11,
                      height: 1.55,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavigation extends StatelessWidget {
  final VoidCallback onHomePressed;
  final VoidCallback onTicketsPressed;
  final VoidCallback onAccountPressed;

  const _BottomNavigation({
    required this.onHomePressed,
    required this.onTicketsPressed,
    required this.onAccountPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          _NavigationItem(
            label: 'الحساب',
            icon: const Icon(Icons.person_outline, size: 20),
            onTap: onAccountPressed,
          ),
          _NavigationItem(
            label: 'تذاكري',
            icon: const _SvgIcon('assets/icons/ticket.svg', size: 20),
            onTap: onTicketsPressed,
          ),
          _NavigationItem(
            label: 'الرئيسية',
            icon: const _SvgIcon('assets/icons/home.svg', size: 20),
            selected: true,
            onTap: onHomePressed,
          ),
        ],
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  final String label;
  final Widget icon;
  final bool selected;
  final VoidCallback? onTap;

  const _NavigationItem({
    required this.label,
    required this.icon,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 28,
                decoration: BoxDecoration(
                  color: selected ? AppTheme.paleGreen : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: icon,
              ),
              Text(
                label,
                style: TextStyle(
                  color: selected ? AppTheme.primary : AppTheme.mutedText,
                  fontSize: 11,
                  height: 1.55,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SvgIcon extends StatelessWidget {
  final String assetPath;
  final double size;

  const _SvgIcon(this.assetPath, {required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: SvgPicture.asset(assetPath, fit: BoxFit.contain),
    );
  }
}
