const http = require('http');
const https = require('https');
const { URL } = require('url');

const PORT = process.env.PORT || 3000;

const server = http.createServer((req, res) => {
    // 1. إعدادات تصاريح العبور (CORS) ليعمل في أي متصفح
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Access-Control-Allow-Methods', 'GET, OPTIONS');
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

    // التعامل مع طلبات Pre-flight من المتصفح
    if (req.method === 'OPTIONS') {
        res.writeHead(204);
        res.end();
        return;
    }

    // 2. استخراج رابط البث من الـ URL
    // الرابط سيكون: https://your-app.replit.app/http://103.205...
    let targetUrl = req.url.slice(1);

    if (!targetUrl || !targetUrl.startsWith('http')) {
        res.writeHead(200, { 'Content-Type': 'text/plain; charset=utf-8' });
        return res.end("البروكسي يعمل! ضع رابط البث بعد علامة / في المتصفح.");
    }

    // إصلاح مشكلة الشرطات المفقودة (http:/ بدل http://)
    if (targetUrl.startsWith('http:/') && !targetUrl.startsWith('http://')) {
        targetUrl = targetUrl.replace('http:/', 'http://');
    }

    try {
        console.log(`جاري تشغيل البث: ${targetUrl}`);
        
        const parsedUrl = new URL(targetUrl);
        const protocol = parsedUrl.protocol === 'https:' ? https : http;

        const options = {
            headers: {
                'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36',
                'Referer': parsedUrl.origin,
                'Accept': '*/*'
            }
        };

        // 3. طلب البث وتمريره مباشرة (Pipe)
        protocol.get(targetUrl, options, (proxyRes) => {
            // نقل الـ Content-Type الأصلي (مثل application/vnd.apple.mpegurl)
            res.writeHead(proxyRes.statusCode, proxyRes.headers);
            proxyRes.pipe(res);
        }).on('error', (err) => {
            console.error("خطأ في الاتصال بالسيرفر الأصلي:", err.message);
            res.writeHead(500);
            res.end("Error connecting to stream source.");
        });

    } catch (e) {
        res.writeHead(400);
        res.end("Invalid URL provided.");
    }
});

server.listen(PORT, () => {
    console.log(`🚀 Proxy Server is running on port ${PORT}`);
});
                          
