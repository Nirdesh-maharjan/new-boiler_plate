import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:newboiler_plate/providers/profile_provider.dart';
import 'package:newboiler_plate/utilities/api_helper.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Watch the provider for changes
    return Scaffold(
      appBar: AppBar(
        title: Text('My Profile'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () => _refreshProfile(context),
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Consumer<ProfileProvider>(
        builder: (context, provider, child) {
          // Show error message
          if (provider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${provider.errorMessage}'),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _retryLoad(context),
                    child: Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Show login prompt if not logged in
          if (!provider.isLoggedIn) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Not logged in'),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/login'),
                    child: Text('Login'),
                  ),
                ],
              ),
            );
          }

          // Show user profile
          final user = provider.currentUser!;
          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                // Profile Photo
                CircleAvatar(
                  radius: 60,
                  backgroundImage: user.profilePhotoUrl != null
                      ? NetworkImage(user.profilePhotoUrl!)
                      : null,
                  child: user.profilePhotoUrl == null
                      ? Icon(Icons.person, size: 60)
                      : null,
                ),
                SizedBox(height: 16),

                // Full Name
                Text(
                  user.fullName,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),

                // Email
                Text(
                  user.email,
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
                SizedBox(height: 8),

                // Status Badge
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: user.isOnline ? Colors.green : Colors.grey,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    user.isOnline ? 'Online' : 'Offline',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                SizedBox(height: 24),

                // Details Card
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        _buildInfoRow('Type', user.type),
                        _buildInfoRow('Status', user.status),
                        _buildInfoRow('Platform', user.platform),
                        if (user.address != null)
                          _buildInfoRow('Address', user.address!),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 16),

                // Photos Section
                if (user.photos.isNotEmpty)
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Photos',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          SizedBox(
                            height: 100,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: user.photos.length,
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: EdgeInsets.only(right: 8),
                                  child: Container(
                                    width: 100,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[300],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child:
                                        user.photos[index]['photoUrl'] != null
                                        ? Image.network(
                                            user.photos[index]['photoUrl'],
                                            fit: BoxFit.cover,
                                          )
                                        : Icon(Icons.image),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _refreshProfile(BuildContext context) async {
    final provider = context.read<ProfileProvider>();
    await provider.refreshUserProfile();

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Profile refreshed')));
  }

  void _logout(BuildContext context) async {
    final provider = context.read<ProfileProvider>();
    await provider.logout();

    // Navigate to login screen
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _retryLoad(BuildContext context) async {
    final provider = context.read<ProfileProvider>();
    await provider.loadUserFromStorage();
  }
}
