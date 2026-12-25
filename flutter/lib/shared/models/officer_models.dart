enum StopStatus { pending, done, problem }

class PickupStop {
  const PickupStop({
    required this.address,
    required this.resident,
    required this.x,
    required this.road,
    required this.isAboveRoad,
    this.status = StopStatus.pending,
    this.problem,
  });

  final String address;
  final String resident;

  /// Posisi mendatar pada peta, pecahan 0 sampai 1.
  final double x;

  /// Urutan jalan mendatar tempat rumah berada, mulai dari 0.
  final int road;
  final bool isAboveRoad;
  final StopStatus status;
  final String? problem;

  PickupStop withStatus(StopStatus status, {String? problem}) => PickupStop(
    address: address,
    resident: resident,
    x: x,
    road: road,
    isAboveRoad: isAboveRoad,
    status: status,
    problem: problem,
  );
}

class WorkArea {
  const WorkArea(this.name, this.days);

  final String name;
  final String days;
}

class Officer {
  const Officer({required this.name, required this.id, required this.areas});

  final String name;
  final String id;
  final List<WorkArea> areas;
}

enum OfficerNoticeTarget { stop, list, profile }

class OfficerNotice {
  const OfficerNotice({
    required this.title,
    required this.body,
    required this.when,
    required this.target,
    this.stopIndex,
    this.isRead = false,
  });

  final String title;
  final String body;
  final String when;
  final OfficerNoticeTarget target;
  final int? stopIndex;
  final bool isRead;

  OfficerNotice markRead() => OfficerNotice(
    title: title,
    body: body,
    when: when,
    target: target,
    stopIndex: stopIndex,
    isRead: true,
  );
}
