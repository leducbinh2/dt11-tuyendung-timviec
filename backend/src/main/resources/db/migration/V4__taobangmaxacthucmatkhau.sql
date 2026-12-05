CREATE TABLE maxacthucmatkhau (
    mamaxacthuc BIGSERIAL PRIMARY KEY,
    manguoidung BIGINT NOT NULL REFERENCES nguoidung(manguoidung) ON DELETE CASCADE,
    maxacthuc VARCHAR(255) NOT NULL,
    thoigianhethan TIMESTAMP NOT NULL,
    dasudung BOOLEAN NOT NULL DEFAULT FALSE,
    solannhapsai INTEGER NOT NULL DEFAULT 0,
    ngaytao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX chimucmaxacthucnguoidung ON maxacthucmatkhau (manguoidung, dasudung, ngaytao);
