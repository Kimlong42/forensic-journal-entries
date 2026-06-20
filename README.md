# Forensic Accounting — Phát hiện bất thường trên Journal Entry (SAP-ERP)

Pipeline phân tích kiểm toán **end-to-end** trên bộ dữ liệu bút toán mô phỏng hệ SAP-ERP: từ kiểm tra chất lượng dữ liệu, phát hiện bất thường bằng nhiều phương pháp, tới đóng gói kết quả vào một **data mart kiểm toán** (SQLite có ràng buộc) kèm **data lineage**.

> Dự án thực hành nối Module 2 (Machine Learning) và Module 4 (Data Governance) của chương trình Business Analytics.

## Dữ liệu

Bộ **Schreyer journal-entry dataset**, lấy từ repo nguồn [`GitiHubi/deepAI`](https://github.com/GitiHubi/deepAI) (lab cho NVIDIA GTC 2018, *Detection of Accounting Anomalies using Deep Autoencoder Neural Networks*).

- 533,009 bút toán; nhãn `regular` (532,909), `global` (70), `local` (30).
- **Global anomaly**: số tiền cực lớn (~92 triệu) + mọi thuộc tính dùng giá trị hiếm → dễ thấy.
- **Local anomaly**: số tiền bình thường (~911K), mỗi thuộc tính *riêng lẻ đều phổ biến*, nhưng *tổ hợp* (đặc biệt `KTOSL×PRCTR`, `PRCTR×HKONT`) chỉ xuất hiện 1 lần → ẩn, rất khó bắt.

Dữ liệu **không** được commit (kích thước lớn, có thể tải lại từ nguồn). Xem phần Cài đặt.

## Kết quả chính

| Phương pháp | Bắt `global` | Bắt `local` | Vai trò |
|---|:---:|:---:|---|
| Benford's Law | ✅ (chữ số đầu = 9) | ❌ | Sàng bất thường độ lớn |
| Isolation Forest | 68/70 | ❌ | Lưới thống kê rộng |
| Autoencoder (PyTorch) | 70/70 | ❌ | Học phân phối biên |
| SoD combo-check | 70/70 | ✅ 30/30 | Kiểm soát tổ hợp/quan hệ |
| **Ensemble** | **70/70** | **30/30** | **Kiểm soát xếp lớp** |

**Bài học:** không một phương pháp đơn lẻ nào bắt được cả hai loại bất thường — `global` (độ lớn) và `local` (tổ hợp) sống ở hai không gian đặc trưng khác nhau. Ngay cả autoencoder chuẩn cũng "mù" với bất thường tổ hợp. Kiểm soát phải **xếp lớp**.

## Nội dung

| File | Mô tả |
|---|---|
| `forensic_journal_entries.ipynb` | Profiling → Data Quality → Benford → Isolation Forest → Autoencoder → SoD → Ensemble |
| `forensic_lineage_sqlite.ipynb` | Data lineage + nạp kết quả vào SQLite có ràng buộc (PK/FK/CHECK/UNIQUE) |
| `scripts/download_data.sh` | Tải dữ liệu từ repo nguồn |

## Cài đặt & chạy

```bash
# 1. Tải dữ liệu (vào ./data/)
bash scripts/download_data.sh

# 2a. Conda / Miniforge
conda env create -f environment.yml
conda activate forensic

# 2b. hoặc pip
pip install -r requirements.txt

# 3. Chạy
jupyter lab
```

Mở `forensic_journal_entries.ipynb` chạy trước, rồi `forensic_lineage_sqlite.ipynb`. Notebook thứ hai sinh ra `audit_mart.db` (không commit) — mở bằng [DB Browser for SQLite](https://sqlitebrowser.org/) để xem mart.

## Ghi chú kỹ thuật

- Ma trận one-hot ~1.3GB: hàm `build_onehot` cấp phát sẵn + `torch.from_numpy` zero-copy để không nhân đôi RAM.
- SQLite: **`PRAGMA foreign_keys = ON` phải bật cho mỗi connection** — mặc định SQLite không ép FK.
- `BELNR` được ép về chuỗi (mã định danh, không phải số đo lường).

## Credit

Dữ liệu: Marco Schreyer et al., repo [`GitiHubi/deepAI`](https://github.com/GitiHubi/deepAI). Dự án này dùng cho mục đích học tập.
