import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

void main() {
  runApp(CoconutBarApp());
}

class CoconutBarApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Coconut Bar",
      theme: ThemeData(
        scaffoldBackgroundColor: Color(0xFFF6F1E8),
        fontFamily: "Arial",
      ),
      home: CafeScreen(),
    );
  }
}

class CafeScreen extends StatefulWidget {
  @override
  State<CafeScreen> createState() => _CafeScreenState();
}

class _CafeScreenState extends State<CafeScreen> {
  final Color brown = Color(0xFF8B6F47);
  final Color gold = Color(0xFFC6A75E);

  final Color mint = Color(0xFF8ED1B2);
  final Color coral = Color(0xFFFF8A80);
  final Color sky = Color(0xFF81D4FA);
  final Color lavender = Color(0xFFB39DDB);

  int pageIndex = 0;

  List<Map<String, dynamic>> menu = [
    {
      "name": "Coconut Water \n(น้ำมะพร้าวน้ำหอม)",
      "price": 49,
      "image": "assets/coconut_water.png",
    },
    {
      "name": "Coconut Espresso \n(เอสเปรสโซ่มะพร้าว)",
      "price": 59,
      "image": "assets/espresso.png",
    },
    {
      "name": "Coconut Americano \n(อเมริกาโน่มะพร้าว)",
      "price": 59,
      "image": "assets/americano.png",
    },
    {
      "name": "Coconut Latte \n(ลาเต้มะพร้าว)",
      "price": 65,
      "image": "assets/latte.png",
    },
    {
      "name": "Coconut Cappuccino \n(คาปูชิโน่มะพร้าว)",
      "price": 69,
      "image": "assets/cappuccino.png",
    },
    {
      "name": "Coconut Cocoa \n(โกโก้มะพร้าว)",
      "price": 69,
      "image": "assets/cocoa.png",
    },
    {
      "name": "Coconut Matcha Latte \n(มัทฉะลาเต้มะพร้าว)",
      "price": 79,
      "image": "assets/matcha.png",
    },
    {
      "name": "Coconut Pudding \n(พุดดิ้งมะพร้าวอ่อน)",
      "price": 29,
      "image": "assets/pudding.png",
    },
    {
      "name": "Coconut Ice Cream \n(ไอศกรีมมะพร้าว)",
      "price": 29,
      "image": "assets/icecream.png",
    },
    {
      "name": "Croissant \n(ครัวซอง)",
      "price": 29,
      "image": "assets/croissant.png",
    },
    {
      "name": "Coconut Croissant \n(ครัวซองมะพร้าว)",
      "price": 39,
      "image": "assets/coconut_croissant.png",
    },
    {
      "name": "Coconut Butter Toast \n(ขนมปังเนยมะพร้าว)",
      "price": 59,
      "image": "assets/toast.png",
    },
    {
      "name": "Coconut Chocolate Toast \n(ขนมปังช็อกโกแลตมะพร้าว)",
      "price": 69,
      "image": "assets/choco_toast.png",
    },
  ];

  List<Map<String, dynamic>> cart = [];
  List<Map<String, dynamic>> orders = [];
  Map<String, int> members = {};

  TextEditingController phoneCtrl = TextEditingController();
  TextEditingController cashCtrl = TextEditingController();
  TextEditingController loginCtrl = TextEditingController();

  bool cardLoading = false;
  bool loggedIn = false;
  bool payrollUnlocked = false;
  TextEditingController payrollPassCtrl = TextEditingController();

  double get subtotal {
    double sum = 0;
    for (var c in cart) {
      sum += c["price"] * c["qty"];
    }
    return sum;
  }

  double get total => subtotal - redeemDiscount;

  double get totalSales {
    double sum = 0;
    for (var o in orders) {
      sum += o["total"];
    }
    return sum;
  }

  double get avgBill {
    if (orders.isEmpty) return 0;
    return totalSales / orders.length;
  }

  void applyRedeem() {
    String phone = phoneCtrl.text.trim();

    int currentPoints = members[phone] ?? 0;

    if (currentPoints >= 100) {
      int usable = currentPoints ~/ 100;

      setState(() {
        redeemPoints = usable * 100;
        redeemDiscount = usable * 10;
      });
    }
  }

