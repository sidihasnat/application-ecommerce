import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/vipcontroller.dart';
import 'GAjouterVip.dart';

class VipInfo extends StatelessWidget {
  final VipController controller;
  VipInfo({required this.controller});

  @override
  Widget build(BuildContext context) {
    final vip = controller.listv[0];
    Color niveauColor;
    Color niveauGradientColor;
    IconData levelIcon;

    if (vip.niveau == 2) {
      niveauColor = const Color(0xFF1976D2);
      niveauGradientColor = const Color(0xFF42A5F5);
      levelIcon = Icons.star;
    } else if (vip.niveau == 3) {
      niveauColor = const Color(0xFFD32F2F);
      niveauGradientColor = const Color(0xFFEF5350);
      levelIcon = Icons.diamond;
    } else {
      niveauColor = const Color(0xFF616161);
      niveauGradientColor = const Color(0xFF9E9E9E);
      levelIcon = Icons.circle;
    }

    final paddingValue = vip.niveau > 2
        ? EdgeInsets.symmetric(horizontal: 86, vertical: 15)
        : EdgeInsets.symmetric(horizontal: 16, vertical: 15);

    return Center(
      child: Container(
        padding: EdgeInsets.all(20),
        width: 390,
        height: 420,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Colors.grey[50]!,
            ],
          ),
          border: Border.all(color: Colors.grey[300]!, width: 1.5),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: Offset(0, 8),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [niveauColor.withOpacity(0.1), niveauColor.withOpacity(0.05)],
                ),
                border: Border.all(color: niveauColor.withOpacity(0.3), width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(45),
                child: Image.asset(
                  "images/VIP.jpg",
                  width: 90,
                  height: 90,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(height: 20),
            Column(
              children: [
                Text(
                  "Votre Niveau",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [niveauColor, niveauGradientColor],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: niveauColor.withOpacity(0.3),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        levelIcon,
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        "Niveau ${vip.niveau}",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 20),

            Container(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.schedule,
                    color: Colors.grey[600],
                    size: 17,
                  ),
                  SizedBox(width: 4),
                  Text(
                    "Date d'exp: ",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Colors.grey[700],
                    ),
                  ),
                  Text(
                    vip.duree,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showChangeDureeDialog(context, controller),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black87,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      elevation: 2,
                      shadowColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.grey[300]!, width: 1),
                      ),
                    ),
                    child:
                        Text(
                          "Prolongez votre abonnement",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                  ),
                ),
                if (vip.niveau < 3) ...[
                  SizedBox(width: 10),
                  ElevatedButton(
                      onPressed: () => _showChangePlanDialog(context, controller),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: niveauColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16,horizontal: 13),
                        elevation: 3,
                        shadowColor: niveauColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child:
                          Text(
                            "changer de plan",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                    ),
                ]
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class Vip extends StatelessWidget {
  final int userId;

  Vip({required this.userId});

  @override
  Widget build(BuildContext context) {
    final VipController controller = Get.put(VipController(userId));

    return Scaffold(
      appBar: AppBar(
        title: Text("VIP", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25)),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator(color: Colors.black,));
        }

        if (controller.listv.isEmpty) {
          return Center(child: Text("Aucune donnée VIP disponible."));
        }

        if (controller.listv[0].niveau == 0) {
          return VipEnregistre(controller: controller);
        } else {
          return VipInfo(controller: controller);
        }
      }),
    );
  }
}

