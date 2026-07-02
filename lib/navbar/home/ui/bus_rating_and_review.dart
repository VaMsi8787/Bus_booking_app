import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_widgets.dart';

// ─── Cubit ───────────────────────────────────────────────────
class BusDetailCubit extends Cubit<BusDetailState> {
  BusDetailCubit() : super(BusDetailInitial());

  void loadDetails(Map<String, dynamic> bus) {
    emit(BusDetailLoading());
    Future.delayed(const Duration(milliseconds: 400), () {
      emit(BusDetailLoaded(busData: bus));
    });
  }
}

abstract class BusDetailState {}

class BusDetailInitial extends BusDetailState {}

class BusDetailLoading extends BusDetailState {}

class BusDetailLoaded extends BusDetailState {
  final Map<String, dynamic> busData;
  BusDetailLoaded({required this.busData});
}

// ─── UI ──────────────────────────────────────────────────────
class BusRatingAndReview extends StatelessWidget {
  final Map<String, dynamic> busData;
  final ScrollController? scrollController;

  const BusRatingAndReview({
    super.key,
    required this.busData,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BusDetailCubit()..loadDetails(busData),
      child: _BusRatingBody(scrollController: scrollController),
    );
  }
}

class _BusRatingBody extends StatefulWidget {
  final ScrollController? scrollController;

  const _BusRatingBody({this.scrollController});

  @override
  State<_BusRatingBody> createState() => _BusRatingBodyState();
}

