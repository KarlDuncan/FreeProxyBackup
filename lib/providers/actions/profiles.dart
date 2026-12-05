part of '../action.dart';

@Riverpod(keepAlive: true)
class ProfilesAction extends _$ProfilesAction {
  CoreController get _core => ref.read(coreHandlerProvider);

  @override
  void build() {}

  void updateCurrentSelectedMap(String groupName, String proxyName) {
    final currentProfile = ref.read(currentProfileProvider);
    if (currentProfile != null &&
        currentProfile.selectedMap[groupName] != proxyName) {
      final selectedMap = Map<String, String>.from(currentProfile.selectedMap)
        ..[groupName] = proxyName;
      ref
          .read(profilesProvider.notifier)
          .put(currentProfile.copyWith(selectedMap: selectedMap));
    }
  }

  /// An empty [proxyName] forgets the group's pick.
  void setSelection(int profileId, String groupName, String proxyName) {
    final profile = ref.read(profilesProvider).getProfile(profileId);
    if (profile == null ||
        (profile.selectedMap[groupName] ?? '') == proxyName) {
      return;
    }
    final selectedMap = Map<String, String>.from(profile.selectedMap);
    if (proxyName.isEmpty) {
      selectedMap.remove(groupName);
    } else {
      selectedMap[groupName] = proxyName;
    }
    ref
        .read(profilesProvider.notifier)
        .put(profile.copyWith(selectedMap: selectedMap));
  }

  Future<void> deleteProfile(int id) async {
    await ref.read(profilesProvider.notifier).del(id);
    await clearEffect(id);
    final currentProfileId = ref.read(currentProfileIdProvider);
    if (currentProfileId == id) {
      final profiles = ref.read(profilesProvider);
      if (profiles.isNotEmpty) {
        final updateId = profiles.first.id;
        ref.read(currentProfileIdProvider.notifier).value = updateId;
      } else {
        ref.read(currentProfileIdProvider.notifier).value = null;
        unawaited(ref.read(setupActionProvider.notifier).setRunning(false));
      }
    }
  }

  Future<String?> validateConfigWithData(List<int> data) async {
    return _core.validateConfigWithData(data);
  }

  Future<void> autoUpdateProfiles() async {
    for (final id in [
      for (final profile in ref.read(profilesProvider)) profile.id,
    ]) {
      final profile = ref.read(profilesProvider).getProfile(id);
      if (profile == null || !profile.autoUpdate) continue;
      final isNotNeedUpdate = profile.lastUpdateDate
          ?.add(profile.autoUpdateDuration)
          .isBeforeNow;
      if (isNotNeedUpdate == false || profile.type != ProfileType.url) {
        continue;
      }
      try {
        await updateProfile(profile);
      } catch (e) {
        commonPrint.log(compactError(e), logLevel: LogLevel.warning);
      }
    }
  }

  void putProfile(Profile profile) {
    ref.read(profilesProvider.notifier).put(profile);
    if (ref.read(currentProfileIdProvider) != null) return;
    ref.read(currentProfileIdProvider.notifier).value = profile.id;
  }

  Future<List<Profile>> providerUsers(Profile profile) async {
    if (profile.type == ProfileType.custom) {
      return const [];
    }
    final users = await ref
        .read(clashProvidersActionProvider.notifier)
        .profilesReferencing(ProviderKind.proxy, profile.realLabel);
    return [
      for (final user in users)
        if (user.id != profile.id) user,
    ];
  }

  /// Where a profile's own group takes a name, the name stands for that group.
  Future<List<Profile>> proxyUsers(Set<String> names) async {
    final (ruleTargets, dialerTargets) = await (
      database.rulesDao.targetsNaming(names),
      database.proxyDialersDao.targetsNaming(names),
    ).wait;
    final users = <Profile>[];
    for (final profile in ref.read(profilesProvider)) {
      if (profile.type != ProfileType.custom) {
        continue;
      }
      final groups = await database.proxyGroupsDao.query(profile.id).get();
      final inUse = proxyNamesInUse(
        names.difference({for (final group in groups) group.name}),
        groups: groups,
        ruleTargets: ruleTargets[profile.id] ?? const {},
        dialerTargets: dialerTargets[profile.id] ?? const {},
        overrides: profile.overrides,
      );
      if (inUse.isNotEmpty) {
        users.add(profile);
      }
    }
    return users;
  }

