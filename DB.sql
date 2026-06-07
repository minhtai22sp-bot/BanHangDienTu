-- ============================================================
-- HỆ THỐNG THƯƠNG MẠI ĐIỆN TỬ - SQL SERVER
-- Bao gồm: Sản phẩm, Cấu hình linh hoạt, Đơn hàng,
--           Người dùng, Vận chuyển, Thanh toán
-- ============================================================
 
USE master;
GO
 
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'DienTuDB')
    DROP DATABASE DienTuDB;
GO
 
CREATE DATABASE DienTuDB
    COLLATE Vietnamese_CI_AS;
GO
 
USE DienTuDB;
GO
 
-- ============================================================
-- PHẦN 1: DANH MỤC & THƯƠNG HIỆU
-- ============================================================
 
CREATE TABLE DanhMuc (
    MaDanhMuc       INT IDENTITY(1,1) PRIMARY KEY,
    MaDanhMucCha    INT NULL,
    TenDanhMuc      NVARCHAR(150) NOT NULL,
    MoTa            NVARCHAR(500) NULL,
    HinhAnh         NVARCHAR(500) NULL,
    ThuTu           INT DEFAULT 0,
    TrangThai       BIT DEFAULT 1,
    NgayTao         DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_DanhMuc_Cha FOREIGN KEY (MaDanhMucCha)
        REFERENCES DanhMuc(MaDanhMuc)
);
GO
 
CREATE TABLE ThuongHieu (
    MaThuongHieu    INT IDENTITY(1,1) PRIMARY KEY,
    TenThuongHieu   NVARCHAR(150) NOT NULL,
    Logo            NVARCHAR(500) NULL,
    MoTa            NVARCHAR(500) NULL,
    Website         NVARCHAR(300) NULL,
    TrangThai       BIT DEFAULT 1,
    NgayTao         DATETIME DEFAULT GETDATE()
);
GO
 
-- ============================================================
-- PHẦN 2: HỆ THỐNG CẤU HÌNH LINH HOẠT THEO DANH MỤC + THƯƠNG HIỆU
-- ============================================================
-- Ví dụ:
--   DanhMuc "Điện thoại" + ThuongHieu "Apple"  → NhomCauHinh "Cấu hình iPhone"
--   DanhMuc "Laptop"     + ThuongHieu "MSI"    → NhomCauHinh "Cấu hình Gaming Laptop"
-- ============================================================
 
CREATE TABLE NhomCauHinh (
    MaNhom          INT IDENTITY(1,1) PRIMARY KEY,
    MaDanhMuc       INT NOT NULL,
    MaThuongHieu    INT NULL,           -- NULL = áp dụng cho mọi thương hiệu trong danh mục
    TenNhom         NVARCHAR(200) NOT NULL,
    MoTa            NVARCHAR(500) NULL,
    TrangThai       BIT DEFAULT 1,
    CONSTRAINT FK_NhomCauHinh_DanhMuc    FOREIGN KEY (MaDanhMuc)
        REFERENCES DanhMuc(MaDanhMuc),
    CONSTRAINT FK_NhomCauHinh_ThuongHieu FOREIGN KEY (MaThuongHieu)
        REFERENCES ThuongHieu(MaThuongHieu)
);
GO
 
CREATE TABLE TruongCauHinh (
    MaTruong        INT IDENTITY(1,1) PRIMARY KEY,
    MaNhom          INT NOT NULL,
    TenTruong       NVARCHAR(100) NOT NULL,  -- key nội bộ, ví dụ: 'trong_luong'
    NhanHien        NVARCHAR(150) NOT NULL,  -- nhãn hiển thị, ví dụ: N'Trọng lượng'
    KieuDuLieu      NVARCHAR(50)  NOT NULL   -- 'text' | 'number' | 'boolean' | 'select'
        CONSTRAINT CHK_KieuDuLieu CHECK (KieuDuLieu IN ('text','number','boolean','select')),
    DonVi           NVARCHAR(50)  NULL,      -- 'g', 'GB', 'inch', 'mAh', ...
    DanhSachChon    NVARCHAR(1000) NULL,     -- JSON array cho kiểu 'select', vd: '["4GB","8GB","16GB"]'
    ThuTu           INT DEFAULT 0,
    BatBuoc         BIT DEFAULT 0,
    TrangThai       BIT DEFAULT 1,
    CONSTRAINT FK_TruongCauHinh_Nhom FOREIGN KEY (MaNhom)
        REFERENCES NhomCauHinh(MaNhom)
);
GO
 
-- ============================================================
-- PHẦN 3: SẢN PHẨM
-- ============================================================
 
CREATE TABLE SanPham (
    MaSanPham       INT IDENTITY(1,1) PRIMARY KEY,
    MaDanhMuc       INT NOT NULL,
    MaThuongHieu    INT NOT NULL,
    TenSanPham      NVARCHAR(300) NOT NULL,
    MoTa            NVARCHAR(MAX) NULL,
    DuongDan        NVARCHAR(300) NOT NULL UNIQUE,   -- slug URL
    HinhAnh         NVARCHAR(500) NULL,              -- ảnh đại diện chính
    GiaBan          DECIMAL(18,0) NOT NULL DEFAULT 0,
    GiaKhuyenMai    DECIMAL(18,0) NULL,
    TonKho          INT DEFAULT 0,
    TrangThai       NVARCHAR(20) DEFAULT 'active'
        CONSTRAINT CHK_SanPham_TrangThai CHECK (TrangThai IN ('active','inactive','out_of_stock')),
    LuotXem         INT DEFAULT 0,
    NgayTao         DATETIME DEFAULT GETDATE(),
    NgayCapNhat     DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_SanPham_DanhMuc    FOREIGN KEY (MaDanhMuc)
        REFERENCES DanhMuc(MaDanhMuc),
    CONSTRAINT FK_SanPham_ThuongHieu FOREIGN KEY (MaThuongHieu)
        REFERENCES ThuongHieu(MaThuongHieu)
);
GO
 
