// import 'package:flutter/material.dart';
//
// const adminBlue = Color(0xFF263D35);
// const adminNavy = Color(0xFF263D35);
// const adminGreen = Color(0xFF567A68);
// const adminGold = Color(0xFFB68A5A);
// const adminIvory = Color(0xFFF5F1E9);
// const adminStone = Color(0xFF51483F);
// const adminBg = Color(0xFFF5F1E9);
// const adminBorder = Color(0xFFE5DED2);
//
// String formatAdminMoney(int value) {
//   if (value >= 10000000) return '₹${(value / 10000000).toStringAsFixed(2)} Cr';
//   if (value >= 100000) return '₹${(value / 100000).toStringAsFixed(2)} L';
//   return '₹$value';
// }
//
// class AdminPageFrame extends StatelessWidget {
//   const AdminPageFrame({super.key, required this.children});
//
//   final List<Widget> children;
//
//   @override
//   Widget build(BuildContext context) =>
//       ListView(padding: const EdgeInsets.all(24), children: children);
// }
//
// class AdminPageHeading extends StatelessWidget {
//   const AdminPageHeading(
//       {super.key, required this.title, required this.subtitle, this.action});
//
//   final String title, subtitle;
//   final Widget? action;
//
//   @override
//   Widget build(BuildContext context) => Padding(
//     padding: const EdgeInsets.only(bottom: 22),
//     child: LayoutBuilder(builder: (context, c) {
//       final titleBlock =
//       Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//         Text(title,
//             style: const TextStyle(
//                 fontSize: 24,
//                 fontWeight: FontWeight.w900,
//                 color: Color(0xFF1D302B))),
//         const SizedBox(height: 5),
//         Text(subtitle,
//             style: const TextStyle(fontSize: 12, color: Color(0xFF74817A))),
//       ]);
//       if (action == null) return titleBlock;
//       if (c.maxWidth < 620) {
//         return Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [titleBlock, const SizedBox(height: 12), action!]);
//       }
//       return Row(children: [Expanded(child: titleBlock), action!]);
//     }),
//   );
// }
//
// class AdminPanel extends StatelessWidget {
//   const AdminPanel(
//       {super.key,
//         required this.title,
//         required this.child,
//         this.subtitle,
//         this.trailing,
//         this.onTap});
//
//   final String title;
//   final String? subtitle;
//   final Widget child;
//   final Widget? trailing;
//   final VoidCallback? onTap;
//
//   @override
//   Widget build(BuildContext context) => Material(
//     color: Colors.white,
//     shape: RoundedRectangleBorder(
//       side: const BorderSide(color: adminBorder),
//       borderRadius: BorderRadius.circular(17),
//     ),
//     clipBehavior: Clip.antiAlias,
//     child: InkWell(
//       onTap: onTap,
//       child: Padding(
//         padding: const EdgeInsets.all(18),
//         child:
//         Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//           Row(children: [
//             Expanded(
//                 child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(title,
//                           style: const TextStyle(
//                               fontSize: 14,
//                               fontWeight: FontWeight.w900,
//                               color: Color(0xFF263B34))),
//                       if (subtitle != null) ...[
//                         const SizedBox(height: 4),
//                         Text(subtitle!,
//                             style: const TextStyle(
//                                 fontSize: 10, color: Color(0xFF87928A)))
//                       ]
//                     ])),
//             if (trailing != null) trailing!
//           ]),
//           const SizedBox(height: 16),
//           child,
//         ]),
//       ),
//     ),
//   );
// }
//
// class AdminMetricCard extends StatelessWidget {
//   const AdminMetricCard(
//       {super.key,
//         required this.title,
//         required this.value,
//         required this.icon,
//         this.color = adminBlue,
//         this.note,
//         this.onTap});
//
//   final String title, value;
//   final IconData icon;
//   final Color color;
//   final String? note;
//   final VoidCallback? onTap;
//
//   @override
//   Widget build(BuildContext context) => Material(
//     color: Colors.transparent,
//     child: InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(16),
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: adminBorder)),
//         child: Row(children: [
//           Container(
//               width: 43,
//               height: 43,
//               decoration: BoxDecoration(
//                   color: color.withValues(alpha: .10),
//                   borderRadius: BorderRadius.circular(13)),
//               child: Icon(icon, color: color)),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               mainAxisAlignment: MainAxisAlignment.center,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   value,
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                     fontSize: 19,
//                     height: 1.0,
//                     fontWeight: FontWeight.w900,
//                     color: Color(0xFF263B34),
//                   ),
//                 ),
//                 const SizedBox(height: 3),
//                 Text(
//                   title,
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                     fontSize: 10,
//                     height: 1.0,
//                     color: Color(0xFF74817A),
//                   ),
//                 ),
//                 if (note != null) ...[
//                   const SizedBox(height: 3),
//                   Text(
//                     note!,
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: const TextStyle(
//                       fontSize: 8,
//                       height: 1.0,
//                       color: Color(0xFF9AA4B5),
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ]),
//       ),
//     ),
//   );
// }
//
// class AdminStatus extends StatelessWidget {
//   const AdminStatus(this.label, {super.key});
//
//   final String label;
//
//   @override
//   Widget build(BuildContext context) {
//     final good = [
//       'Verified',
//       'Active',
//       'Contacted',
//       'Completed',
//       'Approved',
//       'Converted'
//     ].contains(label);
//     final bad = ['Rejected', 'Inactive', 'Closed'].contains(label);
//     final bg = good
//         ? const Color(0xFFE8F7EF)
//         : bad
//         ? const Color(0xFFFFEEEE)
//         : const Color(0xFFFFF3E3);
//     final fg = good
//         ? const Color(0xFF188454)
//         : bad
//         ? const Color(0xFFC43E49)
//         : const Color(0xFFB8791A);
//     return Container(
//         padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
//         decoration:
//         BoxDecoration(color: bg, borderRadius: BorderRadius.circular(30)),
//         child: Text(label,
//             style: TextStyle(
//                 fontSize: 9, fontWeight: FontWeight.w800, color: fg)));
//   }
// }
//
// class AdminPropertyImage extends StatelessWidget {
//   const AdminPropertyImage(this.url,
//       {super.key, this.width = 64, this.height = 54});
//
//   final String url;
//   final double width, height;
//
//   @override
//   Widget build(BuildContext context) => ClipRRect(
//       borderRadius: BorderRadius.circular(10),
//       child: Image.network(url,
//           webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
//           width: width,
//           height: height,
//           fit: BoxFit.cover,
//           errorBuilder: (_, __, ___) => Container(
//               width: width,
//               height: height,
//               color: const Color(0xFFEAF0FF),
//               child: const Icon(Icons.home_work_rounded, color: adminBlue))));
// }
//
// class AdminEmptyState extends StatelessWidget {
//   const AdminEmptyState(
//       {super.key, required this.title, required this.message});
//
//   final String title, message;
//
//   @override
//   Widget build(BuildContext context) => Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(28),
//       decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: adminBorder)),
//       child: Column(children: [
//         const Icon(Icons.inbox_rounded, color: Color(0xFF8A9AB8), size: 34),
//         const SizedBox(height: 10),
//         Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
//         const SizedBox(height: 5),
//         Text(message,
//             textAlign: TextAlign.center,
//             style: const TextStyle(fontSize: 11, color: Color(0xFF7B879A)))
//       ]));
// }
//
// class AdminResponsiveGrid extends StatelessWidget {
//   const AdminResponsiveGrid(
//       {super.key, required this.children, this.maxColumns = 4});
//
//   final List<Widget> children;
//   final int maxColumns;
//
//   @override
//   Widget build(BuildContext context) => LayoutBuilder(
//     builder: (context, c) {
//       final cols = c.maxWidth > 1050
//           ? maxColumns
//           : c.maxWidth > 650
//           ? 2
//           : 1;
//       return GridView.count(
//           crossAxisCount: cols,
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           crossAxisSpacing: 12,
//           mainAxisSpacing: 12,
//           childAspectRatio: cols == 1 ? 3.5 : 1.8,
//           children: children);
//     },
//   );
// }

