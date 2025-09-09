import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:memorymap_project/db/note_db.dart';
import 'package:memorymap_project/pages/addnotes.dart';
import 'package:intl/intl.dart';
import 'package:memorymap_project/pages/profile_page.dart';

// I have used this to givr the readable format of date,& also keep track of updated date
String formatDate({dynamic createdAt, dynamic updatedAt}) {
  DateTime dateTime;

  if (updatedAt != null) {
    if (updatedAt is String) {
      dateTime = DateTime.tryParse(updatedAt) ?? DateTime.now();
    } else if (updatedAt is DateTime) {
      dateTime = updatedAt;
    } else {
      dateTime = DateTime.now();
    }
  } else if (createdAt != null) {
    if (createdAt is String) {
      dateTime = DateTime.tryParse(createdAt) ?? DateTime.now();
    } else if (createdAt is DateTime) {
      dateTime = createdAt;
    } else {
      dateTime = DateTime.now();
    }
  } else {
    dateTime = DateTime.now();
  }

  return DateFormat('EEE, MMM d').format(dateTime);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final JournalService journalService = JournalService();
  List<Map<String, dynamic>> notes =
      []; //this holds the current list of notes from database
  String searchQuery = ''; //this is used to filter notes

  @override
  void initState() {
    super.initState();
    fetchNotes(); //this is used to reload the notes
  }

  Future<void> fetchNotes() async {
    final data = await journalService.getNotes();
    setState(
      () => notes = data,
    ); //I am updating my UI with setstate with new data
  }

  void deleteNote(int id) async {
    //deletes a note & refreshes UI
    await journalService.deleteNote(id);
    fetchNotes();
  }

  void openAddOrUpdate({Map<String, dynamic>? note}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddUpdateNotePage(note: note)),
    );
    if (result == true) fetchNotes();
  }

  // total words
  int get totalWords {
    int words = 0;
    for (var note in notes) {
      words += note['content'].toString().split(' ').length;
    }
    return words;
  }

  // total days
  int get totalDays {
    if (notes.isEmpty) return 0;

    notes.sort(
      (a, b) => DateTime.parse(
        a['created_at'],
      ).compareTo(DateTime.parse(b['created_at'])),
    );
    final firstDate = DateTime.parse(notes.first['created_at']);
    final lastDate = DateTime.parse(notes.last['created_at']);

    return lastDate.difference(firstDate).inDays + 1;
  }

  @override
  Widget build(BuildContext context) {
    // Filter notes by search query
    final filteredNotes = notes.where((note) {
      final title = note['title'].toString().toLowerCase();
      final content = note['content'].toString().toLowerCase();
      return title.contains(searchQuery.toLowerCase()) ||
          content.contains(searchQuery.toLowerCase());
    }).toList();
    final currentMonth = DateFormat('MMMM yyyy').format(DateTime.now());

    return Scaffold(
      backgroundColor: Color(0xFFF8F2F2),
      body: SafeArea(
        child: Column(
          children: [
            // AppBar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Journal',
                        style: GoogleFonts.nunito(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Capture your thoughts daily',
                        style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.grey[300],
                        child: IconButton(
                          icon: Icon(
                            Icons.more_horiz_outlined,
                            color: Colors.grey[700],
                          ),
                          onPressed: () {},
                        ),
                      ),
                      const SizedBox(width: 8),

                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.grey[300],
                        child: IconButton(
                          icon: Icon(Icons.person_2_outlined),
                          color: Colors.grey[700],
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => ProfilePage()),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            //  Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[300],
                  hintText: 'Search notes...',
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) => setState(() => searchQuery = value),
              ),
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStat(
                  Icons.file_copy_sharp,
                  "${notes.length}",
                  "Entries This Year",
                  Colors.deepPurple.shade300,
                ),
                Container(
                  height: 50,
                  child: VerticalDivider(color: Colors.grey, thickness: 1),
                ),
                _buildStat(
                  Icons.format_quote,
                  "$totalWords",
                  "Words Written",
                  Colors.red.shade200,
                ),
                Container(
                  height: 50,
                  child: VerticalDivider(color: Colors.grey, thickness: 1),
                ), // Example static
                _buildStat(
                  Icons.calendar_today,
                  "$totalDays",
                  "Days Journaled",
                  Colors.deepPurple,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  currentMonth,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            //Notes List
            Expanded(
              child: filteredNotes.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.book, color: Colors.blue, size: 80),
                          Text(
                            'Start Journaling',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "Create your personal journal.",
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                          Text(
                            "Tap the plus button to get started",
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredNotes.length,
                      itemBuilder: (context, index) {
                        final note = filteredNotes[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (note['image_url'] != null)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    16,
                                    16,
                                    0,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),

                                    child: Image.network(
                                      note['image_url'],
                                      height: 180,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      note['title'],
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      note['content'],
                                      style: const TextStyle(
                                        fontSize: 14,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              //  Divider
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: const Divider(
                                  height: 1,
                                  color: Colors.grey,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Date
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_today,
                                          size: 16,
                                          color: Colors.grey[600],
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          formatDate(
                                            createdAt: note['created_at'],
                                            updatedAt: note['updated_at'],
                                          ),
                                        ),
                                      ],
                                    ),
                                    // Action icons
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Colors.blue,
                                          ),
                                          onPressed: () =>
                                              openAddOrUpdate(note: note),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () =>
                                              deleteNote(note['id']),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        child: const Icon(Icons.add, color: Colors.blue),
        onPressed: () => openAddOrUpdate(),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildStat(IconData icon, String value, String label, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
