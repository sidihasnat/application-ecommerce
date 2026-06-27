import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AboutController extends GetxController {
  var selectedMember = 0.obs;

  void selectMember(int index) {
    selectedMember.value = index;
  }
}

class AboutPage extends StatelessWidget {
  final AboutController controller = Get.put(AboutController());

  final List<Map<String, dynamic>> teamMembers = [
    {
      'name': 'Mariem Louly',
      'role': 'Développeuse Frontend et Backend',
      'description': 'Spécialité DAII',
      'avatar': 'assets/images/member1.jpg',
      'skills': ['Flutter', 'Dart', 'UI/UX','Firebase', 'API', 'Database'],
    },
    {
      'name': 'sidi hasnat',
      'role': 'Développeur Frontend et Backend',
      'description': 'Spécialité DAII',
      'avatar': 'assets/images/member2.jpg',
      'skills': ['Flutter', 'Dart', 'UI/UX','Firebase', 'API', 'Database'],
    },
    {
      'name': 'khadi limam',
      'role': 'Développeuse Frontend et Backend',
      'description': 'Spécialité DAII',
      'avatar': 'assets/images/member3.jpg',
      'skills': ['Flutter', 'Dart', 'UI/UX','Firebase', 'API', 'Database'],
    },
    {
      'name': 'El mouna',
      'role': 'partie web ',
      'description': 'Spécialité DAII',
      'avatar': 'assets/images/member4.jpg',
      'skills': ['HTML', 'CSS', 'JS',],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'À Propos',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Color(0xFF2C3E50),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Logo et Titre
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2C3E50), Color(0xFF3498DB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 15,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              padding: EdgeInsets.all(30),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.shopping_bag,
                      size: 40,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'CLOTHERS',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Votre boutique de mode en ligne',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 30),

            // Section Description
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              padding: EdgeInsets.all(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Color(0xFF3498DB),
                        size: 28,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Notre Mission',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Clothers est une application de boutique en ligne moderne développée par une équipe passionnée d\'étudiants de l\'Université de Nouakchott. Notre mission est de révolutionner l\'expérience d\'achat de vêtements en Mauritanie en offrant une plateforme intuitive, sécurisée et accessible à tous.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                      height: 1.6,
                    ),
                  ),
                  SizedBox(height: 20),
                  Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Color(0xFF3498DB).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.school,
                          color: Color(0xFF3498DB),
                          size: 24,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Projet étudiant - Université de Nouakchott',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2C3E50),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 30),

            // Section Équipe
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              padding: EdgeInsets.all(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.people,
                        color: Color(0xFF3498DB),
                        size: 28,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Notre Équipe',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  // Liste des membres de l'équipe
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: teamMembers.length,
                    itemBuilder: (context, index) {
                      final member = teamMembers[index];
                      return Obx(() => AnimatedContainer(
                        duration: Duration(milliseconds: 300),
                        margin: EdgeInsets.only(bottom: 15),
                        decoration: BoxDecoration(
                          color: controller.selectedMember.value == index
                              ? Color(0xFF3498DB).withOpacity(0.1)
                              : Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: controller.selectedMember.value == index
                                ? Color(0xFF3498DB)
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: InkWell(
                          onTap: () => controller.selectMember(index),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: EdgeInsets.all(15),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor: Color(0xFF3498DB),
                                  child: Text(
                                    member['name'].toString().split(' ')[0][0] +
                                        member['name'].toString().split(' ')[1][0],
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        member['name'],
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF2C3E50),
                                        ),
                                      ),
                                      SizedBox(height: 5),
                                      Text(
                                        member['role'],
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF3498DB),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (controller.selectedMember.value == index) ...[
                                        SizedBox(height: 10),
                                        Text(
                                          member['description'],
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                        SizedBox(height: 10),
                                        Wrap(
                                          spacing: 8,
                                          children: (member['skills'] as List<String>)
                                              .map((skill) => Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Color(0xFF3498DB),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              skill,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ))
                                              .toList(),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Icon(
                                  controller.selectedMember.value == index
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: Color(0xFF3498DB),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ));
                    },
                  ),
                ],
              ),
            ),

            SizedBox(height: 30),

            // Section Contact
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF3498DB), Color(0xFF2C3E50)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 15,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              padding: EdgeInsets.all(25),
              child: Column(
                children: [
                  Icon(
                    Icons.contact_mail,
                    color: Colors.white,
                    size: 32,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Contactez-nous',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Pour toute question ou suggestion, n\'hésitez pas à nous contacter.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildContactButton(
                        icon: Icons.email,
                        label: 'Email',
                        onTap: () => Get.snackbar(
                          'Contact',
                          'clothers@univ-nkc.mr',
                          backgroundColor: Colors.white,
                          colorText: Color(0xFF2C3E50),
                        ),
                      ),
                      _buildContactButton(
                        icon: Icons.phone,
                        label: 'Téléphone',
                        onTap: () => Get.snackbar(
                          'Contact',
                          '+222 XX XX XX XX',
                          backgroundColor: Colors.white,
                          colorText: Color(0xFF2C3E50),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // Copyright
            Center(
              child: Text(
                '© 2025 Clothers - Université de Nouakchott',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}