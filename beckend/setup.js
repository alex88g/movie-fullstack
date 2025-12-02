require('dotenv').config();
const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');

(async () => {
    try {
        const connection = await mysql.createConnection({
            host: process.env.DB_HOST,
            user: process.env.DB_USER,
            password: process.env.DB_PASSWORD
        });

        console.log("Connected to MySQL");

        await connection.query(`CREATE DATABASE IF NOT EXISTS \`${process.env.DB_NAME}\`;`);
        console.log(`Database '${process.env.DB_NAME}' created or already exists.`);

        const sqlPath = path.join(__dirname, 'database', 'schema.sql');
        const sql = fs.readFileSync(sqlPath, 'utf8');

        await connection.changeUser({ database: process.env.DB_NAME });
        await connection.query(sql);

        console.log("✔️ Database initialized successfully.");
        process.exit();

    } catch (err) {
        console.error("❌ Error initializing database:", err);
        process.exit(1);
    }
})();
