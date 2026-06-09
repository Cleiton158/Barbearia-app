import 'package:flutter/material.dart';

class PerfilClientePage extends StatelessWidget {
  const PerfilClientePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Meu Perfil'),
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFFD4AF37),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFFD4AF37),
              child: Icon(
                Icons.person,
                size: 60,
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Cleiton Silva',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            Card(
              color: Colors.grey[900],
              child: const ListTile(
                leading: Icon(
                  Icons.email,
                  color: Color(0xFFD4AF37),
                ),
                title: Text(
                  'cliente@email.com',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Card(
              color: Colors.grey[900],
              child: const ListTile(
                leading: Icon(
                  Icons.phone,
                  color: Color(0xFFD4AF37),
                ),
                title: Text(
                  '(86) 99999-9999',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: Colors.black,
              ),
              onPressed: () {},
              child: const Text('Editar Perfil'),
            ),
          ],
        ),
      ),
    );
  }
}