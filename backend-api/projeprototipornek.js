import mysql from 'mysql2';
import dotenv from 'dotenv';
import express from 'express';
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';

dotenv.config();


const pool = mysql.createPool({
    host: process.env.MYSQL_HOST,
    port: process.env.MYSQL_PORT,
    user: process.env.MYSQL_USER,
    password: process.env.MYSQL_PASSWORD,
    database: process.env.MYSQL_DATABASE

}).promise();

async function ekleKullanici() {
    const kullanicilar = [
        { email: 'hasta1@example.com', password: 'hasta123', role: 'HASTA', name: 'Ahmet', birth: '1990-01-01', gender: 'ERKEK', height: 180, weight: 75.5 },
        { email: 'hasta2@example.com', password: 'hasta123', role: 'HASTA', name: 'Ayşe', birth: '1992-05-10', gender: 'KADIN', height: 165, weight: 60 },
        { email: 'doktor1@example.com', password: 'doktor123', role: 'DOKTOR', name: 'Dr. Mehmet', specialty: 'Kardiyoloji' }
    ];
    for (let u of kullanicilar) {
        const hashsifre = await bcrypt.hash(u.password, 10);
        //  Users'e ekleme
        const [res] = await pool.query(
            'INSERT INTO users (email, sifre_hash, role) VALUES (?, ?, ?)',
            [u.email, hashsifre, u.role]
        );
        const u_id = res.insertId;
        console.log(`${u.role} eklendi: ${u.email} (u_id: ${u_id})`);
        // Role'a göre ilgili tabloya ekle
        if (u.role === 'HASTA') {
            const [hastaSatir] = await pool.query(
                'INSERT INTO hastalar (u_id, h_isim, d_tarih, cinsiyet, boy, kilo) VALUES (?, ?, ?, ?, ?, ?)',
                [u_id, u.name, u.birth, u.gender, u.height, u.weight]
            );
            console.log(`Hasta detayı eklendi (h_id: ${hastaSatir.insertId})`);
        } else if (u.role === 'DOKTOR') {
            const [doktorSatir] = await pool.query(
                'INSERT INTO doktorlar (u_id, d_isim, uzmanlik) VALUES (?, ?, ?)',
                [u_id, u.name, u.specialty]
            );
            console.log(`Doktor detayı eklendi (d_id: ${doktorSatir.insertId})`);
        }
    }

}

async function Basitverigirisi() {

    // Kullanıcıları veritabanına ekleme.
    const users = [
        { email: 'admin@example.com', password: process.env.ADMIN_PASS, role: 'ADMIN' },
        { email: 'hasta@example.com', password: 'hasta123', role: 'HASTA' },
        { email: 'doktor@example.com', password: 'doktor123', role: 'DOKTOR' }
    ];

    for (let u of users) {
        const hashsifre = await bcrypt.hash(u.password, 10);
        const [kayitlar] = await pool.query(
            'INSERT INTO users (email, sifre_hash, role) VALUES (?, ?, ?)',
            [u.email, hashsifre, u.role]
        );
        console.log(`${u.role} eklendi: ${u.email} (id: ${kayitlar.insertId})`);
    }


}
function yetkijwt(req, res, next) { //doğrulama fonksiyonu
    const authheader = req.headers['authorization']
    const token = authheader && authheader.split(' ')[1]
    //bearer token, client, sunucuya jwt ile erişim sağlamak için aşağıdaki gibi kullanılan sözdizimidir.
    //Bearer (jwt_token)

    if (!token) return res.sendStatus(401);
    jwt.verify(token, process.env.ACCESS_SECRET_TOKEN, (err, user) => {
        if (err) return res.sendStatus(403);
        req.user = user;
        console.log(req.user);
        next();
    })


}


function login(app) {
    app.post('/login', async (req, res) => {
        const { email, password } = req.body;
        try {
            const [rows] = await pool.query('SELECT * FROM users WHERE email = ?', [email]);
            if (rows.length === 0) return res.status(401).json({ message: 'Kullanıcı bulunamadı' });
            const user = rows[0];
            const match = await bcrypt.compare(password, user.sifre_hash);
            if (!match) return res.status(401).json({ message: 'Şifre yanlış' });
            if (user.role == 'DOKTOR') {
                const [doktorrows] = await pool.query('SELECT onaylanmis_mi from doktorlar where u_id = ?',
                    [user.u_id]);
                if (doktorrows.length === 0) {
                    return res.status(403).json({
                        message: 'Doktor kaydı bulunamadı'
                    });
                }
                const durum = doktorrows[0].onaylanmis_mi;
                if (durum !== 1) {
                    return res.status(403).json({ message: 'Doktor yetkilendirilmemiş!' })
                }
            }
            // JWT oluşturulması
            const accesstoken = jwt.sign(
                { name: user.email, role: user.role, id: user.u_id },
                process.env.ACCESS_SECRET_TOKEN,
                { expiresIn: '1h' }
            );
            res.json({ accesstoken, role: user.role ,u_id: user.u_id});
        } catch (err) {
            console.error(err);
            res.status(500).json({ message: 'Sunucu hatası' });
        }
    });

}

