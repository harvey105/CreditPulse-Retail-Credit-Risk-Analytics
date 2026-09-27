# CreditPulse — Kịch Bản Data Storytelling (Bản Tiếng Việt, v2 — Bản Đầy Đủ)

*Thay thế bản v1 (9 slide) — bản này mở rộng lên 14 slide để bổ sung: (1) nền tảng khái niệm
cho người nghe chưa biết gì về dự án/dataset, (2) phần phương pháp luận (đã làm gì để ra được
các con số) trước đây gần như vắng mặt, (3) phần insight & hành động đủ sâu để lãnh đạo có thể
ra quyết định ngay, không chỉ "biết thêm thông tin."*

**Cách đọc tài liệu:**
- Tiếng Việt toàn bộ; tên Tab, biến, hàm/công cụ giữ nguyên tiếng Anh (`PD_Score`, `EWS_Flag`,
  `Tab 1`–`Tab 6`, MySQL, LightGBM...). Thuật ngữ chuyên ngành ghi **song ngữ ở lần xuất hiện
  đầu tiên** — xem bảng thuật ngữ bên dưới.
- Số liệu VND/tỷ lệ nghiệp vụ viết theo **chuẩn số Việt Nam** (dấu chấm phân nghìn, dấu phẩy
  thập phân — VD: 307.511 khách hàng; 184,21 tỷ đồng). Chỉ số kỹ thuật mô hình (AUC, IV, hệ số
  WoE) giữ nguyên **định dạng gốc quốc tế** (dấu chấm thập phân — VD: AUC 0.6131) vì là số liệu
  đầu ra trực tiếp của mô hình.
- Mỗi slide "phát hiện" (5–10) tự chạy trọn 4 nhịp **Bối cảnh → Vấn đề → Insight → Hành động**
  ngay trong slide đó. Các slide nền tảng/phương pháp (2–4) và slide hành động (11–12) dùng cấu
  trúc riêng phù hợp hơn (giải thích trước, không ép khung "vấn đề" giả tạo).
- **Chỉ nội dung/kịch bản** — không màu sắc, font, bố cục hay mã thiết kế. Phần "Trực quan" chỉ
  mô tả nên chứa nội dung/yếu tố gì.
- 14 slide, tận dụng tối đa 6 tab Power BI đã build sẵn.

---

## Bảng thuật ngữ nhanh (song ngữ)

| English | Tiếng Việt |
|---|---|
| Non-Performing Loan (NPL) | Nợ xấu |
| Provisioning | Trích lập dự phòng |
| Specific / General Provision | Dự phòng cụ thể / Dự phòng chung |
| Provision Coverage Ratio (PCR) | Tỷ lệ bao phủ nợ xấu |
| Debt Group (Nhóm 1–5) | Nhóm nợ |
| Migration / Downgrade / Upgrade | Chuyển nhóm nợ / Hạ nhóm / Nâng nhóm |
| Early Warning System (EWS) | Hệ thống cảnh báo sớm |
| Watchlist | Danh sách theo dõi/cảnh báo |
| Stress Test | Kiểm tra sức chịu đựng |
| Probability of Default (PD) | Xác suất vỡ nợ |
| Days Past Due (DPD) | Số ngày quá hạn |
| Out-of-fold | Chấm điểm ngoài mẫu huấn luyện |
| Weight of Evidence (WoE) / Information Value (IV) | Trọng số bằng chứng / Giá trị thông tin |
| Data Leakage | Rò rỉ dữ liệu |
| Star Schema | Mô hình dữ liệu hình sao |
| Window Function | Hàm cửa sổ (tính toán theo chuỗi/nhóm) |
| Exposure | Dư nợ tín dụng |
| Tenure (employment) | Thâm niên làm việc |
| Decile | Thập phân vị |
| Calibration | Hiệu chỉnh xác suất |

---

## Toàn cảnh 14 slide

| # | Nội dung | Vai trò trong mạch chuyện |
|---|---|---|
| 1 | Trang bìa & Lộ trình | Mở đầu |
| 2 | Vì sao vấn đề này quan trọng ngay bây giờ | Bối cảnh ngành + nền tảng khái niệm |
| 3 | Dữ liệu & hạ tầng phân tích được dựng thế nào | Phương pháp luận — Phần 1 (SQL) |
| 4 | Mô hình dự báo rủi ro được xây & kiểm chứng ra sao | Phương pháp luận — Phần 2 (ML) |
| 5 | Con số đẹp có đang nói dối? | Tab 1 — Portfolio Overview |
| 6 | Nghịch lý thâm niên | Tab 2 — Risk Segmentation |
| 7 | Một sản phẩm, hai kiểu "vỡ" | Tab 3 — NPL Migration |
| 8 | Bắt bệnh trước khi phát bệnh | Tab 4 — EWS Watchlist |
| 9 | Con số đáng lo nhất dự án | Tab 5 — Stress Testing (Cao trào) |
| 10 | Đây không phải giả định | Tab 6B — BIDV Strategic Alignment |
| 11 | Ba hành động ưu tiên — triển khai thế nào | Tab 6A — Recommendations (Phần 1) |
| 12 | Định lượng cơ hội & đề xuất pilot cụ thể | Tab 6A — Recommendations (Phần 2) |
| 13 | Giới hạn & nguyên tắc trung thực của dự án | Tổng hợp caveats |
| 14 | Kết luận & quyết định cần phê duyệt | Kết |

---

## Slide 1 — Trang bìa & Lộ trình

**Bố cục nội dung: chia đôi theo chiều ngang.**

**Nửa trên — Thông tin dự án:**
> **CreditPulse**
> 
> Hệ thống **Cảnh báo Sớm Rủi ro Tín dụng Bán lẻ** & Phân tích Danh mục Nợ xấu
> 
> Khung quy định: **Thông tư 31/2024/TT-NHNN** · **Nghị định 86/2024/NĐ-CP**
> 
> Nguyễn Thanh Thảo | DA Intern/Fresher

**Nửa dưới — Lộ trình trình bày:**
> **Bối cảnh → Vấn đề → Insight → Hành động**
> 4 phần: (1) Bối cảnh & cách dự án được xây dựng — (2) 6 phát hiện chính từ dữ liệu — (3) Bằng
> chứng ngoài đời thực — (4) Hành động cụ thể cần quyết định

**Trực quan:** Không cần ảnh chụp Tab. 4 khung/nhãn theo đúng 4 từ khóa ở lộ trình, để khán giả
nhận diện lại nhịp điệu này xuyên suốt 14 slide.

