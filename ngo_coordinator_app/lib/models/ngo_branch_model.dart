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

// ── Dummy Branches ────────────────────────────────────────────────────────────
final List<NGOBranch> dummyBranches = [
  const NGOBranch(
    id: 'b1', name: 'Mumbai Central', city: 'Mumbai', region: BranchRegion.central,
    volunteerCount: 48, activeCases: 12, completedTasks: 87,
    headName: 'Rohan Mehta', latitude: 18.9696, longitude: 72.8194,
  ),
  const NGOBranch(
    id: 'b2', name: 'Andheri West', city: 'Mumbai', region: BranchRegion.west,
    volunteerCount: 35, activeCases: 8, completedTasks: 64,
    headName: 'Ananya Patel', latitude: 19.1361, longitude: 72.8296,
  ),
  const NGOBranch(
    id: 'b3', name: 'Navi Mumbai', city: 'Navi Mumbai', region: BranchRegion.east,
    volunteerCount: 29, activeCases: 6, completedTasks: 51,
    headName: 'Suresh Kumar', latitude: 19.0330, longitude: 73.0297,
  ),
  const NGOBranch(
    id: 'b4', name: 'Thane', city: 'Thane', region: BranchRegion.north,
    volunteerCount: 22, activeCases: 4, completedTasks: 38,
    headName: 'Priya Desai', latitude: 19.2183, longitude: 72.9781,
  ),
];