async function main() {

    const app = express();
    app.use(express.json());
    login(app);
    //hasta goruntuleme apisi
    app.get('/admin/hastalar', yetkijwt, async (req, res) => {
        if (req.user.role !== 'ADMIN') return res.sendStatus(403);
        const [hastalar] = await pool.query('SELECT * FROM hastalar');
        res.json(hastalar);
    });
    //doktor goruntuleme apisi
    app.get('/admin/doktorlar', yetkijwt, async (req, res) => {
        if (req.user.role !== 'ADMIN') return res.sendStatus(403);
        const [doktorlar] = await pool.query('SELECT * FROM doktorlar');
        res.json(doktorlar);
    });

    //doktor reddetme ve kabul etme apileri
    //kabul etme
    app.post('/admin/doktorlar/talep/:id/onayla', yetkijwt, async (req, res) => {
        if (req.user.role !== 'ADMIN') return res.sendStatus(403);

        const doktorId = req.params.id;
        const [result] = await pool.query(
            'UPDATE doktorlar SET onaylanmis_mi = TRUE WHERE d_id = ?',
            [doktorId]
        );

        if (result.affectedRows === 0) return res.status(404).json({ message: 'Doktor bulunamadı' });

        res.json({ message: 'Doktor onaylandı' });
    });
    //reddetme apisi
    app.post('/admin/doktorlar/talep/:id/reddet', yetkijwt, async (req, res) => {
        if (req.user.role !== 'ADMIN') return res.sendStatus(403);

        const doktorId = req.params.id;
        const [result] = await pool.query(
            'UPDATE doktorlar set onaylanmis_mi= ? WHERE d_id = ?',
            [-1, doktorId]
        );

        if (result.affectedRows === 0) return res.status(404).json({ message: 'Doktor bulunamadı' });

        res.json({ message: 'Doktor reddedildi' });


    });
    //Hesap oluşturma apileri
    // Hasta create account
    app.post('/register/hasta', async (req, res) => {
        const { email, password, name, birth, cinsiyet, height, weight } = req.body;
        try {
            // Hash password
            const hashed = await bcrypt.hash(password, 10);

            // Users tablosuna ekleme
            const [userRes] = await pool.query(
                'INSERT INTO users (email, sifre_hash, role) VALUES (?, ?, ?)',
                [email, hashed, 'HASTA']
            );
            const u_id = userRes.insertId;
            // Hastalar tablosu ekleme
            await pool.query(
                'INSERT INTO hastalar (u_id, h_isim, d_tarih, cinsiyet, boy, kilo) VALUES (?, ?, ?, ?, ?, ?)',
                [u_id, name, birth, cinsiyet, height, weight]
            );

            res.json({ message: 'Hasta başarıyla kaydedildi', u_id });
        } catch (err) {
            console.error(err);
            if (err.code === 'ER_DUP_ENTRY') {
                res.status(400).json({ message: 'Bu email zaten kayıtlı!' });
            } else {
                res.status(500).json({ message: 'Kayıt hatası' });
            }
        }
    });

    // Doktor create account
    app.post('/register/doktor', async (req, res) => {
        const { email, password, name, specialty, cinsiyet } = req.body;
        try {
            const hashed = await bcrypt.hash(password, 10);

            const [userRes] = await pool.query(
                'INSERT INTO users (email, sifre_hash, role) VALUES (?, ?, ?)',
                [email, hashed, 'DOKTOR']
            );
            const u_id = userRes.insertId;

            await pool.query(
                'INSERT INTO doktorlar (u_id, d_isim,cinsiyet, uzmanlik, onaylanmis_mi) VALUES (?, ?, ?, ?,?)',
                [u_id, name, cinsiyet, specialty, 0] // 
            );

            res.json({ message: 'Doktor kaydı başarıyla oluşturuldu, admin onayı bekleniyor', u_id });
        } catch (err) {
            console.error(err);
            if (err.code === 'ER_DUP_ENTRY') {
                res.status(400).json({ message: 'Bu email zaten kayıtlı!' });
            } else {
                res.status(500).json({ message: 'Kayıt hatası' });
            }
        }

    });
    //Hasta silme apisi
    app.delete('/admin/hastalar/:id', yetkijwt, async (req, res) => {
        if (req.user.role !== 'ADMIN') return res.sendStatus(403);
        const h_id = req.params.id;

        try {
            const [rows] = await pool.query('SELECT u_id FROM hastalar WHERE h_id = ?', [h_id]);
            if (rows.length === 0) return res.status(404).json({ message: 'Hasta bulunamadı' });
            const u_id = rows[0].u_id;

            await pool.query('DELETE FROM hastalar WHERE h_id = ?', [h_id]);
            await pool.query('DELETE FROM users WHERE u_id = ?', [u_id]);

            res.json({ message: 'Hasta ve kullanıcı başarıyla silindi' });
        } catch (err) {
            console.error(err);
            res.status(500).json({ message: 'Silme hatası' });
        }
    });
    //Doktor Silme Apisi
    // Silme apisi
    app.delete('/admin/doktorlar/:id', yetkijwt, async (req, res) => {
        if (req.user.role !== 'ADMIN') return res.sendStatus(403);
        const d_id = req.params.id;

        try {
            const [rows] = await pool.query('SELECT u_id FROM doktorlar WHERE d_id = ?', [d_id]);
            if (rows.length === 0) return res.status(404).json({ message: 'Doktor bulunamadı' });
            const u_id = rows[0].u_id;
            await pool.query('DELETE FROM doktorlar WHERE d_id = ?', [d_id]);
            await pool.query('DELETE FROM users WHERE u_id = ?', [u_id]);
            res.json({ message: 'Doktor ve kullanıcı başarıyla silindi' });
        } catch (err) {
            console.error(err);
            res.status(500).json({ message: 'Silme hatası' });
        }
    });

    //Hasta profil apileri
    app.get('/hasta/profil', yetkijwt, async (req, res) => {
        if (req.user.role !== 'HASTA') return res.sendStatus(403);

        const u_id = req.user.id;

        const [rows] = await pool.query(
            'SELECT h_isim, d_tarih, cinsiyet, boy, kilo FROM hastalar WHERE u_id = ?',
            [u_id]
        );

        if (rows.length === 0)
            return res.status(404).json({ message: 'Hasta bulunamadı' });

        res.json(rows[0]);
    });

    app.put('/hasta/profil', yetkijwt, async (req, res) => {
        if (req.user.role !== 'HASTA') return res.sendStatus(403);

        const { name, birth, cinsiyet, boy, kilo } = req.body;
        const u_id = req.user.id;
        const formattedBirth = birth.split('T')[0];

        await pool.query(
            `UPDATE hastalar 
     SET h_isim = ?, d_tarih = ?, cinsiyet = ?, boy = ?, kilo = ?
     WHERE u_id = ?`,
            [name, formattedBirth, cinsiyet, boy, kilo, u_id]
        );

        res.json({ message: 'Profil güncellendi' });
        console.log("PUT ÇALIŞTI");
    });
    //Hasta ilaç apileri
    app.get('/hasta/ilaclar', yetkijwt, async (req, res) => {
  try {
    
  
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]  
    );
    
    if (!hastaRows.length) {
      console.log('❌ Hasta kaydı bulunamadı');
      return res.status(404).json({ message: 'Hasta kaydı bulunamadı' });
    }
    
    const h_id = hastaRows[0].h_id;  // ✅ İşte gerçek H_ID
    console.log('✅ Bulunan h_id:', h_id);
    
    const [rows] = await pool.query(
      'SELECT * FROM ilaclar WHERE h_id = ? AND aktif_mi = 1',
      [h_id]  // ✅ Doğru H_ID ile sorgula
    );
    
    console.log('✅ İlaç sayısı:', rows.length);
    res.json(rows);
  } catch (err) {
    console.error('Hata:', err);
    res.status(500).json({ message: err.message });
  }
});
    //ilaç ekleme
    app.post('/hasta/ilaclar', yetkijwt, async (req, res) => {
  try {
    console.log('➕ POST ilaç - u_id:', req.user.id);
    
    // U_ID'den H_ID'yi bul
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );
    
    if (!hastaRows.length) {
      return res.status(404).json({ message: 'Hasta kaydı bulunamadı' });
    }
    
    const h_id = hastaRows[0].h_id;  // ✅ Doğru H_ID
    console.log('✅ Kullanılacak h_id:', h_id);
    
    const { ilac_adi, doz, baslangic_tarih, bitis_tarih } = req.body;
    
    const [result] = await pool.query(
      'INSERT INTO ilaclar (h_id, ilac_adi, doz, baslangic_tarih, bitis_tarih, ekleyen_rol, aktif_mi) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [h_id, ilac_adi, doz, baslangic_tarih.split('T')[0], bitis_tarih.split('T')[0], 'HASTA', 1]
    );
    
    console.log('✅ İlaç eklendi, ID:', result.insertId);
    res.status(201).json({ ilac_id: result.insertId, h_id: h_id });
  } catch (err) {
    console.error('Hata:', err);
    res.status(500).json({ message: err.message });
  }
});
    //ilaç değiştirme
    // Hasta ilaç güncellemeapp.put('/hasta/ilaclar/:id', yetkijwt, async (req, res) => {
 app.put('/hasta/ilaclar/:id', yetkijwt, async (req, res) => {
  try {
    const ilac_id = req.params.id;
    let { ilac_adi, doz, baslangic_tarih, bitis_tarih } = req.body;

    // 🔹 "mg" ve diğer karakterleri kaldır, sayıya çevir
    if (doz !== undefined && doz !== null) {
      doz = parseInt(doz.toString().replace(/[^0-9]/g, '')); // "150mg" -> 150
      if (isNaN(doz)) return res.status(400).json({ message: 'Geçersiz doz' });
    } else {
      doz = null;
    }

    // Tarihleri sadece tarih kısmına düşür
    if (baslangic_tarih) baslangic_tarih = baslangic_tarih.split('T')[0];
    if (bitis_tarih) bitis_tarih = bitis_tarih.split('T')[0];

    // U_ID’den h_id bul
    const [hastaRows] = await pool.query('SELECT h_id FROM hastalar WHERE u_id = ?', [req.user.id]);
    if (!hastaRows.length) return res.status(404).json({ message: 'Hasta kaydı bulunamadı' });
    const h_id = hastaRows[0].h_id;

    // Güncelleme sorgusu
    const [result] = await pool.query(
      'UPDATE ilaclar SET ilac_adi = ?, doz = ?, baslangic_tarih = ?, bitis_tarih = ? WHERE ilac_id = ? AND h_id = ?',
      [ilac_adi, doz, baslangic_tarih, bitis_tarih, ilac_id, h_id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: 'İlaç bulunamadı veya değişiklik yok' });
    }

    res.json({ message: 'İlaç güncellendi' });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: err.message });
  }
 });
    //ilaç kayıtlar
    app.get('/hasta/ilaclar/:id/kaydi', yetkijwt, async (req, res) => {
  try {
    const ilac_id = req.params.id;

    // Hasta ID
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );
    if (!hastaRows.length) return res.status(404).json({ message: 'Hasta kaydı bulunamadı' });

    const h_id = hastaRows[0].h_id;

    const [kayitlar] = await pool.query(
      'SELECT * FROM ilac_kaydi WHERE ilac_id = ? ORDER BY alis_tarihi DESC',
      [ilac_id]
    );

    res.json(kayitlar);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: err.message });
  }
    });
    //ilaçkayıt ekleme
    app.post('/hasta/ilaclar/:id/kaydi', yetkijwt, async (req, res) => {
  try {
    const ilac_id = req.params.id;
    const { alis_tarihi, ilac_notu } = req.body;

    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );
    if (!hastaRows.length) return res.status(404).json({ message: 'Hasta kaydı bulunamadı' });

    const h_id = hastaRows[0].h_id;

    const [result] = await pool.query(
      'INSERT INTO ilac_kaydi (ilac_id, alis_tarihi, ilac_notu) VALUES (?, ?, ?)',
      [ilac_id, alis_tarihi, ilac_notu || null]
    );

    res.status(201).json({ kayit_id: result.insertId });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: err.message });
  }
    });
    //ÖLÇÜMER
