const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');
const db = require('./config/koneksi'); 
const response = require('./helpers/response'); 

const app = express();
const PORT = process.env.PORT || 1001;

app.use(cors());
app.use(bodyParser.json());

app.get('/', (req, res) => {
    response(200, "API Auth Service Ready", "Success", res);
});

app.post('/login', (req, res) => {
    const { nim, password } = req.body;
    const sql = `SELECT * FROM users WHERE nim = ? AND password = ?`;
    
    db.query(sql, [nim, password], (err, result) => {
        if (err) return response(500, null, "Internal Server Error", res);
        
        if (result.length > 0) {
            const user = result[0];
            response(200, user, "Login Berhasil", res);
        } else {
            response(401, null, "NIM atau Password Salah", res);
        }
    });
});

app.post('/register', (req, res) => {
    const { nim, name, password, whatsapp } = req.body;
    const sql = `INSERT INTO users (nim, name, password, whatsapp) VALUES (?, ?, ?, ?)`;

    db.query(sql, [nim, name, password, whatsapp], (err, result) => {
        if (err) return response(500, null, "Gagal Register", res);
        response(201, { id: result.insertId }, "Register Berhasil", res);
    });
});

app.listen(PORT, () => {
    console.log(`Auth Service running on port ${PORT}`);
});