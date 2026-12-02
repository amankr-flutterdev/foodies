require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const express = require('express');
const cors = require('cors');
const crypto = require('crypto');
const path = require('path');
const fs = require('fs');
const Database = require('better-sqlite3');
const Razorpay = require('razorpay');
const nodemailer = require('nodemailer');
const rateLimit = require('express-rate-limit');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

const app = express();
app.disable('x-powered-by');
app.use(cors());
app.use(express.json({ limit: '1mb' }));
app.use((req, res, next) => { res.setHeader('X-Content-Type-Options', 'nosniff'); next(); });
const dataDir = path.join(__dirname, '..', 'data');
fs.mkdirSync(dataDir, { recursive: true });
const db = new Database(path.join(dataDir, 'foodies.sqlite'));
db.pragma('journal_mode = WAL');
db.pragma('foreign_keys = ON');
db.exec(`
CREATE TABLE IF NOT EXISTS users (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, email TEXT NOT NULL COLLATE NOCASE UNIQUE, mobile TEXT NOT NULL UNIQUE, password_hash TEXT NOT NULL, created_at TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS foods (id INTEGER PRIMARY KEY, name TEXT NOT NULL, price INTEGER NOT NULL, image_url TEXT, description TEXT, rating REAL DEFAULT 4.5, active INTEGER DEFAULT 1);
CREATE TABLE IF NOT EXISTS orders (id INTEGER PRIMARY KEY AUTOINCREMENT, order_code TEXT UNIQUE NOT NULL, user_id INTEGER, email TEXT NOT NULL, name TEXT NOT NULL, mobile TEXT NOT NULL, address TEXT NOT NULL, pincode TEXT NOT NULL, amount INTEGER NOT NULL, payment_status TEXT NOT NULL DEFAULT 'PENDING', order_status TEXT NOT NULL DEFAULT 'PAYMENT_PENDING', razorpay_order_id TEXT, razorpay_payment_id TEXT, email_sent INTEGER NOT NULL DEFAULT 0, created_at TEXT NOT NULL, FOREIGN KEY(user_id) REFERENCES users(id));
CREATE TABLE IF NOT EXISTS order_items (id INTEGER PRIMARY KEY AUTOINCREMENT, order_id INTEGER NOT NULL, food_id INTEGER NOT NULL, name TEXT NOT NULL, price INTEGER NOT NULL, quantity INTEGER NOT NULL, FOREIGN KEY(order_id) REFERENCES orders(id) ON DELETE CASCADE);
CREATE TABLE IF NOT EXISTS fcm_tokens (id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER NOT NULL, token TEXT NOT NULL UNIQUE, updated_at TEXT NOT NULL, FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE);
CREATE TABLE IF NOT EXISTS password_resets (id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER NOT NULL, token_hash TEXT NOT NULL, expires_at TEXT NOT NULL, used INTEGER NOT NULL DEFAULT 0, FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE);
`);
// Safe migration for databases created by earlier versions.
const orderColumns = db.prepare('PRAGMA table_info(orders)').all().map(c => c.name);
if (!orderColumns.includes('user_id')) db.exec('ALTER TABLE orders ADD COLUMN user_id INTEGER REFERENCES users(id)');
const seed = db.prepare('INSERT OR IGNORE INTO foods(id,name,price,image_url,description,rating) VALUES(?,?,?,?,?,?)');
[[1,'Paneer Burger',149,'assets/images/burger.png','Paneer patty burger with fresh vegetables and sauce.',4.7],[2,'Veg Pizza',249,'assets/images/pizza.png','Hot cheesy vegetarian pizza with fresh toppings.',4.8],[3,'Paneer Roll',129,'assets/images/sandwich.png','Soft roll filled with spicy paneer and vegetables.',4.6],[4,'Veg Thali',199,'assets/images/foodie_splash.png','Complete vegetarian thali with wholesome dishes.',4.7]].forEach(x => seed.run(...x));

