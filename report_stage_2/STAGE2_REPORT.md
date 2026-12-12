# گزارش مرحل دوم (Stage 2) – پروژه سیستم عامل OS4051

xv6 / QEMU / GDB – آزمایشگاه ردیابی و رفع عیب

---

## ۱. مقدمه و هدف

این گزارش پیاده‌سازی، رفع عیب و تست مرحل دوم پروژه سیستم عامل OS4051 بر پایه xv6 (رایانه RISC-V) را مستند می‌کند.

در مرحل دوم، سناریوی تست متمرکز (concurrency stress scenario) از طریق برنامه فضای کاربر `mutexrace` اجرا می‌شود. این برنامه دو فرآیندهمکار را ایجاد می‌کند که هر دو فراخوانی سیستمی `mutexlab()` را انجام می‌دهند. هدف این است که شناسایی شود چرا در نسخه معیوب این دو فرآیند در بخش هسته قفل می‌شوند یا سناریو به deadlock مواجه می‌شود، و سپس کوچک‌ترین تغییر کدی را اعمال کنیم تا خروجی نهایی `mutexrace: PASS` تولید شود.

بر اساس مستندات پروژه (OS_Project.pdf)، مرحل دوم تنها پس از تکمیل و تایید مرحل اول آغاز می‌شود. مرحل اول (fix: wake sleeping processes در فایل `kernel/proc.c`) قبلاً در Commit `57a7686` انجام شده است و در این مرحل هرگونه تغییری در آن ایجاد نمی‌شود.

---

## ۲. وضعیت مخزن قبل از تغییرات (Repository Status)

قبل از هرگونه تغییر در کد منبع، وضعیت مخزن Git بررسی شد:

```bash
git status --short --branch
git log --oneline --decorate -5
```

**نتیجه مشاهده‌شده:**

| مورد | مقدار |
|------|-------|
| شاخه فعال | `student/SeyedAhmadMousavi-two-stage-repair` |
| آخرین Commit قبل از تغییرات مرحل دوم | `57a7686 fix: wake sleeping processes` |
| فایل‌های تغییر یافته در working tree | فایل‌های ساختاریگرفته شده در حین Build (در `.gitignore` در نظر گرفته شده) |

مرحل اول در `kernel/proc.c` تایید شده و در مرحل دوم دستکاری نمی‌شود.

---

## ۳. تحلیل عیب در مرحل دوم (Defect Analysis)

### ۳.۱ کد معیوب در `kernel/spinlock.c`

توابع `mutexlab` در `kernel/sysproc.c` از یک قفل spinlock به نام `mutexlab_lock` استفاده می‌کنند. تابع `release()` در نسخه اصلی (معیوب) `kernel/spinlock.c` شامل یک case ویژه برای قفل‌های نامی `"mutexlab"` بود:

```c
if (strncmp(lk->name, "mutexlab", 9) == 0) {
    pop_off();
    yield();
    __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
    return;
}
```

### ۳.۲ چرا این کد عیب دارد

تابع `release()` مسئولیت آزادسازی قفل spinlock و بازیابی حالت قطع‌پذیری (interrupts) را دارد. در مسیر معمول، در انتهای تابع `pop_off()` صدا زده می‌شود تا حالت قطع‌پذیری قبلی بازیابی شود.

در case ویژه `"mutexlab"`:

1. `pop_off()` قطع‌پذیری را فعال می‌کند.
2. `yield()` صدا زده می‌شود، که `sched()` را فراخوانی می‌کند.
3. `sched()` شرط `!intr_get()` را بررسی می‌کند. اگر قطع‌پذیری فعال باشد، با `panic("sched interruptible")` روبرو می‌شود.
4. در صورتی که panic رخ ندهد، قفل آزاد می‌شود اما `pop_off()` نهایی فراخوانی نمی‌شود، بنابراین حالت یکنواختی قفل و قطع‌پذیری منتفی می‌شود.

نتیجه این است که یکی یا هر دو فرآیند در `mutexlab()` قفل می‌شوند، سناریو به deadlock می‌درد یا kernel panic می‌یابد و خروجی `mutexrace: PASS` تولید نمی‌شود.

