#!/usr/bin/env python3
"""Python runner and input validator for fnb-multi-outlet-daily-pnl-flash."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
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
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
