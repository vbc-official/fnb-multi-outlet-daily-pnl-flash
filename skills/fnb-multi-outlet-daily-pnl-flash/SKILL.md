---
name: fnb-multi-outlet-daily-pnl-flash
description: >-
  Kích hoạt khi: Chuỗi F&B có từ 2 cửa hàng trở lên và chủ đầu tư muốn theo dõi sức khỏe tài chính của từng điểm bán theo ngày/tuần. Xây dựng mẫu Báo cáo Kết quả kinh doanh nhanh hằng ngày (Daily P&L Flash Report) dành cho chuỗi nhiều cửa hàng F&B, giúp Ban điều hành nắm bắt ngay lập tức doanh thu, giá vốn ước tính, chi phí nhân sự, chi phí marketing/app và lợi nhuận đóng góp tại từng chi nhánh mà không cần chờ đến ngày 15 tháng sau. Đầu ra: Mẫu file Báo cáo Daily P&L Flash Report đa chi nhánh (gồm Tab Nhập liệu ngày, Tab Lũy kế MTD và Tab Tổng hợp chuỗi).
---

# Thiết kế Báo cáo P&L nhanh hằng ngày cho chuỗi nhiều điểm bán F&B

> **Nhóm chuyên môn:** F&B, Nhà hàng, Khách sạn & Du lịch | **Repository:** `vbc-official/fnb-multi-outlet-daily-pnl-flash`

## 1. Khi nào kích hoạt
- Chuỗi F&B có từ 2 cửa hàng trở lên và chủ đầu tư muốn theo dõi sức khỏe tài chính của từng điểm bán theo ngày/tuần.
- Hiện tại kế toán phải mất 10-15 ngày sau khi kết thúc tháng mới ra được báo cáo P&L, khiến việc xử lý chi nhánh đang bị lỗ hoặc đội chi phí bị chậm trễ.
- Cần một bảng điều khiển (Dashboard) gọn nhẹ để họp giao ban nhanh 15 phút đầu tuần với các Quản lý cửa hàng.

## 2. Căn cứ pháp lý & Chuẩn nghiệp vụ
- Chuẩn mực Báo cáo Quản trị Nhanh (Daily Flash P&L Reporting) trong ngành chuỗi bán lẻ và nhà hàng (Hospitality Management Accounting).
- Hệ thống tài khoản chuẩn USALI (Store-level Contribution Margin vs Corporate Overhead).
- Nguyên tắc phân bổ chi phí cố định theo ngày (Daily Pro-rata Fixed Cost Allocation) để ước tính điểm hòa vốn ngay trong tháng.

## 3. Dữ liệu đầu vào cần thu thập
| Thông tin cần có | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Dữ liệu bán hàng POS hằng ngày** | Doanh thu gộp, Giảm giá/Khuyến mãi, Doanh thu thuần (chưa VAT), Số hóa đơn, Giá trị bill trung bình (AOV) theo từng kênh (Tại chỗ, Mang đi, Grab/ShopeeFood). |
| **Dữ liệu nhập hàng & nhân sự ngày** | Tổng giá trị phiếu nhập hàng tươi/khô trong ngày (hoặc % Food Cost chuẩn) và Tổng giờ công/tiền lương thực tế phát sinh trong ngày. |
| **Chi phí cố định tháng của từng quán** | Tiền thuê mặt bằng, lương cứng quản lý, internet, phần mềm, khấu hao (chia cho số ngày trong tháng để ra định mức ngày). |
| **Ngân sách & mục tiêu (Target)** | Mục tiêu doanh thu tháng, ngưỡng Food Cost %, Labor Cost % và Chiết khấu App mục tiêu của từng chi nhánh. |

## 4. Quy trình thực hiện từng bước
### Bước 1: Chuẩn hóa cấu trúc Báo cáo Flash P&L 1 trang cho toàn chuỗi
  - Thiết kế bảng báo cáo gồm các cột: Các chi nhánh (Store 1, Store 2...), Tổng chuỗi (Total Chain) và So sánh với Mục tiêu (vs Budget) / Cùng kỳ tuần trước.
  - Sắp xếp các dòng chỉ tiêu theo thứ tự từ trên xuống: Doanh thu thuần -> Giá vốn (COGS) -> Chiết khấu App & Marketing -> Chi phí Nhân sự -> Prime Cost -> Chi phí cố định phân bổ ngày -> Lợi nhuận hoạt động ước tính (Store EBITDA).

