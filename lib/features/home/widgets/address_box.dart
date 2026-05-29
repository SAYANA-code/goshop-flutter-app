import 'package:flutter/material.dart';
import 'package:flutter_application/provider/user_provider.dart';
import 'package:provider/provider.dart';

class AddressBox extends StatelessWidget {
  const AddressBox({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    final address =
        user.address.trim().isEmpty ? 'Set delivery address' : user.address;

    return Container(
      height: 40,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromARGB(255, 114, 226, 221),
            Color.fromARGB(255, 162, 236, 233),
          ],
          stops: [0.5, 1],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const Icon(Icons.location_on_outlined,
              size: 18, color: Colors.black87),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Deliver to ${user.name.isEmpty ? "you" : user.name} — $address',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
                color: Colors.black87,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.arrow_drop_down_rounded,
              size: 20, color: Colors.black87),
        ],
      ),
    );
  }
}
