"""Idempotent iOS project configuration (Info.plist, xcconfig, pbxproj).
Run: python -I tool/configure_ios.py
"""
import hashlib
import os
import plistlib
import re

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
IOS = os.path.join(ROOT, 'ios')


def info_plist():
    path = os.path.join(IOS, 'Runner', 'Info.plist')
    with open(path, 'rb') as f:
        d = plistlib.load(f)
    d['CFBundleDisplayName'] = 'رجال الفجر'
    d['CFBundleName'] = 'Rijal Al-Fajr'
    d['CFBundleLocalizations'] = ['ar', 'en']
    d['NSLocationWhenInUseUsageDescription'] = (
        'يُستخدم موقعك على جهازك فقط لحساب مواقيت الصلاة واتجاه القبلة والتحقق الاختياري من القرب من مسجدك. '
        'Your location is used on-device only to calculate prayer times, the Qibla and optional mosque proximity.')
    d['NSUserTrackingUsageDescription'] = (
        'نستخدم معرّف الإعلانات لعرض إعلانات أكثر ملاءمة تدعم بقاء التطبيق مجانيًا. '
        'Your advertising identifier helps show more relevant ads that keep the app free.')
    # REPLACE_ME_IOS: AdMob iOS App ID (Google's official TEST id until the iOS app exists in AdMob)
    d['GADApplicationIdentifier'] = 'ca-app-pub-3940256099942544~1458002511'
    d['SKAdNetworkItems'] = [{'SKAdNetworkIdentifier': 'cstr6suwn9.skadnetwork'}]
    d['UIBackgroundModes'] = ['audio', 'fetch']
    d['BGTaskSchedulerPermittedIdentifiers'] = ['com.gdelataillade.fetch']
    d['ITSAppUsesNonExemptEncryption'] = False
    d['UISupportedInterfaceOrientations'] = ['UIInterfaceOrientationPortrait']
    with open(path, 'wb') as f:
        plistlib.dump(d, f)


def xcconfigs():
    for name in ('Debug.xcconfig', 'Release.xcconfig'):
        path = os.path.join(IOS, 'Flutter', name)
        s = open(path, encoding='utf-8').read()
        line = '#include "../../app_identity.xcconfig"'
        if line not in s:
            s = s.rstrip('\n') + '\n' + line + '\n'
            open(path, 'w', encoding='utf-8').write(s)


def oid(seed):
    return hashlib.md5(seed.encode()).hexdigest()[:24].upper()


def pbxproj():
    path = os.path.join(IOS, 'Runner.xcodeproj', 'project.pbxproj')
    s = open(path, encoding='utf-8').read()
    s = re.sub(r'PRODUCT_BUNDLE_IDENTIFIER = [^;]*RunnerTests;', 'PRODUCT_BUNDLE_IDENTIFIER = "$(APP_ID).RunnerTests";', s)
    s = re.sub(r'PRODUCT_BUNDLE_IDENTIFIER = (?!"\$\(APP_ID\))[^;]*;', 'PRODUCT_BUNDLE_IDENTIFIER = "$(APP_ID)";', s)
    if 'CODE_SIGN_ENTITLEMENTS' not in s:
        s = s.replace('PRODUCT_BUNDLE_IDENTIFIER = "$(APP_ID)";',
                      'CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;\n\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = "$(APP_ID)";')
    sounds = sorted(f for f in os.listdir(os.path.join(IOS, 'Runner', 'Sounds')) if f.endswith(('.wav', '.caf')))
    new = [snd for snd in sounds if f'path = Sounds/{snd};' not in s]
    if new:
        build_files, file_refs, group_children, res_children = [], [], [], []
        for snd in new:
            ref, bf = oid('ref' + snd), oid('bf' + snd)
            kind = 'audio.wav' if snd.endswith('.wav') else 'file'
            file_refs.append(f'\t\t{ref} /* {snd} */ = {{isa = PBXFileReference; lastKnownFileType = {kind}; name = {snd}; path = Sounds/{snd}; sourceTree = "<group>"; }};\n')
            build_files.append(f'\t\t{bf} /* {snd} in Resources */ = {{isa = PBXBuildFile; fileRef = {ref} /* {snd} */; }};\n')
            group_children.append(f'\t\t\t\t{ref} /* {snd} */,\n')
            res_children.append(f'\t\t\t\t{bf} /* {snd} in Resources */,\n')
        if 'Runner.entitlements */ = {isa = PBXFileReference' not in s:
            ent = oid('entitlements')
            file_refs.append(f'\t\t{ent} /* Runner.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = Runner.entitlements; sourceTree = "<group>"; }};\n')
            group_children.append(f'\t\t\t\t{ent} /* Runner.entitlements */,\n')
        s = s.replace('/* Begin PBXBuildFile section */\n', '/* Begin PBXBuildFile section */\n' + ''.join(build_files), 1)
        s = s.replace('/* Begin PBXFileReference section */\n', '/* Begin PBXFileReference section */\n' + ''.join(file_refs), 1)
        # Runner group children
        m = re.search(r'/\* Runner \*/ = \{\s*isa = PBXGroup;\s*children = \(\n', s)
        assert m, 'Runner group not found'
        s = s[:m.end()] + ''.join(group_children) + s[m.end():]
        # Runner resources phase
        m = re.search(r'/\* Resources \*/ = \{\s*isa = PBXResourcesBuildPhase;\s*buildActionMask = \d+;\s*files = \(\n', s)
        assert m, 'Resources phase not found'
        s = s[:m.end()] + ''.join(res_children) + s[m.end():]
    open(path, 'w', encoding='utf-8').write(s)


if __name__ == '__main__':
    info_plist()
    xcconfigs()
    pbxproj()
    print('ios configured')
