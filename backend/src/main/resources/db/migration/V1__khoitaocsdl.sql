CREATE TABLE vaitro (
    mavaitro BIGSERIAL PRIMARY KEY,
    tenvaitro VARCHAR(50) NOT NULL UNIQUE,
    mota TEXT
);

CREATE TABLE nguoidung (
    manguoidung BIGSERIAL PRIMARY KEY,
    hovaten VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    matkhau VARCHAR(255) NOT NULL,
    sodienthoai VARCHAR(20),
    mavaitro BIGINT NOT NULL REFERENCES vaitro(mavaitro),
    trangthai VARCHAR(30) NOT NULL DEFAULT 'hoatdong',
    ngaytao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ngaycapnhat TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE congty (
    macongty BIGSERIAL PRIMARY KEY,
    manguoidung BIGINT NOT NULL REFERENCES nguoidung(manguoidung),
    tencongty VARCHAR(200) NOT NULL,
    masothue VARCHAR(50),
    quymo VARCHAR(100),
    diachi VARCHAR(255),
    thanhpho VARCHAR(100),
    trangweb VARCHAR(255),
    logo VARCHAR(500),
    gioithieu TEXT,
    trangthai VARCHAR(30) NOT NULL DEFAULT 'choduyet',
    ngaytao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ngaycapnhat TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE vieclam (
    mavieclam BIGSERIAL PRIMARY KEY,
    macongty BIGINT NOT NULL REFERENCES congty(macongty),
    manguoidang BIGINT NOT NULL REFERENCES nguoidung(manguoidung),
    tieude VARCHAR(255) NOT NULL,
    mota TEXT NOT NULL,
    yeucau TEXT,
    quyenloi TEXT,
    luongtoithieu BIGINT NOT NULL DEFAULT 0,
    luongtoida BIGINT NOT NULL DEFAULT 0,
    diadiem VARCHAR(100) NOT NULL,
    capbac VARCHAR(50) NOT NULL,
    hinhthuclamviec VARCHAR(50) NOT NULL,
    soluongtuyen INTEGER NOT NULL DEFAULT 1,
    hannop DATE,
    trangthai VARCHAR(30) NOT NULL DEFAULT 'choduyet',
    ngaytao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ngaycapnhat TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT rbluonghople CHECK (luongtoithieu >= 0 AND luongtoithieu <= luongtoida)
);

CREATE TABLE kynang (
    makynang BIGSERIAL PRIMARY KEY,
    tenkynang VARCHAR(100) NOT NULL UNIQUE,
    nhomkynang VARCHAR(100),
    ngaytao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE vieclamkynang (
    mavieclam BIGINT NOT NULL REFERENCES vieclam(mavieclam) ON DELETE CASCADE,
    makynang BIGINT NOT NULL REFERENCES kynang(makynang) ON DELETE CASCADE,
    PRIMARY KEY (mavieclam, makynang)
);

CREATE TABLE hosocv (
    mahosocv BIGSERIAL PRIMARY KEY,
    manguoidung BIGINT NOT NULL REFERENCES nguoidung(manguoidung) ON DELETE CASCADE,
    tieudecv VARCHAR(200) NOT NULL,
    duongdancv VARCHAR(500) NOT NULL,
    tomtat TEXT,
    kynangcanhan TEXT,
    kinhnghiem TEXT,
    macdinh BOOLEAN NOT NULL DEFAULT FALSE,
    ngaytao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE donungtuyen (
    madonungtuyen BIGSERIAL PRIMARY KEY,
    mavieclam BIGINT NOT NULL REFERENCES vieclam(mavieclam) ON DELETE CASCADE,
    manguoidung BIGINT NOT NULL REFERENCES nguoidung(manguoidung) ON DELETE CASCADE,
    mahosocv BIGINT REFERENCES hosocv(mahosocv) ON DELETE SET NULL,
    tieudecv VARCHAR(200) NOT NULL,
    duongdancv VARCHAR(500) NOT NULL,
    thugioithieu TEXT,
    trangthai VARCHAR(40) NOT NULL DEFAULT 'danop',
    ghichunhatuyendung TEXT,
    ngaytao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ngaycapnhat TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT rbduynhatdonungtuyen UNIQUE (mavieclam, manguoidung)
);

CREATE TABLE lichsutrangthai (
    malichsu BIGSERIAL PRIMARY KEY,
    madonungtuyen BIGINT NOT NULL REFERENCES donungtuyen(madonungtuyen) ON DELETE CASCADE,
    trangthaicu VARCHAR(40),
    trangthaimoi VARCHAR(40) NOT NULL,
    ghichu TEXT,
    nguoicapnhat BIGINT REFERENCES nguoidung(manguoidung),
    ngaytao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE lichphongvan (
    malichphongvan BIGSERIAL PRIMARY KEY,
    madonungtuyen BIGINT NOT NULL REFERENCES donungtuyen(madonungtuyen) ON DELETE CASCADE,
    thoigian TIMESTAMP NOT NULL,
    diadiem VARCHAR(255),
    hinhthuc VARCHAR(50) NOT NULL DEFAULT 'tructuyen',
    duongdanphonghop VARCHAR(500),
    ghichu TEXT,
    trangthai VARCHAR(30) NOT NULL DEFAULT 'dalenlich',
    ngaytao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE viecdaluu (
    manguoidung BIGINT NOT NULL REFERENCES nguoidung(manguoidung) ON DELETE CASCADE,
    mavieclam BIGINT NOT NULL REFERENCES vieclam(mavieclam) ON DELETE CASCADE,
    ngaytao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (manguoidung, mavieclam)
);

CREATE TABLE thongbao (
    mathongbao BIGSERIAL PRIMARY KEY,
    manguoidung BIGINT NOT NULL REFERENCES nguoidung(manguoidung) ON DELETE CASCADE,
    tieude VARCHAR(200) NOT NULL,
    noidung TEXT NOT NULL,
    loai VARCHAR(50) NOT NULL DEFAULT 'hethong',
    dadoc BOOLEAN NOT NULL DEFAULT FALSE,
    ngaytao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE sukienoutbox (
    masukien BIGSERIAL PRIMARY KEY,
    loaidoituong VARCHAR(50) NOT NULL DEFAULT 'vieclam',
    madoituong BIGINT NOT NULL,
    loaisukien VARCHAR(50) NOT NULL,
    dulieu TEXT,
    trangthai VARCHAR(30) NOT NULL DEFAULT 'choxuly',
    solanthulai INTEGER NOT NULL DEFAULT 0,
    thongbaoloi TEXT,
    ngaytao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ngayxuly TIMESTAMP
);

CREATE INDEX chimucnguoidungmavaitro ON nguoidung (mavaitro);
CREATE INDEX chimucnguoidungtrangthai ON nguoidung (trangthai);
CREATE INDEX chimucnguoidungngaytao ON nguoidung (ngaytao);

CREATE INDEX chimuccongtymanguoidung ON congty (manguoidung);
CREATE INDEX chimuccongtytrangthai ON congty (trangthai);
CREATE INDEX chimuccongtythanhpho ON congty (thanhpho);
CREATE INDEX chimuccongtyngaytao ON congty (ngaytao);

CREATE INDEX chimucvieclammacongty ON vieclam (macongty);
CREATE INDEX chimucvieclammanguoidang ON vieclam (manguoidang);
CREATE INDEX chimucvieclamtrangthai ON vieclam (trangthai);
CREATE INDEX chimucvieclamdiadiem ON vieclam (diadiem);
CREATE INDEX chimucvieclamcapbac ON vieclam (capbac);
CREATE INDEX chimucvieclamhinhthuclamviec ON vieclam (hinhthuclamviec);
CREATE INDEX chimucvieclamluong ON vieclam (luongtoithieu, luongtoida);
CREATE INDEX chimucvieclamngaytao ON vieclam (ngaytao);

CREATE INDEX chimucvieclamkynangmakynang ON vieclamkynang (makynang);
CREATE INDEX chimuchosocvmanguoidung ON hosocv (manguoidung);

CREATE INDEX chimucdonungtuyenmavieclam ON donungtuyen (mavieclam);
CREATE INDEX chimucdonungtuyenmanguoidung ON donungtuyen (manguoidung);
CREATE INDEX chimucdonungtuyenmahosocv ON donungtuyen (mahosocv);
CREATE INDEX chimucdonungtuyentrangthai ON donungtuyen (trangthai);
CREATE INDEX chimucdonungtuyenngaytao ON donungtuyen (ngaytao);

CREATE INDEX chimuclichsutrangthaimadon ON lichsutrangthai (madonungtuyen);
CREATE INDEX chimuclichsutrangthaingaytao ON lichsutrangthai (ngaytao);
CREATE INDEX chimuclichsutrangthainguoi ON lichsutrangthai (nguoicapnhat);

CREATE INDEX chimuclichphongvanmadon ON lichphongvan (madonungtuyen);
CREATE INDEX chimuclichphongvanthoigian ON lichphongvan (thoigian);
CREATE INDEX chimuclichphongvantrangthai ON lichphongvan (trangthai);

CREATE INDEX chimucviecdaluumavieclam ON viecdaluu (mavieclam);

CREATE INDEX chimucthongbaonguoidungdadoc ON thongbao (manguoidung, dadoc);
CREATE INDEX chimucthongbaongaytao ON thongbao (ngaytao);

CREATE INDEX chimucoutboxtrangthaingaytao ON sukienoutbox (trangthai, ngaytao);
CREATE INDEX chimucoutboxdoituong ON sukienoutbox (loaidoituong, madoituong);