-- Bảng lưu giá trị cấu hình thực tế của từng sản phẩm
CREATE TABLE CauHinhSanPham (
    MaCauHinh       INT IDENTITY(1,1) PRIMARY KEY,
    MaSanPham       INT NOT NULL,
    MaTruong        INT NOT NULL,
    GiaTri          NVARCHAR(500) NOT NULL,
    CONSTRAINT FK_CauHinh_SanPham FOREIGN KEY (MaSanPham)
        REFERENCES SanPham(MaSanPham) ON DELETE CASCADE,
    CONSTRAINT FK_CauHinh_Truong  FOREIGN KEY (MaTruong)
        REFERENCES TruongCauHinh(MaTruong),
    CONSTRAINT UQ_CauHinh UNIQUE (MaSanPham, MaTruong)
);
GO
 
CREATE TABLE HinhAnhSanPham (
    MaHinhAnh       INT IDENTITY(1,1) PRIMARY KEY,
    MaSanPham       INT NOT NULL,
    DuongDanAnh     NVARCHAR(500) NOT NULL,
    MoTaAnh         NVARCHAR(300) NULL,
    LaChinh         BIT DEFAULT 0,
    ThuTu           INT DEFAULT 0,
    CONSTRAINT FK_HinhAnh_SanPham FOREIGN KEY (MaSanPham)
        REFERENCES SanPham(MaSanPham) ON DELETE CASCADE
);
GO
 
CREATE TABLE BienTheSanPham (
    MaBienThe       INT IDENTITY(1,1) PRIMARY KEY,
    MaSanPham       INT NOT NULL,
    TenBienThe      NVARCHAR(200) NOT NULL,  -- ví dụ: 'iPhone 15 - 128GB - Đen'
    Gia             DECIMAL(18,0) NOT NULL,
    TonKho          INT DEFAULT 0,
    SKU             NVARCHAR(100) NOT NULL UNIQUE,
    HinhAnh         NVARCHAR(500) NULL,
    ThuocTinh       NVARCHAR(MAX) NULL,      -- JSON: {"mau":"Đen","dung_luong":"128GB"}
    TrangThai       BIT DEFAULT 1,
    CONSTRAINT FK_BienThe_SanPham FOREIGN KEY (MaSanPham)
        REFERENCES SanPham(MaSanPham) ON DELETE CASCADE
);
GO
 
-- ============================================================
-- PHẦN 4: NGƯỜI DÙNG
-- ============================================================
 
CREATE TABLE NguoiDung (
    MaNguoiDung     INT IDENTITY(1,1) PRIMARY KEY,
    HoTen           NVARCHAR(150) NOT NULL,
    Email           NVARCHAR(200) NOT NULL UNIQUE,
    SoDienThoai     NVARCHAR(20)  NULL,
    MatKhauHash     NVARCHAR(500) NOT NULL,
    VaiTro          NVARCHAR(20) DEFAULT 'customer'
        CONSTRAINT CHK_VaiTro CHECK (VaiTro IN ('customer','admin','staff')),
    TrangThai       NVARCHAR(20) DEFAULT 'active'
        CONSTRAINT CHK_NguoiDung_TrangThai CHECK (TrangThai IN ('active','inactive','banned')),
    NgayTao         DATETIME DEFAULT GETDATE(),
    NgayCapNhat     DATETIME DEFAULT GETDATE()
);
GO
 
CREATE TABLE DiaChiGiaoHang (
    MaDiaChi        INT IDENTITY(1,1) PRIMARY KEY,
    MaNguoiDung     INT NOT NULL,
    HoTenNguoiNhan  NVARCHAR(150) NOT NULL,
    SoDienThoai     NVARCHAR(20)  NOT NULL,
    DiaChi          NVARCHAR(300) NOT NULL,
    Tinh            NVARCHAR(100) NOT NULL,
    QuanHuyen       NVARCHAR(100) NOT NULL,
    PhuongXa        NVARCHAR(100) NOT NULL,
    LaMacDinh       BIT DEFAULT 0,
    CONSTRAINT FK_DiaChi_NguoiDung FOREIGN KEY (MaNguoiDung)
        REFERENCES NguoiDung(MaNguoiDung) ON DELETE CASCADE
);
GO
 
-- ============================================================
-- PHẦN 5: GIỎ HÀNG
-- ============================================================
 
CREATE TABLE GioHang (
    MaGioHang       INT IDENTITY(1,1) PRIMARY KEY,
    MaNguoiDung     INT NOT NULL UNIQUE,
    NgayCapNhat     DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_GioHang_NguoiDung FOREIGN KEY (MaNguoiDung)
        REFERENCES NguoiDung(MaNguoiDung) ON DELETE CASCADE
);
GO
 
