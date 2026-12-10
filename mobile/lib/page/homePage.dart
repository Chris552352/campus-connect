import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

// Homepage displays the posts shared on Campus Connect.
class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {

  // This controller reads the text entered in the comment field.
  final TextEditingController _commentController =
      TextEditingController();

  // Stores the comments added by the user.
  final List<String> _comments = [];

  // Keeps the image selected from the phone gallery.
  File? _selectedImage;

  // Tracks whether the current post has been liked.
  bool _isLiked = false;

  // Controls the visibility of the comment section.
  bool _showComments = false;

  // Stores the number of likes on the post.
  int _likeCount = 0;


  // Opens the phone gallery and lets the user select an image.
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
    );

    // Updates the page when an image has been selected.
    if (image != null && mounted) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }


  // Changes the like status and updates the like counter.
  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;

      // Adds one like when the user likes the post.
      // Removes one like when the user unlikes it.
      if (_isLiked) {
        _likeCount++;
      } else {
        _likeCount--;
      }
    });
  }


  // Gets the comment, checks that it is not empty,
  // then adds it to the comments list.
  void _addComment() {
    final String comment = _commentController.text.trim();

    if (comment.isEmpty) return;

    setState(() {
      _comments.add(comment);

      // Clears the text field after submitting the comment.
      _commentController.clear();
    });
  }


  // Shares the post using the sharing options available on the phone.
  Future<void> _sharePost() async {
    const String postText =
        "Check out this post on Campus Connect!\n\n"
        "Welcome to Campus Connect! "
        "Let's stay connected and share our campus experiences.";

    // Creates the information that will be shared.
    final ShareParams params = ShareParams(
      title: 'Campus Connect',
      text: postText,

      // Adds the selected image if one is available.
      files: _selectedImage == null
          ? null
          : [XFile(_selectedImage!.path)],
    );

    // Opens the phone's sharing menu.
    await SharePlus.instance.share(params);
  }


  // Releases the controller when this page is no longer used.
  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }


  // Builds the homepage interface.
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // Top bar of the homepage.
      appBar: AppBar(
        title: const Text(
          'Campus Connect',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        // Search and additional options.
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),

      // Displays the content of the homepage.
      body: ListView(
        children: [

          // Area where the user can start creating a post.
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const CircleAvatar(
                  child: Icon(Icons.person),
                ),

                const SizedBox(width: 10),

                const Expanded(
                  child: Text(
                    "What's on your mind?",
                    style: TextStyle(fontSize: 16),
                  ),
                ),

                // Opens the gallery to add a picture.
                IconButton(
                  onPressed: _pickImage,
                  icon: const Icon(
                    Icons.image_outlined,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),

          const Divider(),

          // Displays a sample publication.
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Information about the person who shared the post.
                Row(
                  children: [
                    const CircleAvatar(
                      child: Icon(Icons.person),
                    ),

                    const SizedBox(width: 10),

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
                          'Just now',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                // Text content of the publication.
                const Text(
                  "Welcome to Campus Connect! "
                  "Let's stay connected and share our campus experiences.",
                  style: TextStyle(fontSize: 15),
                ),

                const SizedBox(height: 12),

                // Displays the selected image when available.
                if (_selectedImage != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      _selectedImage!,
                      width: double.infinity,
                      height: 220,
                      fit: BoxFit.cover,
                    ),
                  ),

                const SizedBox(height: 12),

                // Buttons for interacting with the publication.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [

                    // Like button and like counter.
                    InkWell(
                      onTap: _toggleLike,
                      child: Row(
                        children: [
                          Icon(
                            _isLiked
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: _isLiked
                                ? Colors.red
                                : Colors.grey,
                          ),
                          const SizedBox(width: 5),
                          Text('Like ($_likeCount)'),
                        ],
                      ),
                    ),

                    // Shows or hides the comments.
                    InkWell(
                      onTap: () {
                        setState(() {
                          _showComments = !_showComments;
                        });
                      },
                      child: const Row(
                        children: [
                          Icon(
                            Icons.comment_outlined,
                            color: Colors.grey,
                          ),
                          SizedBox(width: 5),
                          Text('Comment'),
                        ],
                      ),
                    ),

                    // Shares the publication with other applications.
                    InkWell(
                      onTap: _sharePost,
                      child: const Row(
                        children: [
                          Icon(
                            Icons.share_outlined,
                            color: Colors.grey,
                          ),
                          SizedBox(width: 5),
                          Text('Share'),
                        ],
                      ),
                    ),
                  ],
                ),

                // This section appears only when the comment button is pressed.
                if (_showComments) ...[
                  const Divider(height: 25),

                  // Text field used to write a new comment.
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          decoration: InputDecoration(
                            hintText: 'Write a comment...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 10,
                            ),

                            // Sends the comment when the icon is pressed.
                            suffixIcon: IconButton(
                              onPressed: _addComment,
                              icon: const Icon(Icons.send),
                            ),
                          ),

                          // Also sends the comment when the user presses Enter.
                          onSubmitted: (_) => _addComment(),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Displays all comments added to the post.
                  ..._comments.map((comment) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CircleAvatar(
                            radius: 16,
                            child: Icon(
                              Icons.person,
                              size: 18,
                            ),
                          ),

                          const SizedBox(width: 8),

                          // Comment text inside a rounded container.
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(comment),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
