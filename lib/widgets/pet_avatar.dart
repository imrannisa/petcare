import 'package:flutter/material.dart';

class PetAvatar extends StatelessWidget {

  final String? image;

  const PetAvatar({super.key, this.image});

  @override
  Widget build(BuildContext context) {

    return CircleAvatar(
      radius: 28,
      backgroundColor: Colors.teal.shade100,
      backgroundImage:
          image != null ? NetworkImage(image!) : null,
      child: image == null
          ? const Icon(Icons.pets, color: Colors.teal)
          : null,
    );
  }
}