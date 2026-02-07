// import 'package:flutter/material.dart';

// class TanluxCard extends StatefulWidget {
//   const TanluxCard({super.key});

//   @override
//   State<TanluxCard> createState() => _TanluxCardState();
// }
// class _TanluxCardState extends State<TanluxCard> {

  
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//     margin: const EdgeInsets.all(4),
//     decoration: BoxDecoration(
//       color: Colors.grey[100], // Grey/white background for whole card
//       borderRadius: BorderRadius.circular(16),
//       border: Border.all(
//         // color: _borderColor,
//         color: Colors.green,
//         width: 2,
//       ),
//       boxShadow: [
//         BoxShadow(
//           // color: _shadowColor.withOpacity(0.3),
//           // ignore: deprecated_member_use
//           color: Colors.green.withOpacity(0.3),
//           blurRadius: 8,
//           offset: const Offset(0, 2),
//         ),
//       ],
//     ),
//     child: Material(
//       color: Colors.transparent,
//       child: InkWell(
//         borderRadius: BorderRadius.circular(16),
//         onTap: () {
//           // Navigator.push(
//           //   context,
//           //   // MaterialPageRoute(
//           //   //   // builder: (_) => StoreRestartScreen(store: widget.store),
//           //   // ),
//           // );
//         },
//         child: LayoutBuilder(
//           builder: (context, constraints) {
//             final padding = constraints.maxWidth < 200 
//                 ? const EdgeInsets.all(8)
//                 : const EdgeInsets.all(12);
            
//             return Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Header with colored background
//                 Container(
//                   padding: padding,
//                   decoration: BoxDecoration(
//                     // color: _headerBackgroundColor,
//                     borderRadius: const BorderRadius.only(
//                       topLeft: Radius.circular(14),
//                       topRight: Radius.circular(14),
//                     ),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _buildResponsiveHeader(context, constraints.maxWidth),
                      
//                       if (constraints.maxWidth > 150)
//                         ...[
//                           const SizedBox(height: 6),
//                           _buildAddress(),
//                         ],
//                     ],
//                   ),
//                 ),
                
//                 // Device grid with grey/white background
//                 Padding(
//                   padding: padding,
//                   child: Column(
//                     children: [
//                       SizedBox(height: constraints.maxWidth < 200 ? 8 : 12),
//                       _buildResponsiveDeviceGrid(constraints.maxWidth),
//                     ],
//                   ),
//                 ),
//               ],
//             );
//           },
//         ),
//       ),
//     ),
//   );
// }

//  Widget _buildResponsiveHeader(BuildContext context, double maxWidth) {
//   // final apiService = ApiService();
//   // final notificationCount = apiService.getNotificationCountForStore(widget.store.id);
//    final notificationCount = 10;
//   return Row(
//     children: [
//       Expanded(
//         child: Text(
//           // widget.store.name,
//            'tanlux store',
//           style: TextStyle(
//             fontSize: maxWidth < 200 ? 13 : 15,
//             fontWeight: FontWeight.bold,
//             color: Colors.black,
//           ),
//           maxLines: maxWidth < 200 ? 1 : 2,
//           overflow: TextOverflow.ellipsis,
//         ),
//       ),
//       if (maxWidth > 150)
//         GestureDetector(
//           onTap: () {
//             // Navigator.push(
//             //   context,
//             //   MaterialPageRoute(
//             //     builder: (_) => StoreNotificationsScreen(store: widget.store),
//             //   ),
//             // );
//           },
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
//             decoration: BoxDecoration(
//               color:  Colors.orange,
//               borderRadius: BorderRadius.circular(10),
//               boxShadow:  [
//                 BoxShadow(
//                   color: Colors.orange.withOpacity(0.4),
//                   blurRadius: 3,
//                   offset: const Offset(0, 1),
//                 ),
//               ] ,
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(
//                   Icons.notifications,
//                   color: Colors.white,
//                   size: maxWidth < 200 ? 12 : 14,
//                 ),
//                 if (notificationCount > 0 && maxWidth > 180)
//                   ...[
//                     const SizedBox(width: 2),
//                     Text(
//                       notificationCount.toString(),
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: maxWidth < 200 ? 10 : 12,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//               ],
//             ),
//           ),
//         ),
//     ],
//   );
// }

  
//   _buildResponsiveDeviceGrid(double maxWidth) {}
  
//   _buildAddress() {}

// }