**Gợi ý thuyết trình:**
- Giới thiệu tên dự án, quy mô (307.511 khách hàng), khung quy định áp dụng — trong 30 giây
- Nêu rõ: 14 slide chia làm 4 phần lớn, có phần giải thích cách làm trước khi vào kết quả để ai
  cũng theo kịp, kể cả người chưa biết gì về ngân hàng
- Hẹn thời lượng, mời câu hỏi bất cứ lúc nào

---

## Slide 2 — Vì sao vấn đề này quan trọng ngay bây giờ

**Nội dung chính:**
- Ngân hàng bán lẻ Việt Nam đang đẩy mạnh cho vay cá nhân/hộ kinh doanh (ví dụ: BIDV đưa tỷ
  trọng bán lẻ lên **47,4%** tổng danh mục cuối 2025, ra mắt nền tảng bán lẻ số BIDV Home &
  MyShop Pro tháng 8/2026) — **càng cho vay nhanh, càng cần phát hiện rủi ro nhanh không kém**
- Mọi khoản vay được Ngân hàng Nhà nước (SBV) yêu cầu phân vào 1 trong 5 **Nhóm nợ**, dựa trên
  **Số ngày quá hạn (DPD)**; nhóm càng xấu, ngân hàng càng phải **trích lập dự phòng** — tức
  trực tiếp trừ vào lợi nhuận — càng nhiều:

| Nhóm nợ | Tên gọi | Số ngày quá hạn (DPD) | Mức trích lập cụ thể |
|---|---|---|---|
| Nhóm 1 | Đủ tiêu chuẩn | Chưa đến hạn hoặc **< 10 ngày** | **0%** |
| Nhóm 2 | Cần chú ý | **10–90 ngày** | **5%** |
| Nhóm 3 | Dưới tiêu chuẩn | **91–180 ngày** | **20%** |
| Nhóm 4 | Nghi ngờ | **181–360 ngày** | **50%** |
| Nhóm 5 | Mất vốn | **> 360 ngày** | **100%** |

*(Cộng thêm dự phòng chung 0,75% áp trên toàn bộ dư nợ Nhóm 1–4, theo Nghị định 86/2024.)*

**Vì sao cần biết điều này trước khi xem bất kỳ số liệu nào của dự án:**
- Bước nhảy từ Nhóm 2 (5%) sang Nhóm 3 (20%) là bước nhảy **lớn nhất và đột ngột nhất** — một
  khoản vay "chỉ" chậm thêm vài chục ngày có thể khiến mức trích lập tăng gấp 4 lần
- Hệ thống Nhóm nợ chỉ dựa trên DPD **đã xảy ra** — nghĩa là về bản chất, đây là hệ thống
  **phát hiện sau khi sự việc đã xảy ra**, không phải hệ thống cảnh báo trước
- → Toàn bộ dự án CreditPulse được xây dựng để trả lời đúng 1 câu hỏi: **liệu có thể thấy một
  khoản vay sắp rơi vào Nhóm 3 trước khi nó thật sự rơi vào hay không?**

**Điểm mấu chốt:**
- → **"Bước nhảy trích lập" giữa Nhóm 2 và Nhóm 3 chính là "vách đá" mà mọi phát hiện trong
  dự án đều xoay quanh việc phát hiện sớm và né tránh**

**Trực quan chính:** Bảng 5 Nhóm nợ ở trên, có thể tô đậm/đánh dấu riêng bước nhảy Nhóm 2→3 để
nhấn mạnh "vách đá trích lập." Không cần ảnh chụp Tab ở slide này.

**Gợi ý thuyết trình:**
- Bắt đầu bằng bối cảnh thật (BIDV đẩy mạnh bán lẻ) để kết nối ngay với thực tế ngành, tránh mở
  đầu quá lý thuyết
- Giải thích bảng Nhóm nợ chậm, đây là kiến thức nền bắt buộc cho toàn bộ phần sau
- Kết bằng câu hỏi mở dẫn sang slide phương pháp luận: "Vậy làm sao để nhìn thấy trước? — đây
  là cách chúng tôi làm."

---

## Slide 3 — Dữ liệu & hạ tầng phân tích được dựng thế nào

**Nội dung chính:**
- **Bộ dữ liệu:** Kaggle Home Credit Default Risk — dữ liệu cho vay tiêu dùng thật (không phải
  dữ liệu BIDV/VietinBank), gồm hồ sơ vay, lịch sử trả góp, sao kê POS_CASH và thẻ tín dụng theo
  từng tháng. Chọn bộ này vì: đủ lớn để kiểm định độ ổn định phát hiện, có DPD/lịch sử trả nợ
  chi tiết theo tháng phù hợp mô phỏng khung Nhóm nợ SBV, và công khai — không vướng bảo mật dữ
  liệu ngân hàng thật
- **Kiến trúc dữ liệu:** dựng theo **mô hình hình sao (star schema)** trong MySQL — bảng khách
  hàng (`dim_client`), bảng khoản vay trước đó (`dim_previous_loan`), và các bảng sự kiện theo
  tháng (`fact_loan_snapshot`, `fact_installment_behavior`)
- **Kỹ thuật cốt lõi — hàm cửa sổ (window function):**
  - `LAG()`: so sánh Nhóm nợ tháng này với Nhóm nợ **tháng ngay trước đó** của cùng 1 khoản vay
    → dựng được **ma trận chuyển nhóm** (khoản vay nào đang xấu đi, khoản nào đang tốt lên)
  - Tính DPD cao nhất trong **6 tháng gần nhất** theo từng khoản vay (rolling window) → phát
    hiện khoản vay có DPD dao động thất thường, không chỉ nhìn tháng hiện tại
  - `CASE WHEN` ánh xạ DPD thô sang đúng 5 Nhóm nợ theo Thông tư 31/2024 (bảng ở Slide 2)
- **Quy mô xử lý:** **307.511 khách hàng**, **~12,8 triệu dòng quan sát theo tháng** — đủ lớn để
  không chỉ tìm ra pattern, mà còn **kiểm định pattern đó có ổn định hay không** khi mở rộng dữ
  liệu (xem Slide 6)

**Vì sao cần biết điều này:** mọi con số ở Slide 5–9 phía sau đều bắt nguồn trực tiếp từ 2 bảng
tổng hợp được dựng ra từ hạ tầng này — nếu hạ tầng sai, mọi số liệu phía sau đều sai theo.