// Kan basinclari
app.get('/hasta/olcum/kan_basinclari', yetkijwt, async (req, res) => {
  if (req.user.role !== 'HASTA') return res.sendStatus(403);
  try {
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );
    if (!hastaRows.length) return res.status(404).json({ message: 'Hasta kaydı bulunamadı' });
    const h_id = hastaRows[0].h_id;

    const [rows] = await pool.query(
      'SELECT * FROM kan_basinclari WHERE h_id = ? ORDER BY olcum_tarihi DESC',
      [h_id]
    );
    res.json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: err.message });
  }
});

app.post('/hasta/olcum/kan_basinclari', yetkijwt, async (req, res) => {
  if (req.user.role !== 'HASTA') return res.sendStatus(403);
  try {
    const { sistolic, diyastolic, nabiz } = req.body;
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );
    if (!hastaRows.length) return res.status(404).json({ message: 'Hasta kaydı bulunamadı' });
    const h_id = hastaRows[0].h_id;

    const [result] = await pool.query(
      'INSERT INTO kan_basinclari (h_id, sistolic, diyastolic, nabiz) VALUES (?, ?, ?, ?)',
      [h_id, sistolic, diyastolic, nabiz]
    );
    res.status(201).json({ b_id: result.insertId });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: err.message });
  }
});
    //Kan sekerleri
    app.get('/hasta/olcum/kan_sekerleri', yetkijwt, async (req, res) => {
  if (req.user.role !== 'HASTA') return res.sendStatus(403);
  try {
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );
    const h_id = hastaRows[0].h_id;

    const [rows] = await pool.query(
      'SELECT * FROM kan_sekerleri WHERE h_id = ? ORDER BY olcum_tarihi DESC',
      [h_id]
    );
    res.json(rows);
  } catch (err) { res.status(500).json({ message: err.message }); }
});

