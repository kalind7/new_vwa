import '../../../../core/debug/session_debug_log.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../main/data/main_shell_mock_data.dart';

class BookingMapper {
  const BookingMapper._();

  static List<WashBookingMock> fromListResponse(Map<String, dynamic> json) {
    if (json['success'] == false) {
      return const [];
    }

    final data = json['data'];
    final bookings = data is Map<String, dynamic>
        ? data['bookings'] ?? data['data']
        : data;

    if (bookings is! List) {
      return const [];
    }

    return bookings
        .whereType<Map<String, dynamic>>()
        .map(_fromBookingJson)
        .toList();
  }

  static WashBookingMock fromDetailResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is Map<String, dynamic>) {
      return _fromBookingJson(data);
    }
    return _fromBookingJson(json);
  }

  static WashBookingMock fromCreateResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is Map<String, dynamic>) {
      return _fromBookingJson(data);
    }
    return _fromBookingJson(json);
  }

  static WashBookingMock _fromBookingJson(Map<String, dynamic> json) {
    final rawStatus = '${json['status'] ?? 'pending'}';
    final status = _normalizeStatus(rawStatus);
    final stationName = _stringOrNull(
      json['service_station']?['name'] ?? json['station_name'] ?? json['station'],
    );
    final location = _stringOrNull(
      json['service_station']?['address'] ?? json['location'] ?? json['address'],
    );
    final vehicleNumber = _stringOrNull(
      json['vehicle']?['vehicle_number'] ?? json['vehicle_number'],
    );
    final priceValue =
        json['final_amount'] ?? json['total'] ?? json['amount'] ?? json['price'];
    final price = priceValue == null
        ? 'null'
        : 'Rs ${_trimDecimal('$priceValue')}';
    final service = _extractServiceName(json);
    final dateLabel = _formatDate(json['booking_date'] ?? json['date']);
    final timeLabel = '${json['booking_time'] ?? json['time'] ?? 'null'}';
    final productId = _extractProductId(json);
    final paymentStatus = '${json['payment_status'] ?? ''}';
    final promoCode = _extractPromoCode(json);
    final promoDiscountAmount = _extractPromoDiscountAmount(json);
    final canCancel = _canCancel(rawStatus, paymentStatus);
    sessionDebugLog(
      location: 'booking_mapper.dart:_fromBookingJson',
      message: 'canCancel mapping',
      hypothesisId: 'B',
      data: {
        'bookingId': '${json['id'] ?? ''}',
        'rawStatus': rawStatus,
        'paymentStatus': paymentStatus,
        'canCancel': canCancel,
      },
    );

    return WashBookingMock(
      id: '${json['id'] ?? ''}',
      stationId: '${json['service_station_id'] ?? json['station_id'] ?? ''}',
      vehicleId: '${json['vehicle_id'] ?? ''}',
      productId: productId,
      station: stationName,
      location: location,
      status: status,
      date: dateLabel.isEmpty ? 'null' : dateLabel,
      time: timeLabel,
      service: service,
      vehicle: vehicleNumber,
      price: price,
      canCancel: canCancel,
      paymentMethod: json['payment_method']?.toString(),
      paymentStatus: paymentStatus,
      rawStatus: rawStatus,
      promoCode: promoCode,
      promoDiscountAmount: promoDiscountAmount,
    );
  }

  static String _stringOrNull(Object? value) {
    if (value == null) {
      return 'null';
    }
    final text = '$value'.trim();
    return text.isEmpty ? 'null' : text;
  }

  static String? _extractPromoCode(Map<String, dynamic> json) {
    final direct = json['promo_code'];
    if (direct is String && direct.trim().isNotEmpty) {
      return direct.trim();
    }
    if (direct is Map<String, dynamic>) {
      final code = direct['code'];
      if (code != null && '$code'.trim().isNotEmpty) {
        return '$code'.trim();
      }
    }

    final relation = json['promoCode'];
    if (relation is Map<String, dynamic>) {
      final code = relation['code'];
      if (code != null && '$code'.trim().isNotEmpty) {
        return '$code'.trim();
      }
    }

    return null;
  }

  static double? _extractPromoDiscountAmount(Map<String, dynamic> json) {
    final value = json['discount_amount'];
    if (value == null) {
      return null;
    }
    return double.tryParse('$value');
  }

  static String _extractServiceName(Map<String, dynamic> json) {
    final products = json['products'];
    if (products is List && products.isNotEmpty) {
      final first = products.first;
      if (first is Map<String, dynamic>) {
        final name = first['name'] ?? first['product_name'];
        if (name != null && '$name'.isNotEmpty) {
          return '$name';
        }
      }
    }
    final fallback = json['service'] ?? json['product_name'];
    if (fallback == null || '$fallback'.trim().isEmpty) {
      return 'null';
    }
    return '$fallback';
  }

  static String? _extractProductId(Map<String, dynamic> json) {
    final products = json['products'];
    if (products is List && products.isNotEmpty) {
      final first = products.first;
      if (first is Map<String, dynamic>) {
        final id = first['id'] ?? first['product_id'];
        if (id != null && '$id'.isNotEmpty) {
          return '$id';
        }
      }
    }
    final direct = json['product_id'];
    if (direct != null && '$direct'.isNotEmpty) {
      return '$direct';
    }
    return null;
  }

  static bool _canCancel(String raw, String paymentStatus) {
    if (paymentStatus.toLowerCase() == 'paid') {
      return false;
    }
    final value = raw.toLowerCase();
    if (value.contains('complete') || value.contains('cancel')) {
      return false;
    }
    if (value.contains('in_wash') || value == 'in_wash') {
      return false;
    }
    return true;
  }

  static String _normalizeStatus(String raw) {
    final value = raw.toLowerCase().replaceAll(' ', '_');
    return switch (value) {
      'pending' => 'Pending',
      'confirmed' => 'Confirmed',
      'in_queue' => 'In Queue',
      'in_wash' => 'In Wash',
      'completed' => 'Completed',
      'cancelled' || 'canceled' => 'Cancelled',
      _ when value.contains('complete') => 'Completed',
      _ when value.contains('cancel') => 'Cancelled',
      _ when value.contains('in_wash') => 'In Wash',
      _ when value.contains('in_queue') => 'In Queue',
      _ when value.contains('confirmed') => 'Confirmed',
      _ when value.contains('pending') => 'Pending',
      _ => raw.isEmpty ? 'Pending' : raw,
    };
  }

  static String _formatDate(Object? value) {
    return AppDateFormatter.formatYyyyMmDd(value);
  }

  static String _trimDecimal(String value) {
    if (value.endsWith('.00')) {
      return value.substring(0, value.length - 3);
    }
    return value;
  }
}
