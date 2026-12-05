import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 根据当前主题主色动态生成流光双色渐变（默认星海电光蓝 -> 靛蓝紫）。
LinearGradient buildBrandGradient(Color primary) {
  final hsl = HSLColor.fromColor(primary);
  final secondary = hsl
      .withHue((hsl.hue + 28) % 360)
      .withSaturation((hsl.saturation * 0.95).clamp(0.45, 1.0))
      .withLightness((hsl.lightness * 0.92).clamp(0.32, 0.65))
      .toColor();
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary],
  );
}

/// 首页大看板横幅：Velina Airgid 执扇原图 + 主题流光渐变 + 快捷入口（Windows / Android 共用）。
class VelinaDashboardBanner extends ConsumerWidget {
  const VelinaDashboardBanner({super.key, this.height = 148});

  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final primary = context.colorScheme.primary;
    final grad = buildBrandGradient(primary);
    final c1 = grad.colors.first;
    final c2 = grad.colors.last;
    final currentProfile = ref.watch(currentProfileProvider);
    final label = currentProfile?.realLabel ?? '免费备用';

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: grad,
          boxShadow: [
            BoxShadow(
              color: c1.withValues(alpha: 0.28),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Velina Airgid 执扇原图
            Image.asset(
              'assets/images/velina_banner.jpg',
              fit: BoxFit.cover,
              alignment: const Alignment(0.55, -0.55),
            ),
            // 左侧柔和流光渐变遮罩：保障文字清晰，右侧露出人物
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: const [0.0, 0.48, 1.0],
                  colors: [
                    c1.withValues(alpha: 0.92),
                    c2.withValues(alpha: 0.68),
                    c2.withValues(alpha: 0.08),
                  ],
                ),
              ),
            ),
            // 左侧品牌信息与快捷按钮
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text(
                        '免费备用代理',
                        style: TextStyle(
                          color: Color(0xFFFFFFFF),
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x33FFFFFF),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          '10 日更源',
                          style: TextStyle(
                            color: Color(0xFFFFFFFF),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '当前配置：$label · 规则分流保护中',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xE6FFFFFF),
                      fontSize: 12.5,
                    ),
                  ),
                  Row(
                    children: [
                      _BannerActionChip(
                        label: '搜免费机场',
                        filled: false,
                        accent: c1,
                        onTap: () {
                          ref.read(currentPageLabelProvider.notifier).value =
                              PageLabel.profiles;
                        },
                      ),
                      const SizedBox(width: 10),
                      _BannerActionChip(
                        label: '测速选节点',
                        filled: true,
                        accent: c1,
                        onTap: () {
                          ref.read(currentPageLabelProvider.notifier).value =
                              PageLabel.proxies;
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerActionChip extends StatelessWidget {
  const _BannerActionChip({
    required this.label,
    required this.filled,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
          decoration: BoxDecoration(
            color: filled ? const Color(0xFFFFFFFF) : const Color(0x38FFFFFF),
            borderRadius: BorderRadius.circular(10),
            border: filled
                ? null
                : Border.all(color: const Color(0x55FFFFFF), width: 1),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: filled ? accent : const Color(0xFFFFFFFF),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

/// 配置页顶部发现卡片：艾莲·乔官方头像 + 流光渐变 + 一键搜索导入免费机场。
class EllenDiscoverCard extends StatelessWidget {
  const EllenDiscoverCard({
    super.key,
    required this.onDiscover,
    this.isBusy = false,
  });

  final VoidCallback onDiscover;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final primary = context.colorScheme.primary;
    final grad = buildBrandGradient(primary);
    final c1 = grad.colors.first;

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: grad,
          boxShadow: [
            BoxShadow(
              color: c1.withValues(alpha: 0.24),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0x88FFFFFF), width: 1.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/ellen_icon.png',
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '一键自动搜 GitHub 免费机场',
                    style: TextStyle(
                      color: Color(0xFFFFFFFF),
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    '内置 10 个每日更新高星仓库 + 在线检索活跃新源，国内镜像直连校验导入',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Color(0xE6FFFFFF),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: isBusy ? null : onDiscover,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFFFF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isBusy ? '扫描中...' : '立即导入',
                    style: TextStyle(
                      color: c1,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
