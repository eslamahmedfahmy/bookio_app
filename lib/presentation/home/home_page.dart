import 'dart:math';
import 'package:bookio_app/data/local_data.dart';
import 'package:bookio_app/presentation/bookDetails/details_page.dart';
import 'package:bookio_app/shared/functions.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final _controller = PageController();
  final _notifier = ValueNotifier(0.0);
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      _notifier.value = _controller.page!;
    });
    _initTransitionAnimation();
  }

  @override
  void dispose() {
    _notifier.dispose();
    _controller.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
            backgroundColor: Colors.white,
            titleSpacing: 15.0,
            elevation: 0.0,
            title: const Text('Bookio',
                style: TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold)),
            actions: [
              IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.cloud_download_outlined,
                      color: Colors.grey)),
              IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.book_outlined, color: Colors.grey))
            ]),
        body: Stack(children: [_backWidget(), _frontWidget()]));
  }

  //back Image Widget
  Widget _backWidget() {
    return Image(
        image: const AssetImage('assets/background.png'),
        fit: BoxFit.cover,
        width: MediaQuery.of(context).size.width);
  }

  //main Widget Build
  Widget _frontWidget() {
    return ValueListenableBuilder<double>(
        valueListenable: _notifier,
        builder: (context, value, child) {
          return PageView.builder(
              controller: _controller,
              itemCount: books.length,
              itemBuilder: (context, index) =>
                  _itemBuilder(context, index, value));
        });
  }

  Widget _itemBuilder(BuildContext context, int index, double value) {
    // Scrollable: the card, the details and the chips together are taller than a
    // phone screen, and the fixed Column with a Spacer overflowed by 28 pixels.
    return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 35.0, vertical: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _bookWidget(context, index, value),
          _bookDetailWidget(index),
          const SizedBox(height: 12),
          _bottomChipsWidget()
        ]));
  }

  Widget _bookWidget(BuildContext context, int index, double value) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    final offset = index - value;
    // Ease the rotation magnitude without raising a negative number to a
    // fractional power. Keep the sign so covers tilt in opposite directions.
    final rotation = 1.3 * offset.sign * pow(offset.abs(), 0.25);
    return Align(
        alignment: Alignment.center,
        child: InkWell(
            onTap: () => _openDetailsPage(index),
            child: AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return Transform.scale(
                      scale: _animation.value,
                      child: Transform(
                        key: ValueKey('cover-rotation-$index'),
                        alignment: Alignment.center,
                        transform: Matrix4.rotationY(rotation),
                        child: Card(
                          margin: const EdgeInsets.symmetric(vertical: 40.0),
                          elevation: 10.0,
                          child: Image(
                            image: AssetImage(books[index].image),
                            fit: BoxFit.fill,
                            height: h * 0.45,
                            width: w * 0.65,
                          ),
                        ),
                      ));
                })));
  }

  //title and author Widgets wrapped with Hero Widget for Transition Animation
  Widget _bookDetailWidget(int index) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          heroWidget(
              'tag',
              Text(books[index].name,
                  style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 28))),
          const SizedBox(height: 5.08),
          heroWidget(
            'tag2',
            Text('By ${books[index].author}',
                style: const TextStyle(color: Colors.grey, fontSize: 20)),
          )
        ]);
  }

  //Bottom Widgets
  Widget _bottomChipsWidget() {
    // Wrap, not Row: the two chips together are wider than the space this sits
    // in on a phone, and the Row overflowed by 230 pixels.
    return Wrap(spacing: 10, runSpacing: 8, children: [
      Container(
          padding: const EdgeInsets.all(10),
          margin: const EdgeInsets.only(bottom: 25),
          decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(25)),
          child: const Text('Children\'s Fiction',
              style: TextStyle(color: Colors.black))),
      Container(
          padding: const EdgeInsets.all(10),
          margin: const EdgeInsets.only(bottom: 25),
          decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(25)),
          child: const Text('General Fiction',
              style: TextStyle(color: Colors.black)))
    ]);
  }

  //functions
  void _initTransitionAnimation() {
    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _animation =
        Tween<double>(begin: 1.0, end: 1.7).animate(_animationController);
  }

  void _openDetailsPage(int index) {
    //start image scale animation
    _animationController.forward();

    //navigate to next page with fade animation
    Navigator.of(context)
        .push(PageRouteBuilder(
            transitionDuration: const Duration(seconds: 1),
            reverseTransitionDuration: const Duration(seconds: 1),
            pageBuilder: (context, animation, secondaryAnimation) {
              return FadeTransition(
                  opacity: animation,
                  child: DetailsScreen(
                    book: books[index],
                  ));
            }))
        .then((_) {
      if (mounted) _animationController.reset();
    });
  }
}
