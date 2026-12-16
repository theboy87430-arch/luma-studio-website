# Luma Studio Website — সহজ নির্দেশনা

এই ফোল্ডারে ৩টি ফাইল আছে:

| ফাইল | কাজ |
|---|---|
| `index.html` | পুরো ওয়েবসাইট (Home, Team Members, Announce, Contact, Admin Panel) |
| `supabase-setup.sql` | Supabase-এ Database Table, ছবির Bucket আর নিরাপত্তা (RLS) তৈরি করার কোড |
| `README.md` | এই নির্দেশনা |

একটা করে ধাপ করুন। এক ধাপ শেষ হলে পরের ধাপে যান।

---

## ধাপ ১: Supabase-এ SQL চালানো

1. ব্রাউজারে [supabase.com](https://supabase.com/)-এ গিয়ে Login করুন।
2. আপনার Luma Studio Project-টি খুলুন।
3. বাম পাশের মেনু থেকে **SQL Editor**-এ ক্লিক করুন।
4. **New query** বাটনে ক্লিক করুন।
5. এই ফোল্ডারের `supabase-setup.sql` ফাইলটি খুলে ভেতরের **সব লেখা Copy** করুন।
6. SQL Editor-এর বড় বাক্সে **Paste** করুন।
7. নিচে/উপরে থাকা **Run** বাটনে ক্লিক করুন।
8. "Success" লেখা এলে বুঝবেন কাজ হয়েছে। এতে তৈরি হবে:
   - `employees` Table (Team Members-এর তথ্য)
   - `announcements` Table (ঘোষণা)
   - `member-photos` Bucket (Profile Photo)
   - নিরাপত্তা নিয়ম (RLS): Visitor শুধু দেখতে পারবে, শুধু Admin বদলাতে পারবে।

> এই SQL আবার Run করলেও আগের ডেটা মুছবে না।

---

## ধাপ ২: Public Sign-Up বন্ধ করা (খুব গুরুত্বপূর্ণ)

ওয়েবসাইটে Visitor-দের জন্য কোনো Login/Sign-Up নেই। শুধু Admin Login করবে।
কিন্তু কেউ যেন নিজে নিজে Account খুলে Admin-এর ক্ষমতা পেয়ে না যায়,
সেজন্য Supabase-এ নতুন Sign-Up বন্ধ রাখতেই হবে।

1. Supabase Project-এর বাম পাশের মেনু থেকে **Authentication**-এ যান।
2. **Sign In / Providers** (কোনো কোনো সংস্করণে **Providers** বা **Settings**) খুলুন।
3. **Email** অংশটি খুলুন।
4. **"Allow new users to sign up"** অপশনটি **OFF (বন্ধ)** করে দিন।
5. **Save** থাকলে Save করুন।

এটা বন্ধ না করলে যে কেউ Account খুলে Team Member যোগ/মুছে ফেলতে পারবে।
তাই এই ধাপটি অবশ্যই করুন।

---

## ধাপ ৩: Admin User তৈরি করা

1. **Authentication → Users**-এ যান।
2. **Add user → Create new user** বাটনে ক্লিক করুন।
3. Admin-এর **Email** আর একটি শক্ত **Password** দিন।
   - এই Email/Password দিয়েই ওয়েবসাইটের Admin Panel-এ Login করবেন।
   - Password কারো সঙ্গে ভাগ করবেন না, কোথাও প্রকাশ করবেন না।
4. **"Auto Confirm User"** অপশন থাকলে সেটি চালু (ON) করে দিন,
   যাতে Email যাচাই ছাড়াই Login করা যায়।
5. **Create user** বাটনে ক্লিক করুন।

শুধু এই **একজন** Admin User-ই তৈরি করুন। অন্য কাউকে User বানাবেন না।

---

## ধাপ ৪: Project URL আর Publishable Key বসানো

1. Supabase Project-এ **Project Settings** (গিয়ার চিহ্ন) → **API**-তে যান।
   (নতুন সংস্করণে: **Settings → API Keys**)
2. সেখান থেকে দুটি জিনিস Copy করুন:
   - **Project URL** — দেখতে এমন: `https://xxxxxxxx.supabase.co`
   - **Publishable key** — `sb_publishable_` দিয়ে শুরু হয়।
     (পুরোনো Project-এ এর নাম **anon / public** key হতে পারে।)
3. `index.html` ফাইলটি খুলুন। ফাইলের নিচের দিকে Script-এর একদম উপরে
   `CONFIG` নামের অংশটি আছে:

   ```js
   const CONFIG = {
     supabaseUrl: "REPLACE_ME_WITH_YOUR_SUPABASE_PROJECT_URL",
     supabasePublishableKey: "REPLACE_ME_WITH_YOUR_SUPABASE_PUBLISHABLE_KEY",
     companyEmail: ""
   };
   ```

4. `REPLACE_ME_WITH_YOUR_SUPABASE_PROJECT_URL`-এর জায়গায় আপনার **Project URL** বসান।
5. `REPLACE_ME_WITH_YOUR_SUPABASE_PUBLISHABLE_KEY`-এর জায়গায় **Publishable key** বসান।
6. `companyEmail`-এর ফাঁকা জায়গায় (`""`) Luma Studio-র **Company Email** বসান,
   যেমন: `companyEmail: "hello@example.com"`
   - এখানে শুধু Company Email দেবেন, কোনো Team Member-এর ব্যক্তিগত Email নয়।
   - এখন Email না থাকলে ফাঁকাই (`""`) রেখে দিন; ওয়েবসাইটে তখন
     "email will be published here soon" লেখা দেখাবে।
7. ফাইলটি **Save** করুন।

### ⚠️ সবচেয়ে গুরুত্বপূর্ণ সতর্কতা

- **Secret key** (বা **service_role** key) **কখনো** `index.html`-এ বসাবেন না।
  Secret key ওয়েবসাইটের কোডে থাকলে যে কেউ পুরো Database দখল করতে পারবে।
- শুধু **Publishable key**-ই ওয়েবসাইটে বসবে। এটি নিরাপদ, কারণ
  ধাপ ১-এর RLS নিয়ম Visitor-কে শুধু দেখার অনুমতি দেয়, বদলানোর নয়।
- Admin Password-ও কোডে লিখবেন না। Password শুধু Login করার সময় দেবেন।

---

## ধাপ ৫: নিজের কম্পিউটারে/মোবাইলে পরীক্ষা করা

1. `index.html` ফাইলটিতে ডাবল ক্লিক করে ব্রাউজারে খুলুন।
2. Home, Team, Announce, Contact অংশগুলো দেখুন।
   - এখনো কোনো Team Member যোগ করা হয়নি, তাই Team অংশে
     "Team profiles coming soon" লেখা দেখাবে। এটাই ঠিক।
3. পেজের একদম নিচে (Footer-এ) ছোট ধূসর রঙের **Admin Login** লিংকে ক্লিক করুন।
4. ধাপ ৩-এ তৈরি করা Admin Email আর Password দিয়ে Login করুন।
5. **Add Team Member** ফর্মে নাম, পদবি (Role), Bio, Experience লিখুন,
   Profile Photo বেছে নিন, তারপর **Add Member** বাটনে ক্লিক করুন।
6. Admin Panel বন্ধ করে Team অংশে দেখুন — নতুন Member-এর Card দেখা যাবে।
7. একইভাবে **Add Announcement** থেকে ঘোষণা প্রকাশ করে দেখুন।
8. Member-এর **Edit** দিয়ে তথ্য বদলে আর **Delete** দিয়ে মুছে পরীক্ষা করুন।
9. কাজ শেষে **Log Out** করুন।

কোনো Error এলে Error-এর লেখাটি হুবহু কপি করে রেখে দিন, তারপর সাহায্য চান।
আগের ধাপ ঠিকমতো হয়েছে কিনা যাচাই না করে নতুন কাজ শুরু করবেন না।

---

## ধাপ ৬: GitHub Pages-এ প্রকাশ করা

1. [github.com](https://github.com/)-এ Login করুন।
2. উপরে ডান দিকে **+** বাটন → **New repository**-তে ক্লিক করুন।
3. Repository-র নাম দিন, যেমন: `luma-studio-website`
4. **Public** বেছে নিন, তারপর **Create repository** ক্লিক করুন।
5. নতুন Repository পেজে **uploading an existing file** লিংকে ক্লিক করুন
   (অথবা **Add file → Upload files**)।
6. এই ফোল্ডারের `index.html` ফাইলটি Upload করুন।
   (`supabase-setup.sql` আর `README.md` চাইলে একসঙ্গে Upload করতে পারেন,
   তবে ওয়েবসাইট চলার জন্য শুধু `index.html`-ই যথেষ্ট।)
7. নিচে **Commit changes** বাটনে ক্লিক করুন।
8. Repository-র উপরের **Settings** ট্যাবে যান।
9. বাম পাশের মেনু থেকে **Pages**-এ ক্লিক করুন।
10. **Build and deployment → Source**-এ **Deploy from a branch** বেছে নিন।
11. **Branch**-এ `main` আর ফোল্ডারে `/ (root)` বেছে নিয়ে **Save** করুন।
12. ১–২ মিনিট অপেক্ষা করুন। একই Pages অংশে আপনার ওয়েবসাইটের ঠিকানা দেখাবে,
    দেখতে এমন হবে: `https://আপনার-username.github.io/luma-studio-website/`
13. সেই ঠিকানা মোবাইল আর কম্পিউটার দুটোতেই খুলে পরীক্ষা করুন:
    - Team Member আর Announcement দেখা যাচ্ছে কিনা
    - Footer-এর **Admin Login** দিয়ে Login করে Member যোগ করা যাচ্ছে কিনা
    - Logout অবস্থায় Visitor শুধু দেখতে পারছে, কিছু বদলাতে পারছে না কিনা

পরে ওয়েবসাইটের কোড বদলালে GitHub-এ নতুন `index.html` Upload করে
আবার **Commit changes** করলেই GitHub Pages নিজে থেকে নতুন সংস্করণ প্রকাশ করবে।
কিন্তু Team Member বা Announcement বদলাতে কোড ছোঁয়ার দরকার নেই —
সেটা Admin Panel থেকেই হবে, আর সঙ্গে সঙ্গে ওয়েবসাইটে দেখা যাবে।

---

## মনে রাখার নিয়ম

- ✅ Visitor শুধু ওয়েবসাইট দেখবে। Visitor-এর জন্য কোনো Login নেই।
- ✅ শুধু Admin Login করে Member যোগ, Edit, Delete আর Photo Upload করতে পারবে।
- ✅ Public Sign-Up সবসময় বন্ধ রাখুন (ধাপ ২)।
- ✅ ওয়েবসাইটে শুধু Publishable key থাকবে।
- ❌ Secret key / service_role key কখনো ওয়েবসাইটের কোডে নয়।
- ❌ Admin Password কারো সঙ্গে ভাগ নয়, কোডে লেখা নয়।
- ❌ Database-এর তথ্য Backup ছাড়া মুছবেন না।
- Supabase-এর **Free Plan** ব্যবহার করা হচ্ছে। ব্যবহারসীমা ছাড়িয়ে গেলে
  সীমাবদ্ধতা আসতে পারে, তাই অপ্রয়োজনীয় বড় ছবি Upload করবেন না।
  Profile Photo Upload-এর আগে ছবি ছোট (প্রায় ৫০০ KB-এর নিচে) করে নিলে ভালো।
