#!/bin/bash

DB_PATH="/etc/x-ui/x-ui.db"

# إذا السيرفر شعل أول مرة وماكانش قاعدة بيانات، نخدموها ونريقلوها برمجياً
if [ ! -f "$DB_PATH" ]; then
    echo "First boot: Creating and configuring x-ui.db..."
    
    # نشغلو اللوحة 4 ثواني برك باش تخدم الملفات تاعها ونطفوها
    /usr/local/x-ui/x-ui &
    PID=$!
    sleep 4
    kill $PID

    # هنا نحطو اسم المستخدم وكلمة السر الثابتين للوحة (تقدر تبدلهم منا كيما تحب)
    # اليوزر الافتراضي: admin | الباسورد الافتراضي: RahimTech2026
    sqlite3 "$DB_PATH" "UPDATE users SET username='admin', password='RahimTech2026' WHERE id=1;"

    # تفعيل بوت التليجرام المدمج وحقن البيانات لي تجينا من قوقل كلاود
    sqlite3 "$DB_PATH" "INSERT OR REPLACE INTO settings (key, value) VALUES ('tgBotEnable', 'true');"
    sqlite3 "$DB_PATH" "INSERT OR REPLACE INTO settings (key, value) VALUES ('tgBotToken', '$BOT_TOKEN');"
    sqlite3 "$DB_PATH" "INSERT OR REPLACE INTO settings (key, value) VALUES ('tgBotChatIds', '$ADMIN_ID');"
    
    echo "Database configured successfully!"
fi

# حل مشكلة المنفذ المتغير تاع Google Cloud Run باش ما يصرى حتى كراش
if [ -n "$PORT" ]; then
    echo "Google Cloud Run Port detected: $PORT. Updating webPort..."
    sqlite3 "$DB_PATH" "INSERT OR REPLACE INTO settings (key, value) VALUES ('webPort', '$PORT');"
fi

# تشغيل اللوحة بشكل نهائي ودائم
echo "Starting 3x-ui Panel..."
exec /usr/local/x-ui/x-ui
