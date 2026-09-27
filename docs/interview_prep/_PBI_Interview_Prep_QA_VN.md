# CreditPulse — Bộ 60 Câu Hỏi Phỏng Vấn (Bản Tiếng Việt)

**Lưu ý về cách trình bày:** Bản dịch này được rút gọn thành gạch đầu dòng (bullet points) thay
vì đoạn văn dài, để dễ ôn tập và ghi nhớ trước phỏng vấn — kể cả 45 câu gốc lẫn 15 câu mới. Tên
Tab, tên biến, tên hàm/công cụ (MySQL, Python, DAX, `PD_Score`, `EWS_Flag`, `Tab 1`–`Tab 6`,
v.v.) được **giữ nguyên tiếng Anh** vì đó là tên thật trong dự án. Thuật ngữ chuyên ngành ngân
hàng quan trọng được ghi **song ngữ** (Anh – Việt) ở lần xuất hiện đầu tiên trong mỗi phần.

## Bảng thuật ngữ nhanh (song ngữ)

| English | Tiếng Việt |
|---|---|
| Non-Performing Loan (NPL) | Nợ xấu |
| Provisioning / Provision | Trích lập dự phòng |
| Specific Provision | Dự phòng cụ thể |
| General Provision | Dự phòng chung |
| Provision Coverage Ratio (PCR) | Tỷ lệ bao phủ nợ xấu |
| Debt Group (Nhóm 1–5) | Nhóm nợ (Nhóm 1: Đủ tiêu chuẩn, Nhóm 2: Cần chú ý, Nhóm 3: Dưới tiêu chuẩn, Nhóm 4: Nghi ngờ, Nhóm 5: Mất vốn) |
| Migration / Downgrade / Upgrade | Chuyển nhóm nợ / Hạ nhóm / Nâng nhóm |
| Early Warning System (EWS) | Hệ thống cảnh báo sớm |
| Watchlist | Danh sách theo dõi/cảnh báo |
| Stress Test | Kiểm tra sức chịu đựng (stress test) |
| Probability of Default (PD) | Xác suất vỡ nợ |
| Capital Adequacy Ratio (CAR) | Tỷ lệ an toàn vốn |
| Net Interest Margin (NIM) | Biên lãi ròng |
| CASA | Tiền gửi không kỳ hạn |
| Loan-to-Deposit Ratio (LDR) | Tỷ lệ cho vay/huy động |
| Out-of-fold | Ngoài mẫu huấn luyện (chấm điểm không dùng chính mẫu đó để train) |
| Weight of Evidence (WoE) | Trọng số bằng chứng |
| Data Leakage | Rò rỉ dữ liệu |
| Calibration | Hiệu chỉnh xác suất |
| Decile | Thập phân vị |
| State Bank of Vietnam (SBV) | Ngân hàng Nhà nước Việt Nam (NHNN) |
| Exposure | Dư nợ tín dụng |
| Tenure (employment) | Thâm niên làm việc |

---

## Phần 1 — DA Lead (Trưởng nhóm Phân tích Dữ liệu)

### Dễ

**Q1. Trình bày pipeline dữ liệu của bạn từ đầu đến cuối?**
- MySQL: star schema — `dim_client`, `dim_previous_loan`, `dim_month_relative`, `fact_loan_snapshot`, `fact_installment_behavior`
- 2 view chính: `vw_loan_monthly_status` (~13.8M dòng, tính `sbv_debt_group`, `previous_month_debt_group` bằng `LAG()`, `rolling_6m_max_dpd` bằng window function) và `vw_client_risk_features` (307,511 khách hàng)
- Python (pandas + LightGBM): feature engineering, WoE binning, chấm điểm PD **out-of-fold** → xuất `portfolio_reporting_base.csv` (`PD_Score`, `Specific_Provision`, `General_Provision`, `Total_Provision`, `EWS_Flag`)
- Power BI: 6 Tab, đo lường bằng DAX

**Q2. Tỷ lệ nợ xấu (NPL Ratio) là bao nhiêu và tính thế nào?**
- **0.54%** = NPL Exposure (990,936,526.50 VND, Nhóm 3–5) / Total Exposure (184,207,084,195.50 VND)
- Thấp hơn mốc benchmark 2–5% (Tab 1) — nhưng lưu ý đây là dữ liệu cho vay tiêu dùng đã xử lý (Home Credit), không phải sổ sách thật của ngân hàng

**Q3. Hệ thống Nhóm 1–5 lấy từ đâu?**
- Theo Thông tư 31/2024/TT-NHNN — Đủ tiêu chuẩn / Cần chú ý / Dưới tiêu chuẩn / Nghi ngờ / Mất vốn
- Map dữ liệu DPD (days past due) thô của Home Credit sang khung phân loại này → dùng đúng ngôn ngữ quy định của ngân hàng Việt Nam

