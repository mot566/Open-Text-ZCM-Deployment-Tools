echo off
echo --- 64 Bit Installation
rem ÷ffne das wimpe.wim-Image
dism /mount-wim /wimfile:C:\INSTALL\x64\WimFile\winpe.wim /index:1 /mountdir:C:\INSTALL\x64\WIMMOUNT
rem Kopiere die image.cmd-Datei ins System32-Verzeichnis
copy c:\INSTALL\image.cmd C:\INSTALL\x64\WIMMOUNT\Windows\System32\
rem copy c:\INSTALL\background.bmp C:\INSTALL\x64\WIMMOUNT\Windows\System32\
rem Schlieﬂe das wimpe.wim-Image
dism /unmount-wim /mountdir:C:\INSTALL\x64\WIMMOUNT /commit
rem Gib eine Erfolgsmeldung aus
echo Die Datei wurde erfolgreich kopiert und das Image geschlossen.
