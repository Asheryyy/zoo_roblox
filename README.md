# zoo_prototype
Mở `zoo_prototype.rbxl` trong Roblox Studio. Đây là bản local duy nhất.

Chỉnh code trong `src/` và đồng bộ qua Rojo với `default.project.json`. Chạy `rojo serve` tại thư mục này nếu máy chủ chưa chạy. Kết nối plugin Rojo trong Studio rồi lưu vào chính file đang mở.

Nếu cần dựng lại từ mã nguồn khi mất file local, chạy `rojo build -o zoo_prototype.rbxl`. Bản dựng từ mã nguồn có thể thiếu thay đổi riêng trong Studio.

[Hướng dẫn các hoạt động ban đầu](UPDATE_3.md)

Game chọn tiếng Việt nếu Roblox dùng tiếng Việt, còn lại dùng gói tiếng Anh trong `src/first/English.luau`. Thêm cụm từ vào bảng này khi thêm nội dung. Chạy `lune run tests/English.test.luau` để kiểm tra bản dịch.

## Chơi thử cập nhật 6–9

- Trong **Sổ thú**, mở phòng DNA để nghiên cứu tối đa 3 cấp. Mỗi cấp tăng 4 sức hút cho con lai mới và mở một lần nâng cấp cho từng cá thể. Chọn thú trong vườn để xem gen và gia phả 3 đời.
- Trong **Thăm**, chọn vườn khác để bình chọn, tặng, đổi, lai chung hoặc mời đi rừng. Người nhận đồng ý trước, người gửi xác nhận cuối trong 60 giây. Lai chung cả ngày lẫn đêm tốn 150 vàng mỗi người. Mỗi người nhận một con lai.
- Khi đi rừng, cả hai có thể lần theo dấu. Chủ nhóm đặt mồi rồi cả hai đến gần thú, đứng yên khoảng 2 giây.
- Trong **Xây dựng**, lưu tối đa 3 bản gồm vị trí, hướng, màu, sinh cảnh chuồng và ô xây. Khi tải bản, đồ trang trí có thể bán vẫn giữ nguyên. Đường đèn ở ô khách dừng tăng 20% tiền vé.
- Trong **Sổ thú**, mở phần thành tựu để nhận vàng điểm danh, nhiệm vụ tuần và bộ sưu tập. Mỗi lần tái sinh cho phép chọn một đặc quyền mới. Tái sinh sẽ xóa thú trong chuồng và kho.

Chạy từng tệp `tests/*.test.luau` bằng Lune. Tệp `tests/Social.studio.luau` chạy riêng trong môi trường lệnh server cô lập của Studio khi Play, dùng hai hồ sơ giả và bộ nhớ tạm. Bản local chưa phát hành chỉ hiển thị xếp hạng trong server.

## Chơi thử

- **Hướng dẫn đầu game**. Mua thú, theo mũi tên vàng vào vòng xanh của chuồng còn chỗ để tự thả thú. Bấm Vuốt ve hoặc B tại chuồng để nhận 100 vàng một lần. Trả thú trước khi đặt để nhận lại tiền mua. Nếu đã có thú từ một bản lưu cũ, bạn có thể bắt đầu ở bước vuốt ve.
- **Lai thú** trong tab Thú. Lần lai khác loài đầu tiên miễn phí. Mỗi con hồi 75 giây sau khi lai. Ban đêm tăng 10 điểm phần trăm tỷ lệ đột biến.
- **Chăm thú** ngay cạnh chuồng. Mỗi 30 giây có thể ném một món cho mỗi con. Táo tăng 8 thân thiện, thịt giúp lớn thêm 90 giây, chuối giảm 30 giây hồi lai, dâu tăng 25 sức hút trong 90 giây và trái cầu vồng tăng 20 điểm phần trăm tỷ lệ đột biến ở lần lai khác loài tiếp theo.
- **Đồ chơi** trong tab Thú. Mở gói cho một chuồng với 150 vàng, đổi tự do giữa bóng, bạt nhún, hồ bơi, xích đu và cột cào. Thú tự chơi cùng nhau ban ngày.
- **Chăm thú cùng nhau** kéo dài 75 giây. Mỗi lượt vuốt ve hoặc cho ăn góp một điểm. Khi đủ điểm cả nhóm, mỗi người đóng góp nhận 350 vàng, 2 vật liệu, 2 sao và 1 trứng.
- **Bản đồ**. Ga tàu miễn phí ở bên trái cổng, bấm Về nhà để xuống sớm. Khu VIP bên trái giá 1.800 vàng, tăng gấp đôi khả năng đón khách VIP. Bến Đảo Dừa bên phải giá 2.500 vàng, tự gửi 9 vật liệu mỗi 3 phút khi chơi. Mua Mở đất phía sau để xây thêm ở hai cánh sân chơi.
- **Thời tiết trong vườn**. Khi mưa, hà mã và rùa tăng 40% tiền vé. Khi tuyết rơi, chim cánh cụt, gấu Bắc Cực và voi ma mút tăng 40%. Cầu vồng tăng 20% trên toàn vườn. Nắng tăng 50% tốc độ lớn. Mưa, tuyết, mưa sao, cầu vồng và nhật thực lần lượt cho đột biến Nước, Băng, Dung nham, Cầu vồng và Bóng tối khi lai khác loài thành công có đột biến.

- **Thám hiểm**. Tới bảng bên phải cổng, nhấn R đổi vùng rồi giữ E trên ô xanh. Rừng miễn phí, có hổ khi trời quang và vẹt khi mưa. Thời tiết đổi sau mỗi 2 phút. Năm vùng khác thu phí từ $75 đến $700 mỗi chuyến.
- Đi qua 3 dấu chân vàng, mỗi dấu tự cộng 1 vật liệu cho chủ chuyến. Qua cầu gỗ hoặc dùng ô tắt cạnh dấu thứ hai nếu vườn có thú lai biết bay hoặc bơi. Đặt mồi ở giỏ vàng rồi đến gần thú và đứng yên 2 giây. Bấm Về nhà để bỏ chuyến.
- **Xây vườn**. Trong tab nội thất, chọn Xây vườn, bấm nút số chuồng để chọn chuồng. Dời bằng cách bấm nền trong khu nuôi hoặc bấm chuồng khác để đổi chỗ. Mỗi chuồng ở được 2 con. Chọn một thú để chuyển nó vào chuồng đang chọn. Đổi sinh cảnh tốn $80 và 2 vật liệu, cộng 20% tiền vé cho thú có thân thuộc đúng vùng.
- Kéo để vẽ đường, ao, cầu hoặc rào trên lưới 6 stud. Dùng R để xoay, Q để dừng. Vẽ đè tính giá ô mới. Xóa ô miễn phí, không hoàn tiền. Mỗi vườn tối đa 180 ô.
- **Cúp thú**. Chọn thú bằng R, đăng ký bằng E. Chạy giữa cột sáng, nhảy ở sọc vàng trước rào, dừng ở sân khấu giữa đường và giữ E để diễn. Giải luân phiên 3 đường đua.
- **Sự kiện**. Chọn Sự kiện trong vườn ở mục Hướng dẫn nếu cần mũi tên. Khi chữa bệnh hoặc sửa rào, canh lúc cột chuyển xanh.