**Kỷ luật kỹ thuật đáng chú ý (bằng chứng độ tin cậy, không phải chi tiết phụ):**
- Ban đầu chỉ chạy thử trên mẫu 15% dữ liệu; khi mở rộng lên 100%, việc tính hàm cửa sổ trực
  tiếp trên ~12,8 triệu dòng khiến việc xuất dữ liệu **bị treo hoàn toàn** — phải giải quyết
  bằng cách **vật lý hoá bảng trung gian** (`CREATE TABLE ... AS SELECT`) rồi xuất dữ liệu ở
  phía máy chủ, thay vì tính lại mỗi lần truy vấn
- Một lỗi khác từng khiến các khoản vay **đã tất toán** bị mặc định tính là Nhóm 1 "sạch" do
  mốc cắt dữ liệu cứng — sửa bằng cách lấy đúng tháng cuối cùng thật sự của từng khoản vay và
  loại các khoản đã tất toán ra khỏi bức tranh "hiện tại"

**Điểm mấu chốt:**
- → **Con số phía sau không phải "chạy 1 lần là xong" — mỗi con số đều đã qua ít nhất 1 vòng
  phát hiện lỗi và sửa lại ở quy mô đầy đủ**

**Trực quan chính:** Sơ đồ luồng đơn giản (mô tả nội dung, chưa thiết kế): 8 file CSV gốc → mô
hình hình sao (dim/fact) → 2 bảng tổng hợp cuối (theo tháng ~12,8 triệu dòng; theo khách hàng
307.511 dòng). Không cần ảnh chụp Tab ở slide này.

**Gợi ý thuyết trình:**
- Không cần đọc chi tiết code — chỉ cần khán giả hiểu: dữ liệu theo tháng, có so sánh tháng
  trước/tháng này, có nhìn lại 6 tháng gần nhất
- Kỷ luật kỹ thuật nên kể như 1 câu chuyện ngắn (phát hiện lỗi → sửa → tiếp tục), không liệt kê
  khô khan
- Bắc cầu sang slide 4: "Đó là cách dữ liệu được chuẩn bị — vậy mô hình dự báo được xây dựng và
  kiểm chứng thế nào?"

---

## Slide 4 — Mô hình dự báo rủi ro được xây & kiểm chứng ra sao

**Nội dung chính:**
- **Bước 1 — Chọn biến bằng WoE/IV:** với mỗi biến (thâm niên, số lần trễ hạn, thu nhập...),
  tính **Giá trị thông tin (Information Value – IV)** — đo mức độ biến đó phân biệt được khách
  hàng "tốt" và "xấu" tốt đến đâu. Biến IV < 0,02 bị loại vì gần như không có giá trị dự báo
  - `DAYS_EMPLOYED` (thâm niên làm việc): **IV = 0.0991** — biến dự báo mạnh nhất
  - `late_payments_last_12m` (số lần trễ hạn 12 tháng gần nhất): IV = 0.0481 — mạnh hơn ~1,7 lần
    so với biến đếm trễ hạn **trọn đời**, cho thấy hành vi **gần đây** dự báo tốt hơn hành vi cũ
  - `AMT_INCOME_TOTAL` (thu nhập tự khai): chỉ IV = 0.0095 — **bị loại** vì thu nhập tự khai
    không phản ánh đúng khả năng trả nợ thật
- **Bước 2 — Xây và so sánh 2 mô hình:**
  - **Logistic Scorecard** (dùng các biến đã qua WoE): **AUC = 0.6131** — chọn làm mô hình
    chính vì **dễ giải trình** với ủy ban tín dụng, đúng tinh thần minh bạch mà cơ quan quản lý
    yêu cầu (mỗi điểm số có thể truy ngược về đúng biến nào, trọng số bao nhiêu)
  - **LightGBM Challenger**: **AUC = 0.6501** (+0.037 so với Logistic) — mạnh hơn nhưng dùng để
    **đối chiếu benchmark**, không thay thế mô hình chính vì khó giải trình từng quyết định
  - *(AUC đo khả năng mô hình xếp khách hàng xấu có điểm rủi ro cao hơn khách hàng tốt; AUC
    0,61 trên dữ liệu bán lẻ tín chấp là mức thực tế, đáng tin — AUC trên 0,85 ở loại dữ liệu
    này thường là dấu hiệu **rò rỉ dữ liệu**, không phải mô hình tốt hơn)*
- **Bước 3 — Kỷ luật tránh rò rỉ dữ liệu (Data Leakage):**
  - WoE chỉ được "học" (fit) trên tập **train**, sau đó mới áp dụng sang tập test — tránh mô
    hình "nhìn trước đáp án"
  - Mỗi khách hàng được chấm điểm **ngoài mẫu huấn luyện (out-of-fold)** — tức phần mô hình
    chấm điểm cho 1 khách hàng **chưa từng được học** từ chính hồ sơ của khách hàng đó → điểm
    số trung thực, không bị thổi phồng
- **Bước 4 — Dịch điểm số thành số tiền:** `PD_Score` (điểm xếp hạng rủi ro) kết hợp với Nhóm
  nợ hiện tại của khách hàng → áp đúng mức trích lập theo Nghị định 86 (bảng ở Slide 2) → ra
  trực tiếp các con số VND xuất hiện ở Tab 1 và Tab 5

**Giới hạn cần nêu ngay ở đây (không đợi đến cuối bài):**
- → **`PD_Score` là công cụ xếp hạng (decile 10 rủi ro hơn decile 1), KHÔNG phải xác suất vỡ nợ
  đã hiệu chỉnh — điểm trung bình ~0,47 dù tỷ lệ vỡ nợ thật của toàn danh mục chỉ ~8%,** vì mô
  hình dùng `class_weight='balanced'` để không bỏ sót nhóm thiểu số khi huấn luyện

**Trực quan chính:** Sơ đồ luồng đơn giản (mô tả nội dung, chưa thiết kế): Biến thô → WoE/IV
chọn biến → Logistic Scorecard // LightGBM Challenger → chấm điểm out-of-fold → `PD_Score` →
áp Nghị định 86 → số tiền trích lập. Có thể chèn bảng IV rút gọn (3–4 biến chính) làm trực quan
phụ.

**Gợi ý thuyết trình:**
- Giải thích AUC bằng ví dụ đơn giản trước khi đọc số — tránh để khán giả không chuyên bị "bỏ
  lại"
- Nhấn 2 kỷ luật quan trọng nhất (fit WoE trên train, chấm điểm out-of-fold) như bằng chứng cho
  "số liệu phía sau đáng tin", đừng chỉ liệt kê thuật ngữ
