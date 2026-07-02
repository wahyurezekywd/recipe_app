import 'package:flutter/material.dart';
import 'package:recipe_app/components/item_meal_widget.dart';
import 'package:recipe_app/models/MealsResponse.dart';
import 'package:recipe_app/screens/detail_screen.dart';
import 'package:recipe_app/services/local_service.dart';
import 'package:recipe_app/services/remote_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late Future<List<Meals>?> favoriteListMeals;
  late Future<List<Meals>?> seafoodListMeals;

  @override
  void initState() {
    super.initState();
    favoriteListMeals = getFavoriteMeals();
    seafoodListMeals = getSeafoodMeals();
  }

  Future<List<Meals>?> getFavoriteMeals() async {
    return await LocalService().getListFavoriteMeal("Seafood");
  }

  Future<List<Meals>?> getSeafoodMeals() async {
    return await RemoteService().fetchMealByCategory("Seafood");
  }

  void reloadFavoriteData() {
    setState(() {
      favoriteListMeals = getFavoriteMeals();
    });
  }

  void reloadSeafoodData() {
    setState(() {
      seafoodListMeals = getSeafoodMeals();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Recipe App"),
          centerTitle: true,
          bottom: TabBar(
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: [
              Tab(text: "Seafood"),
              Tab(text: "Favorite"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            seaFoodView(seafoodListMeals, reloadSeafoodData),
            seaFoodView(favoriteListMeals, reloadFavoriteData),
          ],
        ),
      ),
    );
  }

  Widget seaFoodView(Future<List<Meals>?> fetchMealByCategory, VoidCallback onRefresh) {
    return Center(
      child: FutureBuilder(
        future: fetchMealByCategory,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return CircularProgressIndicator();
          } else if (snapshot.hasError) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(snapshot.error.toString()),
                FilledButton(onPressed: onRefresh, child: Text("Refresh"))
              ],
            );
          }
          final listMeal = snapshot.data ?? [];
          return listView(listMeal);
        },
      ),
    );
  }

  Widget favoriteView() {
    return Text("Favorite");
  }

  Widget listView(List<Meals> listMeals) {
    return ListView.builder(
      itemCount: listMeals.length,
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailScreen(
                  id: listMeals[index].idMeal ?? "",
                  reloadData: reloadFavoriteData,
                ),
              ),
            );
          },
          child: ItemMealWidgets(meal: listMeals[index]),
        );
      },
    );
  }
}
