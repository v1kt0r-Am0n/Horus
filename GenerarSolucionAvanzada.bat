@echo off
setlocal

if "%~1"=="" (
    echo Error: Debes proporcionar el nombre de la solucion.
    echo Uso: GenerarSolucion.bat NombreDeTuSolucion
    exit /b 1
)

set SOL_NAME=%~1

echo ========================================================
echo Creando solucion Clean Architecture (DDD Avanzado): %SOL_NAME%
echo ========================================================

echo [1/5] Creando la solucion...
dotnet new sln -n %SOL_NAME%

echo [2/5] Creando proyectos de la solucion...
:: Core
dotnet new classlib -n %SOL_NAME%.Domain -o src/1.Core/%SOL_NAME%.Domain
dotnet new classlib -n %SOL_NAME%.Application -o src/1.Core/%SOL_NAME%.Application

:: Infrastructure (Dividida en Persistencia y Transversales)
dotnet new classlib -n %SOL_NAME%.Infrastructure.Persistence -o src/2.Infrastructure/%SOL_NAME%.Infrastructure.Persistence
dotnet new classlib -n %SOL_NAME%.Infrastructure.CrossCutting -o src/2.Infrastructure/%SOL_NAME%.Infrastructure.CrossCutting

:: Presentation
dotnet new webapi -n %SOL_NAME%.Web -o src/3.Presentation/%SOL_NAME%.Web
dotnet new console -n %SOL_NAME%.Console -o src/3.Presentation/%SOL_NAME%.Console

:: Tests
dotnet new xunit -n %SOL_NAME%.Domain.UnitTests -o tests/%SOL_NAME%.Domain.UnitTests
dotnet new xunit -n %SOL_NAME%.Application.UnitTests -o tests/%SOL_NAME%.Application.UnitTests
dotnet new xunit -n %SOL_NAME%.Infrastructure.IntegrationTests -o tests/%SOL_NAME%.Infrastructure.IntegrationTests
dotnet new xunit -n %SOL_NAME%.Web.IntegrationTests -o tests/%SOL_NAME%.Web.IntegrationTests

echo [3/5] Creando estructura de carpetas internas (DDD y Buenas Practicas)...
:: Domain Folders
mkdir src\1.Core\%SOL_NAME%.Domain\Entities
mkdir src\1.Core\%SOL_NAME%.Domain\ValueObjects
mkdir src\1.Core\%SOL_NAME%.Domain\Events
mkdir src\1.Core\%SOL_NAME%.Domain\Exceptions
mkdir src\1.Core\%SOL_NAME%.Domain\Interfaces

:: Application Folders
mkdir src\1.Core\%SOL_NAME%.Application\DTOs
mkdir src\1.Core\%SOL_NAME%.Application\Features
mkdir src\1.Core\%SOL_NAME%.Application\Interfaces
mkdir src\1.Core\%SOL_NAME%.Application\Mappings
mkdir src\1.Core\%SOL_NAME%.Application\Behaviors

:: Persistence Folders
mkdir src\2.Infrastructure\%SOL_NAME%.Infrastructure.Persistence\Contexts
mkdir src\2.Infrastructure\%SOL_NAME%.Infrastructure.Persistence\Configurations
mkdir src\2.Infrastructure\%SOL_NAME%.Infrastructure.Persistence\Repositories

:: CrossCutting Folders
mkdir src\2.Infrastructure\%SOL_NAME%.Infrastructure.CrossCutting\Logging
mkdir src\2.Infrastructure\%SOL_NAME%.Infrastructure.CrossCutting\Security
mkdir src\2.Infrastructure\%SOL_NAME%.Infrastructure.CrossCutting\Cryptography
mkdir src\2.Infrastructure\%SOL_NAME%.Infrastructure.CrossCutting\Services

echo [4/5] Agregando proyectos a la solucion...
dotnet sln add src/1.Core/%SOL_NAME%.Domain
dotnet sln add src/1.Core/%SOL_NAME%.Application
dotnet sln add src/2.Infrastructure/%SOL_NAME%.Infrastructure.Persistence
dotnet sln add src/2.Infrastructure/%SOL_NAME%.Infrastructure.CrossCutting
dotnet sln add src/3.Presentation/%SOL_NAME%.Web
dotnet sln add src/3.Presentation/%SOL_NAME%.Console
dotnet sln add tests/%SOL_NAME%.Domain.UnitTests
dotnet sln add tests/%SOL_NAME%.Application.UnitTests
dotnet sln add tests/%SOL_NAME%.Infrastructure.IntegrationTests
dotnet sln add tests/%SOL_NAME%.Web.IntegrationTests

echo [5/5] Configurando referencias entre proyectos...
:: Referencias Core
dotnet add src/1.Core/%SOL_NAME%.Application reference src/1.Core/%SOL_NAME%.Domain

:: Referencias Infrastructure
dotnet add src/2.Infrastructure/%SOL_NAME%.Infrastructure.Persistence reference src/1.Core/%SOL_NAME%.Application
dotnet add src/2.Infrastructure/%SOL_NAME%.Infrastructure.CrossCutting reference src/1.Core/%SOL_NAME%.Application

:: Referencias Presentation
dotnet add src/3.Presentation/%SOL_NAME%.Web reference src/1.Core/%SOL_NAME%.Application
dotnet add src/3.Presentation/%SOL_NAME%.Web reference src/2.Infrastructure/%SOL_NAME%.Infrastructure.Persistence
dotnet add src/3.Presentation/%SOL_NAME%.Web reference src/2.Infrastructure/%SOL_NAME%.Infrastructure.CrossCutting

dotnet add src/3.Presentation/%SOL_NAME%.Console reference src/1.Core/%SOL_NAME%.Application
dotnet add src/3.Presentation/%SOL_NAME%.Console reference src/2.Infrastructure/%SOL_NAME%.Infrastructure.Persistence
dotnet add src/3.Presentation/%SOL_NAME%.Console reference src/2.Infrastructure/%SOL_NAME%.Infrastructure.CrossCutting

:: Referencias Tests
dotnet add tests/%SOL_NAME%.Domain.UnitTests reference src/1.Core/%SOL_NAME%.Domain
dotnet add tests/%SOL_NAME%.Application.UnitTests reference src/1.Core/%SOL_NAME%.Application
dotnet add tests/%SOL_NAME%.Infrastructure.IntegrationTests reference src/2.Infrastructure/%SOL_NAME%.Infrastructure.Persistence
dotnet add tests/%SOL_NAME%.Infrastructure.IntegrationTests reference src/2.Infrastructure/%SOL_NAME%.Infrastructure.CrossCutting
dotnet add tests/%SOL_NAME%.Web.IntegrationTests reference src/3.Presentation/%SOL_NAME%.Web

:: Limpiar archivos generados por defecto
del /q src\1.Core\%SOL_NAME%.Domain\Class1.cs 2>nul
del /q src\1.Core\%SOL_NAME%.Application\Class1.cs 2>nul
del /q src\2.Infrastructure\%SOL_NAME%.Infrastructure.Persistence\Class1.cs 2>nul
del /q src\2.Infrastructure\%SOL_NAME%.Infrastructure.CrossCutting\Class1.cs 2>nul

echo ========================================================
echo Solucion %SOL_NAME% (Avanzada) generada con exito.
echo ========================================================
pause