app.post('/hasta/olcum/kan_sekerleri', yetkijwt, async (req, res) => {
  try {
    const { deger_mg_dl } = req.body;
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );
    const h_id = hastaRows[0].h_id;

    const [result] = await pool.query(
      'INSERT INTO kan_sekerleri (h_id, deger_mg_dl) VALUES (?, ?)',
      [h_id, deger_mg_dl]
    );
    res.status(201).json({ ks_id: result.insertId });
  } catch (err) { res.status(500).json({ message: err.message }); }
});
// Satürasyonlar
app.get('/hasta/olcum/satursayonlar', yetkijwt, async (req, res) => {
  try {
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );
    const h_id = hastaRows[0].h_id;

    const [rows] = await pool.query(
      'SELECT * FROM satursayonlar WHERE h_id = ? ORDER BY olcum_tarihi DESC',
      [h_id]
    );
    res.json(rows);
  } catch (err) { res.status(500).json({ message: err.message }); }
});

app.post('/hasta/olcum/satursayonlar', yetkijwt, async (req, res) => {
  try {
    const { yuzde_degeri } = req.body;
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );
    const h_id = hastaRows[0].h_id;

    const [result] = await pool.query(
      'INSERT INTO satursayonlar (h_id, yuzde_degeri) VALUES (?, ?)',
      [h_id, yuzde_degeri]
    );
    res.status(201).json({ o2_id: result.insertId });
  } catch (err) { res.status(500).json({ message: err.message }); }
});
// Sıcaklıklar
app.get('/hasta/olcum/sicakliklar', yetkijwt, async (req, res) => {
  try {
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );
    const h_id = hastaRows[0].h_id;

    const [rows] = await pool.query(
      'SELECT * FROM sicakliklar WHERE h_id = ? ORDER BY olcum_tarihi DESC',
      [h_id]
    );
    res.json(rows);
  } catch (err) { res.status(500).json({ message: err.message }); }
});

app.post('/hasta/olcum/sicakliklar', yetkijwt, async (req, res) => {
  try {
    const { sicaklik } = req.body;
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );
    const h_id = hastaRows[0].h_id;

    const [result] = await pool.query(
      'INSERT INTO sicakliklar (h_id, sicaklik) VALUES (?, ?)',
      [h_id, sicaklik]
    );
    res.status(201).json({ s_id: result.insertId });
  } catch (err) { res.status(500).json({ message: err.message }); }
});
// Kilolar
app.get('/hasta/olcum/kilolar', yetkijwt, async (req, res) => {
  try {
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );
    const h_id = hastaRows[0].h_id;

    const [rows] = await pool.query(
      'SELECT * FROM kilolar WHERE h_id = ? ORDER BY olcum_tarihi DESC',
      [h_id]
    );
    res.json(rows);
  } catch (err) { res.status(500).json({ message: err.message }); }
});

app.post('/hasta/olcum/kilolar', yetkijwt, async (req, res) => {
  try {
    const { kilo } = req.body;
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );
    const h_id = hastaRows[0].h_id;

    const [result] = await pool.query(
      'INSERT INTO kilolar (h_id, kilo) VALUES (?, ?)',
      [h_id, kilo]
    );
    res.status(201).json({ kilo_id: result.insertId });
  } catch (err) { res.status(500).json({ message: err.message }); }
});

  //Doktor profil apisi
  // Doktor kendi profilini gör
