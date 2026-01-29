@echo off
setlocal

REM Encuentra el disco de mayor tamaño utilizando wmic
for /f "tokens=1,2" %%a in ('wmic diskdrive get index,size /format:csv') do (
    if "%%a" neq "Node" (
        if "%%b" gtr "!LargestDiskSize!" (
            set "LargestDiskIndex=%%a"
            set "LargestDiskSize=%%b"
        )
    )
)

REM Generar el archivo diskpart.txt si el disco más grande tiene un tamaño superior a 64 GB (64000000000 bytes)

if %LargestDiskSize% GTR 64000000000 (
    echo SELECT DISK=%LargestDiskIndex% > X:\diskpart.txt
    echo CLEAN >> X:\diskpart.txt
    echo CONVERT GPT >> X:\diskpart.txt
    echo CREATE PARTITION EFI SIZE=100 >> X:\diskpart.txt
    echo FORMAT QUICK FS=FAT32 LABEL="System" >> X:\diskpart.txt
    echo CREATE PARTITION MSR SIZE=16 >> X:\diskpart.txt
    echo CREATE PARTITION PRIMARY >> X:\diskpart.txt
    echo SHRINK MINIMUM=800 >> X:\diskpart.txt
    echo FORMAT QUICK FS=NTFS LABEL="Windows" >> X:\diskpart.txt
    echo CREATE PARTITION PRIMARY >> X:\diskpart.txt
    echo FORMAT QUICK FS=NTFS LABEL="Recovery" >> X:\diskpart.txt
    echo SET ID="de94bba4-06d1-4d40-a16a-bfd50179d6ac" >> X:\diskpart.txt
    echo GPT ATTRIBUTES=0x8000000000000001 >> X:\diskpart.txt
) else (
    echo El disco es demasiado pequeño para la instalación.
    exit /b 1
)

endlocal