  Future<Set<String>> groupsInUse(int profileId, Set<int> groupIds) async {
    final groups = await database.proxyGroupsDao.query(profileId).get();
    final names = {
      for (final group in groups)
        if (groupIds.contains(group.id)) group.name,
    };
    final (ruleTargets, dialerTargets) = await (
      database.rulesDao.targetsNaming(names),
      database.proxyDialersDao.targetsNaming(names),
    ).wait;
    return proxyNamesInUse(
      names,
      groups: groups.where((group) => !groupIds.contains(group.id)),
      ruleTargets: ruleTargets[profileId] ?? const {},
      dialerTargets: dialerTargets[profileId] ?? const {},
      overrides:
          ref.read(profilesProvider).getProfile(profileId)?.overrides ??
          const ProfileOverrides(),
    );
  }

  Future<void> updateProfiles() async {
    for (final id in [
      for (final profile in ref.read(profilesProvider)) profile.id,
    ]) {
      final profile = ref.read(profilesProvider).getProfile(id);
      if (profile == null || profile.type != ProfileType.url) continue;
      await updateProfile(profile, showLoading: true);
    }
  }

  Future<void> updateProfile(
    Profile profile, {
    bool showLoading = false,
  }) async {
    final operation = showLoading
        ? ref.read(updatingKeysProvider.notifier).start(profile.updatingKey)
        : null;
    try {
      ref.read(profilesProvider.notifier).put(profile);
      final updated = await profile.update(
        validate: (path, key) => _core.validateProfile(path, key),
      );
      // The download can take minutes; edits and deletes made meanwhile win.
      final latest = ref.read(profilesProvider).getProfile(profile.id);
      if (latest == null) {
        await clearEffect(profile.id);
        return;
      }
      final newProfile = latest.copyWith(
        label: latest.label.takeFirstValid([updated.label]),
        subscriptionInfo: updated.subscriptionInfo,
        lastUpdateDate: updated.lastUpdateDate,
      );
      ref.read(profilesProvider.notifier).put(newProfile);
      if (profile.id == ref.read(currentProfileIdProvider)) {
        ref
            .read(setupActionProvider.notifier)
            .applyProfileDebounce(silence: true);
      } else {
        final label = ref
            .read(profilesProvider.notifier)
            .labeled(newProfile)
            .realLabel;
        unawaited(
          ref.read(clashProvidersActionProvider.notifier).applyIfReferenced(
            ProviderKind.proxy,
            {label},
            force: true,
          ),
        );
      }
    } finally {
      if (operation != null) {
        ref
            .read(updatingKeysProvider.notifier)
            .stop(profile.updatingKey, operation);
      }
    }
  }

  Future<void> addProfileFormFile() async {
    final platformFile = await globalState.safeRun(picker.pickerFile);
    if (platformFile == null) return;
    final bytes = await platformFile.readBytes();
    globalState.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    ref.read(currentPageLabelProvider.notifier).toProfiles();
    final profile = await globalState.loadingRun(
      tag: LoadingTag.profiles,
      () => _withAgeSecretKey(
        Profile.normal(label: platformFile.name),
        (profile) => profile.saveFile(
          bytes,
          validate: (path, key) => _core.validateProfile(path, key),
        ),
      ),
      title: currentAppLocalizations.addProfile,
    );
    if (profile != null) {
      putProfile(profile);
    }
  }

  int addCustomProfile(String label) {
    final profile = Profile.custom(label: label);
    putProfile(profile);
    return profile.id;
  }

  void touchProfile(int id) {
    final profile = ref.read(profilesProvider).getProfile(id);
    if (profile == null) return;
    ref
        .read(profilesProvider.notifier)
        .put(profile.copyWith(lastUpdateDate: DateTime.now()));
  }