app.get('/doktor/profil', yetkijwt, async (req, res) => {
  if (req.user.role !== 'DOKTOR') return res.sendStatus(403);

  try {
    const [doktorRows] = await pool.query(
      'SELECT d_id, d_isim, cinsiyet, uzmanlik, son_bakim_tarihi, d_son_giris, onaylanmis_mi FROM doktorlar WHERE u_id = ?',
      [req.user.id]
    );
    if (!doktorRows.length) return res.status(404).json({ message: 'Doktor kaydı bulunamadı' });

    res.json(doktorRows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: err.message });
  }
});
// Doktor profil güncelleme
app.put('/doktor/profil', yetkijwt, async (req, res) => {
  if (req.user.role !== 'DOKTOR') return res.sendStatus(403);

  const { name, cinsiyet, uzmanlik } = req.body;

  if (!name || !cinsiyet || !uzmanlik) {
    return res.status(400).json({ message: 'Tüm alanlar doldurulmalıdır' });
  }

  try {
    // Önce doktor kaydını bul
    const [doktorRows] = await pool.query(
      'SELECT d_id FROM doktorlar WHERE u_id = ?',
      [req.user.id]
    );

    if (!doktorRows.length) return res.status(404).json({ message: 'Doktor kaydı bulunamadı' });

    const d_id = doktorRows[0].d_id;

    // Güncelle
    await pool.query(
      'UPDATE doktorlar SET d_isim = ?, cinsiyet = ?, uzmanlik = ? WHERE d_id = ?',
      [name, cinsiyet, uzmanlik, d_id]
    );

    // Güncellenmiş profili geri döndür
    const [updatedRows] = await pool.query(
      'SELECT d_id, d_isim, cinsiyet, uzmanlik, son_bakim_tarihi, d_son_giris, onaylanmis_mi FROM doktorlar WHERE d_id = ?',
      [d_id]
    );

    res.json(updatedRows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: err.message });
  }
});
  //hasta doktor gor
  app.get('/hasta/doktorlar', yetkijwt, async (req, res) => {
  if (req.user.role !== 'HASTA') return res.sendStatus(403);

  try {
    // hasta h_id
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );
    if (!hastaRows.length)
      return res.status(404).json({ message: 'Hasta bulunamadı' });

    const h_id = hastaRows[0].h_id;

    // onaylı + henüz bağlı olmayan doktorlar
    const [doktorlar] = await pool.query(`
      SELECT 
        d.d_id,
        d.d_isim,
        d.uzmanlik,
        d.cinsiyet
      FROM doktorlar d
      WHERE d.onaylanmis_mi = 1
        AND d.d_id NOT IN (
          SELECT d_id FROM hasta_doktor WHERE h_id = ?
        )
    `, [h_id]);

    res.json(doktorlar);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: err.message });
  }
});
// Hasta bir doktora bağlantı isteği gönderir
app.post('/hasta/doktorlar/:id/baglanti', yetkijwt, async (req, res) => {
  if (req.user.role !== 'HASTA') return res.sendStatus(403);

  const doktorId = req.params.id;

  try {
    // Hasta h_id
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );

    if (!hastaRows.length) return res.status(404).json({ message: 'Hasta bulunamadı' });
    const h_id = hastaRows[0].h_id;

    // Baglanti taleplerini ekle
    const [result] = await pool.query(
      'INSERT INTO baglanti_talepleri (h_id, d_id) VALUES (?, ?)',
      [h_id, doktorId]
    );

    res.status(201).json({
      message: 'Bağlantı isteği gönderildi',
      t_id: result.insertId,
      h_id,
      d_id: doktorId
    });

  } catch (err) {
    // Eğer UNIQUE hatası ise daha önce istek atılmış demektir
    if (err.code === 'ER_DUP_ENTRY') {
      return res.status(400).json({ message: 'Bu doktora zaten bir istek göndermişsiniz' });
    }

    console.error(err);
    res.status(500).json({ message: 'Sunucu hatası' });
  }
});
// Hasta bağlantı isteğini iptal etme / reddetme
app.delete('/hasta/doktorlar/:d_id/istek', yetkijwt, async (req, res) => {
  if (req.user.role !== 'HASTA') return res.sendStatus(403);

  const doktorId = req.params.d_id;
  const u_id = req.user.id;

  try {
    // h_id'yi bul
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [u_id]
    );
    if (!hastaRows.length)
      return res.status(404).json({ message: 'Hasta kaydı bulunamadı' });

    const h_id = hastaRows[0].h_id;

    // İlgili bağlantı talebini sil
    const [result] = await pool.query(
      'DELETE FROM baglanti_talepleri WHERE h_id = ? AND d_id = ?',
      [h_id, doktorId]
    );

    if (result.affectedRows === 0)
      return res.status(404).json({ message: 'İstek bulunamadı veya zaten silinmiş' });

    res.json({ message: 'Bağlantı isteği iptal edildi / reddedildi' });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: err.message });
  }
});
// Hasta bağlantı taleplerini listeleme
app.get('/hasta/doktorlar/talepler', yetkijwt, async (req, res) => {
  if (req.user.role !== 'HASTA') return res.sendStatus(403);

  try {
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );
    if (!hastaRows.length) return res.status(404).json({ message: 'Hasta bulunamadı' });

    const h_id = hastaRows[0].h_id;

    const [talepler] = await pool.query(
      `SELECT t.t_id, t.durum, t.talep_tarihi, d.d_id, d.d_isim, d.uzmanlik
       FROM baglanti_talepleri t
       JOIN doktorlar d ON t.d_id = d.d_id
       WHERE t.h_id = ?
       ORDER BY t.talep_tarihi DESC`,
      [h_id]
    );

    res.json(talepler);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: err.message });
  }
});
// Hasta bağlantı talebi silme (sadece talep)
app.delete('/hasta/doktorlar/talepler/:t_id', yetkijwt, async (req, res) => {
  // Sadece HASTA rolü izinli
  if (req.user.role !== 'HASTA') return res.sendStatus(403);

  const tId = req.params.t_id;

  try {
    // Hasta id'sini al
    const [hastaRows] = await pool.query(
      'SELECT h_id FROM hastalar WHERE u_id = ?',
      [req.user.id]
    );

    if (!hastaRows.length) return res.status(404).json({ message: 'Hasta bulunamadı' });
    const h_id = hastaRows[0].h_id;

    // Talebi sil
    const [deleteResult] = await pool.query(
      'DELETE FROM baglanti_talepleri WHERE t_id = ? AND h_id = ?',
      [tId, h_id]
    );

    if (deleteResult.affectedRows === 0) {
      return res.status(404).json({ message: 'Talep bulunamadı veya zaten silinmiş' });
    }

    res.json({ message: 'Talep başarıyla silindi' });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: err.message });
  }
});
  
  // Doktor kendisine gelen bağlantı taleplerini görür
