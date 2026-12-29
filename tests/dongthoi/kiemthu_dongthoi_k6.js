// =============================================================================
// Kiem thu truy cap dong thoi bang k6 (Chay qua Docker: grafana/k6)
// Kich ban 1: 50 request dong thoi nop cung 1 tin tuyen dung -> dung 1 thanh cong (200),
//             49 bi chan (409 Conflict) nho rbduynhatdonungtuyen & sp_nopdonungtuyen.
// Kich ban 2: Nhieu request HR dong thoi chot 'trungtuyen' cho tin con 1 chi tieu ->
//             dung 1 thanh cong (200), con lai bi chan (409) nho SELECT ... FOR UPDATE.
// =============================================================================
import http from 'k6/http';
import { check } from 'k6';
import { Counter } from 'k6/metrics';

const BASE_URL = __ENV.BASE_URL || 'http://host.docker.internal:8080';
const JOB_ID = Number(__ENV.JOB_ID || 2);
const CV_ID = Number(__ENV.CV_ID || 1);
const CANDIDATE_EMAIL = __ENV.CANDIDATE_EMAIL || 'ungvien@jobportal.vn';
const CANDIDATE_PASSWORD = __ENV.CANDIDATE_PASSWORD || 'Password@123';

const HR_EMAIL = __ENV.HR_EMAIL || 'hrfpt@jobportal.vn';
const HR_PASSWORD = __ENV.HR_PASSWORD || 'Password@123';
const TARGET_APPLICATIONS = (__ENV.TARGET_APPLICATIONS || '')
  .split(',')
  .map((s) => Number(s.trim()))
  .filter((n) => n > 0);

const thanhCong200 = new Counter('ketqua_thanhcong_200');
const chanTrung409 = new Counter('ketqua_chantrung_409');

export const options = {
  scenarios: {
    nop_don_dong_thoi: {
      executor: 'shared-iterations',
      vus: 50,
      iterations: 50,
      maxDuration: '30s',
      exec: 'nopDonDongThoi',
    },
    ...(TARGET_APPLICATIONS.length > 0
      ? {
          chot_trung_tuyen_dong_thoi: {
            executor: 'per-vu-iterations',
            vus: TARGET_APPLICATIONS.length,
            iterations: 1,
            startTime: '5s',
            maxDuration: '30s',
            exec: 'chotTrungTuyenDongThoi',
          },
        }
      : {}),
  },
};

export function setup() {
  const loginRes = http.post(
    `${BASE_URL}/api/xacthuc/dangnhap`,
    JSON.stringify({ email: CANDIDATE_EMAIL, matkhau: CANDIDATE_PASSWORD }),
    { headers: { 'Content-Type': 'application/json' } }
  );
  const uvToken = loginRes.json('matoken');

  let hrToken = '';
  if (TARGET_APPLICATIONS.length > 0) {
    const hrRes = http.post(
      `${BASE_URL}/api/xacthuc/dangnhap`,
      JSON.stringify({ email: HR_EMAIL, matkhau: HR_PASSWORD }),
      { headers: { 'Content-Type': 'application/json' } }
    );
    hrToken = hrRes.json('matoken');
  }
  return { uvToken, hrToken };
}

export function nopDonDongThoi(data) {
  const res = http.post(
    `${BASE_URL}/api/ungvien/donungtuyen`,
    JSON.stringify({
      mavieclam: JOB_ID,
      mahosocv: CV_ID,
      thugioithieu: 'Kiem thu dong thoi k6',
    }),
    {
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${data.uvToken}`,
      },
    }
  );

  if (res.status === 200) {
    thanhCong200.add(1);
  } else if (res.status === 409) {
    chanTrung409.add(1);
  }

  check(res, {
    'Chi cho phep 200 hoac 409 Conflict': (r) => r.status === 200 || r.status === 409,
  });
}

export function chotTrungTuyenDongThoi(data) {
  const donId = TARGET_APPLICATIONS[__VU - 1];
  const res = http.patch(
    `${BASE_URL}/api/nhatuyendung/donungtuyen/${donId}/trangthai`,
    JSON.stringify({
      trangthai: 'trungtuyen',
      ghichu: `Chot dong thoi VU ${__VU}`,
    }),
    {
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${data.hrToken}`,
      },
    }
  );

  check(res, {
    'Chi 200 thanh cong hoac 409 vuot chi tieu': (r) => r.status === 200 || r.status === 409,
  });
}
