-- ======================================================================
-- 1. TẠO CƠ SỞ DỮ LIỆU (DATABASE)
-- ======================================================================
USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'QuanLySanCauLong')
BEGIN
    ALTER DATABASE QuanLySanCauLong SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QuanLySanCauLong;
END
GO

CREATE DATABASE QuanLySanCauLong;
GO

USE QuanLySanCauLong;
GO

-- ======================================================================
-- 2. TẠO CÁC BẢNG DANH MỤC (BẢNG CHA)
-- ======================================================================

CREATE TABLE Role (
    ID_Role INT IDENTITY(1,1) PRIMARY KEY,
    TenRole NVARCHAR(100) NOT NULL,
    MoTa NVARCHAR(255)
);
GO

CREATE TABLE KhachHang (
    ID_KhachHang INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(20) NOT NULL,
    Email VARCHAR(100),
    HangKhachHang NVARCHAR(50),
    MatKhau NVARCHAR(255),
    MocChuKyHang DATE DEFAULT CAST(GETDATE() AS DATE)
);
GO

CREATE TABLE San (
    ID_San INT IDENTITY(1,1) PRIMARY KEY,
    TenSan NVARCHAR(100) NOT NULL,
    LoaiSan NVARCHAR(100),
    TrangThai NVARCHAR(50)
);
GO

CREATE TABLE CaChoi (
    ID_CaChoi INT IDENTITY(1,1) PRIMARY KEY,
    TenCa NVARCHAR(100) NOT NULL,
    GioBatDau TIME NOT NULL,
    GioKetThuc TIME NOT NULL,
    TrangThai NVARCHAR(50)
);
GO

CREATE TABLE DichVu (
    ID_DichVu INT IDENTITY(1,1) PRIMARY KEY,
    TenDichVu NVARCHAR(100) NOT NULL,
    LoaiDichVu NVARCHAR(50),
    GiaBan DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (GiaBan >= 0),
    SoLuongTon INT NOT NULL DEFAULT 0 CHECK (SoLuongTon >= 0),
    TrangThai NVARCHAR(50)
);
GO

CREATE TABLE Voucher (
    ID_Voucher INT IDENTITY(1,1) PRIMARY KEY,
    MaVoucher VARCHAR(50) UNIQUE NOT NULL,
    TenVoucher NVARCHAR(255),
    GiamGia FLOAT NOT NULL CHECK (GiamGia >= 0),
    DonToiThieu DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (DonToiThieu >= 0),
    LoaiGiamGia NVARCHAR(50),
    SoLuong INT NOT NULL DEFAULT 0 CHECK (SoLuong >= 0),
    NgayBatDau DATETIME,
    NgayKetThuc DATETIME
);
GO

-- ======================================================================
-- 3. TẠO CÁC BẢNG TRUNG GIAN & PHỤ THUỘC
-- ======================================================================

CREATE TABLE NhanVien (
    ID_NhanVien INT IDENTITY(1,1) PRIMARY KEY,
    ID_Role INT FOREIGN KEY REFERENCES Role(ID_Role),
    Username VARCHAR(50) UNIQUE NOT NULL,
    Password VARCHAR(255) NOT NULL,
    HoTen NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(20),
    Email VARCHAR(100),
    CCCD VARCHAR(20) UNIQUE,
    TrangThai NVARCHAR(50)
);
GO

CREATE TABLE San_CaChoi (
    ID_SanCa INT IDENTITY(1,1) PRIMARY KEY,
    ID_San INT FOREIGN KEY REFERENCES San(ID_San),
    ID_CaChoi INT FOREIGN KEY REFERENCES CaChoi(ID_CaChoi),
    GiaTien DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (GiaTien >= 0),
    GiaCuoiTuan DECIMAL(18,2) NULL,
    TenKhuyenMai NVARCHAR(255),
    PhanTramGiam FLOAT DEFAULT 0,
    TrangThai NVARCHAR(50)
);
GO

-- ======================================================================
-- 4. TẠO CÁC BẢNG GIAO DỊCH & HÓA ĐƠN
-- ======================================================================