**Q4. `PD_Score` là gì, model train thế nào?**
- LightGBM, `class_weight='balanced'` (tỷ lệ vỡ nợ thật chỉ ~8%, nếu không cân bằng model sẽ đoán "không vỡ nợ" cho tất cả)
- Chấm điểm **out-of-fold** qua `cross_val_predict` → không khách hàng nào được model "đã thấy" chấm điểm chính họ → xếp hạng trung thực, không bị thổi phồng

**Q5. Tại sao Migration Matrix dùng bảng thay vì biểu đồ?**
- Bảng chuyển nhóm (hàng = tháng trước, cột = tháng hiện tại) là công cụ thật mà ủy ban tín dụng dùng — mỗi ô là con số kiểm tra được
- Biểu đồ sẽ làm mờ chi tiết từng ô (VD: G3→G4: 5,183 khoản vay)

### Trung bình

**Q6. Kể 1 lỗi thật bạn phát hiện và sửa?**
- **DAX BLANK() bug:** DAX coi `BLANK()` = 0 khi so sánh → Downgrade Rate (Tab 3) bị thổi phồng ~16 lần vì tháng không có giao dịch bị tính là "0 downgrade" thay vì bị loại → sửa bằng `NOT ISBLANK()`
- **Grain bug:** `current_debt_group` mặc định về Nhóm 1 cho khoản vay đã đóng do cutoff tháng `-1` cứng → sửa bằng cách lấy tháng cuối thật của từng khoản vay + loại `NAME_CONTRACT_STATUS = 'Completed'`

**Q7. Tại sao Tab 1 dùng "% of Total Book" thay vì NPL ratio theo từng nhóm?**
- NPL ratio theo nhóm là **định nghĩa lặp lại chính nó** — Nhóm 3 sẽ luôn ra 100% (vì định nghĩa Nhóm 3 = nợ xấu)
- `% of Total Book` (VD: Nhóm 1 = 98.77%, Nhóm 5 = 0.46%) mới thật sự cho thấy phân bổ rủi ro

**Q8. `PD_Score` có phải xác suất vỡ nợ thật không?**
- **Không** — vì `class_weight='balanced'`, PD_Score trung bình ~0.47 dù tỷ lệ vỡ nợ thật chỉ ~8%
- Đây là công cụ **xếp hạng** (Decile 10 rủi ro hơn Decile 1 thật sự), không phải xác suất đã hiệu chỉnh (**calibration**) — nếu cần xác suất thật cần thêm bước Platt scaling/isotonic regression

**Q9. Rescale từ 15% lên 100% dữ liệu có ý nghĩa gì?**
- Không chỉ là "nhiều dòng hơn" — phát hiện bug thật: MySQL GUI export bị treo ở view ~13.8M dòng → sửa bằng `CREATE TABLE ... AS SELECT` rồi `SELECT ... INTO OUTFILE`
- Kết quả cũng **củng cố** 2 phát hiện: xu hướng NPL theo thu nhập từ nhiễu → thành đơn điệu rõ (Q1 0.63% → Q4 0.44%); tỷ lệ thâm niên giữ nguyên mức ~1.6–1.7×

**Q10. Watchlist Client Count ban đầu sai chỗ nào?**
- Trả về toàn bộ Nhóm 1 (hàng trăm nghìn) thay vì đúng 30,585 khách EWS
- Sửa bằng đo lường DAX riêng, cố định filter `EWS_Flag = 1`

### Khó

**Q11. Nếu Downgrade Rate tăng 5–10%, điều gì xảy ra?**
- Cần hỏi rõ **tương đối hay tuyệt đối** trước — khác nhau tới 5 lần về mức độ nghiêm trọng
- Tương đối: 0.46% → ~0.48–0.51% (biến động bình thường)
- Tuyệt đối (+5–10 điểm %): 0.46% → 5.46–10.46% (kịch bản gần giống Tab 5 mô phỏng ở shock 5%: NPL Ratio → 5.51%, PCR giảm 194.23 điểm %)
- Luôn làm rõ thay vì đoán — đây chính là loại nhầm lẫn từng gây ra bug BLANK()

**Q12. Vì sao chọn "PCR giảm 194.23 điểm %" làm chỉ số nổi bật thay vì CAR?**
- Dự án **không** tích hợp dữ liệu CAR/vốn (ngoài phạm vi)
- PCR nhạy hơn vì mẫu số (NPL Exposure) rất nhỏ ở baseline (990.9M) → shock nhỏ cũng khiến tỷ lệ sụt mạnh — đây là con số kịch tính nhất mà dữ liệu thật sự chứng minh được

**Q13. Tab 2 nói thâm niên 7+ năm rủi ro nhất; Tab 4 lại có nhiều khách PD cao nhất ở thâm niên 1–3 năm. Mâu thuẫn không?**
- Không — hai góc nhìn khác nhau: Tab 2 là **tổng hợp lịch sử** (nhóm nào có tỷ lệ NPL cao nhất trong quá khứ), Tab 4 là **xếp hạng cá nhân, hướng tới tương lai** (ai đang rủi ro nhất ngay bây giờ)
- Không nên gộp "nhóm rủi ro nhất trung bình" với "điểm rủi ro cá nhân cao nhất"