- Đọc rõ giới hạn `PD_Score` ngay tại đây — để không ai hiểu nhầm số liệu Tab 4 phía sau là
  "% chắc chắn vỡ nợ"
- Bắc cầu: "Với hạ tầng dữ liệu và mô hình đã kiểm chứng như vậy, đây là 6 điều chúng tôi tìm
  thấy khi áp dụng vào toàn bộ 307.511 khách hàng."

---

## Slide 5 — Con số đẹp có đang nói dối?

**Bối cảnh:**
- Áp toàn bộ hạ tầng & mô hình ở Slide 3–4 vào **307.511 khách hàng, dư nợ 184,21 tỷ đồng**
- Kết quả đầu tiên: **NPL Ratio 0,54%** · **PCR 235,24%**

**Vấn đề:**
- 0,54% **thấp hơn hẳn** benchmark ngành bán lẻ (2–5%) — nhìn thoáng qua là "quá an toàn," gần
  như đẹp đến mức đáng ngờ
- Nguyên nhân thật: hiệu ứng **right-censoring/seasoning** — phần lớn khoản vay cũ trong dữ liệu
  lịch sử đã **kết thúc "sạch"** trước khi kỳ quan sát khép lại, kéo tỷ lệ nợ xấu xuống thấp một
  cách máy móc — **không phải bằng chứng chất lượng tín dụng vượt trội**
- Xu hướng NPL 36 tháng gần nhất giảm dần về gần thời điểm hiện tại — đúng như dự đoán của hiệu
  ứng seasoning, không phải dấu hiệu rủi ro đang cải thiện thật

**Insight:**
- Một con số tĩnh, đẹp, tại **một thời điểm** không nói lên toàn bộ câu chuyện rủi ro — đặc biệt
  khi mẫu số (tổng dư nợ) quá lớn và ổn định để bất kỳ biến động nhỏ nào cũng khó nhận ra
- → **PCR 235,24% hôm nay chính là "tấm đệm" sẽ được kiểm chứng thật sự ở Slide 9**

**Hành động:**
- → **Không dừng ở việc "đọc" một con số đẹp — phải hỏi: con số đó bền vững đến đâu nếu điều
  kiện thay đổi?**

**Trực quan chính:** Ảnh chụp **Tab 1 — Portfolio Overview**; nhấn 2 chỉ số NPL Ratio và PCR
cùng dòng chú thích benchmark 2–5% đã có sẵn trên Tab, và biểu đồ xu hướng NPL 36 tháng.

**Gợi ý thuyết trình:**
- Mở bằng câu hỏi ngược: "Nếu chỉ nhìn 1 con số để biết danh mục có an toàn không, bạn chọn con
  số nào?"
- Nêu 2 số liệu chính, sau đó lật ngược bằng caveat seasoning — đây là khoảnh khắc "twist" đầu
  tiên của bài
- Chốt: đây là điểm khởi đầu, không phải kết luận cuối — cầu nối sang "vậy rủi ro thật sự đang ở
  đâu?"

---

## Slide 6 — Nghịch lý thâm niên

**Bối cảnh:**
- Phân khúc rủi ro theo **thâm niên làm việc (Tenure)** và **thu nhập** trên toàn bộ 307.511
  khách hàng
- Giả định kinh điển trong thẩm định tín dụng: thâm niên càng cao, thu nhập càng ổn định, rủi ro
  càng thấp — đây cũng là giả định nằm sau nhiều scorecard truyền thống

**Vấn đề:**
- Dữ liệu nói ngược lại: nhóm **thâm niên 7+ năm** có NPL Ratio **cao nhất toàn danh mục**, cao
  hơn cả nhóm mới đi làm dưới 1 năm

**Insight:**
- **7+ năm: NPL 0,68%** — gấp **1,64 lần** nhóm an toàn nhất (1–3 năm: NPL 0,41%); nhóm <1 năm
  đứng thứ 2 (0,58%), nhóm 3–7 năm ở giữa (0,48%)
- **Kiểm chứng độ tin cậy:** so sánh mẫu 15% và 100% dữ liệu — pattern **không suy yếu mà còn rõ
  hơn** (0,51% → 0,68%) → loại trừ khả năng đây chỉ là nhiễu thống kê của mẫu nhỏ
- Phát hiện đi kèm về thu nhập: NPL theo 4 bậc thu nhập chỉ trở nên **đơn điệu, đáng tin** (bậc
  thu nhập thấp nhất NPL 0,63% → bậc cao nhất 0,44%) sau khi mở rộng lên 100% dữ liệu — ở mẫu
  15% pattern này còn nhiễu, chưa đủ tin cậy để dùng làm luận điểm

**Hành động — quy trình đề xuất, không phải kết luận cuối cùng:**
- **Bước 1 (ngắn hạn):** kiểm định thống kê xem thâm niên còn giữ ý nghĩa dự báo hay không **sau
  khi đã kiểm soát biến thu nhập** — vì 2 biến này nhiều khả năng có tương quan, cần tách bạch
  trước khi kết luận
- **Bước 2:** nếu thâm niên vẫn có ý nghĩa độc lập → đề xuất **thử nghiệm A/B** giảm trọng số
  thâm niên trên một lô hồ sơ mới, so sánh hiệu quả trước/sau
- → **Không đề xuất dừng cho vay nhóm thâm niên cao — đây là tín hiệu để rà soát trọng số
  scorecard, không phải để loại trừ một phân khúc khách hàng**

**Trực quan chính:** Ảnh chụp **Tab 2 — Risk Segmentation**; nhấn biểu đồ NPL theo thâm niên,
thẻ "Highest Risk: 7+ years — 0.68%", và bảng NPL Risk Heatmap Income × Tenure.

**Gợi ý thuyết trình:**
- Đặt giả định trước, sau đó "lật" bằng số liệu — giữ nhịp bất ngờ
- Nhấn mạnh chi tiết rescale 15%→100% — đây là bằng chứng phát hiện *đáng tin*, không phải nhiễu,
  khác hẳn với phát hiện thu nhập (chỉ đáng tin sau khi có đủ dữ liệu)
- Kết thúc bằng quy trình hành động 2 bước cụ thể, không phải nhận xét chung chung

---

## Slide 7 — Một sản phẩm, hai kiểu "vỡ"

**Bối cảnh:**
- **12,8 triệu** quan sát chuyển nhóm nợ theo tháng, tách theo 2 sản phẩm: POS_CASH (vay mua
  hàng trả góp) và Credit Card (thẻ tín dụng)
- Downgrade Rate toàn danh mục: 0,46% · Upgrade Rate: 0,31%

