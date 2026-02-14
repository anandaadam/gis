CREATE EXTENSION postgis;


SELECT PostGIS_Version();

SELECT * FROM pg_extension;

-- 1. Regions (Polygon)
CREATE TABLE regions (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    region_type VARCHAR(50),
    geom GEOMETRY(POLYGON, 4326) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Cities (Point)
CREATE TABLE cities (
    id SERIAL PRIMARY KEY,
    region_id INTEGER REFERENCES regions(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    population INTEGER,
    geom GEOMETRY(POINT, 4326) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Reports (Point Marker)
CREATE TABLE reports (
    id SERIAL PRIMARY KEY,
    city_id INTEGER REFERENCES cities(id) ON DELETE CASCADE,
    category VARCHAR(100),
    description TEXT,
    status VARCHAR(50),
    reported_at TIMESTAMP,
    geom GEOMETRY(POINT, 4326) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


INSERT INTO regions (name, region_type, geom)
VALUES (
    'Central Region',
    'district',
    ST_GeomFromText(
        'POLYGON((106.80 -6.20, 106.90 -6.20, 106.90 -6.30, 106.80 -6.30, 106.80 -6.20))',
        4326
    )
);


INSERT INTO cities (region_id, name, population, geom)
VALUES (
    1,
    'Metro City',
    500000,
    ST_SetSRID(ST_MakePoint(106.85, -6.25), 4326)
);

INSERT INTO reports (
    city_id,
    category,
    description,
    status,
    reported_at,
    geom
)
VALUES (
    1,
    'Infrastructure',
    'Road damage reported',
    'Open',
    NOW(),
    ST_SetSRID(ST_MakePoint(106.86, -6.26), 4326)
);

SELECT r.id, reg.name
FROM reports r
JOIN regions reg
ON ST_Within(r.geom, reg.geom);

SELECT *
FROM reports
WHERE ST_DWithin(
    geom::geography,
    ST_SetSRID(ST_MakePoint(106.85, -6.25), 4326)::geography,
    2000
);

SELECT reg.name, COUNT(r.id) AS total_reports
FROM regions reg
LEFT JOIN reports r
ON ST_Within(r.geom, reg.geom)
GROUP BY reg.name;




