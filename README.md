# CarUp

MVP full stack para conectar pessoas que querem alugar seus carros com motoristas de aplicativo que procuram um veiculo para trabalhar.

## Estrutura

- `carup-api.sln`: solucao .NET 9
- `src/Carup.Api`: API REST com Swagger, JWT e controllers
- `src/Carup.Application`: servicos de aplicacao e contratos do caso de uso
- `src/Carup.Domain`: entidades do dominio
- `src/Carup.Infrastructure`: EF Core, PostgreSQL, JWT, FIPE e imagem automatica
- `src/Carup.Shared`: contratos e configuracoes compartilhadas
- `database/init.sql`: schema manual + seed inicial
- `carup-app`: frontend Flutter Web consumindo a API real

## Backend com Docker

1. Suba PostgreSQL e API:

```bash
docker compose up -d --build
```

2. Acesse a API:

- Swagger: `http://localhost:8080/swagger`
- Health: `http://localhost:8080/health`

3. Para recriar o banco do zero com o seed:

```bash
docker compose down -v
docker compose up -d --build
```

O `init.sql` e executado automaticamente pelo container oficial do PostgreSQL em `docker-entrypoint-initdb.d`.

Se a maquina ja estiver usando `5432` ou `8080`, rode com override de portas:

```bash
CARUP_POSTGRES_PORT=5433 CARUP_API_PORT=8081 docker compose up -d --build
```

## Rodando o backend sem Docker

1. Suba um PostgreSQL local e crie um banco `carup`.
2. Execute manualmente o script `database/init.sql`.
3. Ajuste a connection string em `src/Carup.Api/appsettings.Development.json` ou via variavel:

```bash
ConnectionStrings__DefaultConnection=Host=localhost;Port=5432;Database=carup;Username=carup;Password=carup123
```

4. Rode a API:

```bash
dotnet run --project src/Carup.Api/Carup.Api.csproj
```

## Flutter Web

Pre-requisito: Flutter SDK instalado com suporte a Web.

1. Entre na pasta do app:

```bash
cd carup-app
```

2. Baixe as dependencias:

```bash
flutter pub get
```

3. Rode no navegador apontando para a API local:

```bash
flutter run -d chrome --web-port 3000 --dart-define=CARUP_API_BASE_URL=http://localhost:8080
```

Se preferir build estatico:

```bash
flutter build web --dart-define=CARUP_API_BASE_URL=http://localhost:8080
```

## Login de teste

Senha para todos os usuarios seed: `Carup123!`

- `ana@carup.app`
- `paulo@carup.app`
- `marina@carup.app`

## Endpoints principais

- `POST /api/auth/register`
- `POST /api/auth/login`
- `GET /api/car-ads`
- `POST /api/car-ads`
- `GET /api/car-ads/{id}/image`
- `GET /api/driver-requests`
- `POST /api/driver-requests`
- `GET /api/fipe/brands`
- `GET /api/fipe/brands/{brandCode}/models`
- `GET /api/fipe/brands/{brandCode}/models/{modelCode}/years`

## Observacoes

- O backend usa Entity Framework Core sem migrations.
- O banco e inicializado apenas pelo `database/init.sql`.
- A foto do carro e salva em `bytea`.
- Se o usuario nao enviar imagem, o backend tenta buscar uma imagem generica do veiculo e cai para um placeholder SVG quando necessario.
- O `docker-compose.yml` esta pronto para uso em Linux/Contabo com API exposta na porta `8080`.
