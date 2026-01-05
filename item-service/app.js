const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');
const db = require('./config/koneksi');
const response = require('./helpers/response');

const app = express();
const PORT = process.env.PORT || 3001;

app.use(cors());
app.use(bodyParser.json());

app.get('/', (req, res) => {
    response(200, "Service Item (Iza) Ready!", "Success", res);
});

app.get('/items', (req, res) => {
    const sql = `SELECT * FROM items ORDER BY created_at DESC`;
    
    db.query(sql, (err, result) => {
        if (err) return response(500, null, "Gagal ambil data", res);
        response(200, result, "List Barang Found-IT", res);
    });
});

app.post('/items', (req, res) => {
    const { user_id, title, description, type, location_id, category_id, image_url } = req.body;

    if(!title || !user_id || !type) {
        return response(400, null, "Data tidak lengkap!", res);
    }

    const sql = `INSERT INTO items (user_id, title, description, type, date, location_id, category_id, image_url) 
                 VALUES (?, ?, ?, ?, NOW(), ?, ?, ?)`;
    
    db.query(sql, [user_id, title, description, type, location_id, category_id, image_url], (err, result) => {
        if (err) {
            console.log(err);
            return response(500, null, "Gagal simpan barang", res);
        }
        
        response(201, { id: result.insertId }, "Berhasil Posting Barang!", res);
    });
});

app.put('/items/:id/claim', (req, res) => {
    const itemId = req.params.id;
    const sql = `UPDATE items SET status = 'CLAIMED' WHERE id = ?`;
    
    db.query(sql, [itemId], (err, result) => {
        if (err) return response(500, null, "Gagal update status", res);
        response(200, result, "Barang berhasil diklaim!", res);
    });
});

app.listen(PORT, () => {
    console.log(`Item Service running on port ${PORT}`);
});