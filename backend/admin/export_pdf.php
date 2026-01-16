<?php
// Turn on output buffering to catch any accidental output
ob_start();

// Check if admin is logged in before including config (which has session_start)
session_start();

// Check if admin is logged in
if (!isset($_SESSION['admin_id']) || !isset($_SESSION['admin_email'])) {
    ob_end_clean();
    header('Location: login.php');
    exit();
}

// Database configuration
define('DB_HOST', 'localhost');
define('DB_NAME', 'servenow');
define('DB_USER', 'root');
define('DB_PASS', '');

// Connect to database
try {
    $pdo = new PDO(
        "mysql:host=" . DB_HOST . ";dbname=" . DB_NAME,
        DB_USER,
        DB_PASS,
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
    );
} catch(PDOException $e) {
    ob_end_clean();
    die("Connection failed: " . $e->getMessage());
}

// Load TCPDF
require_once __DIR__ . '/../vendor/autoload.php';

// Clear any output buffer before PDF generation
ob_end_clean();

// Get filter parameters
$fromDate = $_GET['from_date'] ?? date('Y-m-01');
$toDate = $_GET['to_date'] ?? date('Y-m-d');
$category = $_GET['category'] ?? 'all';
$status = $_GET['status'] ?? 'completed';

// Build query
$query = "SELECT sr.*, 
          u.name as user_name, u.email as user_email, u.phone as user_phone,
          sp.name as provider_name, sp.email as provider_email, sp.phone as provider_phone,
          sp.service_category
          FROM service_requests sr
          LEFT JOIN users u ON sr.user_id = u.id
          LEFT JOIN service_providers sp ON sr.provider_id = sp.id
          WHERE DATE(sr.created_at) BETWEEN :from_date AND :to_date";

if ($category !== 'all') {
    $query .= " AND sr.category = :category";
}

if ($status !== 'all') {
    $query .= " AND sr.status = :status";
}

$query .= " ORDER BY sr.created_at DESC";

$stmt = $pdo->prepare($query);
$params = [':from_date' => $fromDate, ':to_date' => $toDate];

if ($category !== 'all') {
    $params[':category'] = $category;
}

if ($status !== 'all') {
    $params[':status'] = $status;
}

$stmt->execute($params);
$reports = $stmt->fetchAll(PDO::FETCH_ASSOC);

// Calculate totals
$totalCompleted = 0;
$totalRevenue = 0;
foreach ($reports as $report) {
    if ($report['status'] === 'completed') {
        $totalCompleted++;
        $totalRevenue += floatval($report['final_price'] ?? $report['estimated_price'] ?? 0);
    }
}

// Create PDF
$pdf = new \TCPDF(PDF_PAGE_ORIENTATION, PDF_UNIT, PDF_PAGE_FORMAT, true, 'UTF-8', false);

// Set document information
$pdf->SetCreator('ServNow Admin');
$pdf->SetAuthor('ServNow');
$pdf->SetTitle('Service Report');
$pdf->SetSubject('Service Report from ' . $fromDate . ' to ' . $toDate);

// Remove default header/footer
$pdf->setPrintHeader(false);
$pdf->setPrintFooter(false);

// Set margins - smaller left/right margins to fit more content
$pdf->SetMargins(10, 15, 10);
$pdf->SetAutoPageBreak(TRUE, 15);

// Add a page
$pdf->AddPage();

// Set font
$pdf->SetFont('helvetica', 'B', 16);
$pdf->Cell(0, 10, 'ServNow Service Report', 0, 1, 'C');

$pdf->SetFont('helvetica', '', 10);
$pdf->Ln(5);

// Report Details
$pdf->SetFont('helvetica', 'B', 12);
$pdf->Cell(0, 8, 'Report Period', 0, 1);
$pdf->SetFont('helvetica', '', 10);
$pdf->Cell(0, 6, 'From: ' . date('F d, Y', strtotime($fromDate)), 0, 1);
$pdf->Cell(0, 6, 'To: ' . date('F d, Y', strtotime($toDate)), 0, 1);

if ($category !== 'all') {
    $pdf->Cell(0, 6, 'Category: ' . htmlspecialchars($category), 0, 1);
}

if ($status !== 'all') {
    $pdf->Cell(0, 6, 'Status: ' . ucfirst($status), 0, 1);
}

$pdf->Ln(5);

// Summary
$pdf->SetFont('helvetica', 'B', 12);
$pdf->Cell(0, 8, 'Summary', 0, 1);
$pdf->SetFont('helvetica', '', 10);

$pdf->Cell(0, 6, 'Total Services: ' . count($reports), 0, 1);
$pdf->Cell(0, 6, 'Completed Services: ' . $totalCompleted, 0, 1);
$pdf->Cell(0, 6, 'Total Revenue: LKR ' . number_format($totalRevenue, 2, '.', ','), 0, 1);
$pdf->Cell(0, 6, 'Average Price: LKR ' . ($totalCompleted > 0 ? number_format($totalRevenue / $totalCompleted, 2, '.', ',') : '0.00'), 0, 1);

$pdf->Ln(5);

// Table Header - Adjust column widths to fit page (total ~180mm)
$pdf->SetFont('helvetica', 'B', 10);
$pdf->SetFillColor(33, 150, 243);
$pdf->SetTextColor(255, 255, 255);
$pdf->Cell(15, 8, 'ID', 1, 0, 'C', true);
$pdf->Cell(30, 8, 'Date', 1, 0, 'C', true);
$pdf->Cell(35, 8, 'Category', 1, 0, 'C', true);
$pdf->Cell(35, 8, 'Customer', 1, 0, 'C', true);
$pdf->Cell(35, 8, 'Provider', 1, 0, 'C', true);
$pdf->Cell(40, 8, 'Price', 1, 1, 'R', true);

// Table Content
$pdf->SetTextColor(0, 0, 0);
$pdf->SetFont('helvetica', '', 8);
foreach ($reports as $index => $report) {
    if ($index % 2 == 0) {
        $pdf->SetFillColor(245, 247, 250);
    } else {
        $pdf->SetFillColor(255, 255, 255);
    }
    
    $pdf->Cell(15, 6, $report['id'], 1, 0, 'C', true);
    $pdf->Cell(30, 6, date('M d, Y', strtotime($report['created_at'])), 1, 0, 'L', true);
    $pdf->Cell(35, 6, substr(htmlspecialchars($report['category']), 0, 15), 1, 0, 'L', true);
    $pdf->Cell(35, 6, substr(htmlspecialchars($report['user_name'] ?? 'N/A'), 0, 15), 1, 0, 'L', true);
    $pdf->Cell(35, 6, substr(htmlspecialchars($report['provider_name'] ?? 'Not assigned'), 0, 15), 1, 0, 'L', true);
    
    $price = floatval($report['final_price'] ?? $report['estimated_price'] ?? 0);
    $formattedPrice = number_format($price, 2, '.', ',');
    $priceText = 'LKR ' . $formattedPrice;
    $pdf->Cell(40, 6, $priceText, 1, 1, 'R', true);
}

// Footer
$pdf->Ln(10);
$pdf->SetFont('helvetica', '', 8);
$pdf->Cell(0, 6, 'Generated on: ' . date('F d, Y H:i:s'), 0, 1, 'C');
$pdf->Cell(0, 6, 'ServNow Admin Panel', 0, 1, 'C');

// Clear any output buffers
while (ob_get_level()) {
    ob_end_clean();
}

// Output PDF
$filename = 'service_report_' . date('Y-m-d') . '.pdf';
$pdf->Output($filename, 'D'); // 'D' for download
exit();