**Vấn đề:**
- Hai sản phẩm cho hai tín hiệu **có vẻ mâu thuẫn nhau**: POS_CASH hạ nhóm thường xuyên hơn,
  nhưng thẻ tín dụng lại quá hạn dai dẳng hơn ở phần lớn thời gian quan sát — vậy sản phẩm nào
  mới thật sự "rủi ro hơn"?

**Insight:**
- **Downgrade Rate (tần suất hạ nhóm):** POS_CASH 0,53% so với Credit Card 0,29% — **gấp ~1,8
  lần**
- **Rolling 6-Month Severity (mức độ quá hạn trung bình 6 tháng gần nhất):** Credit Card cao hơn
  POS_CASH ở phần lớn lịch sử quan sát
- → Câu trả lời không phải "sản phẩm nào rủi ro hơn" mà là **hai kiểu rủi ro khác nhau**:
  POS_CASH suy giảm **nhanh và đột ngột**; Credit Card quá hạn **thấp nhưng dai dẳng, kéo dài**

**Hành động:**
- → **POS_CASH: đặt ngưỡng cảnh báo sớm theo tần suất — ví dụ thu hồi thực địa (field recovery)
  ngay khi DPD chạm mốc 15–30 ngày, trước khi kịp hạ nhóm**
- → **Credit Card: theo dõi số dư quá hạn mãn tính bằng công cụ tự động (ví dụ tự động điều
  chỉnh hạn mức tín dụng), không cần huy động đội thu hồi cứng — vì bản chất là rủi ro kéo dài,
  không phải rủi ro cấp tính**

**Trực quan chính:** Ảnh chụp **Tab 3 — NPL Migration**; nhấn bảng Migration Matrix và biểu đồ
Rolling 6-Month Severity theo Product Type.

**Trực quan phụ (mô tả nội dung, chưa thiết kế):** Bảng so sánh 2 cột (POS_CASH vs Credit Card)
× 2 hàng (Downgrade Rate, Rolling Severity) để làm rõ "tần suất" khác "mức độ sâu."

**Gợi ý thuyết trình:**
- Nêu rõ đây từng là điểm gây bối rối khi phân tích ban đầu — sau đó giải thích bằng 2 khái niệm
  khác nhau, thể hiện tư duy phân tích cẩn trọng
- Đưa hành động cụ thể theo từng sản phẩm ngay tại slide, không để khán giả tự suy luận

---

## Slide 8 — Bắt bệnh trước khi phát bệnh

**Bối cảnh:**
- Nhắc lại: hệ thống Nhóm nợ theo Thông tư 31/2024 chỉ gắn cờ khi khoản vay đã quá hạn **≥ 91
  ngày** (Nhóm 3+) — đây là "vách đá" đã nêu ở Slide 2
- Áp dụng `PD_Score` (Slide 4) để xếp hạng rủi ro **ngay trong lúc khách hàng vẫn đang ở Nhóm
  1–2**, tức trước khi hệ thống thống kê chính thức nhìn thấy vấn đề

**Vấn đề:**
- Hàng chục nghìn khách hàng vẫn đang **"trông khỏe mạnh"** trên báo cáo Nhóm nợ chính thức,
  nhưng theo xếp hạng của mô hình lại mang rủi ro cao nhất danh mục — nếu chỉ dùng hệ thống Nhóm
  nợ, nhóm này **hoàn toàn không được nhìn thấy** cho đến khi họ tự rơi vào Nhóm 3

**Insight:**
- **30.585 khách hàng** thuộc top decile rủi ro (10% rủi ro cao nhất theo `PD_Score`), vẫn đang
  ở Nhóm 1–2
- Dư nợ liên quan: **13,72 tỷ đồng** (~7,4% tổng danh mục) · hệ số rủi ro trung bình gấp **1,4
  lần** danh mục
- Trong đó **501 khách hàng đã ở Nhóm 2** (dư nợ ~269,38 triệu đồng, hệ số rủi ro trung bình
  0.6827) — nhóm này có ít "đường băng" nhất trước khi có thể bị hạ xuống Nhóm 3; **30.084 khách
  hàng còn lại vẫn ở Nhóm 1** (dư nợ ~13,45 tỷ đồng)
- Nếu toàn bộ watchlist bị hạ xuống Nhóm 3, phần dự phòng bổ sung cần trích thêm ước tính
  **~2,74 tỷ đồng** (chi tiết theo từng kịch bản ở Slide 12)

**Hành động:**
- → **Ưu tiên tiếp cận 501 khách Nhóm 2 trước (do có ít thời gian phản ứng nhất), sau đó mới
  đến nhóm Decile 10 trong Nhóm 1 (30.084 khách, khối lượng lớn hơn nhưng ít cấp bách hơn)**
- Giới hạn cần nhắc lại: `PD_Score` là **công cụ xếp hạng**, không phải xác suất vỡ nợ đã hiệu
  chỉnh — decile cao **không đồng nghĩa** "chắc chắn vỡ nợ," mà là "cần được ưu tiên xem xét
  trước những khách hàng khác"

**Trực quan chính:** Ảnh chụp **Tab 4 — EWS Watchlist**; nhấn 4 thẻ số liệu đầu tab và bảng
Watchlist Summary by Current Group (G1 vs G2).

**Gợi ý thuyết trình:**
- Định vị đây là bước "từ mô tả sang hành động" của cả dự án — nối lại rõ ràng với hạn chế của
  hệ thống Nhóm nợ đã nêu ở Slide 2
- Đọc rõ 2 nhóm con (G1 30.084 vs G2 501) để khán giả hiểu ngay logic ưu tiên, không chỉ đọc tổng
  30.585
- Kết bằng đúng 1 caveat quan trọng nhất (PD_Score không phải xác suất thật)

---

## Slide 9 — Con số đáng lo nhất dự án

**Bối cảnh:**
- Kịch bản kiểm tra sức chịu đựng: chỉ **5%** dư nợ đang tốt (Nhóm 1–2, tổng cộng 183,22 tỷ đồng
  đủ điều kiện) chuyển sang Nhóm 3 (mức trích lập cụ thể 20% theo Nghị định 86)

**Vấn đề:**
- Nếu chỉ theo dõi NPL Ratio, mọi thứ **trông vẫn ổn**: 0,54% → 5,51% (+4,97 điểm %) — biến
  động có vẻ nhỏ, dễ khiến người đọc báo cáo yên tâm nhầm

**Insight — đọc từng bước một:**
- Nhưng **PCR sụp từ 235,24% xuống còn 41,01%** — giảm **194,23 điểm %**, chỉ với 1 kịch bản
  shock 5%