function jwtSecret() {
  const secret = process.env.JWT_SECRET || '';
  if (secret.length < 32 || secret.includes('REPLACE_')) throw new Error('JWT_SECRET must be set in backend/.env to a random value of at least 32 characters.');
  return secret;
}
function makeToken(user) { return jwt.sign({ sub: String(user.id), email: user.email }, jwtSecret(), { expiresIn: process.env.JWT_EXPIRES_IN || '7d', issuer: 'foodies-api', audience: 'foodies-app' }); }
function authRequired(req, res, next) {
  const header = String(req.headers.authorization || '');
  const match = header.match(/^Bearer\s+(.+)$/i);
  if (!match) return res.status(401).json({ message: 'Please log in to continue.' });
  try {
    const payload = jwt.verify(match[1], jwtSecret(), { issuer: 'foodies-api', audience: 'foodies-app' });
    const user = db.prepare('SELECT id,name,email,mobile FROM users WHERE id=?').get(Number(payload.sub));
    if (!user) return res.status(401).json({ message: 'Your session is no longer valid. Please log in again.' });
    req.user = user; next();
  } catch (_) { return res.status(401).json({ message: 'Your session is invalid or expired. Please log in again.' }); }
}
function publicUser(user) { return { id: user.id, name: user.name, email: user.email, mobile: user.mobile }; }
function gateway() {
  if (!process.env.RAZORPAY_KEY_ID || !process.env.RAZORPAY_KEY_SECRET || process.env.RAZORPAY_KEY_ID.includes('REPLACE_ME') || process.env.RAZORPAY_KEY_SECRET.includes('REPLACE_WITH')) throw new Error('Razorpay Test Mode keys are missing in backend/.env');
  if (!razorpay) razorpay = new Razorpay({ key_id: process.env.RAZORPAY_KEY_ID, key_secret: process.env.RAZORPAY_KEY_SECRET });
  return razorpay;
}
let razorpay = null;
function mailer() {
  if (!process.env.SMTP_HOST || !process.env.SMTP_USER || !process.env.SMTP_PASSWORD || process.env.SMTP_PASSWORD.includes('your-16-character')) return null;
  return nodemailer.createTransport({ host: process.env.SMTP_HOST, port: Number(process.env.SMTP_PORT || 587), secure: String(process.env.SMTP_SECURE).toLowerCase() === 'true', auth: { user: process.env.SMTP_USER, pass: process.env.SMTP_PASSWORD } });
}
async function sendMail({ to, subject, text, html }) {
  const transport = mailer(); if (!transport) return false;
  await transport.sendMail({ from: process.env.SMTP_FROM || process.env.SMTP_USER, to, subject, text, html }); return true;
}
async function sendConfirmation(order) {
  const ok = await sendMail({ to: order.email, subject: `Foodies order confirmed — ${order.order_code}`, text: `Hi ${order.name},\n\nYour Foodies order is confirmed.\nOrder ID: ${order.order_code}\nAmount: ₹${order.amount}\nPayment Status: PAID\n\nThank you for ordering with Foodies!`, html: `<div style="font-family:Arial,sans-serif;max-width:560px;margin:auto;padding:24px"><h2 style="color:#ff4b18">Foodies — Order Confirmed</h2><p>Hi ${escapeHtml(order.name)},</p><p>Your payment was verified and your order is confirmed.</p><p><b>Order ID:</b> ${escapeHtml(order.order_code)}<br><b>Amount:</b> ₹${order.amount}<br><b>Payment Status:</b> PAID</p><p>Thank you for ordering with Foodies!</p></div>` });
  if (ok) db.prepare('UPDATE orders SET email_sent=1 WHERE id=?').run(order.id); return ok;
}
function escapeHtml(v) { return String(v).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c])); }
function orderJson(row) { const items = db.prepare('SELECT food_id AS foodId, name, price, quantity FROM order_items WHERE order_id=?').all(row.id); return { id: row.id, dbOrderId: row.id, orderId: row.order_code, amount: row.amount, paymentStatus: row.payment_status, orderStatus: row.order_status, createdAt: row.created_at, name: row.name, email: row.email, mobile: row.mobile, address: row.address, pincode: row.pincode, items, emailSent: !!row.email_sent }; }