class _BusRatingBodyState extends State<_BusRatingBody> {
  String? _openTextSection;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BusDetailCubit, BusDetailState>(
      builder: (context, state) {
        final bus = state is BusDetailLoaded
            ? state.busData
            : <String, dynamic>{};

        return Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: state is BusDetailLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Container(
                      width: 42,
                      height: 4,
                      margin: const EdgeInsets.only(top: 12, bottom: 12),
                      decoration: BoxDecoration(
                        color: AppColors.divider,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: widget.scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      bus['name'] ?? 'Shamoli Travels',
                                      style: AppTextStyles.heading3,
                                    ),
                                    Text(
                                      bus['type'] ??
                                          'Full AC Semi, Sleeper Travels',
                                      style: AppTextStyles.bodySmall,
                                    ),
                                    const SizedBox(height: 4),
                                    RatingBadge(
                                      rating: (bus['rating'] ?? 4.2).toDouble(),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            _ExpandableSection(
                              title: 'Bus Photos',
                              child: SizedBox(
                                height: 90,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: 3,
                                  itemBuilder: (_, i) => Container(
                                    width: 110,
                                    margin: const EdgeInsets.only(right: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.greyLight,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.directions_bus,
                                      color: AppColors.grey,
                                      size: 40,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            _ExpandableSection(
                              title: 'Bus Videos',
                              child: SizedBox(
                                height: 90,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: 3,
                                  itemBuilder: (_, i) => Container(
                                    width: 110,
                                    margin: const EdgeInsets.only(right: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.black26,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.play_circle,
                                      color: Colors.white70,
                                      size: 40,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            _PointsSection(
                              title: 'Boarding Points',
                              points: const [
                                {'name': 'Maddilapalem', 'time': '10:05 AM'},
                                {'name': 'Dwaraka Nagar', 'time': '10:15 AM'},
                              ],
                            ),

                            _PointsSection(
                              title: 'Departure Points',
                              points: const [
                                {'name': 'Mukteswaram', 'time': '04:05 AM'},
                                {'name': 'Red Bridge', 'time': '05:05 AM'},
                              ],
                            ),

                            _CollapseText(
                              title: 'Cancellation Policy',
                              isExpanded:
                                  _openTextSection == 'Cancellation Policy',
                              onTap: () => setState(
                                () => _openTextSection =
                                    _openTextSection == 'Cancellation Policy'
                                    ? null
                                    : 'Cancellation Policy',
                              ),
                              text:
                                  'Lorem ipsum dolor sit amet consectetur. Ac sit in mi interdum malesuada ante in scelerisque. Odio mauris amet in elit diam. Maecenas parttitor amet soctor. Justo quis est habitant amet nascetur gravida. Morbi velit feugiat velit fringilla sed',
                            ),

                            _CollapseText(
                              title: 'Terms and Conditions',
                              isExpanded:
                                  _openTextSection == 'Terms and Conditions',
                              onTap: () => setState(
                                () => _openTextSection =
                                    _openTextSection == 'Terms and Conditions'
                                    ? null
                                    : 'Terms and Conditions',
                              ),
                              text:
                                  'Lorem ipsum dolor sit amet consectetur. Ac sit in mi interdum malesuada ante in scelerisque. Odio mauris amet in elit diam. Maecenas parttitor amet soctor. Justo quis est habitant amet nascetur gravida. Morbi velit feugiat velit fringilla sed',
                            ),

                            const Text(
                              'Ratings & Reviews',
                              style: AppTextStyles.heading3,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Column(
                                  children: [
                                    const Text(
                                      '4.0',
                                      style: TextStyle(
                                        fontSize: 36,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const StarRatingRow(rating: 4),
                                    const SizedBox(height: 4),
                                    Text(
                                      '40 Ratings\n45 Reviews',
                                      style: AppTextStyles.bodySmall,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: Column(
                                    children: List.generate(5, (i) {
                                      final counts = [32, 24, 3, 2, 1];
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 2,
                                        ),
                                        child: Row(
                                          children: [
                                            Text(
                                              '${5 - i}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                              ),
                                            ),
                                            const Icon(
                                              Icons.star,
                                              color: AppColors.starYellow,
                                              size: 12,
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: LinearProgressIndicator(
                                                value: counts[i] / 40,
                                                backgroundColor:
                                                    AppColors.greyLight,
                                                valueColor:
                                                    const AlwaysStoppedAnimation(
                                                      AppColors.starYellow,
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              '${counts[i]}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ...List.generate(
                              3,
                              (i) => _ReviewItem(
                                name: ['Lokesh', 'Venkatesh', 'Raamu'][i],
                                date: '02 May 2023,11:30AM',
                                rating: 5,
                                review:
                                    'Popular belief. lorem ipsum is not simply random text. it has roots in a piece of classical Popular belief, lorem ipsum is not simply random text. it has roots',
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

          // Book Now → goes to SelectSeats
        );
      },
    );
  }
}

class _ExpandableSection extends StatefulWidget {
  final String title;
  final Widget child;
  const _ExpandableSection({required this.title, required this.child});

  @override
  State<_ExpandableSection> createState() => _ExpandableSectionState();
}

class _ExpandableSectionState extends State<_ExpandableSection> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.title, style: AppTextStyles.heading3),
              Icon(
                _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              ),
            ],
          ),
        ),
        if (_expanded) ...[const SizedBox(height: 8), widget.child],
        const SizedBox(height: 16),
      ],
    );
  }
}

class _CollapseText extends StatelessWidget {
  final String title;
  final String text;
  final bool isExpanded;
  final VoidCallback onTap;

  const _CollapseText({
    required this.title,
    required this.text,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTextStyles.heading3),
              Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
              ),
            ],
          ),
        ),
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 8),
            child: Text(text, style: AppTextStyles.bodySmall),
          ),
        const AppDivider(),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _PointsSection extends StatelessWidget {
  final String title;
  final List<Map<String, String>> points;
  const _PointsSection({required this.title, required this.points});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.heading3),
        const SizedBox(height: 8),
        ...points.map(
          (p) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                const Icon(
                  Icons.directions_bus_outlined,
                  size: 18,
                  color: AppColors.textGrey,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p['name']!,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Text(
                        'Lorem ipsum dolor sit amet consectetur',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(p['time']!, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ),
        TextButton(
          onPressed: () {},
          child: const Text(
            'Show More ↓',
            style: TextStyle(color: AppColors.textDark, fontSize: 13),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _ReviewItem extends StatelessWidget {
  final String name;
  final String date;
  final int rating;
  final String review;
  const _ReviewItem({
    required this.name,
    required this.date,
    required this.rating,
    required this.review,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.greyLight,
              child: Text(
                name[0],
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(date, style: AppTextStyles.bodySmall),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        StarRatingRow(rating: rating.toDouble(), size: 16),
        const SizedBox(height: 6),
        Text(review, style: AppTextStyles.bodySmall),
        const SizedBox(height: 8),
        SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            itemBuilder: (_, i) => Container(
              width: 80,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: AppColors.greyLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.photo, color: AppColors.grey),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