app.get('/doktor/talepler', yetkijwt, async (req, res) => {
    if (req.user.role !== 'DOKTOR') return res.sendStatus(403);

    try {
        // JWT'den u_id al
        const u_id = req.user.id;

        // Gerçek doktor id'sini al
        const [doktorRows] = await pool.query(
            'SELECT d_id FROM doktorlar WHERE u_id = ?',
            [u_id]
        );
        if (!doktorRows.length) return res.status(404).json({ message: 'Doktor kaydı bulunamadı' });

        const d_id = doktorRows[0].d_id;

        // Doktora gelen talepler
        const [talepler] = await pool.query(`
            SELECT t.t_id, t.durum, t.talep_tarihi,
                   h.h_id, h.h_isim, h.cinsiyet
            FROM baglanti_talepleri t
            JOIN hastalar h ON t.h_id = h.h_id
            WHERE t.d_id = ?
            ORDER BY t.talep_tarihi DESC
        `, [d_id]);

        res.json(talepler);

    } catch (err) {
        console.error(err);
        res.status(500).json({ message: err.message });
    }
});
  app.post('/doktor/talepler/:t_id/kabul', yetkijwt, async (req, res) => {
    if (req.user.role !== 'DOKTOR') return res.sendStatus(403);

    const t_id = req.params.t_id;

    try {
        const u_id = req.user.id;
        const [doktorRows] = await pool.query('SELECT d_id FROM doktorlar WHERE u_id = ?', [u_id]);
        if (!doktorRows.length) return res.status(404).json({ message: 'Doktor kaydı bulunamadı' });
        const d_id = doktorRows[0].d_id;

        // Taleplerdeki kayıt doğrulaması
        const [talepler] = await pool.query('SELECT * FROM baglanti_talepleri WHERE t_id = ? AND d_id = ?', [t_id, d_id]);
        if (!talepler.length) return res.status(404).json({ message: 'Talep bulunamadı' });

        const h_id = talepler[0].h_id;

        // 1️⃣ Hasta-Doktor bağlantısını ekle
        await pool.query('INSERT IGNORE INTO hasta_doktor (h_id, d_id) VALUES (?, ?)', [h_id, d_id]);

        // 2️⃣ Talep durumunu güncelle
        await pool.query('UPDATE baglanti_talepleri SET durum = "KABUL" WHERE t_id = ?', [t_id]);

        res.json({ message: 'Bağlantı talebi kabul edildi' });

    } catch (err) {
        console.error(err);
        res.status(500).json({ message: err.message });
    }
});
app.post('/doktor/talepler/:t_id/red', yetkijwt, async (req, res) => {
    if (req.user.role !== 'DOKTOR') return res.sendStatus(403);

    const t_id = req.params.t_id;

    try {
        const u_id = req.user.id;
        const [doktorRows] = await pool.query('SELECT d_id FROM doktorlar WHERE u_id = ?', [u_id]);
        if (!doktorRows.length) return res.status(404).json({ message: 'Doktor kaydı bulunamadı' });
        const d_id = doktorRows[0].d_id;

        // Talep doğrulama
        const [talepler] = await pool.query('SELECT * FROM baglanti_talepleri WHERE t_id = ? AND d_id = ?', [t_id, d_id]);
        if (!talepler.length) return res.status(404).json({ message: 'Talep bulunamadı' });

        // Durumu RED olarak güncelle
        await pool.query('UPDATE baglanti_talepleri SET durum = "RED" WHERE t_id = ?', [t_id]);

        res.json({ message: 'Bağlantı talebi reddedildi' });

    } catch (err) {
        console.error(err);
        res.status(500).json({ message: err.message });
    }
});  
// Hasta bağlı olduğu doktorları listeler
app.get('/hasta/doktorlar/bagli', yetkijwt, async (req, res) => {
    if (req.user.role !== 'HASTA') return res.sendStatus(403);

    try {
        const u_id = req.user.id;

        // Kullanıcının hasta kaydını al
        const [hastaRows] = await pool.query(
            'SELECT h_id FROM hastalar WHERE u_id = ?',
            [u_id]
        );

        if (!hastaRows.length) {
            return res.status(404).json({ message: 'Hasta bulunamadı' });
        }

        const h_id = hastaRows[0].h_id;

        // Sadece hasta-doktor ilişkisine göre bağlı doktorları al
        const [doktorlar] = await pool.query(`
            SELECT d.d_id, d.d_isim, d.uzmanlik, d.son_bakim_tarihi, u.email
            FROM hasta_doktor hd
            JOIN doktorlar d ON hd.d_id = d.d_id
            JOIN users u ON d.u_id = u.u_id
            WHERE hd.h_id = ?
            ORDER BY hd.baglanti_tarihi DESC
        `, [h_id]);

        res.json({ doktorlar });

    } catch (err) {
        console.error(err);
        res.status(500).json({ message: err.message });
    }
});
  //doktor hasta ölçüm görüntüleme apileri
  // Doktor bağlı olduğu hastaların ölçümlerini alır