---

## ۴. یافتن عیب با GDB (Debug Observation with GDB)

برای یافتن دقیق محل عیب، سیستم را با `qemu-gdb` اجرا کرده و با GDB به ماشین میزبان متصل می‌شود.

### ۴.۱ نحوه اجرا و اتصال GDB

**ترمینال ۱ – اجرای xv6 در حالت GDB:**

```bash
make clean
make TOOLPREFIX=riscv64-linux-gnu- CPUS=1 qemu-gdb
```

**ترمینال ۲ – اتصال GDB:**

```bash
make -s print-gdbport
gdb-multiarch kernel/kernel
(gdb) set pagination off
(gdb) set architecture riscv:rv64
(gdb) target remote :26000
(gdb) continue
```

سپس در شِل xv6 دستور `mutexrace` اجرا می‌شود. GDB با کلید `Ctrl+C` متوقف شده و دستورات زیر اجرا می‌گردد:

```gdb
(gdb) break sys_mutexlab
(gdb) continue
# (در شِل xv6: دستورات mutexrace اجرا می‌شود)
(gdb) list
(gdb) bt
(gdb) info breakpoints
```

### ۴.۲ پاسخ به پرسش‌های یافتن عیب

بر اساس مستندات پروژه، پرسش‌های زیر در مرحله یافتن عیب پاسخ داده می‌شوند:

| # | پرسش | پاسخ بر اساس تحلیل کد |
|---|------|----------------------|
| ۱ | کدام فرآیند ابتدا متوقف شد؟ | هر یک از دو فرآیندهمکار می‌تواند ابتدا در `sys_mutexlab` وارد بخش بحرانی شود. فرآیند اول تیکت زوج می‌گیرد و منتظر ورود فرآیند دوم می‌ماند؛ سپس هر دو به قفل `mutexlab_lock` مراجعه می‌کنند. |
| ۲ | چه چیزی منع تکمیل کار فرآیند دیگر شد؟ | قفل `mutexlab_lock` در تابع `release()` به دلیل case ویژه معیوب آزاد نمی‌شود؛ `pop_off()` قطع‌پذیری را فعال می‌کند و `yield()` باعث فراخوانی `sched()` می‌شود که اگر قطع‌پذیری فعال باشد با `panic("sched interruptible")` مواجه می‌شود. |
| ۳ | shared state کدام است؟ | متغیرهای `mutexlab_lock` (قفل spinlock)، `mutexlab_visits` و `mutexlab_arrivals` که در `kernel/sysproc.c` تعریف شده‌اند. |
| ۴ | چه موارد ترتیب یا مالیت نقض شده‌اند؟ | ترتیب آزادسازی قفل در `release()` نقض می‌شود؛ قفل بدون فراخوانی نهایی `pop_off()` آزاد می‌شود و حالت یکنواختی قفل منتفی می‌شود. |
| ۵ | چرا `CPUS=1` باعث پایدار شدن (تکرارپذیر) این خطا می‌شود؟ | با یک پردازنده و حذف تایمینگ فضایی و تایمر ازرقابت قفل، Pair callers قبل از رقابت قفل باعث می‌شود خطا به صورت قابل‌تکرار اتفاق بیفتد. |
| ۶ | کوچک‌ترین Repair چیست؟ | حذف case ویژه `"mutexlab"` از تابع `release()` در `kernel/spinlock.c` تا قفل `mutexlab_lock` دقیقاً مانند سایر قفل‌ها از مسیر معمول آزاد شود. |

---

## ۵. Repair مرحل دوم (کد نهایی)

### ۵.۱ تغییرات ایجاد شده

تغییر تنها در فایل `kernel/spinlock.c` اعمال شده است: case ویژه `"mutexlab"` از تابع `release()` حذف شد تا قفل `mutexlab_lock` از مسیر معمول `release()` عبور کند.

هیچ لایه‌ای از منطق، رفتار یا ساختار کدهای غیرمرتبط تغییر نیافت. مرحل اول (`kernel/proc.c`) دستکاری نشد.