CREATE TABLE GioHangChiTiet (
    MaChiTiet       INT IDENTITY(1,1) PRIMARY KEY,
    MaGioHang       INT NOT NULL,
    MaSanPham       INT NOT NULL,
    MaBienThe       INT NULL,
    SoLuong         INT NOT NULL DEFAULT 1
        CONSTRAINT CHK_SoLuong_Gio CHECK (SoLuong > 0),
    GiaTaiThoiDiem  DECIMAL(18,0) NULL,
    NgayThem        DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_GioHangCT_GioHang  FOREIGN KEY (MaGioHang)
        REFERENCES GioHang(MaGioHang) ON DELETE CASCADE,
    CONSTRAINT FK_GioHangCT_SanPham  FOREIGN KEY (MaSanPham)
        REFERENCES SanPham(MaSanPham),
    CONSTRAINT FK_GioHangCT_BienThe  FOREIGN KEY (MaBienThe)
        REFERENCES BienTheSanPham(MaBienThe)
);
GO
 
-- ============================================================
-- PHẦN 6: DANH SÁCH YÊU THÍCH
-- ============================================================
 
CREATE TABLE YeuThich (
    MaYeuThich      INT IDENTITY(1,1) PRIMARY KEY,
    MaNguoiDung     INT NOT NULL,
    MaSanPham       INT NOT NULL,
    NgayThem        DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_YeuThich_NguoiDung FOREIGN KEY (MaNguoiDung)
        REFERENCES NguoiDung(MaNguoiDung) ON DELETE CASCADE,
    CONSTRAINT FK_YeuThich_SanPham   FOREIGN KEY (MaSanPham)
        REFERENCES SanPham(MaSanPham),
    CONSTRAINT UQ_YeuThich UNIQUE (MaNguoiDung, MaSanPham)
);
GO
 
-- ============================================================
-- PHẦN 7: ĐÁNH GIÁ SẢN PHẨM
-- ============================================================
 
CREATE TABLE DanhGia (
    MaDanhGia       INT IDENTITY(1,1) PRIMARY KEY,
    MaSanPham       INT NOT NULL,
    MaNguoiDung     INT NOT NULL,
    DiemSo          TINYINT NOT NULL
        CONSTRAINT CHK_DiemSo CHECK (DiemSo BETWEEN 1 AND 5),
    NoiDung         NVARCHAR(2000) NULL,
    NgayDanhGia     DATETIME DEFAULT GETDATE(),
    DaDuyet         BIT DEFAULT 0,
    CONSTRAINT FK_DanhGia_SanPham    FOREIGN KEY (MaSanPham)
        REFERENCES SanPham(MaSanPham) ON DELETE CASCADE,
    CONSTRAINT FK_DanhGia_NguoiDung  FOREIGN KEY (MaNguoiDung)
        REFERENCES NguoiDung(MaNguoiDung),
    CONSTRAINT UQ_DanhGia UNIQUE (MaSanPham, MaNguoiDung)
);
GO
 
-- ============================================================
-- PHẦN 8: PHÍ VẬN CHUYỂN
-- ============================================================
 
CREATE TABLE DonViVanChuyen (
    MaDonVi         INT IDENTITY(1,1) PRIMARY KEY,
    TenDonVi        NVARCHAR(200) NOT NULL,
    MoTa            NVARCHAR(500) NULL,
    TrangThai       NVARCHAR(20) DEFAULT 'active'
        CONSTRAINT CHK_DonVi_TrangThai CHECK (TrangThai IN ('active','inactive'))
);
GO
 
CREATE TABLE PhiVanChuyen (
    MaPhiVC         INT IDENTITY(1,1) PRIMARY KEY,
    MaDonVi         INT NOT NULL,
    KhuVuc          NVARCHAR(100) NOT NULL,    -- ví dụ: 'Nội thành HN', 'Toàn quốc'
    PhiCoBan        DECIMAL(18,0) NOT NULL DEFAULT 0,
    MienPhiTu       DECIMAL(18,0) NULL,         -- miễn phí nếu đơn >= giá trị này
    ThoiGianDuKien  NVARCHAR(50)  NULL,         -- ví dụ: '2-3 ngày làm việc'
    CONSTRAINT FK_PhiVC_DonVi FOREIGN KEY (MaDonVi)
        REFERENCES DonViVanChuyen(MaDonVi)
);
GO
 
-- ============================================================
-- PHẦN 9: ĐƠN HÀNG
-- ============================================================
 
CREATE TABLE DonHang (
    MaDonHang           INT IDENTITY(1,1) PRIMARY KEY,
    MaNguoiDung         INT NOT NULL,
    MaDiaChi            INT NULL,               -- snapshot địa chỉ
    MaDonVi             INT NULL,
    MaVanDon            NVARCHAR(100) NULL,
    TongTienHang        DECIMAL(18,0) NOT NULL DEFAULT 0,
    PhiVanChuyen        DECIMAL(18,0) NOT NULL DEFAULT 0,
    GiamGia             DECIMAL(18,0) NOT NULL DEFAULT 0,
    TongTien            DECIMAL(18,0) NOT NULL DEFAULT 0,
    -- Snapshot địa chỉ giao hàng (lưu cứng để tránh mất khi địa chỉ bị xóa)
    HoTenNguoiNhan      NVARCHAR(150) NULL,
    SoDienThoaiNhan     NVARCHAR(20)  NULL,
    DiaChiGiao          NVARCHAR(500) NULL,
    TrangThai           NVARCHAR(30) DEFAULT 'cho_xac_nhan'
        CONSTRAINT CHK_DonHang_TrangThai CHECK (TrangThai IN (
            'cho_xac_nhan','da_xac_nhan','dang_chuan_bi',
            'dang_giao','da_giao','da_huy','hoan_tien')),
    TrangThaiThanhToan  NVARCHAR(20) DEFAULT 'chua_thanh_toan'
        CONSTRAINT CHK_ThanhToan_TrangThai CHECK (TrangThaiThanhToan IN (
            'chua_thanh_toan','dang_xu_ly','da_thanh_toan','that_bai','hoan_tien')),
    GhiChu              NVARCHAR(500) NULL,
    NgayDat             DATETIME DEFAULT GETDATE(),
    NgayGiaoDuKien      DATETIME NULL,
    NgayGiaoThucTe      DATETIME NULL,
    NgayCapNhat         DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_DonHang_NguoiDung FOREIGN KEY (MaNguoiDung)
        REFERENCES NguoiDung(MaNguoiDung),
    CONSTRAINT FK_DonHang_DonVi     FOREIGN KEY (MaDonVi)
        REFERENCES DonViVanChuyen(MaDonVi)
);
GO
 
