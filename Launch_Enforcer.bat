@echo off
setlocal EnableDelayedExpansion
title PnL Enforcer Beta -- Launcher
cd /d "%~dp0"

:: 0. Fast-path launch when enforcer.py is already installed (skips console checks unless a pending update boot failed)
if exist "enforcer.py" if not exist ".enforcer_boot_pending.json" if /i not "%~1"=="--console" (
    for /f "delims=" %%i in ('where pythonw 2^>nul') do (
        echo "%%i" | find /i "WindowsApps\pythonw.exe" >nul
        if !errorlevel! neq 0 (
            start "" "%%i" enforcer.py
            exit /b 0
        )
    )
    set "FAST_PYW="
    for /d %%D in ("%LocalAppData%\Programs\Python\Python3*" "%LocalAppData%\Python\pythoncore-3*" "C:\Python3*" "C:\Program Files\Python3*") do (
        if exist "%%~fD\pythonw.exe" set "FAST_PYW=%%~fD\pythonw.exe"
    )
    if defined FAST_PYW (
        start "" "!FAST_PYW!" enforcer.py
        exit /b 0
    )
)

echo ========================================================
echo          PnL ENFORCER BETA -- STARTUP CHECK
echo ========================================================

set "PY_CMD="

:: 1. Check if real Python is on PATH (ignoring the blank Windows Store stub)
for /f "delims=" %%i in ('where python 2^>nul') do (
    echo "%%i" | find /i "WindowsApps\python.exe" >nul
    if !errorlevel! neq 0 (
        "%%i" --version >nul 2>&1
        if !errorlevel! equ 0 (
            if not defined PY_CMD set "PY_CMD=%%i"
        )
    )
)

:: 2. If not on PATH, auto-search standard Windows Python install folders
if not defined PY_CMD (
    for /d %%D in ("%LocalAppData%\Programs\Python\Python3*" "%LocalAppData%\Python\pythoncore-3*" "C:\Python3*" "C:\Program Files\Python3*") do (
        if exist "%%~fD\python.exe" (
            set "PY_CMD=%%~fD\python.exe"
        )
    )
)

:: 3. If still not found, prompt before installing Python 3.12 + PATH via Windows winget
if not defined PY_CMD (
    echo [NOTICE] Python was not found on your system.
    set "INSTALL_PY_ANS=Y"
    set /p "INSTALL_PY_ANS=Install Python 3.12 automatically via Windows winget? [Y/n]: "
    if /i "!INSTALL_PY_ANS!"=="N" exit /b 1
    if /i "!INSTALL_PY_ANS!"=="NO" exit /b 1
    echo Installing Python 3.12 and adding it to PATH...
    echo ^(If a Windows permission prompt appears, click Yes^)
    echo.
    winget install -e --id Python.Python.3.12 --accept-package-agreements --accept-source-agreements --override "/passive PrependPath=1 Include_test=0"
    
    for /d %%D in ("%LocalAppData%\Programs\Python\Python3*" "C:\Program Files\Python3*") do (
        if exist "%%~fD\python.exe" (
            set "PY_CMD=%%~fD\python.exe"
        )
    )
)

if not defined PY_CMD (
    echo [ERROR] Could not locate or auto-install Python!
    echo Please install Python 3.12 from https://www.python.org/downloads/
    echo and check the box "Add python.exe to PATH".
    pause
    exit /b
)

echo Using Python: "!PY_CMD!"
echo Checking required broker libraries (Schwab ^& Webull)...

"!PY_CMD!" -c "import PIL" >nul 2>&1
if !errorlevel! neq 0 (
    echo Installing Pillow UI renderer...
    "!PY_CMD!" -m pip install "pillow>=10.2.0"
)

"!PY_CMD!" -c "import schwab" >nul 2>&1
if !errorlevel! neq 0 (
    echo Installing schwab-py...
    "!PY_CMD!" -m pip install "schwab-py==1.5.1" "authlib==1.8.0" "httpx==0.28.1"
)

"!PY_CMD!" -c "import six, jmespath, requests, urllib3, certifi, cryptography, cachetools; from webull.core.client import ApiClient; from webull.trade.trade_client import TradeClient" >nul 2>&1
if !errorlevel! neq 0 (
    echo Installing Webull OpenAPI SDK and dependencies...
    "!PY_CMD!" -m pip install "six>=1.16.0" "jmespath>=1.0.1" "protobuf>=4.25.0" "paho-mqtt>=1.6.1" "requests>=2.31.0" "urllib3>=2.0.0" "certifi>=2024.2.2" "cryptography>=42.0.0" "cachetools>=5.3.0"
    "!PY_CMD!" -m pip install --no-deps --ignore-requires-python "webull-openapi-python-sdk==3.0.4"
)

