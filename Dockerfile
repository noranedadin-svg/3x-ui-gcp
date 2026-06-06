FROM ubuntu:22.04

# منع النوافذ التفاعلية أثناء بناء الصورة
ENV DEBIAN_FRONTEND=noninteractive

# تثبيت الأدوات الأساسية وقاعدة البيانات SQLite3
RUN apt-get update && apt-get install -y \
    curl \
    bash \
    tzdata \
    ca-certificates \
    sqlite3 \
    && rm -rf /var/lib/apt/lists/*

# تعيين مجلد العمل قبل التثبيت
WORKDIR /etc/x-ui

# التعديل السحري: تحميل السكريبت أولاً ثم تشغيله بـ bash لتفادي الـ Syntax Error
RUN curl -Ls https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh -o install.sh && \
    bash install.sh && \
    rm install.sh

# نسخ سكريبت التشغيل الذكي وملف الـ config تاع الـ vmess
COPY entrypoint.sh /entrypoint.sh
COPY config.json /usr/local/x-ui/bin/config.json

# إعطاء صلاحيات التشغيل للسكريبت
RUN chmod +x /entrypoint.sh

# المنفذ لي يستعملو Cloud Run
EXPOSE 8080

# تشغيل السكريبت لي يريكل كلش تلقائياً
CMD ["/entrypoint.sh"]
