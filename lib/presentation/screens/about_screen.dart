import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('關於與私隱')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 40),
        children: [
          _BrandCard(onCopyPolicyUrl: () => _copyPolicyUrl(context)),
          const SizedBox(height: 16),
          const _InformationCard(
            icon: Icons.info_outline_rounded,
            title: '非官方應用程式聲明',
            children: [
              Text(
                'BusTimer 並非香港政府、運輸署、九巴、龍運或城巴官方應用程式，亦不代表上述機構。路線、車站及到站時間來自相關機構公開資料，實際服務以營運機構公布為準。',
              ),
            ],
          ),
          const SizedBox(height: 16),
          const _InformationCard(
            icon: Icons.storage_rounded,
            title: '資料來源',
            children: [
              _SourceItem(
                title: '九巴及龍運實時到站資料',
                url: 'https://data.etabus.gov.hk/',
              ),
              _SourceItem(
                title: '城巴實時到站資料',
                url: 'https://rt.data.gov.hk/v2/transport/citybus/',
              ),
              _SourceItem(title: '香港政府資料一線通', url: 'https://data.gov.hk/'),
            ],
          ),
          const SizedBox(height: 16),
          const _PrivacyCard(),
        ],
      ),
    );
  }

  Future<void> _copyPolicyUrl(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: privacyPolicyUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('已複製私隱政策網址')));
  }
}

class _BrandCard extends StatelessWidget {
  const _BrandCard({required this.onCopyPolicyUrl});

  final VoidCallback onCopyPolicyUrl;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset(
                'assets/branding/bustimer-icon-master.png',
                width: 108,
                height: 108,
              ),
            ),
            const SizedBox(height: 14),
            Text('BusTimer', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 5),
            const Text('香港巴士實時到站時間', style: TextStyle(color: AppColors.muted)),
            const SizedBox(height: 5),
            const Text(
              '版本 $appVersionLabel',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 18),
            FilledButton.tonalIcon(
              onPressed: onCopyPolicyUrl,
              icon: const Icon(Icons.copy_rounded),
              label: const Text('複製公開私隱政策網址'),
            ),
            const SizedBox(height: 8),
            const SelectableText(
              privacyPolicyUrl,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.primaryDark, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard();

  @override
  Widget build(BuildContext context) {
    return const _InformationCard(
      icon: Icons.privacy_tip_outlined,
      title: '私隱政策',
      subtitle: '生效日期：2026 年 7 月 15 日',
      children: [
        _PolicySection(
          title: '定位資料',
          body:
              '精確或大概位置只會在路線詳情頁前景使用，用於在裝置內計算最近車站。BusTimer 不會保存、上載或向巴士公司傳送使用者位置。拒絕定位後仍可手動查看車站。',
        ),
        _PolicySection(
          title: '相片及本機資料',
          body: '使用者主動選擇的背景相片只在裝置內裁剪及保存。收藏路線、最近搜尋和背景設定亦只保存在裝置內，不會上載。',
        ),
        _PolicySection(
          title: '網絡及公開交通資料',
          body:
              'App 只透過 HTTPS 連接香港政府、九巴、龍運及城巴公開資料服務，以取得路線、車站與到站時間。BusTimer 不設帳戶、廣告、分析或追蹤服務。',
        ),
        _PolicySection(
          title: '保存及刪除',
          body:
              'ETA 不會快取。收藏、最近搜尋及背景設定會保留至使用者在 App 內移除或解除安裝。移除自訂背景時，相關圖片檔案會一併刪除。',
        ),
        _PolicySection(
          title: '聯絡方式',
          body: '開發者：$developerDisplayName\n私隱查詢：$privacyContactEmail',
        ),
      ],
    );
  }
}

class _InformationCard extends StatelessWidget {
  const _InformationCard({
    required this.icon,
    required this.title,
    required this.children,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ],
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _SourceItem extends StatelessWidget {
  const _SourceItem({required this.title, required this.url});

  final String title;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          SelectableText(
            url,
            style: const TextStyle(color: AppColors.primaryDark, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          SelectableText(body, style: const TextStyle(height: 1.55)),
        ],
      ),
    );
  }
}