import 'package:flutter/material.dart';
   
const adminBlue = Color(0xFF263D35);
const adminNavy = Color(0xFF263D35);
const adminGreen = Color(0xFF567A68);
const adminGold = Color(0xFFB68A5A);
const adminIvory = Color(0xFFF5F1E9);
const adminStone = Color(0xFF51483F);
const adminBg = Color(0xFFF5F1E9);
const adminBorder = Color(0xFFE5DED2);

String formatAdminMoney(int value) {
  if (value >= 10000000) return '₹${(value / 10000000).toStringAsFixed(2)} Cr';
  if (value >= 100000) return '₹${(value / 100000).toStringAsFixed(2)} L';
  return '₹$value';
}

class AdminPageFrame extends StatelessWidget {
  const AdminPageFrame({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.all(24), children: children);
}

class AdminPageHeading extends StatelessWidget {
  const AdminPageHeading(
      {super.key, required this.title, required this.subtitle, this.action});

  final String title, subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: LayoutBuilder(builder: (context, c) {
          final titleBlock =
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1D302B))),
            const SizedBox(height: 5),
            Text(subtitle,
                style: const TextStyle(fontSize: 12, color: Color(0xFF74817A))),
          ]);
          if (action == null) return titleBlock;
          if (c.maxWidth < 620) {
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [titleBlock, const SizedBox(height: 12), action!]);
          }
          return Row(children: [Expanded(child: titleBlock), action!]);
        }),
      );
}

