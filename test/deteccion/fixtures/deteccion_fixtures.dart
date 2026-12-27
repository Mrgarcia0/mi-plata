import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/deteccion/domain/captured_notification.dart';
import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';

/// Un ejemplo de notificación con la lectura exacta que se espera.
///
/// Para sumar un banco o un caso nuevo basta con agregar otro [ReaderFixture]
/// a [readerFixtures]: no hay que tocar la lógica del lector.
class ReaderFixture {
  /// Crea el ejemplo.
  const new({
    required this.description,
    required this.notification,
    required this.kind,
    required this.direction,
    required this.amount,
    this.merchant,
    this.counterparty,
    this.last4,
    this.destinationApp,
  });

  /// Qué describe este ejemplo (sale en el nombre de la prueba).
  final String description;

  /// La notificación capturada que entra al lector.
  final CapturedNotification notification;

  /// El tipo de movimiento que se espera.
  final MovementKind kind;

  /// La dirección que se espera.
  final MovementDirection direction;

  /// El monto en pesos que se espera.
  final int amount;

  /// El comercio que se espera, si aplica.
  final String? merchant;

  /// La contraparte que se espera, si aplica.
  final String? counterparty;

  /// Los últimos cuatro dígitos que se esperan, si aplican.
  final String? last4;

  /// La app o banco destino que se espera, si la notificación lo menciona.
  final String? destinationApp;
}

/// Montos escritos de distintas formas, con el entero en pesos esperado.
const Map<String, int> amountSamples = {
  r'$2.000': 2000,
  '2.000,00': 2000,
  r'$46.900,50': 46900,
  r'$ 1.250.000': 1250000,
  'COP 18.000': 18000,
  '50000': 50000,
};

/// Textos que NO son un monto (o que no traen monto) y deben dar `null`.
const List<String> nonAmountSamples = [
  '*4417',
  'cuenta 1234567890',
  'llave 3001234567',
  'terminada en 1234',
  'Te damos la bienvenida a tu banco',
];

/// Los ejemplos conocidos: se leen, y esta es la lectura esperada.
final List<ReaderFixture> readerFixtures = [
  ReaderFixture(
    description: 'Nequi: te enviaron plata por Bre-B',
    notification: CapturedNotification(
      id: 'nequi-recibida',
      packageName: 'com.nequi',
      appLabel: 'Nequi',
      title: 'Te enviaron plata por Bre-B',
      text: r'Te enviaron $2.000. Entra a tu app y revisa tu saldo.',
      capturedAt: DateTime(2025, 5, 17, 8, 5),
    ),
    kind: MovementKind.transferenciaRecibida,
    direction: MovementDirection.ingreso,
    amount: 2000,
  ),
  ReaderFixture(
    description: 'Nequi: envío de plata exitoso',
    notification: CapturedNotification(
      id: 'nequi-enviada',
      packageName: 'com.nequi',
      appLabel: 'Nequi',
      title: 'Envío de plata exitoso',
      text:
          r'Te contamos que el envío de plata por $2.000 fue exitoso. '
          'Puedes revisar en tus movimientos el detalle del envío.',
      capturedAt: DateTime(2025, 5, 17, 8, 6),
    ),
    kind: MovementKind.transferenciaEnviada,
    direction: MovementDirection.gasto,
    amount: 2000,
  ),
  ReaderFixture(
    description: 'Nubank: recibiste plata de un tercero',
    notification: CapturedNotification(
      id: 'nubank-recibida',
      packageName: 'com.nubank',
      appLabel: 'Nubank',
      title: 'Recibiste 2.000,00 en tu cuenta',
      text: 'Te llegó dinero de JUAN PEREZ GOMEZ con tu llave.',
      capturedAt: DateTime(2025, 5, 17, 8, 7),
    ),
    kind: MovementKind.transferenciaRecibida,
    direction: MovementDirection.ingreso,
    amount: 2000,
    counterparty: 'JUAN PEREZ GOMEZ',
  ),
  ReaderFixture(
    description: 'Nubank: enviaste plata a una cuenta de Nequi',
    notification: CapturedNotification(
      id: 'nubank-enviada',
      packageName: 'com.nubank',
      appLabel: 'Nubank',
      title: r'Enviaste $2.000,00',
      text:
          'Le enviaste a JUA*** PER*** GOM*** en su cuenta de Nequi S.A. '
          'CF.',
      capturedAt: DateTime(2025, 5, 17, 8, 8),
    ),
    kind: MovementKind.transferenciaEnviada,
    direction: MovementDirection.gasto,
    amount: 2000,
    counterparty: 'JUA*** PER*** GOM***',
    destinationApp: 'Nequi',
  ),
  ReaderFixture(
    description: 'genérico: compra en un comercio',
    notification: CapturedNotification(
      id: 'generico-compra',
      packageName: 'com.bancolombia',
      appLabel: 'Bancolombia',
      title: 'Compra',
      text: r'Compraste $50.000 en Éxito.',
      capturedAt: DateTime(2025, 5, 17, 9),
    ),
    kind: MovementKind.compra,
    direction: MovementDirection.gasto,
    amount: 50000,
    merchant: 'Éxito',
  ),
  ReaderFixture(
    description: 'genérico: pago con tarjeta',
    notification: CapturedNotification(
      id: 'generico-pago',
      packageName: 'com.davivienda',
      appLabel: 'Davivienda',
      title: 'Pago',
      text: r'Pagaste $30.000 con tu tarjeta *1234.',
      capturedAt: DateTime(2025, 5, 17, 9, 30),
    ),
    kind: MovementKind.pago,
    direction: MovementDirection.gasto,
    amount: 30000,
    last4: '1234',
  ),
];
