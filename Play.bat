@echo off
set "GODOT=C:\Users\Aryan\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe"
if exist "%GODOT%" (
    start "" "%GODOT%" --path "%~dp0."
) else (
    echo Open project.godot in Godot 4, then press F5.
    pause
)
