import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
  "id": "325",
  "slug": "fnb-multi-outlet-daily-pnl-flash",
  "title": "Thiết kế Báo cáo P&L nhanh hằng ngày cho chuỗi nhiều điểm bán F&B",
  "description": "Xây dựng mẫu Báo cáo Kết quả kinh doanh nhanh hằng ngày (Daily P&L Flash Report) dành cho chuỗi nhiều cửa hàng F&B, giúp Ban điều hành nắm bắt ngay lập tức doanh thu, giá vốn ước tính, chi phí nhân sự, chi phí marketing/app và lợi nhuận đóng góp tại từng chi nhánh mà không cần chờ đến ngày 15 tháng sau.",
  "category": "F&B, Nhà hàng, Khách sạn & Du lịch",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Dữ liệu bán hàng POS hằng ngày",
      "detail": "Doanh thu gộp, Giảm giá/Khuyến mãi, Doanh thu thuần (chưa VAT), Số hóa đơn, Giá trị bill trung bình (AOV) theo từng kênh (Tại chỗ, Mang đi, Grab/ShopeeFood)."
    },
    {
      "field": "Dữ liệu nhập hàng & nhân sự ngày",
      "detail": "Tổng giá trị phiếu nhập hàng tươi/khô trong ngày (hoặc % Food Cost chuẩn) và Tổng giờ công/tiền lương thực tế phát sinh trong ngày."
    },
    {
      "field": "Chi phí cố định tháng của từng quán",
      "detail": "Tiền thuê mặt bằng, lương cứng quản lý, internet, phần mềm, khấu hao (chia cho số ngày trong tháng để ra định mức ngày)."
    },
    {
      "field": "Ngân sách & mục tiêu (Target)",
      "detail": "Mục tiêu doanh thu tháng, ngưỡng Food Cost %, Labor Cost % và Chiết khấu App mục tiêu của từng chi nhánh."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Chuẩn hóa cấu trúc Báo cáo Flash P&L 1 trang cho toàn chuỗi",
      "actions": [
        "Thiết kế bảng báo cáo gồm các cột: Các chi nhánh (Store 1, Store 2...), Tổng chuỗi (Total Chain) và So sánh với Mục tiêu (vs Budget) / Cùng kỳ tuần trước.",
        "Sắp xếp các dòng chỉ tiêu theo thứ tự từ trên xuống: Doanh thu thuần -> Giá vốn (COGS) -> Chiết khấu App & Marketing -> Chi phí Nhân sự -> Prime Cost -> Chi phí cố định phân bổ ngày -> Lợi nhuận hoạt động ước tính (Store EBITDA)."
      ]
    },
    {
      "stepTitle": "Thiết lập cơ chế lấy số liệu tự động trước 9h00 sáng hôm sau",
      "actions": [
        "Quy định Quản lý cửa hàng (hoặc Thu ngân đóng ca) nhập 4-5 con số đầu vào ngắn gọn vào form/bảng tính ngay sau khi chốt ca tối (hoặc đồng bộ API từ POS).",
        "Sử dụng công thức ước tính cho các khoản chưa có hóa đơn ngày (như điện nước, bảo trì) dựa trên tỷ lệ % lịch sử hoặc định mức ngày, và cập nhật số thực tế khi kiểm kho tuần."
      ]
    },
    {
      "stepTitle": "Theo dõi Lũy kế tháng (MTD - Month-To-Date) và Dự báo cuối tháng (Run-Rate)",
      "actions": [
        "Tạo cột Lũy kế từ đầu tháng đến hôm nay (MTD) so sánh với Tiến độ kế hoạch tháng (ví dụ: ngày 15/30 phải đạt tối thiểu 50% mục tiêu doanh thu tháng).",
        "Tính tốc độ chạy hiện tại (Run-Rate Forecast = Doanh thu MTD / Số ngày đã qua x Số ngày trong tháng) để biết trước cửa hàng nào sắp không đạt chỉ tiêu."
      ]
    },
    {
      "stepTitle": "Cài đặt hệ thống đèn cảnh báo (Red/Amber/Green Flags)",
      "actions": [
        "Cài định dạng màu tự động cảnh báo đỏ nếu tại bất kỳ chi nhánh nào: Prime Cost vượt quá 62%, Doanh thu thấp hơn 85% mục tiêu ngày, hoặc Chiết khấu khuyến mãi vượt 12% doanh thu.",
        "Khoanh vùng ngay trong 24 giờ để Quản lý vùng kiểm tra xem lỗi do thiếu nhân sự, nhập hàng quá tay hay giảm giá sai quy định."
      ]
    },
    {
      "stepTitle": "Đối chiếu Flash P&L với Báo cáo Kế toán chính thức cuối tháng",
      "actions": [
        "Sau khi kiểm kê kho cuối tháng và chốt bảng lương, so sánh tổng lợi nhuận ước tính trên Flash P&L với P&L thực tế của Kế toán.",
        "Mục tiêu độ chính xác của Flash P&L đạt từ 95% trở lên (sai lệch <= 2-3%); tinh chỉnh lại hệ số ước tính nếu phát hiện chênh lệch lớn."
      ]
    }
  ],
  "rules": [
    "Doanh thu thuần (Net Sales) = Doanh thu gộp (Gross Sales) - Giảm giá/Khuyến mãi - Thuế VAT.",
    "Chi phí cố định phân bổ theo ngày = Tổng chi phí cố định tháng (Thuê nhà + Lương quản lý + Dịch vụ cố định) / Số ngày trong tháng.",
    "Lợi nhuận đóng góp cửa hàng (Store-level EBITDA) = Doanh thu thuần - (COGS + Chi phí nhân sự + Chiết khấu App + Điện nước/Gas + Thuê nhà + Chi phí vận hành khác tại quán).",
    "Tiến độ hoàn thành kế hoạch (% Pacing) = Doanh thu lũy kế MTD / (Mục tiêu doanh thu tháng x Số ngày đã qua / Tổng số ngày trong tháng)."
  ],
  "pitfalls": [
    "Thiết kế báo cáo quá phức tạp với 50-60 dòng chi tiết khiến quản lý cửa hàng mất 1 tiếng mỗi tối để nhập liệu và nhanh chóng bỏ cuộc sau 1 tuần.",
    "Dùng số liệu nhập hàng trong ngày để tính Food Cost ngày một cách máy móc (ví dụ ngày nhập thịt số lượng lớn cho cả tuần sẽ làm Food Cost ngày đó nhảy vọt lên 90%, gây hiểu nhầm).",
    "Gộp chung chi phí văn phòng trụ sở chính (HQ Overhead) vào báo cáo hằng ngày của cửa hàng khiến Quản lý cửa hàng mất động lực vì thấy quán lúc nào cũng báo lỗ."
  ],
  "checklist": [
    "Mẫu file Báo cáo Daily P&L Flash Report đa chi nhánh (gồm Tab Nhập liệu ngày, Tab Lũy kế MTD và Tab Tổng hợp chuỗi).",
    "Bộ công thức phân bổ chi phí cố định ngày và ước tính giá vốn tuần (Rolling COGS).",
    "Hệ thống quy tắc cảnh báo ngưỡng Đỏ - Vàng - Xanh cho 5 chỉ số sinh tồn của chuỗi F&B.",
    "Quy trình chốt số liệu cuối ca 5 phút và lịch họp giao ban chuỗi hằng tuần."
  ]
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
