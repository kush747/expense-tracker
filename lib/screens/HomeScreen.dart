import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/expense_model.dart';
import '../models/user_model.dart';
import 'add_expense_screen.dart';
import 'edit_expense_screen.dart';

class HomeScreen extends StatefulWidget {
  final UserModel user;

  const HomeScreen({required this.user, Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Box<ExpenseModel> expensesBox;
  late Box<double> totalMoneyBox;
  double totalMoney = 0.0;

  @override
  void initState() {
    super.initState();
    expensesBox = Hive.box<ExpenseModel>('expensesBox');
    totalMoneyBox = Hive.box<double>('totalMoneyBox');
    totalMoney = totalMoneyBox.get(widget.user.email, defaultValue: 5000.0)!;
  }

  double getTotalSpent() {
    final userExpenses = expensesBox.values
        .where((expense) => expense.userId == widget.user.email)
        .toList();
    double total = 0;
    for (var e in userExpenses) total += e.amount;
    return total;
  }

  void saveTotalMoney(double value) {
    totalMoney = value;
    totalMoneyBox.put(widget.user.email, value);
    setState(() {});
  }

  void remainMoney() {
    double remaining = totalMoney - getTotalSpent();

  }

  // Change the function to return the new value
  Future<void> editTotalMoneyDialog() async {  TextEditingController controller =
  TextEditingController(text: totalMoney.toStringAsFixed(2));

  // Capture the result from the dialog
  final newTotal = await showDialog<double?>( // Specify the return type
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Set Total Money"),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true, // Good for user experience
            decoration: const InputDecoration(
              hintText: 'Enter total money',
            ),
          ),
          actions: [
            TextButton(
                onPressed: () {
                  // Just pop, returns null
                  Navigator.pop(context);
                },
                child: const Text("Cancel")),
            ElevatedButton(
                onPressed: () {
                  // Pop WITH the new value
                  double value = double.tryParse(controller.text) ?? totalMoney;
                  Navigator.pop(context, value); // Return the parsed value
                },
                child: const Text("Save"))
          ],
        );
      });

  // Check if a value was returned (i.e., Save was pressed)
  if (newTotal != null) {
    // Now call saveTotalMoney to update the state and the database
    saveTotalMoney(newTotal);
  }
  }


  Color getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Colors.orange.shade300;
      case 'transport':
        return Colors.blue.shade300;
      case 'shopping':
        return Colors.pink.shade300;
      case 'bills':
        return Colors.green.shade300;
      default:
        return Colors.grey.shade300;
    }
  }

  IconData getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.fastfood;
      case 'transport':
        return Icons.directions_car;
      case 'shopping':
        return Icons.shopping_cart;
      case 'bills':
        return Icons.receipt_long;
      default:
        return Icons.attach_money;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userExpenses = expensesBox.values
        .where((expense) => expense.userId == widget.user.email)
        .toList();
    final totalSpent = getTotalSpent();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          // gradient: LinearGradient(
          //   colors: [
          //     Color(0xFFFFF8E1), // soft cream
          //     Color(0xFFFFF3E0), // lighter cream
          //     Color(0xFFFFFDF7), // almost white
          //   ],
          //   begin: Alignment.topLeft,
          //   end: Alignment.bottomRight,
          // ),
          gradient: LinearGradient(
            colors: [
              Colors.grey.shade900, // dark grey top
              Colors.grey.shade800, // medium grey middle
              Colors.grey.shade700, // lighter grey bottom
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),


        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  "Welcome, ${widget.user.username}",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        blurRadius: 5,
                        color: Colors.black38,
                        offset: Offset(2, 2),
                      )
                    ],
                  ),
                ),
              ),

              // Top Card: Total Spent & Total Money
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 6,
                  color: Colors.white,
                  child: InkWell(
                    onTap: editTotalMoneyDialog, // open dialog on tap
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 30, horizontal: 18),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Total Spent
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Total Spent',
                                  style: TextStyle(
                                      color: Colors.black87, fontSize: 16)),
                              SizedBox(height: 8),
                              Text('₹${totalSpent.toStringAsFixed(2)}',
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                          // Total Money
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Total Money',
                                  style: TextStyle(
                                      color: Colors.black87, fontSize: 16)),
                              SizedBox(height: 8),
                              Text('₹${totalMoney.toStringAsFixed(2)}',
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                'Remaining',
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                '₹${(totalMoney - totalSpent).toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: (totalMoney - totalSpent) < 0 ? Colors.red : Colors.green,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          )

                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Expenses list
              Expanded(
                child: userExpenses.isEmpty
                    ? Center(
                  child: Text(
                    "No expenses yet",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 20,
                    ),
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: userExpenses.length,
                  itemBuilder: (context, index) {
                    final expense = userExpenses[index];

                    return Dismissible(
                      key: Key(expense.key.toString()),
                      direction: DismissDirection.startToEnd,
                      background: Container(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 20),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (direction) {
                        expense.delete();
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Expense deleted')),
                        );
                      },
                      child: Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          leading: CircleAvatar(
                            backgroundColor: getCategoryColor(expense.category),
                            child: Icon(
                              getCategoryIcon(expense.category),
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            expense.title,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          subtitle: Text(
                            '${expense.category} • ${expense.date.toLocal().toString().split(' ')[0]}',
                            style: TextStyle(
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.bold),
                          ),
                          trailing: Text(
                            '₹${expense.amount.toStringAsFixed(2)}',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.grey.shade900),
                          ),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    EditExpenseScreen(expense: expense),
                              ),
                            );
                            setState(() {});
                          },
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddExpenseScreen(user: widget.user),
            ),
          );
          setState(() {});
        },
        label: const Text(
          "Add Expense",
          style: TextStyle(color: Colors.white),
        ),
        icon: const Icon(
          Icons.add,
          color: Colors.white,
        ),
        backgroundColor: Colors.grey.shade900,
      ),
    );
  }
}
