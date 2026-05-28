<?php
// ====================================================
// النشامى 2026 — PHP Backend
// ملف: php/fanzone.php
// يستقبل بيانات المشجعين ويحفظها في قاعدة البيانات
// ====================================================

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');

// إعدادات قاعدة البيانات
define('DB_HOST', 'localhost');
define('DB_USER', 'root');
define('DB_PASS', '');
define('DB_NAME', 'nashameen_db');

// الاتصال بقاعدة البيانات
function getConnection() {
    $conn = new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME);
    if ($conn->connect_error) {
        die(json_encode(['success' => false, 'message' => 'خطأ في الاتصال بقاعدة البيانات']));
    }
    $conn->set_charset('utf8mb4');
    return $conn;
}

// تحديد العملية المطلوبة
$action = $_POST['action'] ?? $_GET['action'] ?? '';

switch ($action) {
    case 'submit_prediction':
        submitPrediction();
        break;
    case 'get_predictions':
        getPredictions();
        break;
    case 'cast_vote':
        castVote();
        break;
    case 'get_votes':
        getVotes();
        break;
    default:
        echo json_encode(['success' => false, 'message' => 'عملية غير معروفة']);
}

// ====================================================
// حفظ توقع المشجع
// ====================================================
function submitPrediction() {
    $conn = getConnection();

    $name    = trim($_POST['name'] ?? '');
    $city    = trim($_POST['city'] ?? '');
    $score   = trim($_POST['score'] ?? '');
    $match   = trim($_POST['match'] ?? 'الأردن vs البرازيل');

    // التحقق من البيانات
    if (empty($name) || empty($city) || empty($score)) {
        echo json_encode(['success' => false, 'message' => 'يرجى ملء جميع الحقول']);
        return;
    }

    // منع SQL Injection
    $name  = $conn->real_escape_string($name);
    $city  = $conn->real_escape_string($city);
    $score = $conn->real_escape_string($score);
    $match = $conn->real_escape_string($match);
    $ip    = $_SERVER['REMOTE_ADDR'];

    $sql = "INSERT INTO fan_predictions (fan_name, fan_city, predicted_score, match_name, ip_address, created_at)
            VALUES ('$name', '$city', '$score', '$match', '$ip', NOW())";

    if ($conn->query($sql)) {
        echo json_encode([
            'success'  => true,
            'message'  => "شكراً $name! توقعك \"$score\" تم حفظه بنجاح 🇯🇴"
        ]);
    } else {
        echo json_encode(['success' => false, 'message' => 'حدث خطأ أثناء الحفظ']);
    }

    $conn->close();
}

// ====================================================
// جلب جميع التوقعات
// ====================================================
function getPredictions() {
    $conn = getConnection();

    $sql = "SELECT fan_name, fan_city, predicted_score, match_name,
                   DATE_FORMAT(created_at, '%d/%m/%Y') AS date
            FROM fan_predictions
            ORDER BY created_at DESC
            LIMIT 50";

    $result = $conn->query($sql);
    $data   = [];

    while ($row = $result->fetch_assoc()) {
        $data[] = $row;
    }

    echo json_encode(['success' => true, 'predictions' => $data]);
    $conn->close();
}

// ====================================================
// تسجيل تصويت لأفضل لاعب
// ====================================================
function castVote() {
    $conn   = getConnection();
    $player = trim($_POST['player'] ?? '');
    $ip     = $_SERVER['REMOTE_ADDR'];

    if (empty($player)) {
        echo json_encode(['success' => false, 'message' => 'اسم اللاعب مطلوب']);
        return;
    }

    // التحقق إذا صوّت المستخدم من قبل (IP واحد = صوت واحد يومياً)
    $ip_escaped = $conn->real_escape_string($ip);
    $check = $conn->query("SELECT id FROM player_votes
                           WHERE ip_address='$ip_escaped' AND DATE(created_at)=CURDATE()");

    if ($check->num_rows > 0) {
        // تحديث الصوت السابق
        $player_esc = $conn->real_escape_string($player);
        $conn->query("UPDATE player_votes SET player_name='$player_esc', created_at=NOW()
                      WHERE ip_address='$ip_escaped' AND DATE(created_at)=CURDATE()");
        echo json_encode(['success' => true, 'message' => "تم تغيير تصويتك إلى $player"]);
    } else {
        // إضافة صوت جديد
        $player_esc = $conn->real_escape_string($player);
        $conn->query("INSERT INTO player_votes (player_name, ip_address, created_at)
                      VALUES ('$player_esc', '$ip_escaped', NOW())");
        echo json_encode(['success' => true, 'message' => "تم تسجيل صوتك لـ $player 🎉"]);
    }

    $conn->close();
}

// ====================================================
// جلب نتائج التصويت
// ====================================================
function getVotes() {
    $conn = getConnection();

    $sql = "SELECT player_name, COUNT(*) AS vote_count
            FROM player_votes
            GROUP BY player_name
            ORDER BY vote_count DESC";

    $result = $conn->query($sql);
    $data   = [];

    while ($row = $result->fetch_assoc()) {
        $data[] = $row;
    }

    echo json_encode(['success' => true, 'votes' => $data]);
    $conn->close();
}
?>