app.get('/doktor/hasta/:h_id/olcumler', yetkijwt, async (req, res) => {
  if (req.user.role !== 'DOKTOR') return res.sendStatus(403);

  const h_id = req.params.h_id;

  try {
    const u_id = req.user.id;

    // Doktor ID'sini al
    const [doktorRows] = await pool.query(
      'SELECT d_id FROM doktorlar WHERE u_id = ?',
      [u_id]
    );
    if (!doktorRows.length) return res.status(404).json({ message: 'Doktor bulunamadı' });
    const d_id = doktorRows[0].d_id;

    // Hasta-Doktor bağlantısını kontrol et
    const [baglantiRows] = await pool.query(
      'SELECT * FROM hasta_doktor WHERE h_id = ? AND d_id = ?',
      [h_id, d_id]
    );
    if (!baglantiRows.length) return res.status(403).json({ message: 'Bu hastaya erişiminiz yok' });

    // Ölçümleri al
    const [kanBasinc] = await pool.query(
      'SELECT sistolic, diyastolic, nabiz, olcum_tarihi FROM kan_basinclari WHERE h_id = ? ORDER BY olcum_tarihi DESC',
      [h_id]
    );
    const [kanSeker] = await pool.query(
      'SELECT deger_mg_dl, olcum_tarihi FROM kan_sekerleri WHERE h_id = ? ORDER BY olcum_tarihi DESC',
      [h_id]
    );
    const [kilolar] = await pool.query(
      'SELECT kilo, olcum_tarihi FROM kilolar WHERE h_id = ? ORDER BY olcum_tarihi DESC',
      [h_id]
    );
    const [saturasyon] = await pool.query(
      'SELECT yuzde_degeri, olcum_tarihi FROM satursayonlar WHERE h_id = ? ORDER BY olcum_tarihi DESC',
      [h_id]
    );
    const [sicaklik] = await pool.query(
      'SELECT sicaklik, olcum_tarihi FROM sicakliklar WHERE h_id = ? ORDER BY olcum_tarihi DESC',
      [h_id]
    );

    res.json({
      kanBasinc,
      kanSeker,
      kilolar,
      saturasyon,
      sicaklik,
    });

  } catch (err) {
    console.error(err);
    res.status(500).json({ message: err.message });
  }
});
// Doktorun bağlı olduğu hastaların ilaçlarını listeleme
app.get('/doktor/hastalar/ilaclar', yetkijwt, async (req, res) => {
    if (req.user.role !== 'DOKTOR') return res.sendStatus(403);

    try {
        // Doktor ID'sini al
        const [doktorRows] = await pool.query('SELECT d_id FROM doktorlar WHERE u_id = ?', [req.user.id]);
        if (!doktorRows.length) return res.status(404).json({ message: 'Doktor kaydı bulunamadı' });
        const d_id = doktorRows[0].d_id;

        // Doktorun bağlı olduğu hastaları bul
        const [hastalar] = await pool.query(
            'SELECT h.h_id, h.h_isim FROM hasta_doktor hd JOIN hastalar h ON hd.h_id = h.h_id WHERE hd.d_id = ?',
            [d_id]
        );

        if (!hastalar.length) return res.json([]);

        // Tüm hastaların ilaçlarını al
        const h_ids = hastalar.map(h => h.h_id);
        const [ilaclar] = await pool.query(
            `SELECT i.*, h.h_isim 
             FROM ilaclar i 
             JOIN hastalar h ON i.h_id = h.h_id 
             WHERE i.h_id IN (?) AND i.aktif_mi = 1
             ORDER BY i.ilac_olusturulma_tarihi DESC`,
            [h_ids]
        );

        res.json(ilaclar);
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: err.message });
    }
});

// Doktor bir hastanın ilacını güncelleme
app.put('/doktor/ilaclar/:id', yetkijwt, async (req, res) => {
    if (req.user.role !== 'DOKTOR') return res.sendStatus(403);

    try {
        const ilac_id = req.params.id;
        const { ilac_adi, doz, baslangic_tarih, bitis_tarih, aktif_mi } = req.body;

        const [doktorRows] = await pool.query('SELECT d_id FROM doktorlar WHERE u_id = ?', [req.user.id]);
        if (!doktorRows.length) return res.status(404).json({ message: 'Doktor kaydı bulunamadı' });
        const d_id = doktorRows[0].d_id;

        // İlacın doktorun hastalarından biri tarafından eklenmiş olduğundan emin ol
        const [ilacRows] = await pool.query(
            'SELECT i.h_id FROM ilaclar i JOIN hasta_doktor hd ON i.h_id = hd.h_id WHERE i.ilac_id = ? AND hd.d_id = ?',
            [ilac_id, d_id]
        );
        if (!ilacRows.length) return res.status(404).json({ message: 'İlaç bulunamadı veya erişim yetkiniz yok' });

        // Güncelle
        const [result] = await pool.query(
            'UPDATE ilaclar SET ilac_adi = ?, doz = ?, baslangic_tarih = ?, bitis_tarih = ?, aktif_mi = ? WHERE ilac_id = ?',
            [ilac_adi, doz, baslangic_tarih?.split('T')[0], bitis_tarih?.split('T')[0], aktif_mi, ilac_id]
        );

        res.json({ message: 'İlaç güncellendi' });
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: err.message });
    }
});

