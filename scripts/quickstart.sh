#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="325"
SKILL_SLUG="fnb-multi-outlet-daily-pnl-flash"
REPO_URL="https://github.com/vbc-official/fnb-multi-outlet-daily-pnl-flash.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Dữ liệu bán hàng POS hằng ngày" "Doanh thu gộp, Giảm giá/Khuyến mãi, Doanh thu thuần (chưa VAT), Số hóa đơn, Giá trị bill trung bình (AOV) theo từng kênh (Tại chỗ, Mang đi, Grab/ShopeeFood)."
  printf '  - %s: %s\n' "Dữ liệu nhập hàng & nhân sự ngày" "Tổng giá trị phiếu nhập hàng tươi/khô trong ngày (hoặc % Food Cost chuẩn) và Tổng giờ công/tiền lương thực tế phát sinh trong ngày."
  printf '  - %s: %s\n' "Chi phí cố định tháng của từng quán" "Tiền thuê mặt bằng, lương cứng quản lý, internet, phần mềm, khấu hao (chia cho số ngày trong tháng để ra định mức ngày)."
  printf '  - %s: %s\n' "Ngân sách & mục tiêu (Target)" "Mục tiêu doanh thu tháng, ngưỡng Food Cost %, Labor Cost % và Chiết khấu App mục tiêu của từng chi nhánh."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Mẫu file Báo cáo Daily P&L Flash Report đa chi nhánh (gồm Tab Nhập liệu ngày, Tab Lũy kế MTD và Tab Tổng hợp chuỗi)."
  printf '%s\n' "2. [ ] Bộ công thức phân bổ chi phí cố định ngày và ước tính giá vốn tuần (Rolling COGS)."
  printf '%s\n' "3. [ ] Hệ thống quy tắc cảnh báo ngưỡng Đỏ - Vàng - Xanh cho 5 chỉ số sinh tồn của chuỗi F&B."
  printf '%s\n' "4. [ ] Quy trình chốt số liệu cuối ca 5 phút và lịch họp giao ban chuỗi hằng tuần."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