CREATE TABLE HoaDon (
    ID_HoaDon INT IDENTITY(1,1) PRIMARY KEY,
    ID_KhachHang INT NULL FOREIGN KEY REFERENCES KhachHang(ID_KhachHang), -- Cho phép NULL với khách vãng lai
    ID_NhanVien INT NOT NULL FOREIGN KEY REFERENCES NhanVien(ID_NhanVien),
    ID_Voucher INT NULL FOREIGN KEY REFERENCES Voucher(ID_Voucher),
    NgayTao DATETIME DEFAULT GETDATE(),
    NgayThanhToan DATETIME,
    TienCoc DECIMAL(18,2) DEFAULT 0,
    TongTienSan DECIMAL(18,2) DEFAULT 0,
    TongTienDichVu DECIMAL(18,2) DEFAULT 0,
    TongPhuThu DECIMAL(18,2) DEFAULT 0,
    TongTienThanhToan DECIMAL(18,2) DEFAULT 0,
    PhuongThucThanhToan NVARCHAR(50),
    TrangThai NVARCHAR(50),
    GhiChu NVARCHAR(MAX),
    AnhBill VARCHAR(500)
);
GO

CREATE TABLE HoaDonChiTiet (
    ID_HoaDonChiTiet INT IDENTITY(1,1) PRIMARY KEY,
    ID_HoaDon INT NOT NULL FOREIGN KEY REFERENCES HoaDon(ID_HoaDon) ON DELETE CASCADE,
    ID_SanCa INT NOT NULL FOREIGN KEY REFERENCES San_CaChoi(ID_SanCa),
    NgayChoi DATE NOT NULL,
    ThoiGianNhanSan TIME,
    ThoiGianTraSan TIME,
    TienPhuThu DECIMAL(18,2) DEFAULT 0,
    LyDoPhuThu NVARCHAR(255),
    TrangThai NVARCHAR(50)
);
GO

CREATE TABLE ChiTietDichVu (
    ID_ChiTietDV INT IDENTITY(1,1) PRIMARY KEY,
    ID_HoaDon INT NOT NULL FOREIGN KEY REFERENCES HoaDon(ID_HoaDon) ON DELETE CASCADE,
    ID_DichVu INT NOT NULL FOREIGN KEY REFERENCES DichVu(ID_DichVu),
    SoLuong INT NOT NULL DEFAULT 1 CHECK (SoLuong > 0),
    GiaBan DECIMAL(18,2) NOT NULL DEFAULT 0,
    ThanhTien DECIMAL(18,2) NOT NULL DEFAULT 0
);
GO

-- ======================================================================
-- 5. DỮ LIỆU MẪU KHỞI TẠO (SEED DATA - QVLLKH BADMINTON)
-- ======================================================================

INSERT INTO Role (TenRole, MoTa) VALUES
(N'ADMIN', N'Quản trị viên / Chủ sân - Toàn quyền cấu hình, quản lý sân và thống kê doanh thu'),
(N'NHAN_VIEN', N'Nhân viên quầy lễ tân - Đặt sân, check-in, dịch vụ, thanh toán');
GO

INSERT INTO NhanVien (ID_Role, Username, Password, HoTen, SoDienThoai, Email, CCCD, TrangThai) VALUES
(1, 'admin', '123', N'Triệu Lân Việt', '0901000001', 'viet.admin@qvllkh.vn', '001099000001', N'Hoạt động'),
(2, 'nhanvien1', '123', N'Nguyễn Anh Quân', '0901000002', 'quan.nv@qvllkh.vn', '001099000002', N'Hoạt động'),
(2, 'nhanvien2', '123', N'Nguyễn Tiến Long', '0901000003', 'tienlong.nv@qvllkh.vn', '001099000003', N'Hoạt động'),
(2, 'nhanvien3', '123', N'Nguyễn Thành Long', '0901000004', 'thanhlong.nv@qvllkh.vn', '001099000004', N'Hoạt động'),
(2, 'nhanvien4', '123', N'Nguyễn Danh Khánh', '0901000005', 'khanh.nv@qvllkh.vn', '001099000005', N'Hoạt động');
GO

INSERT INTO KhachHang (HoTen, SoDienThoai, Email, HangKhachHang, MatKhau, MocChuKyHang) VALUES
(N'Phạm Hoàng Nam', '0912345678', 'nam.pham@gmail.com', N'Thành viên', '123', CAST(GETDATE() AS DATE)),
(N'Nguyễn Thảo Vy', '0987654321', 'vy.nguyen@gmail.com', N'Thành viên', '123', CAST(GETDATE() AS DATE)),
(N'Trần Đức Anh', '0933112233', 'anh.tran@gmail.com', N'Thành viên', '123', CAST(GETDATE() AS DATE)),
(N'Lê Minh Khôi', '0944556677', 'khoi.le@gmail.com', N'Thành viên', '123', CAST(GETDATE() AS DATE)),
(N'Hoàng Gia Bảo', '0966889900', 'bao.hoang@gmail.com', N'Thành viên', '123', CAST(GETDATE() AS DATE));
GO

