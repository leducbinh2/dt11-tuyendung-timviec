"""Kiem thu truy cap dong thoi API DT11 bang Python da luong (khong can cai thu vien ngoai).

Chuc nang:
  1. Dang nhap ung vien lay JWT token.
  2. Ban N luong dong thoi (mac dinh 30) vao POST /api/ungvien/donungtuyen cho cung 1 viec lam.
  3. In bang thong ke ma HTTP: ky vong dung 1 request 200 OK va (N - 1) request 409 Conflict.
  4. Tuy chon --don-ids 101,102,... de ban dong thoi PATCH .../trangthai = trungtuyen phia HR.
"""

import argparse
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
import json
import threading
from urllib import error, request


def goi_json(url: str, method: str, payload: dict, token: str | None = None) -> tuple[int, str]:
    body = json.dumps(payload).encode("utf-8")
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    req = request.Request(url, data=body, headers=headers, method=method)
    try:
        with request.urlopen(req, timeout=15) as resp:
            return resp.status, resp.read().decode("utf-8", errors="replace")
    except error.HTTPError as exc:
        return exc.code, exc.read().decode("utf-8", errors="replace")
    except Exception as exc:
        return 0, str(exc)


def dang_nhap(base_url: str, email: str, matkhau: str) -> str:
    code, text = goi_json(
        f"{base_url}/api/xacthuc/dangnhap",
        "POST",
        {"email": email, "matkhau": matkhau},
    )
    if code != 200:
        raise RuntimeError(f"Dang nhap that bai ({email}) -> HTTP {code}: {text}")
    return json.loads(text)["matoken"]


def test_nop_don_dong_thoi(
    base_url: str,
    token: str,
    mavieclam: int,
    mahosocv: int,
    so_luong: int,
) -> None:
    barrier = threading.Barrier(so_luong)

    def gui_mot_lan(chi_so: int) -> tuple[int, str]:
        barrier.wait(timeout=10)
        return goi_json(
            f"{base_url}/api/ungvien/donungtuyen",
            "POST",
            {
                "mavieclam": mavieclam,
                "mahosocv": mahosocv,
                "thugioithieu": f"Test dong thoi luong #{chi_so}",
            },
            token=token,
        )

    with ThreadPoolExecutor(max_workers=so_luong) as pool:
        ket_qua = list(pool.map(gui_mot_lan, range(1, so_luong + 1)))

    thong_ke = Counter(code for code, _ in ket_qua)
    print(f"\n[Kich ban 1] Nop don dong thoi ({so_luong} luong cung luc, mavieclam={mavieclam}):")
    for ma, dem in sorted(thong_ke.items()):
        print(f"  - HTTP {ma}: {dem} request")


def test_chot_trung_tuyen_dong_thoi(
    base_url: str,
    hr_token: str,
    danh_sach_don: list[int],
) -> None:
    so_luong = len(danh_sach_don)
    barrier = threading.Barrier(so_luong)

    def gui_duyet(madon: int) -> tuple[int, int, str]:
        barrier.wait(timeout=10)
        code, body = goi_json(
            f"{base_url}/api/nhatuyendung/donungtuyen/{madon}/trangthai",
            "PATCH",
            {"trangthai": "trungtuyen", "ghichu": "Chot dong thoi"},
            token=hr_token,
        )
        return madon, code, body

    with ThreadPoolExecutor(max_workers=so_luong) as pool:
        ket_qua = list(pool.map(gui_duyet, danh_sach_don))

    thong_ke = Counter(code for _, code, _ in ket_qua)
    print(f"\n[Kich ban 2] HR chot trungtuyen dong thoi ({so_luong} don cung luc):")
    for madon, code, body in ket_qua:
        print(f"  - don #{madon} -> HTTP {code}: {body[:120]}")
    print("  Tong hop:", dict(sorted(thong_ke.items())))


def main() -> None:
    parser = argparse.ArgumentParser(description="Kiem thu dong thoi DT11Jobs")
    parser.add_argument("--base-url", default="http://localhost:8080")
    parser.add_argument("--email", default="ungvien@jobportal.vn")
    parser.add_argument("--password", default="Password@123")
    parser.add_argument("--job-id", type=int, default=2)
    parser.add_argument("--cv-id", type=int, default=1)
    parser.add_argument("--threads", type=int, default=30)
    parser.add_argument("--hr-email", default="hrfpt@jobportal.vn")
    parser.add_argument("--don-ids", default="", help="VD: 10,11 de test chot trung tuyen dong thoi")
    args = parser.parse_args()

    uv_token = dang_nhap(args.base_url, args.email, args.password)
    test_nop_don_dong_thoi(args.base_url, uv_token, args.job_id, args.cv_id, args.threads)

    if args.don_ids.strip():
        ds_don = [int(x.strip()) for x in args.don_ids.split(",") if x.strip()]
        hr_token = dang_nhap(args.base_url, args.hr_email, args.password)
        test_chot_trung_tuyen_dong_thoi(args.base_url, hr_token, ds_don)


if __name__ == "__main__":
    main()
