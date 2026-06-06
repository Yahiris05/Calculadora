$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

cd "c:\Users\EliteBook\Documents\Practicas de la uni\calculadora"

Write-Host "Inicializando repositorio Git..."
git init

Write-Host "Agregando archivos..."
git add .

Write-Host "Creando el primer commit..."
git commit -m "Initial commit: Calculadora de porcentaje con diseño premium"
