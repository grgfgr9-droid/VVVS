CREATE TABLE IF NOT EXISTS xl_hairpos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    x FLOAT,
    y FLOAT,
    z FLOAT,
    marker_type INT,
    marker_color_r INT DEFAULT 255,
    marker_color_g INT DEFAULT 255,
    marker_color_b INT DEFAULT 255,
    blip_name VARCHAR(64),
    blip_color INT,
    blip_scale FLOAT DEFAULT 0.8
);