CREATE TABLE ChiTietDonHang (
    MaChiTiet           INT IDENTITY(1,1) PRIMARY KEY,
    MaDonHang           INT NOT NULL,
    MaSanPham           INT NOT NULL,
    MaBienThe           INT NULL,
    TenSanPhamSnapshot  NVARCHAR(300) NOT NULL,  -- snapshot tên sản phẩm lúc đặt
    HinhAnhSnapshot     NVARCHAR(500) NULL,
    SoLuong             INT NOT NULL
        CONSTRAINT CHK_ChiTiet_SoLuong CHECK (SoLuong > 0),
    DonGia              DECIMAL(18,0) NOT NULL,
    ThanhTien           AS (SoLuong * DonGia) PERSISTED,
    CONSTRAINT FK_ChiTiet_DonHang  FOREIGN KEY (MaDonHang)
        REFERENCES DonHang(MaDonHang) ON DELETE CASCADE,
    CONSTRAINT FK_ChiTiet_SanPham  FOREIGN KEY (MaSanPham)
        REFERENCES SanPham(MaSanPham),
    CONSTRAINT FK_ChiTiet_BienThe  FOREIGN KEY (MaBienThe)
        REFERENCES BienTheSanPham(MaBienThe)
);
GO
 
-- ============================================================
-- PHẦN 10: THANH TOÁN
-- ============================================================
 
CREATE TABLE ThanhToan (
    MaThanhToan     INT IDENTITY(1,1) PRIMARY KEY,
    MaDonHang       INT NOT NULL,
    PhuongThuc      NVARCHAR(50) NOT NULL
        CONSTRAINT CHK_PhuongThuc CHECK (PhuongThuc IN (
            'cod','vnpay','momo','zalopay','banking','visa')),
    TrangThai       NVARCHAR(20) DEFAULT 'cho_xu_ly'
        CONSTRAINT CHK_TT_TrangThai CHECK (TrangThai IN (
            'cho_xu_ly','thanh_cong','that_bai','hoan_tien')),
    SoTien          DECIMAL(18,0) NOT NULL,
    MaGiaoDich      NVARCHAR(200) NULL,          -- mã giao dịch từ cổng thanh toán
    DuLieuPhanHoi   NVARCHAR(MAX) NULL,          -- JSON response từ cổng
    NgayThanhToan   DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_ThanhToan_DonHang FOREIGN KEY (MaDonHang)
        REFERENCES DonHang(MaDonHang)
);
GO
 
-- ============================================================
-- PHẦN 11: LỊCH SỬ VẬN CHUYỂN
-- ============================================================
 
CREATE TABLE LichSuVanChuyen (
    MaLichSu        INT IDENTITY(1,1) PRIMARY KEY,
    MaDonHang       INT NOT NULL,
    TrangThai       NVARCHAR(100) NOT NULL,
    MoTa            NVARCHAR(500) NULL,
    ViTri           NVARCHAR(300) NULL,
    ThoiGian        DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_LichSu_DonHang FOREIGN KEY (MaDonHang)
        REFERENCES DonHang(MaDonHang) ON DELETE CASCADE
);
GO
 
-- ============================================================
-- PHẦN 12: THÔNG BÁO
-- ============================================================
 
CREATE TABLE ThongBao (
    MaThongBao      INT IDENTITY(1,1) PRIMARY KEY,
    MaNguoiDung     INT NOT NULL,
    LoaiThongBao    NVARCHAR(50) NULL,           -- 'don_hang', 'khuyen_mai', 'he_thong'
    NoiDung         NVARCHAR(500) NOT NULL,
    DuongDanLink    NVARCHAR(300) NULL,
    DaDoc           BIT DEFAULT 0,
    NgayGui         DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_ThongBao_NguoiDung FOREIGN KEY (MaNguoiDung)
        REFERENCES NguoiDung(MaNguoiDung) ON DELETE CASCADE
);
GO
 
-- ============================================================
-- PHẦN 13: NHẬT KÝ HỆ THỐNG
-- ============================================================
 