**Q14. Downgrade Rate nói POS_CASH rủi ro hơn; Rolling Severity lại cho thấy credit card DPD cao hơn phần lớn thời gian. Giải thích?**
- Đây là điểm mở (open item) chưa giải quyết hoàn toàn, nên nói thẳng thay vì né tránh
- Downgrade Rate = **tần suất** chuyển nhóm xấu hơn (POS_CASH 0.53% vs credit card 0.29%)
- Rolling Severity = **mức độ sâu** của nợ quá hạn trung bình — credit card dai dẳng, mức thấp kéo dài; POS_CASH suy giảm nhanh, đột ngột hơn
- Hai dạng rủi ro khác nhau, không phải "hai tín hiệu đồng thuận"

**Q15. Với nhiều loại khách hàng (thâm niên/thu nhập/sản phẩm), hành động phân tích cụ thể cho từng nhóm?**
- **Thâm niên 7+ năm:** NPL cao nhất (0.68%) nhưng model chưa xếp hạng rủi ro cá nhân cao nhất → kiểm tra lại đặc trưng model có đang bỏ sót yếu tố liên quan tới thâm niên
- **Thu nhập Q1 (<112.5K), 22.98% sổ sách:** NPL cao nhất theo thu nhập (0.63%) → ưu tiên theo dõi EWS
- **POS_CASH:** downgrade nhanh nhất (0.53%, 1.8× credit card) → can thiệp sớm (DPD 15–30)
- **Credit card, DPD thấp dai dẳng:** không phải vấn đề tốc độ, mà quản lý hạn mức tự động thay vì thu hồi trực tiếp
- **EWS Nhóm 2 (501/30,585 khách):** ưu tiên số 1 — gần Nhóm 3 nhất, ít thời gian nhất

---

## Phần 2 — Head of Division (Trưởng Bộ phận/Khối)

### Dễ

**Q16. Trong 1 phút, dự án này là gì và tại sao quan trọng?**
- 6 Tab phân tích rủi ro tín dụng, 307,511 khách hàng thật (Home Credit/Kaggle), áp theo quy định thật của SBV (Thông tư 31/2024, Nghị định 86/2024)
- Trả lời 6 câu hỏi cốt lõi: sổ sách khỏe không, rủi ro tập trung đâu, rủi ro chuyển biến thế nào theo thời gian, có thể cảnh báo sớm không, dự phòng chịu đựng được sốc không, và nên hành động gì

**Q17. Phát hiện quan trọng nhất toàn dashboard?**
- Tab 5: shock di chuyển 5% dư nợ đang tốt (performing) khiến **PCR giảm 194.23 điểm %** (235.24% → 41.01%), trong khi NPL Ratio chỉ tăng 4.97 điểm % (0.54% → 5.51%)
- Chỉ số mọi người kỳ vọng thay đổi (NPL Ratio) gần như đứng yên; chỉ số thật sự báo hiệu rủi ro (PCR) sụp đổ

**Q18. Vì sao bán lẻ quan trọng với BIDV?**
- Bán lẻ chiếm **47.4%** tổng dư nợ BIDV cuối 2025 (công bố ĐHĐCĐ tháng 4/2026)
- BIDV đang tích cực số hóa mảng này — ra mắt BIDV Home & MyShop Pro (tháng 8/2026), phục vụ hộ kinh doanh/tiểu thương

**Q19. Nói gì với trưởng chi nhánh về EWS Watchlist?**
- 30,585 khách hàng (30,084 Nhóm 1 + 501 Nhóm 2), đang tốt nhưng bị model xếp top decile rủi ro, tổng dư nợ 13.72bn (7.45% sổ sách)
- Ưu tiên liên hệ trước khi có dấu hiệu trễ hạn — bắt đầu từ 501 khách Nhóm 2 vì gần Nhóm 3 nhất

**Q20. Migration Matrix dùng thực tế thế nào?**
- Bảng xác suất chuyển nhóm thật — thay vì chỉ biết "NPL ratio = X%" tại 1 thời điểm, biết chính xác dòng chảy: G1→G1 12,518,269; G1→G2 43,038... → dự báo xu hướng tốt hơn snapshot tĩnh

### Trung bình

**Q21. Downgrade Rate tăng 5–10%/tháng, bạn làm gì, theo thứ tự ưu tiên?**
- Xác định tương đối hay tuyệt đối trước
- Kiểm tra Migration Matrix & Product Type Summary — tập trung 1 sản phẩm (POS_CASH vốn đã cao hơn, 0.53% vs 0.29%) hay lan rộng
- Đối chiếu EWS Watchlist — khách mới bị flag hay ngoài danh sách hiện có
- Nếu tập trung + EWS thấy được → tăng tỷ lệ can thiệp (interception, VD: 25%→686M, 100%→2.74bn — minh họa)
- Nếu lan rộng + EWS không thấy → dấu hiệu model drift, cần review model trước, không chỉ tăng nhân lực thu hồi nợ

