
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';


// when the user selects an image from the gallery.
class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  // It is null when no image has been selected.
  File? selectedImage;

  // Function to open the phone gallery and select an image.
  Future<void> _pickImage() async {

    // Create an ImagePicker object.
    final picker = ImagePicker();

    // Open the gallery and allow the user to select an image.
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );

    // Check whether the user selected an image.
    if (pickedFile != null) {

      // setState tells Flutter that the interface must be updated.
      setState(() {
        selectedImage = File(pickedFile.path);
      });

    } else {
      // This message appears if the user cancels image selection.
      print('No image selected.');
    }
  }

  @override
  Widget build(BuildContext context) {

    // Scaffold provides the main structure of the screen.
    return Scaffold(

      // AppBar is the top navigation bar.
      appBar: AppBar(
        title: const Text(
          'Campus Connect',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        // Buttons displayed on the right side of the AppBar.
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Search functionality will be added later.
            },
          ),

          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
             
            },
          ),
        ],
      ),

      // ListView allows the page to scroll vertically.
      body: ListView(
        children: [

          // SECTION 1: Create a new publication.
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Card(
              child: ListTile(

                // User profile picture.
                leading: const CircleAvatar(
                  child: Icon(Icons.person),
                ),

                // Text displayed in the publication input area.
                title: const Text("What's on your mind?"),

                // Image button: opens the phone gallery.
                trailing: IconButton(
                  icon: const Icon(
                    Icons.image,
                    color: Colors.green,
                  ),
                  onPressed: _pickImage,
                ),
              ),
            ),
          ),

          // Divider separates the publication area from posts.
          const Divider(
            thickness: 8,
            color: Colors.black12,
          ),

          // SECTION 2: Display a publication.
          Card(
            margin: const EdgeInsets.all(12),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Publication header: profile and publication date.
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [

                      // Profile picture.
                      const CircleAvatar(
                        child: Icon(Icons.person),
                      ),

                      const SizedBox(width: 8),

                      // Name and date of publication.
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'William',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Text(
                            '2 hours ago',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Publication text.
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Text(
                    "Welcome to Campus Connect! Let's stay connected and share our campus experiences.",
                    style: TextStyle(
                      fontSize: 14,
                    ),
                  ),
                ),

                // SECTION 3: Display the selected image.
                // If no image is selected, show a placeholder.
                if (selectedImage != null)

                  // Display the image selected from the gallery.
                  Image.file(
                    selectedImage!,
                    width: double.infinity,
                    height: 220,
                    fit: BoxFit.cover,
                  )

                else

                  // Default image placeholder.
                  Container(
                    width: double.infinity,
                    height: 220,
                    color: Colors.blueGrey.shade100,
                    child: const Icon(
                      Icons.image,
                      size: 60,
                      color: Colors.blueGrey,
                    ),
                  ),

                // SECTION 4: Publication interaction buttons.
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [

                      // Like button.
                      Row(
                        children: [
                          Icon(Icons.thumb_up_alt_outlined),
                          SizedBox(width: 5),
                          Text('Like'),
                        ],
                      ),

                      // Comment button.
                      Row(
                        children: [
                          Icon(Icons.comment_outlined),
                          SizedBox(width: 5),
                          Text('Comment'),
                        ],
                      ),

                      // Share button.
                      Row(
                        children: [
                          Icon(Icons.share_outlined),
                          SizedBox(width: 5),
                          Text('Share'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      // SECTION 5: Bottom navigation bar.
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,

        // Navigation items.
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'Chats',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.call),
            label: 'Calls',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],

        // Navigation actions will be connected to the other pages later.
        onTap: (index) {
          print('Selected tab: $index');
        },
      ),
    );
  }
}