CREATE TABLE NhatKy (
    MaLog           INT IDENTITY(1,1) PRIMARY KEY,
    MaNguoiDung     INT NULL,
    HanhDong        NVARCHAR(100) NOT NULL,      -- 'login', 'update_product', ...
    DoiTuong        NVARCHAR(100) NULL,          -- 'SanPham', 'DonHang', ...
    MaDoiTuong      INT NULL,
    NoiDung         NVARCHAR(MAX) NULL,          -- JSON chi tiết thay đổi
    DiaChiIP        NVARCHAR(50)  NULL,
    ThoiGian        DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_NhatKy_NguoiDung FOREIGN KEY (MaNguoiDung)
        REFERENCES NguoiDung(MaNguoiDung) ON SET NULL DELETE
);
GO
 
-- ============================================================
-- INDEX HIỆU NĂNG
-- ============================================================
 
CREATE INDEX IX_SanPham_DanhMuc    ON SanPham(MaDanhMuc);
CREATE INDEX IX_SanPham_ThuongHieu ON SanPham(MaThuongHieu);
CREATE INDEX IX_SanPham_TrangThai  ON SanPham(TrangThai);
CREATE INDEX IX_DonHang_NguoiDung  ON DonHang(MaNguoiDung);
CREATE INDEX IX_DonHang_TrangThai  ON DonHang(TrangThai);
CREATE INDEX IX_CauHinh_SanPham    ON CauHinhSanPham(MaSanPham);
CREATE INDEX IX_NhatKy_ThoiGian    ON NhatKy(ThoiGian);
CREATE INDEX IX_ThongBao_NguoiDung ON ThongBao(MaNguoiDung, DaDoc);
GO
 
-- ============================================================
-- DỮ LIỆU MẪU
-- ============================================================
 
-- Danh mục gốc
INSERT INTO DanhMuc (TenDanhMuc, MoTa, ThuTu) VALUES
(N'Điện thoại',   N'Điện thoại di động các loại',          1),
(N'Laptop',       N'Máy tính xách tay',                    2),
(N'Máy tính bảng',N'Tablet các hãng',                      3),
(N'Phụ kiện',     N'Ốp lưng, tai nghe, cáp sạc, ...',      4);
 
-- Danh mục con
INSERT INTO DanhMuc (MaDanhMucCha, TenDanhMuc, ThuTu) VALUES
(1, N'Điện thoại iPhone', 1),
(1, N'Điện thoại Android', 2),
(2, N'Laptop Gaming', 1),
(2, N'Laptop Văn phòng', 2);
 
-- Thương hiệu
INSERT INTO ThuongHieu (TenThuongHieu, MoTa, Website) VALUES
(N'Apple',   N'Thương hiệu công nghệ Mỹ', 'https://apple.com'),
(N'MSI',     N'Thương hiệu gaming Đài Loan', 'https://msi.com'),
(N'Samsung', N'Thương hiệu công nghệ Hàn Quốc', 'https://samsung.com'),
(N'ASUS',    N'Thương hiệu máy tính Đài Loan', 'https://asus.com'),
(N'Lenovo',  N'Thương hiệu máy tính Trung Quốc', 'https://lenovo.com');
 
-- ============================================================
-- NHÓM CẤU HÌNH
-- ============================================================
 
-- Điện thoại + Apple → cấu hình iPhone
INSERT INTO NhomCauHinh (MaDanhMuc, MaThuongHieu, TenNhom, MoTa) VALUES
(1, 1, N'Cấu hình iPhone', N'Áp dụng cho tất cả sản phẩm iPhone'),
-- Điện thoại + Samsung
(1, 3, N'Cấu hình Samsung', N'Áp dụng cho điện thoại Samsung'),
-- Laptop + MSI
(2, 2, N'Cấu hình Laptop Gaming MSI', N'Dành cho laptop gaming MSI'),
-- Laptop + ASUS
(2, 4, N'Cấu hình Laptop ASUS', N'Dành cho laptop ASUS'),
-- Laptop + Lenovo
(2, 5, N'Cấu hình Laptop Lenovo', N'Dành cho laptop Lenovo');
 
-- ============================================================
-- TRƯỜNG CẤU HÌNH
-- ============================================================
 
-- Nhóm 1: iPhone (MaNhom = 1)
INSERT INTO TruongCauHinh (MaNhom, TenTruong, NhanHien, KieuDuLieu, DonVi, ThuTu, BatBuoc) VALUES
(1, 'man_hinh',     N'Màn hình',           'text',   'inch', 1, 1),
(1, 'he_dieu_hanh', N'Hệ điều hành',       'text',   NULL,   2, 1),
(1, 'chip',         N'Chip xử lý',         'text',   NULL,   3, 1),
(1, 'ram',          N'RAM',                'select', 'GB',   4, 1),
(1, 'dung_luong',   N'Dung lượng',         'select', 'GB',   5, 1),
(1, 'camera_sau',   N'Camera sau',         'text',   'MP',   6, 0),
(1, 'camera_truoc', N'Camera trước',       'text',   'MP',   7, 0),
(1, 'pin',          N'Dung lượng pin',     'number', 'mAh',  8, 1),
(1, 'trong_luong',  N'Trọng lượng',        'number', 'g',    9, 1),
(1, 'khang_nuoc',   N'Kháng nước',         'text',   NULL,  10, 0),
(1, 'ket_noi',      N'Kết nối',            'text',   NULL,  11, 0),
(1, 'cong_sac',     N'Cổng sạc',           'text',   NULL,  12, 0);
 
-- Cập nhật DanhSachChon cho trường select (iPhone RAM)
UPDATE TruongCauHinh SET DanhSachChon = '["6GB","8GB"]'
WHERE MaNhom = 1 AND TenTruong = 'ram';
UPDATE TruongCauHinh SET DanhSachChon = '["128GB","256GB","512GB","1TB"]'
WHERE MaNhom = 1 AND TenTruong = 'dung_luong';
 
