DROP TABLE IF EXISTS vehicle_years;
DROP TABLE IF EXISTS vehicle_models;
DROP TABLE IF EXISTS vehicle_brands;
DROP TABLE IF EXISTS driver_requests;
DROP TABLE IF EXISTS car_ads;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id uuid PRIMARY KEY,
    name varchar(120) NOT NULL,
    email varchar(180) NOT NULL UNIQUE,
    password_hash varchar(512) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE car_ads (
    id uuid PRIMARY KEY,
    user_id uuid NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    brand varchar(80) NOT NULL,
    model varchar(120) NOT NULL,
    year varchar(30) NOT NULL,
    color varchar(60) NOT NULL,
    state varchar(2) NOT NULL,
    city varchar(120) NOT NULL,
    daily_price numeric(10, 2) NOT NULL CHECK (daily_price > 0),
    weekly_price numeric(10, 2) NOT NULL CHECK (weekly_price > 0),
    monthly_price numeric(10, 2) NOT NULL CHECK (monthly_price > 0),
    contract_description text NOT NULL,
    image_content bytea,
    image_content_type varchar(120),
    created_at timestamptz NOT NULL DEFAULT now(),
    is_active boolean NOT NULL DEFAULT true
);

CREATE TABLE driver_requests (
    id uuid PRIMARY KEY,
    user_id uuid NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    driver_name varchar(120) NOT NULL,
    state varchar(2) NOT NULL,
    city varchar(120) NOT NULL,
    accepted_vehicle_types varchar(250) NOT NULL,
    minimum_year integer NOT NULL CHECK (minimum_year >= 1990),
    accepted_daily_price numeric(10, 2) NOT NULL CHECK (accepted_daily_price > 0),
    accepted_weekly_price numeric(10, 2) NOT NULL CHECK (accepted_weekly_price > 0),
    accepted_monthly_price numeric(10, 2) NOT NULL CHECK (accepted_monthly_price > 0),
    notes text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    is_active boolean NOT NULL DEFAULT true
);

CREATE TABLE vehicle_brands (
    id uuid PRIMARY KEY,
    fipe_code varchar(50) NOT NULL,
    name varchar(150) NOT NULL,
    vehicle_type varchar(30) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_vehicle_brands UNIQUE (vehicle_type, fipe_code)
);

CREATE TABLE vehicle_models (
    id uuid PRIMARY KEY,
    vehicle_brand_id uuid NOT NULL REFERENCES vehicle_brands (id) ON DELETE CASCADE,
    fipe_code varchar(50) NOT NULL,
    name varchar(180) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_vehicle_models UNIQUE (vehicle_brand_id, fipe_code)
);

CREATE TABLE vehicle_years (
    id uuid PRIMARY KEY,
    vehicle_model_id uuid NOT NULL REFERENCES vehicle_models (id) ON DELETE CASCADE,
    fipe_code varchar(50) NOT NULL,
    name varchar(100) NOT NULL,
    numeric_year integer NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_vehicle_years UNIQUE (vehicle_model_id, fipe_code)
);

CREATE INDEX idx_users_email ON users (email);
CREATE INDEX idx_car_ads_is_active_created_at ON car_ads (is_active, created_at DESC);
CREATE INDEX idx_car_ads_state_city ON car_ads (state, city);
CREATE INDEX idx_car_ads_user_id ON car_ads (user_id);
CREATE INDEX idx_driver_requests_is_active_created_at ON driver_requests (is_active, created_at DESC);
CREATE INDEX idx_driver_requests_state_city ON driver_requests (state, city);
CREATE INDEX idx_driver_requests_user_id ON driver_requests (user_id);
CREATE INDEX idx_vehicle_brands_vehicle_type_name ON vehicle_brands (vehicle_type, name);

INSERT INTO users (id, name, email, password_hash, created_at) VALUES
    ('11111111-1111-1111-1111-111111111111', 'Ana Rodrigues', 'ana@carup.app', 'pbkdf2-sha256$100000$FffoguqUIZYxAO066b1ALg==$tAlcHoRttuKtePNH0iTBUmK8K6q4Ld/xeipg0G7K1Vg=', now() - interval '10 days'),
    ('22222222-2222-2222-2222-222222222222', 'Paulo Lima', 'paulo@carup.app', 'pbkdf2-sha256$100000$EjkC51pWrYQFYEbjoSBFfA==$rTp/DkkBjPbSeaAsoKrCJ3lID3aU6mXq/qY7x142dhk=', now() - interval '7 days'),
    ('33333333-3333-3333-3333-333333333333', 'Marina Costa', 'marina@carup.app', 'pbkdf2-sha256$100000$gV90QLLkgk1TUjQZhYA7Mg==$/C25Sh64IdRL526gdoSHxdEn63/tc+08VpgufaloP7Q=', now() - interval '3 days');