class VipEnregistre extends StatelessWidget {
  final VipController controller;
  VipEnregistre({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 395,
        height: 450,
        padding: EdgeInsets.all(5),
        margin: EdgeInsets.all(5),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black, width: 1),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Center(
          child: Column(
            children: [
              SizedBox(height: 20),
              Image.asset("images/VIP.jpg", width: 140, height: 140),
              SizedBox(height: 10),
              Text(
                "Boostez vos ventes avec l'abonnement VIP",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              SizedBox(height: 5),
              Text(
                "Abonnez-vous à notre plan VIP et faites en sorte que vos produits apparaissent en tête de liste pour plus de visibilité et d'opportunités de vente.",
                style: TextStyle(fontSize: 18.4),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Get.to(() => AjouterVip(userId: controller.userId));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Text(
                  "Abonnez-vous maintenant !!",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
void _showChangePlanDialog(BuildContext context, VipController controller) {
  int currentLevel = controller.listv[0].niveau;
  int nextLevel = currentLevel + 1;

  LinearGradient niveauGradient = nextLevel == 2
      ? LinearGradient(
    colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  )
      : LinearGradient(
    colors: [Color(0xFFE53935), Color(0xFFEF5350)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  Get.defaultDialog(
    title: "Changer vers Niveau $nextLevel",
    titleStyle: TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 20,
      color: Color(0xFF2C3E50),
    ),
    backgroundColor: Colors.white,
    radius: 20,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 10),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            gradient: niveauGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: (nextLevel == 2 ? Colors.blue : Colors.red).withOpacity(0.3),
                spreadRadius: 2,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.diamond,
                color: Colors.white,
                size: 24,
              ),
              SizedBox(width: 8),
              Text(
                "Niveau $nextLevel",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 20),

        Text(
          "Souhaitez-vous passer au niveau $nextLevel ?",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF34495E),
          ),
        ),

        SizedBox(height: 8),

        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.shade200),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 6),
              Text(
                "Le cout sera déduit de votre solde",
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.orange.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 24),
      ],
    ),
    actions: [
          TextButton(
            onPressed: () => Get.back(),
            style: TextButton.styleFrom(
              backgroundColor: Colors.grey.shade100,
              foregroundColor: Color(0xFF7F8C8D),
              padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              elevation: 0,
            ),
            child: Text(
                  "Annuler",
                  style: TextStyle(fontWeight: FontWeight.bold,color: Colors.black),
                ),
          ),

          ElevatedButton(
            onPressed: () => controller.upgradeVip(),
            style: ElevatedButton.styleFrom(
              backgroundColor: nextLevel == 2 ? Color(0xFF1976D2) : Color(0xFFE53935),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
              shadowColor: (nextLevel == 2 ? Colors.blue : Colors.red).withOpacity(0.4),
            ),
            child: Text(
                  "Confirmer",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
          ),
    ],
  );
}

void _showChangeDureeDialog(BuildContext context, VipController controller) {
  int? tempDuree;

  Get.defaultDialog(
    title: "Prolongez votre abonnement",
    titleStyle: TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 20,
      color: Color(0xFF2C3E50),
    ),
    backgroundColor: Colors.white,
    radius: 20,
    content: StatefulBuilder(
      builder: (context, setState) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.access_time,
                size: 32,
                color: Colors.blue.shade700,
              ),
            ),
            SizedBox(height: 16),

            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  RadioListTile<int>(
                    title:
                        Text(
                          "1 Mois",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                    value: 1,
                    activeColor: Colors.blue,
                    groupValue: tempDuree,
                    onChanged: (val) {
                      setState(() {
                        tempDuree = val;
                      });
                    },
                  ),
                  Divider(height: 1, color: Colors.grey.shade300),
                  RadioListTile<int>(
                    title:Text(
                          "3 Mois",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                    value: 3,
                    activeColor: Colors.blue,
                    groupValue: tempDuree,
                    onChanged: (val) {
                      setState(() {
                        tempDuree = val;
                      });
                    },
                  ),
                  Divider(height: 1, color: Colors.grey.shade300),
                  RadioListTile<int>(
                    title: Text(
                          "1 an",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                    value: 12,
                    activeColor: Colors.blue,
                    groupValue: tempDuree,
                    onChanged: (val) {
                      setState(() {
                        tempDuree = val;
                      });
                    },
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.account_balance_wallet,
                    size: 18,
                    color: Colors.orange.shade700,
                  ),
                  SizedBox(width: 6),
                  Text(
                    "Le coût sera déduit de votre solde",
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.orange.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
    actions: [
      TextButton(
        onPressed: () => Get.back(),
        style: TextButton.styleFrom(
          backgroundColor: Colors.grey.shade100,
          foregroundColor: Color(0xFF7F8C8D),
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey.shade300),
          ),
          elevation: 0,
        ),
        child:
            Text(
              "Annuler",
              style: TextStyle(fontWeight: FontWeight.bold,color: Colors.black),
            ),
      ),

      ElevatedButton(
        onPressed: () {
          if (tempDuree != null) {
            controller.selectedDureeAjouter.value = tempDuree;
            Get.back();
            controller.prolongerAbonnement();
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          shadowColor: Colors.green.withOpacity(0.4),
        ),
        child: Text(
              "Confirmer",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
      ),
    ],
  );
}

