# -*- mode: python ; coding: utf-8 -*-


a = Analysis(
    ['install_vietnamese.py'],
    pathex=[],
    binaries=[],
    datas=[('installer_bg.png', '.'), ('client.lang', '.'), ('meta.lang', '.'), ('server.lang', '.'), ('wordlists.lang', '.'), ('Splashscreen.png', '.'), ('Lexend-Bold.json', '.'), ('Lexend-Bold.png', '.'), ('NotoMono-Regular.json', '.'), ('NotoMono-Regular.png', '.'), ('NunitoSans-ExtraBold.json', '.'), ('NunitoSans-ExtraBold.png', '.'), ('NunitoSans-Medium.json', '.'), ('NunitoSans-Medium.png', '.')],
    hiddenimports=[],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    noarchive=False,
    optimize=0,
)
pyz = PYZ(a.pure)

exe = EXE(
    pyz,
    a.scripts,
    a.binaries,
    a.datas,
    [],
    name='HytaleVietnameseInstaller',
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=True,
    upx_exclude=[],
    runtime_tmpdir=None,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
)
