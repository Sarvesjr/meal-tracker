import 'package:flutter/material.dart';
import '../data/foods.dart';
import '../models/food_item.dart';
import '../utils/fifo_cache.dart';
import '../utils/lru_cache.dart';
import '../utils/optimal_cache.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
  final List<String> meals = ['Morning','Afternoon','Evening','Dinner'];

  // Multi-food selection per meal
  late Map<String, Map<String, List<FoodItem>>> selectedFoodsPerMeal;
  late Map<String, Map<String, Map<String,int>>> mealQuantities;
  late Map<String, Map<String,int>> dailyCalories;

  // Caches
  final FIFOCache fifo = FIFOCache(3);
  final LRUCache lru = LRUCache(3);
  final OptimalCache optimal = OptimalCache(3);
  final List<String> futureRefs = [];

  String selectedDay = 'Mon';

  double dailyAvg = 0.0;
  double weeklyAvg = 0.0;

  @override
  void initState() {
    super.initState();
    selectedFoodsPerMeal = {
      for(var day in days) day: {
        for(var meal in meals) meal: []
      }
    };
    mealQuantities = {
      for(var day in days) day: {
        for(var meal in meals) meal: {}
      }
    };
    dailyCalories = {
      for(var day in days) day: {
        for(var meal in meals) meal:0
      }
    };
  }

  // Add new food to meal
  void _addFoodToMeal(String meal, FoodItem food) {
    final foods = selectedFoodsPerMeal[selectedDay]![meal]!;
    if (!foods.contains(food)) {
      foods.add(food);
      mealQuantities[selectedDay]![meal]![food.name] = 0;
    }
    setState(() {});
  }

  // Increment quantity
  void _incrementQuantity(String meal, FoodItem food) {
    final qty = mealQuantities[selectedDay]![meal]![food.name] ?? 0;
    mealQuantities[selectedDay]![meal]![food.name] = qty + 1;
    dailyCalories[selectedDay]![meal] = (dailyCalories[selectedDay]![meal] ?? 0) + food.calories;

    // Update caches
    futureRefs.add(food.name);
    fifo.refer(food.name);
    lru.refer(food.name);
    optimal.refer(food.name, List.from(futureRefs));

    // Update averages
    dailyAvg = getAverageForDay(selectedDay);
    weeklyAvg = getWeeklyAverage();

    setState(() {});
  }

  // Decrement quantity
  void _decrementQuantity(String meal, FoodItem food) {
    final qty = mealQuantities[selectedDay]![meal]![food.name] ?? 0;
    if (qty > 0) {
      mealQuantities[selectedDay]![meal]![food.name] = qty - 1;
      dailyCalories[selectedDay]![meal] = (dailyCalories[selectedDay]![meal] ?? 0) - food.calories;

      // Update averages
      dailyAvg = getAverageForDay(selectedDay);
      weeklyAvg = getWeeklyAverage();

      setState(() {});
    }
  }

  double getAverageForDay(String day){
    int total = 0;
    int count = 0;
    for(var meal in meals){
      total += dailyCalories[day]![meal]!;
      count += selectedFoodsPerMeal[day]![meal]!.length;
    }
    return count==0 ? 0.0 : total/count;
  }

  bool allDaysFilled(){
    for(var day in days){
      for(var meal in meals){
        if(selectedFoodsPerMeal[day]![meal]!.isEmpty) return false;
      }
    }
    return true;
  }

  double getWeeklyAverage(){
    if(!allDaysFilled()) return -1; // indicate not ready
    int total=0;
    int count=0;
    for(var day in days){
      for(var meal in meals){
        total += dailyCalories[day]![meal]!;
        count += selectedFoodsPerMeal[day]![meal]!.length;
      }
    }
    return count==0 ? 0.0 : total/count;
  }

  Widget _mealCard(String meal){
    return Card(
      margin: const EdgeInsets.symmetric(vertical:6,horizontal:10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:[
            Text(meal, style: const TextStyle(fontSize:18,fontWeight: FontWeight.bold)),
            const SizedBox(height:6),
            Row(
              children:[
                Expanded(
                  child: DropdownButton<FoodItem>(
                    hint: const Text('Select food to add'),
                    isExpanded:true,
                    items: defaultFoods.map((f)=>DropdownMenuItem(
                      value:f,
                      child: Text('${f.name} (${f.calories} cal)'),
                    )).toList(),
                    onChanged:(f){
                      if(f!=null) _addFoodToMeal(meal, f);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height:6),
            ...selectedFoodsPerMeal[selectedDay]![meal]!.map((food)=>Row(
              children:[
                Expanded(flex:2,child: Text(food.name)),
                IconButton(icon: const Icon(Icons.remove_circle_outline,color: Colors.red), onPressed: ()=>_decrementQuantity(meal, food)),
                Text('${mealQuantities[selectedDay]![meal]![food.name] ??0}'),
                IconButton(icon: const Icon(Icons.add_circle_outline,color: Colors.green), onPressed: ()=>_incrementQuantity(meal, food)),
                const SizedBox(width:6),
                Text('Total: ${(mealQuantities[selectedDay]![meal]![food.name]! * food.calories)} cal')
              ],
            )),
            const SizedBox(height:6),
            Text('Meal Total Calories: ${dailyCalories[selectedDay]![meal]} cal', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _cacheDisplay(){
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:[
        const SizedBox(height:12),
        const Text('Cache States:', style: TextStyle(fontWeight: FontWeight.bold)),
        Text('FIFO: ${fifo.items.join(', ')}'),
        Text('Explanation: ${fifo.getExplanation()}'),
        const SizedBox(height:6),
        Text('LRU: ${lru.items.join(', ')}'),
        Text('Explanation: ${lru.getExplanation()}'),
        const SizedBox(height:6),
        Text('Optimal: ${optimal.items.join(', ')}'),
        Text('Explanation: ${optimal.getExplanation()}'),
      ],
    );
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(title: const Text('Meal Tracker'),centerTitle:true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:[
            const Text('Select Day:', style: TextStyle(fontSize:18,fontWeight: FontWeight.bold)),
            Wrap(
              spacing:8,
              children:days.map((d)=>ChoiceChip(
                label: Text(d),
                selected:selectedDay==d,
                onSelected:(_)=>setState(()=>selectedDay=d),
              )).toList(),
            ),
            const SizedBox(height:10),
            ...meals.map((m)=>_mealCard(m)).toList(),
            const Divider(thickness:1),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:[
                Text('Daily Average: ${dailyAvg.toStringAsFixed(2)} cal', style: const TextStyle(fontSize:16,fontWeight: FontWeight.bold)),
                const SizedBox(height:6),
                Text(
                  weeklyAvg < 0 ? 'Weekly Average: Please fill all days' : 'Weekly Average: ${weeklyAvg.toStringAsFixed(2)} cal',
                  style: const TextStyle(fontSize:16,fontWeight: FontWeight.bold),
                ),
              ],
            ),
            _cacheDisplay(),
          ],
        ),
      ),
    );
  }
}
