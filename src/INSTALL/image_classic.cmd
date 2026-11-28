echo off
set /p version=Enter Windows version (e.g. 11):
set /p feature=Enter Windows feature version (e.g. 24H2):
set /p language=Enter Windows language (e.g. DE, US, FR, ES):
set /p edition=Enter Windows edition (e.g. EE=Enterprise):
set imgparam=W%version%_%feature%_%language%_%edition%
echo Running img command with parameter: %imgparam%
Img -mp %imgparam%_x64_RECOVERY.zmg -x2 -x3 -x4
echo Transferred %imgparam%_x64_RECOVERY.zmg
Img -mp %imgparam%_x64_EFI.zmg -x1 -x3 -x4
echo Transferred %imgparam%_x64_EFI.zmg
Img -mp %imgparam%_x64_RESERVED.zmg -x1 -x2 -x4
echo Transferred %imgparam%_x64_RESERVED.zmg
Img -mp %imgparam%_x64_WINDOWS.zmg -x1 -x2 -x3
echo Transferred %imgparam%_x64_WINDOWS.zmg to Server
