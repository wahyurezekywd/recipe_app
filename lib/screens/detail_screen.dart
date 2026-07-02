import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:recipe_app/models/MealsResponse.dart';
import 'package:recipe_app/services/local_service.dart';
import 'package:recipe_app/services/remote_service.dart';

class DetailScreen extends StatefulWidget {

  final String id;
  final VoidCallback? reloadData;
  const DetailScreen({super.key, required this.id, this.reloadData});


  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {

  late Future<Meals?> detailMeal;
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    detailMeal = getDetailMeal();
  }

  Future<Meals?> getDetailMeal() async {
    isFavorite = await LocalService().isFavorite(widget.id);
    if (isFavorite){
      debugPrint("dari local");
      return await LocalService().getFavoriteMeal(widget.id);
    } else {
      debugPrint("dari API");
      return await RemoteService().fetchMealById(widget.id);
    }
  }


  @override
  Widget build(BuildContext context) {
    final statusBarHeight = MediaQuery.of(context).padding.top;
    return PopScope(
      onPopInvokedWithResult: ((didPop, result) {
        if (didPop) {
          if (widget.reloadData != null){
            widget.reloadData!();
          }
        }
      }),
      child: Scaffold(
        body: Center(
          child: FutureBuilder(
              future: detailMeal,
              builder: (context, snapshot){
                if (snapshot.connectionState == ConnectionState.waiting){
                  return CircularProgressIndicator();
                }
                else if (snapshot.hasError) {
                  return Text(snapshot.error.toString());
                }
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          InteractiveViewer(
                            panEnabled: false,
                            child: Center(
                              child: Hero(
                                tag: snapshot.data?.idMeal ?? "no id",
                                child: Material(
                                  child: CachedNetworkImage(
                                    imageUrl: snapshot.data?.strMealThumb ?? "",
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: statusBarHeight, left: 16),
                            child: CircleAvatar(
                              backgroundColor: Colors.white,
                              child: IconButton(
                                  onPressed: () async {
                                    Navigator.pop(context);
                                  },
                                  icon: Icon(Icons.arrow_back)
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: EdgeInsets.only(top: statusBarHeight, right: 16),
                              child: CircleAvatar(
                                backgroundColor: Colors.white,
                                child: IconButton(
                                    onPressed: () async {
                                      if(isFavorite){
                                        await LocalService().deleteMeal(widget.id);
                                      } else {
                                        await LocalService().insertMeal(snapshot.data!);
                                      }
                                      setState(() {
                                        isFavorite = !isFavorite;
                                      });
                                    },
                                    icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border)
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                      SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              snapshot.data?.strMeal ?? "",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text('Instruction'),
                            SizedBox(height: 6),
                            Text('${snapshot.data?.strInstructions}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }
          ),
        ),
      ),
    );
  }
}