:: 4. Bootstrap missing files if user only downloaded Launch_Enforcer.bat, validating enforcer.py syntax before writing
if not exist "enforcer.py" (
    echo Downloading PnL Enforcer Beta files...
    "!PY_CMD!" -c "import os, time, urllib.request; gh='https://raw.githubusercontent.com/DBCodez/pnl-enforcer-beta/main/'; gs='https://gist.githubusercontent.com/DBCodez/6442a3ab2767aeb5ba0b13940d012634/raw/'; t='?t='+str(int(time.time())); hdr={'User-Agent':'PnL-Enforcer-Updater'}; fns=('enforcer.py','README.md','CHANGELOG.md','LICENSE.txt','enforcer.ico'); wb='wb'; exec('def ok_py(b):\n try:\n  s=b.decode(\x27utf-8\x27)\n  return (\x27def data_loop\x27 in s) and bool(compile(s,\x27enforcer.py\x27,\x27exec\x27))\n except Exception:\n  return False\ndef dl(fn):\n for b in (gh, gs):\n  try:\n   d=urllib.request.urlopen(urllib.request.Request(b+fn+t, headers=hdr), timeout=10).read()\n   if d and (not fn==\x27enforcer.py\x27 or ok_py(d)) and (not fn==\x27CHANGELOG.md\x27 or b\x27<html\x27 not in d[:512].lower()):\n    return d\n  except Exception:\n   pass\ne_b=dl(\x27enforcer.py\x27)\nif e_b:\n open(\x27enforcer.py.tmp\x27,wb).write(e_b); os.replace(\x27enforcer.py.tmp\x27,\x27enforcer.py\x27)\n for fn in fns[1:]:\n  d=dl(fn)\n  if d:\n   open(fn,wb).write(d)')"
)
if not exist "enforcer.py" (
    echo [ERROR] Could not download or verify PnL Enforcer files ^(check internet / captive Wi-Fi portal and try again^).
    pause
    exit /b 1
)
:: 4a. Crash-safe update recovery: if a newly installed update failed before Pre-Flight opened, offer 1-click restore
if exist ".enforcer_boot_pending.json" if exist "enforcer.py.prev" "!PY_CMD!" -c "import ctypes, json, os, re, tempfile, time; bp='.enforcer_boot_pending.json'; pp='enforcer.py.prev'; ep='enforcer.py'; lp='Launch_Enforcer.bat'; in_tmp=os.path.abspath('.').lower().startswith(os.path.abspath(tempfile.gettempdir()).lower()); mtx=(os.environ.get('_ENFORCER_BAT_TEST_MUTEX','') if in_tmp else '') or 'Local\\PnLEnforcerBeta_SingleInstance_Mutex'; k32=ctypes.windll.kernel32; h=k32.CreateMutexW(None, False, mtx); busy=(k32.GetLastError()==183); (k32.CloseHandle(h) if h else None); d=json.load(open(bp,'r',encoding='utf-8')) if (not busy and os.path.isfile(bp)) else None; sup=bool(isinstance(d,dict) and d.get('suppress_bat_prompt')); age=(time.time()-float(d.get('installed_at',0))) if (isinstance(d,dict) and not sup) else 0; pt=open(pp,'rb').read() if (d and not sup and age>=1.5 and os.path.isfile(pp)) else b''; ptxt=pt.decode('utf-8') if pt else ''; ok=bool(ptxt and ('def data_loop' in ptxt) and compile(ptxt,pp,'exec')); m=re.search(r'(?m)^APP_VERSION\s*=\s*.([0-9.]+).', ptxt) if ok else None; pv=(m.group(1) if m else str((d or {}).get('prev_version','previous'))); tv=str((d or {}).get('target_version','update')); msg='PnL Enforcer v'+tv+' did not finish starting on its last launch.\n\nRestore your previous working version (v'+pv+') now?\n\n(Your saved settings, tokens, and session baseline remain untouched.)'; tans=(os.environ.get('ENFORCER_TEST_RECOVERY_ANS','') if in_tmp else ''); ans=((int(tans) if tans else ctypes.windll.user32.MessageBoxW(0, msg, 'PnL Enforcer -- Startup Recovery', 0x00040034)) if ok else 0); bs=(d.get('bat_swap') if (ans==6 and isinstance(d,dict)) else None); bo=(open(lp,'rb').read() if (ans==6 and isinstance(bs,list) and os.path.isfile(lp)) else b''); b_x=[bo]; [b_x.__setitem__(0, b_x[0].replace(pr[0].encode('utf-8'), pr[1].encode('utf-8'))) for pr in (bs or []) if isinstance(pr,list) and len(pr)==2 and isinstance(pr[0],str) and isinstance(pr[1],str) and len(pr[0].encode('utf-8')) and len(pr[0].encode('utf-8'))==len(pr[1].encode('utf-8'))] if bo else None; bn=b_x[0]; (open(ep+'.tmp','wb').write(pt), os.replace(ep+'.tmp',ep), (open('CHANGELOG.md.tmp','wb').write(open('CHANGELOG.md.prev','rb').read()), os.replace('CHANGELOG.md.tmp','CHANGELOG.md')) if os.path.isfile('CHANGELOG.md.prev') else None, (open(lp+'.tmp','wb').write(bn), os.replace(lp+'.tmp',lp)) if (bo and (not bn==bo) and len(bn)==len(bo)) else None, (os.remove(bp) if os.path.exists(bp) else None), print('[RECOVERY] Restored PnL Enforcer v'+pv+'.')) if ans==6 else None; (d.__setitem__('suppress_bat_prompt',True), open(bp+'.tmp','w',encoding='utf-8').write(json.dumps(d,indent=2)), os.replace(bp+'.tmp',bp)) if (ans==7 and isinstance(d,dict)) else None; uh=os.path.expanduser('~'); cp1=os.path.join(uh,'.pnl_enforcer','enforcer_config.json'); cfgp=(cp1 if os.path.isfile(cp1) else os.path.join(uh,'enforcer_config.json')); cd=(json.load(open(cfgp,'r',encoding='utf-8')) if (ans==6 and os.path.isfile(cfgp)) else None); (cd.__setitem__('skipped_update_version',tv), open(cfgp+'.tmp','w',encoding='utf-8').write(json.dumps(cd,indent=4)), os.replace(cfgp+'.tmp',cfgp)) if isinstance(cd,dict) else None" 2>nul