**Q22. Nếu chỉ chọn 1 phân khúc để tập trung nguồn lực, chọn gì?**
- **Thâm niên 7+ năm** — phát hiện mạnh nhất, ổn định qua rescale 15%→100%, và **đảo ngược giả định thông thường** (thâm niên dài thường được coi an toàn hơn)
- Á quân: thu nhập (đơn điệu rõ: Q1 0.63% → Q4 0.44%)

**Q23. Hành động cụ thể theo từng loại khách hàng?**
- Thâm niên 7+ năm: review scorecard underwriting
- Thu nhập Q1: ưu tiên theo dõi EWS cao nhất
- POS_CASH: trigger thu hồi sớm (DPD 15–30)
- Credit card DPD thấp dai dẳng: quản lý hạn mức tự động
- EWS Nhóm 2 (501 khách): liên hệ ngay lập tức

**Q24. Tại sao khung "Quick Win" vs "Strategy Bet"?**
- Nguồn lực lãnh đạo có hạn — không phải ý tưởng nào cũng cần ưu tiên như nhau
- Quick Win: chi phí thấp, dùng dữ liệu sẵn có (EWS outreach, review scorecard thâm niên)
- Strategy Bet: cần xây lại quy trình theo sản phẩm (phân biệt POS_CASH vs credit card) — nỗ lực cao hơn, tác động lớn hơn
- Lưu ý: đây là **đánh giá thủ công**, không phải công thức DAX — nói thẳng điều này thay vì "chế" công thức giả

**Q25. Thuyết phục trưởng chi nhánh nghi ngờ chi phí outreach, khi số liệu chỉ là "minh họa"?**
- Không thổi phồng — nói đúng bản chất: biết **ai** cần gọi (30,585 khách) và **giá trị tiềm năng** (tới 2.74bn dự phòng tránh được), nhưng **chưa có dữ liệu hiệu quả thật**
- Đề xuất pilot: bắt đầu nhóm rủi ro cao nhất (501 khách Nhóm 2), đo lường thật, thay thế bảng minh họa bằng số liệu đo được

### Khó

**Q26. Nếu mục tiêu là tối đa hóa lợi nhuận (không chỉ giảm NPL), tập trung vào đâu?**
- Nói rõ phạm vi dự án chỉ là rủi ro/dự phòng, không có dữ liệu NIM/phí — đây là input rủi ro, không phải khuyến nghị định giá
- Dữ liệu gợi ý: không cần giảm quy mô cho vay, mà **phân biệt trong nội bộ sổ sách** — POS_CASH cần định giá/giám sát rủi ro cao hơn; thâm niên 7+ năm có thể đang bị định giá thấp so với rủi ro thật
- Chuyển giao cho bộ phận pricing như input rủi ro, không tự đề xuất giá

**Q27. Thuyết phục Head of Retail Risk BIDV triển khai EWS, dù hiệu quả chưa đo được?**
- Không hứa "chắc chắn thành công" — mà là "đây là phiên bản thật của đúng vấn đề BIDV đang gặp"
- BIDV H1/2026: Nhóm 3 tăng **+168.3%** (4.47bn→12.00bn VND) trong khi Nhóm 5 chỉ +2.3% → áp lực tập trung ở nợ **mới hình thành**, đúng đối tượng EWS được thiết kế để bắt sớm
- Đề xuất **pilot có đo lường**, không rollout toàn hàng — số liệu minh họa (2.74bn) dựa trên dữ liệu Home Credit, không phải cam kết về sổ sách BIDV

**Q28. Nếu phải bỏ 1 Tab để họp nhanh với lãnh đạo, bỏ Tab nào?**
- Bỏ **Tab 2** khỏi trình bày trực tiếp (không phải vì yếu, mà vì 2 phát hiện chính đã tóm tắt ở Tab 6)
- Giữ Tab 1 (bối cảnh), Tab 3 (dự báo xu hướng), Tab 4 (danh sách hành động), Tab 5 (phát hiện mạnh nhất), Tab 6 ("vậy thì làm gì")

**Q29. Rủi ro khi quá phụ thuộc EWS Watchlist để phân bổ nguồn lực?**
- **Tự tin sai:** PD_Score là công cụ xếp hạng, không phải xác suất hiệu chỉnh — coi "top decile" = "chắc chắn vỡ nợ" sẽ phân bổ sai
- **Bỏ sót dư nợ lớn:** biểu đồ Tab 4 cho thấy khách bị flag có dư nợ cá nhân **thấp hơn** nhóm outlier dư nợ lớn ngoài watchlist → nếu dồn hết nguồn lực vào watchlist, khách dư nợ lớn ngoài top decile có thể bị bỏ quên