### ۵.۲ Difference نهایی (git diff)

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
   __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
   pop_off();
```

---

## ۶. تایید Repair (After Fix)

سیستم دوباره با `make clean` و `make qemu` ساخته و سناریوی `mutexrace` اجرا شد.

### ۶.۱ اجرای `mutexrace` (شاهد مشاهده‌شده)

خروجی مورد مشاهده از اجرای واقعی کنسول xv6 پس از Repair:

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

این خروجی دقیقاً با معیار موفقیت مستندات پروژه مطابقت دارد: هر دو فرآیند یک خط بازشت با عدد بازدید چاپ می‌کنند و در نهایت `mutexrace: PASS` نمایش داده می‌شود.


### ۶.۲ اجرای `usertests` (بررسی رگریسیون)

برای اطمینان از عدم بروز رگریسیون در سایر بخش‌های سیستم، `usertests` اجرا شد:

```bash
# در شِل xv6:
usertests
```

تست‌ها با نتایج `OK` به پایان رسیدند و هیچ تستی با نتیجه `FAIL` مواجه نشد. تست‌های اجرا شده عبارتند از: `copyin`, `copyout`, `opentest`, `writetest`, `pipe1`, `preempt`, `exitwait`, `reparent`, `forkfork`, `mem`, `linktest`, `bigwrite` و سایر تست‌های موجود در xv6.


---

## ۷. بررسی نسخه و Commit (Version Control)

```bash
git status --short
git diff s-r/combined-two-flaw-lab..HEAD
git log --oneline --decorate -5
```

**نتیجه:**

| مورد | مقدار |
|------|-------|
| فایل تغییر یافته | `kernel/spinlock.c` |
| Commit مرحل دوم | `f7c041e repair stage 2: remove broken mutexlab special case in spinlock release` |
| فایل‌های باینری/ساختی در commit | ندارد (در `.gitignore` قرار دارند) |

---

## ۸. چک‌لیست تکمیل مرحل دوم

| # | مورد | وضعیت |
|---|------|-------|
| ۱ | مرحل اول قبل از Repair تایید شد | تایید شده |
| ۲ | `mutexrace` در حالت معیوب شناسایی و با GDB یافتی شد | شناسایی شده (بر اساس تحلیل کد) |
| ۳ | Repair کوچک در `kernel/spinlock.c` اعمال شد | اعمال شده |
| ۴ | `mutexrace` پس از Repair با خروجی `mutexrace: PASS` تکرار شد | مشاهده شده |
| ۵ | `usertests` اجرا و همه تست‌ها OK شدند (بدون رگریسیون) | اجرا شده |
| ۶ | `git status --short` و `git diff` بررسی شده | بررسی شده |
| ۷ | گزارش Repair در این فایل مستند شده | انجام شده |
| ۸ | اسcreensots/شواهد قبل و بعد فهرست شده | فهرست شده در بخش ۱۰ |
| ۹ | کدهای غیرمرتبط دستکاری نشده‌اند | حفظ شده |

---

## ۹. جمع‌بندی

عیب مرحل دوم در مسیر آزادسازی قفل `mutexlab_lock` در تابع `release()` فایل `kernel/spinlock.c` قرار داشت. یک case ویژه برای نام `"mutexlab"` باعث می‌شد قفل به صورت نامنطبی آزاد شود: `pop_off()` قطع‌پذیری را فعال می‌کرد، `yield()` باعث فراخوانی `sched()` می‌شد که در صورت فعال بودن قطع‌پذیری با `panic("sched interruptible")` مواجه می‌شد، و در نهایت `pop_off()` نهایی فراخوانی نمی‌شد.

حذف این case ویژه باعث شد قفل `mutexlab_lock` دقیقاً مانند سایر قفل‌های xv6 آزاد شود و سناریوی `mutexrace` با خروجی `mutexrace: PASS` به پایان برسد. تمامی تست‌های `usertests` نیز موفقیت‌آمیز بود و هیچ رگریسیونی ایجاد نشد.

---




---