  void addItem(Map<String, dynamic> item) {
    setState(() {
      int index = cart.indexWhere((e) => e["name"] == item["name"]);
      if (index >= 0) {
        cart[index]["qty"]++;
      } else {
        cart.add({"name": item["name"], "price": item["price"], "qty": 1});
      }
    });
  }

  void completeOrder(String method, double finalTotal) async {
    if (cart.isEmpty) return;

    double savedSubtotal = subtotal;

    String orderId = "ORD${DateTime.now().millisecondsSinceEpoch}";

    List<Map<String, dynamic>> receiptItems = List.from(cart);

    orders.add({
      "id": orderId,
      "date": DateTime.now(),
      "items": receiptItems,
      "subtotal": savedSubtotal,
      "total": finalTotal,
      "method": method,
    });
    for (var item in cart) {
      String name = item["name"];
      int qty = item["qty"];

      menuSales[name] = (menuSales[name] ?? 0) + qty;
    }

    // ================= MEMBER LOGIC =================
    String phone = phoneCtrl.text.trim();

    if (phone.isNotEmpty) {
      int current = members[phone] ?? 0;

      // หักแต้ม
      if (redeemPoints > 0) {
        current -= redeemPoints;
      }

      // เพิ่มแต้มใหม่
      int earnedPoints = (finalTotal / 10).floor();
      current += earnedPoints;

      members[phone] = current;
    }

    // ================= RECEIPT DIALOG (ของเดิมคุณ) =================
    showDialog(
      context: context,
      builder: (_) => Dialog(
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Center(
          child: Container(
            width: 360,
            padding: EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      Text(
                        "Coconut Bar",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Asoke CBD, Bangkok",
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                Divider(),
                Text("Order ID: $orderId", style: TextStyle(fontSize: 12)),
                Text(
                  "Date: ${DateTime.now().toString().substring(0, 19)}",
                  style: TextStyle(fontSize: 12),
                ),
                SizedBox(height: 15),
                Divider(),
                ...receiptItems.map((e) {
                  double itemTotal = e["price"] * e["qty"];
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Text(
                            "${e["name"]} x${e["qty"]}",
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            "${itemTotal.toInt()}",
                            textAlign: TextAlign.right,
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                SizedBox(height: 12),
                Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Subtotal", style: TextStyle(fontSize: 13)),
                    Text(
                      "${savedSubtotal.toInt()}",
                      style: TextStyle(fontSize: 13),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "TOTAL",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "${finalTotal.toInt()} ฿",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text("Done"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // ================= RESET =================
    setState(() {
      cart.clear();
      cashCtrl.clear();
      redeemPoints = 0;
      redeemDiscount = 0;
    });
  }

  Widget premiumCard(Widget child) {
    return Container(
      padding: EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: pageIndex,
            backgroundColor: Color(0xFFF4E6D3),
            selectedIconTheme: IconThemeData(color: brown),
            selectedLabelTextStyle: TextStyle(color: brown),
            labelType: NavigationRailLabelType.all,
            onDestinationSelected: (i) => setState(() => pageIndex = i),
            destinations: [
              NavigationRailDestination(
                icon: Icon(Icons.point_of_sale),
                label: Text("POS"),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.dashboard),
                label: Text("Dashboard"),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.business),
                label: Text("Executive"),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.payments),
                label: Text("Payroll"),
              ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: IndexedStack(
                index: pageIndex,
                children: [
                  buildPOS(),
                  buildDashboard(),
                  buildExecutive(),
                  buildPayroll(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPOS() {
    double cash = double.tryParse(cashCtrl.text) ?? 0;
    double change = cash - total;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ================= LEFT : MENU =================
            Expanded(
              flex: 7,
              child: premiumCard(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [gold, brown]),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "Select Menu",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    /// MENU GRID
                    Expanded(
                      child: GridView.builder(
                        itemCount: menu.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: constraints.maxWidth > 1500 ? 4 : 3,
                          mainAxisSpacing: 20,
                          crossAxisSpacing: 20,
                          childAspectRatio: 0.7,
                        ),
                        itemBuilder: (context, index) {
                          var item = menu[index];
                          return GestureDetector(
                            onTap: () => addItem(item),
                            child: Container(
                              padding: EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: [
                                  Color(0xFFFFF3E0),
                                  Color(0xFFE3F2FD),
                                  Color(0xFFE8F5E9),
                                  Color(0xFFF3E5F5),
                                ][index % 4],
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: gold.withOpacity(0.4),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 8,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    height: 160,
                                    width: double.infinity,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: Image.asset(
                                        item["image"],
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),

                                  SizedBox(height: 10),

                                  Text(
                                    item["name"],
                                    style: TextStyle(fontSize: 14),
                                  ),

                                  SizedBox(height: 4),

                                  Text(
                                    "${item["price"]} ฿",
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: brown,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(width: 30),

            /// ================= RIGHT : ORDER =================
            Expanded(
              flex: 5,
              child: premiumCard(
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Current Order",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: brown,
                        ),
                      ),

                      SizedBox(height: 20),

                      /// ITEM LIST
                      ListView(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        children: cart.map((c) {
                          double itemTotal = c["price"] * c["qty"];
                          return Padding(
                            padding: EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(flex: 4, child: Text(c["name"])),

                                Expanded(flex: 2, child: Text("${c["price"]}")),

                                Expanded(
                                  flex: 3,
                                  child: Row(
                                    children: [
                                      IconButton(
                                        icon: Icon(Icons.remove_circle_outline),
                                        onPressed: () {
                                          setState(() {
                                            if (c["qty"] > 1) {
                                              c["qty"]--;
                                            }
                                          });
                                        },
                                      ),
                                      Text(
                                        "${c["qty"]}",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.add_circle_outline),
                                        onPressed: () {
                                          setState(() {
                                            c["qty"]++;
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                ),

                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    itemTotal.toStringAsFixed(0),
                                    textAlign: TextAlign.right,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),

                      Divider(height: 30),

                      /// SUMMARY
                      summaryRow("Subtotal", "${subtotal.toInt()} ฿"),

                      if (redeemDiscount > 0)
                        summaryRow(
                          "Redeem Discount",
                          "-${redeemDiscount.toInt()} ฿",
                        ),

                      SizedBox(height: 15),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "TOTAL",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "${total.toInt()} ฿",
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: brown,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20),

                      /// MEMBER
                      Text("Member Phone"),

                      TextField(
                        controller: phoneCtrl,
                        onChanged: (_) {
                          setState(() {});
                        },
                      ),

                      SizedBox(height: 8),

                      Text(
                        "Points: ${members[phoneCtrl.text.trim()] ?? 0}",
                        style: TextStyle(color: gold),
                      ),

                      SizedBox(height: 10),

                      /// 🔥 ปุ่ม Redeem
                      ElevatedButton.icon(
                        onPressed: (members[phoneCtrl.text.trim()] ?? 0) >= 100
                            ? applyRedeem
                            : null,
                        icon: Icon(Icons.card_giftcard),
                        label: Text("Redeem 100 pts = 10฿"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: gold,
                          foregroundColor: Colors.white,
                        ),
                      ),

                      SizedBox(height: 10),

                      /// 🔥 แสดงว่าใช้แต้มไปแล้ว
                      if (redeemDiscount > 0)
                        Text(
                          "ใช้แต้ม $redeemPoints pts ลด ${redeemDiscount.toInt()} ฿",
                          style: TextStyle(color: Colors.green),
                        ),

                      SizedBox(height: 20),

                      /// CASH
                      TextField(
                        controller: cashCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: "Cash"),
                      ),

                      SizedBox(height: 10),

                      Row(
                        children: [
                          quickCashButton(100),
                          quickCashButton(500),
                          quickCashButton(1000),
                        ],
                      ),

                      SizedBox(height: 10),

                      if (cashCtrl.text.isNotEmpty)
                        Text(
                          change >= 0
                              ? "Change: ${change.toInt()} ฿"
                              : "เงินไม่พอ",
                          style: TextStyle(
                            color: change >= 0 ? brown : Colors.red,
                          ),
                        ),

                      SizedBox(height: 20),

                      /// PAYMENT
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () {
                                if (cash >= total) {
                                  completeOrder("Cash", total);
                                }
                              },
                              child: Text("Cash"),
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: processQRPayment,
                              child: Text("QR"),
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurple,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: processCardPayment,
                              child: Text("Card"),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 10),

                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            cart.clear();
                          });
                        },
                        child: Text("Clear Order"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget summaryRow(String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(title), Text(value)],
      ),
    );
  }

  Widget quickCashButton(int amount) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.only(right: 6),
        child: ElevatedButton(
          onPressed: () {
            setState(() {
              cashCtrl.text = amount.toString();
            });
          },
          child: Text("$amount"),
        ),
      ),
    );
  }

  Widget buildDashboard() {
    // 🔐 LOCK SCREEN
    if (!loggedIn) {
      return Center(
        child: SizedBox(
          width: 400,
          child: premiumCard(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Dashboard Access",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),
                SizedBox(height: 20),
                TextField(
                  controller: loginCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Enter Password 1234",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (loginCtrl.text == "1234") {
                        setState(() {
                          loggedIn = true;
                          loginCtrl.clear();
                        });
                      }
                    },
                    child: Text("Unlock"),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 📊 KPI CALCULATION
    double profit = totalSales - (totalSales * 0.25);

    // 🔥 TOP MENU SORT
    var sortedMenu = menuSales.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return SingleChildScrollView(
      padding: EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Dashboard Overview",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    loggedIn = false;
                  });
                },
                icon: Icon(Icons.logout, color: Colors.red),
                label: Text("Logout", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),

          SizedBox(height: 40),

          /// TOTAL SALES
          premiumCard(
            Center(
              child: Column(
                children: [
                  Text("Total Sales", style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 10),
                  Text(
                    "${currencyFormat.format(totalSales)} ฿",
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: brown,
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 40),

          /// KPI CARDS
          Row(
            children: [
              Expanded(
                child: dashboardCard(
                  "Customers",
                  orders.length.toString(),
                  Icons.people,
                  Colors.purple,
                ),
              ),

              SizedBox(width: 20),

              Expanded(
                child: dashboardCard(
                  "Total Orders",
                  orders.length.toString(),
                  Icons.receipt_long,
                  Colors.blue,
                ),
              ),

              SizedBox(width: 20),

              Expanded(
                child: dashboardCard(
                  "Average Bill",
                  "${currencyFormat.format(avgBill)} ฿",
                  Icons.attach_money,
                  Colors.green,
                ),
              ),

              SizedBox(width: 20),

              Expanded(
                child: dashboardCard(
                  "Net Profit",
                  "${currencyFormat.format(profit)} ฿",
                  Icons.trending_up,
                  Colors.orange,
                ),
              ),
              SizedBox(width: 20),
            ],
          ),

          SizedBox(height: 50),

          /// SALES GRAPH
          premiumCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Sales Trend",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                SizedBox(height: 20),

                salesGraph(),
              ],
            ),
          ),

          SizedBox(height: 50),

          /// TOP SELLING MENU
          premiumCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Top Selling Menu",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                SizedBox(height: 20),

                sortedMenu.isEmpty
                    ? Text("No sales yet", style: TextStyle(color: Colors.grey))
                    : Column(
                        children: sortedMenu.asMap().entries.map((entry) {
                          int rank = entry.key + 1;
                          String name = entry.value.key;
                          int qty = entry.value.value;
                          String medal = "";
                          if (rank == 1) medal = "🥇";
                          if (rank == 2) medal = "🥈";
                          if (rank == 3) medal = "🥉";

                          return Container(
                            padding: EdgeInsets.all(14),
                            margin: EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(color: Colors.black12, blurRadius: 6),
                              ],
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: gold,
                                  child: Text(
                                    medal.isEmpty ? "$rank" : medal,
                                    style: TextStyle(fontSize: 16),
                                  ),
                                ),

                                SizedBox(width: 12),

                                Expanded(child: Text(name)),

                                Text("$qty แก้ว"),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget salesGraph() {
    List<FlSpot> spots = [];

    for (int i = 0; i < orders.length; i++) {
      spots.add(FlSpot(i.toDouble(), orders[i]["total"].toDouble()));
    }

    if (spots.isEmpty) {
      spots.add(FlSpot(0, 0));
    }

    return SizedBox(
      height: 260,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: true),
          borderData: FlBorderData(show: true),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: brown,
              barWidth: 4,
              dotData: FlDotData(show: true),

              belowBarData: BarAreaData(
                show: true,
                color: brown.withOpacity(0.2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildExecutive() {
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = 1;

        if (constraints.maxWidth > 1400) {
          crossAxisCount = 3;
        } else if (constraints.maxWidth > 900) {
          crossAxisCount = 2;
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(30),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 1300),
              child: GridView.count(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 24,
                mainAxisSpacing: 24,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                childAspectRatio: 1.2,
                children: [
                  executiveSection01(),
                  executiveSection02(),
                  executiveSection03(),
                  executiveSection04(),
                  executiveSection05(),
                  executiveSection06(),
                  executiveSection07(),
                  executiveSection08(),
                  executiveSection09(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget executiveCard(String title, IconData icon, Widget child) {
    return Container(
      padding: EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.white, Color(0xFFF7F3EC)]),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: gold.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: brown),
              ),

              SizedBox(width: 12),

              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 20),

          Expanded(child: SingleChildScrollView(child: child)),
        ],
      ),
    );
  }

  /// 01 ข้อมูลธุรกิจ
  Widget executiveSection01() {
    return executiveCard(
      "01 ข้อมูลธุรกิจ",
      Icons.store,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Coconut Bar",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          SizedBox(height: 10),

          Text("📍 ทำเล: อโศก CBD กรุงเทพฯ"),
          Text("🏪 รูปแบบร้าน: Take-away"),

          SizedBox(height: 10),

          Text("แนวคิดธุรกิจ", style: TextStyle(fontWeight: FontWeight.bold)),
          Text("คาเฟ่กาแฟมะพร้าวราคาประหยัด"),
          Text("เน้นปริมาณลูกค้า (Volume Strategy)"),
        ],
      ),
    );
  }

  /// 02 สินค้า
  Widget executiveSection02() {
    return executiveCard(
      "02 สินค้า / ราคา",
      Icons.local_cafe,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Coconut Espresso – 59"),
          Text("Coconut Americano – 59"),
          Text("Coconut Latte – 65"),
          Text("Coconut Cappuccino – 69"),
          Text("Coconut Cocoa – 69"),
          Text("Coconut Matcha Latte – 79"),
        ],
      ),
    );
  }

  /// 03 ลูกค้า
  Widget executiveSection03() {
    return executiveCard(
      "03 วิเคราะห์ลูกค้า",
      Icons.people,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("ลูกค้าเฉลี่ย / วัน"),

          SizedBox(height: 10),

          Text(
            "100 คน",
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: brown,
            ),
          ),

          SizedBox(height: 15),

          Text("Average Bill"),

          Text(
            "66 บาท",
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  /// 04 โครงสร้างพนักงาน
  Widget executiveSection04() {
    return executiveCard(
      "04 โครงสร้างพนักงาน",
      Icons.groups,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("บาริสต้า 2 คน"),
          Text("พนักงานรับออเดอร์ 1 คน"),
          Text("เจ้าของบริหารเอง"),

          SizedBox(height: 10),

          Text(
            "รวมค่าแรง 43,000 บาท",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  /// 05 รายรับ
  Widget executiveSection05() {
    return executiveCard(
      "05 รายรับต่อเดือน",
      Icons.attach_money,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("100 × 66 × 30 วัน"),
          Text("Revenue", style: TextStyle(color: Colors.grey)),
          SizedBox(height: 10),

          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              "198,000 บาท",
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.green[800],
              ),
            ),
          ),

          SizedBox(height: 10),
        ],
      ),
    );
  }

  /// 06 ต้นทุน
  Widget executiveSection06() {
    return executiveCard(
      "06 ต้นทุน",
      Icons.money_off,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("วัตถุดิบ (25%) – 49,500"),
          Text("ค่าเช่า – 40,000"),
          Text("ค่าแรง – 43,000"),
          Text("ค่าน้ำไฟ – 8,000"),
          Text("การตลาด – 7,000"),

          SizedBox(height: 10),

          Text(
            "รวม 147,500 บาท",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  /// 07 กำไรสุทธิ
  Widget executiveSection07() {
    return executiveCard(
      "07 กำไรสุทธิ",
      Icons.trending_up,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("รายรับ 198,000"),
          Text("ต้นทุน 147,500"),

          SizedBox(height: 20),

          Container(
            padding: EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Net Profit",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),

                SizedBox(height: 6),

                Text(
                  "50,500 บาท",
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[900],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 10),

          Text(
            "Net Profit Margin 25%",
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  /// 08 Business Model Canvas
  Widget executiveSection08() {
    return executiveCard(
      "08 Business Model",
      Icons.lightbulb,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Customer: พนักงานออฟฟิศย่านอโศก"),
          Text("Value: กาแฟมะพร้าวราคาประหยัด"),
          Text("Channel: หน้าร้าน (Walk-in)"),
          Text("Relationship: ระบบสมาชิกสะสมแต้ม"),
          Text("Revenue: ขายเครื่องดื่ม"),
          Text("Key Resource: ทำเล + บาริสต้า"),
          Text("Key Activity: ชงกาแฟและบริการ"),
          Text("Partner: ซัพพลายเออร์วัตถุดิบ"),
          Text("Cost: วัตถุดิบ / ค่าเช่า / ค่าแรง"),
        ],
      ),
    );
  }

  /// 09 ระบบสารสนเทศ
  Widget executiveSection09() {
    return executiveCard(
      "09ระบบสารสนเทศ",
      Icons.computer,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("POS System", style: TextStyle(fontWeight: FontWeight.bold)),
          Text("• บันทึกการขายแบบ Real-time"),
          Text("• รองรับ Cash / QR / Card"),

          SizedBox(height: 10),

          Text("CRM System", style: TextStyle(fontWeight: FontWeight.bold)),
          Text("• ระบบสมาชิก"),
          Text("• วิเคราะห์ลูกค้า"),

          SizedBox(height: 10),

          Text("Payroll System", style: TextStyle(fontWeight: FontWeight.bold)),
          Text("• คำนวณเงินเดือน"),
          Text("• OT / โบนัส"),
        ],
      ),
    );
  }

  void processQRPayment() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 340,
          padding: EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.qr_code_2, size: 60, color: brown),
              SizedBox(height: 15),
              Text(
                "Scan QR Code",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                "${total.toInt()} ฿",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 25),
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text("Processing payment..."),
            ],
          ),
        ),
      ),
    );

    await Future.delayed(Duration(seconds: 2));

    Navigator.pop(context); // ปิด QR dialog แค่ชั้นเดียว

    completeOrder("QR Code", total);
  }

  void processCardPayment() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 340,
          padding: EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.credit_card, size: 60, color: brown),
              SizedBox(height: 15),
              Text(
                "Insert / Tap Card",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                "${total.toInt()} ฿",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 25),
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text("Processing payment..."),
            ],
          ),
        ),
      ),
    );

    await Future.delayed(Duration(seconds: 2));

    Navigator.pop(context); // ปิด dialog เดียว

    completeOrder("Credit Card", total);
  }

  Widget dashboardCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),

          SizedBox(height: 10),

          Text(title, style: TextStyle(color: Colors.grey)),

          SizedBox(height: 6),

          Text(
            value,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPayroll() {
    if (!payrollUnlocked) {
      return Center(
        child: SizedBox(
          width: 400,
          child: premiumCard(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Payroll Access",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),
                SizedBox(height: 20),
                TextField(
                  controller: payrollPassCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Enter Password 1234",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (payrollPassCtrl.text == "1234") {
                        setState(() {
                          payrollUnlocked = true;
                        });
                      }
                    },
                    child: Text("Unlock"),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// ================= INPUT SIDE =================
        Expanded(
          flex: 4,
          child: premiumCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "ข้อมูลพนักงาน",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),

                SizedBox(height: 25),

                TextField(
                  controller: empNameCtrl,
                  decoration: InputDecoration(labelText: "ชื่อพนักงาน"),
                ),

                SizedBox(height: 15),

                DropdownButtonFormField<String>(
                  value: empPosition,
                  items: [
                    DropdownMenuItem(value: "Barista", child: Text("Barista")),
                    DropdownMenuItem(
                      value: "Order Staff",
                      child: Text("Order Staff"),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() {
                      empPosition = val!;
                    });
                  },
                  decoration: InputDecoration(labelText: "ตำแหน่ง"),
                ),

                SizedBox(height: 15),

                TextField(
                  controller: otHoursCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: "ชั่วโมง OT"),
                ),

                SizedBox(height: 15),

                TextField(
                  controller: bonusCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: "โบนัส"),
                ),

                SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: generatePayslip,
                    child: Text("คำนวณเงินเดือน"),
                  ),
                ),
              ],
            ),
          ),
        ),

        SizedBox(width: 40),

        /// ================= PAYSLIP SIDE =================
        Expanded(
          flex: 5,
          child: premiumCard(
            payslipGenerated
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// HEADER
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "สลิปเงินเดือน",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: brown,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                payrollUnlocked = false;
                                payslipGenerated = false;
                                payrollPassCtrl.clear();
                              });
                            },
                            icon: Icon(Icons.logout, color: Colors.red),
                            label: Text(
                              "Logout",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 25),

                      /// EMPLOYEE INFO
                      Container(
                        padding: EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Color(0xFFF7F3EC),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: brown,
                              child: Icon(Icons.person, color: Colors.white),
                            ),
                            SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  empNameCtrl.text,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  empPosition,
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 30),

                      /// SALARY BREAKDOWN
                      Text(
                        "รายละเอียดเงินเดือน",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 15),

                      summaryRow(
                        "เงินเดือน",
                        "${currencyFormat.format(gBaseSalary)} ฿",
                      ),

                      summaryRow(
                        "ค่าล่วงเวลา OT",
                        "${currencyFormat.format(gOtPay)} ฿",
                      ),

                      summaryRow("Bonus", "${currencyFormat.format(gBonus)} ฿"),

                      Divider(height: 30),

                      summaryRow(
                        "ายได้รวม",
                        "${currencyFormat.format(gTotalIncome)} ฿",
                      ),

                      summaryRow(
                        "ประกันสังคม 5%",
                        "-${currencyFormat.format(gSocialSecurity)} ฿",
                      ),

                      SizedBox(height: 25),

                      /// NET SALARY CARD
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: Column(
                          children: [
                            Text(
                              "เงินเดือนสุทธิ",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              "${currencyFormat.format(gNetSalary)} ฿",
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Center(
                    child: Text(
                      "No Payslip Generated",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  int redeemPoints = 0;
  double redeemDiscount = 0;
  // ================= PAYROLL VARIABLES =================

  TextEditingController empNameCtrl = TextEditingController();
  TextEditingController otHoursCtrl = TextEditingController();
  TextEditingController bonusCtrl = TextEditingController();

  String empPosition = "Barista";

  double get baseSalary {
    switch (empPosition) {
      case "Barista":
        return 15000;
      case "Order Staff":
        return 13000;
      default:
        return 0;
    }
  }

  double get otPay {
    double hours = double.tryParse(otHoursCtrl.text) ?? 0;
    double hourlyRate = (baseSalary / 30) / 8;
    return hourlyRate * 1.5 * hours;
  }

  double get bonusAmount => double.tryParse(bonusCtrl.text) ?? 0;

  double get totalIncome => baseSalary + otPay + bonusAmount;

  double get socialSecurity => totalIncome * 0.05;

  double get netSalary => totalIncome - socialSecurity;
  final NumberFormat currencyFormat = NumberFormat("#,##0");
  bool payslipGenerated = false;

  double gBaseSalary = 0;
  double gOtPay = 0;
  double gBonus = 0;
  double gTotalIncome = 0;
  double gSocialSecurity = 0;
  double gNetSalary = 0;
  void generatePayslip() {
    setState(() {
      gBaseSalary = baseSalary;
      gOtPay = otPay;
      gBonus = bonusAmount;
      gTotalIncome = totalIncome;
      gSocialSecurity = socialSecurity;
      gNetSalary = netSalary;

      payslipGenerated = true;
    });
  }

  Map<String, int> menuSales = {};
}
