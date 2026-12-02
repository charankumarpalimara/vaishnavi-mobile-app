import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/slots_repository.dart';
import '../models/slot_availability.dart';

final slotsRepositoryProvider = Provider<SlotsRepository>((ref) {
  return SlotsRepository();
});

final monthlyAvailabilityProvider = FutureProvider.autoDispose
    .family<List<DateAvailabilityItem>, ({int month, int year})>(
        (ref, params) async {
  final repo = ref.watch(slotsRepositoryProvider);
  return await repo.getMonthlyAvailability(
    month: params.month,
    year: params.year,
  );
});