-- Nhóm 2: Samsung (MaNhom = 2)
INSERT INTO TruongCauHinh (MaNhom, TenTruong, NhanHien, KieuDuLieu, DonVi, ThuTu, BatBuoc) VALUES
(2, 'man_hinh',     N'Màn hình',           'text',   'inch', 1, 1),
(2, 'he_dieu_hanh', N'Hệ điều hành',       'text',   NULL,   2, 1),
(2, 'chip',         N'Chip xử lý',         'text',   NULL,   3, 1),
(2, 'ram',          N'RAM',                'select', 'GB',   4, 1),
(2, 'dung_luong',   N'Dung lượng',         'select', 'GB',   5, 1),
(2, 'camera_sau',   N'Camera sau',         'text',   'MP',   6, 0),
(2, 'pin',          N'Dung lượng pin',     'number', 'mAh',  7, 1),
(2, 'trong_luong',  N'Trọng lượng',        'number', 'g',    8, 1),
(2, 'ho_tro_5g',    N'Hỗ trợ 5G',         'boolean',NULL,   9, 0);
 
UPDATE TruongCauHinh SET DanhSachChon = '["8GB","12GB"]'
WHERE MaNhom = 2 AND TenTruong = 'ram';
UPDATE TruongCauHinh SET DanhSachChon = '["128GB","256GB"]'
WHERE MaNhom = 2 AND TenTruong = 'dung_luong';
 
-- Nhóm 3: Laptop Gaming MSI (MaNhom = 3)
INSERT INTO TruongCauHinh (MaNhom, TenTruong, NhanHien, KieuDuLieu, DonVi, ThuTu, BatBuoc) VALUES
(3, 'man_hinh',     N'Màn hình',           'text',   'inch',  1, 1),
(3, 'cpu',          N'CPU',                'text',   NULL,    2, 1),
(3, 'gpu',          N'Card đồ họa',        'text',   NULL,    3, 1),
(3, 'ram',          N'RAM',                'select', 'GB',    4, 1),
(3, 'ssd',          N'Ổ cứng SSD',         'select', 'GB',    5, 1),
(3, 'tdp',          N'TDP',                'number', 'W',     6, 0),
(3, 'tan_so_man',   N'Tần số màn hình',    'number', 'Hz',    7, 0),
(3, 'pin',          N'Pin',                'number', 'Wh',    8, 1),
(3, 'trong_luong',  N'Trọng lượng',        'number', 'kg',    9, 1),
(3, 'he_dieu_hanh', N'Hệ điều hành',       'text',   NULL,   10, 0),
(3, 'cong_ket_noi', N'Cổng kết nối',       'text',   NULL,   11, 0),
(3, 'lam_mat',      N'Hệ thống làm mát',   'text',   NULL,   12, 0);
 
UPDATE TruongCauHinh SET DanhSachChon = '["16GB","32GB","64GB"]'
WHERE MaNhom = 3 AND TenTruong = 'ram';
UPDATE TruongCauHinh SET DanhSachChon = '["512GB","1TB","2TB"]'
WHERE MaNhom = 3 AND TenTruong = 'ssd';
 
-- ============================================================
-- NGƯỜI DÙNG MẪU
-- ============================================================
 
INSERT INTO NguoiDung (HoTen, Email, SoDienThoai, MatKhauHash, VaiTro) VALUES
(N'Admin Hệ thống', 'admin@shop.vn', '0901000000',
    '$2a$12$hashed_admin_password', 'admin'),
(N'Nguyễn Văn An', 'van.an@gmail.com', '0901234567',
    '$2a$12$hashed_customer_1', 'customer'),
(N'Trần Thị Bình', 'thi.binh@gmail.com', '0912345678',
    '$2a$12$hashed_customer_2', 'customer');
 
INSERT INTO DiaChiGiaoHang (MaNguoiDung, HoTenNguoiNhan, SoDienThoai, DiaChi, Tinh, QuanHuyen, PhuongXa, LaMacDinh) VALUES
(2, N'Nguyễn Văn An', '0901234567', N'12 Lê Lợi', N'Đà Nẵng', N'Hải Châu', N'Hải Châu 1', 1),
(3, N'Trần Thị Bình', '0912345678', N'45 Trần Phú', N'Hà Nội', N'Hoàn Kiếm', N'Hàng Bài', 1);
 
-- ============================================================
-- ĐƠN VỊ VẬN CHUYỂN MẪU
-- ============================================================
 
INSERT INTO DonViVanChuyen (TenDonVi, MoTa) VALUES
(N'Giao hàng nhanh (GHN)', N'Giao hàng nhanh toàn quốc'),
(N'Giao hàng tiết kiệm (GHTK)', N'Giá rẻ, thời gian 3-5 ngày'),
(N'J&T Express', N'Giao hàng quốc tế và nội địa');
 
INSERT INTO PhiVanChuyen (MaDonVi, KhuVuc, PhiCoBan, MienPhiTu, ThoiGianDuKien) VALUES
(1, N'Nội thành HN & ĐN',   20000,  500000, N'1-2 ngày làm việc'),
(1, N'Toàn quốc',            35000,  700000, N'2-4 ngày làm việc'),
(2, N'Toàn quốc',            25000,  500000, N'3-5 ngày làm việc'),
(3, N'Toàn quốc',            30000,  600000, N'2-3 ngày làm việc');
 
