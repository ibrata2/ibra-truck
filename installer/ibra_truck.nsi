; IBRA TRUCK — ملف التنصيب
Unicode true
!include "MUI2.nsh"

!define APPNAME "IBRA TRUCK"
!ifndef VERSION
  !define VERSION "0.1.0"
!endif
!define PUBLISHER "برمجة وتطوير إبراهيم الخزرجي - ibraprogram.netlify.app"
!define UNINSTKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\IBRA_TRUCK"

Name "${APPNAME}"
OutFile "..\build\IBRA_TRUCK_Setup_${VERSION}.exe"
InstallDir "$PROGRAMFILES64\IBRA TRUCK"
InstallDirRegKey HKLM "Software\IBRA_TRUCK" "InstallDir"
RequestExecutionLevel admin
SetCompressor /SOLID lzma
BrandingText "IBRA TRUCK ${VERSION} • برمجة وتطوير إبراهيم الخزرجي • ibraprogram.netlify.app"

!define MUI_ICON "icon.ico"
!define MUI_UNICON "icon.ico"
!define MUI_ABORTWARNING
!define MUI_FINISHPAGE_RUN "$INSTDIR\IBRA_TRUCK.exe"
!define MUI_FINISHPAGE_RUN_TEXT "شغّل IBRA TRUCK هسه"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "Arabic"
!insertmacro MUI_LANGUAGE "English"

VIProductVersion "${VERSION}.0"
VIAddVersionKey /LANG=${LANG_ENGLISH} "ProductName" "${APPNAME}"
VIAddVersionKey /LANG=${LANG_ENGLISH} "FileVersion" "${VERSION}"
VIAddVersionKey /LANG=${LANG_ENGLISH} "CompanyName" "${PUBLISHER}"
VIAddVersionKey /LANG=${LANG_ENGLISH} "FileDescription" "IBRA TRUCK Setup"

Section "Install"
  SetOutPath "$INSTDIR"
  File "..\build\IBRA_TRUCK.exe"
  File "icon.ico"
  File "..\README.md"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateDirectory "$SMPROGRAMS\IBRA TRUCK"
  CreateShortcut "$SMPROGRAMS\IBRA TRUCK\IBRA TRUCK.lnk" "$INSTDIR\IBRA_TRUCK.exe" "" "$INSTDIR\icon.ico"
  CreateShortcut "$SMPROGRAMS\IBRA TRUCK\إزالة IBRA TRUCK.lnk" "$INSTDIR\Uninstall.exe"
  CreateShortcut "$DESKTOP\IBRA TRUCK.lnk" "$INSTDIR\IBRA_TRUCK.exe" "" "$INSTDIR\icon.ico"
  WriteRegStr HKLM "Software\IBRA_TRUCK" "InstallDir" "$INSTDIR"
  WriteRegStr HKLM "${UNINSTKEY}" "DisplayName" "${APPNAME}"
  WriteRegStr HKLM "${UNINSTKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKLM "${UNINSTKEY}" "Publisher" "${PUBLISHER}"
  WriteRegStr HKLM "${UNINSTKEY}" "DisplayIcon" "$INSTDIR\icon.ico"
  WriteRegStr HKLM "${UNINSTKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegDWORD HKLM "${UNINSTKEY}" "NoModify" 1
  WriteRegDWORD HKLM "${UNINSTKEY}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  Delete "$INSTDIR\IBRA_TRUCK.exe"
  Delete "$INSTDIR\icon.ico"
  Delete "$INSTDIR\README.md"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  Delete "$DESKTOP\IBRA TRUCK.lnk"
  Delete "$SMPROGRAMS\IBRA TRUCK\IBRA TRUCK.lnk"
  Delete "$SMPROGRAMS\IBRA TRUCK\إزالة IBRA TRUCK.lnk"
  RMDir "$SMPROGRAMS\IBRA TRUCK"
  DeleteRegKey HKLM "${UNINSTKEY}"
  DeleteRegKey HKLM "Software\IBRA_TRUCK"
SectionEnd
