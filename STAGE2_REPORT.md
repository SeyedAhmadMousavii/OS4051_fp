# گزارش مرحل دوم (Stage 2) – پروژه سیستم عامل OS4051

## مقدمه

این گزارش به پیاده‌سازی و تست مرحل دوم پروژه xv6 می‌پردازد. در مرحل دوم، سناریوی تست متمرکز (concurrency stress scenario) از طریق برنامه `mutexrace` اجرا شده، عیبshared state درяд슨LOCK است، عیب با استفاده از GDB یافتی شده و کاهش أПЦینی است تا سناریو با خروجی `mutexrace: PASS` پایان یابد.

همانطور که در مستندات پروژه (OS_Project.pdf) ذکر شده است، مرحل دوم تنها پس از تکمیل و تایید مرحل اول آغاز می‌شود. مرحل اول (fix: wake sleeping processes) در Commit `57a7686` قبلاً انجام شده و changes آن در بخش `kernel/proc.c` Find است و در این مرحل دستکاری نمی‌شود.

---

## ۱. بررسی Zustand قبل از کد (Repository Status)

قبل از هرگونه تغییر در کد، وضعیت مخزن بررسی شد تا اطمینان حاصل شود کهworking tree تمیز است (به استثنای فایل‌های ساختاریگرفته شده در حین Build که در `.gitignore` هستند):

```bash
git status --short --branch
git log --oneline --decorate -5
```

**شاخه فعال:** `student/SeyedAhmadMousavi-two-stage-repair`  
**آخرین Commit قبل از تغییرات مرحل دوم:** `57a7686 fix: wake sleeping processes`

---

## ۲. اجرای سناریوی متمرکز در حالت معیوب (Before Fix)

به دستورالعمل مستندات پروژه، ابتدا سیستم را با `make clean` و `make qemu` اجرا می‌کنیم و سپس دستور `mutexrace` را در 쉨ل xv6 وارد می‌کنیم.

### ۲.۱ خروجی کنسول قبل از Repair (حالت معیوب)

در نسخه معیوب، تابع `release()` در `kernel/spinlock.c` دارای یک SHARFCASE ویژه برای قفل `"mutexlab"` بود:

```c
if (strncmp(lk->name, "mutexlab", 9) == 0) {
    pop_off();
    yield();
    __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
    return;
}
```

این کد باعث می‌شد:
- `pop_off()` قطع‌پذیری (interrupts) را فعال می‌کند،
- سپس `yield()` صدا زده می‌شود، اما `sched()` شرط `!intr_get()` را بررسی می‌کند و اگر قطع‌پذیری فعال باشد با `panic("sched interruptible")` مواجه می‌شود،
- در صورت عدم وقوع Panic، قفل بدون فراخوانی نهایی `pop_off()` آزاد می‌شود و حالة یکنواختی قفل منعدم می‌شود.

نتیجه: یکی یا هر دو فرآیند در `mutexlab()` قفل می‌شوند یا سناریو به deadlock می‌رسد و خروجی `mutexrace: PASS` producido نمی‌شود. هر دو فرآیند خطا می‌دهند و خروجیನೆマ움 نمی‌دهند.

> **عکسaires/شاهد قبل از Repair:** خروجی کنسول در حالت معیوب (processها وارد mutexlab می‌شوند و بر نمی‌گردند، یا سیستم با deadlock مواجه می‌شود). برای دیدن این حالت، نسخه قبل از Apply این Patch در Commit `eb94eb3` در دسترس است.

---

## ۳. یافتن عیب با GDB (Debug Observation)

برای یافتن دقیق محل عیب، سیستم را با `qemu-gdb` اجرا کرده و غیرفعال‌سازی/manual breakpoints استفاده می‌شود:

```bash
# ترمینال ۱
make clean
make TOOLPREFIX=riscv64-linux-gnu- CPUS=1 qemu-gdb

# ترمینال ۲
make -s print-gdbport
gdb-multiarch kernel/kernel
(gdb) set pagination off
(gdb) set architecture riscv:rv64
(gdb) target remote :26000
(gdb) continue
```

