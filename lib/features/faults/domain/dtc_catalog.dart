import 'fault_event.dart';

class DtcTemplate {
  const DtcTemplate({
    required this.code,
    required this.title,
    required this.description,
    required this.defaultSeverity,
    required this.system,
  });

  final String code;
  final String title;
  final String description;
  final FaultSeverity defaultSeverity;
  final String system;
}

class DtcCatalog {
  DtcCatalog._();

  static const List<DtcTemplate> presets = [
    DtcTemplate(
      code: 'P0300',
      title: 'Random/Multiple Cylinder Misfire',
      description:
          'Engine control unit detected repeated misfires across multiple cylinders. Immediate inspection recommended to avoid catalytic converter damage.',
      defaultSeverity: FaultSeverity.critical,
      system: 'Powertrain',
    ),
    DtcTemplate(
      code: 'P0420',
      title: 'Catalyst System Efficiency Below Threshold',
      description:
          'Downstream oxygen sensor reading indicates reduced catalytic conversion efficiency on Bank 1.',
      defaultSeverity: FaultSeverity.warning,
      system: 'Emissions',
    ),
    DtcTemplate(
      code: 'B1000',
      title: 'ECU Internal Control Module Fault',
      description:
          'Body control module reported an internal memory checksum fault affecting cabin and safety telemetry.',
      defaultSeverity: FaultSeverity.critical,
      system: 'Body Electronics',
    ),
    DtcTemplate(
      code: 'P0171',
      title: 'System Too Lean (Bank 1)',
      description:
          'Air-fuel ratio compensation exceeded upper limit; inspect intake manifold vacuum lines and MAF sensor.',
      defaultSeverity: FaultSeverity.warning,
      system: 'Fuel System',
    ),
    DtcTemplate(
      code: 'C0035',
      title: 'Left Front Wheel Speed Sensor Circuit',
      description:
          'Intermittent signal dropout detected on LF ABS wheel speed sensor.',
      defaultSeverity: FaultSeverity.info,
      system: 'Chassis / ABS',
    ),
    DtcTemplate(
      code: 'U0100',
      title: 'Lost Communication With ECM/PCM',
      description:
          'CAN bus timeout between telematics gateway and primary engine/motor control module.',
      defaultSeverity: FaultSeverity.critical,
      system: 'Network / CAN',
    ),
  ];

  static DtcTemplate? lookup(String code) {
    final normalized = code.trim().toUpperCase();
    for (final preset in presets) {
      if (preset.code == normalized) return preset;
    }
    return null;
  }
}
