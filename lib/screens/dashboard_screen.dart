import 'package:flutter/material.dart';
import '../services/school_service.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String token;
  const DashboardScreen({super.key, required this.token});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final SchoolService _schoolService = SchoolService();
  bool _isRefreshing = false;
  
// 1️⃣ Add this variable at the top of your _DashboardScreenState
late Future<List<dynamic>> _schoolsFuture;

@override
void initState() {
  super.initState();
  // Initialize the fetch here
  _schoolsFuture = _schoolService.getSchools(widget.token);
}

// 2️⃣ Update your refresh method to actually re-assign the future
void _refreshData() {
  setState(() {
    _schoolsFuture = _schoolService.getSchools(widget.token);
  });
}
  

  // 2️⃣ REGISTER SCHOOL DIALOG
  void _showAddSchoolDialog() {
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final adminNameCtrl = TextEditingController();
  bool isLoading = false; // Local state for the dialog

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => StatefulBuilder( // Allows the button to show a spinner
      builder: (context, setDialogState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text("Register New Institution", style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "School Name", hintText: "e.g. Harvard High")),
              const SizedBox(height: 10),
              TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: "Official Email")),
              const SizedBox(height: 10),
              TextField(controller: adminNameCtrl, decoration: const InputDecoration(labelText: "Primary Admin Name")),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context), 
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              onPressed: isLoading ? null : () async {
                // 1. Show loading state in dialog
                setDialogState(() => isLoading = true);

                try {
                  // 2. Call the backend
                  final res = await _schoolService.addSchool(widget.token, {
                    "school_name": nameCtrl.text,
                    "school_email": emailCtrl.text,
                    "admin_name": adminNameCtrl.text,
                    "admin_email": emailCtrl.text,
                  });

                  // 3. Close the Register form
                  if (mounted) Navigator.pop(context);

                  // 4. Show the results (Password)
                  _showPasswordResult(res['admin_login_password']);
                  
                  // 5. REFRESH the dashboard data immediately
                  _refreshData(); 

                } catch (e) {
                  setDialogState(() => isLoading = false);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Error: ${e.toString()}")),
                  );
                }
              },
              child: isLoading 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text("Register", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    ),
  );
}
  // 3️⃣ SUCCESS POPUP
  void _showPasswordResult(String? pwd) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0F172A),
        title: const Text("Registration Successful", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Copy this one-time password for the new Admin:", style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(8)),
              child: SelectableText(pwd ?? "N/A", style: const TextStyle(color: Colors.yellowAccent, fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
            ),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("I have saved it"))],
      ),
    );
  }

