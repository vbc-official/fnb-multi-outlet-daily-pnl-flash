<#
.SYNOPSIS
PowerShell runner for standalone skill repository fnb-multi-outlet-daily-pnl-flash.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/fnb-multi-outlet-daily-pnl-flash'
)

$ErrorActionPreference = 'Stop'
$SkillId = '325'
$SkillSlug = 'fnb-multi-outlet-daily-pnl-flash'
$RepoUrl = 'https://github.com/vbc-official/fnb-multi-outlet-daily-pnl-flash.git'

$RequiredInputs = @(
    @{ Field = 'Dữ liệu bán hàng POS hằng ngày'; Detail = 'Doanh thu gộp, Giảm giá/Khuyến mãi, Doanh thu thuần (chưa VAT), Số hóa đơn, Giá trị bill trung bình (AOV) theo từng kênh (Tại chỗ, Mang đi, Grab/ShopeeFood).' },
    @{ Field = 'Dữ liệu nhập hàng & nhân sự ngày'; Detail = 'Tổng giá trị phiếu nhập hàng tươi/khô trong ngày (hoặc % Food Cost chuẩn) và Tổng giờ công/tiền lương thực tế phát sinh trong ngày.' },
    @{ Field = 'Chi phí cố định tháng của từng quán'; Detail = 'Tiền thuê mặt bằng, lương cứng quản lý, internet, phần mềm, khấu hao (chia cho số ngày trong tháng để ra định mức ngày).' },
    @{ Field = 'Ngân sách & mục tiêu (Target)'; Detail = 'Mục tiêu doanh thu tháng, ngưỡng Food Cost %, Labor Cost % và Chiết khấu App mục tiêu của từng chi nhánh.' }
)
$Checklist = @(
    'Mẫu file Báo cáo Daily P&L Flash Report đa chi nhánh (gồm Tab Nhập liệu ngày, Tab Lũy kế MTD và Tab Tổng hợp chuỗi).',
    'Bộ công thức phân bổ chi phí cố định ngày và ước tính giá vốn tuần (Rolling COGS).',
    'Hệ thống quy tắc cảnh báo ngưỡng Đỏ - Vàng - Xanh cho 5 chỉ số sinh tồn của chuỗi F&B.',
    'Quy trình chốt số liệu cuối ca 5 phút và lịch họp giao ban chuỗi hằng tuần.'
)

$WorkflowSteps = @(
    @{ Step = 'Chuẩn hóa cấu trúc Báo cáo Flash P&L 1 trang cho toàn chuỗi'; Actions = @('Thiết kế bảng báo cáo gồm các cột: Các chi nhánh (Store 1, Store 2...), Tổng chuỗi (Total Chain) và So sánh với Mục tiêu (vs Budget) / Cùng kỳ tuần trước.', 'Sắp xếp các dòng chỉ tiêu theo thứ tự từ trên xuống: Doanh thu thuần -> Giá vốn (COGS) -> Chiết khấu App & Marketing -> Chi phí Nhân sự -> Prime Cost -> Chi phí cố định phân bổ ngày -> Lợi nhuận hoạt động ước tính (Store EBITDA).') },
    @{ Step = 'Thiết lập cơ chế lấy số liệu tự động trước 9h00 sáng hôm sau'; Actions = @('Quy định Quản lý cửa hàng (hoặc Thu ngân đóng ca) nhập 4-5 con số đầu vào ngắn gọn vào form/bảng tính ngay sau khi chốt ca tối (hoặc đồng bộ API từ POS).', 'Sử dụng công thức ước tính cho các khoản chưa có hóa đơn ngày (như điện nước, bảo trì) dựa trên tỷ lệ % lịch sử hoặc định mức ngày, và cập nhật số thực tế khi kiểm kho tuần.') },
    @{ Step = 'Theo dõi Lũy kế tháng (MTD - Month-To-Date) và Dự báo cuối tháng (Run-Rate)'; Actions = @('Tạo cột Lũy kế từ đầu tháng đến hôm nay (MTD) so sánh với Tiến độ kế hoạch tháng (ví dụ: ngày 15/30 phải đạt tối thiểu 50% mục tiêu doanh thu tháng).', 'Tính tốc độ chạy hiện tại (Run-Rate Forecast = Doanh thu MTD / Số ngày đã qua x Số ngày trong tháng) để biết trước cửa hàng nào sắp không đạt chỉ tiêu.') },
    @{ Step = 'Cài đặt hệ thống đèn cảnh báo (Red/Amber/Green Flags)'; Actions = @('Cài định dạng màu tự động cảnh báo đỏ nếu tại bất kỳ chi nhánh nào: Prime Cost vượt quá 62%, Doanh thu thấp hơn 85% mục tiêu ngày, hoặc Chiết khấu khuyến mãi vượt 12% doanh thu.', 'Khoanh vùng ngay trong 24 giờ để Quản lý vùng kiểm tra xem lỗi do thiếu nhân sự, nhập hàng quá tay hay giảm giá sai quy định.') },
    @{ Step = 'Đối chiếu Flash P&L với Báo cáo Kế toán chính thức cuối tháng'; Actions = @('Sau khi kiểm kê kho cuối tháng và chốt bảng lương, so sánh tổng lợi nhuận ước tính trên Flash P&L với P&L thực tế của Kế toán.', 'Mục tiêu độ chính xác của Flash P&L đạt từ 95% trở lên (sai lệch <= 2-3%); tinh chỉnh lại hệ số ước tính nếu phát hiện chênh lệch lớn.') }
)
$Rules = @(
    'Doanh thu thuần (Net Sales) = Doanh thu gộp (Gross Sales) - Giảm giá/Khuyến mãi - Thuế VAT.',
    'Chi phí cố định phân bổ theo ngày = Tổng chi phí cố định tháng (Thuê nhà + Lương quản lý + Dịch vụ cố định) / Số ngày trong tháng.',
    'Lợi nhuận đóng góp cửa hàng (Store-level EBITDA) = Doanh thu thuần - (COGS + Chi phí nhân sự + Chiết khấu App + Điện nước/Gas + Thuê nhà + Chi phí vận hành khác tại quán).',
    'Tiến độ hoàn thành kế hoạch (% Pacing) = Doanh thu lũy kế MTD / (Mục tiêu doanh thu tháng x Số ngày đã qua / Tổng số ngày trong tháng).'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Thiết kế Báo cáo P&L nhanh hằng ngày cho chuỗi nhiều điểm bán F&B'
            Category = 'F&B, Nhà hàng, Khách sạn & Du lịch'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