-- ============================================================
-- SẢN PHẨM MẪU
-- ============================================================
 
INSERT INTO SanPham (MaDanhMuc, MaThuongHieu, TenSanPham, MoTa, DuongDan, GiaBan, GiaKhuyenMai, TonKho) VALUES
(1, 1, N'iPhone 15 Pro Max',
    N'iPhone 15 Pro Max với chip A17 Pro, camera 48MP, màn hình Super Retina XDR 6.7 inch.',
    'iphone-15-pro-max', 34990000, 32990000, 50),
 
(1, 3, N'Samsung Galaxy S24 Ultra',
    N'Flagship Android với bút S Pen, camera 200MP, chip Snapdragon 8 Gen 3.',
    'samsung-galaxy-s24-ultra', 29990000, 27990000, 30),
 
(2, 2, N'MSI Titan GT77 HX',
    N'Laptop gaming cao cấp với RTX 4090, Intel Core i9-13980HX, màn hình 4K 144Hz.',
    'msi-titan-gt77-hx', 89990000, NULL, 10);
 
-- ============================================================
-- CẤU HÌNH SẢN PHẨM MẪU
-- ============================================================
 
-- iPhone 15 Pro Max (MaSanPham = 1, MaNhom = 1)
INSERT INTO CauHinhSanPham (MaSanPham, MaTruong, GiaTri)
SELECT 1, MaTruong, GiaTri
FROM (VALUES
    ('man_hinh',     N'6.7 inch Super Retina XDR, 120Hz ProMotion'),
    ('he_dieu_hanh', N'iOS 17'),
    ('chip',         N'Apple A17 Pro'),
    ('ram',          N'8GB'),
    ('dung_luong',   N'256GB'),
    ('camera_sau',   N'48MP + 12MP + 12MP (3x Tetraprism)'),
    ('camera_truoc', N'12MP TrueDepth'),
    ('pin',          N'4422'),
    ('trong_luong',  N'221'),
    ('khang_nuoc',   N'IP68 – chống nước 6m/30 phút'),
    ('ket_noi',      N'5G, Wi-Fi 6E, Bluetooth 5.3, NFC'),
    ('cong_sac',     N'USB-C 3.0, MagSafe 27W')
) AS T(TenTruong, GiaTri)
JOIN TruongCauHinh TC ON TC.TenTruong = T.TenTruong AND TC.MaNhom = 1;
 
-- Samsung Galaxy S24 Ultra (MaSanPham = 2, MaNhom = 2)
INSERT INTO CauHinhSanPham (MaSanPham, MaTruong, GiaTri)
SELECT 2, MaTruong, GiaTri
FROM (VALUES
    ('man_hinh',     N'6.8 inch Dynamic AMOLED 2X, 120Hz'),
    ('he_dieu_hanh', N'Android 14, One UI 6.1'),
    ('chip',         N'Snapdragon 8 Gen 3'),
    ('ram',          N'12GB'),
    ('dung_luong',   N'256GB'),
    ('camera_sau',   N'200MP + 12MP + 50MP + 10MP'),
    ('pin',          N'5000'),
    ('trong_luong',  N'232'),
    ('ho_tro_5g',    N'true')
) AS T(TenTruong, GiaTri)
JOIN TruongCauHinh TC ON TC.TenTruong = T.TenTruong AND TC.MaNhom = 2;
 
-- MSI Titan GT77 HX (MaSanPham = 3, MaNhom = 3)
INSERT INTO CauHinhSanPham (MaSanPham, MaTruong, GiaTri)
SELECT 3, MaTruong, GiaTri
FROM (VALUES
    ('man_hinh',     N'17.3 inch UHD 4K IPS, 144Hz'),
    ('cpu',          N'Intel Core i9-13980HX'),
    ('gpu',          N'NVIDIA RTX 4090 16GB GDDR6X'),
    ('ram',          N'64GB'),
    ('ssd',          N'2TB NVMe PCIe 4.0'),
    ('tdp',          N'175'),
    ('tan_so_man',   N'144'),
    ('pin',          N'99.9'),
    ('trong_luong',  N'3.3'),
    ('he_dieu_hanh', N'Windows 11 Home'),
    ('cong_ket_noi', N'Thunderbolt 4, USB-A 3.2, HDMI 2.1, SD Card'),
    ('lam_mat',      N'Cooler Boost Titan 2 quạt 7 ống đồng')
) AS T(TenTruong, GiaTri)
JOIN TruongCauHinh TC ON TC.TenTruong = T.TenTruong AND TC.MaNhom = 3;
 
-- Biến thể sản phẩm
INSERT INTO BienTheSanPham (MaSanPham, TenBienThe, Gia, TonKho, SKU, ThuocTinh) VALUES
(1, N'iPhone 15 Pro Max 256GB Titan Đen',   32990000, 20, 'IP15PM-256-BLK',
    N'{"mau":"Titan Đen","dung_luong":"256GB"}'),
(1, N'iPhone 15 Pro Max 512GB Titan Trắng', 37990000, 15, 'IP15PM-512-WHT',
    N'{"mau":"Titan Trắng","dung_luong":"512GB"}'),
(1, N'iPhone 15 Pro Max 1TB Titan Xanh',    44990000, 10, 'IP15PM-1TB-BLU',
    N'{"mau":"Titan Xanh","dung_luong":"1TB"}'),