- **Vì sao lại chênh lệch lớn đến vậy — hiệu ứng mẫu số:**
  - NPL Ratio = Nợ xấu ÷ **Tổng dư nợ**. Tổng dư nợ là 184,21 tỷ đồng — rất lớn, gần như không
    đổi dù bao nhiêu khoản vay chuyển nhóm → tỷ lệ này **nhúc nhích rất chậm**
  - PCR = Tổng trích lập ÷ **Dư nợ nợ xấu**. Dư nợ nợ xấu ở baseline chỉ 990,94 triệu đồng —
    **rất nhỏ**. Khi bị shock 5%, dư nợ nợ xấu tăng lên khoảng **10 lần** (lên ~10,2 tỷ đồng),
    trong khi tử số (Tổng trích lập) chỉ tăng vừa phải, từ 2,33 lên 4,16 tỷ đồng (vì Nhóm 3 chỉ
    cần trích 20%, không phải 100% như Nhóm 5)
  - Mẫu số nhỏ + tăng trưởng tương đối lớn = **tỷ lệ sụp rất nhanh**
- → **NPL Ratio là đồng hồ đo chậm, dễ gây "yên tâm giả" vì mẫu số quá lớn và ổn định; PCR mới
  là tín hiệu cảnh báo sớm thật sự trên cùng một sự kiện — theo dõi một mình NPL Ratio là đang
  theo dõi sai đồng hồ đo**

**Hành động:**
- → **Dùng công cụ này để mô phỏng thay đổi cơ cấu danh mục cho hội đồng rủi ro tín dụng —
  KHÔNG dùng để dự báo kinh tế vĩ mô hay đưa ra mốc thời gian cụ thể** khi nào việc chuyển nhóm
  sẽ xảy ra (dự án không tích hợp dữ liệu lãi suất/vĩ mô — xem Slide 13)
- Khuyến nghị vận hành: đưa PCR theo kịch bản shock 5% thành **chỉ số theo dõi định kỳ** song
  song với PCR baseline, thay vì chỉ báo cáo PCR tại một thời điểm

**Trực quan chính:** Ảnh chụp **Tab 5 — Stress Testing**; nhấn 3 thẻ số liệu đầu tab (Stressed
NPL Ratio / Coverage / Provisioning) và biểu đồ Baseline vs. Stressed Scenario.

**Trực quan phụ (mô tả nội dung, chưa thiết kế):** So sánh song song 2 công thức tỷ lệ — NPL
Ratio (mẫu số lớn, ổn định) và PCR (mẫu số nhỏ, tăng mạnh khi shock) — có thể trình bày dạng 2
khối công thức đặt cạnh nhau, mỗi khối chú thích rõ tử số/mẫu số và mức thay đổi.

**Gợi ý thuyết trình:**
- Đây là slide trọng tâm của toàn bài — dành thời gian nhiều nhất, nói chậm
- Đọc chậm 2 con số đối lập: +4,97 điểm % so với −194,23 điểm % — để khoảng lặng sau khi đọc
- Giải thích hiệu ứng mẫu số bằng ngôn ngữ thường, đi từng bước theo đúng thứ tự ở trên, tránh
  dồn công thức
- Chốt rõ ranh giới sử dụng: mô phỏng cơ cấu, không phải dự báo có mốc thời gian

---

## Slide 10 — Đây không phải giả định

**Bối cảnh:**
- Cùng khung Thông tư 31/2024 & Nghị định 86/2024, nhìn sang số liệu **công bố thật** của BIDV
  (báo cáo tài chính H1/2026, ĐHĐCĐ tháng 4/2026)

**Vấn đề:**
- Nếu CreditPulse chỉ dừng ở dữ liệu mô phỏng (Home Credit), câu hỏi hiển nhiên nhất mà bất kỳ
  ai cũng sẽ hỏi là: *"Vậy điều này liên quan gì đến một ngân hàng thật?"*

**Insight:**
- **Nhóm 3 của BIDV tăng +168,3%** trong H1/2026 (4.474 → 12.003 tỷ đồng), trong khi **Nhóm 5
  chỉ tăng +2,3%** cùng kỳ → áp lực tập trung ở nợ **mới hình thành**, đúng nhóm mà một hệ thống
  EWS được thiết kế để bắt sớm — không phải nợ cũ đã mất vốn từ lâu
- **PCR của BIDV giảm còn ~75,9%** (từ mức ~100% cuối 2025) — cùng **cơ chế sụp đổ** vừa mô
  phỏng ở Slide 9, nhưng đang xảy ra **thật, ngoài đời**, không phải kịch bản giả định
- Tham chiếu ngành (số liệu báo chí, chưa đối chiếu báo cáo kiểm toán): Vietcombank ~279%,
  VietinBank ~134%, BIDV ~76% — trên số liệu thô, đệm dự phòng của BIDV mỏng hơn đáng kể 2 ngân
  hàng còn lại, nhưng **cần thận trọng**: PCR không phản ánh *cơ cấu* chất lượng nợ — Nhóm 3 tăng
  mạnh trong khi Nhóm 5 gần như không đổi có thể là nợ mới, dễ thu hồi hơn nợ cũ đã mất vốn lâu

**Hành động:**
- → **Phương pháp luận (EWS, migration matrix, stress test theo Nghị định 86) chuyển giao được
  dù dữ liệu nền khác nhau — đây là "cùng một dạng vấn đề," không phải sự trùng hợp ngẫu nhiên**
- Giới hạn cần nêu rõ, không rút gọn: đây là **chuyển giao phương pháp, không phải benchmark đã
  kiểm chứng** — khác tổ chức, khác cơ cấu nợ, khác nguồn dữ liệu; số liệu BIDV cần đối chiếu lại
  báo cáo tài chính kiểm toán trước khi trích dẫn chính thức trong bất kỳ văn bản nào

**Trực quan chính:** Ảnh chụp **Tab 6B — Strategic Alignment (BIDV Context)**; nhấn khối "Scope
& Sourcing" và 2 thẻ số liệu Group 3 Spike / Provision Coverage.

**Gợi ý thuyết trình:**
- Đây là điểm "nâng cược" của cả bài — nối insight mô phỏng với thực tế đang diễn ra, nên đọc
  chậm và rõ
- Đọc nguyên văn phần lưu ý phạm vi/nguồn số liệu — không rút gọn phần này dù ở bối cảnh nào
- Nhấn mạnh: giá trị nằm ở *phương pháp có thể chuyển giao*, không phải ở việc khẳng định BIDV
  nên dùng đúng những con số minh họa trong dự án này

