sudo apt-get update -y
sudo apt-get install -y apache2
systemctl restart apache2
sudo apt-get install -y php php-cli php-common php-mbstring php-xml php-zip php-curl php-gd
sudo apt-get install -y php-mysql
systemctl restart apache2
cat << 'EOF' > /var/www/html/info.php
<?php
phpinfo();
?>
EOF

cat << 'EOF' > /var/www/html/injec_login.php
<?php
$host = "vnet-dbserver25.mysql.database.azure.com"; 
$db   = "testdb";
$user = "webuser";
$pass = "WebUserPass123!";

//例示のためにエラーハンドリング簡略化
//$conn = new mysqli($host, $user, $pass, $db);]
$conn = mysqli_connect($host, $user, $pass, $db);
if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

$keyword = $_GET['user'] ?? '';

$sql = "SELECT * FROM users WHERE username = '" . $keyword . "'";

$result = $conn->query($sql);
?>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>SQL Injection Training</title>
</head>
<body>
    <h1>Azure応用知識スキル研修ユーザー検索（脆弱版）Web25-1</h1>
    <form method="GET">
        <label>ユーザー名:</label>
        <input type="text" name="user">
        <button type="submit">検索</button>
    </form>

    <hr>
    <p>実行SQL: <?php echo htmlspecialchars($sql, ENT_QUOTES, 'UTF-8'); ?></p>

    <h2>結果</h2>
    <pre>
<?php
if ($result) {
    while ($row = $result->fetch_assoc()) {
        print_r($row);
    }
} else {
    echo "クエリエラー: " . $conn->error;
}
?>
    </pre>
</body>
</html>
EOF

chown -R www-data:www-data /var/www/html
chmod -R 755 /var/www/html