// inside your _DashboardScreenState
@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: const Color(0xFFF8FAFC),
    body: Row(
      children: [
        // 1️⃣ KEEP YOUR SIDEBAR EXACTLY AS IT WAS
        Container(
          width: 260,
          color: const Color(0xFF0F172A),
          child: Column(
            children: [
              const DrawerHeader(child: Center(child: Text("SCHOOL OS", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2)))),
              _sidebarItem(Icons.dashboard, "Overview", true, () {}),
              _sidebarItem(Icons.school, "Schools", false, () {}),
              const Spacer(),
              _sidebarItem(Icons.logout, "Logout", false, () {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
              }),
              const SizedBox(height: 20),
            ],
          ),
        ),

        // 2️⃣ WRAP THE CONTENT AREA IN THE FUTUREBUILDER
        Expanded(
          child: FutureBuilder<List<dynamic>>(
            future: _schoolsFuture,
            builder: (context, snapshot) {
              // 1️⃣ Loading State
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Colors.indigo),
                      SizedBox(height: 20),
                      Text("Syncing with Postgres...", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              }

              // 2️⃣ Error State
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.cloud_off, size: 60, color: Colors.redAccent),
                      const SizedBox(height: 16),
                      const Text("Connection Failed", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text("${snapshot.error}", style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _refreshData,
                        child: const Text("Try Again"),
                      ),
                    ],
                  ),
                );
              }

              // 3️⃣ Success State
              final schoolsList = snapshot.data ?? []; // snapshot is now valid here

              return Padding(
                padding: const EdgeInsets.all(40.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(), // 👈 Your button is inside here!
                    const SizedBox(height: 30),
                    _buildStatsRow(schoolsList),
                    const SizedBox(height: 30),
                    
                    Expanded(
                      child: schoolsList.isEmpty 
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.school_outlined, size: 80, color: Colors.grey[300]),
                                const Text("No institutions registered yet.", 
                                  style: TextStyle(color: Colors.grey, fontSize: 16)),
                                const SizedBox(height: 10),
                                const Text("Click 'Register New School' to get started.", 
                                  style: TextStyle(color: Colors.grey)),
                              ],
                            ),
                          )
                        : _buildDataTable(schoolsList), 
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

  Widget _buildHeader() {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      // Left side: Title and Subtitle
      const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Network Control", 
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          Text("Manage and monitor all school instances.", 
            style: TextStyle(color: Colors.grey)),
        ],
      ),

      // Right side: Action Buttons
      Row(
        children: [
          // The Refresh Button
          Container(
            decoration: BoxDecoration(
              color: Colors.indigo.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              icon: const Icon(Icons.refresh, color: Colors.indigo),
              onPressed: _refreshData,
              tooltip: "Sync with Database",
              hoverColor: Colors.indigo.withOpacity(0.2),
            ),
          ),
          const SizedBox(width: 12),
          
          // The Register Button
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            onPressed: _showAddSchoolDialog,
            icon: const Icon(Icons.add),
            label: const Text("Register New School", 
              style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    ],
  );
}
// Add (List<dynamic> schools) inside the parentheses
Widget _buildStatsRow(List<dynamic> schools) {
  return Row(
    children: [
      _statCard("Total Schools", schools.length.toString(), Icons.school, Colors.blue),
      const SizedBox(width: 20),
      _statCard("Active Nodes", "Healthy", Icons.check_circle, Colors.green),
      const SizedBox(width: 20),
      _statCard("Server Uptime", "100%", Icons.dns, Colors.orange),
    ],
  );
}

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
            const SizedBox(width: 15),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
              Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ])
          ],
        ),
      ),
    );
  }

 // Add (List<dynamic> schools) inside the parentheses
Widget _buildDataTable(List<dynamic> schools) {
  return Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.withOpacity(0.2)),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SingleChildScrollView(
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(const Color(0xFFF1F5F9)),
          columns: const [
            DataColumn(label: Text('INSTITUTION')),
            DataColumn(label: Text('ADMIN EMAIL')),
            DataColumn(label: Text('STATUS')),
            DataColumn(label: Text('ACTIONS')),
          ],
          rows: schools.map((school) {
            final bool isActive = school['is_active'] ?? false;
            final dynamic schoolId = school['id']; // ✅ This accepts UUID Strings

            return DataRow(cells: [
              // 1️⃣ Institution Name
              DataCell(Text(
                school['name'] ?? 'N/A',
                style: const TextStyle(fontWeight: FontWeight.w600),
              )),

              // 2️⃣ Admin Email
              DataCell(Text(school['email'] ?? 'N/A')),

              // 3️⃣ Status Badge (ONLINE/OFFLINE)
              DataCell(_statusBadge(isActive)),

              // 4️⃣ Actions (Toggle & Delete)
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Toggle Status Button
                    IconButton(
                      icon: Icon(
                        isActive ? Icons.pause_circle_outline : Icons.play_circle_outline,
                        color: isActive ? Colors.orange : Colors.green,
                      ),
                      tooltip: isActive ? "Deactivate" : "Activate",
                      onPressed: () async {
                        bool success = await _schoolService.toggleSchoolStatus(widget.token, schoolId);
                        if (success) {
                          _refreshData(); // Refresh table to show new status
                        }
                      },
                    ),
                    
                    // Delete Button
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      tooltip: "Delete Institution",
                      onPressed: () {
                        // We can add a confirmation dialog here later
                      },
                    ),
                  ],
                ),
              ),
            ]);
          }).toList(),
        ),
      ),
    ),
  );
}

  Widget _statusBadge(bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: active ? Colors.green[50] : Colors.red[50], borderRadius: BorderRadius.circular(20)),
      child: Text(active ? "ONLINE" : "OFFLINE", style: TextStyle(color: active ? Colors.green[700] : Colors.red[700], fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Widget _sidebarItem(IconData icon, String label, bool selected, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: selected ? Colors.white.withOpacity(0.1) : Colors.transparent, borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: selected ? Colors.white : Colors.grey[400], size: 20),
        title: Text(label, style: TextStyle(color: selected ? Colors.white : Colors.grey[400], fontSize: 14)),
      ),
    );
  }
}