# Set preliminary environment variables
ARG TMP_UTILS_PATH="C:\\tmp-utils" \
    TMP_FLUTTER_PATH="C:\\tmp-flutter" \
    TMP_MSVC_PATH="C:\\ProgramData\\Microsoft\\VisualStudio\\Packages" \
    MINGIT_PATH="C:\\git" \
    FLUTTER_ROOT="C:\\flutter" \
    PUB_CACHE="C:\\pubcache" \
    MSVC_PATH="C:\\buildtools" \
    PATH="C:\\git\\cmd;C:\\flutter\\bin;C:\\WINDOWS\\system32;C:\\WINDOWS;C:\\WINDOWS\\System32\\Wbem;C:\\WINDOWS\\System32\\WindowsPowerShell\\v1.0;C:\\WINDOWS\\System32\\OpenSSH"

FROM mcr.microsoft.com/windows/servercore:ltsc2025-amd64 AS base

USER ContainerAdministrator
WORKDIR "C:\\"
ARG PATH TMP_UTILS_PATH MINGIT_PATH
ENV PATH=$PATH TMP_UTILS_PATH=$TMP_UTILS_PATH MINGIT_PATH=$MINGIT_PATH

RUN --mount=type=cache,id=tmp-utils,target=$TMP_UTILS_PATH \
    # Install Git
    curl -L "https://github.com/git-for-windows/git/releases/download/v2.53.0.windows.3/MinGit-2.53.0.3-64-bit.zip" --skip-existing -o "%TMP_UTILS_PATH%\git.zip" \
    && mkdir "%MINGIT_PATH%" \
    && tar -xf "%TMP_UTILS_PATH%\git.zip" -C "%MINGIT_PATH%" \
    # Allow NTFS symlinks and Git long paths support needed for Flutter
    # Simply adds the Users group SID (*S-1-5-32-545) to the list of allowed SIDs to make symlinks
    && powershell -Command \
    "secedit /export /cfg security.inf; (Get-Content security.inf) -Replace '(SeCreateSymbolicLinkPrivilege\s*=\s*)(.*)', '$1$2,*S-1-5-32-545' | Out-File security.inf; \
     secedit /configure /db security.sdb /cfg security.inf /areas USER_RIGHTS /quiet; Remove-Item security.sdb, security.inf, security.jfm -ErrorAction SilentlyContinue; \
     New-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Control\FileSystem' -Name 'LongPathsEnabled' -Value 1 -PropertyType DWORD -Force" \
    && git config --system core.longpaths true

FROM base AS flutter

USER ContainerAdministrator
WORKDIR "C:\\"
ARG PATH TMP_FLUTTER_PATH FLUTTER_ROOT
ENV PATH=$PATH TMP_FLUTTER_PATH=$TMP_FLUTTER_PATH FLUTTER_ROOT=$FLUTTER_ROOT

RUN --mount=type=cache,id=tmp-flutter,target=$TMP_FLUTTER_PATH \
    # Install Flutter
    curl -L "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.35.7-stable.zip" --skip-existing -o "%TMP_FLUTTER_PATH%\flutter.zip" \
    && tar -xf "%TMP_FLUTTER_PATH%\flutter.zip" -C "C:\\"

FROM base AS msvc

USER ContainerAdministrator
WORKDIR "C:\\"
ARG PATH TMP_MSVC_PATH TMP_UTILS_PATH MSVC_PATH
ENV PATH=$PATH TMP_MSVC_PATH=$TMP_MSVC_PATH TMP_UTILS_PATH=$TMP_UTILS_PATH MSVC_PATH=$MSVC_PATH

RUN --mount=type=cache,id=tmp-msvc,target=$TMP_MSVC_PATH --mount=type=cache,id=tmp-utils,target=$TMP_UTILS_PATH \
    # Install MSVC
    curl -L "https://aka.ms/vs/17/release/vs_buildtools.exe" --skip-existing -o "%TMP_UTILS_PATH%\vs_buildtools.exe" \
    && powershell -Command \
    # "if (Test-Path $env:TMP_MSVC_PATH\_Instances) { Remove-Item -Path $env:TMP_MSVC_PATH\_Instances -Recurse -Force }; \
    "Start-Process -FilePath $env:TMP_UTILS_PATH\vs_buildtools.exe -ArgumentList \
    \"--quiet --wait --norestart --installPath $env:MSVC_PATH --includeRecommended\", \
    \"--add Microsoft.VisualStudio.Workload.VCTools --add Microsoft.VisualStudio.Component.VC.ATL\" -Wait -PassThru"

FROM msvc AS agent

USER ContainerAdministrator
WORKDIR "C:\\"
ARG PATH FLUTTER_ROOT PUB_CACHE MINGIT_PATH MSVC_PATH
ENV PATH=$PATH FLUTTER_ROOT=$FLUTTER_ROOT PUB_CACHE=$PUB_CACHE MINGIT_PATH=$MINGIT_PATH MSVC_PATH=$MSVC_PATH \
    MSVC_SCRIPT="$MSVC_PATH\\VC\\Auxiliary\\Build\\vcvars64.bat"

COPY --from=flutter $FLUTTER_ROOT $FLUTTER_ROOT
VOLUME $PUB_CACHE

RUN icacls "%FLUTTER_ROOT%" /grant Users:F /t /c

USER ContainerUser
WORKDIR "C:\User\ContainerUser"

# Get TLS certificates needed for Flutter
RUN curl -I -s -o NUL "https://pub.dev" \
    && git config --global --add safe.directory "%FLUTTER_ROOT%" \
    # Build Flutter tool
    && flutter --version