  Future<CustomProfileImport> readCustomImport(
    int profileId,
    Uint8List bytes,
  ) async {
    final profiles = ref.read(profilesProvider);
    final (ruleProviders, proxies, groupNames) = await (
      database.clashProvidersDao.query().get(),
      database.customProxiesDao.query().get(),
      database.proxyGroupsDao.names(except: profileId).get(),
    ).wait;
    final CustomImportApp app = (
      profileLabels: {
        for (final profile in profiles) ...[profile.label, profile.realLabel],
      },
      profileSources: {
        for (final profile in profiles)
          if (profile.type == ProfileType.url)
            (url: profile.url, ageSecretKey: profile.ageSecretKey):
                profile.realLabel,
      },
      ruleProviderLabels: {
        for (final provider in ruleProviders) provider.label,
      },
      ruleProviderSources: {
        for (final provider in ruleProviders)
          if (provider.isRemote)
            (url: provider.url, ageSecretKey: ''): provider.label,
      },
      proxies: [for (final proxy in proxies) proxy.definition],
      groupNames: groupNames.toSet(),
    );
    try {
      return await compute(readCustomProfileImport, (bytes: bytes, app: app));
    } on CustomImportException catch (error) {
      final appLocalizations = currentAppLocalizations;
      throw MessageException(switch (error.issue) {
        CustomImportIssue.unreadable => appLocalizations.importConfigInvalid,
        CustomImportIssue.ruleType => appLocalizations.failedItem(
          error.item,
          appLocalizations.ruleTextInvalid,
        ),
        CustomImportIssue.entry => appLocalizations.failedItem(
          error.item,
          error.detail,
        ),
      });
    }
  }

  /// [config] replaces what [profileId] holds. The providers it adds are saved
  /// before the groups and rules naming them, and loaded afterwards; the
  /// future completes once they have loaded.
  Future<void> importCustomProfile(int profileId, CustomProfileImport config) {
    final profiles = ref.read(profilesProvider.notifier);
    final clashProviders = ref.read(clashProvidersProvider.notifier);
    final loads = <({String label, Future<void> Function() load})>[];
    for (final (:label, :url, :ageSecretKey, :content)
        in config.proxyProviders) {
      final profile = Profile.normal(
        label: label,
        url: url,
      ).copyWith(ageSecretKey: ageSecretKey);
      profiles.put(profile);
      loads.add((
        label: label,
        load: url.isNotEmpty
            ? () => updateProfile(profile, showLoading: true)
            : () async => profiles.put(
                await profile.saveFile(
                  utf8.encode(content),
                  validate: (path, key) => _core.validateProfile(path, key),
                ),
              ),
      ));
    }
    for (final (:label, :url, ageSecretKey: _, :content)
        in config.ruleProviders) {
      final provider = ClashProvider.create(label: label, url: url);
      clashProviders.put(provider);
      loads.add((
        label: label,
        load: url.isNotEmpty
            ? () => ref
                  .read(resourcesActionProvider.notifier)
                  .updateRuleProvider(provider)
            : () => ref
                  .read(clashProvidersActionProvider.notifier)
                  .putProvider(provider, content: utf8.encode(content)),
      ));
    }
    final customProxies = ref.read(customProxiesProvider.notifier);
    customProxies.putAll([
      for (final definition in config.proxies)
        CustomProxy.fromDefinition(definition),
    ]);
    final proxyIds = {
      for (final proxy in customProxies.value) proxy.name: proxy.id,
    };
    ref.read(proxyGroupsProvider(profileId).notifier).setAll([
      for (final group in config.proxyGroups) group.copyWith(id: snowflake.id),
    ]);
    ref.read(profileRulesProvider(profileId).notifier).setAll([
      for (final rule in config.rules) rule.copyWith(id: snowflake.id),
    ]);
    ref.read(proxyDialersProvider(profileId).notifier).setAll({
      for (final MapEntry(:key, :value) in config.dialers.entries)
        ?proxyIds[key]: value,
    });
    profiles.updateProfile(
      profileId,
      (profile) => profile.copyWith(overrides: config.overrides),
    );
    return globalState.batchRun(
      loads,
      (item) => item.load(),
      label: (item) => item.label,
      concurrency: maxConcurrentImports,
      tag: null,
    );
  }

