const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');

const app = express();
const PORT = 4001; 

app.use(cors());
app.use(bodyParser.json());

app.get('/', (req, res) => {
    res.status(200).json({ message: "Notification Service Ready!" });
});

app.post('/notify', (req, res) => {
    const { title, type } = req.body;
    
    console.log(`[LOG] 🔔 Mengirim Notifikasi ke Admin...`);
    console.log(`[LOG] 📝 Ada laporan baru: ${title} (${type})`);
    console.log(`[LOG] ✅ Notifikasi Berhasil Terkirim!`);

    res.status(200).json({ 
        status: "success", 
        message: "Notifikasi berhasil dikirim ke sistem!" 
    });
});

app.listen(PORT, () => {
    console.log(`Notification Service running on port ${PORT}`);
});