---

## Slide 11 — Ba hành động ưu tiên: triển khai thế nào

**Mục tiêu slide:** chuyển toàn bộ 6 phát hiện (Slide 5–10) thành 3 hành động có thể giao việc
ngay — mỗi hành động nêu rõ làm gì, ai chịu trách nhiệm, làm theo trình tự nào.

**01 — Tiếp cận chủ động theo EWS** *(Quick Win)*
- **Làm gì:** liên hệ 30.585 khách trong watchlist, theo đúng thứ tự ưu tiên đã nêu ở Slide 8
- **Trình tự:** bắt đầu với 501 khách Nhóm 2 trước, sau đó mở rộng sang Decile 10 của Nhóm 1
- **Đơn vị thực hiện đề xuất:** Khối Quan hệ khách hàng/Thu hồi nợ, phối hợp Khối Rủi ro tín
  dụng để cung cấp danh sách cập nhật theo `EWS_Flag`
- **Chỉ số theo dõi:** tỷ lệ chuyển nhóm thật sự của nhóm được tiếp cận, so sánh với 1 nhóm đối
  chứng không được tiếp cận (control group) — để đo hiệu quả outreach thật, không chỉ dựa vào
  ước tính minh họa

**02 — Rà soát trọng số thâm niên trong scorecard** *(Quick Win)*
- **Làm gì:** kiểm định lại vai trò của biến thâm niên sau khi kiểm soát biến thu nhập (theo
  đúng quy trình 2 bước đã nêu ở Slide 6)
- **Đơn vị thực hiện đề xuất:** Khối Mô hình rủi ro (Model Risk)/Thẩm định tín dụng
- **Điều kiện để đi tiếp:** chỉ triển khai thử nghiệm A/B nếu bước kiểm định thống kê xác nhận
  thâm niên vẫn có ý nghĩa độc lập sau khi loại trừ ảnh hưởng của thu nhập

**03 — Phân hóa giám sát theo sản phẩm** *(Strategy Bet)*
- **Làm gì:** tách chiến lược giám sát POS_CASH và Credit Card theo đúng 2 kiểu rủi ro ở Slide 7
  — ngưỡng cảnh báo tần suất (DPD 15–30) cho POS_CASH; theo dõi số dư mãn tính tự động cho thẻ
  tín dụng
- **Đơn vị thực hiện đề xuất:** Khối Sản phẩm Vay tiêu dùng & Thẻ, phối hợp Khối Vận hành thu hồi
- **Vì sao xếp Strategy Bet, không phải Quick Win:** cần xây lại quy trình thu hồi theo từng sản
  phẩm — chi phí triển khai cao hơn 2 hành động trên, nhưng tác động cấu trúc lâu dài hơn

**Lưu ý về cách xếp loại:** việc xếp Quick Win/Strategy Bet là **đánh giá chủ quan có căn cứ dữ
liệu**, dựa trên mức độ dữ liệu đã sẵn có và tốc độ triển khai — không phải một công thức tính
tự động. Nói thẳng điều này là thể hiện sự trung thực, không phải điểm yếu của đề xuất.

**Điểm mấu chốt:**
- → **3 hành động đã có đủ: ai làm, làm gì trước, và điều kiện để đi tiếp — sẵn sàng để giao
  việc ngay sau cuộc họp này**

**Trực quan chính:** Ảnh chụp **Tab 6A — Recommendations**; nhấn khung Impact vs. Effort Matrix
và 3 thẻ phát hiện đầu tab đã có sẵn trên Tab.

**Gợi ý thuyết trình:**
- Trình bày lần lượt từng hành động theo đúng cấu trúc: làm gì → ai làm → trình tự/điều kiện
- Không bỏ qua phần "lưu ý về cách xếp loại" — đây là điểm thể hiện sự trung thực, thường được
  hỏi ngay sau khi trình bày

---

## Slide 12 — Định lượng cơ hội & đề xuất pilot cụ thể

**Bối cảnh:**
- Hành động 01 (EWS outreach) có thể định lượng được quy mô cơ hội — nhưng cần phân biệt rõ
  "quy mô cơ hội" và "kết quả cam kết"

**Vấn đề:**
- Chưa có số liệu đo lường hiệu quả outreach thật (chưa từng triển khai) — nếu trình bày số tiền
  tiết kiệm như một cam kết, đó là overstate kết quả

**Insight** — bảng minh họa theo tỷ lệ can thiệp thành công (chỉ là ước tính toán học, không phải
dự báo):

| Tỷ lệ can thiệp thành công | Dự phòng có thể tránh (VND) |
|---:|---:|
| 25% | 686,09 triệu |
| 50% | 1,37 tỷ |
| 75% | 2,06 tỷ |
| 100% | 2,74 tỷ |

- Bảng trên áp tỷ lệ can thiệp giả định lên đúng con số dư nợ watchlist đã kiểm chứng (13,72 tỷ
  đồng, Slide 8) — **không phải** kết quả đo được từ một chiến dịch thật

**Hành động — đề xuất pilot cụ thể để có số liệu thật thay thế bảng ước tính trên:**
- **Đối tượng pilot:** 501 khách hàng đã ở Nhóm 2 — nhóm nhỏ, cấp bách nhất, dễ đo lường và theo
  dõi trong thời gian ngắn
- **Thời gian đo lường đề xuất:** 1 quý, đủ để quan sát khách hàng có chuyển nhóm hay không sau
  khi được tiếp cận
- **Thiết kế đo lường:** so sánh tỷ lệ chuyển nhóm của nhóm được tiếp cận với nhóm đối chứng
  cùng đặc điểm nhưng chưa được tiếp cận trong cùng kỳ
- **Quyết định cần lãnh đạo phê duyệt ngay hôm nay:** cho phép triển khai pilot trên 501 khách
  hàng này trong quý tới, với ngân sách/nhân sự outreach ở quy mô nhỏ tương ứng — **trước khi**
  cam kết bất kỳ ngân sách nào cho việc mở rộng ra toàn bộ 30.585 khách hàng

**Điểm mấu chốt:**
- → **Không đề xuất "tin vào bảng ước tính" — đề xuất pilot có kiểm soát để có số liệu thật, rồi
  mới quyết định quy mô đầu tư tiếp theo**

**Trực quan chính:** Bảng minh họa theo tỷ lệ can thiệp ở trên — có sẵn nguyên bản trên **Tab
6A — Recommendations** (khung "Provisioning Avoided by Watchlist Interception Rate").

