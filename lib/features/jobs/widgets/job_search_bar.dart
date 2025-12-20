// features/jobs/widgets/job_search_bar.dart

import 'package:flutter/material.dart';

class JobSearchBar extends StatelessWidget implements PreferredSizeWidget {
  final String hintText;
  final Function(String) onSearch;
  
  const JobSearchBar({
    super.key,
    this.hintText = "Tìm kiếm theo tiêu đề, mô tả, hoặc địa điểm...",
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: TextField(
        onChanged: onSearch,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25.0),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[200],
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(60.0);
}