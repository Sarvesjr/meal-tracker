import '../models/food_item.dart';

final List<FoodItem> defaultFoods = [
  // 🥦 Healthy foods
  FoodItem(id: 'h1', name: 'Apple', calories: 95),
  FoodItem(id: 'h2', name: 'Banana', calories: 105),
  FoodItem(id: 'h3', name: 'Oats', calories: 150),
  FoodItem(id: 'h4', name: 'Grilled Chicken', calories: 165),
  FoodItem(id: 'h5', name: 'Salad (mixed)', calories: 80),

  // 🍔 Junk foods
  FoodItem(id: 'j1', name: 'Burger', calories: 354),
  FoodItem(id: 'j2', name: 'French Fries', calories: 312),
  FoodItem(id: 'j3', name: 'Pizza Slice', calories: 285),
  FoodItem(id: 'j4', name: 'Ice Cream', calories: 207),
  FoodItem(id: 'j5', name: 'Soft Drink (can)', calories: 140),

  // 🍛 Indian meals
  FoodItem(id: 'i1', name: 'Masala Dosa', calories: 250),
  FoodItem(id: 'i2', name: 'Paneer Butter Masala', calories: 400),
  FoodItem(id: 'i3', name: 'Chapati (1 piece)', calories: 100),
  FoodItem(id: 'i4', name: 'Biryani', calories: 450),
  FoodItem(id: 'i5', name: 'Dal Tadka', calories: 180),
];
