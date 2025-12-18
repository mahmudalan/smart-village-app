import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

class PostDetailPage extends StatelessWidget {
  final String postId;

  const PostDetailPage({super.key, required this.postId});

  @override
  Widget build(BuildContext context) {
    Color navy = const Color(0xff394867);
    Color grey = const Color(0xff9BA4B5);
    Color white = const Color(0xffF1F6F9);
    final AudioPlayer audioPlayer = AudioPlayer();
    final currentUser = FirebaseAuth.instance.currentUser;
    final TextEditingController commentController = TextEditingController();

    void addComment() async {
      await audioPlayer.play(AssetSource('sounds/post.mp3')).catchError((error) {
        if (kDebugMode) {
          print('Error memutar suara: $error');
        }
      });
      if (commentController.text.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection('posts')
            .doc(postId)
            .collection('comments')
            .add({
          'userId': currentUser?.uid,
          'userName': currentUser?.displayName ?? 'Anonim',
          'userPhoto': currentUser?.photoURL ?? '',
          'content': commentController.text.trim(),
          'timestamp': FieldValue.serverTimestamp(),
          'likesCount': 0,
        }
        );


        commentController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: navy, content: Text('Comment successfully added', style: TextStyle(fontFamily: 'Louis', color: white),)),
        );
      }
    }

    return Scaffold(
      backgroundColor: white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: navy),
        leading: InkWell(
          onTap: () {
            Navigator.of(context).pop();
          },
          borderRadius: BorderRadius.circular(8),
          splashColor: grey.withOpacity(0.3),
          highlightColor: grey.withOpacity(0.1),
          child: Center(
            child: Image.asset(
              'lib/assets/left.png',
              color: navy,
              height: 20,
            ),
          ),
        ),
        title: Text(
          'Comments',
          style: TextStyle(color: navy, fontFamily: 'Louis', fontWeight: FontWeight.bold),
        ),
        backgroundColor: white,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection('posts')
                  .doc(postId)
                  .collection('comments')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text('no comments yet.', style: TextStyle(
                      color: grey,
                      fontFamily: 'Louis'
                  ),));
                }
                final comments = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: comments.length,
                  itemBuilder: (context, index) {
                    final comment = comments[index];
                    final isLikedByUser = comment.reference
                        .collection('likes')
                        .doc(currentUser?.uid)
                        .get()
                        .then((doc) => doc.exists);
                    return Card(
                      color: white,
                      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ListTile(
                              leading: CircleAvatar(
                                backgroundImage: comment['userPhoto'] != null &&
                                    comment['userPhoto'].isNotEmpty
                                    ? NetworkImage(comment['userPhoto'])
                                    : null,
                                child: comment['userPhoto'] == null ||
                                    comment['userPhoto'].isEmpty
                                    ? Image.asset('lib/assets/user.png')
                                    : null,
                              ),
                              title: Text(comment['userName'], style: TextStyle(
                                  fontFamily: 'Louis',
                                  fontWeight: FontWeight.bold,
                                  color: navy
                              ),),
                              subtitle: Builder(
                                builder: (context) {
                                  final timestamp = comment['timestamp']?.toDate() ?? DateTime.now();
                                  final now = DateTime.now();
                                  final difference = now.difference(timestamp);

                                  if (difference.inDays >= 3) {
                                    // Lebih dari atau sama dengan 1 hari, tampilkan format waktu lengkap
                                    return Text(
                                      DateFormat('HH:mm dd/MM/yy').format(timestamp),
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
                            ),
                            const SizedBox(height: 8),
                            Text(comment['content'],
                                style: TextStyle(fontSize: 16, color: navy, fontFamily: 'Louis')),
                            const SizedBox(height: 10),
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
                                            color: grey);
                                      }
                                      return Icon(
                                          snapshot.data == true
                                              ? Icons.thumb_up_alt
                                              : Icons.thumb_up_alt_outlined,
                                          color: snapshot.data == true
                                              ? navy
                                              : grey
                                      );
                                    },
                                  ),
                                  onPressed: () async {
                                    final commentRef = FirebaseFirestore.instance
                                        .collection('posts')
                                        .doc(postId)
                                        .collection('comments')
                                        .doc(comment.id);
                                    if (await isLikedByUser) {
                                      await audioPlayer.play(AssetSource('sounds/like.mp3')).catchError((error) {
                                        if (kDebugMode) {
                                          print('Error memutar suara: $error');
                                        }
                                      });
                                      await commentRef
                                          .collection('likes')
                                          .doc(currentUser?.uid)
                                          .delete();
                                      await commentRef.update({
                                        'likesCount': FieldValue.increment(-1),
                                      });
                                    } else {
                                      await audioPlayer.play(AssetSource('sounds/like.mp3')).catchError((error) {
                                        if (kDebugMode) {
                                          print('Error memutar suara: $error');
                                        }
                                      });
                                      await commentRef
                                          .collection('likes')
                                          .doc(currentUser?.uid)
                                          .set({
                                        'userId': currentUser?.uid,
                                        'timestamp': FieldValue.serverTimestamp(),
                                      });
                                      await commentRef.update({
                                        'likesCount': FieldValue.increment(1),
                                      });
                                    }
                                  },
                                ),
                                if ((comment['likesCount'] ?? 0) > 0)
                                  Text(
                                    '${comment['likesCount']}',
                                    style: TextStyle(fontSize: 14, fontFamily: 'Louis', color: navy),
                                  ),
                                const SizedBox(width: 16),
                                TextButton(
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) {
                                        final replyController =
                                        TextEditingController();
                                        return AlertDialog(
                                          backgroundColor: white,
                                          title: Text('Reply comment', style: TextStyle(
                                              color: navy,
                                              fontFamily: 'Louis',
                                            fontWeight: FontWeight.bold
                                          ),),
                                          content: TextField(
                                            cursorColor: navy,

                                            style: TextStyle(fontFamily: 'Louis', color: navy),
                                            controller: replyController,
                                            decoration: InputDecoration(
                                                hintText: 'Write your reply',
                                                hintStyle: TextStyle(
                                                    color: grey,
                                                    fontFamily: 'Louis'
                                                )
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                              child: Text(
                                                'Cancel',
                                                style: TextStyle(
                                                    color: navy,
                                                    fontFamily: 'Louis',
                                                  fontWeight: FontWeight.bold
                                                ),
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () async {
                                                if (replyController
                                                  .text.isNotEmpty) {
                                                    await comment.reference
                                                      .collection('replies')
                                                      .add({
                                                        'userId': currentUser?.uid,
                                                        'userName': currentUser?.displayName ?? 'Anonim',
                                                        'userPhoto': currentUser?.photoURL ?? '',
                                                        'content': replyController.text,
                                                        'timestamp': FieldValue.serverTimestamp(),
                                                      }
                                                    );
                                                    await audioPlayer.play(AssetSource('sounds/post.mp3')).catchError((error) {
                                                      if (kDebugMode) {
                                                        print('Error memutar suara: $error');
                                                      }
                                                    });
                                                  Navigator.pop(context);
                                                  ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                      SnackBar(
                                                        backgroundColor: navy,
                                                        content: Text(
                                                          'Reply successfully added', style: TextStyle(color: white, fontFamily: 'Louis'),)),
                                                  );
                                                }
                                              },
                                              child: Text('Send',
                                                style: TextStyle(
                                                    color: navy,
                                                    fontFamily: 'Louis',
                                                  fontWeight: FontWeight.bold
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                  child: Text('Reply',
                                    style: TextStyle(color: navy, fontFamily: 'Louis'),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(),
                            StreamBuilder(
                              stream: comment.reference
                                  .collection('replies')
                                  .orderBy('timestamp', descending: true)
                                  .snapshots(),
                              builder: (context,
                                  AsyncSnapshot<QuerySnapshot> replySnapshot) {
                                if (!replySnapshot.hasData ||
                                    replySnapshot.data!.docs.isEmpty) {
                                  return const SizedBox();
                                }
                                final replies = replySnapshot.data!.docs;
                                return Column(
                                  children: replies.map((reply) {
                                    return ListTile(
                                      leading: CircleAvatar(
                                        radius: 15,
                                        backgroundImage: reply['userPhoto'] !=
                                            null &&
                                            reply['userPhoto'].isNotEmpty
                                            ? NetworkImage(reply['userPhoto'])
                                            : null,
                                        child: reply['userPhoto'] == null ||
                                            reply['userPhoto'].isEmpty
                                            ? Image.asset('lib/assets/user.png')
                                            : null,
                                      ),
                                      title: Text(
                                        reply['userName'] != null && reply['userName'].isNotEmpty
                                            ? reply['userName']
                                            : 'Anonim',
                                        style: TextStyle(
                                          fontFamily: 'Louis',
                                          fontWeight: FontWeight.bold,
                                          color: navy,
                                        ),
                                      ),
                                      subtitle: Text(reply['content'], style: TextStyle(
                                          fontFamily: 'Louis',
                                          color: navy
                                      ),
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: white,
              border: Border.all(color: grey),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    cursorColor: navy,
                    style: TextStyle(
                      fontFamily: 'Louis',
                      color: navy
                    ),
                    controller: commentController,
                    decoration: InputDecoration(
                      icon: Image.asset(
                        'lib/assets/write.png',
                        height: 25,
                        color: navy,
                      ),
                      hintText: 'add your comment',
                      hintStyle: TextStyle(color: grey, fontFamily: 'Louis'),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: Image.asset('lib/assets/send.png', height: 20, color: navy,),
                  onPressed: addComment,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}