INSERT INTO vehicle_brands (id, fipe_code, name, vehicle_type, created_at) VALUES
    ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', '56', 'Toyota', 'cars', now()),
    ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2', '23', 'Chevrolet', 'cars', now()),
    ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa3', '48', 'Renault', 'cars', now());

INSERT INTO vehicle_models (id, vehicle_brand_id, fipe_code, name, created_at) VALUES
    ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbb1', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1', '5885', 'Corolla XEi 2.0 Flex', now()),
    ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbb2', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2', '8493', 'Onix Plus LT 1.0 Turbo', now()),
    ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbb3', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa3', '9146', 'Kwid Zen 1.0', now());

INSERT INTO vehicle_years (id, vehicle_model_id, fipe_code, name, numeric_year, created_at) VALUES
    ('cccccccc-cccc-cccc-cccc-ccccccccccc1', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbb1', '2021-1', '2021 Gasolina', 2021, now()),
    ('cccccccc-cccc-cccc-cccc-ccccccccccc2', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbb2', '2022-1', '2022 Gasolina', 2022, now()),
    ('cccccccc-cccc-cccc-cccc-ccccccccccc3', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbb3', '2023-1', '2023 Gasolina', 2023, now());

INSERT INTO car_ads (
    id, user_id, brand, model, year, color, state, city,
    daily_price, weekly_price, monthly_price, contract_description,
    image_content, image_content_type, created_at, is_active
) VALUES
    (
        '44444444-4444-4444-4444-444444444441',
        '11111111-1111-1111-1111-111111111111',
        'Toyota',
        'Corolla XEi 2.0 Flex',
        '2021',
        'Prata',
        'SP',
        'Sao Paulo',
        185.00,
        1120.00,
        4150.00,
        'Contrato simples, vistoria de entrega, seguro por conta do locatario e preferencia para motoristas com experiencia em app.',
        convert_to($svg$
            <svg xmlns="http://www.w3.org/2000/svg" width="1200" height="700" viewBox="0 0 1200 700">
              <defs><linearGradient id="bg1" x1="0%" y1="0%" x2="100%" y2="100%"><stop offset="0%" stop-color="#111827"/><stop offset="100%" stop-color="#2563eb"/></linearGradient></defs>
              <rect width="1200" height="700" fill="url(#bg1)"/>
              <rect x="120" y="470" width="430" height="92" rx="32" fill="#f8fafc" opacity="0.92"/>
              <rect x="205" y="390" width="250" height="100" rx="28" fill="#dbeafe" opacity="0.95"/>
              <circle cx="215" cy="585" r="58" fill="#0f172a"/><circle cx="470" cy="585" r="58" fill="#0f172a"/>
              <circle cx="215" cy="585" r="22" fill="#f8fafc"/><circle cx="470" cy="585" r="22" fill="#f8fafc"/>
              <text x="650" y="285" fill="#ffffff" font-size="58" font-family="Arial, Helvetica, sans-serif" font-weight="700">Toyota Corolla</text>
              <text x="650" y="348" fill="#dbeafe" font-size="34" font-family="Arial, Helvetica, sans-serif">2021 • Prata • Sao Paulo</text>
              <text x="650" y="430" fill="#fde68a" font-size="24" font-family="Arial, Helvetica, sans-serif">Imagem ilustrativa de seed do CarUp</text>
            </svg>
        $svg$, 'UTF8'),
        'image/svg+xml',
        now() - interval '2 days',
        true
    ),
    (
        '44444444-4444-4444-4444-444444444442',
        '22222222-2222-2222-2222-222222222222',
        'Chevrolet',
        'Onix Plus LT 1.0 Turbo',
        '2022',
        'Branco',
        'MG',
        'Belo Horizonte',
        165.00,
        990.00,
        3680.00,
        'Locacao com km livre para app, caucao negociavel e manutencao preventiva em dia.',
        convert_to($svg$
            <svg xmlns="http://www.w3.org/2000/svg" width="1200" height="700" viewBox="0 0 1200 700">
              <defs><linearGradient id="bg2" x1="0%" y1="0%" x2="100%" y2="100%"><stop offset="0%" stop-color="#052e16"/><stop offset="100%" stop-color="#0f766e"/></linearGradient></defs>
              <rect width="1200" height="700" fill="url(#bg2)"/>
              <rect x="130" y="460" width="420" height="96" rx="32" fill="#f8fafc" opacity="0.94"/>
              <rect x="205" y="382" width="255" height="98" rx="28" fill="#ccfbf1" opacity="0.95"/>
              <circle cx="220" cy="578" r="58" fill="#082f49"/><circle cx="468" cy="578" r="58" fill="#082f49"/>
              <circle cx="220" cy="578" r="22" fill="#f8fafc"/><circle cx="468" cy="578" r="22" fill="#f8fafc"/>
              <text x="650" y="285" fill="#ffffff" font-size="58" font-family="Arial, Helvetica, sans-serif" font-weight="700">Chevrolet Onix Plus</text>
              <text x="650" y="348" fill="#ccfbf1" font-size="34" font-family="Arial, Helvetica, sans-serif">2022 • Branco • Belo Horizonte</text>
              <text x="650" y="430" fill="#fef08a" font-size="24" font-family="Arial, Helvetica, sans-serif">Imagem ilustrativa de seed do CarUp</text>
            </svg>
        $svg$, 'UTF8'),
        'image/svg+xml',
        now() - interval '28 hours',
        true
    ),
    (
        '44444444-4444-4444-4444-444444444443',
        '33333333-3333-3333-3333-333333333333',
        'Renault',
        'Kwid Zen 1.0',
        '2023',
        'Preto',
        'PR',
        'Curitiba',
        145.00,
        880.00,
        3290.00,
        'Ideal para quem quer comecar em app, carro economico e retirada flexivel no centro da cidade.',
        convert_to($svg$
            <svg xmlns="http://www.w3.org/2000/svg" width="1200" height="700" viewBox="0 0 1200 700">
              <defs><linearGradient id="bg3" x1="0%" y1="0%" x2="100%" y2="100%"><stop offset="0%" stop-color="#3f0f46"/><stop offset="100%" stop-color="#9a3412"/></linearGradient></defs>
              <rect width="1200" height="700" fill="url(#bg3)"/>
              <rect x="125" y="462" width="420" height="95" rx="32" fill="#f8fafc" opacity="0.93"/>
              <rect x="205" y="385" width="250" height="98" rx="28" fill="#ffedd5" opacity="0.95"/>
              <circle cx="220" cy="580" r="58" fill="#1f2937"/><circle cx="465" cy="580" r="58" fill="#1f2937"/>
              <circle cx="220" cy="580" r="22" fill="#f8fafc"/><circle cx="465" cy="580" r="22" fill="#f8fafc"/>
              <text x="650" y="285" fill="#ffffff" font-size="58" font-family="Arial, Helvetica, sans-serif" font-weight="700">Renault Kwid</text>
              <text x="650" y="348" fill="#ffedd5" font-size="34" font-family="Arial, Helvetica, sans-serif">2023 • Preto • Curitiba</text>
              <text x="650" y="430" fill="#fde68a" font-size="24" font-family="Arial, Helvetica, sans-serif">Imagem ilustrativa de seed do CarUp</text>
            </svg>
        $svg$, 'UTF8'),
        'image/svg+xml',
        now() - interval '16 hours',
        true
    );

INSERT INTO driver_requests (
    id, user_id, driver_name, state, city, accepted_vehicle_types, minimum_year,
    accepted_daily_price, accepted_weekly_price, accepted_monthly_price,
    notes, created_at, is_active
) VALUES
    (
        '55555555-5555-5555-5555-555555555551',
        '22222222-2222-2222-2222-222222222222',
        'Rafael Nascimento',
        'SP',
        'Campinas',
        'Sedan, Hatch, Compacto',
        2019,
        170.00,
        1050.00,
        3900.00,
        'Procuro carro com documentacao em dia, preferencia por cambio automatico e retirada rapida.',
        now() - interval '18 hours',
        true
    ),
    (
        '55555555-5555-5555-5555-555555555552',
        '33333333-3333-3333-3333-333333333333',
        'Juliana Souza',
        'RJ',
        'Rio de Janeiro',
        'Sedan, SUV',
        2020,
        190.00,
        1180.00,
        4300.00,
        'Busco carro para rodar em app premium, de preferencia com ar e porta-malas bom.',
        now() - interval '12 hours',
        true
    ),
    (
        '55555555-5555-5555-5555-555555555553',
        '11111111-1111-1111-1111-111111111111',
        'Diego Martins',
        'BA',
        'Salvador',
        'Hatch, Compacto',
        2018,
        145.00,
        900.00,
        3300.00,
        'Quero um carro economico para longas jornadas e aceito negociar semanal ou mensal.',
        now() - interval '5 hours',
        true
    );