**Q30. BIDV nên đổi tiêu chí phê duyệt vay theo phát hiện thâm niên không?**
- Không đề xuất đổi chính sách ngay — đề xuất **điều tra thêm**
- Phát hiện thật và tái lặp trong dữ liệu này, nhưng sổ sách Home Credit ≠ sổ sách BIDV, chưa xác định nguyên nhân gốc (bão hòa khả năng trả nợ? tín dụng chéo?)
- Bước tiếp theo đúng: audit scorecard, đối chiếu với thu nhập để loại yếu tố gây nhiễu, thử nghiệm có kiểm soát — không phải sửa chính sách ngay

---

## Phần 3 — CFO (Giám đốc Tài chính)

### Dễ

**Q31. Khung trích lập dự phòng áp dụng thế nào?**
- Nghị định 86/2024/NĐ-CP: dự phòng cụ thể 0%/5%/20%/50%/100% (Nhóm 1–5) + dự phòng chung 0.75% (Nhóm 1–4)
- Python tính `Specific_Provision`, `General_Provision`, `Total_Provision` cho từng khách theo đúng công thức này → Total Provisioning baseline = **2,331,042,851.78 VND** — áp dụng cơ học trực tiếp, không phải ước lượng

**Q32. PCR là gì, tại sao quan trọng với CFO?**
- Total Provisioning / NPL Exposure = **235.24%** (baseline)
- Cho biết dự phòng đã bù đắp bao nhiêu cho nợ xấu — chỉ số phản ánh khả năng chịu đựng thêm rủi ro trước khi ảnh hưởng lợi nhuận/vốn

**Q33. NPL Ratio và PCR hiện tại, so với benchmark?**
- NPL Ratio: **0.54%**, PCR: **235.24%**, benchmark 2–5% (Tab 1)
- Lưu ý ngay: dữ liệu cho vay tiêu dùng đã xử lý, không phải sổ sách đa dạng thật của ngân hàng — không nên kết luận "an toàn hơn BIDV"

**Q34. Tổng dư nợ và tổng dự phòng?**
- Total Exposure: **184,207,084,195.50 VND**, 307,511 khách
- Total Provisioning: **2,331,042,851.78 VND**
- NPL Exposure (Nhóm 3–5): **990,936,526.50 VND**

**Q35. Khác biệt dự phòng cụ thể và dự phòng chung?**
- Dự phòng cụ thể: theo từng khoản vay/nhóm nợ (0/5/20/50/100%)
- Dự phòng chung: đệm hệ thống 0.75% trên Nhóm 1–4, không theo từng khoản
- Stress simulator (Tab 5) chỉ chạy lại phần dự phòng cụ thể trên dư nợ bị shock

### Trung bình

**Q36. NPL Ratio tăng 5–10%, tác động dự phòng?**
- Cần làm rõ tương đối/tuyệt đối trước khi trả lời
- Tương đối: gần như không đáng kể
- Tuyệt đối (+5–10 điểm %): gần đúng kịch bản Tab 5 (shock 5%): NPL Ratio → 5.51%, Total Provisioning +1.83bn → 4.16bn, **PCR giảm 194.23 điểm % → 41.01%** (chỉ số quan trọng nhất cho kế hoạch vốn)

**Q37. Vì sao dùng shock cố định 20% thay vì phân phối xác suất? Giới hạn cho lập kế hoạch vốn?**
- Đơn giản, minh bạch, dễ kiểm tra thủ công — khớp tỷ lệ dự phòng cụ thể Nhóm 3 (20%)
- Giới hạn: là **portfolio-composition stress test**, không phải dự báo vĩ mô — không mô hình hóa khách hàng cụ thể/nguyên nhân kinh tế/thời điểm
- Chỉ nên dùng làm input định hướng, không phải dự báo điểm chính xác

**Q38. PCR BIDV thật giảm từ ~100% xuống 76% trong 6 tháng (H1/2026), CFO nên cân nhắc gì?**
- Ngoài phạm vi dự án — không mô hình hóa sổ sách BIDV, chỉ dùng dữ liệu Home Credit
- Cơ chế tương tự Tab 5: Nhóm 3 tăng nhanh (+168.3%) khiến dự phòng không theo kịp tốc độ chuyển nhóm
- Quyết định thật (tăng vốn, chính sách cổ tức...) thuộc bộ phận Tài chính/ALCO của BIDV, dùng số liệu thật — không thuộc phạm vi trả lời của mình

**Q39. Vì sao "portfolio-composition, không phải dự báo vĩ mô" quan trọng?**
- Xác định rõ câu hỏi công cụ **trả lời được** ("nếu X% dư nợ tốt chuyển nhóm, dự phòng ảnh hưởng thế nào") và **không trả lời được** ("suy thoái có gây ra X% chuyển nhóm không", "khi nào xảy ra")
- Không có dữ liệu lãi suất/GDP/vĩ mô trong dự án — nói rõ ranh giới, tránh overstate

