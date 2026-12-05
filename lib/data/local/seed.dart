import '../../core/formatters.dart';
import '../../models/booking.dart';
import '../../models/court.dart';

/// Dados fictícios usados no modo de demonstração (sem Firebase).
List<Court> seedCourts() => const [
      Court(
        id: 'quadra-1',
        name: 'Quadra 1 – Saibro',
        surface: 'Saibro',
        description: 'Quadra descoberta com iluminação noturna.',
        pricePerHour: 80,
      ),
      Court(
        id: 'quadra-2',
        name: 'Quadra 2 – Rápida',
        surface: 'Rápida (piso duro)',
        description: 'Piso de resina acrílica.',
        pricePerHour: 70,
      ),
      Court(
        id: 'quadra-3',
        name: 'Quadra 3 – Beach Tennis',
        surface: 'Areia (beach tennis)',
        description: 'Areia tratada, rede oficial de beach tennis.',
        pricePerHour: 60,
        openHour: 7,
        closeHour: 22,
      ),
      Court(
        id: 'quadra-4',
        name: 'Quadra 4 – Saibro coberta',
        surface: 'Saibro',
        description: 'Em manutenção: ainda não disponibilizada.',
        pricePerHour: 100,
        active: false,
      ),
    ];

/// Algumas reservas passadas e futuras para os relatórios terem conteúdo.
List<Booking> seedBookings(DateTime now) {
  final clients = [
    ('Ana Souza', '31999990001'),
    ('Bruno Lima', '31999990002'),
    ('Carla Mendes', '31988880003'),
    ('Diego Rocha', '31977770004'),
  ];
  final courts = seedCourts().where((c) => c.active).toList();
  final bookings = <Booking>[];
  var i = 0;
  for (var dayOffset = -10; dayOffset <= 2; dayOffset += 2) {
    final date = dateKey(DateTime(now.year, now.month, now.day + dayOffset));
    for (var k = 0; k < 2; k++) {
      final client = clients[i % clients.length];
      final court = courts[i % courts.length];
      bookings.add(Booking(
        id: 'seed${i.toString().padLeft(4, '0')}',
        courtId: court.id,
        courtName: court.name,
        date: date,
        hour: 18 + k,
        clientName: client.$1,
        clientPhone: client.$2,
        clientKey: 'seed',
        price: court.pricePerHour,
        status: i == 3 ? BookingStatus.cancelled : BookingStatus.active,
        createdAt: now.toUtc(),
      ));
      i++;
    }
  }
  return bookings;
}