class AdminPanel extends StatelessWidget {
  const AdminPanel(
      {super.key,
      required this.title,
      required this.child,
      this.subtitle,
      this.trailing,
      this.onTap});

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: adminBorder),
          borderRadius: BorderRadius.circular(17),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF263B34))),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(subtitle!,
                            style: const TextStyle(
                                fontSize: 10, color: Color(0xFF87928A)))
                      ]
                    ])),
                if (trailing != null) trailing!
              ]),
              const SizedBox(height: 16),
              child,
            ]),
          ),
        ),
      );
}

class AdminMetricCard extends StatelessWidget {
  const AdminMetricCard(
      {super.key,
      required this.title,
      required this.value,
      required this.icon,
      this.color = adminBlue,
      this.note,
      this.onTap});

  final String title, value;
  final IconData icon;
  final Color color;
  final String? note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: adminBorder)),
            child: Row(children: [
              Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                      color: color.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(13)),
                  child: Icon(icon, color: color)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 19,
                        height: 1.0,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF263B34),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        height: 1.0,
                        color: Color(0xFF74817A),
                      ),
                    ),
                    if (note != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        note!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 8,
                          height: 1.0,
                          color: Color(0xFF9AA4B5),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ]),
          ),
        ),
      );
}

class AdminStatus extends StatelessWidget {
  const AdminStatus(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final good = [
      'Verified',
      'Published',
      'Active',
      'Contacted',
      'Completed',
      'Approved',
      'Converted'
    ].contains(label);
    final bad = ['Rejected', 'Inactive', 'Closed'].contains(label);
    final bg = good
        ? const Color(0xFFE8F7EF)
        : bad
            ? const Color(0xFFFFEEEE)
            : const Color(0xFFFFF3E3);
    final fg = good
        ? const Color(0xFF188454)
        : bad
            ? const Color(0xFFC43E49)
            : const Color(0xFFB8791A);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(30)),
      child: Text(
        label,
        style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: fg),
      ),
    );
  }
}

class AdminPropertyImage extends StatelessWidget {
  const AdminPropertyImage(this.url,
      {super.key, this.width = 64, this.height = 54});

  final String url;
  final double width, height;

  @override
  Widget build(BuildContext context) => ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(url,
          webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
              width: width,
              height: height,
              color: const Color(0xFFEAF0FF),
              child: const Icon(Icons.home_work_rounded, color: adminBlue))));
}

class AdminEmptyState extends StatelessWidget {
  const AdminEmptyState(
      {super.key, required this.title, required this.message});

  final String title, message;

  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: adminBorder)),
      child: Column(children: [
        const Icon(Icons.inbox_rounded, color: Color(0xFF8A9AB8), size: 34),
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        Text(message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Color(0xFF7B879A)))
      ]));
}

class AdminResponsiveGrid extends StatelessWidget {
  const AdminResponsiveGrid(
      {super.key, required this.children, this.maxColumns = 4});

  final List<Widget> children;
  final int maxColumns;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) {
          final cols = c.maxWidth > 1050
              ? maxColumns
              : c.maxWidth > 650
                  ? 2
                  : 1;
          return GridView.count(
              crossAxisCount: cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: cols == 1 ? 3.5 : 1.8,
              children: children);
        },
      );
}
