// NGO Branch Model — local data, no backend needed

enum BranchRegion { central, west, east, north, south }

class NGOBranch {
  final String id;
  final String name;
  final String city;
  final BranchRegion region;
  final int volunteerCount;
  final int activeCases;
  final int completedTasks;
  final String headName;
  final double latitude;
  final double longitude;

  const NGOBranch({
    required this.id,
    required this.name,
    required this.city,
    required this.region,
    required this.volunteerCount,
    required this.activeCases,
    required this.completedTasks,
    required this.headName,
    required this.latitude,
    required this.longitude,
  });

  double get efficiencyRate =>
      completedTasks == 0 ? 0 : completedTasks / (activeCases + completedTasks);
}