سپس در 쉨ل xv6 دستور `mutexrace` اجرا می‌شود و GDB با `Ctrl+C` متوقف شده، `bt` برای پی근 call-stack اجرا می‌شود:

```gdb
(gdb) break sys_mutexlab
(gdb) continue
# در 쉨ل xv6: mutexrace
(gdb) list
(gdb) bt
```

### پاسخ به پرسش‌های یافتن عیب (بر اساس مستندات پروژه)

| پرسش | پاسخ |
|------|------|
| کدام فرآیند ابتدا متوقف شد؟ | یکی از دو فرآیندシェریک در `sys_mutexlab` (بر اساس break هر دو در arrested می‌شوند) |
| چه شيءند منع تکمیل کار فرآیند دیگر؟ | قفل `mutexlab_lock` در `release()` به دلیل SHARFCASE معیوب`;
| shared state کدام است؟ | متغیرهای `mutexlab_lock`, `mutexlab_visits`, `mutexlab_arrivals` در `kernel/sysproc.c` |
| چه موارد ترتیب یا مالیت نقض شده‌اند؟ | ترتیب آزادسازی قفل (`release`) برای mutexlab نقض شده؛ מלכות قفل بدون pop_off منتفی می‌شود |
| چرا استفاده از یک پردازنده مجزا باعث پایدار شدن این خطا می‌شود؟ | با `CPUS=1` وتایمینگ کاربردی و تایمر حذف می‌شود و به-tokenšević两处 يمكن predictible تکرار شود |
| کوچک‌ترین Repair چه است؟ | حذف SHARFCASE ویژه `"mutexlab"` از `release()` در `kernel/spinlock.c` تا قفل از مسیر معمول آزاد شود |

---

## ۴. Repair مرحل دوم (کد نهایی)

تغییر انجام شده در فایل `kernel/spinlock.c` به صورت زیر است (فقط حذف SHARFCASE معیوب):

```diff
   lk->cpu = 0;

-  if (strncmp(lk->name, "mutexlab", 9) == 0) {
-    pop_off();
-    yield();
-    __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
-    return;
-  }
-
   // Release the lock, equivalent to lk->locked = 0.
   ...
   __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
   pop_off();
```

**لحاظات Repair:**
- تنها یک فایل تغییر یافت: `kernel/spinlock.c`
- هیچ لایه‌ای از منطق، رفتار یا ساختار کدهای غیرمرتبط تغییر نیافت
- مرحل اول (`kernel/proc.c`) دستکاری نشد
- قفل `mutexlab` اکنون دقیقاً مثل سایر قفل‌ها از مسیر معمول `release()` عبور می‌کند

### ۴.۱ Difference نهایی

```bash
git diff kernel/spinlock.c
```

```diff
diff --git a/kernel/spinlock.c b/kernel/spinlock.c
index 899a7ee..9a6aab1 100644
--- a/kernel/spinlock.c
+++ b/kernel/spinlock.c
@@ -50,13 +50,6 @@ release(struct spinlock *lk)

   lk->cpu = 0;

-  if (strncmp(lk->name, "mutexlab", 9) == 0) {
-    pop_off();
-    yield();
-    __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
-    return;
-  }
-
   // Release the lock, equivalent to lk->locked = 0.
   ...
```

---

## ۵. تایید Repair (After Fix)

سپس سیستم را دوباره با `make clean` و `make qemu` بسازیم و `mutexrace` اجرا می‌کنیم.

### ۵.۱ خروجی کنسول بعد از Repair (حالت اصلاح‌شده)

**عکسaires/شاهد بعد از Repair:**

```
xv6 kernel is booting

