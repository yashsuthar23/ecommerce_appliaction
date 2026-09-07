import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:url_launcher/url_launcher.dart';
import '../Controller/cart_controller.dart';
import '../Model/cart_model.dart' as cart;
import '../Model/order_model.dart';
import 'cart_screen.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
import '../Controller/gst_controller.dart';
import '../Controller/local_order_wallet_store.dart';

class OrderDetailScreen extends StatelessWidget {
  final Datum order;
  final int displayOrderNumber;

  OrderDetailScreen({
    super.key,
    required this.order,
    required this.displayOrderNumber,
  });

  // ================= COLORS — match existing app theme =================
  static Color get primaryCyan => ThemeController.to.accentColor.value;
  static const Color darkBgTop = Color(0xff071B34);
  static const Color darkBgMid = Color(0xff0B4F4A);
  static const Color darkBgBottom = Color(0xff169B8F);

  // 🆕 Wallet accent — distinct from primaryCyan so wallet-specific rows
  // read as a separate category from the app's regular teal accents.
  static const Color walletAccent = Colors.tealAccent;

  // Theme-aware colors, recomputed at the top of build().
  bool _isDark = true;
  Color _onBg = Colors.white;
  Color _onBgMuted = Colors.white70;
  Color _onBgFaint = Colors.white60;
  Color _onBgFainter = Colors.white38;
  Color _cardBg = Colors.white.withOpacity(.12);
  Color _cardBorder = Colors.white.withOpacity(.08);
  List<Color> _bgGradient = const [darkBgTop, darkBgMid, darkBgBottom];

  void _refreshTheme(BuildContext context) {
    _isDark = Theme.of(context).brightness == Brightness.dark;
    if (_isDark) {
      _onBg = Colors.white;
      _onBgMuted = Colors.white70;
      _onBgFaint = Colors.white60;
      _onBgFainter = Colors.white38;
      _cardBg = Colors.white.withOpacity(.12);
      _cardBorder = Colors.white.withOpacity(.08);
      _bgGradient = const [darkBgTop, darkBgMid, darkBgBottom];
    } else {
      _onBg = const Color(0xFF16343A);
      _onBgMuted = const Color(0xFF527176);
      _onBgFaint = const Color(0xFF6E898D);
      _onBgFainter = const Color(0xFF9AB0B3);

      _cardBg = const Color(0xFFF8FCFB);
      _cardBorder = const Color(0xFFC8DFDC);

      _bgGradient = const [
        Color(0xFFF0FAF8),
        Color(0xFFE7F6F3),
        Color(0xFFDDF1EE),
      ];
    }
  }

  /// ================= IMAGE URL =================
  String imageUrl(String? path) {
    if (path == null || path.isEmpty) return "";
    return path.replaceAll("/storage/images/products/", "/storage/images/");
  }

  /// ================= API BASED BILL CALCULATION =================
  double getSubtotal() {
    double total = 0;
    order.cart?.items.forEach((key, item) {
      total += (item.price ?? 0) * (item.qty ?? 1);
    });
    return total;
  }

  double getShippingFee() => (order.shipping?.price ?? 0).toDouble();

  // Recomputes the "qty >= 3 → 8% off" bulk discount straight from this
  // order's line items — the same rule CartController.bulkDiscount and the
  // Cart screen use. Needed because the backend doesn't always persist/
  // return the bulk discount that was applied at checkout (order.discount
  // can come back null/0 even when the order clearly qualified), which
  // made this screen silently drop it from Bill Details.
  double getBulkDiscount() {
    double total = 0;
    order.cart?.items.forEach((key, item) {
      final qty = item.qty ?? 1;
      if (qty >= 3) {
        total += (item.price ?? 0) * qty * 0.08;
      }
    });
    return total;
  }

  double getDiscount() {
    final serverDiscount = (order.discount == null || order.discount!.isEmpty)
        ? 0.0
        : (double.tryParse(order.discount!) ?? 0.0);
    final bulk = getBulkDiscount();
    // Use whichever is larger: normally the server's stored discount already
    // includes the bulk portion (plus any coupon), but when it comes back
    // short (or missing) we fall back to the recomputed bulk discount so it
    // still shows up correctly here.
    return serverDiscount > bulk ? serverDiscount : bulk;
  }

  double _orderLineTaxableAmount(double lineAmount) {
    final subtotal = getSubtotal();
    if (subtotal <= 0) return lineAmount;
    final discountShare = getDiscount() * (lineAmount / subtotal);
    return (lineAmount - discountShare).clamp(0.0, double.infinity);
  }

  double getCgst() {
    double total = 0;
    order.cart?.items.forEach((key, item) {
      final lineAmount = (item.price ?? 0) * (item.qty ?? 1);
      total += GstCalculator.cgst(
        amount: _orderLineTaxableAmount(lineAmount),
        gstRate: item.gstRate,
      );
    });
    return total;
  }

  double getSgst() {
    double total = 0;
    order.cart?.items.forEach((key, item) {
      final lineAmount = (item.price ?? 0) * (item.qty ?? 1);
      total += GstCalculator.sgst(
        amount: _orderLineTaxableAmount(lineAmount),
        gstRate: item.gstRate,
      );
    });
    return total;
  }

  /// GST is calculated on top of the product selling price, so it is shown
  /// as a breakdown AND added into Grand Total.

  /// Grand Total = Subtotal + Shipping - Discount + GST,
  /// matching PaymentScreen's `total` and OrderScreen's `getOrderGrandTotal()`.
  /// This stays the "value of the order" figure everywhere — wallet usage
  /// never changes what Grand Total means, only what's shown alongside it.
  double getGrandTotal(
    double subtotal,
    double shipping,
    double discount, [
    double gst = 0,
  ]) {
    return (subtotal + shipping + gst) - discount;
  }

  // 🆕 How much of this order's Grand Total was covered by wallet balance.
  //
  // The backend has no wallet concept, so `order.walletAmount` (parsed
  // from a `wallet_amount` JSON field the API never actually sends) is
  // always null — the real figure, when wallet-at-checkout was used, is
  // recorded locally at order-placement time instead (see
  // local_order_wallet_store.dart / payment_screen.dart).
  double getWalletUsed() {
    final local = LocalOrderWalletStore.walletUsedFor(order.id?.toString());
    if (local > 0) return local;
    return order.walletAmount ?? 0;
  }

  // 🆕 What was actually paid via gateway/cash after wallet is subtracted —
  // this is what "Amount Paid" shows once wallet has been applied.
  double getAmountPaid(double grandTotal, double walletUsed) {
    final paid = grandTotal - walletUsed;
    return paid < 0 ? 0 : paid;
  }

  /// ================= NUMBER TO WORDS (Amount in Words) =================
  String _numberToWords(int number) {
    if (number == 0) return "Zero";
    const ones = [
      "",
      "One",
      "Two",
      "Three",
      "Four",
      "Five",
      "Six",
      "Seven",
      "Eight",
      "Nine",
      "Ten",
      "Eleven",
      "Twelve",
      "Thirteen",
      "Fourteen",
      "Fifteen",
      "Sixteen",
      "Seventeen",
      "Eighteen",
      "Nineteen",
    ];
    const tens = [
      "",
      "",
      "Twenty",
      "Thirty",
      "Forty",
      "Fifty",
      "Sixty",
      "Seventy",
      "Eighty",
      "Ninety",
    ];

    String helper(int n) {
      if (n == 0) return "";
      if (n < 20) return "${ones[n]} ";
      if (n < 100) return "${tens[n ~/ 10]} ${helper(n % 10)}";
      if (n < 1000) return "${ones[n ~/ 100]} Hundred ${helper(n % 100)}";
      if (n < 100000) return "${helper(n ~/ 1000)}Thousand ${helper(n % 1000)}";
      if (n < 10000000)
        return "${helper(n ~/ 100000)}Lakh ${helper(n % 100000)}";
      return "${helper(n ~/ 10000000)}Crore ${helper(n % 10000000)}";
    }

    return helper(number).trim();
  }

