import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import '../pages/post_detail_page.dart';
import 'fullscreen_image.dart';
import 'package:timeago/timeago.dart' as timeago;

class PostList extends StatelessWidget {
  const PostList({super.key});

  @override
  Widget build(BuildContext context) {
    final AudioPlayer audioPlayer = AudioPlayer();
    Color darkNavy = const Color(0xff212A3E);
    Color navy = const Color(0xff394867);
    Color grey = const Color(0xff9BA4B5);
    Color white = const Color(0xffF1F6F9);

    void deletePost(BuildContext context, String postId) async {
      try {
        await FirebaseFirestore.instance.collection('posts').doc(postId).delete();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: navy,
            content: const Text('Post deleted successfully'),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: navy,
            content: Text('Failed to delete post: $e'),
          ),
        );
      }
    }

    void editPost(BuildContext context, String postId, String initialContent) async {
      final TextEditingController editController = TextEditingController(text: initialContent);

      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: white,
            title: Text('Edit Post', style: TextStyle(color: navy, fontWeight: FontWeight.bold, fontFamily: 'Louis'),),
            content: TextField(
              style: TextStyle(
                color: navy,
                fontFamily: 'Louis'
              ),
              controller: editController,
              maxLines: null,
              decoration: const InputDecoration(hintText: 'Update your content', ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel', style: TextStyle(
                  color: navy,
                  fontFamily: 'Louis',
                  fontWeight: FontWeight.bold
                ),),
              ),
              TextButton(
                onPressed: () async {
                  final newContent = editController.text.trim();
                  if (newContent.isNotEmpty) {
                    try {
                      await audioPlayer.play(AssetSource('sounds/post.mp3')).catchError((error) {
                        if (kDebugMode) {
                          print('Error memutar suara: $error');
                        }
                      });
                      await FirebaseFirestore.instance
                          .collection('posts')
                          .doc(postId)
                          .update({'content': newContent});
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: navy,
                          content: const Text('Post updated successfully'),
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: navy,
                          content: Text('Failed to update post: $e'),
                        ),
                      );
                    }
                    Navigator.pop(context);
                  }
                },
                child: Text('Save', style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Louis'
                ),),
              ),
            ],
          );
        },
      );
    }

    final currentUser = FirebaseAuth.instance.currentUser;
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('posts')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: Lottie.asset('lib/assets/loading.json', height: 110),);
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(child: Text('There are no posts yet.', style: TextStyle(color: grey, fontFamily: 'Louis'),));
        }
        final posts = snapshot.data!.docs;

        return ListView.builder(
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];
            final isCurrentUser = post['userId'] == currentUser?.uid;
            final imageUrls = List<String>.from(post['imageUrls'] ?? []);
            final isLikedByUser = post.reference
                .collection('likes')
                .doc(currentUser?.uid)
                .get()
                .then((doc) => doc.exists);
            return Card(
              color: white,
              semanticContainer: true,
              margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: navy,
                      backgroundImage: post['userPhoto'] != null &&
                          post['userPhoto'].isNotEmpty
                          ? NetworkImage(post['userPhoto'])
                          : null,
                      child: post['userPhoto'] == null ||
                          post['userPhoto'].isEmpty
                          ? Image.asset('lib/assets/user.png')
                          : null,
                    ),
                    title: Text(
                      post['userName'],
                      style: TextStyle(
                        fontFamily: 'Louis',
                        fontWeight: FontWeight.bold,
                        color: darkNavy,
                      ),
                    ),
                    subtitle: Builder(
                      builder: (context) {
                        final timestamp = post['timestamp']?.toDate() ?? DateTime.now();
                        final now = DateTime.now();
                        final difference = now.difference(timestamp);

                        if (difference.inDays >= 3) {
                          // Lebih dari atau sama dengan 1 hari, tampilkan format waktu lengkap
                          return Text(
                            DateFormat('dd/MM/yy HH:mm').format(timestamp),
                            style: TextStyle(color: grey, fontFamily: 'Louis'),
                          );
                        } else {
                          // Kurang dari 24 jam, gunakan format waktu relatif
                          return Text(
                            timeago.format(timestamp),
                            style: TextStyle(color: grey, fontFamily: 'Louis'),
                          );
                        }
                      },
                    ),
                    trailing: isCurrentUser
                        ? Transform.translate(
                      offset: const Offset(20, 0), // Geser 10px ke kanan
                      child: PopupMenuButton<String>(
                        color: white,
                        iconColor: navy,
                        onSelected: (value) {
                          if (value == 'Edit') {
                            editPost(context, post.id, post['content']);
                          } else if (value == 'Delete') {
                            deletePost(context, post.id);
                          }
                        },
                        itemBuilder: (BuildContext context) => [
                          PopupMenuItem(
                            value: 'Edit',
                            child: Text(
                              'Edit',
                              style: TextStyle(fontFamily: 'Louis', color: navy),
                            ),
                          ),
                          PopupMenuItem(
                            value: 'Delete',
                            child: Text(
                              'Delete',
                              style: TextStyle(fontFamily: 'Louis', color: navy),
                            ),
                          ),
                        ],
                      ),
                    )
                        : null,

                  ),
                  if (post['content'] != null && post['content'].isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 8),
                      child: Text(
                        textAlign: TextAlign.justify,
                        post['content'],
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Louis',
                          color: navy,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  if (imageUrls.isNotEmpty)
                    SizedBox(
                      height: 200,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15.0),
                        child: PageView.builder(
                          itemCount: imageUrls.length,
                          itemBuilder: (context, index) {
                            final imageUrl = imageUrls[index];
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        FullScreenImage(imageUrl: imageUrl),
                                  ),
                                );
                              },
                              child: ClipRRect(
                                child: CachedNetworkImage(
                                  imageUrl: imageUrl,
                                  placeholder: (context, url) => Center(
                                    child: Lottie.asset('lib/assets/loading.json', height: 110),
                                  ),
                                  errorWidget: (context, url, error) =>
                                  const Icon(Icons.error),
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              icon: FutureBuilder<bool>(
                                future: isLikedByUser,
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return Icon(
                                      Icons.thumb_up_alt_outlined,
                                      color: grey,
                                    );
                                  }
                                  return Icon(
                                    snapshot.data == true
                                        ? Icons.thumb_up_alt
                                        : Icons.thumb_up_alt_outlined,
                                    color: snapshot.data == true ? navy : grey,
                                  );
                                },
                              ),
                              onPressed: () async {
                                final postRef = FirebaseFirestore.instance
                                    .collection('posts')
                                    .doc(post.id);
                                if (await isLikedByUser) {
                                  await audioPlayer.play(AssetSource('sounds/like.mp3')).catchError((error) {
                                    if (kDebugMode) {
                                      print('Error memutar suara: $error');
                                    }
                                  });
                                  await postRef
                                      .collection('likes')
                                      .doc(currentUser?.uid)
                                      .delete();
                                  await postRef.update({
                                    'likesCount': FieldValue.increment(-1),
                                  });
                                } else {
                                  await postRef
                                      .collection('likes')
                                      .doc(currentUser?.uid)
                                      .set({
                                    'userId': currentUser?.uid,
                                    'timestamp': FieldValue.serverTimestamp(),
                                  });
                                  await audioPlayer.play(AssetSource('sounds/like.mp3')).catchError((error) {
                                    if (kDebugMode) {
                                      print('Error memutar suara: $error');
                                    }
                                  });
                                  await postRef.update({
                                    'likesCount': FieldValue.increment(1),
                                  });
                                }
                              },
                            ),
                            if ((post['likesCount'] ?? 0) > 0)
                              Text(
                                '${post['likesCount']}',
                                style: TextStyle(fontSize: 14, fontFamily: 'Louis', color: navy),
                              ),
                          ],
                        ),
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('posts')
                              .doc(post.id)
                              .collection('comments')
                              .snapshots(),
                          builder: (context, snapshot) {
                            int commentCount = 0;
                            if (snapshot.hasData) {
                              commentCount = snapshot.data!.docs.length;
                            }
                            return TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                      PostDetailPage(postId: post.id),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  Image.asset(
                                    'lib/assets/comment.png',
                                    height: 20,
                                    color: grey,
                                  ),
                                  const SizedBox(width: 5,),
                                  if (commentCount > 0) ...[
                                    const SizedBox(width: 5),
                                    Text(
                                      '$commentCount',
                                      style: TextStyle(
                                        color: navy,
                                        fontFamily: 'Louis',
                                      ),
                                    ),
                                  ]
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
