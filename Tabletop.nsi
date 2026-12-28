Unicode true
Name "Tabletop 1.2.0"
Icon "table.ico"
OutFile "Tabletop.exe"
RequestExecutionLevel user
SetCompressor zlib
SilentInstall silent
ShowInstDetails nevershow
Section
SetOutPath "$LOCALAPPDATA\TabletopArcade\App-1.2.0"
IfFileExists "$OUTDIR\ready.txt" +2
Goto repair
IfFileExists "$OUTDIR\credits.html" +2
Goto repair
IfFileExists "$OUTDIR\d3dcompiler_47.dll" +2
Goto repair
IfFileExists "$OUTDIR\ffmpeg.dll" +2
Goto repair
IfFileExists "$OUTDIR\icudtl.dat" +2
Goto repair
IfFileExists "$OUTDIR\index.html" +2
Goto repair
IfFileExists "$OUTDIR\libEGL.dll" +2
Goto repair
IfFileExists "$OUTDIR\libGLESv2.dll" +2
Goto repair
IfFileExists "$OUTDIR\locales\af.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\am.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\ar-XB.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\ar.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\bg.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\bn.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\ca.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\cs.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\da.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\de.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\el.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\en-GB.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\en-US.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\en-XA.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\es-419.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\es.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\et.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\fa.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\fi.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\fil.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\fr.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\gu.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\he.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\hi.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\hr.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\hu.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\id.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\it.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\ja.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\kn.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\ko.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\lt.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\lv.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\ml.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\mr.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\ms.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\nb.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\nl.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\pl.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\pt-BR.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\pt-PT.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\ro.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\ru.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\sk.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\sl.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\sr.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\sv.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\sw.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\ta.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\te.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\th.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\tr.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\uk.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\ur.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\vi.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\zh-CN.pak" +2
Goto repair
IfFileExists "$OUTDIR\locales\zh-TW.pak" +2
Goto repair
IfFileExists "$OUTDIR\node.dll" +2
Goto repair
IfFileExists "$OUTDIR\notification_helper.exe" +2
Goto repair
IfFileExists "$OUTDIR\nw.dll" +2
Goto repair
IfFileExists "$OUTDIR\nw.exe" +2
Goto repair
IfFileExists "$OUTDIR\nw_100_percent.pak" +2
Goto repair
IfFileExists "$OUTDIR\nw_200_percent.pak" +2
Goto repair
IfFileExists "$OUTDIR\nw_elf.dll" +2
Goto repair
IfFileExists "$OUTDIR\package.json" +2
Goto repair
IfFileExists "$OUTDIR\resources.pak" +2
Goto repair
IfFileExists "$OUTDIR\table.png" +2
Goto repair
IfFileExists "$OUTDIR\v8_context_snapshot.bin" +2
Goto repair
IfFileExists "$OUTDIR\vk_swiftshader.dll" +2
Goto repair
IfFileExists "$OUTDIR\vk_swiftshader_icd.json" +2
Goto repair
IfFileExists "$OUTDIR\vulkan-1.dll" +2
Goto repair
Goto run
repair:
ClearErrors
File /r "runtime\*.*"
IfErrors fail
FileOpen $0 "$OUTDIR\ready.txt" w
FileClose $0
run:
ClearErrors
Exec '"$OUTDIR\nw.exe"'
IfErrors fail
Quit
fail:
MessageBox MB_OK "Tabletop could not start. Check disk space and file access."
SectionEnd