### Bước 2: Thiết lập cơ chế lấy số liệu tự động trước 9h00 sáng hôm sau
  - Quy định Quản lý cửa hàng (hoặc Thu ngân đóng ca) nhập 4-5 con số đầu vào ngắn gọn vào form/bảng tính ngay sau khi chốt ca tối (hoặc đồng bộ API từ POS).
  - Sử dụng công thức ước tính cho các khoản chưa có hóa đơn ngày (như điện nước, bảo trì) dựa trên tỷ lệ % lịch sử hoặc định mức ngày, và cập nhật số thực tế khi kiểm kho tuần.

### Bước 3: Theo dõi Lũy kế tháng (MTD - Month-To-Date) và Dự báo cuối tháng (Run-Rate)
  - Tạo cột Lũy kế từ đầu tháng đến hôm nay (MTD) so sánh với Tiến độ kế hoạch tháng (ví dụ: ngày 15/30 phải đạt tối thiểu 50% mục tiêu doanh thu tháng).
  - Tính tốc độ chạy hiện tại (Run-Rate Forecast = Doanh thu MTD / Số ngày đã qua x Số ngày trong tháng) để biết trước cửa hàng nào sắp không đạt chỉ tiêu.

### Bước 4: Cài đặt hệ thống đèn cảnh báo (Red/Amber/Green Flags)
  - Cài định dạng màu tự động cảnh báo đỏ nếu tại bất kỳ chi nhánh nào: Prime Cost vượt quá 62%, Doanh thu thấp hơn 85% mục tiêu ngày, hoặc Chiết khấu khuyến mãi vượt 12% doanh thu.
  - Khoanh vùng ngay trong 24 giờ để Quản lý vùng kiểm tra xem lỗi do thiếu nhân sự, nhập hàng quá tay hay giảm giá sai quy định.

### Bước 5: Đối chiếu Flash P&L với Báo cáo Kế toán chính thức cuối tháng
  - Sau khi kiểm kê kho cuối tháng và chốt bảng lương, so sánh tổng lợi nhuận ước tính trên Flash P&L với P&L thực tế của Kế toán.
  - Mục tiêu độ chính xác của Flash P&L đạt từ 95% trở lên (sai lệch <= 2-3%); tinh chỉnh lại hệ số ước tính nếu phát hiện chênh lệch lớn.

## 5. Công thức & Quy tắc kiểm soát
- Doanh thu thuần (Net Sales) = Doanh thu gộp (Gross Sales) - Giảm giá/Khuyến mãi - Thuế VAT.
- Chi phí cố định phân bổ theo ngày = Tổng chi phí cố định tháng (Thuê nhà + Lương quản lý + Dịch vụ cố định) / Số ngày trong tháng.
- Lợi nhuận đóng góp cửa hàng (Store-level EBITDA) = Doanh thu thuần - (COGS + Chi phí nhân sự + Chiết khấu App + Điện nước/Gas + Thuê nhà + Chi phí vận hành khác tại quán).
- Tiến độ hoàn thành kế hoạch (% Pacing) = Doanh thu lũy kế MTD / (Mục tiêu doanh thu tháng x Số ngày đã qua / Tổng số ngày trong tháng).

## 6. Lỗi thường gặp & Checklist nghiệm thu
### Lỗi thực tế cần tránh
- [!] Thiết kế báo cáo quá phức tạp với 50-60 dòng chi tiết khiến quản lý cửa hàng mất 1 tiếng mỗi tối để nhập liệu và nhanh chóng bỏ cuộc sau 1 tuần.
- [!] Dùng số liệu nhập hàng trong ngày để tính Food Cost ngày một cách máy móc (ví dụ ngày nhập thịt số lượng lớn cho cả tuần sẽ làm Food Cost ngày đó nhảy vọt lên 90%, gây hiểu nhầm).
- [!] Gộp chung chi phí văn phòng trụ sở chính (HQ Overhead) vào báo cáo hằng ngày của cửa hàng khiến Quản lý cửa hàng mất động lực vì thấy quán lúc nào cũng báo lỗ.

### Checklist đầu ra bắt buộc
- [ ] Mẫu file Báo cáo Daily P&L Flash Report đa chi nhánh (gồm Tab Nhập liệu ngày, Tab Lũy kế MTD và Tab Tổng hợp chuỗi).
- [ ] Bộ công thức phân bổ chi phí cố định ngày và ước tính giá vốn tuần (Rolling COGS).
- [ ] Hệ thống quy tắc cảnh báo ngưỡng Đỏ - Vàng - Xanh cho 5 chỉ số sinh tồn của chuỗi F&B.
- [ ] Quy trình chốt số liệu cuối ca 5 phút và lịch họp giao ban chuỗi hằng tuần.
