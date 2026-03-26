import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class DeveloperScreen extends StatelessWidget {
  const DeveloperScreen({super.key});

  Future<void> _launchUrl(BuildContext context, String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('تعذر فتح الرابط: $urlString')));
      }
    }
  }

  Widget _buildSocialButton(
    BuildContext context,
    String label,
    IconData icon,
    Color bgColor,
    String url,
  ) {
    return ElevatedButton.icon(
      onPressed: () => _launchUrl(context, url),
      icon: Icon(icon, color: Colors.white, size: 20),
      label: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(title: const Text('عن المطور'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 16),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withOpacity(0.5),
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withOpacity(0.2),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                    ),
                    const CircleAvatar(
                      radius: 80,
                      backgroundColor: Colors.grey,
                      backgroundImage: AssetImage('assets/images/amr2.jpeg'),
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: Icon(
                          Icons.verified,
                          color: Colors.blueAccent,
                          size: 32,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Amro Alshurafy',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'مطور تطبيقات ومواقع ويب شغوف بتقنية المعلومات',
                  style: TextStyle(
                    fontSize: 18,
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'نبذة ومهارات',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 32),
                        Text(
                          'متخصص في تطوير تطبيقات Flutter وبناء حلول رقمية عملية تلبي احتياجات المستخدمين. أمتلك خبرة في تصميم وتطوير تطبيقات متكاملة، تشمل أنظمة إدارة، تطبيقات خدمية، ومشاريع ويب تفاعلية.\n\nعملت على عدة مشاريع واقعية مثل تطبيقات تنظيم المراسلات، الأدلة السياحية، وأنظمة معالجة الصور، بالإضافة إلى العديد من المشاريع البرمجية التي تعكس مهاراتي في البرمجة وتصميم واجهات المستخدم.\n\nأسعى دائماً إلى تقديم تجارب استخدام بسيطة، سريعة، وفعالة، مع التركيز على الجودة والأداء العالي. أؤمن أن التقنية ليست مجرد أكواد، بل أدوات لصنع حلول حقيقية تُحدث فرقاً في حياة الناس.',
                          style: TextStyle(
                            fontSize: 18,
                            height: 1.8,
                            color: textColor,
                          ),
                          textAlign: TextAlign.justify,
                        ),
                        const SizedBox(height: 40),
                        Row(
                          children: [
                            Icon(
                              Icons.link,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'الروابط وحسابات التواصل',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 32),
                        Center(
                          child: Wrap(
                            spacing: 16,
                            runSpacing: 16,
                            alignment: WrapAlignment.center,
                            children: [
                              _buildSocialButton(
                                context,
                                'GitHub',
                                FontAwesomeIcons.github,
                                const Color(0xFF333333),
                                'https://github.com/OZiL712',
                              ),
                              _buildSocialButton(
                                context,
                                'Instagram',
                                FontAwesomeIcons.instagram,
                                const Color(0xFFE1306C),
                                'https://www.instagram.com/4o7.x',
                              ),
                              _buildSocialButton(
                                context,
                                'Email',
                                Icons.email_rounded,
                                const Color(0xFFD44638),
                                'mailto:amroalshurafy@gmail.com',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'تم تصميم وتطوير النظام بواسطة Flutter 💙',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