// Doktor bir hastanın ilacını silme
app.delete('/doktor/ilaclar/:id', yetkijwt, async (req, res) => {
    if (req.user.role !== 'DOKTOR') return res.sendStatus(403);

    try {
        const ilac_id = req.params.id;

        const [doktorRows] = await pool.query('SELECT d_id FROM doktorlar WHERE u_id = ?', [req.user.id]);
        if (!doktorRows.length) return res.status(404).json({ message: 'Doktor kaydı bulunamadı' });
        const d_id = doktorRows[0].d_id;

        // İlacın doktorun hastalarından biri tarafından eklenmiş olduğundan emin ol
        const [ilacRows] = await pool.query(
            'SELECT i.h_id FROM ilaclar i JOIN hasta_doktor hd ON i.h_id = hd.h_id WHERE i.ilac_id = ? AND hd.d_id = ?',
            [ilac_id, d_id]
        );
        if (!ilacRows.length) return res.status(404).json({ message: 'İlaç bulunamadı veya erişim yetkiniz yok' });

        await pool.query('DELETE FROM ilaclar WHERE ilac_id = ?', [ilac_id]);
        res.json({ message: 'İlaç silindi' });
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: err.message });
    }
});

// Doktor bir hastanın ilac kayıtlarını görme
app.get('/doktor/ilaclar/:id/kaydi', yetkijwt, async (req, res) => {
    if (req.user.role !== 'DOKTOR') return res.sendStatus(403);

    try {
        const ilac_id = req.params.id;

        const [doktorRows] = await pool.query('SELECT d_id FROM doktorlar WHERE u_id = ?', [req.user.id]);
        if (!doktorRows.length) return res.status(404).json({ message: 'Doktor kaydı bulunamadı' });
        const d_id = doktorRows[0].d_id;

        // İlacın doktorun hastalarından biri tarafından eklenmiş olduğundan emin ol
        const [ilacRows] = await pool.query(
            'SELECT i.h_id FROM ilaclar i JOIN hasta_doktor hd ON i.h_id = hd.h_id WHERE i.ilac_id = ? AND hd.d_id = ?',
            [ilac_id, d_id]
        );
        if (!ilacRows.length) return res.status(404).json({ message: 'İlaç bulunamadı veya erişim yetkiniz yok' });

        const [kayitlar] = await pool.query(
            'SELECT * FROM ilac_kaydi WHERE ilac_id = ? ORDER BY alis_tarihi DESC',
            [ilac_id]
        );

        res.json(kayitlar);
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: err.message });
    }
});  
  
// Hasta veya doktor mesaj gönderir
app.post('/doktor/mesaj/:b_id', yetkijwt, async (req, res) => {
    const b_id = req.params.b_id;
    const { mesaj } = req.body;
    const u_id = req.user.id;

    try {
        // b_id ile hasta_doktor bağlantısını al
        const [baglanti] = await pool.query(
            'SELECT * FROM hasta_doktor WHERE b_id = ?',
            [b_id]
        );

        if (!baglanti.length) 
            return res.status(404).json({ message: 'Bağlantı bulunamadı' });

        // Kullanıcı bağlantıda mı?
        if (![baglanti[0].h_id, baglanti[0].d_id].includes(u_id)) {
            return res.status(403).json({ message: 'Bu bağlantı için yetkiniz yok' });
        }

        // Mesajı ekle
        const [result] = await pool.query(
            'INSERT INTO mesajlar (b_id, gonderen_id, mesaj) VALUES (?, ?, ?)',
            [b_id, u_id, mesaj]
        );

        res.status(201).json({ message: 'Mesaj gönderildi', m_id: result.insertId });
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: err.message });
    }
});

// Hasta veya doktor mesajları görür
app.get('/doktor/mesaj/:b_id', yetkijwt, async (req, res) => {
    const b_id = req.params.b_id;
    const u_id = req.user.id;

    try {
        const [baglanti] = await pool.query(
            'SELECT * FROM hasta_doktor WHERE b_id = ?',
            [b_id]
        );

        if (!baglanti.length) 
            return res.status(404).json({ message: 'Bağlantı bulunamadı' });

        if (![baglanti[0].h_id, baglanti[0].d_id].includes(u_id)) {
            return res.status(403).json({ message: 'Bu bağlantı için yetkiniz yok' });
        }

        const [mesajlar] = await pool.query(
            `SELECT m.m_id, m.gonderen_id, u.email AS gonderen_email, m.mesaj, m.gonderilme_tarihi
             FROM mesajlar m
             JOIN users u ON m.gonderen_id = u.u_id
             WHERE m.b_id = ? ORDER BY m.gonderilme_tarihi ASC`,
            [b_id]
        );

        res.json(mesajlar);
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: err.message });
    }
});
  
  
app.listen(3000, '0.0.0.0', () => console.log("Server running"));
}
main();
//ekleKullanici();
//Basitverigirisi();
process.on('SIGINT', async () => {
    await pool.end();
    console.log('DB bağlantısı kapatıldı.');
    process.exit();
});