  /// ================= ORDER STATUS TIMELINE HELPERS =================

  /// 0 = Ordered, 1 = Confirmed, 2 = Shipped, 3 = Out for Delivery, 4 = Delivered
  /// -1 = Cancelled (special-cased in UI)
  /// NOTE: adjust these string keys to match your backend's actual
  /// order.orderStatus values if they differ.
  int _statusStepIndex() {
    switch (order.orderStatus?.toLowerCase()) {
      case "pending":
        return 0;
      case "confirmed":
      case "processing":
        return 1;
      case "shipped":
        return 2;
      case "out_for_delivery":
      case "out for delivery":
        return 3;
      case "delivered":
      case "completed":
        return 4;
      case "cancelled":
        return -1;
      default:
        return 0;
    }
  }

  String getEstimatedDelivery() {
    if (order.createdAt == null) return "N/A";
    final estDate = order.createdAt!.add(const Duration(days: 5));
    return "${_weekday(estDate)}, ${estDate.day} ${_month(estDate)}";
  }

  String _month(DateTime d) => const [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
  ][d.month - 1];

  String _weekday(DateTime d) =>
      const ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"][d.weekday - 1];

  /// ================= DOWNLOAD/PRINT PDF LOGIC =================

  Future<void> _downloadOrderPDF(BuildContext context) async {
    try {
      // ============================================================
      // 1. LOAD PDF FONTS
      // ============================================================
      final regularData = await rootBundle.load(
        "assets/fonts/Roboto-Regular.ttf",
      );

      final boldData = await rootBundle.load("assets/fonts/Roboto-Bold.ttf");

      final regular = pw.Font.ttf(regularData);
      final bold = pw.Font.ttf(boldData);

      final pdf = pw.Document(
        theme: pw.ThemeData.withFont(
          base: regular,
          bold: bold,
          italic: regular,
          boldItalic: bold,
          fontFallback: [regular],
        ),
      );

      // ============================================================
      // 2. ORDER DATA
      // ============================================================
      final productEntries = order.cart?.items.entries.toList() ?? [];
      final products = productEntries.map((e) => e.value).toList();

      final cSign = order.currencySign ?? "\$";

      final subtotal = getSubtotal();
      final shippingFee = getShippingFee();
      final discount = getDiscount();
      final grandTotal = getGrandTotal(subtotal, shippingFee, discount, getCgst() + getSgst());

      final walletUsed = getWalletUsed();
      final amountPaid = getAmountPaid(grandTotal, walletUsed);

      final invoiceDate = order.createdAt ?? DateTime.now();

      // ============================================================
      // 3. QR DATA
      // ============================================================
      final itemsSummary = productEntries
          .map(
            (e) =>
                "Item ID: ${e.key} | "
                "${e.value.name ?? 'Item'} "
                "x${e.value.qty ?? 1}",
          )
          .join("\n");

      final shipName =
          "${order.shippingInfo?.shipFirstName ?? ""} "
                  "${order.shippingInfo?.shipLastName ?? ""}"
              .trim();

      final shipAddress = [
        order.shippingInfo?.shipAddress1,
        order.shippingInfo?.shipCity,
        order.shippingInfo?.shipCountry,
      ].where((e) => (e ?? "").trim().isNotEmpty).join(", ");

      final qrData =
          """
Order ID: ${order.id}
$itemsSummary
Name: ${shipName.isEmpty ? "N/A" : shipName}
Phone: ${order.shippingInfo?.shipPhone ?? "N/A"}
Address: ${shipAddress.isEmpty ? "N/A" : shipAddress}
Grand Total: $cSign${grandTotal.toStringAsFixed(2)}
"""
              .trim();

      // ============================================================
      // 4. COLORS
      // ============================================================
      const navy = PdfColor.fromInt(0xFF12213C);
      const orange = PdfColor.fromInt(0xFFFF8C00);
      const grey700 = PdfColor.fromInt(0xFF555555);
      const grey500 = PdfColor.fromInt(0xFF8A8A8A);
      const lightBg = PdfColor.fromInt(0xFFF7F6F3);

      final borderColor = PdfColors.grey300;
      final headerBg = PdfColors.grey100;

      // ============================================================
      // 5. PRODUCT IMAGES
      // ============================================================
      final Map<String, pw.MemoryImage> productImages = {};

      for (final item in products) {
        final url = imageUrl(item.photo);

        if (url.isEmpty || productImages.containsKey(url)) {
          continue;
        }

        try {
          final response = await http
              .get(Uri.parse(url))
              .timeout(const Duration(seconds: 5));

          if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
            productImages[url] = pw.MemoryImage(response.bodyBytes);
          }
        } catch (_) {
          // Image failure should not stop PDF generation.
        }
      }

      // ============================================================
      // 6. HELPER FUNCTIONS
      // ============================================================
      String fmtDate(DateTime d) {
        return "${d.day.toString().padLeft(2, '0')}-"
            "${d.month.toString().padLeft(2, '0')}-"
            "${d.year}";
      }

      pw.Widget kv(String label, String value, {PdfColor? valueColor}) {
        return pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 2),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(label, style: pw.TextStyle(fontSize: 9, color: grey700)),
              pw.SizedBox(width: 10),
              pw.Text(
                value,
                style: pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                  color: valueColor ?? PdfColors.black,
                ),
              ),
            ],
          ),
        );
      }

      pw.Widget cell(
        String text, {
        bool bold = false,
        pw.TextAlign align = pw.TextAlign.left,
        double size = 9,
      }) {
        return pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: pw.Text(
            text,
            textAlign: align,
            style: pw.TextStyle(
              fontSize: size,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        );
      }

      pw.Widget serviceItem(String title, String subtitle) {
        return pw.Expanded(
          child: pw.Column(
            children: [
              pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 8,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                subtitle,
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(fontSize: 6.5, color: PdfColors.grey600),
              ),
            ],
          ),
        );
      }

      final invoiceNumber = "EMN/INV/${invoiceDate.year}/${order.id}";

      // ============================================================
      // 7. CREATE PDF
      // ============================================================
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          build: (pw.Context context) {
            return [
              // ======================================================
              // HEADER
              // ======================================================
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    "eMartnew",
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        "Tax Invoice / Bill of Supply",
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 14,
                          color: navy,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        "(Original for Recipient)",
                        style: pw.TextStyle(fontSize: 9, color: grey500),
                      ),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 6),

              pw.Divider(thickness: 1.2, color: navy),

              pw.SizedBox(height: 12),

              // ======================================================
              // SOLD BY / INVOICE META / QR
              // ======================================================
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    flex: 4,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "Sold By :",
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          "eMartnew Pvt Ltd",
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          "Ahmedabad, Gujarat, India - 380001",
                          style: pw.TextStyle(fontSize: 9),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          "GSTIN: 24ABCDE1234F1Z5",
                          style: pw.TextStyle(fontSize: 9),
                        ),
                        pw.Text(
                          "PAN: ABCDE1234F",
                          style: pw.TextStyle(fontSize: 9),
                        ),
                        pw.Text(
                          "CIN: U72900GJ2020PTC123456",
                          style: pw.TextStyle(fontSize: 9),
                        ),
                        pw.Text(
                          "Email: support@emartnew.com",
                          style: pw.TextStyle(fontSize: 9),
                        ),
                        pw.Text(
                          "Customer Care: +91 95108 90837",
                          style: pw.TextStyle(fontSize: 9),
                        ),
                      ],
                    ),
                  ),

                  pw.SizedBox(width: 12),

                  pw.Expanded(
                    flex: 4,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        kv("Invoice Number", invoiceNumber),
                        kv("Order Number", "${order.id}"),
                        kv("Invoice Date", fmtDate(invoiceDate)),
                        kv("Order Date", fmtDate(invoiceDate)),
                        kv(
                          "Payment Method",
                          (order.paymentMethod ?? "N/A").toUpperCase(),
                        ),
                        kv(
                          "Payment Status",
                          order.paymentStatus ?? "Pending",
                          valueColor:
                              order.paymentStatus?.toLowerCase() == "paid"
                              ? PdfColors.green700
                              : PdfColors.orange700,
                        ),
                      ],
                    ),
                  ),

                  pw.SizedBox(width: 12),

                  pw.Column(
                    children: [
                      pw.Container(
                        padding: const pw.EdgeInsets.all(6),
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(color: borderColor),
                        ),
                        child: pw.BarcodeWidget(
                          barcode: pw.Barcode.qrCode(),
                          data: qrData,
                          width: 60,
                          height: 60,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        "Scan for Support",
                        style: pw.TextStyle(fontSize: 7),
                      ),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 14),

              // ======================================================
              // BILLING / SHIPPING
              // ======================================================
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(14),
                decoration: pw.BoxDecoration(
                  color: lightBg,
                  border: pw.Border.all(color: borderColor),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            "Billing Address",
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 10,
                              color: orange,
                            ),
                          ),
                          pw.SizedBox(height: 6),
                          pw.Text(shipName, style: pw.TextStyle(fontSize: 9)),
                          pw.Text(
                            order.shippingInfo?.shipAddress1 ?? "",
                            style: pw.TextStyle(fontSize: 9),
                          ),
                          pw.Text(
                            "${order.shippingInfo?.shipCity ?? ""}, "
                            "${order.shippingInfo?.shipCountry ?? ""}",
                            style: pw.TextStyle(fontSize: 9),
                          ),
                          if (order.shippingInfo?.shipPhone != null)
                            pw.Text(
                              "Phone: "
                              "${order.shippingInfo!.shipPhone!}",
                              style: pw.TextStyle(fontSize: 9),
                            ),
                        ],
                      ),
                    ),

                    pw.SizedBox(width: 20),

                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            "Shipping Address",
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 10,
                              color: orange,
                            ),
                          ),
                          pw.SizedBox(height: 6),
                          pw.Text(shipName, style: pw.TextStyle(fontSize: 9)),
                          pw.Text(
                            order.shippingInfo?.shipAddress1 ?? "",
                            style: pw.TextStyle(fontSize: 9),
                          ),
                          pw.Text(
                            "${order.shippingInfo?.shipCity ?? ""}, "
                            "${order.shippingInfo?.shipCountry ?? ""}",
                            style: pw.TextStyle(fontSize: 9),
                          ),
                          if (order.shippingInfo?.shipPhone != null)
                            pw.Text(
                              "Phone: "
                              "${order.shippingInfo!.shipPhone!}",
                              style: pw.TextStyle(fontSize: 9),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 14),

              // ======================================================
              // ITEMS TABLE
              // ======================================================
              pw.Table(
                border: pw.TableBorder.all(color: borderColor, width: 0.7),
                columnWidths: {
                  0: const pw.FlexColumnWidth(0.5),
                  1: const pw.FlexColumnWidth(4.2),
                  2: const pw.FlexColumnWidth(1.1),
                  3: const pw.FlexColumnWidth(0.7),
                  4: const pw.FlexColumnWidth(1.3),
                },
                children: [
                  pw.TableRow(
                    decoration: pw.BoxDecoration(color: headerBg),
                    children: [
                      cell("Sl.No", bold: true),
                      cell("Item Description", bold: true),
                      cell(
                        "Unit Price\n($cSign)",
                        bold: true,
                        align: pw.TextAlign.right,
                      ),
                      cell("Qty", bold: true, align: pw.TextAlign.center),
                      cell(
                        "Total Amount\n($cSign)",
                        bold: true,
                        align: pw.TextAlign.right,
                      ),
                    ],
                  ),

                  ...products.asMap().entries.map((entry) {
                    final i = entry.key + 1;
                    final item = entry.value;

                    final lineTotal = (item.price ?? 0) * (item.qty ?? 1);

                    final imageKey = imageUrl(item.photo);

                    final img = productImages[imageKey];

                    return pw.TableRow(
                      children: [
                        cell("$i"),

                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Container(
                                width: 34,
                                height: 34,
                                decoration: pw.BoxDecoration(
                                  border: pw.Border.all(color: borderColor),
                                  borderRadius: pw.BorderRadius.circular(4),
                                ),
                                child: img != null
                                    ? pw.ClipRRect(
                                        horizontalRadius: 4,
                                        verticalRadius: 4,
                                        child: pw.Image(
                                          img,
                                          fit: pw.BoxFit.cover,
                                        ),
                                      )
                                    : pw.Center(
                                        child: pw.Text(
                                          "N/A",
                                          style: pw.TextStyle(fontSize: 6),
                                        ),
                                      ),
                              ),

                              pw.SizedBox(width: 6),

                              pw.Expanded(
                                child: pw.Text(
                                  item.name ?? "Item",
                                  style: pw.TextStyle(fontSize: 9),
                                ),
                              ),
                            ],
                          ),
                        ),

                        cell(
                          (item.price ?? 0).toStringAsFixed(2),
                          align: pw.TextAlign.right,
                        ),

                        cell("${item.qty ?? 1}", align: pw.TextAlign.center),

                        cell(
                          lineTotal.toStringAsFixed(2),
                          align: pw.TextAlign.right,
                        ),
                      ],
                    );
                  }),
                ],
              ),

              pw.SizedBox(height: 14),

              // ======================================================
              // TOTALS
              // ======================================================
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    flex: 6,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "Amount in Words:",
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 9,
                            color: orange,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          "${_numberToWords((walletUsed > 0 ? amountPaid : grandTotal).round())} Only",
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),

                  pw.SizedBox(width: 16),

                  pw.Expanded(
                    flex: 5,
                    child: pw.Container(
                      padding: const pw.EdgeInsets.all(12),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: borderColor),
                        borderRadius: pw.BorderRadius.circular(6),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                        children: [
                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text(
                                "Subtotal",
                                style: pw.TextStyle(fontSize: 9),
                              ),
                              pw.Text(
                                "$cSign"
                                "${subtotal.toStringAsFixed(2)}",
                                style: pw.TextStyle(fontSize: 9),
                              ),
                            ],
                          ),

                          pw.SizedBox(height: 4),

                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text(
                                "Discount",
                                style: pw.TextStyle(fontSize: 9),
                              ),
                              pw.Text(
                                discount > 0
                                    ? "-$cSign"
                                          "${discount.toStringAsFixed(2)}"
                                    : "$cSign"
                                          "${discount.toStringAsFixed(2)}",
                                style: pw.TextStyle(fontSize: 9),
                              ),
                            ],
                          ),

                          pw.SizedBox(height: 4),

                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text(
                                "Shipping Charges",
                                style: pw.TextStyle(fontSize: 9),
                              ),
                              pw.Text(
                                shippingFee == 0
                                    ? "FREE"
                                    : "$cSign"
                                          "${shippingFee.toStringAsFixed(2)}",
                                style: pw.TextStyle(fontSize: 9),
                              ),
                            ],
                          ),

                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text(
                                "CGST",
                                style: pw.TextStyle(fontSize: 9),
                              ),
                              pw.Text(
                                "$cSign${getCgst().toStringAsFixed(2)}",
                                style: pw.TextStyle(fontSize: 9),
                              ),
                            ],
                          ),
                          pw.SizedBox(height: 4),
                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text(
                                "SGST",
                                style: pw.TextStyle(fontSize: 9),
                              ),
                              pw.Text(
                                "$cSign${getSgst().toStringAsFixed(2)}",
                                style: pw.TextStyle(fontSize: 9),
                              ),
                            ],
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text(
                            "GST is added to the subtotal",
                            style: pw.TextStyle(
                              fontSize: 7,
                              color: PdfColors.grey600,
                            ),
                          ),

                          if (walletUsed > 0) ...[
                            pw.SizedBox(height: 4),

                            pw.Row(
                              mainAxisAlignment:
                                  pw.MainAxisAlignment.spaceBetween,
                              children: [
                                pw.Text(
                                  "Wallet Used",
                                  style: pw.TextStyle(fontSize: 9),
                                ),
                                pw.Text(
                                  "-$cSign"
                                  "${walletUsed.toStringAsFixed(2)}",
                                  style: pw.TextStyle(
                                    fontSize: 9,
                                    color: PdfColors.teal700,
                                  ),
                                ),
                              ],
                            ),
                          ],

                          pw.SizedBox(height: 8),

                          pw.Divider(color: borderColor),

                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text(
                                walletUsed > 0 ? "AMOUNT PAID" : "GRAND TOTAL",
                                style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              pw.Text(
                                "$cSign"
                                "${(walletUsed > 0 ? amountPaid : grandTotal).toStringAsFixed(2)}",
                                style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 15,
                                  color: orange,
                                ),
                              ),
                            ],
                          ),

                          if (discount > 0) ...[
                            pw.SizedBox(height: 10),

                            pw.Container(
                              padding: const pw.EdgeInsets.symmetric(
                                vertical: 6,
                                horizontal: 8,
                              ),
                              decoration: pw.BoxDecoration(
                                color: lightBg,
                                borderRadius: pw.BorderRadius.circular(20),
                              ),
                              child: pw.Row(
                                mainAxisAlignment: pw.MainAxisAlignment.center,
                                children: [
                                  pw.Text(
                                    "You Saved  ",
                                    style: pw.TextStyle(fontSize: 8),
                                  ),
                                  pw.Text(
                                    "$cSign"
                                    "${discount.toStringAsFixed(2)}",
                                    style: pw.TextStyle(
                                      fontSize: 8,
                                      fontWeight: pw.FontWeight.bold,
                                      color: PdfColors.green700,
                                    ),
                                  ),
                                  pw.Text(
                                    "  on this order",
                                    style: pw.TextStyle(fontSize: 8),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 18),

              // ======================================================
              // SERVICE STRIP
              // ======================================================
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 8,
                ),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: borderColor),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    serviceItem(
                      "Secure Packaging",
                      "Your order is packed securely",
                    ),
                    serviceItem(
                      "Easy Returns",
                      "10 days return policy on most items",
                    ),
                    serviceItem(
                      "On-Time Delivery",
                      "Tracking ID shared via SMS/Email",
                    ),
                    serviceItem(
                      "Need Help?",
                      "support@emartnew.com\n"
                          "+91 95108 90837",
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 16),

              // ======================================================
              // TERMS / THANKS / SIGNATURE
              // ======================================================
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    flex: 4,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "Terms & Conditions:",
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 8,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          "• This is a computer generated invoice "
                          "and does not require a signature.",
                          style: pw.TextStyle(fontSize: 7),
                        ),
                        pw.Text(
                          "• Goods once sold will not be taken "
                          "back except in case of manufacturing defect.",
                          style: pw.TextStyle(fontSize: 7),
                        ),
                        pw.Text(
                          "• All disputes are subject to "
                          "Ahmedabad jurisdiction only.",
                          style: pw.TextStyle(fontSize: 7),
                        ),
                      ],
                    ),
                  ),

                  pw.Expanded(
                    flex: 3,
                    child: pw.Column(
                      children: [
                        pw.Text(
                          "Thanks for shopping with eMartnew!",
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 8,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          "* * * * *",
                          style: pw.TextStyle(fontSize: 12, color: orange),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          "We hope to see you again soon.",
                          style: pw.TextStyle(fontSize: 7),
                        ),
                      ],
                    ),
                  ),

                  pw.Expanded(
                    flex: 3,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          "For eMartnew Pvt Ltd",
                          style: pw.TextStyle(fontSize: 8),
                        ),
                        pw.SizedBox(height: 18),
                        pw.Text(
                          "Authorized Signatory",
                          style: pw.TextStyle(fontSize: 8, color: grey500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 14),

              // ======================================================
              // FOOTER
              // ======================================================
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 12,
                ),
                color: navy,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      "www.emartnew.com",
                      style: pw.TextStyle(fontSize: 8, color: PdfColors.white),
                    ),
                    pw.Text(
                      "support@emartnew.com",
                      style: pw.TextStyle(fontSize: 8, color: PdfColors.white),
                    ),
                    pw.Text(
                      "+91 95108 90837",
                      style: pw.TextStyle(fontSize: 8, color: PdfColors.white),
                    ),
                  ],
                ),
              ),
            ];
          },
        ),
      );

      // ============================================================
      // 8. SAVE PDF — app-private sandbox, always writable, no
      //    storage permission needed on any Android/iOS version.
      // ============================================================
      final pdfBytes = await pdf.save();
      final fileName = "Invoice_${order.id}.pdf";

      final saveDirectory = await getApplicationDocumentsDirectory();
      final file = File("${saveDirectory.path}/$fileName");
      await file.writeAsBytes(pdfBytes, flush: true);

      // 🆕 verify the file actually wrote completely before trying to
      // share it — a size mismatch means a truncated/corrupt PDF, which
      // is exactly what makes some share targets silently drop the
      // attachment and fall back to text-only.
      final savedSize = await file.length();
      debugPrint("====================================");
      debugPrint("PDF SAVED (app sandbox)");
      debugPrint("PATH: ${file.path}");
      debugPrint("PDF BYTES GENERATED: ${pdfBytes.length}");
      debugPrint("PDF FILE SIZE ON DISK: $savedSize");
      debugPrint("====================================");

      if (savedSize == 0 || savedSize != pdfBytes.length) {
        throw Exception("PDF file did not save correctly (size mismatch).");
      }

      if (!context.mounted) return;

      // ============================================================
      // 9. OPEN THE PDF DIRECTLY — no share sheet involved.
      // ============================================================
      // Skipping Share.shareXFiles entirely: the Android system sharesheet
      // has a known bug generating file preview thumbnails ("couldn't show
      // you all the ways you could share") that share_plus can't work
      // around. Opening the PDF with the device's own PDF viewer is more
      // reliable — the user can save/share/print from there if they want.
      final openResult = await OpenFilex.open(file.path);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      if (openResult.type == ResultType.done) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.green.shade600,
            duration: const Duration(seconds: 3),
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 24,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    "Invoice ready",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        // No PDF viewer app installed on the device, or it couldn't open.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.orange.shade700,
            duration: const Duration(seconds: 4),
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            content: Text(
              "Invoice saved at ${file.path}. Install a PDF viewer to open it.",
              style: const TextStyle(color: Colors.white),
            ),
          ),
        );
      }
      // if dismissed (user backed out of the share sheet), stay silent —
      // don't claim success for something that didn't happen.
    } catch (e, stackTrace) {
      debugPrint("PDF DOWNLOAD ERROR: $e");

      debugPrint(stackTrace.toString());

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('pdf_error'.trParams({'error': '$e'})),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  /// ================= Chat FUNCTION =================

  /// WhatsApp
  Future<void> _openWhatsApp(BuildContext context) async {
    final String phoneNumber = "918980888243";
    final String message = "Hi, I need help with my order ${order.id}";
    final Uri whatsappUrl = Uri.parse(
      "https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}",
    );

    try {
      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('whatsapp_not_installed'.tr)));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('could_not_open_whatsapp'.trParams({'error': '$e'})),
          ),
        );
      }
    }
  }

  /// call
  Future<void> _makePhoneCall(BuildContext context) async {
    final Uri launchUri = Uri(scheme: 'tel', path: '+918980888243');
    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('unable_to_make_calls'.tr)));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('could_not_start_call'.trParams({'error': '$e'})),
          ),
        );
      }
    }
  }

  /// ================= SHARE ORDER FUNCTION =================
  void _shareOrderDetails() {
    try {
      final products = order.cart?.items.values.toList() ?? [];
      final cSign = order.currencySign ?? "\$";
      final totalQty = products.fold(0, (sum, item) => sum + (item.qty ?? 1));

      final subtotal = getSubtotal();
      final shippingFee = getShippingFee();
      final discount = getDiscount();
      final grandTotal = getGrandTotal(subtotal, shippingFee, discount, getCgst() + getSgst());
      final walletUsed = getWalletUsed(); // 🆕
      final amountPaid = getAmountPaid(grandTotal, walletUsed); // 🆕

      String itemsText = products
          .map(
            (item) =>
                "• ${item.name} (x${item.qty ?? 1}) - $cSign${((item.price ?? 0) * (item.qty ?? 1)).toStringAsFixed(2)}",
          )
          .join("\n");

      final String shareText =
          """
📦 *Order Summary*
---------------------------
🆔 *Order ID:* ${order.id}
 *Status:* ${order.orderStatus?.toUpperCase() ?? "PENDING"}

🛍️ *Items Ordered ($totalQty items):*
$itemsText

💵 *Bill Breakdown:*
- Subtotal: $cSign${subtotal.toStringAsFixed(2)}
- Delivery: ${shippingFee == 0 ? "FREE" : "$cSign${shippingFee.toStringAsFixed(2)}"}
${discount > 0 ? "• Discount: -$cSign${discount.toStringAsFixed(2)}\n" : ""}${walletUsed > 0 ? "• Wallet Used: -$cSign${walletUsed.toStringAsFixed(2)}\n" : ""}
---------------------------
💰 *${walletUsed > 0 ? "Amount Paid" : "Grand Total"}:* *$cSign${(walletUsed > 0 ? amountPaid : grandTotal).toStringAsFixed(2)}*

📍 *Shipping Address:*
${order.shippingInfo?.shipFirstName ?? ""} ${order.shippingInfo?.shipLastName ?? ""}
${order.shippingInfo?.shipAddress1 ?? ""}, ${order.shippingInfo?.shipCity ?? ""}

Thank you for shopping with us! 🎉
""";

      Share.share(shareText, subject: 'Order ${order.id} Details');
    } catch (e) {
      debugPrint("Error sharing order: $e");
    }
  }

  Color statusColor() {
    switch (order.orderStatus?.toLowerCase()) {
      case "completed":
      case "delivered":
        return Colors.greenAccent;
      case "processing":
      case "confirmed":
        return Colors.blueAccent;
      case "shipped":
      case "out_for_delivery":
        return Colors.purpleAccent;
      case "cancelled":
        return Colors.redAccent;
      default:
        return Colors.orangeAccent;
    }
  }

  /// ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    _refreshTheme(context);

    // Keep the map entries (not just .values) so each product card can
    // carry its map key through to "Buy it again" — order_model.CartItem
    // has no id/itemId field of its own; the product's item id is only
    // available as the key of order.cart.items.
    final productEntries = order.cart?.items.entries.toList() ?? [];
    final cSign = order.currencySign ?? "\$";
    final subtotal = getSubtotal();
    final shippingFee = getShippingFee();
    final discount = getDiscount();
    final grandTotal = getGrandTotal(subtotal, shippingFee, discount, getCgst() + getSgst());
    final walletUsed = getWalletUsed(); // 🆕
    final amountPaid = getAmountPaid(grandTotal, walletUsed); // 🆕
    final isCancelled = order.orderStatus?.toLowerCase() == "cancelled";
    final isDelivered =
        order.orderStatus?.toLowerCase() == "delivered" ||
        order.orderStatus?.toLowerCase() == "completed";

    // PopScope: whatever SnackBar is currently showing (e.g. from "Buy it
    // again") is bound to the app-level ScaffoldMessenger, not to this
    // screen — so without this it keeps floating on top of whatever screen
    // you land on after going back.
    //
    // canPop is false on purpose: we remove the snackbar FIRST, then pop
    // manually. With canPop:true the pop happens before the callback runs,
    // so by the time we call ScaffoldMessenger.of(context) the route (and
    // this context) is already gone — which is why that approach silently
    // did nothing. Doing it in this order guarantees the snackbar is gone
    // before the screen change is even requested.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        ScaffoldMessenger.of(context).removeCurrentSnackBar();
        Navigator.of(context).pop(result);
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: _onBg),
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              onPressed: () {
                ScaffoldMessenger.of(context).removeCurrentSnackBar();
                Navigator.of(context).pop();
              },
            ),
          ),
          title: Text(
            "Order details",

            style: TextStyle(color: _onBg, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.share_outlined, color: _onBg),
              onPressed: _shareOrderDetails,
            ),
          ],
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _bgGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ================= STATUS BANNER (fade + scale) =================
                  _statusBanner(isCancelled, isDelivered),

                  // ================= DELIVERY TRACKER (progress + pulse) =================
                  if (!isCancelled) _deliveryTracker(),

                  /// ================= PRODUCTS (fade + slide up, staggered) =================
                  ...productEntries.asMap().entries.map(
                    (e) => _FadeSlideUp(
                      index: e.key,
                      child: _productCard(
                        context,
                        e.value.key,
                        e.value.value,
                        cSign,
                      ),
                    ),
                  ),

                  /// ================= SHIPPING ADDRESS =================
                  _sectionCard(
                    icon: Icons.location_on_outlined,
                    title: 'shipping_address'.tr,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${order.shippingInfo?.shipFirstName ?? ""} ${order.shippingInfo?.shipLastName ?? ""}"
                              .trim(),
                          style: TextStyle(
                            color: _onBg,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        if (order.shippingInfo?.shipAddress1 != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            order.shippingInfo!.shipAddress1!,
                            style: TextStyle(color: _onBgMuted),
                          ),
                        ],
                        if (order.shippingInfo?.shipCity != null)
                          Text(
                            "${order.shippingInfo!.shipCity!}, ${order.shippingInfo?.shipCountry ?? ""}",
                            style: TextStyle(color: _onBgMuted),
                          ),
                        if (order.shippingInfo?.shipPhone != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            "Phone: ${order.shippingInfo!.shipPhone!}",
                            style: TextStyle(color: _onBgFaint, fontSize: 13),
                          ),
                        ],
                      ],
                    ),
                  ),

                  /// ================= BILL DETAILS =================
                  _sectionCard(
                    icon: Icons.receipt_long_outlined,
                    title: 'bill_details'.tr,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Payment Method",
                              style: TextStyle(color: _onBgMuted),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _cardBorder,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: primaryCyan.withOpacity(0.4),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    order.paymentMethod?.toLowerCase() == "card"
                                        ? Icons.credit_card_rounded
                                        : order.paymentMethod?.toLowerCase() ==
                                              "upi"
                                        ? Icons.qr_code_2_rounded
                                        : Icons.account_balance_wallet_rounded,
                                    color: primaryCyan,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    (order.paymentMethod ?? "N/A")
                                        .toUpperCase(),
                                    style: TextStyle(
                                      color: _onBg,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        // 🆕 Small wallet-used indicator right under the
                        // Payment Method row, visible without scrolling to
                        // the totals block below.
                        if (walletUsed > 0) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.account_balance_wallet_rounded,
                                color: walletAccent,
                                size: 15,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "$cSign${walletUsed.toStringAsFixed(2)} paid via Wallet",
                                style: TextStyle(
                                  color: walletAccent,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 8),
                        _summaryRow(
                          "Payment Status",
                          order.paymentStatus ?? "Pending",
                          valueColor:
                              order.paymentStatus?.toLowerCase() == "paid"
                              ? Colors.greenAccent
                              : Colors.orangeAccent,
                        ),
                        Divider(color: _onBgFainter, height: 24),
                        _summaryRow(
                          "Subtotal",
                          "$cSign${subtotal.toStringAsFixed(0)}",
                        ),
                        const SizedBox(height: 8),
                        _summaryRow(
                          "Delivery Charges",
                          shippingFee == 0
                              ? "FREE"
                              : "$cSign${shippingFee.toStringAsFixed(0)}",
                          valueColor: shippingFee == 0
                              ? Colors.greenAccent
                              : null,
                        ),
                        if (discount > 0) ...[
                          const SizedBox(height: 8),
                          _summaryRow(
                            "Discount",
                            "-$cSign${discount.toStringAsFixed(0)}",
                            valueColor: Colors.greenAccent,
                          ),
                        ],
                        const SizedBox(height: 8),
                        _summaryRow(
                          "CGST",
                          "$cSign${getCgst().toStringAsFixed(2)}",
                        ),
                        const SizedBox(height: 8),
                        _summaryRow(
                          "SGST",
                          "$cSign${getSgst().toStringAsFixed(2)}",
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "GST is added to the subtotal",
                          style: TextStyle(color: _onBgFaint, fontSize: 11),
                        ),
                        // 🆕 Wallet Used row — only shown for orders that
                        // actually redeemed wallet balance.
                        if (walletUsed > 0) ...[
                          const SizedBox(height: 8),
                          _summaryRow(
                            "Wallet Used",
                            "-$cSign${walletUsed.toStringAsFixed(0)}",
                            valueColor: walletAccent,
                          ),
                        ],
                        Divider(color: _onBgFainter, height: 24),
                        _summaryRow(
                          // 🆕 Label + value swap to "Amount Paid" once
                          // wallet has covered part of the order; otherwise
                          // unchanged ("Grand Total").
                          walletUsed > 0 ? "Amount Paid" : "Grand Total",
                          "$cSign${(walletUsed > 0 ? amountPaid : grandTotal).toStringAsFixed(0)}",
                          bold: true,
                          valueColor: primaryCyan,
                        ),
                      ],
                    ),
                  ),

                  /// ================= DOWNLOAD RECEIPT & SUPPORT =================
                  _sectionCard(
                    icon: null,
                    title: null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Rotating icon + "Generating..." label while the PDF
                        // builds, then "✓ Invoice Ready" briefly on success.
                        _DownloadInvoiceButton(onDownload: _downloadOrderPDF),
                        const SizedBox(height: 20),
                        Divider(color: _onBgFainter, height: 1),
                        const SizedBox(height: 16),
                        Text(
                          "Need Help with this order?",
                          style: TextStyle(
                            color: _onBg,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "If you have any issues regarding delivery or products, reach out to us.",
                          style: TextStyle(color: _onBgFaint, fontSize: 12),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: _onBgFainter),
                                  foregroundColor: _onBg,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.call,
                                  size: 18,
                                  color: Colors.blueAccent,
                                ),
                                label: const Text(
                                  "Call Us",
                                  style: TextStyle(fontSize: 14),
                                ),
                                onPressed: () => _makePhoneCall(context),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: _onBgFainter),
                                  foregroundColor: _onBg,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.chat_bubble_outline,
                                  size: 18,
                                  color: Colors.greenAccent,
                                ),
                                label: const Text(
                                  "WhatsApp",
                                  style: TextStyle(fontSize: 14),
                                ),
                                onPressed: () => _openWhatsApp(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Ordered Date
                  if (order.createdAt != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      "Ordered On: ${order.createdAt!.day.toString().padLeft(2, '0')}-${order.createdAt!.month.toString().padLeft(2, '0')}-${order.createdAt!.year}",
                      style: TextStyle(color: _onBgFainter, fontSize: 13),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= STATUS BANNER (fade + scale entrance, pulsing icon) =================
  Widget _statusBanner(bool isCancelled, bool isDelivered) {
    final label = isCancelled
        ? "Order Cancelled"
        : isDelivered
        ? "Delivered"
        : "Arriving ${getEstimatedDelivery()}";
    final color = isCancelled ? Colors.redAccent : statusColor();

    return _FadeScaleIn(
      child: glassCard(
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PulseIcon(
                  child: Icon(
                    isCancelled
                        ? Icons.cancel_outlined
                        : isDelivered
                        ? Icons.check_circle
                        : Icons.local_shipping_outlined,
                    color: color,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          color: color,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================= DELIVERY TRACKER (sequential progress fill + pulse) =================
  Widget _deliveryTracker() {
    final steps = ["Ordered", "Shipped", "Out for Delivery", "Delivered"];

    final raw = _statusStepIndex();

    // Confirmed/Processing = Ordered step
    final activeIndex = raw <= 1 ? 0 : raw - 1;

    return glassCard(
      child: _StepProgressTracker(steps: steps, activeIndex: activeIndex),
    );
  }

  // ================= PRODUCT CARD (one per item, Amazon-style) =================
  // `itemIdKey` is the map key from order.cart.items (e.g. "419") — this is
  // the ONLY place the product's item id is available, since
  // order_model.CartItem itself has no id/itemId field.
  Widget _productCard(
    BuildContext context,
    String itemIdKey,
    dynamic item,
    String cSign,
  ) {
    final image = imageUrl(item.photo);
    return glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: networkImage(image, height: 75, width: 75),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name ?? "Product",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _onBg,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Qty: ${item.qty ?? 1}",
                      style: TextStyle(color: _onBgMuted, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "$cSign${item.price ?? 0}",
                      style: TextStyle(
                        color: primaryCyan,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _BuyItAgainButton(
                  onBuyAgain: () => _buyItAgain(context, itemIdKey, item),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _GetHelpButton(
                  onGetHelp: () => _showGetHelpSheet(context, item),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= BUY IT AGAIN =================
  /// Re-adds this order item to the cart using the same CartController /
  /// CartItem model as ProductDetailsScreen._addToCart().
  ///
  /// `itemIdKey` is the map key from order.cart.items (e.g. "419"). It's
  /// used instead of `item.id` / `item.itemId` because order_model.CartItem
  /// has neither field — the product's item id only exists as the map key.
  ///
  /// NOTE on the SnackBar duration: when the device's Accessibility
  /// service is on (Android Settings → Accessibility → "Time to take
  /// action" / TalkBack), Flutter's SnackBar ignores the `duration`
  /// parameter entirely for any SnackBar that has an action button — it
  /// will NOT auto-dismiss on its own, and just sits there until the user
  /// taps the action or it's dismissed some other way. That's intentional
  /// accessibility behavior on Flutter's side (screen-reader users need
  /// more time), but it means we can't rely on `duration` to close it.
  ///
  /// The fix is to not rely on the built-in timer at all: schedule our
  /// own `Future.delayed` and force-hide the SnackBar from code once it
  /// fires, regardless of what the accessibility override is doing.
  void _buyItAgain(BuildContext context, String itemIdKey, dynamic item) {
    final cartController = Get.isRegistered<CartController>()
        ? Get.find<CartController>()
        : Get.put(CartController());

    final itemId = int.tryParse(itemIdKey) ?? 0;

    cartController.addToCart(
      cart.CartItem(
        cartId: DateTime.now().millisecondsSinceEpoch,
        qty: 1,
        itemId: itemId,
        name: item.name ?? "Item",
        slug: item.slug ?? "",
        photo: item.photo ?? "",
        discountPrice: item.price ?? 0,
        previousPrice: 0,
        attributes: const [],
      ),
    );

    final messenger = ScaffoldMessenger.of(context);
    // removeCurrentSnackBar() drops whatever snackbar is showing right now
    // (no exit animation, no queueing) so a fast double-tap on "Buy it
    // again" never stacks two snackbars back-to-back.
    messenger.removeCurrentSnackBar();

    // Capture the controller returned by showSnackBar so we can force-hide
    // *this exact* snackbar later — not whatever happens to be showing
    // when the timer fires (which could be a different, newer one).
    final snackBarController = messenger.showSnackBar(
      SnackBar(
        content: Text("${item.name ?? 'Item'} added to cart"),
        backgroundColor: const Color(0xff0B4F4A),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: "VIEW CART",
          textColor: primaryCyan,
          onPressed: () {
            messenger.hideCurrentSnackBar();
            Get.to(() => const CartScreen());
          },
        ),
      ),
    );

    // Force-close after 2s no matter what the OS accessibility timeout is
    // doing. If the user already dismissed/tapped it, `closed` has already
    // completed and this becomes a harmless no-op.
    Future.delayed(const Duration(seconds: 2), () {
      snackBarController.close();
    });
  }

  // ================= GET HELP BOTTOM SHEET (slide + fade, staggered) =================
  void _showGetHelpSheet(BuildContext context, dynamic item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: Theme.of(context).brightness == Brightness.dark
                  ? const [darkBgMid, darkBgTop]
                  : const [Color(0xFFF8FCFB), Color(0xFFE5F5F2)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white12
                  : const Color(0xFFC8DFDC),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: _onBgFainter,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Text(
                "Get help with \"${item.name ?? 'this item'}\"",
                style: TextStyle(
                  color: _onBg,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Choose how you'd like to reach us.",
                style: TextStyle(color: _onBgFaint, fontSize: 12.5),
              ),
              const SizedBox(height: 20),
              _FadeSlideUp(
                index: 0,
                baseDelay: const Duration(milliseconds: 80),
                child: _helpOptionTile(
                  icon: Icons.report_problem_outlined,
                  iconColor: Colors.orangeAccent,
                  title: 'item_damaged_defective'.tr,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openWhatsApp(context);
                  },
                ),
              ),
              const SizedBox(height: 10),
              _FadeSlideUp(
                index: 1,
                baseDelay: const Duration(milliseconds: 80),
                child: _helpOptionTile(
                  icon: Icons.assignment_return_outlined,
                  iconColor: primaryCyan,
                  title: 'return_or_replace_item'.tr,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openWhatsApp(context);
                  },
                ),
              ),
              const SizedBox(height: 10),
              _FadeSlideUp(
                index: 2,
                baseDelay: const Duration(milliseconds: 80),
                child: _helpOptionTile(
                  icon: Icons.chat_bubble_outline,
                  iconColor: Colors.greenAccent,
                  title: 'chat_whatsapp'.tr,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openWhatsApp(context);
                  },
                ),
              ),
              const SizedBox(height: 10),
              _FadeSlideUp(
                index: 3,
                baseDelay: const Duration(milliseconds: 80),
                child: _helpOptionTile(
                  icon: Icons.call_outlined,
                  iconColor: Colors.blueAccent,
                  title: 'call_customer_support'.tr,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _makePhoneCall(context);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _helpOptionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: _isDark
              ? Colors.white.withOpacity(.08)
              : const Color(0xFFF8FCFB),
          border: Border.all(
            color: _isDark
                ? Colors.white.withOpacity(0.1)
                : const Color(0xFFC8DFDC),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(color: _onBg, fontSize: 13.5),
              ),
            ),
            Icon(Icons.chevron_right, color: _onBgFainter, size: 18),
          ],
        ),
      ),
    );
  }

  // ================= GENERIC GLASS SECTION =================
  Widget _sectionCard({IconData? icon, String? title, required Widget child}) {
    return glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: primaryCyan),
                  const SizedBox(width: 6),
                ],
                Text(
                  title,
                  style: TextStyle(
                    color: primaryCyan,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          child,
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool bold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: _onBgMuted,
            fontSize: bold ? 16 : 14,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? _onBg,
            fontSize: bold ? 22 : 14,
            fontWeight: bold ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget glassCard({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: _isDark
            ? Colors.white.withOpacity(.07)
            : const Color(0xFFF8FCFB),
        border: Border.all(
          color: _isDark
              ? Colors.white.withOpacity(.12)
              : const Color(0xFFC8DFDC),
        ),
        boxShadow: [
          BoxShadow(
            color: _isDark
                ? Colors.black.withOpacity(0.18)
                : const Color(0x180B4F4A),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget networkImage(
    String url, {
    double? height,
    double? width,
    double borderRadius = 14,
  }) {
    Widget placeholder({IconData icon = Icons.broken_image_outlined}) {
      return Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: _isDark ? Colors.white12 : const Color(0xFFE3F1EF),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Center(child: Icon(icon, color: _onBgFaint, size: 30)),
      );
    }

    if (url.isEmpty || !url.startsWith("http")) {
      return placeholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        url,
        height: height,
        width: width,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return SizedBox(
            height: height,
            width: width,
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: primaryCyan,
                ),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) =>
            placeholder(icon: Icons.image_not_supported),
      ),
    );
  }
}

/// ================= FADE + SCALE ENTRANCE =================
/// Used for the top status banner — plays once when the widget mounts.
class _FadeScaleIn extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const _FadeScaleIn({
    required this.child,
    this.duration = const Duration(milliseconds: 480),
  });

  @override
  State<_FadeScaleIn> createState() => _FadeScaleInState();
}

class _FadeScaleInState extends State<_FadeScaleIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(
      begin: 0.9,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}

/// ================= PULSE WRAPPER =================
/// Continuously, gently scales its child up and down — used on the
/// current-status icon and on the currently-active tracker step.
class _PulseIcon extends StatefulWidget {
  final Widget child;

  const _PulseIcon({required this.child});

  @override
  State<_PulseIcon> createState() => _PulseIconState();
}

class _PulseIconState extends State<_PulseIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _scale = Tween<double>(
      begin: 1.0,
      end: 1.14,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scale, child: widget.child);
  }
}

/// ================= FADE + SLIDE UP ENTRANCE (staggered) =================
/// Used for product cards and the "Get help" sheet options — each item
/// fades and slides up into place with a small delay based on its index.
class _FadeSlideUp extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration baseDelay;

  const _FadeSlideUp({
    required this.child,
    this.index = 0,
    this.baseDelay = const Duration(milliseconds: 70),
  });

  @override
  State<_FadeSlideUp> createState() => _FadeSlideUpState();
}

class _FadeSlideUpState extends State<_FadeSlideUp>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    final delayMs = (widget.index * widget.baseDelay.inMilliseconds).clamp(
      0,
      500,
    );
    Future.delayed(Duration(milliseconds: delayMs), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// ================= DELIVERY TRACKER =================
/// Amazon / Flipkart style order tracking
class _StepProgressTracker extends StatelessWidget {
  final List<String> steps;
  final int activeIndex;

  const _StepProgressTracker({required this.steps, required this.activeIndex});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final inactiveCircle = isDark
        ? const Color(0xFFB7C9C9)
        : const Color(0xFFB7C9C9);

    final inactiveLine = isDark
        ? const Color(0xFFB7C9C9)
        : const Color(0xFFB7C9C9);

    final activeColor = OrderDetailScreen.primaryCyan;

    return SizedBox(
      width: double.infinity,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(steps.length, (index) {
          final bool reached = index <= activeIndex;
          final bool isLast = index == steps.length - 1;

          return Expanded(
            child: Column(
              children: [
                /// ===== CIRCLE + CONNECTING LINE =====
                Row(
                  children: [
                    /// Circle
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: reached ? activeColor : inactiveCircle,
                      ),
                      child: Center(
                        child: reached
                            ? Icon(
                                Icons.check,
                                size: 14,
                                color: isDark ? Colors.black : Colors.white,
                              )
                            : Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isDark
                                      ? Colors.white70
                                      : const Color(0xFF6F8585),
                                ),
                              ),
                      ),
                    ),

                    /// Connecting line
                    if (!isLast)
                      Expanded(
                        child: Container(
                          height: 3,
                          margin: const EdgeInsets.only(left: 2),
                          color: index < activeIndex
                              ? activeColor
                              : inactiveLine,
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 7),

                /// ===== STEP LABEL =====
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    steps[index],
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: reached ? FontWeight.w600 : FontWeight.w400,
                      color: reached
                          ? (isDark ? Colors.white : const Color(0xFF16343A))
                          : (isDark ? Colors.white54 : const Color(0xFF6B8585)),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

/// ================= BUY IT AGAIN BUTTON =================
/// "Buy it again" -> "Adding..." -> "✓ Added" -> back to idle, adding the
/// item to cart (via the `onBuyAgain` callback) partway through the cycle.
enum _BuyAgainState { idle, adding, added }

class _BuyItAgainButton extends StatefulWidget {
  final VoidCallback onBuyAgain;

  const _BuyItAgainButton({required this.onBuyAgain});

  @override
  State<_BuyItAgainButton> createState() => _BuyItAgainButtonState();
}

class _BuyItAgainButtonState extends State<_BuyItAgainButton> {
  _BuyAgainState _state = _BuyAgainState.idle;

  Future<void> _handleTap() async {
    if (_state != _BuyAgainState.idle) return;

    setState(() => _state = _BuyAgainState.adding);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    widget.onBuyAgain();

    setState(() => _state = _BuyAgainState.added);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    setState(() => _state = _BuyAgainState.idle);
  }

  String get _label {
    switch (_state) {
      case _BuyAgainState.adding:
        return "Adding...";
      case _BuyAgainState.added:
        return "✓ Added";
      case _BuyAgainState.idle:
        return "Buy it again";
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = _state != _BuyAgainState.idle;
    final isAdded = _state == _BuyAgainState.added;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final normalColor = isDark ? Colors.white : const Color(0xFF0B2530);

    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: isAdded ? Colors.greenAccent : normalColor,
        side: BorderSide(
          color: isAdded
              ? Colors.greenAccent
              : (isDark ? Colors.white24 : const Color(0xFFB8D5D1)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      onPressed: isBusy ? null : _handleTap,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.3),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: Text(
          _label,
          key: ValueKey<String>(_label),
          style: const TextStyle(fontSize: 12.5),
        ),
      ),
    );
  }
}

/// ================= GET HELP BUTTON =================
/// "Get help" -> "Connecting..." -> "✓ Support Opened" -> back to idle,
/// invoking the `onGetHelp` callback (opens the help bottom sheet) partway
/// through the cycle. Mirrors `_BuyItAgainButton`'s state machine.
enum _GetHelpState { idle, connecting, opened }

class _GetHelpButton extends StatefulWidget {
  final VoidCallback onGetHelp;

  const _GetHelpButton({required this.onGetHelp});

  @override
  State<_GetHelpButton> createState() => _GetHelpButtonState();
}

class _GetHelpButtonState extends State<_GetHelpButton> {
  _GetHelpState _state = _GetHelpState.idle;

  Future<void> _handleTap() async {
    if (_state != _GetHelpState.idle) return;

    setState(() => _state = _GetHelpState.connecting);
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    widget.onGetHelp();

    setState(() => _state = _GetHelpState.opened);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    setState(() => _state = _GetHelpState.idle);
  }

  String get _label {
    switch (_state) {
      case _GetHelpState.connecting:
        return "Connecting...";
      case _GetHelpState.opened:
        return "✓ Support Opened";
      case _GetHelpState.idle:
        return "Get help";
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = _state != _GetHelpState.idle;
    final isOpened = _state == _GetHelpState.opened;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final normalColor = isDark ? Colors.white : const Color(0xFF0B2530);

    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: isOpened ? Colors.greenAccent : normalColor,
        side: BorderSide(
          color: isOpened
              ? Colors.greenAccent
              : (isDark ? Colors.white24 : const Color(0xFFB8D5D1)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      onPressed: isBusy ? null : _handleTap,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.3),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: Text(
          _label,
          key: ValueKey<String>(_label),
          style: const TextStyle(fontSize: 12.5),
        ),
      ),
    );
  }
}

/// ================= DOWNLOAD INVOICE BUTTON =================
/// Rotates the PDF icon continuously while `onDownload` is in flight,
/// swaps the label to "Generating...", and — on success — briefly shows
/// "✓ Invoice Ready" before returning to idle.
enum _InvoiceState { idle, generating, ready }

class _DownloadInvoiceButton extends StatefulWidget {
  final Future<void> Function(BuildContext) onDownload;

  const _DownloadInvoiceButton({required this.onDownload});

  @override
  State<_DownloadInvoiceButton> createState() => _DownloadInvoiceButtonState();
}

class _DownloadInvoiceButtonState extends State<_DownloadInvoiceButton>
    with SingleTickerProviderStateMixin {
  _InvoiceState _state = _InvoiceState.idle;
  late final AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  Future<void> _handleTap() async {
    if (_state != _InvoiceState.idle) return;
    setState(() => _state = _InvoiceState.generating);
    _rotationController.repeat();

    try {
      await widget.onDownload(context);
    } finally {
      _rotationController.stop();
      _rotationController.value = 0;
      if (!mounted) return;

      setState(() => _state = _InvoiceState.ready);
      await Future.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;

      setState(() => _state = _InvoiceState.idle);
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  String get _label {
    switch (_state) {
      case _InvoiceState.generating:
        return "Generating...";
      case _InvoiceState.ready:
        return "✓ Invoice Ready";
      case _InvoiceState.idle:
        return "Download Invoice / Bill PDF";
    }
  }

  @override
  Widget build(BuildContext context) {
    final isReady = _state == _InvoiceState.ready;
    final isBusy = _state != _InvoiceState.idle;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final activeColor = isReady
        ? Colors.greenAccent
        : OrderDetailScreen.primaryCyan;

    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: isReady
            ? Colors.greenAccent.withOpacity(0.18)
            : isDark
            ? activeColor.withOpacity(0.15)
            : const Color(0xFFE8F6F3),

        foregroundColor: isReady
            ? Colors.green
            : isDark
            ? activeColor
            : const Color(0xFF00BFAE),

        minimumSize: const Size(double.infinity, 48),

        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isReady
                ? Colors.greenAccent
                : isDark
                ? activeColor
                : const Color(0xFF00CDBB),
            width: 1,
          ),
        ),

        elevation: 0,
      ),

      icon: isReady
          ? const Icon(Icons.check_circle)
          : RotationTransition(
              turns: _rotationController,
              child: const Icon(Icons.picture_as_pdf_rounded),
            ),

      label: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: Text(
          _label,
          key: ValueKey<String>(_label),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ),

      onPressed: isBusy ? null : _handleTap,
    );
  }
}