**Q40. Chuyển "~2.74bn đệm dự phòng" thành input kế hoạch vốn thế nào?**
- Trình bày như kịch bản có giới hạn, không phải dự báo: nếu toàn bộ 30,585 khách EWS (13.72bn dư nợ) chuyển Nhóm 3 và được can thiệp hoàn toàn → tối đa 2.74bn dự phòng tránh được
- Bảng theo tỷ lệ can thiệp (25%→686M, 50%→1.37bn, 75%→2.06bn, 100%→2.74bn) là **minh họa toán học**, không phải tỷ lệ thành công đo được — đề xuất theo dõi pilot thật trước khi đưa vào ngân sách chính thức

### Khó

**Q41. Nếu mục tiêu là lợi nhuận điều chỉnh theo rủi ro, vốn nên tập trung đâu?**
- Nhắc lại giới hạn phạm vi (không có dữ liệu biên lợi nhuận) — đây là input rủi ro, không phải khuyến nghị lợi nhuận
- POS_CASH downgrade rate gấp 1.8× credit card → cần định giá/dự phòng phân biệt rõ hơn
- Thâm niên 7+ năm: khối lượng lớn nhưng có thể đang định giá thấp so với rủi ro thật — định giá lại tốt hơn là giảm cho vay
- Chuyển giao quyết định "phân khúc nào cần định giá lại" cho bộ phận Tài chính/Pricing

**Q42. Trình bày toàn bộ chuỗi từ EWS flag đến nhu cầu dự phòng — và nói rõ điều KHÔNG khẳng định?**
- EWS flag 30,585 khách (13.72bn, 7.45% sổ sách) → nếu 100% chuyển Nhóm 3 → dự phòng cụ thể 20% → tối đa **2.74bn** (khớp breakdown: 2.69bn Nhóm 1 + ~54M Nhóm 2)
- **KHÔNG khẳng định:** việc chuyển nhóm sẽ thật sự xảy ra, tỷ lệ thực tế bao nhiêu, hay cách con số này ánh xạ sang CAR toàn hàng — dự án **không** tích hợp dữ liệu CAR/tài sản có rủi ro/vốn cấp 1

**Q43. So sánh PCR: Vietcombank ~279%, VietinBank ~134%, BIDV ~76%. CFO kết luận gì, cần thận trọng điều gì?**
- Trên số liệu thô: đệm dự phòng BIDV mỏng hơn đáng kể 2 ngân hàng còn lại
- Thận trọng: PCR không phản ánh **cơ cấu** chất lượng nợ — Nhóm 3 BIDV tăng 168% trong khi Nhóm 5 chỉ +2.3% → áp lực tập trung nợ mới hình thành, có thể dễ thu hồi hơn nợ cũ đã mất vốn lâu
- Cần biết cơ cấu theo giai đoạn nợ trước khi xếp hạng ngân hàng nào "an toàn hơn" chỉ dựa trên PCR
- Số liệu lấy từ báo chí, không phải báo cáo tài chính kiểm toán — cần xác nhận lại trước khi dùng chính thức

**Q44. Có nên đầu tư vốn xây EWS toàn hàng không? Khung chi phí-lợi ích?**
- Không đề xuất triển khai toàn hàng ngay — nên **pilot trước, mở rộng theo kết quả đo được**
- Đã biết: nhóm khách hàng rõ ràng (30,585/13.72bn), giá trị tiềm năng có giới hạn (tới 2.74bn), vấn đề thật đang xảy ra (Nhóm 3 BIDV tăng mạnh)
- Chưa biết: hiệu quả can thiệp thật (chưa đo), chi phí outreach, chi phí hạ tầng model, tỷ lệ false positive ở quy mô ngân hàng
- Đề xuất pilot nhỏ (VD: 501 khách Nhóm 2) trước khi cam kết đầu tư lớn

**Q45. Vì sao shock 5% khiến PCR giảm 194 điểm % trong khi NPL Ratio chỉ tăng 4.97 điểm %?**
- **Hiệu ứng mẫu số:** NPL Ratio có mẫu số là Total Exposure (184.2bn) — rất lớn, ít bị ảnh hưởng
- PCR có mẫu số là NPL Exposure — rất nhỏ ở baseline (990.9M), tăng ~10 lần khi bị shock (lên ~10.2bn) trong khi tử số (Total Provisioning) chỉ tăng vừa phải (2.33bn→4.16bn, vì Nhóm 3 chỉ cần dự phòng 20%, không phải 100%)
- Mẫu số nhỏ + tăng trưởng tương đối lớn = tỷ lệ sụp nhanh
- **Kết luận cho CFO:** NPL Ratio là tín hiệu chậm, "yên tâm giả" vì mẫu số lớn ổn định; PCR nhạy hơn nhiều với cùng 1 sự kiện — chỉ theo dõi NPL Ratio là theo dõi sai đồng hồ đo

---

## Phần 4 — Câu Hỏi Tổng Quát / Hành Vi / Tự Đánh Giá (15 câu MỚI)

### Dễ