(2, N'Galaxy S24 Ultra 256GB Phantom Black',27990000, 20, 'SGS24U-256-BLK',
    N'{"mau":"Phantom Black","dung_luong":"256GB"}'),
(3, N'MSI Titan GT77 HX 64GB/2TB',          89990000, 5,  'MSI-GT77-64-2T',
    N'{"ram":"64GB","ssd":"2TB"}');
 
-- Hình ảnh sản phẩm
INSERT INTO HinhAnhSanPham (MaSanPham, DuongDanAnh, MoTaAnh, LaChinh, ThuTu) VALUES
(1, '/images/iphone15promax-1.jpg', N'iPhone 15 Pro Max - Mặt trước', 1, 1),
(1, '/images/iphone15promax-2.jpg', N'iPhone 15 Pro Max - Mặt sau',   0, 2),
(2, '/images/s24ultra-1.jpg',       N'Galaxy S24 Ultra - Mặt trước',  1, 1),
(3, '/images/msi-titan-1.jpg',      N'MSI Titan GT77 HX',             1, 1);
 
-- ============================================================
-- STORED PROCEDURE: LẤY CẤU HÌNH THEO DANH MỤC + THƯƠNG HIỆU
-- ============================================================
 
GO
CREATE OR ALTER PROCEDURE sp_LayTruongCauHinh
    @MaDanhMuc   INT,
    @MaThuongHieu INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TC.MaTruong, TC.TenTruong, TC.NhanHien,
           TC.KieuDuLieu, TC.DonVi, TC.DanhSachChon,
           TC.ThuTu, TC.BatBuoc
    FROM TruongCauHinh TC
    JOIN NhomCauHinh NH ON NH.MaNhom = TC.MaNhom
    WHERE NH.MaDanhMuc = @MaDanhMuc
      AND (NH.MaThuongHieu = @MaThuongHieu OR NH.MaThuongHieu IS NULL)
      AND TC.TrangThai = 1
      AND NH.TrangThai = 1
    ORDER BY TC.ThuTu;
END;
GO
 
-- ============================================================
-- STORED PROCEDURE: LẤY ĐẦY ĐỦ THÔNG TIN SẢN PHẨM + CẤU HÌNH
-- ============================================================
 
CREATE OR ALTER PROCEDURE sp_LayChiTietSanPham
    @MaSanPham INT
AS
BEGIN
    SET NOCOUNT ON;
 
    -- Thông tin sản phẩm
    SELECT SP.*, DM.TenDanhMuc, TH.TenThuongHieu
    FROM SanPham SP
    JOIN DanhMuc DM ON DM.MaDanhMuc = SP.MaDanhMuc
    JOIN ThuongHieu TH ON TH.MaThuongHieu = SP.MaThuongHieu
    WHERE SP.MaSanPham = @MaSanPham;
 
    -- Cấu hình sản phẩm
    SELECT TC.NhanHien, TC.DonVi, CS.GiaTri, TC.ThuTu
    FROM CauHinhSanPham CS
    JOIN TruongCauHinh TC ON TC.MaTruong = CS.MaTruong
    WHERE CS.MaSanPham = @MaSanPham
    ORDER BY TC.ThuTu;
 
    -- Biến thể
    SELECT * FROM BienTheSanPham WHERE MaSanPham = @MaSanPham AND TrangThai = 1;
 
    -- Hình ảnh
    SELECT * FROM HinhAnhSanPham WHERE MaSanPham = @MaSanPham ORDER BY ThuTu;
END;
GO
 
-- ============================================================
-- VIEW: THỐNG KÊ NHANH
-- ============================================================
 
CREATE OR ALTER VIEW vw_ThongKeSanPham AS
SELECT
    SP.MaSanPham,
    SP.TenSanPham,
    DM.TenDanhMuc,
    TH.TenThuongHieu,
    SP.GiaBan,
    SP.GiaKhuyenMai,
    SP.TonKho,
    SP.LuotXem,
    SP.TrangThai,
    AVG(CAST(DG.DiemSo AS DECIMAL(3,2))) AS DiemTrungBinh,
    COUNT(DISTINCT DG.MaDanhGia)          AS TongDanhGia,
    COUNT(DISTINCT CTD.MaChiTiet)         AS TongLuotMua
FROM SanPham SP
JOIN DanhMuc   DM  ON DM.MaDanhMuc   = SP.MaDanhMuc
JOIN ThuongHieu TH ON TH.MaThuongHieu = SP.MaThuongHieu
LEFT JOIN DanhGia       DG  ON DG.MaSanPham = SP.MaSanPham AND DG.DaDuyet = 1
LEFT JOIN ChiTietDonHang CTD ON CTD.MaSanPham = SP.MaSanPham
GROUP BY SP.MaSanPham, SP.TenSanPham, DM.TenDanhMuc, TH.TenThuongHieu,
         SP.GiaBan, SP.GiaKhuyenMai, SP.TonKho, SP.LuotXem, SP.TrangThai;
GO
 
PRINT N'✅ Tạo database ECommerceDB hoàn tất!';
PRINT N'   - 16 bảng chính';
PRINT N'   - Hệ thống cấu hình linh hoạt theo DanhMuc + ThuongHieu';
PRINT N'   - Dữ liệu mẫu: iPhone 15 Pro Max, Samsung S24 Ultra, MSI Titan GT77';
PRINT N'   - 2 Stored Procedures + 1 View thống kê';