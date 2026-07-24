// lib/home_screen.dart
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:newboiler_plate/profile/edit_profile_screen.dart';
import 'package:newboiler_plate/utilities/api_helper.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/profile_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('API Demo')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => allAPI(
                '/posts/1',
                method: HttpMethod.get,
                onSuccess: (response) {
                  _showSnackBar(context, response?.data?['title']);
                },
                onFailure: (error) {
                  _showSnackBar(context, "Error");
                },
              ),
              child: const Text('GET Request'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => allAPI('/post/1'),
              child: const Text('POST Request'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => allAPI(
                '/v1/api/continue_with',
                method: HttpMethod.put,
                baseURL: "https://pauroti.com",
                data: {"title": "heelo", "body": "dear"},
                onSuccess: (response) {
                  _showSnackBar(context, response.data?['title']);
                },
                onFailure: (error) {
                  _showSnackBar(context, error.response?.data?['message']);
                },
              ),
              child: const Text('Put Request'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () async {
                allAPI(
                  '/posts/1',
                  method: HttpMethod.delete,
                  onSuccess: (response) {
                    allAPI('/posts');
                  },
                );
              },
              child: const Text('Delete Request'),
            ),
            ElevatedButton(
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => ProfileScreen()),
                );
              },
              child: const Text("profile"),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }
}
