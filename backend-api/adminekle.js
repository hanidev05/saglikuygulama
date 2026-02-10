const bcrypt = require('bcrypt');
const mysql = require('mysql2');
const saltRounds = 10;
const plainPassword = 'admin123';
require('dotenv').config();

// MySQL bağlantısı oluştur
const pool = mysql.createPool({
    host: process.env.MYSQL_HOST,
    port: process.env.MYSQL_PORT,
    user: process.env.MYSQL_USER,
    password: process.env.MYSQL_PASSWORD,
    database: process.env.MYSQL_DATABASE

}).promise();async function createAdmin() {
  try {
    const hash = await bcrypt.hash(plainPassword, saltRounds);

    const sql = "INSERT INTO users (u_id, email, sifre_hash, role) VALUES (1,?, ?, 'ADMIN')";
    const [result] = await pool.query(sql, ['admin@example.com', hash]);

    console.log('Yeni admin eklendi! ID:', result.insertId);
  } catch (err) {
    console.error('Admin eklenemedi:', err);
  } finally {
    await pool.end(); // Pool'u kapat
  }
}

// Admini oluştur
createAdmin();