FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src

COPY ["carup-api.sln", "./"]
COPY ["src/Carup.Api/Carup.Api.csproj", "src/Carup.Api/"]
COPY ["src/Carup.Application/Carup.Application.csproj", "src/Carup.Application/"]
COPY ["src/Carup.Domain/Carup.Domain.csproj", "src/Carup.Domain/"]
COPY ["src/Carup.Infrastructure/Carup.Infrastructure.csproj", "src/Carup.Infrastructure/"]
COPY ["src/Carup.Shared/Carup.Shared.csproj", "src/Carup.Shared/"]
RUN dotnet restore "src/Carup.Api/Carup.Api.csproj"

COPY . .
RUN dotnet publish "src/Carup.Api/Carup.Api.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS final
WORKDIR /app
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080

COPY --from=build /app/publish .

ENTRYPOINT ["dotnet", "Carup.Api.dll"]