INSERT INTO San (TenSan, LoaiSan, TrangThai) VALUES
(N'Sân 1 - Thảm Yonex VIP', N'Sân VIP (Thảm Yonex)', N'Hoạt động'),
(N'Sân 2 - Thảm Yonex VIP', N'Sân VIP (Thảm Yonex)', N'Hoạt động'),
(N'Sân 3 - Tiêu chuẩn A', N'Sân Thường', N'Hoạt động'),
(N'Sân 4 - Tiêu chuẩn B', N'Sân Thường', N'Hoạt động'),
(N'Sân 5 - Thi đấu', N'Sân Thi Đấu', N'Hoạt động');
GO

-- Mở sân từ 05:00 sáng đến 23:00 tối, tách thành 36 ca 30 phút (kiểu Alobo)
INSERT INTO CaChoi (TenCa, GioBatDau, GioKetThuc, TrangThai) VALUES
(N'Ca 1', '05:00:00', '05:30:00', N'Hoạt động'),
(N'Ca 2', '05:30:00', '06:00:00', N'Hoạt động'),
(N'Ca 3', '06:00:00', '06:30:00', N'Hoạt động'),
(N'Ca 4', '06:30:00', '07:00:00', N'Hoạt động'),
(N'Ca 5', '07:00:00', '07:30:00', N'Hoạt động'),
(N'Ca 6', '07:30:00', '08:00:00', N'Hoạt động'),
(N'Ca 7', '08:00:00', '08:30:00', N'Hoạt động'),
(N'Ca 8', '08:30:00', '09:00:00', N'Hoạt động'),
(N'Ca 9', '09:00:00', '09:30:00', N'Hoạt động'),
(N'Ca 10', '09:30:00', '10:00:00', N'Hoạt động'),
(N'Ca 11', '10:00:00', '10:30:00', N'Hoạt động'),
(N'Ca 12', '10:30:00', '11:00:00', N'Hoạt động'),
(N'Ca 13', '11:00:00', '11:30:00', N'Hoạt động'),
(N'Ca 14', '11:30:00', '12:00:00', N'Hoạt động'),
(N'Ca 15', '12:00:00', '12:30:00', N'Hoạt động'),
(N'Ca 16', '12:30:00', '13:00:00', N'Hoạt động'),
(N'Ca 17', '13:00:00', '13:30:00', N'Hoạt động'),
(N'Ca 18', '13:30:00', '14:00:00', N'Hoạt động'),
(N'Ca 19', '14:00:00', '14:30:00', N'Hoạt động'),
(N'Ca 20', '14:30:00', '15:00:00', N'Hoạt động'),
(N'Ca 21', '15:00:00', '15:30:00', N'Hoạt động'),
(N'Ca 22', '15:30:00', '16:00:00', N'Hoạt động'),
(N'Ca 23', '16:00:00', '16:30:00', N'Hoạt động'),
(N'Ca 24', '16:30:00', '17:00:00', N'Hoạt động'),
(N'Ca 25', '17:00:00', '17:30:00', N'Hoạt động'),
(N'Ca 26', '17:30:00', '18:00:00', N'Hoạt động'),
(N'Ca 27', '18:00:00', '18:30:00', N'Hoạt động'),
(N'Ca 28', '18:30:00', '19:00:00', N'Hoạt động'),
(N'Ca 29', '19:00:00', '19:30:00', N'Hoạt động'),
(N'Ca 30', '19:30:00', '20:00:00', N'Hoạt động'),
(N'Ca 31', '20:00:00', '20:30:00', N'Hoạt động'),
(N'Ca 32', '20:30:00', '21:00:00', N'Hoạt động'),
(N'Ca 33', '21:00:00', '21:30:00', N'Hoạt động'),
(N'Ca 34', '21:30:00', '22:00:00', N'Hoạt động'),
(N'Ca 35', '22:00:00', '22:30:00', N'Hoạt động'),
(N'Ca 36', '22:30:00', '23:00:00', N'Hoạt động');
GO

