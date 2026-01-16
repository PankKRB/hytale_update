@echo off
Title Build Hytale Installer EXE
echo ========================================================
echo        DANG CAI DAT THU VIEN BUILD EXE...
echo ========================================================
:: Dung "python -m pip" thay vi "pip" truc tiep de tranh loi launcher
python -m pip install pyinstaller pillow

echo.
echo ========================================================
echo        DANG BUILD FILE EXE...
echo ========================================================
echo.
:: Build lenh PyInstaller
:: --onefile: Gop tat ca vao 1 file exe
:: --windowed: Khong hien cua so console den
:: --add-data: Nhung file background vao trong exe
:: --icon: (Optional) Icon cho file exe
:: Dung "python -m PyInstaller" de dam bao dung dung version python
python -m PyInstaller --noconfirm --onefile --windowed --add-data "installer_bg.png;." install_vietnamese.py

echo.
echo ========================================================
echo        HOAN TAT!
echo ========================================================
echo File EXE da duoc tao trong thu muc 'dist'.
echo Ban hay vao thu muc 'dist' de lay file 'install_vietnamese.exe'.
echo.
pause