findstr /c:"--check-update" enforcer.py >nul 2>&1
if !errorlevel! equ 0 (
    "!PY_CMD!" enforcer.py --check-update
) else (
    "!PY_CMD!" -c "import json, os, re, time, urllib.request; gh='https://raw.githubusercontent.com/DBCodez/pnl-enforcer-beta/main/'; gs='https://gist.githubusercontent.com/DBCodez/6442a3ab2767aeb5ba0b13940d012634/raw/'; t='?t='+str(int(time.time())); hdr={'User-Agent':'PnL-Enforcer-Updater'}; ef='enforcer.py'; et='enforcer.py.tmp'; yn=('y','yes'); dl_b=b'def data_loop'; rem=b''; pv=lambda s: tuple(int(x) for x in re.findall(r'\d+', s or '0')); ltxt=open(ef,'r',encoding='utf-8',errors='replace').read() if os.path.isfile(ef) else ''; lm=re.search(r'(?m)^APP_VERSION\s*=\s*.([0-9.]+).', ltxt); lv=lm.group(1) if lm else '0'; uh=os.path.expanduser('~'); cp1=os.path.join(uh,'.pnl_enforcer','enforcer_config.json'); cp=(cp1 if os.path.isfile(cp1) else os.path.join(uh,'enforcer_config.json')); cd=(json.load(open(cp,'r',encoding='utf-8')) if os.path.isfile(cp) else {}); go=bool(isinstance(cd,dict) and (cd.get('waiver_accepted') is True) and (cd.get('check_updates_opt_in_v1') is True) and (cd.get('check_updates_on_startup') is True) and (not os.path.exists('.git'))); srcs=((gh, gs) if go else ()); exec('for b in srcs:\n try:\n  cand=urllib.request.urlopen(urllib.request.Request(b+ef+t, headers=hdr), timeout=4).read()\n  cs=cand.decode(\x27utf-8\x27) if dl_b in cand else \x27\x27\n  if cs and compile(cs,ef,\x27exec\x27):\n   rem=cand\n   break\n except Exception:\n  pass'); txt=rem.decode('utf-8','replace') if rem else ''; m=re.search(r'(?m)^APP_VERSION\s*=\s*.([0-9.]+).', txt) if txt else None; v=m.group(1) if m else ''; is_new=bool(v and pv(v)>pv(lv)); ans=(input(f'\nNew version v{v} available. Download and install now? (Y/N): ').strip().lower() if is_new else ''); (open(et,'wb').write(rem), os.replace(et,ef), print(f'[SUCCESS] Updated to v{v}.')) if ans in yn and is_new else None" 2>nul
)

echo Launching PnL Enforcer...
if /i "%~1"=="--console" (
    "!PY_CMD!" enforcer.py --console
    if !errorlevel! neq 0 (
        echo.
        echo Application exited with an error. See messages above.
        pause
    )
    exit /b
)

set "PYW_CMD="
for %%F in ("!PY_CMD!") do (
    if exist "%%~dpFpythonw.exe" set "PYW_CMD=%%~dpFpythonw.exe"
)
if defined PYW_CMD (
    start "" "!PYW_CMD!" enforcer.py
) else (
    start "" "!PY_CMD!" enforcer.py
)
exit /b 0