-- Khởi tạo bảng giá Sân - Ca chơi cho 5 sân x 36 khung 30 phút (giá T2-T6 và giá cuối tuần T7-CN)
INSERT INTO San_CaChoi (ID_San, ID_CaChoi, GiaTien, GiaCuoiTuan, TenKhuyenMai, PhanTramGiam, TrangThai)
SELECT s.ID_San, c.ID_CaChoi,
    CASE
        WHEN s.LoaiSan LIKE N'%VIP%' AND c.GioBatDau >= '17:00:00' AND c.GioBatDau < '21:00:00' THEN 50000
        WHEN s.LoaiSan LIKE N'%VIP%' THEN 37500
        WHEN s.LoaiSan LIKE N'%Thi Đấu%' AND c.GioBatDau >= '17:00:00' AND c.GioBatDau < '21:00:00' THEN 55000
        WHEN s.LoaiSan LIKE N'%Thi Đấu%' THEN 40000
        WHEN c.GioBatDau >= '17:00:00' AND c.GioBatDau < '21:00:00' THEN 37500
        ELSE 27500
    END,
    CASE
        WHEN s.LoaiSan LIKE N'%VIP%' AND c.GioBatDau >= '17:00:00' AND c.GioBatDau < '21:00:00' THEN 60000
        WHEN s.LoaiSan LIKE N'%VIP%' THEN 45000
        WHEN s.LoaiSan LIKE N'%Thi Đấu%' AND c.GioBatDau >= '17:00:00' AND c.GioBatDau < '21:00:00' THEN 65000
        WHEN s.LoaiSan LIKE N'%Thi Đấu%' THEN 47500
        WHEN c.GioBatDau >= '17:00:00' AND c.GioBatDau < '21:00:00' THEN 45000
        ELSE 32500
    END,
    CASE
        WHEN c.GioBatDau >= '11:00:00' AND c.GioBatDau < '15:00:00' THEN N'Ưu đãi giờ trưa'
        WHEN c.GioBatDau >= '05:00:00' AND c.GioBatDau < '07:00:00' THEN N'Chào bình minh 05h'
        ELSE NULL
    END,
    CASE
        WHEN c.GioBatDau >= '11:00:00' AND c.GioBatDau < '15:00:00' THEN 20
        WHEN c.GioBatDau >= '05:00:00' AND c.GioBatDau < '07:00:00' THEN 10
        ELSE 0
    END,
    CASE WHEN s.TrangThai = N'Bảo trì' THEN N'Tạm ngưng' ELSE N'Hoạt động' END
FROM San s CROSS JOIN CaChoi c;
GO

INSERT INTO DichVu (TenDichVu, LoaiDichVu, GiaBan, SoLuongTon, TrangThai) VALUES
(N'Nước suối Aquafina 500ml', N'Đồ uống', 10000, 120, N'Còn hàng'),
(N'Nước điện giải Pocari Sweat', N'Đồ uống', 20000, 80, N'Còn hàng'),
(N'Trà chanh giải nhiệt', N'Đồ uống', 15000, 45, N'Còn hàng'),
(N'Ống cầu lông Thành Công (12 quả)', N'Cầu lông', 330000, 25, N'Còn hàng'),
(N'Cầu lông lẻ Thành Công (1 quả)', N'Cầu lông', 27500, 60, N'Còn hàng'),
(N'Thuê vợt Yonex Astrox (1 ca)', N'Thuê dụng cụ', 50000, 15, N'Còn hàng'),
(N'Quấn cán vợt Yonex', N'Phụ kiện', 25000, 40, N'Còn hàng'),
(N'Khăn lạnh', N'Khác', 5000, 100, N'Còn hàng');
GO

INSERT INTO Voucher (MaVoucher, TenVoucher, GiamGia, DonToiThieu, LoaiGiamGia, SoLuong, NgayBatDau, NgayKetThuc) VALUES
('CAULONG10', N'Giảm 10% cho đơn từ 150.000đ', 10, 150000, N'Phần trăm', 100, '2026-01-01 00:00:00', '2027-12-31 23:59:59'),
('GIAM30K', N'Giảm trực tiếp 30.000đ cho đơn từ 200.000đ', 30000, 200000, N'Tiền mặt', 50, '2026-01-01 00:00:00', '2027-12-31 23:59:59'),
('VIP50K', N'Ưu đãi thành viên giảm 50.000đ đơn từ 350.000đ', 50000, 350000, N'Tiền mặt', 30, '2026-01-01 00:00:00', '2027-12-31 23:59:59');
GO

-- Dữ liệu gốc trắng trơn để đi thi: KHÔNG tạo sẵn HoaDon, HoaDonChiTiet hay ChiTietDichVu nào.