**Gợi ý thuyết trình:**
- Đọc rõ bảng là "ước tính minh họa," lặp lại cụm này ít nhất 1 lần để tránh hiểu nhầm thành cam
  kết
- Kết bằng đúng 1 câu hỏi cần lãnh đạo trả lời ngay: có phê duyệt pilot 501 khách hàng hay không

---

## Slide 13 — Giới hạn & nguyên tắc trung thực của dự án

**Mục tiêu slide:** giúp người ra quyết định biết chính xác nên tin số liệu nào ở mức độ nào,
trước khi dùng làm căn cứ hành động.

| Giới hạn | Ý nghĩa/Ảnh hưởng | Đã xử lý thế nào trong dự án |
|---|---|---|
| Home Credit là **bộ dữ liệu proxy** | Không phải dữ liệu khách hàng thật của BIDV/VietinBank | Toàn bộ số liệu Tab 1–5 được gắn nhãn rõ là mô phỏng; chỉ Tab 6B đối chiếu với số liệu BIDV thật |
| Mọi mốc thời gian trong dữ liệu là **mốc tương đối**, không có lịch thật | Không thể ghép với dữ liệu lãi suất/vĩ mô theo thời gian thực | Stress Test (Slide 9) được định vị là mô phỏng **thay đổi cơ cấu danh mục**, không phải dự báo vĩ mô có mốc thời gian |
| NPL 0,54% chịu ảnh hưởng **seasoning/right-censoring** | Không phải bằng chứng chất lượng tín dụng vượt trội | Nêu rõ ngay từ Slide 5, không để đến cuối bài mới nhắc |
| `PD_Score` **không phải xác suất đã hiệu chỉnh** | Không được diễn giải là "% chắc chắn vỡ nợ" | Chỉ dùng để xếp hạng/thập phân vị (decile) — nhắc lại ở cả Slide 4 và Slide 8 |
| Dữ liệu **bureau** (lịch sử tín dụng ngoài hệ thống) không nằm trong mô hình cuối | Mô hình chỉ dựa trên hành vi nội bộ Home Credit | Loại khỏi view tổng hợp cuối cùng ngay từ giai đoạn thiết kế, không phải bị bỏ sót |
| Tab 2 (theo phân khúc, nhìn lại lịch sử) và Tab 4 (theo cá nhân, hướng tới tương lai) đưa ra 2 kết luận **khác góc nhìn** về thâm niên | Không nên gộp "nhóm rủi ro nhất trung bình" với "khách hàng rủi ro cao nhất ngay bây giờ" | Nêu tách bạch ở cả Slide 6 và Slide 8, không gộp thành 1 kết luận nghe "gọn" hơn |
| Tab 6B là **chuyển giao phương pháp**, không phải benchmark | Không nên trích dẫn số liệu BIDV trong dự án này như số liệu chính thức | Nhắc lại nguyên văn cảnh báo phạm vi/nguồn ở Slide 10 |

**Điểm mấu chốt:**
- → **Mọi giới hạn ở trên được viết vào dự án TRƯỚC khi có ai hỏi — đó là sự khác biệt giữa một
  giới hạn được chủ động công bố và một lỗ hổng bị phát hiện sau**

**Trực quan:** Bảng ở trên là trực quan chính, không cần ảnh chụp Tab bổ sung.

**Gợi ý thuyết trình:**
- Không đọc hết từng dòng nếu thời gian hạn chế — chọn 2–3 dòng quan trọng nhất tuỳ đối tượng
  nghe (VD: với CFO nhấn dòng PCR/PD_Score; với đội thẩm định nhấn dòng thâm niên)
- Nhấn mạnh đây là slide thể hiện **năng lực tự đánh giá**, không phải slide "xin lỗi trước"

---

## Slide 14 — Kết luận & quyết định cần phê duyệt

**Tóm tắt hành trình:**
- Slide 2–4: bối cảnh ngành, cách dữ liệu và mô hình được xây dựng & kiểm chứng
- Slide 5–9: 5 phát hiện chính từ dữ liệu, từ "con số đẹp cần đọc kỹ" đến "con số đáng lo nhất
  dự án"
- Slide 10: bằng chứng những phát hiện này đang phản ánh đúng thực tế ngoài đời tại BIDV
- Slide 11–12: 3 hành động cụ thể, có đơn vị thực hiện, có điều kiện triển khai rõ ràng
- Slide 13: giới hạn được chủ động công bố, không chờ bị hỏi mới thừa nhận

**3 quyết định cần lãnh đạo phản hồi ngay hôm nay:**
1. Có phê duyệt **pilot outreach trên 501 khách hàng Nhóm 2** trong quý tới không? (Slide 12)
2. Có đồng ý để Khối Mô hình rủi ro **kiểm định lại trọng số thâm niên** trong scorecard hiện
   hành không? (Slide 6, Slide 11)
3. Có cần **theo dõi định kỳ PCR theo kịch bản shock 5%** song song với PCR baseline trong báo
   cáo rủi ro hàng tháng/quý không? (Slide 9)

**Điểm mấu chốt:**
- → **Đây không phải một bài trình bày "đã tìm ra điều gì" — mà là một đề xuất có thể giao việc
  ngay sau cuộc họp này**

**Trực quan:** Nhắc lại 4 từ khóa **Bối cảnh – Vấn đề – Insight – Hành động** từ Slide 1 để khép
vòng trình bày; kèm thông tin liên hệ (Nguyễn Thanh Thảo).

**Gợi ý thuyết trình:**
- Đọc đúng 3 câu hỏi quyết định, chờ phản hồi từng câu thay vì gộp chung
- Mời câu hỏi, chủ động nêu sẵn sàng đi sâu bất kỳ phần kỹ thuật nào (SQL, mô hình, logic trích
  lập) nếu được hỏi thêm

---

## Ghi chú tổng — chưa xử lý ở tài liệu này (để sau)

- Màu sắc, font, bố cục từng slide, cách trình bày trực quan cụ thể
- Phần thiết kế các trực quan phụ (mô tả nội dung ở trên, chưa vẽ)
- Bảng đầy đủ 9 lỗi kỹ thuật và chi tiết benchmarking model (IV đầy đủ, hệ số WoE, feature
  importance LightGBM) hiện chỉ được nhắc gọn trong Slide 3–4 — nếu cần chuẩn bị sâu cho phần
  hỏi đáp kỹ thuật, có thể tách thành 1 phụ lục riêng, chưa đưa vào 14 slide chính để giữ đúng
  giới hạn đã thống nhất