**Q46. Vì sao bạn chọn bộ dữ liệu Home Credit (Kaggle) cho dự án này?**
- Dữ liệu cho vay tiêu dùng thật, có DPD/lịch sử trả nợ chi tiết theo tháng → phù hợp để mô phỏng khung Nhóm nợ SBV
- Quy mô đủ lớn (307,511 khách) để test tính ổn định của phát hiện khi rescale
- Miễn phí, công khai, không vướng vấn đề bảo mật dữ liệu ngân hàng thật — phù hợp làm portfolio project

**Q47. Vì sao muốn làm việc trong ngành ngân hàng/tài chính, cụ thể mảng quản trị rủi ro tín dụng?**
- Ngành có khung quy định rõ ràng (SBV, Thông tư/Nghị định) → dữ liệu có ý nghĩa thật, không chỉ là con số
- Rủi ro tín dụng là nơi phân tích dữ liệu tác động trực tiếp đến quyết định kinh doanh (ai được vay, dự phòng bao nhiêu)
- (Cá nhân hóa câu trả lời này theo lý do thật của bạn — đừng học thuộc)

**Q48. Dự án này liên quan thế nào đến định hướng nghề nghiệp của bạn?**
- Thực hành toàn bộ chu trình DA thật: SQL → Python/ML → Power BI/DAX → storytelling cho lãnh đạo
- Rèn kỹ năng đọc/áp dụng quy định ngành (Thông tư 31, Nghị định 86) — kỹ năng khó có được nếu chỉ học lý thuyết
- Xây thói quen tự kiểm tra số liệu, thừa nhận giới hạn — đúng tư duy DA cấp senior cần có

**Q49. Bạn đã tìm hiểu gì về BIDV/ngành ngân hàng Việt Nam trước khi làm Tab 6 (BIDV Context)?**
- Đọc báo cáo ĐHĐCĐ tháng 4/2026, báo cáo tài chính H1/2026 của BIDV
- Xác nhận Thông tư 31/2024 & Nghị định 86/2024 vẫn là khung hiện hành
- So sánh với ngân hàng cùng nhóm (Vietcombank, VietinBank) để có bối cảnh ngành, không chỉ 1 ngân hàng đơn lẻ

**Q50. Điểm mạnh/điểm yếu lớn nhất của bạn khi làm dự án này?**
- Mạnh: tỉ mỉ trong việc dò lỗi (VD: phát hiện bug DAX BLANK(), bug grain) — không chấp nhận số liệu "trông có vẻ đúng"
- Yếu: mất nhiều thời gian ở bước rescale 15%→100% vì phải sửa lại nhiều bug phát sinh — bài học: nên rescale sớm hơn trong quy trình

### Trung bình

**Q51. Khi lần đầu nhận dữ liệu Home Credit mà không có định hướng/mục tiêu rõ ràng, bạn đã làm gì để tìm insight?**
- Bước 1: EDA tổng quát — kiểm tra schema, kiểu dữ liệu, missing values, phân phối biến chính (DPD, thu nhập, thâm niên)
- Bước 2: Map dữ liệu sang khung có ý nghĩa nghiệp vụ thật (Nhóm nợ SBV) thay vì phân tích tùy tiện
- Bước 3: Đặt câu hỏi nghiệp vụ cụ thể ("rủi ro tập trung ở đâu?", "rủi ro thay đổi thế nào theo thời gian?") thay vì "khám phá" không mục tiêu
- Bước 4: Test giả thuyết trên mẫu nhỏ (15%) trước, xác nhận phát hiện ổn định trước khi mở rộng toàn bộ

**Q52. Đánh giá điểm mạnh/hạn chế của Home Credit so với dữ liệu ngân hàng thật?**
- Mạnh: lịch sử trả nợ chi tiết theo tháng, đủ lớn để phân tích thống kê có ý nghĩa
- Hạn chế: chỉ có cho vay tiêu dùng (POS_CASH, credit card) — không có tín dụng doanh nghiệp/SME/thế chấp như sổ sách đa dạng của BIDV; không có dữ liệu vĩ mô/lãi suất
- Luôn nói rõ giới hạn này khi trình bày — tránh overstate mức độ liên quan

**Q53. Nếu chỉ có 1 tuần làm lại dự án từ đầu, ưu tiên gì trước?**
- Ưu tiên 1: thiết kế schema & rescale ngay ở quy mô đầy đủ từ đầu (tránh bug phát sinh khi rescale sau)
- Ưu tiên 2: viết test/kiểm tra số liệu tự động cho từng đo lường DAX trước khi build visual (tránh bug BLANK())
- Ưu tiên 3: xác định rõ 3–4 câu hỏi nghiệp vụ cốt lõi trước khi thiết kế Tab, tránh dàn trải

**Q54. Bạn học được gì về ngành ngân hàng Việt Nam (quy định SBV) qua dự án?**
- Hệ thống Nhóm nợ 1–5 và cách dự phòng gắn liền, không tách rời (Nghị định 86)
- Circular có thể hết hiệu lực/thay đổi (VD: Thông tư 02/2023 hết hạn 31/12/2024) — số liệu quy định cần cập nhật thường xuyên, không mặc định "luôn đúng"
- Sự khác biệt giữa số liệu công bố chính thức (VD: ĐHĐCĐ) và số liệu báo chí tính lại — cần đối chiếu nguồn gốc rõ ràng