  void _showProfiles() {
    if (globalState.navigatorKey.currentState?.canPop() ?? false) {
      globalState.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
    ref.read(currentPageLabelProvider.notifier).value = PageLabel.profiles;
  }

  Future<void> addProfileFromLink(
    String link, {
    String? label,
    String ageSecretKey = '',
  }) async {
    _showProfiles();
    final profile = await globalState.loadingRun(
      tag: LoadingTag.profiles,
      () => link.isShareLink
          ? _fromShareLinks(Profile.normal(label: label), [link])
          : _withAgeSecretKey(
              Profile.normal(
                label: label,
                url: link,
              ).copyWith(ageSecretKey: ageSecretKey),
              _download,
            ),
      title: currentAppLocalizations.addProfile,
    );
    if (profile != null) {
      putProfile(profile);
    }
  }

  /// Ids are taken up front so the list keeps the order of [links]; the share
  /// links among them make up one profile, in the place of the first.
  Future<void> addProfilesFromLinks(List<String> links) async {
    _showProfiles();
    final shareLinks = [
      for (final link in links)
        if (link.isShareLink) link,
    ];
    await globalState.batchRun(
      [
        for (final link in links)
          if (!link.isShareLink)
            (profile: Profile.normal(url: link), shareLinks: const <String>[])
          else if (link == shareLinks.first)
            (profile: Profile.normal(), shareLinks: shareLinks),
      ],
      (item) async => putProfile(
        await (item.shareLinks.isEmpty
            ? _download(item.profile)
            : _fromShareLinks(item.profile, item.shareLinks)),
      ),
      label: (item) => item.shareLinks.firstOrNull ?? item.profile.url,
      concurrency: maxConcurrentImports,
      tag: LoadingTag.profiles,
    );
  }

  /// 精选 10 个实测每日更新的 GitHub 免费开源 Clash 仓库（均为固定订阅路径）。
  static const freeAirportCatalog = [
    (label: '免费·ermaozi', repo: 'ermaozi/get_subscribe', branch: 'main', path: 'subscribe/clash.yml'),
    (label: '免费·NoMoreWalls', repo: 'peasoft/NoMoreWalls', branch: 'master', path: 'list.meta.yml'),
    (label: '免费·Barabama', repo: 'Barabama/FreeNodes', branch: 'main', path: 'nodes/clashmeta.yaml'),
    (label: '免费·proxypool', repo: 'snakem982/proxypool', branch: 'main', path: 'source/clash-meta-2.yaml'),
    (label: '免费·Au1rxx', repo: 'Au1rxx/free-vpn-subscriptions', branch: 'main', path: 'output/all-verified/clash-0001.yaml'),
    (label: '免费·mfuu', repo: 'mfuu/FreeProxies', branch: 'master', path: 'sub.yaml'),
    (label: '免费·sunmiao', repo: 'sunmiao4458/free-proxy-airport', branch: 'main', path: 'docs/clash.yaml'),
    (label: '免费·FreeSubsCheck', repo: 'kooker/FreeSubsCheck', branch: 'main', path: 'all.yaml'),
    (label: '免费·zhuhaiuk', repo: 'zhuhaiuk/free-nodes', branch: 'main', path: 'clash_config.yaml'),
    (label: '免费·xyfqzy', repo: 'xyfqzy/free-nodes', branch: 'main', path: 'docs/subscriptions/clash.yaml'),
  ];

  static List<String> _mirrorUrlsFor(String repo, String branch, String path) {
    final raw = 'https://raw.githubusercontent.com/$repo/$branch/$path';
    return [
      'https://fastly.jsdelivr.net/gh/$repo@$branch/$path',
      'https://ghfast.top/$raw',
      'https://gh-proxy.com/$raw',
    ];
  }

  /// 在线搜索近 3 天在 GitHub 有推送更新的高星 Clash 仓库，作为内置 10 源的动态补充。
  Future<List<({String label, String repo, String branch, String path})>>
      _searchActiveGitHubSources(Set<String> knownRepos) async {
    final results = <({String label, String repo, String branch, String path})>[];
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      final since = DateTime.now()
          .subtract(const Duration(days: 3))
          .toIso8601String()
          .substring(0, 10);
      final uri = Uri.parse(
        'https://api.github.com/search/repositories'
        '?q=clash+free+nodes+pushed:%3E$since&sort=stars&order=desc&per_page=8',
      );
      final req = await client.getUrl(uri).timeout(const Duration(seconds: 5));
      req.headers.set(HttpHeaders.userAgentHeader, 'FreeProxyBackup/1.1');
      final resp = await req.close().timeout(const Duration(seconds: 5));
      if (resp.statusCode != 200) return results;
      final body = await resp.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) return results;
      final items = decoded['items'];
      if (items is! List) return results;
      for (final item in items) {
        if (item is! Map<String, dynamic>) continue;
        final fullName = item['full_name'] as String?;
        final branch = item['default_branch'] as String? ?? 'main';
        if (fullName == null || knownRepos.contains(fullName.toLowerCase())) {
          continue;
        }
        final shortName = fullName.split('/').first;
        for (final guess in const ['clash.yaml', 'clash.yml', 'sub.yaml']) {
          results.add((
            label: '免费·$shortName',
            repo: fullName,
            branch: branch,
            path: guess,
          ));
        }
      }
    } catch (e) {
      commonPrint.log(
        'GitHub live search skipped: ${compactError(e)}',
        logLevel: LogLevel.info,
      );
    } finally {
      client.close(force: true);
    }
    return results;
  }

  /// 一键自动搜索 GitHub 活跃免费 Clash 机场并校验导入（双端共用）。
  Future<({int imported, int updated, int failed})>
      discoverAndImportFreeProfiles() async {
    final knownRepos = {
      for (final item in freeAirportCatalog) item.repo.toLowerCase(),
    };
    final dynamicSources = await _searchActiveGitHubSources(knownRepos);
    final allSources = [...freeAirportCatalog, ...dynamicSources];

    int imported = 0;
    int updated = 0;
    int failed = 0;
    final succeededRepos = <String>{};

    for (final src in allSources) {
      final repoKey = src.repo.toLowerCase();
      if (succeededRepos.contains(repoKey)) continue;

      final existing = ref
          .read(profilesProvider)
          .where((p) => p.label == src.label)
          .firstOrNull;
      final candidates = _mirrorUrlsFor(src.repo, src.branch, src.path);
      bool ok = false;

      for (final url in candidates) {
        try {
          if (existing == null) {
            final profile = await _download(
              Profile.normal(label: src.label, url: url),
            );
            putProfile(profile);
            imported++;
          } else {
            final fresh = await _download(existing.copyWith(url: url));
            final latest = ref.read(profilesProvider).getProfile(existing.id);
            if (latest != null) {
              ref.read(profilesProvider.notifier).put(
                latest.copyWith(
                  url: url,
                  subscriptionInfo: fresh.subscriptionInfo,
                  lastUpdateDate: fresh.lastUpdateDate,
                ),
              );
              updated++;
            }
          }
          succeededRepos.add(repoKey);
          ok = true;
          break;
        } catch (_) {
          // 当前镜像失败，自动尝试下一个镜像
        }
      }
      if (!ok && knownRepos.contains(repoKey)) {
        failed++;
      }
    }

    return (imported: imported, updated: updated, failed: failed);
  }

  /// 内置免费订阅的名称与国内可直连的镜像地址（按优先级排列）。
  static const freeProfileLabel = '免费备用';
  static const freeProfileUrls = [
    'https://fastly.jsdelivr.net/gh/peasoft/NoMoreWalls@master/list.meta.yml',
    'https://testingcf.jsdelivr.net/gh/peasoft/NoMoreWalls@master/list.meta.yml',
    'https://gcore.jsdelivr.net/gh/peasoft/NoMoreWalls@master/list.meta.yml',
    'https://ghfast.top/https://raw.githubusercontent.com/peasoft/NoMoreWalls/master/list.meta.yml',
    'https://gh-proxy.com/https://raw.githubusercontent.com/peasoft/NoMoreWalls/master/list.meta.yml',
    'https://ghfast.top/https://raw.githubusercontent.com/free-nodes/clashfree/main/clash.yml',
  ];

  /// 启动时调用：没有“免费备用”配置就自动导入，有且距上次更新超过 1 小时则刷新一次；
  /// 当前镜像拉取失败时依次换下一个镜像，全部失败则保留旧配置不变。
  Future<void> ensureFreeProfile() async {
    final existing = ref
        .read(profilesProvider)
        .where((profile) => profile.label == freeProfileLabel)
        .firstOrNull;
    if (existing?.lastUpdateDate != null &&
        DateTime.now().difference(existing!.lastUpdateDate!) <
            const Duration(hours: 1)) {
      return;
    }
    final index = existing == null ? -1 : freeProfileUrls.indexOf(existing.url);
    final start = index < 0 ? 0 : index;
    for (var i = 0; i < freeProfileUrls.length; i++) {
      final url = freeProfileUrls[(start + i) % freeProfileUrls.length];
      try {
        if (existing == null) {
          final profile = await _download(
            Profile.normal(label: freeProfileLabel, url: url),
          );
          putProfile(profile);
        } else {
          final updated = await _download(existing.copyWith(url: url));
          final latest = ref.read(profilesProvider).getProfile(existing.id);
          if (latest == null) return;
          ref.read(profilesProvider.notifier).put(
            latest.copyWith(
              url: url,
              subscriptionInfo: updated.subscriptionInfo,
              lastUpdateDate: updated.lastUpdateDate,
            ),
          );
          if (existing.id == ref.read(currentProfileIdProvider)) {
            ref
                .read(setupActionProvider.notifier)
                .applyProfileDebounce(silence: true);
          }
        }
        return;
      } catch (e) {
        commonPrint.log(
          'free profile $url failed: ${compactError(e)}',
          logLevel: LogLevel.warning,
        );
      }
    }
  }

  Future<Profile> _download(Profile profile) {
    return profile.update(
      validate: (path, key) => _core.validateProfile(path, key),
    );
  }

  Future<Profile> _withAgeSecretKey(
    Profile profile,
    Future<Profile> Function(Profile profile) save,
  ) async {
    try {
      return await save(profile);
    } on AgeSecretKeyRequiredException {
      final key = (await dialogs.showAgeSecretKeyInput())?.trim();
      if (key == null || key.isEmpty) {
        rethrow;
      }
      return save(profile.copyWith(ageSecretKey: key));
    }
  }

  Future<Profile> _fromShareLinks(Profile profile, List<String> links) async {
    final appLocalizations = currentAppLocalizations;
    final decoded = await _core.decodeShareLinks(links);
    final taken = {...reservedCustomProxyNames};
    final proxies = <Map<String, dynamic>>[];
    for (final (index, definitions) in decoded.indexed) {
      if (definitions.isEmpty) {
        throw MessageException(
          links.length == 1
              ? appLocalizations.shareLinksInvalid
              : appLocalizations.shareLinkUnreadable(links[index]),
        );
      }
      for (final definition in definitions) {
        final name = freeProxyName(linkProxyName(definition), taken);
        proxies.add({...definition, 'name': name});
      }
    }
    final first = proxies.first['name'] as String;
    final label = proxies.length == 1
        ? first
        : appLocalizations.proxiesProfileLabel(first, proxies.length);
    final config = await encodeYamlTask({'proxies': proxies});
    return profile
        .copyWith(label: profile.label.takeFirstValid([label]))
        .saveFile(
          utf8.encode(config),
          validate: (path, _) => _core.validateConfig(path),
        );
  }

  Future<void> addProfileFormQrCode() async {
    final url = await globalState.safeRun(picker.pickerConfigQRCode);
    if (url == null) return;
    unawaited(addProfileFromLink(url));
  }

  Future<void> clearEffect(int profileId) async {
    final profilePath = await appPath.getProfilePath(profileId.toString());
    final profileFile = File(profilePath);
    final isExists = await profileFile.exists();
    if (isExists) {
      await profileFile.safeDelete(recursive: true);
    }
    try {
      await _core.clearEffect(profileId);
    } catch (error) {
      commonPrint.log(
        'clearEffect($profileId) failed: $error',
        logLevel: coreFailureLogLevel(error),
      );
    }
  }
}