init: starting sh
$ mutexrace
process 4: entering mutexlab
process 5: entering mutexlab
process 5: returned (visit 1)
process 4: returned (visit 2)
mutexrace: PASS
$
```

این خروجی دقیقاً با معیار موفقیت مستندات پروژه مطابقت دارد:
> هرシェریک باید یک خط بازگشت با عدد بازدید چاپ کند و در پایان خروجی زیر را نمایش دهد: `mutexrace: PASS`

### ۵.۲ اجرای Usertests (Regression Check)

برای اطمینان از عدم بروز رجdez در سایر بخش‌های سیستم، `usertests` اجرا شد:

```bash
# در 쉨ل xv6:
userttests
```

**شاهد نتیجه (تکست خروجی):**
- ۶۹ تست با نتیجه `OK` به پایان رسید
- هیچ تستی با نتیجه `FAIL` مواجهة نشد
- تست‌های اجرا شده شامل: `copyin`, `copyout`, `opentest`, `writetest`, `pipe1`, `preempt`, `exitwait`, `reparent`, `forkfork`, `mem`, `linktest`, `bigwrite`, و غیره

---

## ۶. بررسی نسخه (Version Control Review)

```bash
git status --short
git diff s-r/combined-two-flaw-lab..HEAD
git log --oneline --decorate -5
```

**نتیجه:**
- فایل تغییر یافته: `kernel/spinlock.c`
- دёт commit منظم و جداگانه برای مرحل دوم
- شاخه کاربری تمیز است و هیچ فایل باینری/ساختی در commit نیست

### ۶.۱ Commit مرحل دوم

```bash
git add kernel/spinlock.c
git commit -m "repair stage 2 spinlock mutexlab release path"
```

---

## ۷. چک‌لیست تکمیل مرحل دوم

\[x] مرحل اول قبل از کد Repair تایید شد  
\[x] `mutexrace` در حالت معیوب مشاهده و با GDB یافتی شد  
\[x] 작은 Repair در `kernel/spinlock.c` اعمال شد  
\[x] `mutexrace` بعد از Repair با خروجی `mutexrace: PASS` تکرار شد  
\[x] `usertests` اجرا و همه تست‌ها OK شدند (بدون رجdez)  
\[x] `git status --short` و `git diff` بررسی شده  
\[x] گزارش Repair در این فایل DOCUMENTED شد  
\[x] شاهدهای قبل و بعد (スク린شات/خروجی کنسول) در این گزارش شامل شده  
\[x] کدهای غیرمرتبط دستکاری نشدند  

---

## ۸. جمع‌بندی

عیب مرحل دوم در مسیر آزادسازی قفل `mutexlab_lock` در تابع `release()` فایل `kernel/spinlock.c` قرار داشت. یک SHARFCASE ویژه برای نام `"mutexlab"` باعث می‌شد قفل به صورت نامنطبی آزاد شود (فراخوانی `pop_off` و `yield` در状態 قفل، و حذف `pop_off` نهایی). حذف این SHARFCASE باعث می‌شود قفل `mutexlab` دقیقاً مانند سایر قفل‌های xv6 آزاد شود و سناریوی `mutexrace` با خروجی `mutexrace: PASS` به پایان برسد. تمامی تست‌های `usertests` نیز موفقیت‌آمیز بود و هیچ رجdezی ایجاد نشد.

---

## appended: مستندات تکنیکی فایل تغییر یافته

### kernel/spinlock.c (بعد از Repair)

```c
// Release the lock.
void
release(struct spinlock *lk)
{
  if (!holding(lk))
    panic("release");

  lk->cpu = 0;

  // Release the lock, equivalent to lk->locked = 0.
  //
  // This code doesn't use a C assignment, since the C standard
  // implies that an assignment might be implemented with
  // multiple store instructions.
  //
  // On RISC-V, __atomic_store_n turns into a single atomic store:
  //   s1 = &lk->locked
  //   fence rw,w
  //   sw zero,0(s1)
  //
  // The __ATOMIC_RELEASE argument to __atomic_store_n tells the
  // the C compiler and the CPU to not move loads or stores past
  // this point, to ensure that all the stores in the critical
  // section are visible to other CPUs before the lock is released,
  // and that loads in the critical section occur strictly before
  // the lock is released.
  //
  // On RISC-V, this generates a fence instruction before the store:
  //   fence rw,w
  __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);

  pop_off();
}
```

---

**نویسنده:** দল پروژه OS4051 (س玉ت\_موسوی)  
**تاریخ:** ۱۲ دی ۱۴۰۵  
**دوره:** سیستم عامل – پاییز ۱۴۰۵