**Q55. Bạn xử lý thế nào khi phát hiện lỗi trong chính phân tích của mình giữa chừng dự án?**
- Không giấu lỗi hay "vá tạm" — dừng lại, xác định nguyên nhân gốc (VD: BLANK() bug là do hiểu sai hành vi DAX, không phải lỗi dữ liệu)
- Ghi lại lỗi + cách sửa + tác động số liệu trước/sau — để có thể giải thích minh bạch khi được hỏi
- Coi đây là bằng chứng cho sự tỉ mỉ, không phải điều cần che giấu trong phỏng vấn

### Khó

**Q56. Nếu nhà tuyển dụng nói "dữ liệu Home Credit không liên quan gì đến BIDV", bạn phản hồi thế nào?**
- Đồng ý một phần: đây không phải benchmark hợp lệ (khác tổ chức, khác cơ cấu nợ) — Tab 6 đã nói rõ điều này
- Nhưng: phương pháp (EWS, migration matrix, stress test theo Nghị định 86) là thứ **chuyển giao được** dù dữ liệu nền khác nhau — giống như học lái xe tải nhỏ vẫn hiểu nguyên lý lái xe tải lớn
- Dẫn chứng: cơ chế PCR sụp đổ trong Tab 5 giống hệt cơ chế thật đang xảy ra ở BIDV (Nhóm 3 +168.3%, PCR giảm mạnh) — đây là "same shape," không phải trùng hợp

**Q57. 5 năm tới bạn muốn phát triển sự nghiệp thế nào trong mảng Data Analyst ngân hàng?**
- Ngắn hạn: thành thạo SQL/Python/Power BI ở mức vận hành thật, hiểu sâu quy định ngành (Thông tư/Nghị định)
- Trung hạn: chuyển từ báo cáo mô tả (descriptive) sang phân tích dự đoán (predictive) — tham gia sâu hơn vào xây dựng model rủi ro
- Dài hạn: hướng tới vai trò cầu nối giữa đội ngũ kỹ thuật và khối kinh doanh/rủi ro — như cách dự án này cố gắng làm (dữ liệu → hành động cụ thể)

**Q58. Tại sao nên tuyển bạn thay vì ứng viên có kinh nghiệm hơn?**
- Không cạnh tranh bằng kinh nghiệm — cạnh tranh bằng **thói quen làm việc**: tự kiểm tra số liệu, thừa nhận giới hạn, không overstate kết quả (thể hiện rõ qua toàn bộ dự án CreditPulse, từ bug-fixing đến scope discipline ở Tab 6)
- Tư duy này khó dạy hơn kỹ năng công cụ (SQL/Python có thể học nhanh) — nhưng chính là thứ tránh được sai sót tốn kém trong môi trường ngân hàng thật

**Q59. Nếu được giao 1 bộ dữ liệu ngân hàng thật nhưng không có business question rõ ràng, quy trình từng bước?**
- Bước 1: Họp nhanh với người giao việc — hỏi trực tiếp "mục tiêu kinh doanh là gì" thay vì tự đoán (đúng nguyên tắc đã áp dụng xuyên suốt dự án CreditPulse)
- Bước 2: Nếu chưa có câu trả lời rõ, làm EDA có mục tiêu — không khám phá lan man, mà kiểm tra các chỉ số nghiệp vụ chuẩn ngành trước (NPL, PCR, phân bổ Nhóm nợ)
- Bước 3: Tìm bất thường/phát hiện đáng chú ý (outlier, xu hướng ngược trực giác) → đề xuất lại câu hỏi nghiệp vụ cụ thể dựa trên phát hiện đó
- Bước 4: Xác nhận lại với stakeholder trước khi build sản phẩm cuối — tránh xây nhầm hướng

**Q60. Tự đánh giá dự án CreditPulse này mấy điểm/10? Điều gì khiến KHÔNG phải 10 điểm?**
- (Câu trả lời gợi ý, điều chỉnh theo cảm nhận thật của bạn) — khoảng 7.5–8/10
- Điểm cộng: pipeline đầy đủ, bug được phát hiện & sửa minh bạch, kỷ luật phạm vi rõ ràng (Tab 6), số liệu BIDV có kiểm chứng
- Điểm trừ: hiệu quả EWS chưa đo thật (chỉ minh họa), một số điểm mở chưa giải quyết hoàn toàn (mâu thuẫn tín hiệu sản phẩm ở Tab 3, nghịch lý thâm niên giữa Tab 2 và Tab 4), PCR baseline BIDV vẫn còn khoảng dao động giữa các nguồn chưa chốt 1 số chính xác
- **Trả lời câu này trung thực, cụ thể** — nhà tuyển dụng đánh giá cao ứng viên biết tự phê bình có căn cứ hơn là tự nhận hoàn hảo