const authLimiter = rateLimit({ windowMs: 15 * 60 * 1000, limit: 30, standardHeaders: 'draft-8', legacyHeaders: false, message: { message: 'Too many authentication attempts. Please try again later.' } });
app.get('/health', (_req,res) => res.json({ ok: true, service: 'Foodies API', database: 'connected' }));
app.post('/auth/register', authLimiter, async (req,res) => {
  try {
    jwtSecret();
    const name = String(req.body?.name || '').trim(), email = String(req.body?.email || '').trim().toLowerCase(), mobile = String(req.body?.mobile || '').trim(), password = String(req.body?.password || '');
    if (name.length < 2 || name.length > 80) return res.status(400).json({ message: 'Name must contain 2 to 80 characters.' });
    if (!/^\S+@\S+\.\S+$/.test(email) || email.length > 254) return res.status(400).json({ message: 'Please enter a valid email address.' });
    if (!/^\d{10}$/.test(mobile)) return res.status(400).json({ message: 'Please enter a valid 10 digit mobile number.' });
    if (password.length < 8 || password.length > 72) return res.status(400).json({ message: 'Password must be 8 to 72 characters.' });
    if (db.prepare('SELECT id FROM users WHERE email=? OR mobile=?').get(email,mobile)) return res.status(409).json({ message: 'An account with this email or mobile number already exists. Please log in.' });
    const passwordHash = await bcrypt.hash(password, 12);
    const info = db.prepare('INSERT INTO users(name,email,mobile,password_hash,created_at) VALUES(?,?,?,?,?)').run(name,email,mobile,passwordHash,new Date().toISOString());
    const user = db.prepare('SELECT id,name,email,mobile FROM users WHERE id=?').get(Number(info.lastInsertRowid));
    res.status(201).json({ token: makeToken(user), user: publicUser(user) });
  } catch(e) { if (String(e.message).includes('JWT_SECRET')) return res.status(500).json({ message: e.message }); console.error('auth/register:', e.message); res.status(500).json({ message: 'Could not create account. Please try again.' }); }
});
app.post('/auth/login', authLimiter, async (req,res) => {
  try {
    const identifier = String(req.body?.identifier || '').trim(), password = String(req.body?.password || '');
    if (!identifier || !password) return res.status(400).json({ message: 'Email/mobile and password are required.' });
    const user = db.prepare('SELECT * FROM users WHERE email=? OR mobile=?').get(identifier.toLowerCase(),identifier);
    if (!user || !(await bcrypt.compare(password,user.password_hash))) return res.status(401).json({ message: 'Invalid email/mobile or password.' });
    res.json({ token: makeToken(user), user: publicUser(user) });
  } catch(e) { if (String(e.message).includes('JWT_SECRET')) return res.status(500).json({ message: e.message }); console.error('auth/login:',e.message); res.status(500).json({ message: 'Unable to log in right now.' }); }
});
app.get('/auth/me', authRequired, (req,res) => res.json({ user: publicUser(req.user) }));
app.post('/auth/forgot-password', authLimiter, async (req,res) => {
  const email = String(req.body?.email || '').trim().toLowerCase();
  if (!/^\S+@\S+\.\S+$/.test(email)) return res.status(400).json({ message: 'Please enter a valid email address.' });
  const user = db.prepare('SELECT id,email,name FROM users WHERE email=?').get(email);
  // Keep the response identical for existing and unknown accounts to avoid email enumeration.
  if (user && process.env.PASSWORD_RESET_BASE_URL) {
    const raw = crypto.randomBytes(32).toString('hex'), tokenHash = crypto.createHash('sha256').update(raw).digest('hex');
    db.prepare('INSERT INTO password_resets(user_id,token_hash,expires_at) VALUES(?,?,?)').run(user.id,tokenHash,new Date(Date.now()+30*60*1000).toISOString());
    const link = `${String(process.env.PASSWORD_RESET_BASE_URL || '').replace(/\/$/,'')}?token=${raw}&email=${encodeURIComponent(email)}`;
    try { await sendMail({ to:email, subject:'Reset your Foodies password', text:`Hi ${user.name},\n\nUse this link to reset your password within 30 minutes:\n${link}\n\nIf you did not request this, ignore this email.`, html:`<p>Hi ${escapeHtml(user.name)},</p><p><a href="${escapeHtml(link)}">Reset your Foodies password</a>. This link expires in 30 minutes.</p><p>If you did not request this, ignore this email.</p>` }); } catch(e) { console.error('password reset email:',e.message); }
  }
  res.json({ message: 'If an account exists for that email and email delivery is configured, a password reset link will be sent.' });
});
app.post('/auth/reset-password', authLimiter, async (req,res) => {
  const email=String(req.body?.email||'').trim().toLowerCase(), token=String(req.body?.token||''), password=String(req.body?.password||'');
  if (!email || token.length < 32 || password.length < 8 || password.length > 72) return res.status(400).json({ message: 'Email, valid reset token and a password of 8–72 characters are required.' });
  const tokenHash=crypto.createHash('sha256').update(token).digest('hex');
  const reset=db.prepare(`SELECT pr.id,pr.user_id FROM password_resets pr JOIN users u ON u.id=pr.user_id WHERE u.email=? AND pr.token_hash=? AND pr.used=0 AND pr.expires_at>? ORDER BY pr.id DESC`).get(email,tokenHash,new Date().toISOString());
  if (!reset) return res.status(400).json({ message: 'Reset link is invalid or expired. Please request a new one.' });
  const passwordHash=await bcrypt.hash(password,12);
  const tx=db.transaction(()=>{db.prepare('UPDATE users SET password_hash=? WHERE id=?').run(passwordHash,reset.user_id);db.prepare('UPDATE password_resets SET used=1 WHERE user_id=?').run(reset.user_id);}); tx();
  res.json({ message: 'Password reset successfully. Please log in with your new password.' });
});
app.get('/foods', (_req,res) => res.json(db.prepare('SELECT id,name,price,image_url,description,rating FROM foods WHERE active=1 ORDER BY id').all()));
app.post('/orders', authRequired, (req,res) => {
  try {
    const name=String(req.body?.name||'').trim(), email=req.user.email, mobile=String(req.body?.mobile||'').trim(), address=String(req.body?.address||'').trim(), pincode=String(req.body?.pincode||'').trim(), items=req.body?.items;
    if (!name || !/^\d{10}$/.test(mobile) || address.length < 8 || !/^\d{6}$/.test(pincode) || !Array.isArray(items) || !items.length || items.length>50) return res.status(400).json({message:'Please provide valid checkout details and cart items.'});
    const detailed=[]; let amount=0;
    for (const item of items) { const foodId=Number(item.foodId), quantity=Number(item.quantity); if(!Number.isInteger(foodId)||!Number.isInteger(quantity)||quantity<1||quantity>50)return res.status(400).json({message:'Invalid food item or quantity.'}); const food=db.prepare('SELECT id,name,price FROM foods WHERE id=? AND active=1').get(foodId); if(!food)return res.status(400).json({message:`Food item ${foodId} is unavailable.`}); amount+=food.price*quantity; detailed.push({...food,quantity}); }
    if(amount<1 || amount>10000000) return res.status(400).json({message:'Order amount is invalid.'});
    const code=`FD${Date.now().toString().slice(-8)}${crypto.randomInt(10,99)}`, created=new Date().toISOString();
    const tx=db.transaction(()=>{const info=db.prepare('INSERT INTO orders(order_code,user_id,email,name,mobile,address,pincode,amount,created_at) VALUES(?,?,?,?,?,?,?,?,?)').run(code,req.user.id,email,name,mobile,address,pincode,amount,created);const insert=db.prepare('INSERT INTO order_items(order_id,food_id,name,price,quantity) VALUES(?,?,?,?,?)');detailed.forEach(i=>insert.run(info.lastInsertRowid,i.id,i.name,i.price,i.quantity));return Number(info.lastInsertRowid);});
    const id=tx(); res.status(201).json({orderId:code,dbOrderId:id,amount,paymentStatus:'PENDING',orderStatus:'PAYMENT_PENDING'});
  } catch(e){console.error('orders/create:',e.message);res.status(500).json({message:'Could not create order.'});}
});
app.post('/payment/create', authRequired, async (req,res) => {
  try { const id=Number(req.body?.orderId), order=db.prepare('SELECT * FROM orders WHERE id=? AND user_id=?').get(id,req.user.id); if(!order)return res.status(404).json({message:'Order not found.'}); if(order.payment_status==='PAID')return res.status(409).json({message:'This order is already paid.'}); const rz=gateway(); let gatewayOrder; if(order.razorpay_order_id)gatewayOrder=await rz.orders.fetch(order.razorpay_order_id); else {gatewayOrder=await rz.orders.create({amount:order.amount*100,currency:'INR',receipt:order.order_code,notes:{foodiesOrderId:String(order.id),orderCode:order.order_code}});db.prepare('UPDATE orders SET razorpay_order_id=? WHERE id=?').run(gatewayOrder.id,id);} res.json({orderId:order.id,orderCode:order.order_code,razorpayOrderId:gatewayOrder.id,keyId:process.env.RAZORPAY_KEY_ID,amountPaise:gatewayOrder.amount,email:order.email,mobile:order.mobile,currency:gatewayOrder.currency}); }
  catch(e){console.error('payment/create:',e.message);res.status(500).json({message:e.message||'Unable to create Razorpay order.'});}
});
app.post('/payment/verify', authRequired, async (req,res) => {
  try {
    const id=Number(req.body?.orderId), {razorpayOrderId,razorpayPaymentId,razorpaySignature}=req.body||{}, order=db.prepare('SELECT * FROM orders WHERE id=? AND user_id=?').get(id,req.user.id);
    if(!order)return res.status(404).json({message:'Order not found.'}); if(order.payment_status==='PAID')return res.json({verified:true,orderId:order.order_code,paymentStatus:'PAID',orderStatus:'CONFIRMED'});
    if(!razorpayOrderId||!razorpayPaymentId||!razorpaySignature||razorpayOrderId!==order.razorpay_order_id)return res.status(400).json({message:'Payment details do not match this order.'});
    const secret=process.env.RAZORPAY_KEY_SECRET||''; if(!secret||secret.includes('REPLACE_WITH'))return res.status(500).json({message:'Razorpay is not configured on the server.'});
    const expected=crypto.createHmac('sha256',secret).update(`${razorpayOrderId}|${razorpayPaymentId}`).digest('hex'), a=Buffer.from(expected), b=Buffer.from(String(razorpaySignature));
    if(a.length!==b.length||!crypto.timingSafeEqual(a,b))return res.status(400).json({message:'Invalid Razorpay payment signature.'});
    const payment=await gateway().payments.fetch(razorpayPaymentId); if(payment.order_id!==razorpayOrderId||Number(payment.amount)!==order.amount*100||payment.currency!=='INR'||payment.status!=='captured')return res.status(400).json({message:'Razorpay payment status or amount does not match.'});
    db.prepare(`UPDATE orders SET payment_status='PAID',order_status='CONFIRMED',razorpay_payment_id=? WHERE id=? AND user_id=? AND payment_status!='PAID'`).run(razorpayPaymentId,id,req.user.id);
    const updated=db.prepare('SELECT * FROM orders WHERE id=?').get(id); let emailSent=false; try{emailSent=await sendConfirmation(updated);}catch(e){console.error('Order email failed:',e.message);}
    res.json({verified:true,orderId:updated.order_code,paymentStatus:'PAID',orderStatus:'CONFIRMED',emailSent});
  } catch(e){console.error('payment/verify:',e.message);res.status(500).json({message:e.message||'Payment verification failed.'});}
});
app.get('/orders', authRequired, (req,res)=>{const rows=db.prepare('SELECT * FROM orders WHERE user_id=? ORDER BY id DESC').all(req.user.id);res.json(rows.map(orderJson));});
app.get('/orders/:id', authRequired, (req,res)=>{const key=String(req.params.id);const row=db.prepare('SELECT * FROM orders WHERE user_id=? AND (order_code=? OR id=?)').get(req.user.id,key,Number(key));if(!row)return res.status(404).json({message:'Order not found.'});res.json(orderJson(row));});
app.post('/users/fcm-token', authRequired, (req,res)=>{const token=String(req.body?.token||'').trim();if(!token||token.length>4096)return res.status(400).json({message:'A valid FCM token is required.'});db.prepare('INSERT INTO fcm_tokens(user_id,token,updated_at) VALUES(?,?,?) ON CONFLICT(token) DO UPDATE SET user_id=excluded.user_id,updated_at=excluded.updated_at').run(req.user.id,token,new Date().toISOString());res.json({saved:true,message:'FCM token registered.'});});
app.use((req,res)=>res.status(404).json({message:'API endpoint not found.'}));
app.use((err,_req,res,_next)=>{console.error(err);res.status(500).json({message:'Unexpected server error.'});});
const port=Number(process.env.PORT||3000); app.listen(port,process.env.HOST||'0.0.0.0',()=>console.log(`Foodies API listening on ${process.env.HOST||'0.0.0.0'}:${port}`));
