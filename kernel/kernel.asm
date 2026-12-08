
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	0000a117          	auipc	sp,0xa
    80000004:	25813103          	ld	sp,600(sp) # 8000a258 <_GLOBAL_OFFSET_TABLE_+0x8>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	03e000ef          	jal	80000054 <start>

000000008000001a <spin>:
spin:
        j spin
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e422                	sd	s0,8(sp)
    80000020:	0800                	addi	s0,sp,16
static inline uint64
r_menvcfg()
{
  uint64 x;
  // asm volatile("csrr %0, menvcfg" : "=r" (x) );
  asm volatile("csrr %0, 0x30a" : "=r"(x));
    80000022:	30a027f3          	csrr	a5,0x30a
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | MENVCFG_STCE);
    80000026:	577d                	li	a4,-1
    80000028:	177e                	slli	a4,a4,0x3f
    8000002a:	8fd9                	or	a5,a5,a4

static inline void
w_menvcfg(uint64 x)
{
  // asm volatile("csrw menvcfg, %0" : : "r" (x));
  asm volatile("csrw 0x30a, %0" : : "r"(x));
    8000002c:	30a79073          	csrw	0x30a,a5

static inline uint64
r_mcounteren()
{
  uint64 x;
  asm volatile("csrr %0, mcounteren" : "=r"(x));
    80000030:	306027f3          	csrr	a5,mcounteren

  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80000034:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r"(x));
    80000038:	30679073          	csrw	mcounteren,a5
// machine-mode cycle counter
static inline uint64
r_time()
{
  uint64 x;
  asm volatile("csrr %0, time" : "=r"(x));
    8000003c:	c01027f3          	rdtime	a5

  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    80000040:	000f4737          	lui	a4,0xf4
    80000044:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80000048:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    8000004a:	14d79073          	csrw	stimecmp,a5
}
    8000004e:	6422                	ld	s0,8(sp)
    80000050:	0141                	addi	sp,sp,16
    80000052:	8082                	ret

0000000080000054 <start>:
{
    80000054:	1141                	addi	sp,sp,-16
    80000056:	e406                	sd	ra,8(sp)
    80000058:	e022                	sd	s0,0(sp)
    8000005a:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r"(x));
    8000005c:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    80000060:	7779                	lui	a4,0xffffe
    80000062:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffdb22f>
    80000066:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    80000068:	6705                	lui	a4,0x1
    8000006a:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    8000006e:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r"(x));
    80000070:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r"(x));
    80000074:	00001797          	auipc	a5,0x1
    80000078:	dde78793          	addi	a5,a5,-546 # 80000e52 <main>
    8000007c:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r"(x));
    80000080:	4781                	li	a5,0
    80000082:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r"(x));
    80000086:	67c1                	lui	a5,0x10
    80000088:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    8000008a:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r"(x));
    8000008e:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r"(x));
    80000092:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    80000096:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r"(x));
    8000009a:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r"(x));
    8000009e:	57fd                	li	a5,-1
    800000a0:	83a9                	srli	a5,a5,0xa
    800000a2:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r"(x));
    800000a6:	47bd                	li	a5,15
    800000a8:	3a079073          	csrw	pmpcfg0,a5
  asm volatile("csrr %0, 0x30a" : "=r"(x));
    800000ac:	30a027f3          	csrr	a5,0x30a
  w_menvcfg(r_menvcfg() | MENVCFG_ADUE);
    800000b0:	4705                	li	a4,1
    800000b2:	1776                	slli	a4,a4,0x3d
    800000b4:	8fd9                	or	a5,a5,a4
  asm volatile("csrw 0x30a, %0" : : "r"(x));
    800000b6:	30a79073          	csrw	0x30a,a5
  timerinit();
    800000ba:	f63ff0ef          	jal	8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r"(x));
    800000be:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000c2:	2781                	sext.w	a5,a5
}

static inline void
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r"(x));
    800000c4:	823e                	mv	tp,a5
  asm volatile("mret");
    800000c6:	30200073          	mret
}
    800000ca:	60a2                	ld	ra,8(sp)
    800000cc:	6402                	ld	s0,0(sp)
    800000ce:	0141                	addi	sp,sp,16
    800000d0:	8082                	ret

00000000800000d2 <consolewrite>:
// user write() system calls to the console go here.
// uses sleep() and UART interrupts.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000d2:	7119                	addi	sp,sp,-128
    800000d4:	fc86                	sd	ra,120(sp)
    800000d6:	f8a2                	sd	s0,112(sp)
    800000d8:	f4a6                	sd	s1,104(sp)
    800000da:	0100                	addi	s0,sp,128
  char buf[32]; // move batches from user space to uart.
  int i = 0;

  while (i < n) {
    800000dc:	06c05a63          	blez	a2,80000150 <consolewrite+0x7e>
    800000e0:	f0ca                	sd	s2,96(sp)
    800000e2:	ecce                	sd	s3,88(sp)
    800000e4:	e8d2                	sd	s4,80(sp)
    800000e6:	e4d6                	sd	s5,72(sp)
    800000e8:	e0da                	sd	s6,64(sp)
    800000ea:	fc5e                	sd	s7,56(sp)
    800000ec:	f862                	sd	s8,48(sp)
    800000ee:	f466                	sd	s9,40(sp)
    800000f0:	8aaa                	mv	s5,a0
    800000f2:	8b2e                	mv	s6,a1
    800000f4:	8a32                	mv	s4,a2
  int i = 0;
    800000f6:	4481                	li	s1,0
    int nn = sizeof(buf);
    if (nn > n - i)
    800000f8:	02000c13          	li	s8,32
    800000fc:	02000c93          	li	s9,32
      nn = n - i;
    if (either_copyin(buf, user_src, src + i, nn) == -1)
    80000100:	5bfd                	li	s7,-1
    80000102:	a035                	j	8000012e <consolewrite+0x5c>
    if (nn > n - i)
    80000104:	0009099b          	sext.w	s3,s2
    if (either_copyin(buf, user_src, src + i, nn) == -1)
    80000108:	86ce                	mv	a3,s3
    8000010a:	01648633          	add	a2,s1,s6
    8000010e:	85d6                	mv	a1,s5
    80000110:	f8040513          	addi	a0,s0,-128
    80000114:	1da020ef          	jal	800022ee <either_copyin>
    80000118:	03750e63          	beq	a0,s7,80000154 <consolewrite+0x82>
      break;
    uartwrite(buf, nn);
    8000011c:	85ce                	mv	a1,s3
    8000011e:	f8040513          	addi	a0,s0,-128
    80000122:	786000ef          	jal	800008a8 <uartwrite>
    i += nn;
    80000126:	009904bb          	addw	s1,s2,s1
  while (i < n) {
    8000012a:	0144da63          	bge	s1,s4,8000013e <consolewrite+0x6c>
    if (nn > n - i)
    8000012e:	409a093b          	subw	s2,s4,s1
    80000132:	0009079b          	sext.w	a5,s2
    80000136:	fcfc57e3          	bge	s8,a5,80000104 <consolewrite+0x32>
    8000013a:	8966                	mv	s2,s9
    8000013c:	b7e1                	j	80000104 <consolewrite+0x32>
    8000013e:	7906                	ld	s2,96(sp)
    80000140:	69e6                	ld	s3,88(sp)
    80000142:	6a46                	ld	s4,80(sp)
    80000144:	6aa6                	ld	s5,72(sp)
    80000146:	6b06                	ld	s6,64(sp)
    80000148:	7be2                	ld	s7,56(sp)
    8000014a:	7c42                	ld	s8,48(sp)
    8000014c:	7ca2                	ld	s9,40(sp)
    8000014e:	a819                	j	80000164 <consolewrite+0x92>
  int i = 0;
    80000150:	4481                	li	s1,0
    80000152:	a809                	j	80000164 <consolewrite+0x92>
    80000154:	7906                	ld	s2,96(sp)
    80000156:	69e6                	ld	s3,88(sp)
    80000158:	6a46                	ld	s4,80(sp)
    8000015a:	6aa6                	ld	s5,72(sp)
    8000015c:	6b06                	ld	s6,64(sp)
    8000015e:	7be2                	ld	s7,56(sp)
    80000160:	7c42                	ld	s8,48(sp)
    80000162:	7ca2                	ld	s9,40(sp)
  }

  return i;
}
    80000164:	8526                	mv	a0,s1
    80000166:	70e6                	ld	ra,120(sp)
    80000168:	7446                	ld	s0,112(sp)
    8000016a:	74a6                	ld	s1,104(sp)
    8000016c:	6109                	addi	sp,sp,128
    8000016e:	8082                	ret

0000000080000170 <consoleread>:
// user_dst indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    80000170:	711d                	addi	sp,sp,-96
    80000172:	ec86                	sd	ra,88(sp)
    80000174:	e8a2                	sd	s0,80(sp)
    80000176:	e4a6                	sd	s1,72(sp)
    80000178:	e0ca                	sd	s2,64(sp)
    8000017a:	fc4e                	sd	s3,56(sp)
    8000017c:	f852                	sd	s4,48(sp)
    8000017e:	f456                	sd	s5,40(sp)
    80000180:	f05a                	sd	s6,32(sp)
    80000182:	1080                	addi	s0,sp,96
    80000184:	8aaa                	mv	s5,a0
    80000186:	8a2e                	mv	s4,a1
    80000188:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    8000018a:	00060b1b          	sext.w	s6,a2
  acquire(&cons.lock);
    8000018e:	00012517          	auipc	a0,0x12
    80000192:	12250513          	addi	a0,a0,290 # 800122b0 <cons>
    80000196:	23b000ef          	jal	80000bd0 <acquire>
  while (n > 0) {
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while (cons.r == cons.w) {
    8000019a:	00012497          	auipc	s1,0x12
    8000019e:	11648493          	addi	s1,s1,278 # 800122b0 <cons>
      if (killed(myproc())) {
        release(&cons.lock);
        return -1;
      }
      sleep_prepare(&cons.r);
    800001a2:	00012917          	auipc	s2,0x12
    800001a6:	1a690913          	addi	s2,s2,422 # 80012348 <cons+0x98>
  while (n > 0) {
    800001aa:	0d305463          	blez	s3,80000272 <consoleread+0x102>
    while (cons.r == cons.w) {
    800001ae:	0984a783          	lw	a5,152(s1)
    800001b2:	09c4a703          	lw	a4,156(s1)
    800001b6:	0af71963          	bne	a4,a5,80000268 <consoleread+0xf8>
      if (killed(myproc())) {
    800001ba:	750010ef          	jal	8000190a <myproc>
    800001be:	7ab010ef          	jal	80002168 <killed>
    800001c2:	e925                	bnez	a0,80000232 <consoleread+0xc2>
      sleep_prepare(&cons.r);
    800001c4:	854a                	mv	a0,s2
    800001c6:	549010ef          	jal	80001f0e <sleep_prepare>
      release(&cons.lock);
    800001ca:	8526                	mv	a0,s1
    800001cc:	291000ef          	jal	80000c5c <release>
      sleep();
    800001d0:	57b010ef          	jal	80001f4a <sleep>
      acquire(&cons.lock);
    800001d4:	8526                	mv	a0,s1
    800001d6:	1fb000ef          	jal	80000bd0 <acquire>
    while (cons.r == cons.w) {
    800001da:	0984a783          	lw	a5,152(s1)
    800001de:	09c4a703          	lw	a4,156(s1)
    800001e2:	fcf70ce3          	beq	a4,a5,800001ba <consoleread+0x4a>
    800001e6:	ec5e                	sd	s7,24(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001e8:	00012717          	auipc	a4,0x12
    800001ec:	0c870713          	addi	a4,a4,200 # 800122b0 <cons>
    800001f0:	0017869b          	addiw	a3,a5,1
    800001f4:	08d72c23          	sw	a3,152(a4)
    800001f8:	07f7f693          	andi	a3,a5,127
    800001fc:	9736                	add	a4,a4,a3
    800001fe:	01874703          	lbu	a4,24(a4)
    80000202:	00070b9b          	sext.w	s7,a4

    if (c == C('D')) { // end-of-file
    80000206:	4691                	li	a3,4
    80000208:	04db8663          	beq	s7,a3,80000254 <consoleread+0xe4>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    8000020c:	fae407a3          	sb	a4,-81(s0)
    if (either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000210:	4685                	li	a3,1
    80000212:	faf40613          	addi	a2,s0,-81
    80000216:	85d2                	mv	a1,s4
    80000218:	8556                	mv	a0,s5
    8000021a:	088020ef          	jal	800022a2 <either_copyout>
    8000021e:	57fd                	li	a5,-1
    80000220:	04f50863          	beq	a0,a5,80000270 <consoleread+0x100>
      break;

    dst++;
    80000224:	0a05                	addi	s4,s4,1
    --n;
    80000226:	39fd                	addiw	s3,s3,-1

    if (c == '\n') {
    80000228:	47a9                	li	a5,10
    8000022a:	04fb8d63          	beq	s7,a5,80000284 <consoleread+0x114>
    8000022e:	6be2                	ld	s7,24(sp)
    80000230:	bfad                	j	800001aa <consoleread+0x3a>
        release(&cons.lock);
    80000232:	00012517          	auipc	a0,0x12
    80000236:	07e50513          	addi	a0,a0,126 # 800122b0 <cons>
    8000023a:	223000ef          	jal	80000c5c <release>
        return -1;
    8000023e:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    80000240:	60e6                	ld	ra,88(sp)
    80000242:	6446                	ld	s0,80(sp)
    80000244:	64a6                	ld	s1,72(sp)
    80000246:	6906                	ld	s2,64(sp)
    80000248:	79e2                	ld	s3,56(sp)
    8000024a:	7a42                	ld	s4,48(sp)
    8000024c:	7aa2                	ld	s5,40(sp)
    8000024e:	7b02                	ld	s6,32(sp)
    80000250:	6125                	addi	sp,sp,96
    80000252:	8082                	ret
      if (n < target) {
    80000254:	0009871b          	sext.w	a4,s3
    80000258:	01677a63          	bgeu	a4,s6,8000026c <consoleread+0xfc>
        cons.r--;
    8000025c:	00012717          	auipc	a4,0x12
    80000260:	0ef72623          	sw	a5,236(a4) # 80012348 <cons+0x98>
    80000264:	6be2                	ld	s7,24(sp)
    80000266:	a031                	j	80000272 <consoleread+0x102>
    80000268:	ec5e                	sd	s7,24(sp)
    8000026a:	bfbd                	j	800001e8 <consoleread+0x78>
    8000026c:	6be2                	ld	s7,24(sp)
    8000026e:	a011                	j	80000272 <consoleread+0x102>
    80000270:	6be2                	ld	s7,24(sp)
  release(&cons.lock);
    80000272:	00012517          	auipc	a0,0x12
    80000276:	03e50513          	addi	a0,a0,62 # 800122b0 <cons>
    8000027a:	1e3000ef          	jal	80000c5c <release>
  return target - n;
    8000027e:	413b053b          	subw	a0,s6,s3
    80000282:	bf7d                	j	80000240 <consoleread+0xd0>
    80000284:	6be2                	ld	s7,24(sp)
    80000286:	b7f5                	j	80000272 <consoleread+0x102>

0000000080000288 <consputc>:
{
    80000288:	1141                	addi	sp,sp,-16
    8000028a:	e406                	sd	ra,8(sp)
    8000028c:	e022                	sd	s0,0(sp)
    8000028e:	0800                	addi	s0,sp,16
  if (c == BACKSPACE) {
    80000290:	10000793          	li	a5,256
    80000294:	00f50863          	beq	a0,a5,800002a4 <consputc+0x1c>
    uartputc_sync(c);
    80000298:	6b6000ef          	jal	8000094e <uartputc_sync>
}
    8000029c:	60a2                	ld	ra,8(sp)
    8000029e:	6402                	ld	s0,0(sp)
    800002a0:	0141                	addi	sp,sp,16
    800002a2:	8082                	ret
    uartputc_sync('\b');
    800002a4:	4521                	li	a0,8
    800002a6:	6a8000ef          	jal	8000094e <uartputc_sync>
    uartputc_sync(' ');
    800002aa:	02000513          	li	a0,32
    800002ae:	6a0000ef          	jal	8000094e <uartputc_sync>
    uartputc_sync('\b');
    800002b2:	4521                	li	a0,8
    800002b4:	69a000ef          	jal	8000094e <uartputc_sync>
    800002b8:	b7d5                	j	8000029c <consputc+0x14>

00000000800002ba <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002ba:	1101                	addi	sp,sp,-32
    800002bc:	ec06                	sd	ra,24(sp)
    800002be:	e822                	sd	s0,16(sp)
    800002c0:	e426                	sd	s1,8(sp)
    800002c2:	1000                	addi	s0,sp,32
    800002c4:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002c6:	00012517          	auipc	a0,0x12
    800002ca:	fea50513          	addi	a0,a0,-22 # 800122b0 <cons>
    800002ce:	103000ef          	jal	80000bd0 <acquire>

  switch (c) {
    800002d2:	47d5                	li	a5,21
    800002d4:	08f48f63          	beq	s1,a5,80000372 <consoleintr+0xb8>
    800002d8:	0297c563          	blt	a5,s1,80000302 <consoleintr+0x48>
    800002dc:	47a1                	li	a5,8
    800002de:	0ef48463          	beq	s1,a5,800003c6 <consoleintr+0x10c>
    800002e2:	47c1                	li	a5,16
    800002e4:	10f49563          	bne	s1,a5,800003ee <consoleintr+0x134>
  case C('P'): // Print process list.
    procdump();
    800002e8:	052020ef          	jal	8000233a <procdump>
      }
    }
    break;
  }

  release(&cons.lock);
    800002ec:	00012517          	auipc	a0,0x12
    800002f0:	fc450513          	addi	a0,a0,-60 # 800122b0 <cons>
    800002f4:	169000ef          	jal	80000c5c <release>
}
    800002f8:	60e2                	ld	ra,24(sp)
    800002fa:	6442                	ld	s0,16(sp)
    800002fc:	64a2                	ld	s1,8(sp)
    800002fe:	6105                	addi	sp,sp,32
    80000300:	8082                	ret
  switch (c) {
    80000302:	07f00793          	li	a5,127
    80000306:	0cf48063          	beq	s1,a5,800003c6 <consoleintr+0x10c>
    if (c != 0 && cons.e - cons.r < INPUT_BUF_SIZE) {
    8000030a:	00012717          	auipc	a4,0x12
    8000030e:	fa670713          	addi	a4,a4,-90 # 800122b0 <cons>
    80000312:	0a072783          	lw	a5,160(a4)
    80000316:	09872703          	lw	a4,152(a4)
    8000031a:	9f99                	subw	a5,a5,a4
    8000031c:	07f00713          	li	a4,127
    80000320:	fcf766e3          	bltu	a4,a5,800002ec <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    80000324:	47b5                	li	a5,13
    80000326:	0cf48763          	beq	s1,a5,800003f4 <consoleintr+0x13a>
      consputc(c);
    8000032a:	8526                	mv	a0,s1
    8000032c:	f5dff0ef          	jal	80000288 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000330:	00012797          	auipc	a5,0x12
    80000334:	f8078793          	addi	a5,a5,-128 # 800122b0 <cons>
    80000338:	0a07a683          	lw	a3,160(a5)
    8000033c:	0016871b          	addiw	a4,a3,1
    80000340:	0007061b          	sext.w	a2,a4
    80000344:	0ae7a023          	sw	a4,160(a5)
    80000348:	07f6f693          	andi	a3,a3,127
    8000034c:	97b6                	add	a5,a5,a3
    8000034e:	00978c23          	sb	s1,24(a5)
      if (c == '\n' || c == C('D') || cons.e - cons.r == INPUT_BUF_SIZE) {
    80000352:	47a9                	li	a5,10
    80000354:	0cf48563          	beq	s1,a5,8000041e <consoleintr+0x164>
    80000358:	4791                	li	a5,4
    8000035a:	0cf48263          	beq	s1,a5,8000041e <consoleintr+0x164>
    8000035e:	00012797          	auipc	a5,0x12
    80000362:	fea7a783          	lw	a5,-22(a5) # 80012348 <cons+0x98>
    80000366:	9f1d                	subw	a4,a4,a5
    80000368:	08000793          	li	a5,128
    8000036c:	f8f710e3          	bne	a4,a5,800002ec <consoleintr+0x32>
    80000370:	a07d                	j	8000041e <consoleintr+0x164>
    80000372:	e04a                	sd	s2,0(sp)
    while (cons.e != cons.w &&
    80000374:	00012717          	auipc	a4,0x12
    80000378:	f3c70713          	addi	a4,a4,-196 # 800122b0 <cons>
    8000037c:	0a072783          	lw	a5,160(a4)
    80000380:	09c72703          	lw	a4,156(a4)
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000384:	00012497          	auipc	s1,0x12
    80000388:	f2c48493          	addi	s1,s1,-212 # 800122b0 <cons>
    while (cons.e != cons.w &&
    8000038c:	4929                	li	s2,10
    8000038e:	02f70863          	beq	a4,a5,800003be <consoleintr+0x104>
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000392:	37fd                	addiw	a5,a5,-1
    80000394:	07f7f713          	andi	a4,a5,127
    80000398:	9726                	add	a4,a4,s1
    while (cons.e != cons.w &&
    8000039a:	01874703          	lbu	a4,24(a4)
    8000039e:	03270263          	beq	a4,s2,800003c2 <consoleintr+0x108>
      cons.e--;
    800003a2:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    800003a6:	10000513          	li	a0,256
    800003aa:	edfff0ef          	jal	80000288 <consputc>
    while (cons.e != cons.w &&
    800003ae:	0a04a783          	lw	a5,160(s1)
    800003b2:	09c4a703          	lw	a4,156(s1)
    800003b6:	fcf71ee3          	bne	a4,a5,80000392 <consoleintr+0xd8>
    800003ba:	6902                	ld	s2,0(sp)
    800003bc:	bf05                	j	800002ec <consoleintr+0x32>
    800003be:	6902                	ld	s2,0(sp)
    800003c0:	b735                	j	800002ec <consoleintr+0x32>
    800003c2:	6902                	ld	s2,0(sp)
    800003c4:	b725                	j	800002ec <consoleintr+0x32>
    if (cons.e != cons.w) {
    800003c6:	00012717          	auipc	a4,0x12
    800003ca:	eea70713          	addi	a4,a4,-278 # 800122b0 <cons>
    800003ce:	0a072783          	lw	a5,160(a4)
    800003d2:	09c72703          	lw	a4,156(a4)
    800003d6:	f0f70be3          	beq	a4,a5,800002ec <consoleintr+0x32>
      cons.e--;
    800003da:	37fd                	addiw	a5,a5,-1
    800003dc:	00012717          	auipc	a4,0x12
    800003e0:	f6f72a23          	sw	a5,-140(a4) # 80012350 <cons+0xa0>
      consputc(BACKSPACE);
    800003e4:	10000513          	li	a0,256
    800003e8:	ea1ff0ef          	jal	80000288 <consputc>
    800003ec:	b701                	j	800002ec <consoleintr+0x32>
    if (c != 0 && cons.e - cons.r < INPUT_BUF_SIZE) {
    800003ee:	ee048fe3          	beqz	s1,800002ec <consoleintr+0x32>
    800003f2:	bf21                	j	8000030a <consoleintr+0x50>
      consputc(c);
    800003f4:	4529                	li	a0,10
    800003f6:	e93ff0ef          	jal	80000288 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800003fa:	00012797          	auipc	a5,0x12
    800003fe:	eb678793          	addi	a5,a5,-330 # 800122b0 <cons>
    80000402:	0a07a703          	lw	a4,160(a5)
    80000406:	0017069b          	addiw	a3,a4,1
    8000040a:	0006861b          	sext.w	a2,a3
    8000040e:	0ad7a023          	sw	a3,160(a5)
    80000412:	07f77713          	andi	a4,a4,127
    80000416:	97ba                	add	a5,a5,a4
    80000418:	4729                	li	a4,10
    8000041a:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    8000041e:	00012797          	auipc	a5,0x12
    80000422:	f2c7a723          	sw	a2,-210(a5) # 8001234c <cons+0x9c>
        wakeup(&cons.r);
    80000426:	00012517          	auipc	a0,0x12
    8000042a:	f2250513          	addi	a0,a0,-222 # 80012348 <cons+0x98>
    8000042e:	34d010ef          	jal	80001f7a <wakeup>
    80000432:	bd6d                	j	800002ec <consoleintr+0x32>

0000000080000434 <consoleinit>:

void
consoleinit(void)
{
    80000434:	1141                	addi	sp,sp,-16
    80000436:	e406                	sd	ra,8(sp)
    80000438:	e022                	sd	s0,0(sp)
    8000043a:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    8000043c:	00007597          	auipc	a1,0x7
    80000440:	bc458593          	addi	a1,a1,-1084 # 80007000 <etext>
    80000444:	00012517          	auipc	a0,0x12
    80000448:	e6c50513          	addi	a0,a0,-404 # 800122b0 <cons>
    8000044c:	70e000ef          	jal	80000b5a <initlock>

  uartinit();
    80000450:	400000ef          	jal	80000850 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000454:	00022797          	auipc	a5,0x22
    80000458:	fe478793          	addi	a5,a5,-28 # 80022438 <devsw>
    8000045c:	00000717          	auipc	a4,0x0
    80000460:	d1470713          	addi	a4,a4,-748 # 80000170 <consoleread>
    80000464:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    80000466:	00000717          	auipc	a4,0x0
    8000046a:	c6c70713          	addi	a4,a4,-916 # 800000d2 <consolewrite>
    8000046e:	ef98                	sd	a4,24(a5)
}
    80000470:	60a2                	ld	ra,8(sp)
    80000472:	6402                	ld	s0,0(sp)
    80000474:	0141                	addi	sp,sp,16
    80000476:	8082                	ret

0000000080000478 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    80000478:	7139                	addi	sp,sp,-64
    8000047a:	fc06                	sd	ra,56(sp)
    8000047c:	f822                	sd	s0,48(sp)
    8000047e:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if (sign && (sign = (xx < 0)))
    80000480:	c219                	beqz	a2,80000486 <printint+0xe>
    80000482:	08054063          	bltz	a0,80000502 <printint+0x8a>
    x = -xx;
  else
    x = xx;
    80000486:	4881                	li	a7,0
    80000488:	fc840693          	addi	a3,s0,-56

  i = 0;
    8000048c:	4781                	li	a5,0
  do {
    buf[i++] = digits[x % base];
    8000048e:	00007617          	auipc	a2,0x7
    80000492:	2b260613          	addi	a2,a2,690 # 80007740 <digits>
    80000496:	883e                	mv	a6,a5
    80000498:	2785                	addiw	a5,a5,1
    8000049a:	02b57733          	remu	a4,a0,a1
    8000049e:	9732                	add	a4,a4,a2
    800004a0:	00074703          	lbu	a4,0(a4)
    800004a4:	00e68023          	sb	a4,0(a3)
  } while ((x /= base) != 0);
    800004a8:	872a                	mv	a4,a0
    800004aa:	02b55533          	divu	a0,a0,a1
    800004ae:	0685                	addi	a3,a3,1
    800004b0:	feb773e3          	bgeu	a4,a1,80000496 <printint+0x1e>

  if (sign)
    800004b4:	00088a63          	beqz	a7,800004c8 <printint+0x50>
    buf[i++] = '-';
    800004b8:	1781                	addi	a5,a5,-32
    800004ba:	97a2                	add	a5,a5,s0
    800004bc:	02d00713          	li	a4,45
    800004c0:	fee78423          	sb	a4,-24(a5)
    800004c4:	0028079b          	addiw	a5,a6,2

  while (--i >= 0)
    800004c8:	02f05963          	blez	a5,800004fa <printint+0x82>
    800004cc:	f426                	sd	s1,40(sp)
    800004ce:	f04a                	sd	s2,32(sp)
    800004d0:	fc840713          	addi	a4,s0,-56
    800004d4:	00f704b3          	add	s1,a4,a5
    800004d8:	fff70913          	addi	s2,a4,-1
    800004dc:	993e                	add	s2,s2,a5
    800004de:	37fd                	addiw	a5,a5,-1
    800004e0:	1782                	slli	a5,a5,0x20
    800004e2:	9381                	srli	a5,a5,0x20
    800004e4:	40f90933          	sub	s2,s2,a5
    consputc(buf[i]);
    800004e8:	fff4c503          	lbu	a0,-1(s1)
    800004ec:	d9dff0ef          	jal	80000288 <consputc>
  while (--i >= 0)
    800004f0:	14fd                	addi	s1,s1,-1
    800004f2:	ff249be3          	bne	s1,s2,800004e8 <printint+0x70>
    800004f6:	74a2                	ld	s1,40(sp)
    800004f8:	7902                	ld	s2,32(sp)
}
    800004fa:	70e2                	ld	ra,56(sp)
    800004fc:	7442                	ld	s0,48(sp)
    800004fe:	6121                	addi	sp,sp,64
    80000500:	8082                	ret
    x = -xx;
    80000502:	40a00533          	neg	a0,a0
  if (sign && (sign = (xx < 0)))
    80000506:	4885                	li	a7,1
    x = -xx;
    80000508:	b741                	j	80000488 <printint+0x10>

000000008000050a <printk>:
}

// Print to the console.
int
printk(char *fmt, ...)
{
    8000050a:	7131                	addi	sp,sp,-192
    8000050c:	fc86                	sd	ra,120(sp)
    8000050e:	f8a2                	sd	s0,112(sp)
    80000510:	e8d2                	sd	s4,80(sp)
    80000512:	0100                	addi	s0,sp,128
    80000514:	8a2a                	mv	s4,a0
    80000516:	e40c                	sd	a1,8(s0)
    80000518:	e810                	sd	a2,16(s0)
    8000051a:	ec14                	sd	a3,24(s0)
    8000051c:	f018                	sd	a4,32(s0)
    8000051e:	f41c                	sd	a5,40(s0)
    80000520:	03043823          	sd	a6,48(s0)
    80000524:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if (panicking == 0)
    80000528:	0000a797          	auipc	a5,0xa
    8000052c:	d4c7a783          	lw	a5,-692(a5) # 8000a274 <panicking>
    80000530:	c3a1                	beqz	a5,80000570 <printk+0x66>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80000532:	00840793          	addi	a5,s0,8
    80000536:	f8f43423          	sd	a5,-120(s0)
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    8000053a:	000a4503          	lbu	a0,0(s4)
    8000053e:	28050763          	beqz	a0,800007cc <printk+0x2c2>
    80000542:	f4a6                	sd	s1,104(sp)
    80000544:	f0ca                	sd	s2,96(sp)
    80000546:	ecce                	sd	s3,88(sp)
    80000548:	e4d6                	sd	s5,72(sp)
    8000054a:	e0da                	sd	s6,64(sp)
    8000054c:	f862                	sd	s8,48(sp)
    8000054e:	f466                	sd	s9,40(sp)
    80000550:	f06a                	sd	s10,32(sp)
    80000552:	ec6e                	sd	s11,24(sp)
    80000554:	4981                	li	s3,0
    if (cx != '%') {
    80000556:	02500a93          	li	s5,37
    c1 = c2 = 0;
    if (c0)
      c1 = fmt[i + 1] & 0xff;
    if (c1)
      c2 = fmt[i + 2] & 0xff;
    if (c0 == 'd') {
    8000055a:	06400b13          	li	s6,100
      printint(va_arg(ap, int), 10, 1);
    } else if (c0 == 'l' && c1 == 'd') {
    8000055e:	06c00c13          	li	s8,108
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if (c0 == 'u') {
    80000562:	07500c93          	li	s9,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if (c0 == 'x') {
    80000566:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if (c0 == 'p') {
    8000056a:	07000d93          	li	s11,112
    8000056e:	a01d                	j	80000594 <printk+0x8a>
    acquire(&pr.lock);
    80000570:	00012517          	auipc	a0,0x12
    80000574:	de850513          	addi	a0,a0,-536 # 80012358 <pr>
    80000578:	658000ef          	jal	80000bd0 <acquire>
    8000057c:	bf5d                	j	80000532 <printk+0x28>
      consputc(cx);
    8000057e:	d0bff0ef          	jal	80000288 <consputc>
      continue;
    80000582:	84ce                	mv	s1,s3
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    80000584:	0014899b          	addiw	s3,s1,1
    80000588:	013a07b3          	add	a5,s4,s3
    8000058c:	0007c503          	lbu	a0,0(a5)
    80000590:	20050b63          	beqz	a0,800007a6 <printk+0x29c>
    if (cx != '%') {
    80000594:	ff5515e3          	bne	a0,s5,8000057e <printk+0x74>
    i++;
    80000598:	0019849b          	addiw	s1,s3,1
    c0 = fmt[i + 0] & 0xff;
    8000059c:	009a07b3          	add	a5,s4,s1
    800005a0:	0007c903          	lbu	s2,0(a5)
    if (c0)
    800005a4:	20090b63          	beqz	s2,800007ba <printk+0x2b0>
      c1 = fmt[i + 1] & 0xff;
    800005a8:	0017c783          	lbu	a5,1(a5)
    c1 = c2 = 0;
    800005ac:	86be                	mv	a3,a5
    if (c1)
    800005ae:	c789                	beqz	a5,800005b8 <printk+0xae>
      c2 = fmt[i + 2] & 0xff;
    800005b0:	009a0733          	add	a4,s4,s1
    800005b4:	00274683          	lbu	a3,2(a4)
    if (c0 == 'd') {
    800005b8:	03690963          	beq	s2,s6,800005ea <printk+0xe0>
    } else if (c0 == 'l' && c1 == 'd') {
    800005bc:	05890363          	beq	s2,s8,80000602 <printk+0xf8>
    } else if (c0 == 'u') {
    800005c0:	0d990663          	beq	s2,s9,8000068c <printk+0x182>
    } else if (c0 == 'x') {
    800005c4:	11a90d63          	beq	s2,s10,800006de <printk+0x1d4>
    } else if (c0 == 'p') {
    800005c8:	15b90663          	beq	s2,s11,80000714 <printk+0x20a>
      printptr(va_arg(ap, uint64));
    } else if (c0 == 'c') {
    800005cc:	06300793          	li	a5,99
    800005d0:	18f90563          	beq	s2,a5,8000075a <printk+0x250>
      consputc(va_arg(ap, uint));
    } else if (c0 == 's') {
    800005d4:	07300793          	li	a5,115
    800005d8:	18f90b63          	beq	s2,a5,8000076e <printk+0x264>
      if ((s = va_arg(ap, char *)) == 0)
        s = "(null)";
      for (; *s; s++)
        consputc(*s);
    } else if (c0 == '%') {
    800005dc:	03591b63          	bne	s2,s5,80000612 <printk+0x108>
      consputc('%');
    800005e0:	02500513          	li	a0,37
    800005e4:	ca5ff0ef          	jal	80000288 <consputc>
    800005e8:	bf71                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, int), 10, 1);
    800005ea:	f8843783          	ld	a5,-120(s0)
    800005ee:	00878713          	addi	a4,a5,8
    800005f2:	f8e43423          	sd	a4,-120(s0)
    800005f6:	4605                	li	a2,1
    800005f8:	45a9                	li	a1,10
    800005fa:	4388                	lw	a0,0(a5)
    800005fc:	e7dff0ef          	jal	80000478 <printint>
    80000600:	b751                	j	80000584 <printk+0x7a>
    } else if (c0 == 'l' && c1 == 'd') {
    80000602:	01678f63          	beq	a5,s6,80000620 <printk+0x116>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    80000606:	03878b63          	beq	a5,s8,8000063c <printk+0x132>
    } else if (c0 == 'l' && c1 == 'u') {
    8000060a:	09978e63          	beq	a5,s9,800006a6 <printk+0x19c>
    } else if (c0 == 'l' && c1 == 'x') {
    8000060e:	0fa78563          	beq	a5,s10,800006f8 <printk+0x1ee>
    } else if (c0 == 0) {
      break;
    } else {
      // Print unknown % sequence to draw attention.
      consputc('%');
    80000612:	8556                	mv	a0,s5
    80000614:	c75ff0ef          	jal	80000288 <consputc>
      consputc(c0);
    80000618:	854a                	mv	a0,s2
    8000061a:	c6fff0ef          	jal	80000288 <consputc>
    8000061e:	b79d                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint64), 10, 1);
    80000620:	f8843783          	ld	a5,-120(s0)
    80000624:	00878713          	addi	a4,a5,8
    80000628:	f8e43423          	sd	a4,-120(s0)
    8000062c:	4605                	li	a2,1
    8000062e:	45a9                	li	a1,10
    80000630:	6388                	ld	a0,0(a5)
    80000632:	e47ff0ef          	jal	80000478 <printint>
      i += 1;
    80000636:	0029849b          	addiw	s1,s3,2
    8000063a:	b7a9                	j	80000584 <printk+0x7a>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    8000063c:	06400793          	li	a5,100
    80000640:	02f68863          	beq	a3,a5,80000670 <printk+0x166>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    80000644:	07500793          	li	a5,117
    80000648:	06f68d63          	beq	a3,a5,800006c2 <printk+0x1b8>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    8000064c:	07800793          	li	a5,120
    80000650:	fcf691e3          	bne	a3,a5,80000612 <printk+0x108>
      printint(va_arg(ap, uint64), 16, 0);
    80000654:	f8843783          	ld	a5,-120(s0)
    80000658:	00878713          	addi	a4,a5,8
    8000065c:	f8e43423          	sd	a4,-120(s0)
    80000660:	4601                	li	a2,0
    80000662:	45c1                	li	a1,16
    80000664:	6388                	ld	a0,0(a5)
    80000666:	e13ff0ef          	jal	80000478 <printint>
      i += 2;
    8000066a:	0039849b          	addiw	s1,s3,3
    8000066e:	bf19                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint64), 10, 1);
    80000670:	f8843783          	ld	a5,-120(s0)
    80000674:	00878713          	addi	a4,a5,8
    80000678:	f8e43423          	sd	a4,-120(s0)
    8000067c:	4605                	li	a2,1
    8000067e:	45a9                	li	a1,10
    80000680:	6388                	ld	a0,0(a5)
    80000682:	df7ff0ef          	jal	80000478 <printint>
      i += 2;
    80000686:	0039849b          	addiw	s1,s3,3
    8000068a:	bded                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint32), 10, 0);
    8000068c:	f8843783          	ld	a5,-120(s0)
    80000690:	00878713          	addi	a4,a5,8
    80000694:	f8e43423          	sd	a4,-120(s0)
    80000698:	4601                	li	a2,0
    8000069a:	45a9                	li	a1,10
    8000069c:	0007e503          	lwu	a0,0(a5)
    800006a0:	dd9ff0ef          	jal	80000478 <printint>
    800006a4:	b5c5                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint64), 10, 0);
    800006a6:	f8843783          	ld	a5,-120(s0)
    800006aa:	00878713          	addi	a4,a5,8
    800006ae:	f8e43423          	sd	a4,-120(s0)
    800006b2:	4601                	li	a2,0
    800006b4:	45a9                	li	a1,10
    800006b6:	6388                	ld	a0,0(a5)
    800006b8:	dc1ff0ef          	jal	80000478 <printint>
      i += 1;
    800006bc:	0029849b          	addiw	s1,s3,2
    800006c0:	b5d1                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint64), 10, 0);
    800006c2:	f8843783          	ld	a5,-120(s0)
    800006c6:	00878713          	addi	a4,a5,8
    800006ca:	f8e43423          	sd	a4,-120(s0)
    800006ce:	4601                	li	a2,0
    800006d0:	45a9                	li	a1,10
    800006d2:	6388                	ld	a0,0(a5)
    800006d4:	da5ff0ef          	jal	80000478 <printint>
      i += 2;
    800006d8:	0039849b          	addiw	s1,s3,3
    800006dc:	b565                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint32), 16, 0);
    800006de:	f8843783          	ld	a5,-120(s0)
    800006e2:	00878713          	addi	a4,a5,8
    800006e6:	f8e43423          	sd	a4,-120(s0)
    800006ea:	4601                	li	a2,0
    800006ec:	45c1                	li	a1,16
    800006ee:	0007e503          	lwu	a0,0(a5)
    800006f2:	d87ff0ef          	jal	80000478 <printint>
    800006f6:	b579                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint64), 16, 0);
    800006f8:	f8843783          	ld	a5,-120(s0)
    800006fc:	00878713          	addi	a4,a5,8
    80000700:	f8e43423          	sd	a4,-120(s0)
    80000704:	4601                	li	a2,0
    80000706:	45c1                	li	a1,16
    80000708:	6388                	ld	a0,0(a5)
    8000070a:	d6fff0ef          	jal	80000478 <printint>
      i += 1;
    8000070e:	0029849b          	addiw	s1,s3,2
    80000712:	bd8d                	j	80000584 <printk+0x7a>
    80000714:	fc5e                	sd	s7,56(sp)
      printptr(va_arg(ap, uint64));
    80000716:	f8843783          	ld	a5,-120(s0)
    8000071a:	00878713          	addi	a4,a5,8
    8000071e:	f8e43423          	sd	a4,-120(s0)
    80000722:	0007b983          	ld	s3,0(a5)
  consputc('0');
    80000726:	03000513          	li	a0,48
    8000072a:	b5fff0ef          	jal	80000288 <consputc>
  consputc('x');
    8000072e:	07800513          	li	a0,120
    80000732:	b57ff0ef          	jal	80000288 <consputc>
    80000736:	4941                	li	s2,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    80000738:	00007b97          	auipc	s7,0x7
    8000073c:	008b8b93          	addi	s7,s7,8 # 80007740 <digits>
    80000740:	03c9d793          	srli	a5,s3,0x3c
    80000744:	97de                	add	a5,a5,s7
    80000746:	0007c503          	lbu	a0,0(a5)
    8000074a:	b3fff0ef          	jal	80000288 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    8000074e:	0992                	slli	s3,s3,0x4
    80000750:	397d                	addiw	s2,s2,-1
    80000752:	fe0917e3          	bnez	s2,80000740 <printk+0x236>
    80000756:	7be2                	ld	s7,56(sp)
    80000758:	b535                	j	80000584 <printk+0x7a>
      consputc(va_arg(ap, uint));
    8000075a:	f8843783          	ld	a5,-120(s0)
    8000075e:	00878713          	addi	a4,a5,8
    80000762:	f8e43423          	sd	a4,-120(s0)
    80000766:	4388                	lw	a0,0(a5)
    80000768:	b21ff0ef          	jal	80000288 <consputc>
    8000076c:	bd21                	j	80000584 <printk+0x7a>
      if ((s = va_arg(ap, char *)) == 0)
    8000076e:	f8843783          	ld	a5,-120(s0)
    80000772:	00878713          	addi	a4,a5,8
    80000776:	f8e43423          	sd	a4,-120(s0)
    8000077a:	0007b903          	ld	s2,0(a5)
    8000077e:	00090d63          	beqz	s2,80000798 <printk+0x28e>
      for (; *s; s++)
    80000782:	00094503          	lbu	a0,0(s2)
    80000786:	de050fe3          	beqz	a0,80000584 <printk+0x7a>
        consputc(*s);
    8000078a:	affff0ef          	jal	80000288 <consputc>
      for (; *s; s++)
    8000078e:	0905                	addi	s2,s2,1
    80000790:	00094503          	lbu	a0,0(s2)
    80000794:	f97d                	bnez	a0,8000078a <printk+0x280>
    80000796:	b3fd                	j	80000584 <printk+0x7a>
        s = "(null)";
    80000798:	00007917          	auipc	s2,0x7
    8000079c:	87090913          	addi	s2,s2,-1936 # 80007008 <etext+0x8>
      for (; *s; s++)
    800007a0:	02800513          	li	a0,40
    800007a4:	b7dd                	j	8000078a <printk+0x280>
    800007a6:	74a6                	ld	s1,104(sp)
    800007a8:	7906                	ld	s2,96(sp)
    800007aa:	69e6                	ld	s3,88(sp)
    800007ac:	6aa6                	ld	s5,72(sp)
    800007ae:	6b06                	ld	s6,64(sp)
    800007b0:	7c42                	ld	s8,48(sp)
    800007b2:	7ca2                	ld	s9,40(sp)
    800007b4:	7d02                	ld	s10,32(sp)
    800007b6:	6de2                	ld	s11,24(sp)
    800007b8:	a811                	j	800007cc <printk+0x2c2>
    800007ba:	74a6                	ld	s1,104(sp)
    800007bc:	7906                	ld	s2,96(sp)
    800007be:	69e6                	ld	s3,88(sp)
    800007c0:	6aa6                	ld	s5,72(sp)
    800007c2:	6b06                	ld	s6,64(sp)
    800007c4:	7c42                	ld	s8,48(sp)
    800007c6:	7ca2                	ld	s9,40(sp)
    800007c8:	7d02                	ld	s10,32(sp)
    800007ca:	6de2                	ld	s11,24(sp)
    }
  }
  va_end(ap);

  if (panicking == 0)
    800007cc:	0000a797          	auipc	a5,0xa
    800007d0:	aa87a783          	lw	a5,-1368(a5) # 8000a274 <panicking>
    800007d4:	c799                	beqz	a5,800007e2 <printk+0x2d8>
    release(&pr.lock);

  return 0;
}
    800007d6:	4501                	li	a0,0
    800007d8:	70e6                	ld	ra,120(sp)
    800007da:	7446                	ld	s0,112(sp)
    800007dc:	6a46                	ld	s4,80(sp)
    800007de:	6129                	addi	sp,sp,192
    800007e0:	8082                	ret
    release(&pr.lock);
    800007e2:	00012517          	auipc	a0,0x12
    800007e6:	b7650513          	addi	a0,a0,-1162 # 80012358 <pr>
    800007ea:	472000ef          	jal	80000c5c <release>
  return 0;
    800007ee:	b7e5                	j	800007d6 <printk+0x2cc>

00000000800007f0 <panic>:

void
panic(char *s)
{
    800007f0:	1101                	addi	sp,sp,-32
    800007f2:	ec06                	sd	ra,24(sp)
    800007f4:	e822                	sd	s0,16(sp)
    800007f6:	e426                	sd	s1,8(sp)
    800007f8:	e04a                	sd	s2,0(sp)
    800007fa:	1000                	addi	s0,sp,32
    800007fc:	84aa                	mv	s1,a0
  panicking = 1;
    800007fe:	4905                	li	s2,1
    80000800:	0000a797          	auipc	a5,0xa
    80000804:	a727aa23          	sw	s2,-1420(a5) # 8000a274 <panicking>
  printk("panic: ");
    80000808:	00007517          	auipc	a0,0x7
    8000080c:	81050513          	addi	a0,a0,-2032 # 80007018 <etext+0x18>
    80000810:	cfbff0ef          	jal	8000050a <printk>
  printk("%s\n", s);
    80000814:	85a6                	mv	a1,s1
    80000816:	00007517          	auipc	a0,0x7
    8000081a:	80a50513          	addi	a0,a0,-2038 # 80007020 <etext+0x20>
    8000081e:	cedff0ef          	jal	8000050a <printk>
  panicked = 1; // freeze uart output from other CPUs
    80000822:	0000a797          	auipc	a5,0xa
    80000826:	a527a723          	sw	s2,-1458(a5) # 8000a270 <panicked>
  for (;;)
    8000082a:	a001                	j	8000082a <panic+0x3a>

000000008000082c <printkinit>:
    ;
}

void
printkinit(void)
{
    8000082c:	1141                	addi	sp,sp,-16
    8000082e:	e406                	sd	ra,8(sp)
    80000830:	e022                	sd	s0,0(sp)
    80000832:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    80000834:	00006597          	auipc	a1,0x6
    80000838:	7f458593          	addi	a1,a1,2036 # 80007028 <etext+0x28>
    8000083c:	00012517          	auipc	a0,0x12
    80000840:	b1c50513          	addi	a0,a0,-1252 # 80012358 <pr>
    80000844:	316000ef          	jal	80000b5a <initlock>
}
    80000848:	60a2                	ld	ra,8(sp)
    8000084a:	6402                	ld	s0,0(sp)
    8000084c:	0141                	addi	sp,sp,16
    8000084e:	8082                	ret

0000000080000850 <uartinit>:
extern volatile int panicking; // from printk.c
extern volatile int panicked;  // from printk.c

void
uartinit(void)
{
    80000850:	1141                	addi	sp,sp,-16
    80000852:	e406                	sd	ra,8(sp)
    80000854:	e022                	sd	s0,0(sp)
    80000856:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    80000858:	100007b7          	lui	a5,0x10000
    8000085c:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    80000860:	10000737          	lui	a4,0x10000
    80000864:	f8000693          	li	a3,-128
    80000868:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    8000086c:	468d                	li	a3,3
    8000086e:	10000637          	lui	a2,0x10000
    80000872:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    80000876:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    8000087a:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    8000087e:	10000737          	lui	a4,0x10000
    80000882:	461d                	li	a2,7
    80000884:	00c70123          	sb	a2,2(a4) # 10000002 <_entry-0x6ffffffe>

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    80000888:	00d780a3          	sb	a3,1(a5)

  initlock(&tx_lock, "uart");
    8000088c:	00006597          	auipc	a1,0x6
    80000890:	7a458593          	addi	a1,a1,1956 # 80007030 <etext+0x30>
    80000894:	00012517          	auipc	a0,0x12
    80000898:	adc50513          	addi	a0,a0,-1316 # 80012370 <tx_lock>
    8000089c:	2be000ef          	jal	80000b5a <initlock>
}
    800008a0:	60a2                	ld	ra,8(sp)
    800008a2:	6402                	ld	s0,0(sp)
    800008a4:	0141                	addi	sp,sp,16
    800008a6:	8082                	ret

00000000800008a8 <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    800008a8:	715d                	addi	sp,sp,-80
    800008aa:	e486                	sd	ra,72(sp)
    800008ac:	e0a2                	sd	s0,64(sp)
    800008ae:	fc26                	sd	s1,56(sp)
    800008b0:	ec56                	sd	s5,24(sp)
    800008b2:	0880                	addi	s0,sp,80
    800008b4:	8aaa                	mv	s5,a0
    800008b6:	84ae                	mv	s1,a1
  acquire(&tx_lock);
    800008b8:	00012517          	auipc	a0,0x12
    800008bc:	ab850513          	addi	a0,a0,-1352 # 80012370 <tx_lock>
    800008c0:	310000ef          	jal	80000bd0 <acquire>

  int i = 0;
  while (i < n) {
    800008c4:	06905963          	blez	s1,80000936 <uartwrite+0x8e>
    800008c8:	f84a                	sd	s2,48(sp)
    800008ca:	f44e                	sd	s3,40(sp)
    800008cc:	f052                	sd	s4,32(sp)
    800008ce:	e85a                	sd	s6,16(sp)
    800008d0:	e45e                	sd	s7,8(sp)
    800008d2:	8a56                	mv	s4,s5
    800008d4:	9aa6                	add	s5,s5,s1
    while (tx_busy != 0) {
    800008d6:	0000a917          	auipc	s2,0xa
    800008da:	9a690913          	addi	s2,s2,-1626 # 8000a27c <tx_busy>
      // wait for a UART interrupt to set tx_busy to 0.
      sleep_prepare(&tx_chan);
    800008de:	0000a997          	auipc	s3,0xa
    800008e2:	99a98993          	addi	s3,s3,-1638 # 8000a278 <tx_chan>
      release(&tx_lock);
    800008e6:	00012497          	auipc	s1,0x12
    800008ea:	a8a48493          	addi	s1,s1,-1398 # 80012370 <tx_lock>
      sleep();
      acquire(&tx_lock);
    }
    WriteReg(THR, buf[i]);
    800008ee:	10000bb7          	lui	s7,0x10000
    i += 1;
    tx_busy = 1;
    800008f2:	4b05                	li	s6,1
    800008f4:	a805                	j	80000924 <uartwrite+0x7c>
      sleep_prepare(&tx_chan);
    800008f6:	854e                	mv	a0,s3
    800008f8:	616010ef          	jal	80001f0e <sleep_prepare>
      release(&tx_lock);
    800008fc:	8526                	mv	a0,s1
    800008fe:	35e000ef          	jal	80000c5c <release>
      sleep();
    80000902:	648010ef          	jal	80001f4a <sleep>
      acquire(&tx_lock);
    80000906:	8526                	mv	a0,s1
    80000908:	2c8000ef          	jal	80000bd0 <acquire>
    while (tx_busy != 0) {
    8000090c:	00092783          	lw	a5,0(s2)
    80000910:	f3fd                	bnez	a5,800008f6 <uartwrite+0x4e>
    WriteReg(THR, buf[i]);
    80000912:	000a4783          	lbu	a5,0(s4)
    80000916:	00fb8023          	sb	a5,0(s7) # 10000000 <_entry-0x70000000>
    tx_busy = 1;
    8000091a:	01692023          	sw	s6,0(s2)
  while (i < n) {
    8000091e:	0a05                	addi	s4,s4,1
    80000920:	015a0663          	beq	s4,s5,8000092c <uartwrite+0x84>
    while (tx_busy != 0) {
    80000924:	00092783          	lw	a5,0(s2)
    80000928:	f7f9                	bnez	a5,800008f6 <uartwrite+0x4e>
    8000092a:	b7e5                	j	80000912 <uartwrite+0x6a>
    8000092c:	7942                	ld	s2,48(sp)
    8000092e:	79a2                	ld	s3,40(sp)
    80000930:	7a02                	ld	s4,32(sp)
    80000932:	6b42                	ld	s6,16(sp)
    80000934:	6ba2                	ld	s7,8(sp)
  }

  release(&tx_lock);
    80000936:	00012517          	auipc	a0,0x12
    8000093a:	a3a50513          	addi	a0,a0,-1478 # 80012370 <tx_lock>
    8000093e:	31e000ef          	jal	80000c5c <release>
}
    80000942:	60a6                	ld	ra,72(sp)
    80000944:	6406                	ld	s0,64(sp)
    80000946:	74e2                	ld	s1,56(sp)
    80000948:	6ae2                	ld	s5,24(sp)
    8000094a:	6161                	addi	sp,sp,80
    8000094c:	8082                	ret

000000008000094e <uartputc_sync>:
// interrupts, for use by kernel printk() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    8000094e:	1101                	addi	sp,sp,-32
    80000950:	ec06                	sd	ra,24(sp)
    80000952:	e822                	sd	s0,16(sp)
    80000954:	e426                	sd	s1,8(sp)
    80000956:	1000                	addi	s0,sp,32
    80000958:	84aa                	mv	s1,a0
  if (panicking == 0)
    8000095a:	0000a797          	auipc	a5,0xa
    8000095e:	91a7a783          	lw	a5,-1766(a5) # 8000a274 <panicking>
    80000962:	cf95                	beqz	a5,8000099e <uartputc_sync+0x50>
    push_off();

  if (panicked) {
    80000964:	0000a797          	auipc	a5,0xa
    80000968:	90c7a783          	lw	a5,-1780(a5) # 8000a270 <panicked>
    8000096c:	ef85                	bnez	a5,800009a4 <uartputc_sync+0x56>
    for (;;)
      ;
  }

  // wait for UART to set Transmit Holding Empty in LSR.
  while ((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000096e:	10000737          	lui	a4,0x10000
    80000972:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    80000974:	00074783          	lbu	a5,0(a4)
    80000978:	0207f793          	andi	a5,a5,32
    8000097c:	dfe5                	beqz	a5,80000974 <uartputc_sync+0x26>
    ;
  WriteReg(THR, c);
    8000097e:	0ff4f513          	zext.b	a0,s1
    80000982:	100007b7          	lui	a5,0x10000
    80000986:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  if (panicking == 0)
    8000098a:	0000a797          	auipc	a5,0xa
    8000098e:	8ea7a783          	lw	a5,-1814(a5) # 8000a274 <panicking>
    80000992:	cb91                	beqz	a5,800009a6 <uartputc_sync+0x58>
    pop_off();
}
    80000994:	60e2                	ld	ra,24(sp)
    80000996:	6442                	ld	s0,16(sp)
    80000998:	64a2                	ld	s1,8(sp)
    8000099a:	6105                	addi	sp,sp,32
    8000099c:	8082                	ret
    push_off();
    8000099e:	1fc000ef          	jal	80000b9a <push_off>
    800009a2:	b7c9                	j	80000964 <uartputc_sync+0x16>
    for (;;)
    800009a4:	a001                	j	800009a4 <uartputc_sync+0x56>
    pop_off();
    800009a6:	26a000ef          	jal	80000c10 <pop_off>
}
    800009aa:	b7ed                	j	80000994 <uartputc_sync+0x46>

00000000800009ac <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009ac:	1101                	addi	sp,sp,-32
    800009ae:	ec06                	sd	ra,24(sp)
    800009b0:	e822                	sd	s0,16(sp)
    800009b2:	e426                	sd	s1,8(sp)
    800009b4:	e04a                	sd	s2,0(sp)
    800009b6:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    800009b8:	100007b7          	lui	a5,0x10000
    800009bc:	0789                	addi	a5,a5,2 # 10000002 <_entry-0x6ffffffe>
    800009be:	0007c783          	lbu	a5,0(a5)

  acquire(&tx_lock);
    800009c2:	00012517          	auipc	a0,0x12
    800009c6:	9ae50513          	addi	a0,a0,-1618 # 80012370 <tx_lock>
    800009ca:	206000ef          	jal	80000bd0 <acquire>
  if (ReadReg(LSR) & LSR_TX_IDLE) {
    800009ce:	100007b7          	lui	a5,0x10000
    800009d2:	0795                	addi	a5,a5,5 # 10000005 <_entry-0x6ffffffb>
    800009d4:	0007c783          	lbu	a5,0(a5)
    800009d8:	0207f793          	andi	a5,a5,32
    800009dc:	e78d                	bnez	a5,80000a06 <uartintr+0x5a>
    // UART finished transmitting; wake up sending thread.
    tx_busy = 0;
    wakeup(&tx_chan);
  }
  release(&tx_lock);
    800009de:	00012517          	auipc	a0,0x12
    800009e2:	99250513          	addi	a0,a0,-1646 # 80012370 <tx_lock>
    800009e6:	276000ef          	jal	80000c5c <release>
  if (ReadReg(LSR) & LSR_RX_READY) {
    800009ea:	100004b7          	lui	s1,0x10000
    800009ee:	0495                	addi	s1,s1,5 # 10000005 <_entry-0x6ffffffb>
    return ReadReg(RHR);
    800009f0:	10000937          	lui	s2,0x10000
  if (ReadReg(LSR) & LSR_RX_READY) {
    800009f4:	0004c783          	lbu	a5,0(s1)
    800009f8:	8b85                	andi	a5,a5,1
    800009fa:	c38d                	beqz	a5,80000a1c <uartintr+0x70>
    return ReadReg(RHR);
    800009fc:	00094503          	lbu	a0,0(s2) # 10000000 <_entry-0x70000000>
  // read and process incoming characters, if any.
  while (1) {
    int c = uartgetc();
    if (c == -1)
      break;
    consoleintr(c);
    80000a00:	8bbff0ef          	jal	800002ba <consoleintr>
  while (1) {
    80000a04:	bfc5                	j	800009f4 <uartintr+0x48>
    tx_busy = 0;
    80000a06:	0000a797          	auipc	a5,0xa
    80000a0a:	8607ab23          	sw	zero,-1930(a5) # 8000a27c <tx_busy>
    wakeup(&tx_chan);
    80000a0e:	0000a517          	auipc	a0,0xa
    80000a12:	86a50513          	addi	a0,a0,-1942 # 8000a278 <tx_chan>
    80000a16:	564010ef          	jal	80001f7a <wakeup>
    80000a1a:	b7d1                	j	800009de <uartintr+0x32>
  }
}
    80000a1c:	60e2                	ld	ra,24(sp)
    80000a1e:	6442                	ld	s0,16(sp)
    80000a20:	64a2                	ld	s1,8(sp)
    80000a22:	6902                	ld	s2,0(sp)
    80000a24:	6105                	addi	sp,sp,32
    80000a26:	8082                	ret

0000000080000a28 <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a28:	1101                	addi	sp,sp,-32
    80000a2a:	ec06                	sd	ra,24(sp)
    80000a2c:	e822                	sd	s0,16(sp)
    80000a2e:	e426                	sd	s1,8(sp)
    80000a30:	e04a                	sd	s2,0(sp)
    80000a32:	1000                	addi	s0,sp,32
  struct run *r;

  if (((uint64)pa % PGSIZE) != 0 || (char *)pa < end || (uint64)pa >= PHYSTOP)
    80000a34:	03451793          	slli	a5,a0,0x34
    80000a38:	e7a9                	bnez	a5,80000a82 <kfree+0x5a>
    80000a3a:	84aa                	mv	s1,a0
    80000a3c:	00023797          	auipc	a5,0x23
    80000a40:	b9478793          	addi	a5,a5,-1132 # 800235d0 <end>
    80000a44:	02f56f63          	bltu	a0,a5,80000a82 <kfree+0x5a>
    80000a48:	47c5                	li	a5,17
    80000a4a:	07ee                	slli	a5,a5,0x1b
    80000a4c:	02f57b63          	bgeu	a0,a5,80000a82 <kfree+0x5a>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a50:	6605                	lui	a2,0x1
    80000a52:	4585                	li	a1,1
    80000a54:	264000ef          	jal	80000cb8 <memset>

  r = (struct run *)pa;

  acquire(&kmem.lock);
    80000a58:	00012917          	auipc	s2,0x12
    80000a5c:	93090913          	addi	s2,s2,-1744 # 80012388 <kmem>
    80000a60:	854a                	mv	a0,s2
    80000a62:	16e000ef          	jal	80000bd0 <acquire>
  r->next = kmem.freelist;
    80000a66:	01893783          	ld	a5,24(s2)
    80000a6a:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000a6c:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000a70:	854a                	mv	a0,s2
    80000a72:	1ea000ef          	jal	80000c5c <release>
}
    80000a76:	60e2                	ld	ra,24(sp)
    80000a78:	6442                	ld	s0,16(sp)
    80000a7a:	64a2                	ld	s1,8(sp)
    80000a7c:	6902                	ld	s2,0(sp)
    80000a7e:	6105                	addi	sp,sp,32
    80000a80:	8082                	ret
    panic("kfree");
    80000a82:	00006517          	auipc	a0,0x6
    80000a86:	5b650513          	addi	a0,a0,1462 # 80007038 <etext+0x38>
    80000a8a:	d67ff0ef          	jal	800007f0 <panic>

0000000080000a8e <freerange>:
{
    80000a8e:	7179                	addi	sp,sp,-48
    80000a90:	f406                	sd	ra,40(sp)
    80000a92:	f022                	sd	s0,32(sp)
    80000a94:	ec26                	sd	s1,24(sp)
    80000a96:	1800                	addi	s0,sp,48
  p = (char *)PGROUNDUP((uint64)pa_start);
    80000a98:	6785                	lui	a5,0x1
    80000a9a:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000a9e:	00e504b3          	add	s1,a0,a4
    80000aa2:	777d                	lui	a4,0xfffff
    80000aa4:	8cf9                	and	s1,s1,a4
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000aa6:	94be                	add	s1,s1,a5
    80000aa8:	0295e263          	bltu	a1,s1,80000acc <freerange+0x3e>
    80000aac:	e84a                	sd	s2,16(sp)
    80000aae:	e44e                	sd	s3,8(sp)
    80000ab0:	e052                	sd	s4,0(sp)
    80000ab2:	892e                	mv	s2,a1
    kfree(p);
    80000ab4:	7a7d                	lui	s4,0xfffff
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000ab6:	6985                	lui	s3,0x1
    kfree(p);
    80000ab8:	01448533          	add	a0,s1,s4
    80000abc:	f6dff0ef          	jal	80000a28 <kfree>
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000ac0:	94ce                	add	s1,s1,s3
    80000ac2:	fe997be3          	bgeu	s2,s1,80000ab8 <freerange+0x2a>
    80000ac6:	6942                	ld	s2,16(sp)
    80000ac8:	69a2                	ld	s3,8(sp)
    80000aca:	6a02                	ld	s4,0(sp)
}
    80000acc:	70a2                	ld	ra,40(sp)
    80000ace:	7402                	ld	s0,32(sp)
    80000ad0:	64e2                	ld	s1,24(sp)
    80000ad2:	6145                	addi	sp,sp,48
    80000ad4:	8082                	ret

0000000080000ad6 <kinit>:
{
    80000ad6:	1141                	addi	sp,sp,-16
    80000ad8:	e406                	sd	ra,8(sp)
    80000ada:	e022                	sd	s0,0(sp)
    80000adc:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000ade:	00006597          	auipc	a1,0x6
    80000ae2:	56258593          	addi	a1,a1,1378 # 80007040 <etext+0x40>
    80000ae6:	00012517          	auipc	a0,0x12
    80000aea:	8a250513          	addi	a0,a0,-1886 # 80012388 <kmem>
    80000aee:	06c000ef          	jal	80000b5a <initlock>
  freerange(end, (void *)PHYSTOP);
    80000af2:	45c5                	li	a1,17
    80000af4:	05ee                	slli	a1,a1,0x1b
    80000af6:	00023517          	auipc	a0,0x23
    80000afa:	ada50513          	addi	a0,a0,-1318 # 800235d0 <end>
    80000afe:	f91ff0ef          	jal	80000a8e <freerange>
}
    80000b02:	60a2                	ld	ra,8(sp)
    80000b04:	6402                	ld	s0,0(sp)
    80000b06:	0141                	addi	sp,sp,16
    80000b08:	8082                	ret

0000000080000b0a <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b0a:	1101                	addi	sp,sp,-32
    80000b0c:	ec06                	sd	ra,24(sp)
    80000b0e:	e822                	sd	s0,16(sp)
    80000b10:	e426                	sd	s1,8(sp)
    80000b12:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b14:	00012497          	auipc	s1,0x12
    80000b18:	87448493          	addi	s1,s1,-1932 # 80012388 <kmem>
    80000b1c:	8526                	mv	a0,s1
    80000b1e:	0b2000ef          	jal	80000bd0 <acquire>
  r = kmem.freelist;
    80000b22:	6c84                	ld	s1,24(s1)
  if (r)
    80000b24:	c485                	beqz	s1,80000b4c <kalloc+0x42>
    kmem.freelist = r->next;
    80000b26:	609c                	ld	a5,0(s1)
    80000b28:	00012517          	auipc	a0,0x12
    80000b2c:	86050513          	addi	a0,a0,-1952 # 80012388 <kmem>
    80000b30:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000b32:	12a000ef          	jal	80000c5c <release>

  if (r)
    memset((char *)r, 5, PGSIZE); // fill with junk
    80000b36:	6605                	lui	a2,0x1
    80000b38:	4595                	li	a1,5
    80000b3a:	8526                	mv	a0,s1
    80000b3c:	17c000ef          	jal	80000cb8 <memset>
  return (void *)r;
}
    80000b40:	8526                	mv	a0,s1
    80000b42:	60e2                	ld	ra,24(sp)
    80000b44:	6442                	ld	s0,16(sp)
    80000b46:	64a2                	ld	s1,8(sp)
    80000b48:	6105                	addi	sp,sp,32
    80000b4a:	8082                	ret
  release(&kmem.lock);
    80000b4c:	00012517          	auipc	a0,0x12
    80000b50:	83c50513          	addi	a0,a0,-1988 # 80012388 <kmem>
    80000b54:	108000ef          	jal	80000c5c <release>
  if (r)
    80000b58:	b7e5                	j	80000b40 <kalloc+0x36>

0000000080000b5a <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000b5a:	1141                	addi	sp,sp,-16
    80000b5c:	e422                	sd	s0,8(sp)
    80000b5e:	0800                	addi	s0,sp,16
  lk->name = name;
    80000b60:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000b62:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000b66:	00053823          	sd	zero,16(a0)
}
    80000b6a:	6422                	ld	s0,8(sp)
    80000b6c:	0141                	addi	sp,sp,16
    80000b6e:	8082                	ret

0000000080000b70 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000b70:	411c                	lw	a5,0(a0)
    80000b72:	e399                	bnez	a5,80000b78 <holding+0x8>
    80000b74:	4501                	li	a0,0
  return r;
}
    80000b76:	8082                	ret
{
    80000b78:	1101                	addi	sp,sp,-32
    80000b7a:	ec06                	sd	ra,24(sp)
    80000b7c:	e822                	sd	s0,16(sp)
    80000b7e:	e426                	sd	s1,8(sp)
    80000b80:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000b82:	6904                	ld	s1,16(a0)
    80000b84:	56b000ef          	jal	800018ee <mycpu>
    80000b88:	40a48533          	sub	a0,s1,a0
    80000b8c:	00153513          	seqz	a0,a0
}
    80000b90:	60e2                	ld	ra,24(sp)
    80000b92:	6442                	ld	s0,16(sp)
    80000b94:	64a2                	ld	s1,8(sp)
    80000b96:	6105                	addi	sp,sp,32
    80000b98:	8082                	ret

0000000080000b9a <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000b9a:	1101                	addi	sp,sp,-32
    80000b9c:	ec06                	sd	ra,24(sp)
    80000b9e:	e822                	sd	s0,16(sp)
    80000ba0:	e426                	sd	s1,8(sp)
    80000ba2:	1000                	addi	s0,sp,32
  __asm__ __volatile__("csrrc %0, sstatus, %1" : "=r"(x) : "rK"(x) : "memory");
    80000ba4:	100174f3          	csrrci	s1,sstatus,2
  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  uint64 flags = rc_sstatus(SSTATUS_SIE);
  int old = !!(flags & SSTATUS_SIE);

  if (mycpu()->noff == 0)
    80000ba8:	547000ef          	jal	800018ee <mycpu>
    80000bac:	5d3c                	lw	a5,120(a0)
    80000bae:	cb99                	beqz	a5,80000bc4 <push_off+0x2a>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000bb0:	53f000ef          	jal	800018ee <mycpu>
    80000bb4:	5d3c                	lw	a5,120(a0)
    80000bb6:	2785                	addiw	a5,a5,1
    80000bb8:	dd3c                	sw	a5,120(a0)
}
    80000bba:	60e2                	ld	ra,24(sp)
    80000bbc:	6442                	ld	s0,16(sp)
    80000bbe:	64a2                	ld	s1,8(sp)
    80000bc0:	6105                	addi	sp,sp,32
    80000bc2:	8082                	ret
    mycpu()->intena = old;
    80000bc4:	52b000ef          	jal	800018ee <mycpu>
  int old = !!(flags & SSTATUS_SIE);
    80000bc8:	8085                	srli	s1,s1,0x1
    80000bca:	8885                	andi	s1,s1,1
    mycpu()->intena = old;
    80000bcc:	dd64                	sw	s1,124(a0)
    80000bce:	b7cd                	j	80000bb0 <push_off+0x16>

0000000080000bd0 <acquire>:
{
    80000bd0:	1101                	addi	sp,sp,-32
    80000bd2:	ec06                	sd	ra,24(sp)
    80000bd4:	e822                	sd	s0,16(sp)
    80000bd6:	e426                	sd	s1,8(sp)
    80000bd8:	1000                	addi	s0,sp,32
    80000bda:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000bdc:	fbfff0ef          	jal	80000b9a <push_off>
  if (holding(lk))
    80000be0:	8526                	mv	a0,s1
    80000be2:	f8fff0ef          	jal	80000b70 <holding>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80000be6:	4705                	li	a4,1
  if (holding(lk))
    80000be8:	ed11                	bnez	a0,80000c04 <acquire+0x34>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80000bea:	87ba                	mv	a5,a4
    80000bec:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000bf0:	2781                	sext.w	a5,a5
    80000bf2:	ffe5                	bnez	a5,80000bea <acquire+0x1a>
  lk->cpu = mycpu();
    80000bf4:	4fb000ef          	jal	800018ee <mycpu>
    80000bf8:	e888                	sd	a0,16(s1)
}
    80000bfa:	60e2                	ld	ra,24(sp)
    80000bfc:	6442                	ld	s0,16(sp)
    80000bfe:	64a2                	ld	s1,8(sp)
    80000c00:	6105                	addi	sp,sp,32
    80000c02:	8082                	ret
    panic("acquire");
    80000c04:	00006517          	auipc	a0,0x6
    80000c08:	44450513          	addi	a0,a0,1092 # 80007048 <etext+0x48>
    80000c0c:	be5ff0ef          	jal	800007f0 <panic>

0000000080000c10 <pop_off>:

void
pop_off(void)
{
    80000c10:	1141                	addi	sp,sp,-16
    80000c12:	e406                	sd	ra,8(sp)
    80000c14:	e022                	sd	s0,0(sp)
    80000c16:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000c18:	4d7000ef          	jal	800018ee <mycpu>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80000c1c:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000c20:	8b89                	andi	a5,a5,2
  if (intr_get())
    80000c22:	e38d                	bnez	a5,80000c44 <pop_off+0x34>
    panic("pop_off - interruptible");
  if (c->noff < 1)
    80000c24:	5d3c                	lw	a5,120(a0)
    80000c26:	02f05563          	blez	a5,80000c50 <pop_off+0x40>
    panic("pop_off");
  c->noff -= 1;
    80000c2a:	37fd                	addiw	a5,a5,-1
    80000c2c:	0007871b          	sext.w	a4,a5
    80000c30:	dd3c                	sw	a5,120(a0)
  if (c->noff == 0 && c->intena)
    80000c32:	e709                	bnez	a4,80000c3c <pop_off+0x2c>
    80000c34:	5d7c                	lw	a5,124(a0)
    80000c36:	c399                	beqz	a5,80000c3c <pop_off+0x2c>
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80000c38:	10016073          	csrsi	sstatus,2
    intr_on();
}
    80000c3c:	60a2                	ld	ra,8(sp)
    80000c3e:	6402                	ld	s0,0(sp)
    80000c40:	0141                	addi	sp,sp,16
    80000c42:	8082                	ret
    panic("pop_off - interruptible");
    80000c44:	00006517          	auipc	a0,0x6
    80000c48:	40c50513          	addi	a0,a0,1036 # 80007050 <etext+0x50>
    80000c4c:	ba5ff0ef          	jal	800007f0 <panic>
    panic("pop_off");
    80000c50:	00006517          	auipc	a0,0x6
    80000c54:	41850513          	addi	a0,a0,1048 # 80007068 <etext+0x68>
    80000c58:	b99ff0ef          	jal	800007f0 <panic>

0000000080000c5c <release>:
{
    80000c5c:	1101                	addi	sp,sp,-32
    80000c5e:	ec06                	sd	ra,24(sp)
    80000c60:	e822                	sd	s0,16(sp)
    80000c62:	e426                	sd	s1,8(sp)
    80000c64:	1000                	addi	s0,sp,32
    80000c66:	84aa                	mv	s1,a0
  if (!holding(lk))
    80000c68:	f09ff0ef          	jal	80000b70 <holding>
    80000c6c:	c51d                	beqz	a0,80000c9a <release+0x3e>
  lk->cpu = 0;
    80000c6e:	0004b823          	sd	zero,16(s1)
  if (strncmp(lk->name, "mutexlab", 9) == 0) {
    80000c72:	4625                	li	a2,9
    80000c74:	00006597          	auipc	a1,0x6
    80000c78:	40458593          	addi	a1,a1,1028 # 80007078 <etext+0x78>
    80000c7c:	6488                	ld	a0,8(s1)
    80000c7e:	106000ef          	jal	80000d84 <strncmp>
    80000c82:	c115                	beqz	a0,80000ca6 <release+0x4a>
  __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
    80000c84:	0310000f          	fence	rw,w
    80000c88:	0004a023          	sw	zero,0(s1)
  pop_off();
    80000c8c:	f85ff0ef          	jal	80000c10 <pop_off>
}
    80000c90:	60e2                	ld	ra,24(sp)
    80000c92:	6442                	ld	s0,16(sp)
    80000c94:	64a2                	ld	s1,8(sp)
    80000c96:	6105                	addi	sp,sp,32
    80000c98:	8082                	ret
    panic("release");
    80000c9a:	00006517          	auipc	a0,0x6
    80000c9e:	3d650513          	addi	a0,a0,982 # 80007070 <etext+0x70>
    80000ca2:	b4fff0ef          	jal	800007f0 <panic>
    pop_off();
    80000ca6:	f6bff0ef          	jal	80000c10 <pop_off>
    yield();
    80000caa:	238010ef          	jal	80001ee2 <yield>
    __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
    80000cae:	0310000f          	fence	rw,w
    80000cb2:	0004a023          	sw	zero,0(s1)
    return;
    80000cb6:	bfe9                	j	80000c90 <release+0x34>

0000000080000cb8 <memset>:
#include "types.h"

void *
memset(void *dst, int c, uint n)
{
    80000cb8:	1141                	addi	sp,sp,-16
    80000cba:	e422                	sd	s0,8(sp)
    80000cbc:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
    80000cbe:	ca19                	beqz	a2,80000cd4 <memset+0x1c>
    80000cc0:	87aa                	mv	a5,a0
    80000cc2:	1602                	slli	a2,a2,0x20
    80000cc4:	9201                	srli	a2,a2,0x20
    80000cc6:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000cca:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
    80000cce:	0785                	addi	a5,a5,1
    80000cd0:	fee79de3          	bne	a5,a4,80000cca <memset+0x12>
  }
  return dst;
}
    80000cd4:	6422                	ld	s0,8(sp)
    80000cd6:	0141                	addi	sp,sp,16
    80000cd8:	8082                	ret

0000000080000cda <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000cda:	1141                	addi	sp,sp,-16
    80000cdc:	e422                	sd	s0,8(sp)
    80000cde:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while (n-- > 0) {
    80000ce0:	ca05                	beqz	a2,80000d10 <memcmp+0x36>
    80000ce2:	fff6069b          	addiw	a3,a2,-1 # fff <_entry-0x7ffff001>
    80000ce6:	1682                	slli	a3,a3,0x20
    80000ce8:	9281                	srli	a3,a3,0x20
    80000cea:	0685                	addi	a3,a3,1
    80000cec:	96aa                	add	a3,a3,a0
    if (*s1 != *s2)
    80000cee:	00054783          	lbu	a5,0(a0)
    80000cf2:	0005c703          	lbu	a4,0(a1)
    80000cf6:	00e79863          	bne	a5,a4,80000d06 <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    80000cfa:	0505                	addi	a0,a0,1
    80000cfc:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    80000cfe:	fed518e3          	bne	a0,a3,80000cee <memcmp+0x14>
  }

  return 0;
    80000d02:	4501                	li	a0,0
    80000d04:	a019                	j	80000d0a <memcmp+0x30>
      return *s1 - *s2;
    80000d06:	40e7853b          	subw	a0,a5,a4
}
    80000d0a:	6422                	ld	s0,8(sp)
    80000d0c:	0141                	addi	sp,sp,16
    80000d0e:	8082                	ret
  return 0;
    80000d10:	4501                	li	a0,0
    80000d12:	bfe5                	j	80000d0a <memcmp+0x30>

0000000080000d14 <memmove>:

void *
memmove(void *dst, const void *src, uint n)
{
    80000d14:	1141                	addi	sp,sp,-16
    80000d16:	e422                	sd	s0,8(sp)
    80000d18:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if (n == 0)
    80000d1a:	c205                	beqz	a2,80000d3a <memmove+0x26>
    return dst;

  s = src;
  d = dst;
  if (s < d && s + n > d) {
    80000d1c:	02a5e263          	bltu	a1,a0,80000d40 <memmove+0x2c>
    s += n;
    d += n;
    while (n-- > 0)
      *--d = *--s;
  } else
    while (n-- > 0)
    80000d20:	1602                	slli	a2,a2,0x20
    80000d22:	9201                	srli	a2,a2,0x20
    80000d24:	00c587b3          	add	a5,a1,a2
{
    80000d28:	872a                	mv	a4,a0
      *d++ = *s++;
    80000d2a:	0585                	addi	a1,a1,1
    80000d2c:	0705                	addi	a4,a4,1 # fffffffffffff001 <end+0xffffffff7ffdba31>
    80000d2e:	fff5c683          	lbu	a3,-1(a1)
    80000d32:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    80000d36:	feb79ae3          	bne	a5,a1,80000d2a <memmove+0x16>

  return dst;
}
    80000d3a:	6422                	ld	s0,8(sp)
    80000d3c:	0141                	addi	sp,sp,16
    80000d3e:	8082                	ret
  if (s < d && s + n > d) {
    80000d40:	02061693          	slli	a3,a2,0x20
    80000d44:	9281                	srli	a3,a3,0x20
    80000d46:	00d58733          	add	a4,a1,a3
    80000d4a:	fce57be3          	bgeu	a0,a4,80000d20 <memmove+0xc>
    d += n;
    80000d4e:	96aa                	add	a3,a3,a0
    while (n-- > 0)
    80000d50:	fff6079b          	addiw	a5,a2,-1
    80000d54:	1782                	slli	a5,a5,0x20
    80000d56:	9381                	srli	a5,a5,0x20
    80000d58:	fff7c793          	not	a5,a5
    80000d5c:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000d5e:	177d                	addi	a4,a4,-1
    80000d60:	16fd                	addi	a3,a3,-1
    80000d62:	00074603          	lbu	a2,0(a4)
    80000d66:	00c68023          	sb	a2,0(a3)
    while (n-- > 0)
    80000d6a:	fef71ae3          	bne	a4,a5,80000d5e <memmove+0x4a>
    80000d6e:	b7f1                	j	80000d3a <memmove+0x26>

0000000080000d70 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void *
memcpy(void *dst, const void *src, uint n)
{
    80000d70:	1141                	addi	sp,sp,-16
    80000d72:	e406                	sd	ra,8(sp)
    80000d74:	e022                	sd	s0,0(sp)
    80000d76:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000d78:	f9dff0ef          	jal	80000d14 <memmove>
}
    80000d7c:	60a2                	ld	ra,8(sp)
    80000d7e:	6402                	ld	s0,0(sp)
    80000d80:	0141                	addi	sp,sp,16
    80000d82:	8082                	ret

0000000080000d84 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000d84:	1141                	addi	sp,sp,-16
    80000d86:	e422                	sd	s0,8(sp)
    80000d88:	0800                	addi	s0,sp,16
  while (n > 0 && *p && *p == *q)
    80000d8a:	ce11                	beqz	a2,80000da6 <strncmp+0x22>
    80000d8c:	00054783          	lbu	a5,0(a0)
    80000d90:	cf89                	beqz	a5,80000daa <strncmp+0x26>
    80000d92:	0005c703          	lbu	a4,0(a1)
    80000d96:	00f71a63          	bne	a4,a5,80000daa <strncmp+0x26>
    n--, p++, q++;
    80000d9a:	367d                	addiw	a2,a2,-1
    80000d9c:	0505                	addi	a0,a0,1
    80000d9e:	0585                	addi	a1,a1,1
  while (n > 0 && *p && *p == *q)
    80000da0:	f675                	bnez	a2,80000d8c <strncmp+0x8>
  if (n == 0)
    return 0;
    80000da2:	4501                	li	a0,0
    80000da4:	a801                	j	80000db4 <strncmp+0x30>
    80000da6:	4501                	li	a0,0
    80000da8:	a031                	j	80000db4 <strncmp+0x30>
  return (uchar)*p - (uchar)*q;
    80000daa:	00054503          	lbu	a0,0(a0)
    80000dae:	0005c783          	lbu	a5,0(a1)
    80000db2:	9d1d                	subw	a0,a0,a5
}
    80000db4:	6422                	ld	s0,8(sp)
    80000db6:	0141                	addi	sp,sp,16
    80000db8:	8082                	ret

0000000080000dba <strncpy>:

char *
strncpy(char *s, const char *t, int n)
{
    80000dba:	1141                	addi	sp,sp,-16
    80000dbc:	e422                	sd	s0,8(sp)
    80000dbe:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while (n-- > 0 && (*s++ = *t++) != 0)
    80000dc0:	87aa                	mv	a5,a0
    80000dc2:	86b2                	mv	a3,a2
    80000dc4:	367d                	addiw	a2,a2,-1
    80000dc6:	02d05563          	blez	a3,80000df0 <strncpy+0x36>
    80000dca:	0785                	addi	a5,a5,1
    80000dcc:	0005c703          	lbu	a4,0(a1)
    80000dd0:	fee78fa3          	sb	a4,-1(a5)
    80000dd4:	0585                	addi	a1,a1,1
    80000dd6:	f775                	bnez	a4,80000dc2 <strncpy+0x8>
    ;
  while (n-- > 0)
    80000dd8:	873e                	mv	a4,a5
    80000dda:	9fb5                	addw	a5,a5,a3
    80000ddc:	37fd                	addiw	a5,a5,-1
    80000dde:	00c05963          	blez	a2,80000df0 <strncpy+0x36>
    *s++ = 0;
    80000de2:	0705                	addi	a4,a4,1
    80000de4:	fe070fa3          	sb	zero,-1(a4)
  while (n-- > 0)
    80000de8:	40e786bb          	subw	a3,a5,a4
    80000dec:	fed04be3          	bgtz	a3,80000de2 <strncpy+0x28>
  return os;
}
    80000df0:	6422                	ld	s0,8(sp)
    80000df2:	0141                	addi	sp,sp,16
    80000df4:	8082                	ret

0000000080000df6 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char *
safestrcpy(char *s, const char *t, int n)
{
    80000df6:	1141                	addi	sp,sp,-16
    80000df8:	e422                	sd	s0,8(sp)
    80000dfa:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if (n <= 0)
    80000dfc:	02c05363          	blez	a2,80000e22 <safestrcpy+0x2c>
    80000e00:	fff6069b          	addiw	a3,a2,-1
    80000e04:	1682                	slli	a3,a3,0x20
    80000e06:	9281                	srli	a3,a3,0x20
    80000e08:	96ae                	add	a3,a3,a1
    80000e0a:	87aa                	mv	a5,a0
    return os;
  while (--n > 0 && (*s++ = *t++) != 0)
    80000e0c:	00d58963          	beq	a1,a3,80000e1e <safestrcpy+0x28>
    80000e10:	0585                	addi	a1,a1,1
    80000e12:	0785                	addi	a5,a5,1
    80000e14:	fff5c703          	lbu	a4,-1(a1)
    80000e18:	fee78fa3          	sb	a4,-1(a5)
    80000e1c:	fb65                	bnez	a4,80000e0c <safestrcpy+0x16>
    ;
  *s = 0;
    80000e1e:	00078023          	sb	zero,0(a5)
  return os;
}
    80000e22:	6422                	ld	s0,8(sp)
    80000e24:	0141                	addi	sp,sp,16
    80000e26:	8082                	ret

0000000080000e28 <strlen>:

int
strlen(const char *s)
{
    80000e28:	1141                	addi	sp,sp,-16
    80000e2a:	e422                	sd	s0,8(sp)
    80000e2c:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    80000e2e:	00054783          	lbu	a5,0(a0)
    80000e32:	cf91                	beqz	a5,80000e4e <strlen+0x26>
    80000e34:	0505                	addi	a0,a0,1
    80000e36:	87aa                	mv	a5,a0
    80000e38:	86be                	mv	a3,a5
    80000e3a:	0785                	addi	a5,a5,1
    80000e3c:	fff7c703          	lbu	a4,-1(a5)
    80000e40:	ff65                	bnez	a4,80000e38 <strlen+0x10>
    80000e42:	40a6853b          	subw	a0,a3,a0
    80000e46:	2505                	addiw	a0,a0,1
    ;
  return n;
}
    80000e48:	6422                	ld	s0,8(sp)
    80000e4a:	0141                	addi	sp,sp,16
    80000e4c:	8082                	ret
  for (n = 0; s[n]; n++)
    80000e4e:	4501                	li	a0,0
    80000e50:	bfe5                	j	80000e48 <strlen+0x20>

0000000080000e52 <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000e52:	1141                	addi	sp,sp,-16
    80000e54:	e406                	sd	ra,8(sp)
    80000e56:	e022                	sd	s0,0(sp)
    80000e58:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    80000e5a:	285000ef          	jal	800018de <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();         // first user process

    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
  } else {
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000e5e:	00009717          	auipc	a4,0x9
    80000e62:	42270713          	addi	a4,a4,1058 # 8000a280 <started>
  if (cpuid() == 0) {
    80000e66:	c51d                	beqz	a0,80000e94 <main+0x42>
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000e68:	431c                	lw	a5,0(a4)
    80000e6a:	0230000f          	fence	r,rw
    80000e6e:	2781                	sext.w	a5,a5
    80000e70:	dfe5                	beqz	a5,80000e68 <main+0x16>
      ;

    printk("hart %d starting\n", cpuid());
    80000e72:	26d000ef          	jal	800018de <cpuid>
    80000e76:	85aa                	mv	a1,a0
    80000e78:	00006517          	auipc	a0,0x6
    80000e7c:	23050513          	addi	a0,a0,560 # 800070a8 <etext+0xa8>
    80000e80:	e8aff0ef          	jal	8000050a <printk>
    kvminithart();  // turn on paging
    80000e84:	086000ef          	jal	80000f0a <kvminithart>
    trapinithart(); // install kernel trap vector
    80000e88:	5e4010ef          	jal	8000246c <trapinithart>
    plicinithart(); // ask PLIC for device interrupts
    80000e8c:	05d040ef          	jal	800056e8 <plicinithart>
  }

  scheduler();
    80000e90:	6e5000ef          	jal	80001d74 <scheduler>
    consoleinit();
    80000e94:	da0ff0ef          	jal	80000434 <consoleinit>
    printkinit();
    80000e98:	995ff0ef          	jal	8000082c <printkinit>
    printk("\n");
    80000e9c:	00006517          	auipc	a0,0x6
    80000ea0:	1ec50513          	addi	a0,a0,492 # 80007088 <etext+0x88>
    80000ea4:	e66ff0ef          	jal	8000050a <printk>
    printk("xv6 kernel is booting\n");
    80000ea8:	00006517          	auipc	a0,0x6
    80000eac:	1e850513          	addi	a0,a0,488 # 80007090 <etext+0x90>
    80000eb0:	e5aff0ef          	jal	8000050a <printk>
    printk("\n");
    80000eb4:	00006517          	auipc	a0,0x6
    80000eb8:	1d450513          	addi	a0,a0,468 # 80007088 <etext+0x88>
    80000ebc:	e4eff0ef          	jal	8000050a <printk>
    kinit();            // physical page allocator
    80000ec0:	c17ff0ef          	jal	80000ad6 <kinit>
    kvminit();          // create kernel page table
    80000ec4:	2d0000ef          	jal	80001194 <kvminit>
    kvminithart();      // turn on paging
    80000ec8:	042000ef          	jal	80000f0a <kvminithart>
    procinit();         // process table
    80000ecc:	15d000ef          	jal	80001828 <procinit>
    mutexlabinit();     // mutex debugging lab
    80000ed0:	241010ef          	jal	80002910 <mutexlabinit>
    trapinit();         // trap vectors
    80000ed4:	574010ef          	jal	80002448 <trapinit>
    trapinithart();     // install kernel trap vector
    80000ed8:	594010ef          	jal	8000246c <trapinithart>
    plicinit();         // set up interrupt controller
    80000edc:	7f2040ef          	jal	800056ce <plicinit>
    plicinithart();     // ask PLIC for device interrupts
    80000ee0:	009040ef          	jal	800056e8 <plicinithart>
    binit();            // buffer cache
    80000ee4:	505010ef          	jal	80002be8 <binit>
    iinit();            // inode table
    80000ee8:	28a020ef          	jal	80003172 <iinit>
    fileinit();         // file table
    80000eec:	27c030ef          	jal	80004168 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000ef0:	0f1040ef          	jal	800057e0 <virtio_disk_init>
    userinit();         // first user process
    80000ef4:	4d5000ef          	jal	80001bc8 <userinit>
    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
    80000ef8:	00009797          	auipc	a5,0x9
    80000efc:	38878793          	addi	a5,a5,904 # 8000a280 <started>
    80000f00:	4705                	li	a4,1
    80000f02:	0310000f          	fence	rw,w
    80000f06:	c398                	sw	a4,0(a5)
    80000f08:	b761                	j	80000e90 <main+0x3e>

0000000080000f0a <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80000f0a:	1141                	addi	sp,sp,-16
    80000f0c:	e422                	sd	s0,8(sp)
    80000f0e:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80000f10:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000f14:	00009797          	auipc	a5,0x9
    80000f18:	3747b783          	ld	a5,884(a5) # 8000a288 <kernel_pagetable>
    80000f1c:	83b1                	srli	a5,a5,0xc
    80000f1e:	577d                	li	a4,-1
    80000f20:	177e                	slli	a4,a4,0x3f
    80000f22:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r"(x));
    80000f24:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80000f28:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000f2c:	6422                	ld	s0,8(sp)
    80000f2e:	0141                	addi	sp,sp,16
    80000f30:	8082                	ret

0000000080000f32 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000f32:	7139                	addi	sp,sp,-64
    80000f34:	fc06                	sd	ra,56(sp)
    80000f36:	f822                	sd	s0,48(sp)
    80000f38:	f426                	sd	s1,40(sp)
    80000f3a:	f04a                	sd	s2,32(sp)
    80000f3c:	ec4e                	sd	s3,24(sp)
    80000f3e:	e852                	sd	s4,16(sp)
    80000f40:	e456                	sd	s5,8(sp)
    80000f42:	e05a                	sd	s6,0(sp)
    80000f44:	0080                	addi	s0,sp,64
    80000f46:	84aa                	mv	s1,a0
    80000f48:	89ae                	mv	s3,a1
    80000f4a:	8ab2                	mv	s5,a2
  if (va >= MAXVA)
    80000f4c:	57fd                	li	a5,-1
    80000f4e:	83e9                	srli	a5,a5,0x1a
    80000f50:	4a79                	li	s4,30
    panic("walk");

  for (int level = 2; level > 0; level--) {
    80000f52:	4b31                	li	s6,12
  if (va >= MAXVA)
    80000f54:	02b7fc63          	bgeu	a5,a1,80000f8c <walk+0x5a>
    panic("walk");
    80000f58:	00006517          	auipc	a0,0x6
    80000f5c:	16850513          	addi	a0,a0,360 # 800070c0 <etext+0xc0>
    80000f60:	891ff0ef          	jal	800007f0 <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if (*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if (!alloc || (pagetable = (pde_t *)kalloc()) == 0)
    80000f64:	060a8263          	beqz	s5,80000fc8 <walk+0x96>
    80000f68:	ba3ff0ef          	jal	80000b0a <kalloc>
    80000f6c:	84aa                	mv	s1,a0
    80000f6e:	c139                	beqz	a0,80000fb4 <walk+0x82>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80000f70:	6605                	lui	a2,0x1
    80000f72:	4581                	li	a1,0
    80000f74:	d45ff0ef          	jal	80000cb8 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80000f78:	00c4d793          	srli	a5,s1,0xc
    80000f7c:	07aa                	slli	a5,a5,0xa
    80000f7e:	0017e793          	ori	a5,a5,1
    80000f82:	00f93023          	sd	a5,0(s2)
  for (int level = 2; level > 0; level--) {
    80000f86:	3a5d                	addiw	s4,s4,-9 # ffffffffffffeff7 <end+0xffffffff7ffdba27>
    80000f88:	036a0063          	beq	s4,s6,80000fa8 <walk+0x76>
    pte_t *pte = &pagetable[PX(level, va)];
    80000f8c:	0149d933          	srl	s2,s3,s4
    80000f90:	1ff97913          	andi	s2,s2,511
    80000f94:	090e                	slli	s2,s2,0x3
    80000f96:	9926                	add	s2,s2,s1
    if (*pte & PTE_V) {
    80000f98:	00093483          	ld	s1,0(s2)
    80000f9c:	0014f793          	andi	a5,s1,1
    80000fa0:	d3f1                	beqz	a5,80000f64 <walk+0x32>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000fa2:	80a9                	srli	s1,s1,0xa
    80000fa4:	04b2                	slli	s1,s1,0xc
    80000fa6:	b7c5                	j	80000f86 <walk+0x54>
    }
  }
  return &pagetable[PX(0, va)];
    80000fa8:	00c9d513          	srli	a0,s3,0xc
    80000fac:	1ff57513          	andi	a0,a0,511
    80000fb0:	050e                	slli	a0,a0,0x3
    80000fb2:	9526                	add	a0,a0,s1
}
    80000fb4:	70e2                	ld	ra,56(sp)
    80000fb6:	7442                	ld	s0,48(sp)
    80000fb8:	74a2                	ld	s1,40(sp)
    80000fba:	7902                	ld	s2,32(sp)
    80000fbc:	69e2                	ld	s3,24(sp)
    80000fbe:	6a42                	ld	s4,16(sp)
    80000fc0:	6aa2                	ld	s5,8(sp)
    80000fc2:	6b02                	ld	s6,0(sp)
    80000fc4:	6121                	addi	sp,sp,64
    80000fc6:	8082                	ret
        return 0;
    80000fc8:	4501                	li	a0,0
    80000fca:	b7ed                	j	80000fb4 <walk+0x82>

0000000080000fcc <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if (va >= MAXVA)
    80000fcc:	57fd                	li	a5,-1
    80000fce:	83e9                	srli	a5,a5,0x1a
    80000fd0:	00b7f463          	bgeu	a5,a1,80000fd8 <walkaddr+0xc>
    return 0;
    80000fd4:	4501                	li	a0,0
    return 0;
  if ((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80000fd6:	8082                	ret
{
    80000fd8:	1141                	addi	sp,sp,-16
    80000fda:	e406                	sd	ra,8(sp)
    80000fdc:	e022                	sd	s0,0(sp)
    80000fde:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    80000fe0:	4601                	li	a2,0
    80000fe2:	f51ff0ef          	jal	80000f32 <walk>
  if (pte == 0)
    80000fe6:	c105                	beqz	a0,80001006 <walkaddr+0x3a>
  if ((*pte & PTE_V) == 0)
    80000fe8:	611c                	ld	a5,0(a0)
  if ((*pte & PTE_U) == 0)
    80000fea:	0117f693          	andi	a3,a5,17
    80000fee:	4745                	li	a4,17
    return 0;
    80000ff0:	4501                	li	a0,0
  if ((*pte & PTE_U) == 0)
    80000ff2:	00e68663          	beq	a3,a4,80000ffe <walkaddr+0x32>
}
    80000ff6:	60a2                	ld	ra,8(sp)
    80000ff8:	6402                	ld	s0,0(sp)
    80000ffa:	0141                	addi	sp,sp,16
    80000ffc:	8082                	ret
  pa = PTE2PA(*pte);
    80000ffe:	83a9                	srli	a5,a5,0xa
    80001000:	00c79513          	slli	a0,a5,0xc
  return pa;
    80001004:	bfcd                	j	80000ff6 <walkaddr+0x2a>
    return 0;
    80001006:	4501                	li	a0,0
    80001008:	b7fd                	j	80000ff6 <walkaddr+0x2a>

000000008000100a <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    8000100a:	715d                	addi	sp,sp,-80
    8000100c:	e486                	sd	ra,72(sp)
    8000100e:	e0a2                	sd	s0,64(sp)
    80001010:	fc26                	sd	s1,56(sp)
    80001012:	f84a                	sd	s2,48(sp)
    80001014:	f44e                	sd	s3,40(sp)
    80001016:	f052                	sd	s4,32(sp)
    80001018:	ec56                	sd	s5,24(sp)
    8000101a:	e85a                	sd	s6,16(sp)
    8000101c:	e45e                	sd	s7,8(sp)
    8000101e:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    80001020:	03459793          	slli	a5,a1,0x34
    80001024:	e7a9                	bnez	a5,8000106e <mappages+0x64>
    80001026:	8aaa                	mv	s5,a0
    80001028:	8b3a                	mv	s6,a4
    panic("mappages: va not aligned");

  if ((size % PGSIZE) != 0)
    8000102a:	03461793          	slli	a5,a2,0x34
    8000102e:	e7b1                	bnez	a5,8000107a <mappages+0x70>
    panic("mappages: size not aligned");

  if (size == 0)
    80001030:	ca39                	beqz	a2,80001086 <mappages+0x7c>
    panic("mappages: size");

  a = va;
  last = va + size - PGSIZE;
    80001032:	77fd                	lui	a5,0xfffff
    80001034:	963e                	add	a2,a2,a5
    80001036:	00b609b3          	add	s3,a2,a1
  a = va;
    8000103a:	892e                	mv	s2,a1
    8000103c:	40b68a33          	sub	s4,a3,a1
    if (*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if (a == last)
      break;
    a += PGSIZE;
    80001040:	6b85                	lui	s7,0x1
    80001042:	014904b3          	add	s1,s2,s4
    if ((pte = walk(pagetable, a, 1)) == 0)
    80001046:	4605                	li	a2,1
    80001048:	85ca                	mv	a1,s2
    8000104a:	8556                	mv	a0,s5
    8000104c:	ee7ff0ef          	jal	80000f32 <walk>
    80001050:	c539                	beqz	a0,8000109e <mappages+0x94>
    if (*pte & PTE_V)
    80001052:	611c                	ld	a5,0(a0)
    80001054:	8b85                	andi	a5,a5,1
    80001056:	ef95                	bnez	a5,80001092 <mappages+0x88>
    *pte = PA2PTE(pa) | perm | PTE_V;
    80001058:	80b1                	srli	s1,s1,0xc
    8000105a:	04aa                	slli	s1,s1,0xa
    8000105c:	0164e4b3          	or	s1,s1,s6
    80001060:	0014e493          	ori	s1,s1,1
    80001064:	e104                	sd	s1,0(a0)
    if (a == last)
    80001066:	05390863          	beq	s2,s3,800010b6 <mappages+0xac>
    a += PGSIZE;
    8000106a:	995e                	add	s2,s2,s7
    if ((pte = walk(pagetable, a, 1)) == 0)
    8000106c:	bfd9                	j	80001042 <mappages+0x38>
    panic("mappages: va not aligned");
    8000106e:	00006517          	auipc	a0,0x6
    80001072:	05a50513          	addi	a0,a0,90 # 800070c8 <etext+0xc8>
    80001076:	f7aff0ef          	jal	800007f0 <panic>
    panic("mappages: size not aligned");
    8000107a:	00006517          	auipc	a0,0x6
    8000107e:	06e50513          	addi	a0,a0,110 # 800070e8 <etext+0xe8>
    80001082:	f6eff0ef          	jal	800007f0 <panic>
    panic("mappages: size");
    80001086:	00006517          	auipc	a0,0x6
    8000108a:	08250513          	addi	a0,a0,130 # 80007108 <etext+0x108>
    8000108e:	f62ff0ef          	jal	800007f0 <panic>
      panic("mappages: remap");
    80001092:	00006517          	auipc	a0,0x6
    80001096:	08650513          	addi	a0,a0,134 # 80007118 <etext+0x118>
    8000109a:	f56ff0ef          	jal	800007f0 <panic>
      return -1;
    8000109e:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    800010a0:	60a6                	ld	ra,72(sp)
    800010a2:	6406                	ld	s0,64(sp)
    800010a4:	74e2                	ld	s1,56(sp)
    800010a6:	7942                	ld	s2,48(sp)
    800010a8:	79a2                	ld	s3,40(sp)
    800010aa:	7a02                	ld	s4,32(sp)
    800010ac:	6ae2                	ld	s5,24(sp)
    800010ae:	6b42                	ld	s6,16(sp)
    800010b0:	6ba2                	ld	s7,8(sp)
    800010b2:	6161                	addi	sp,sp,80
    800010b4:	8082                	ret
  return 0;
    800010b6:	4501                	li	a0,0
    800010b8:	b7e5                	j	800010a0 <mappages+0x96>

00000000800010ba <kvmmap>:
{
    800010ba:	1141                	addi	sp,sp,-16
    800010bc:	e406                	sd	ra,8(sp)
    800010be:	e022                	sd	s0,0(sp)
    800010c0:	0800                	addi	s0,sp,16
    800010c2:	87b6                	mv	a5,a3
  if (mappages(kpgtbl, va, sz, pa, perm) != 0)
    800010c4:	86b2                	mv	a3,a2
    800010c6:	863e                	mv	a2,a5
    800010c8:	f43ff0ef          	jal	8000100a <mappages>
    800010cc:	e509                	bnez	a0,800010d6 <kvmmap+0x1c>
}
    800010ce:	60a2                	ld	ra,8(sp)
    800010d0:	6402                	ld	s0,0(sp)
    800010d2:	0141                	addi	sp,sp,16
    800010d4:	8082                	ret
    panic("kvmmap");
    800010d6:	00006517          	auipc	a0,0x6
    800010da:	05250513          	addi	a0,a0,82 # 80007128 <etext+0x128>
    800010de:	f12ff0ef          	jal	800007f0 <panic>

00000000800010e2 <kvmmake>:
{
    800010e2:	1101                	addi	sp,sp,-32
    800010e4:	ec06                	sd	ra,24(sp)
    800010e6:	e822                	sd	s0,16(sp)
    800010e8:	e426                	sd	s1,8(sp)
    800010ea:	e04a                	sd	s2,0(sp)
    800010ec:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t)kalloc();
    800010ee:	a1dff0ef          	jal	80000b0a <kalloc>
    800010f2:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    800010f4:	6605                	lui	a2,0x1
    800010f6:	4581                	li	a1,0
    800010f8:	bc1ff0ef          	jal	80000cb8 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800010fc:	4719                	li	a4,6
    800010fe:	6685                	lui	a3,0x1
    80001100:	10000637          	lui	a2,0x10000
    80001104:	100005b7          	lui	a1,0x10000
    80001108:	8526                	mv	a0,s1
    8000110a:	fb1ff0ef          	jal	800010ba <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    8000110e:	4719                	li	a4,6
    80001110:	6685                	lui	a3,0x1
    80001112:	10001637          	lui	a2,0x10001
    80001116:	100015b7          	lui	a1,0x10001
    8000111a:	8526                	mv	a0,s1
    8000111c:	f9fff0ef          	jal	800010ba <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    80001120:	4719                	li	a4,6
    80001122:	040006b7          	lui	a3,0x4000
    80001126:	0c000637          	lui	a2,0xc000
    8000112a:	0c0005b7          	lui	a1,0xc000
    8000112e:	8526                	mv	a0,s1
    80001130:	f8bff0ef          	jal	800010ba <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext - KERNBASE, PTE_R | PTE_X);
    80001134:	00006917          	auipc	s2,0x6
    80001138:	ecc90913          	addi	s2,s2,-308 # 80007000 <etext>
    8000113c:	4729                	li	a4,10
    8000113e:	80006697          	auipc	a3,0x80006
    80001142:	ec268693          	addi	a3,a3,-318 # 7000 <_entry-0x7fff9000>
    80001146:	4605                	li	a2,1
    80001148:	067e                	slli	a2,a2,0x1f
    8000114a:	85b2                	mv	a1,a2
    8000114c:	8526                	mv	a0,s1
    8000114e:	f6dff0ef          	jal	800010ba <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP - (uint64)etext,
    80001152:	46c5                	li	a3,17
    80001154:	06ee                	slli	a3,a3,0x1b
    80001156:	4719                	li	a4,6
    80001158:	412686b3          	sub	a3,a3,s2
    8000115c:	864a                	mv	a2,s2
    8000115e:	85ca                	mv	a1,s2
    80001160:	8526                	mv	a0,s1
    80001162:	f59ff0ef          	jal	800010ba <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    80001166:	4729                	li	a4,10
    80001168:	6685                	lui	a3,0x1
    8000116a:	00005617          	auipc	a2,0x5
    8000116e:	e9660613          	addi	a2,a2,-362 # 80006000 <_trampoline>
    80001172:	040005b7          	lui	a1,0x4000
    80001176:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001178:	05b2                	slli	a1,a1,0xc
    8000117a:	8526                	mv	a0,s1
    8000117c:	f3fff0ef          	jal	800010ba <kvmmap>
  proc_mapstacks(kpgtbl);
    80001180:	8526                	mv	a0,s1
    80001182:	60e000ef          	jal	80001790 <proc_mapstacks>
}
    80001186:	8526                	mv	a0,s1
    80001188:	60e2                	ld	ra,24(sp)
    8000118a:	6442                	ld	s0,16(sp)
    8000118c:	64a2                	ld	s1,8(sp)
    8000118e:	6902                	ld	s2,0(sp)
    80001190:	6105                	addi	sp,sp,32
    80001192:	8082                	ret

0000000080001194 <kvminit>:
{
    80001194:	1141                	addi	sp,sp,-16
    80001196:	e406                	sd	ra,8(sp)
    80001198:	e022                	sd	s0,0(sp)
    8000119a:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    8000119c:	f47ff0ef          	jal	800010e2 <kvmmake>
    800011a0:	00009797          	auipc	a5,0x9
    800011a4:	0ea7b423          	sd	a0,232(a5) # 8000a288 <kernel_pagetable>
}
    800011a8:	60a2                	ld	ra,8(sp)
    800011aa:	6402                	ld	s0,0(sp)
    800011ac:	0141                	addi	sp,sp,16
    800011ae:	8082                	ret

00000000800011b0 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    800011b0:	1101                	addi	sp,sp,-32
    800011b2:	ec06                	sd	ra,24(sp)
    800011b4:	e822                	sd	s0,16(sp)
    800011b6:	e426                	sd	s1,8(sp)
    800011b8:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t)kalloc();
    800011ba:	951ff0ef          	jal	80000b0a <kalloc>
    800011be:	84aa                	mv	s1,a0
  if (pagetable == 0)
    800011c0:	c509                	beqz	a0,800011ca <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    800011c2:	6605                	lui	a2,0x1
    800011c4:	4581                	li	a1,0
    800011c6:	af3ff0ef          	jal	80000cb8 <memset>
  return pagetable;
}
    800011ca:	8526                	mv	a0,s1
    800011cc:	60e2                	ld	ra,24(sp)
    800011ce:	6442                	ld	s0,16(sp)
    800011d0:	64a2                	ld	s1,8(sp)
    800011d2:	6105                	addi	sp,sp,32
    800011d4:	8082                	ret

00000000800011d6 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    800011d6:	7139                	addi	sp,sp,-64
    800011d8:	fc06                	sd	ra,56(sp)
    800011da:	f822                	sd	s0,48(sp)
    800011dc:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    800011de:	03459793          	slli	a5,a1,0x34
    800011e2:	e38d                	bnez	a5,80001204 <uvmunmap+0x2e>
    800011e4:	f04a                	sd	s2,32(sp)
    800011e6:	ec4e                	sd	s3,24(sp)
    800011e8:	e852                	sd	s4,16(sp)
    800011ea:	e456                	sd	s5,8(sp)
    800011ec:	e05a                	sd	s6,0(sp)
    800011ee:	8a2a                	mv	s4,a0
    800011f0:	892e                	mv	s2,a1
    800011f2:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    800011f4:	0632                	slli	a2,a2,0xc
    800011f6:	00b609b3          	add	s3,a2,a1
    800011fa:	6b05                	lui	s6,0x1
    800011fc:	0535f963          	bgeu	a1,s3,8000124e <uvmunmap+0x78>
    80001200:	f426                	sd	s1,40(sp)
    80001202:	a015                	j	80001226 <uvmunmap+0x50>
    80001204:	f426                	sd	s1,40(sp)
    80001206:	f04a                	sd	s2,32(sp)
    80001208:	ec4e                	sd	s3,24(sp)
    8000120a:	e852                	sd	s4,16(sp)
    8000120c:	e456                	sd	s5,8(sp)
    8000120e:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    80001210:	00006517          	auipc	a0,0x6
    80001214:	f2050513          	addi	a0,a0,-224 # 80007130 <etext+0x130>
    80001218:	dd8ff0ef          	jal	800007f0 <panic>
      continue;
    if (do_free) {
      uint64 pa = PTE2PA(*pte);
      kfree((void *)pa);
    }
    *pte = 0;
    8000121c:	0004b023          	sd	zero,0(s1)
  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    80001220:	995a                	add	s2,s2,s6
    80001222:	03397563          	bgeu	s2,s3,8000124c <uvmunmap+0x76>
    if ((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    80001226:	4601                	li	a2,0
    80001228:	85ca                	mv	a1,s2
    8000122a:	8552                	mv	a0,s4
    8000122c:	d07ff0ef          	jal	80000f32 <walk>
    80001230:	84aa                	mv	s1,a0
    80001232:	d57d                	beqz	a0,80001220 <uvmunmap+0x4a>
    if ((*pte & PTE_V) == 0) // has physical page been allocated?
    80001234:	611c                	ld	a5,0(a0)
    80001236:	0017f713          	andi	a4,a5,1
    8000123a:	d37d                	beqz	a4,80001220 <uvmunmap+0x4a>
    if (do_free) {
    8000123c:	fe0a80e3          	beqz	s5,8000121c <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    80001240:	83a9                	srli	a5,a5,0xa
      kfree((void *)pa);
    80001242:	00c79513          	slli	a0,a5,0xc
    80001246:	fe2ff0ef          	jal	80000a28 <kfree>
    8000124a:	bfc9                	j	8000121c <uvmunmap+0x46>
    8000124c:	74a2                	ld	s1,40(sp)
    8000124e:	7902                	ld	s2,32(sp)
    80001250:	69e2                	ld	s3,24(sp)
    80001252:	6a42                	ld	s4,16(sp)
    80001254:	6aa2                	ld	s5,8(sp)
    80001256:	6b02                	ld	s6,0(sp)
  }
}
    80001258:	70e2                	ld	ra,56(sp)
    8000125a:	7442                	ld	s0,48(sp)
    8000125c:	6121                	addi	sp,sp,64
    8000125e:	8082                	ret

0000000080001260 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    80001260:	1101                	addi	sp,sp,-32
    80001262:	ec06                	sd	ra,24(sp)
    80001264:	e822                	sd	s0,16(sp)
    80001266:	e426                	sd	s1,8(sp)
    80001268:	1000                	addi	s0,sp,32
  if (newsz >= oldsz)
    return oldsz;
    8000126a:	84ae                	mv	s1,a1
  if (newsz >= oldsz)
    8000126c:	00b67d63          	bgeu	a2,a1,80001286 <uvmdealloc+0x26>
    80001270:	84b2                	mv	s1,a2

  if (PGROUNDUP(newsz) < PGROUNDUP(oldsz)) {
    80001272:	6785                	lui	a5,0x1
    80001274:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001276:	00f60733          	add	a4,a2,a5
    8000127a:	76fd                	lui	a3,0xfffff
    8000127c:	8f75                	and	a4,a4,a3
    8000127e:	97ae                	add	a5,a5,a1
    80001280:	8ff5                	and	a5,a5,a3
    80001282:	00f76863          	bltu	a4,a5,80001292 <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    80001286:	8526                	mv	a0,s1
    80001288:	60e2                	ld	ra,24(sp)
    8000128a:	6442                	ld	s0,16(sp)
    8000128c:	64a2                	ld	s1,8(sp)
    8000128e:	6105                	addi	sp,sp,32
    80001290:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    80001292:	8f99                	sub	a5,a5,a4
    80001294:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    80001296:	4685                	li	a3,1
    80001298:	0007861b          	sext.w	a2,a5
    8000129c:	85ba                	mv	a1,a4
    8000129e:	f39ff0ef          	jal	800011d6 <uvmunmap>
    800012a2:	b7d5                	j	80001286 <uvmdealloc+0x26>

00000000800012a4 <uvmalloc>:
  if (newsz < oldsz)
    800012a4:	08b66f63          	bltu	a2,a1,80001342 <uvmalloc+0x9e>
{
    800012a8:	7139                	addi	sp,sp,-64
    800012aa:	fc06                	sd	ra,56(sp)
    800012ac:	f822                	sd	s0,48(sp)
    800012ae:	ec4e                	sd	s3,24(sp)
    800012b0:	e852                	sd	s4,16(sp)
    800012b2:	e456                	sd	s5,8(sp)
    800012b4:	0080                	addi	s0,sp,64
    800012b6:	8aaa                	mv	s5,a0
    800012b8:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    800012ba:	6785                	lui	a5,0x1
    800012bc:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800012be:	95be                	add	a1,a1,a5
    800012c0:	77fd                	lui	a5,0xfffff
    800012c2:	00f5f9b3          	and	s3,a1,a5
  for (a = oldsz; a < newsz; a += PGSIZE) {
    800012c6:	08c9f063          	bgeu	s3,a2,80001346 <uvmalloc+0xa2>
    800012ca:	f426                	sd	s1,40(sp)
    800012cc:	f04a                	sd	s2,32(sp)
    800012ce:	e05a                	sd	s6,0(sp)
    800012d0:	894e                	mv	s2,s3
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    800012d2:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    800012d6:	835ff0ef          	jal	80000b0a <kalloc>
    800012da:	84aa                	mv	s1,a0
    if (mem == 0) {
    800012dc:	c515                	beqz	a0,80001308 <uvmalloc+0x64>
    memset(mem, 0, PGSIZE);
    800012de:	6605                	lui	a2,0x1
    800012e0:	4581                	li	a1,0
    800012e2:	9d7ff0ef          	jal	80000cb8 <memset>
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    800012e6:	875a                	mv	a4,s6
    800012e8:	86a6                	mv	a3,s1
    800012ea:	6605                	lui	a2,0x1
    800012ec:	85ca                	mv	a1,s2
    800012ee:	8556                	mv	a0,s5
    800012f0:	d1bff0ef          	jal	8000100a <mappages>
    800012f4:	e915                	bnez	a0,80001328 <uvmalloc+0x84>
  for (a = oldsz; a < newsz; a += PGSIZE) {
    800012f6:	6785                	lui	a5,0x1
    800012f8:	993e                	add	s2,s2,a5
    800012fa:	fd496ee3          	bltu	s2,s4,800012d6 <uvmalloc+0x32>
  return newsz;
    800012fe:	8552                	mv	a0,s4
    80001300:	74a2                	ld	s1,40(sp)
    80001302:	7902                	ld	s2,32(sp)
    80001304:	6b02                	ld	s6,0(sp)
    80001306:	a811                	j	8000131a <uvmalloc+0x76>
      uvmdealloc(pagetable, a, oldsz);
    80001308:	864e                	mv	a2,s3
    8000130a:	85ca                	mv	a1,s2
    8000130c:	8556                	mv	a0,s5
    8000130e:	f53ff0ef          	jal	80001260 <uvmdealloc>
      return 0;
    80001312:	4501                	li	a0,0
    80001314:	74a2                	ld	s1,40(sp)
    80001316:	7902                	ld	s2,32(sp)
    80001318:	6b02                	ld	s6,0(sp)
}
    8000131a:	70e2                	ld	ra,56(sp)
    8000131c:	7442                	ld	s0,48(sp)
    8000131e:	69e2                	ld	s3,24(sp)
    80001320:	6a42                	ld	s4,16(sp)
    80001322:	6aa2                	ld	s5,8(sp)
    80001324:	6121                	addi	sp,sp,64
    80001326:	8082                	ret
      kfree(mem);
    80001328:	8526                	mv	a0,s1
    8000132a:	efeff0ef          	jal	80000a28 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    8000132e:	864e                	mv	a2,s3
    80001330:	85ca                	mv	a1,s2
    80001332:	8556                	mv	a0,s5
    80001334:	f2dff0ef          	jal	80001260 <uvmdealloc>
      return 0;
    80001338:	4501                	li	a0,0
    8000133a:	74a2                	ld	s1,40(sp)
    8000133c:	7902                	ld	s2,32(sp)
    8000133e:	6b02                	ld	s6,0(sp)
    80001340:	bfe9                	j	8000131a <uvmalloc+0x76>
    return oldsz;
    80001342:	852e                	mv	a0,a1
}
    80001344:	8082                	ret
  return newsz;
    80001346:	8532                	mv	a0,a2
    80001348:	bfc9                	j	8000131a <uvmalloc+0x76>

000000008000134a <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    8000134a:	7179                	addi	sp,sp,-48
    8000134c:	f406                	sd	ra,40(sp)
    8000134e:	f022                	sd	s0,32(sp)
    80001350:	ec26                	sd	s1,24(sp)
    80001352:	e84a                	sd	s2,16(sp)
    80001354:	e44e                	sd	s3,8(sp)
    80001356:	e052                	sd	s4,0(sp)
    80001358:	1800                	addi	s0,sp,48
    8000135a:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for (int i = 0; i < 512; i++) {
    8000135c:	84aa                	mv	s1,a0
    8000135e:	6905                	lui	s2,0x1
    80001360:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    80001362:	4985                	li	s3,1
    80001364:	a819                	j	8000137a <freewalk+0x30>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    80001366:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    80001368:	00c79513          	slli	a0,a5,0xc
    8000136c:	fdfff0ef          	jal	8000134a <freewalk>
      pagetable[i] = 0;
    80001370:	0004b023          	sd	zero,0(s1)
  for (int i = 0; i < 512; i++) {
    80001374:	04a1                	addi	s1,s1,8
    80001376:	01248f63          	beq	s1,s2,80001394 <freewalk+0x4a>
    pte_t pte = pagetable[i];
    8000137a:	609c                	ld	a5,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    8000137c:	00f7f713          	andi	a4,a5,15
    80001380:	ff3703e3          	beq	a4,s3,80001366 <freewalk+0x1c>
    } else if (pte & PTE_V) {
    80001384:	8b85                	andi	a5,a5,1
    80001386:	d7fd                	beqz	a5,80001374 <freewalk+0x2a>
      panic("freewalk: leaf");
    80001388:	00006517          	auipc	a0,0x6
    8000138c:	dc050513          	addi	a0,a0,-576 # 80007148 <etext+0x148>
    80001390:	c60ff0ef          	jal	800007f0 <panic>
    }
  }
  kfree((void *)pagetable);
    80001394:	8552                	mv	a0,s4
    80001396:	e92ff0ef          	jal	80000a28 <kfree>
}
    8000139a:	70a2                	ld	ra,40(sp)
    8000139c:	7402                	ld	s0,32(sp)
    8000139e:	64e2                	ld	s1,24(sp)
    800013a0:	6942                	ld	s2,16(sp)
    800013a2:	69a2                	ld	s3,8(sp)
    800013a4:	6a02                	ld	s4,0(sp)
    800013a6:	6145                	addi	sp,sp,48
    800013a8:	8082                	ret

00000000800013aa <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    800013aa:	1101                	addi	sp,sp,-32
    800013ac:	ec06                	sd	ra,24(sp)
    800013ae:	e822                	sd	s0,16(sp)
    800013b0:	e426                	sd	s1,8(sp)
    800013b2:	1000                	addi	s0,sp,32
    800013b4:	84aa                	mv	s1,a0
  if (sz > 0)
    800013b6:	e989                	bnez	a1,800013c8 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
  freewalk(pagetable);
    800013b8:	8526                	mv	a0,s1
    800013ba:	f91ff0ef          	jal	8000134a <freewalk>
}
    800013be:	60e2                	ld	ra,24(sp)
    800013c0:	6442                	ld	s0,16(sp)
    800013c2:	64a2                	ld	s1,8(sp)
    800013c4:	6105                	addi	sp,sp,32
    800013c6:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
    800013c8:	6785                	lui	a5,0x1
    800013ca:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800013cc:	95be                	add	a1,a1,a5
    800013ce:	4685                	li	a3,1
    800013d0:	00c5d613          	srli	a2,a1,0xc
    800013d4:	4581                	li	a1,0
    800013d6:	e01ff0ef          	jal	800011d6 <uvmunmap>
    800013da:	bff9                	j	800013b8 <uvmfree+0xe>

00000000800013dc <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for (i = 0; i < sz; i += PGSIZE) {
    800013dc:	ce49                	beqz	a2,80001476 <uvmcopy+0x9a>
{
    800013de:	715d                	addi	sp,sp,-80
    800013e0:	e486                	sd	ra,72(sp)
    800013e2:	e0a2                	sd	s0,64(sp)
    800013e4:	fc26                	sd	s1,56(sp)
    800013e6:	f84a                	sd	s2,48(sp)
    800013e8:	f44e                	sd	s3,40(sp)
    800013ea:	f052                	sd	s4,32(sp)
    800013ec:	ec56                	sd	s5,24(sp)
    800013ee:	e85a                	sd	s6,16(sp)
    800013f0:	e45e                	sd	s7,8(sp)
    800013f2:	0880                	addi	s0,sp,80
    800013f4:	8aaa                	mv	s5,a0
    800013f6:	8b2e                	mv	s6,a1
    800013f8:	8a32                	mv	s4,a2
  for (i = 0; i < sz; i += PGSIZE) {
    800013fa:	4481                	li	s1,0
    800013fc:	a029                	j	80001406 <uvmcopy+0x2a>
    800013fe:	6785                	lui	a5,0x1
    80001400:	94be                	add	s1,s1,a5
    80001402:	0544fe63          	bgeu	s1,s4,8000145e <uvmcopy+0x82>
    if ((pte = walk(old, i, 0)) == 0)
    80001406:	4601                	li	a2,0
    80001408:	85a6                	mv	a1,s1
    8000140a:	8556                	mv	a0,s5
    8000140c:	b27ff0ef          	jal	80000f32 <walk>
    80001410:	d57d                	beqz	a0,800013fe <uvmcopy+0x22>
      continue; // page table entry hasn't been allocated
    if ((*pte & PTE_V) == 0)
    80001412:	6118                	ld	a4,0(a0)
    80001414:	00177793          	andi	a5,a4,1
    80001418:	d3fd                	beqz	a5,800013fe <uvmcopy+0x22>
      continue; // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    8000141a:	00a75593          	srli	a1,a4,0xa
    8000141e:	00c59b93          	slli	s7,a1,0xc
    flags = PTE_FLAGS(*pte);
    80001422:	3ff77913          	andi	s2,a4,1023
    if ((mem = kalloc()) == 0)
    80001426:	ee4ff0ef          	jal	80000b0a <kalloc>
    8000142a:	89aa                	mv	s3,a0
    8000142c:	c105                	beqz	a0,8000144c <uvmcopy+0x70>
      goto err;
    memmove(mem, (char *)pa, PGSIZE);
    8000142e:	6605                	lui	a2,0x1
    80001430:	85de                	mv	a1,s7
    80001432:	8e3ff0ef          	jal	80000d14 <memmove>
    if (mappages(new, i, PGSIZE, (uint64)mem, flags) != 0) {
    80001436:	874a                	mv	a4,s2
    80001438:	86ce                	mv	a3,s3
    8000143a:	6605                	lui	a2,0x1
    8000143c:	85a6                	mv	a1,s1
    8000143e:	855a                	mv	a0,s6
    80001440:	bcbff0ef          	jal	8000100a <mappages>
    80001444:	dd4d                	beqz	a0,800013fe <uvmcopy+0x22>
      kfree(mem);
    80001446:	854e                	mv	a0,s3
    80001448:	de0ff0ef          	jal	80000a28 <kfree>
    }
  }
  return 0;

err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    8000144c:	4685                	li	a3,1
    8000144e:	00c4d613          	srli	a2,s1,0xc
    80001452:	4581                	li	a1,0
    80001454:	855a                	mv	a0,s6
    80001456:	d81ff0ef          	jal	800011d6 <uvmunmap>
  return -1;
    8000145a:	557d                	li	a0,-1
    8000145c:	a011                	j	80001460 <uvmcopy+0x84>
  return 0;
    8000145e:	4501                	li	a0,0
}
    80001460:	60a6                	ld	ra,72(sp)
    80001462:	6406                	ld	s0,64(sp)
    80001464:	74e2                	ld	s1,56(sp)
    80001466:	7942                	ld	s2,48(sp)
    80001468:	79a2                	ld	s3,40(sp)
    8000146a:	7a02                	ld	s4,32(sp)
    8000146c:	6ae2                	ld	s5,24(sp)
    8000146e:	6b42                	ld	s6,16(sp)
    80001470:	6ba2                	ld	s7,8(sp)
    80001472:	6161                	addi	sp,sp,80
    80001474:	8082                	ret
  return 0;
    80001476:	4501                	li	a0,0
}
    80001478:	8082                	ret

000000008000147a <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    8000147a:	1141                	addi	sp,sp,-16
    8000147c:	e406                	sd	ra,8(sp)
    8000147e:	e022                	sd	s0,0(sp)
    80001480:	0800                	addi	s0,sp,16
  pte_t *pte;

  pte = walk(pagetable, va, 0);
    80001482:	4601                	li	a2,0
    80001484:	aafff0ef          	jal	80000f32 <walk>
  if (pte == 0)
    80001488:	c901                	beqz	a0,80001498 <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    8000148a:	611c                	ld	a5,0(a0)
    8000148c:	9bbd                	andi	a5,a5,-17
    8000148e:	e11c                	sd	a5,0(a0)
}
    80001490:	60a2                	ld	ra,8(sp)
    80001492:	6402                	ld	s0,0(sp)
    80001494:	0141                	addi	sp,sp,16
    80001496:	8082                	ret
    panic("uvmclear");
    80001498:	00006517          	auipc	a0,0x6
    8000149c:	cc050513          	addi	a0,a0,-832 # 80007158 <etext+0x158>
    800014a0:	b50ff0ef          	jal	800007f0 <panic>

00000000800014a4 <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    800014a4:	1141                	addi	sp,sp,-16
    800014a6:	e406                	sd	ra,8(sp)
    800014a8:	e022                	sd	s0,0(sp)
    800014aa:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    800014ac:	4601                	li	a2,0
    800014ae:	a85ff0ef          	jal	80000f32 <walk>
  if (pte == 0) {
    800014b2:	c519                	beqz	a0,800014c0 <ismapped+0x1c>
    return 0;
  }
  if (*pte & PTE_V) {
    800014b4:	6108                	ld	a0,0(a0)
    800014b6:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    800014b8:	60a2                	ld	ra,8(sp)
    800014ba:	6402                	ld	s0,0(sp)
    800014bc:	0141                	addi	sp,sp,16
    800014be:	8082                	ret
    return 0;
    800014c0:	4501                	li	a0,0
    800014c2:	bfdd                	j	800014b8 <ismapped+0x14>

00000000800014c4 <vmfault>:
{
    800014c4:	7179                	addi	sp,sp,-48
    800014c6:	f406                	sd	ra,40(sp)
    800014c8:	f022                	sd	s0,32(sp)
    800014ca:	e44e                	sd	s3,8(sp)
    800014cc:	1800                	addi	s0,sp,48
    return 0;
    800014ce:	4981                	li	s3,0
  if (va >= psz)
    800014d0:	00b66863          	bltu	a2,a1,800014e0 <vmfault+0x1c>
}
    800014d4:	854e                	mv	a0,s3
    800014d6:	70a2                	ld	ra,40(sp)
    800014d8:	7402                	ld	s0,32(sp)
    800014da:	69a2                	ld	s3,8(sp)
    800014dc:	6145                	addi	sp,sp,48
    800014de:	8082                	ret
    800014e0:	ec26                	sd	s1,24(sp)
    800014e2:	e84a                	sd	s2,16(sp)
    800014e4:	892a                	mv	s2,a0
  va = PGROUNDDOWN(va);
    800014e6:	77fd                	lui	a5,0xfffff
    800014e8:	00f674b3          	and	s1,a2,a5
  if (ismapped(pagetable, va)) {
    800014ec:	85a6                	mv	a1,s1
    800014ee:	fb7ff0ef          	jal	800014a4 <ismapped>
    return 0;
    800014f2:	4981                	li	s3,0
  if (ismapped(pagetable, va)) {
    800014f4:	c501                	beqz	a0,800014fc <vmfault+0x38>
    800014f6:	64e2                	ld	s1,24(sp)
    800014f8:	6942                	ld	s2,16(sp)
    800014fa:	bfe9                	j	800014d4 <vmfault+0x10>
    800014fc:	e052                	sd	s4,0(sp)
  mem = (uint64)kalloc();
    800014fe:	e0cff0ef          	jal	80000b0a <kalloc>
    80001502:	8a2a                	mv	s4,a0
  if (mem == 0)
    80001504:	c915                	beqz	a0,80001538 <vmfault+0x74>
  mem = (uint64)kalloc();
    80001506:	89aa                	mv	s3,a0
  memset((void *)mem, 0, PGSIZE);
    80001508:	6605                	lui	a2,0x1
    8000150a:	4581                	li	a1,0
    8000150c:	facff0ef          	jal	80000cb8 <memset>
  if (mappages(pagetable, va, PGSIZE, mem, PTE_W | PTE_U | PTE_R) != 0) {
    80001510:	4759                	li	a4,22
    80001512:	86d2                	mv	a3,s4
    80001514:	6605                	lui	a2,0x1
    80001516:	85a6                	mv	a1,s1
    80001518:	854a                	mv	a0,s2
    8000151a:	af1ff0ef          	jal	8000100a <mappages>
    8000151e:	e509                	bnez	a0,80001528 <vmfault+0x64>
    80001520:	64e2                	ld	s1,24(sp)
    80001522:	6942                	ld	s2,16(sp)
    80001524:	6a02                	ld	s4,0(sp)
    80001526:	b77d                	j	800014d4 <vmfault+0x10>
    kfree((void *)mem);
    80001528:	8552                	mv	a0,s4
    8000152a:	cfeff0ef          	jal	80000a28 <kfree>
    return 0;
    8000152e:	4981                	li	s3,0
    80001530:	64e2                	ld	s1,24(sp)
    80001532:	6942                	ld	s2,16(sp)
    80001534:	6a02                	ld	s4,0(sp)
    80001536:	bf79                	j	800014d4 <vmfault+0x10>
    80001538:	64e2                	ld	s1,24(sp)
    8000153a:	6942                	ld	s2,16(sp)
    8000153c:	6a02                	ld	s4,0(sp)
    8000153e:	bf59                	j	800014d4 <vmfault+0x10>

0000000080001540 <copyout>:
  while (len > 0) {
    80001540:	c745                	beqz	a4,800015e8 <copyout+0xa8>
{
    80001542:	7159                	addi	sp,sp,-112
    80001544:	f486                	sd	ra,104(sp)
    80001546:	f0a2                	sd	s0,96(sp)
    80001548:	eca6                	sd	s1,88(sp)
    8000154a:	e0d2                	sd	s4,64(sp)
    8000154c:	f85a                	sd	s6,48(sp)
    8000154e:	f45e                	sd	s7,40(sp)
    80001550:	f062                	sd	s8,32(sp)
    80001552:	e46e                	sd	s11,8(sp)
    80001554:	1880                	addi	s0,sp,112
    80001556:	8c2a                	mv	s8,a0
    80001558:	8dae                	mv	s11,a1
    8000155a:	8b32                	mv	s6,a2
    8000155c:	8bb6                	mv	s7,a3
    8000155e:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(dstva);
    80001560:	74fd                	lui	s1,0xfffff
    80001562:	8cf1                	and	s1,s1,a2
    if (va0 >= MAXVA)
    80001564:	57fd                	li	a5,-1
    80001566:	83e9                	srli	a5,a5,0x1a
    80001568:	0897e263          	bltu	a5,s1,800015ec <copyout+0xac>
    8000156c:	e8ca                	sd	s2,80(sp)
    8000156e:	e4ce                	sd	s3,72(sp)
    80001570:	fc56                	sd	s5,56(sp)
    80001572:	ec66                	sd	s9,24(sp)
    80001574:	e86a                	sd	s10,16(sp)
    80001576:	6d05                	lui	s10,0x1
    80001578:	8cbe                	mv	s9,a5
    8000157a:	a015                	j	8000159e <copyout+0x5e>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    8000157c:	409b0533          	sub	a0,s6,s1
    80001580:	0009861b          	sext.w	a2,s3
    80001584:	85de                	mv	a1,s7
    80001586:	954a                	add	a0,a0,s2
    80001588:	f8cff0ef          	jal	80000d14 <memmove>
    len -= n;
    8000158c:	413a0a33          	sub	s4,s4,s3
    src += n;
    80001590:	9bce                	add	s7,s7,s3
  while (len > 0) {
    80001592:	040a0463          	beqz	s4,800015da <copyout+0x9a>
    if (va0 >= MAXVA)
    80001596:	055ced63          	bltu	s9,s5,800015f0 <copyout+0xb0>
    8000159a:	84d6                	mv	s1,s5
    8000159c:	8b56                	mv	s6,s5
    pa0 = walkaddr(pagetable, va0);
    8000159e:	85a6                	mv	a1,s1
    800015a0:	8562                	mv	a0,s8
    800015a2:	a2bff0ef          	jal	80000fcc <walkaddr>
    800015a6:	892a                	mv	s2,a0
    if (pa0 == 0) {
    800015a8:	e909                	bnez	a0,800015ba <copyout+0x7a>
      if ((pa0 = vmfault(pagetable, psz, va0, 0)) == 0) {
    800015aa:	4681                	li	a3,0
    800015ac:	8626                	mv	a2,s1
    800015ae:	85ee                	mv	a1,s11
    800015b0:	8562                	mv	a0,s8
    800015b2:	f13ff0ef          	jal	800014c4 <vmfault>
    800015b6:	892a                	mv	s2,a0
    800015b8:	c139                	beqz	a0,800015fe <copyout+0xbe>
    pte = walk(pagetable, va0, 0);
    800015ba:	4601                	li	a2,0
    800015bc:	85a6                	mv	a1,s1
    800015be:	8562                	mv	a0,s8
    800015c0:	973ff0ef          	jal	80000f32 <walk>
    if ((*pte & PTE_W) == 0)
    800015c4:	611c                	ld	a5,0(a0)
    800015c6:	8b91                	andi	a5,a5,4
    800015c8:	c3b1                	beqz	a5,8000160c <copyout+0xcc>
    n = PGSIZE - (dstva - va0);
    800015ca:	01a48ab3          	add	s5,s1,s10
    800015ce:	416a89b3          	sub	s3,s5,s6
    if (n > len)
    800015d2:	fb3a75e3          	bgeu	s4,s3,8000157c <copyout+0x3c>
    800015d6:	89d2                	mv	s3,s4
    800015d8:	b755                	j	8000157c <copyout+0x3c>
  return 0;
    800015da:	4501                	li	a0,0
    800015dc:	6946                	ld	s2,80(sp)
    800015de:	69a6                	ld	s3,72(sp)
    800015e0:	7ae2                	ld	s5,56(sp)
    800015e2:	6ce2                	ld	s9,24(sp)
    800015e4:	6d42                	ld	s10,16(sp)
    800015e6:	a80d                	j	80001618 <copyout+0xd8>
    800015e8:	4501                	li	a0,0
}
    800015ea:	8082                	ret
      return -1;
    800015ec:	557d                	li	a0,-1
    800015ee:	a02d                	j	80001618 <copyout+0xd8>
    800015f0:	557d                	li	a0,-1
    800015f2:	6946                	ld	s2,80(sp)
    800015f4:	69a6                	ld	s3,72(sp)
    800015f6:	7ae2                	ld	s5,56(sp)
    800015f8:	6ce2                	ld	s9,24(sp)
    800015fa:	6d42                	ld	s10,16(sp)
    800015fc:	a831                	j	80001618 <copyout+0xd8>
        return -1;
    800015fe:	557d                	li	a0,-1
    80001600:	6946                	ld	s2,80(sp)
    80001602:	69a6                	ld	s3,72(sp)
    80001604:	7ae2                	ld	s5,56(sp)
    80001606:	6ce2                	ld	s9,24(sp)
    80001608:	6d42                	ld	s10,16(sp)
    8000160a:	a039                	j	80001618 <copyout+0xd8>
      return -1;
    8000160c:	557d                	li	a0,-1
    8000160e:	6946                	ld	s2,80(sp)
    80001610:	69a6                	ld	s3,72(sp)
    80001612:	7ae2                	ld	s5,56(sp)
    80001614:	6ce2                	ld	s9,24(sp)
    80001616:	6d42                	ld	s10,16(sp)
}
    80001618:	70a6                	ld	ra,104(sp)
    8000161a:	7406                	ld	s0,96(sp)
    8000161c:	64e6                	ld	s1,88(sp)
    8000161e:	6a06                	ld	s4,64(sp)
    80001620:	7b42                	ld	s6,48(sp)
    80001622:	7ba2                	ld	s7,40(sp)
    80001624:	7c02                	ld	s8,32(sp)
    80001626:	6da2                	ld	s11,8(sp)
    80001628:	6165                	addi	sp,sp,112
    8000162a:	8082                	ret

000000008000162c <copyin>:
  while (len > 0) {
    8000162c:	cb49                	beqz	a4,800016be <copyin+0x92>
{
    8000162e:	711d                	addi	sp,sp,-96
    80001630:	ec86                	sd	ra,88(sp)
    80001632:	e8a2                	sd	s0,80(sp)
    80001634:	e4a6                	sd	s1,72(sp)
    80001636:	e0ca                	sd	s2,64(sp)
    80001638:	fc4e                	sd	s3,56(sp)
    8000163a:	f852                	sd	s4,48(sp)
    8000163c:	f456                	sd	s5,40(sp)
    8000163e:	f05a                	sd	s6,32(sp)
    80001640:	ec5e                	sd	s7,24(sp)
    80001642:	e862                	sd	s8,16(sp)
    80001644:	e466                	sd	s9,8(sp)
    80001646:	1080                	addi	s0,sp,96
    80001648:	8baa                	mv	s7,a0
    8000164a:	8cae                	mv	s9,a1
    8000164c:	8ab2                	mv	s5,a2
    8000164e:	8936                	mv	s2,a3
    80001650:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    80001652:	7c7d                	lui	s8,0xfffff
    n = PGSIZE - (srcva - va0);
    80001654:	6b05                	lui	s6,0x1
    80001656:	a035                	j	80001682 <copyin+0x56>
    80001658:	412984b3          	sub	s1,s3,s2
    8000165c:	94da                	add	s1,s1,s6
    if (n > len)
    8000165e:	009a7363          	bgeu	s4,s1,80001664 <copyin+0x38>
    80001662:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80001664:	413905b3          	sub	a1,s2,s3
    80001668:	0004861b          	sext.w	a2,s1
    8000166c:	95aa                	add	a1,a1,a0
    8000166e:	8556                	mv	a0,s5
    80001670:	ea4ff0ef          	jal	80000d14 <memmove>
    len -= n;
    80001674:	409a0a33          	sub	s4,s4,s1
    dst += n;
    80001678:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    8000167a:	01698933          	add	s2,s3,s6
  while (len > 0) {
    8000167e:	020a0263          	beqz	s4,800016a2 <copyin+0x76>
    va0 = PGROUNDDOWN(srcva);
    80001682:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    80001686:	85ce                	mv	a1,s3
    80001688:	855e                	mv	a0,s7
    8000168a:	943ff0ef          	jal	80000fcc <walkaddr>
    if (pa0 == 0) {
    8000168e:	f569                	bnez	a0,80001658 <copyin+0x2c>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001690:	4685                	li	a3,1
    80001692:	864e                	mv	a2,s3
    80001694:	85e6                	mv	a1,s9
    80001696:	855e                	mv	a0,s7
    80001698:	e2dff0ef          	jal	800014c4 <vmfault>
    8000169c:	fd55                	bnez	a0,80001658 <copyin+0x2c>
        return -1;
    8000169e:	557d                	li	a0,-1
    800016a0:	a011                	j	800016a4 <copyin+0x78>
  return 0;
    800016a2:	4501                	li	a0,0
}
    800016a4:	60e6                	ld	ra,88(sp)
    800016a6:	6446                	ld	s0,80(sp)
    800016a8:	64a6                	ld	s1,72(sp)
    800016aa:	6906                	ld	s2,64(sp)
    800016ac:	79e2                	ld	s3,56(sp)
    800016ae:	7a42                	ld	s4,48(sp)
    800016b0:	7aa2                	ld	s5,40(sp)
    800016b2:	7b02                	ld	s6,32(sp)
    800016b4:	6be2                	ld	s7,24(sp)
    800016b6:	6c42                	ld	s8,16(sp)
    800016b8:	6ca2                	ld	s9,8(sp)
    800016ba:	6125                	addi	sp,sp,96
    800016bc:	8082                	ret
  return 0;
    800016be:	4501                	li	a0,0
}
    800016c0:	8082                	ret

00000000800016c2 <copyinstr>:
  while (got_null == 0 && max > 0) {
    800016c2:	c371                	beqz	a4,80001786 <copyinstr+0xc4>
{
    800016c4:	715d                	addi	sp,sp,-80
    800016c6:	e486                	sd	ra,72(sp)
    800016c8:	e0a2                	sd	s0,64(sp)
    800016ca:	fc26                	sd	s1,56(sp)
    800016cc:	f84a                	sd	s2,48(sp)
    800016ce:	f44e                	sd	s3,40(sp)
    800016d0:	f052                	sd	s4,32(sp)
    800016d2:	ec56                	sd	s5,24(sp)
    800016d4:	e85a                	sd	s6,16(sp)
    800016d6:	e45e                	sd	s7,8(sp)
    800016d8:	e062                	sd	s8,0(sp)
    800016da:	0880                	addi	s0,sp,80
    800016dc:	8a2a                	mv	s4,a0
    800016de:	8b2e                	mv	s6,a1
    800016e0:	8bb2                	mv	s7,a2
    800016e2:	8c36                	mv	s8,a3
    800016e4:	893a                	mv	s2,a4
    va0 = PGROUNDDOWN(srcva);
    800016e6:	7afd                	lui	s5,0xfffff
    n = PGSIZE - (srcva - va0);
    800016e8:	6985                	lui	s3,0x1
    800016ea:	a0b1                	j	80001736 <copyinstr+0x74>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    800016ec:	4685                	li	a3,1
    800016ee:	8626                	mv	a2,s1
    800016f0:	85da                	mv	a1,s6
    800016f2:	8552                	mv	a0,s4
    800016f4:	dd1ff0ef          	jal	800014c4 <vmfault>
    800016f8:	e531                	bnez	a0,80001744 <copyinstr+0x82>
        return -1;
    800016fa:	557d                	li	a0,-1
    800016fc:	a039                	j	8000170a <copyinstr+0x48>
        *dst = '\0';
    800016fe:	00078023          	sb	zero,0(a5) # fffffffffffff000 <end+0xffffffff7ffdba30>
    80001702:	4785                	li	a5,1
  if (got_null) {
    80001704:	37fd                	addiw	a5,a5,-1
    80001706:	0007851b          	sext.w	a0,a5
}
    8000170a:	60a6                	ld	ra,72(sp)
    8000170c:	6406                	ld	s0,64(sp)
    8000170e:	74e2                	ld	s1,56(sp)
    80001710:	7942                	ld	s2,48(sp)
    80001712:	79a2                	ld	s3,40(sp)
    80001714:	7a02                	ld	s4,32(sp)
    80001716:	6ae2                	ld	s5,24(sp)
    80001718:	6b42                	ld	s6,16(sp)
    8000171a:	6ba2                	ld	s7,8(sp)
    8000171c:	6c02                	ld	s8,0(sp)
    8000171e:	6161                	addi	sp,sp,80
    80001720:	8082                	ret
    80001722:	fff90713          	addi	a4,s2,-1 # fff <_entry-0x7ffff001>
    80001726:	972a                	add	a4,a4,a0
      --max;
    80001728:	40b70933          	sub	s2,a4,a1
    srcva = va0 + PGSIZE;
    8000172c:	01348c33          	add	s8,s1,s3
  while (got_null == 0 && max > 0) {
    80001730:	04e58563          	beq	a1,a4,8000177a <copyinstr+0xb8>
{
    80001734:	8bbe                	mv	s7,a5
    va0 = PGROUNDDOWN(srcva);
    80001736:	015c74b3          	and	s1,s8,s5
    pa0 = walkaddr(pagetable, va0);
    8000173a:	85a6                	mv	a1,s1
    8000173c:	8552                	mv	a0,s4
    8000173e:	88fff0ef          	jal	80000fcc <walkaddr>
    if (pa0 == 0) {
    80001742:	d54d                	beqz	a0,800016ec <copyinstr+0x2a>
    n = PGSIZE - (srcva - va0);
    80001744:	41848633          	sub	a2,s1,s8
    80001748:	964e                	add	a2,a2,s3
    if (n > max)
    8000174a:	00c97363          	bgeu	s2,a2,80001750 <copyinstr+0x8e>
    8000174e:	864a                	mv	a2,s2
    char *p = (char *)(pa0 + (srcva - va0));
    80001750:	409c0c33          	sub	s8,s8,s1
    80001754:	9c2a                	add	s8,s8,a0
    while (n > 0) {
    80001756:	c605                	beqz	a2,8000177e <copyinstr+0xbc>
    80001758:	87de                	mv	a5,s7
    8000175a:	855e                	mv	a0,s7
      if (*p == '\0') {
    8000175c:	417c0733          	sub	a4,s8,s7
    while (n > 0) {
    80001760:	965e                	add	a2,a2,s7
    80001762:	85be                	mv	a1,a5
      if (*p == '\0') {
    80001764:	00f706b3          	add	a3,a4,a5
    80001768:	0006c683          	lbu	a3,0(a3) # fffffffffffff000 <end+0xffffffff7ffdba30>
    8000176c:	dac9                	beqz	a3,800016fe <copyinstr+0x3c>
        *dst = *p;
    8000176e:	00d78023          	sb	a3,0(a5)
      dst++;
    80001772:	0785                	addi	a5,a5,1
    while (n > 0) {
    80001774:	fec797e3          	bne	a5,a2,80001762 <copyinstr+0xa0>
    80001778:	b76d                	j	80001722 <copyinstr+0x60>
    8000177a:	4781                	li	a5,0
    8000177c:	b761                	j	80001704 <copyinstr+0x42>
    srcva = va0 + PGSIZE;
    8000177e:	6c05                	lui	s8,0x1
    80001780:	9c26                	add	s8,s8,s1
    80001782:	87de                	mv	a5,s7
    80001784:	bf45                	j	80001734 <copyinstr+0x72>
  int got_null = 0;
    80001786:	4781                	li	a5,0
  if (got_null) {
    80001788:	37fd                	addiw	a5,a5,-1
    8000178a:	0007851b          	sext.w	a0,a5
}
    8000178e:	8082                	ret

0000000080001790 <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    80001790:	7139                	addi	sp,sp,-64
    80001792:	fc06                	sd	ra,56(sp)
    80001794:	f822                	sd	s0,48(sp)
    80001796:	f426                	sd	s1,40(sp)
    80001798:	f04a                	sd	s2,32(sp)
    8000179a:	ec4e                	sd	s3,24(sp)
    8000179c:	e852                	sd	s4,16(sp)
    8000179e:	e456                	sd	s5,8(sp)
    800017a0:	e05a                	sd	s6,0(sp)
    800017a2:	0080                	addi	s0,sp,64
    800017a4:	8a2a                	mv	s4,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    800017a6:	00011497          	auipc	s1,0x11
    800017aa:	03248493          	addi	s1,s1,50 # 800127d8 <proc>
    char *pa = kalloc();
    if (pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int)(p - proc));
    800017ae:	8b26                	mv	s6,s1
    800017b0:	04fa5937          	lui	s2,0x4fa5
    800017b4:	fa590913          	addi	s2,s2,-91 # 4fa4fa5 <_entry-0x7b05b05b>
    800017b8:	0932                	slli	s2,s2,0xc
    800017ba:	fa590913          	addi	s2,s2,-91
    800017be:	0932                	slli	s2,s2,0xc
    800017c0:	fa590913          	addi	s2,s2,-91
    800017c4:	0932                	slli	s2,s2,0xc
    800017c6:	fa590913          	addi	s2,s2,-91
    800017ca:	040009b7          	lui	s3,0x4000
    800017ce:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    800017d0:	09b2                	slli	s3,s3,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    800017d2:	00017a97          	auipc	s5,0x17
    800017d6:	a06a8a93          	addi	s5,s5,-1530 # 800181d8 <tickslock>
    char *pa = kalloc();
    800017da:	b30ff0ef          	jal	80000b0a <kalloc>
    800017de:	862a                	mv	a2,a0
    if (pa == 0)
    800017e0:	cd15                	beqz	a0,8000181c <proc_mapstacks+0x8c>
    uint64 va = KSTACK((int)(p - proc));
    800017e2:	416485b3          	sub	a1,s1,s6
    800017e6:	858d                	srai	a1,a1,0x3
    800017e8:	032585b3          	mul	a1,a1,s2
    800017ec:	2585                	addiw	a1,a1,1
    800017ee:	00d5959b          	slliw	a1,a1,0xd
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    800017f2:	4719                	li	a4,6
    800017f4:	6685                	lui	a3,0x1
    800017f6:	40b985b3          	sub	a1,s3,a1
    800017fa:	8552                	mv	a0,s4
    800017fc:	8bfff0ef          	jal	800010ba <kvmmap>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001800:	16848493          	addi	s1,s1,360
    80001804:	fd549be3          	bne	s1,s5,800017da <proc_mapstacks+0x4a>
  }
}
    80001808:	70e2                	ld	ra,56(sp)
    8000180a:	7442                	ld	s0,48(sp)
    8000180c:	74a2                	ld	s1,40(sp)
    8000180e:	7902                	ld	s2,32(sp)
    80001810:	69e2                	ld	s3,24(sp)
    80001812:	6a42                	ld	s4,16(sp)
    80001814:	6aa2                	ld	s5,8(sp)
    80001816:	6b02                	ld	s6,0(sp)
    80001818:	6121                	addi	sp,sp,64
    8000181a:	8082                	ret
      panic("kalloc");
    8000181c:	00006517          	auipc	a0,0x6
    80001820:	94c50513          	addi	a0,a0,-1716 # 80007168 <etext+0x168>
    80001824:	fcdfe0ef          	jal	800007f0 <panic>

0000000080001828 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80001828:	7139                	addi	sp,sp,-64
    8000182a:	fc06                	sd	ra,56(sp)
    8000182c:	f822                	sd	s0,48(sp)
    8000182e:	f426                	sd	s1,40(sp)
    80001830:	f04a                	sd	s2,32(sp)
    80001832:	ec4e                	sd	s3,24(sp)
    80001834:	e852                	sd	s4,16(sp)
    80001836:	e456                	sd	s5,8(sp)
    80001838:	e05a                	sd	s6,0(sp)
    8000183a:	0080                	addi	s0,sp,64
  struct proc *p;

  initlock(&pid_lock, "nextpid");
    8000183c:	00006597          	auipc	a1,0x6
    80001840:	93458593          	addi	a1,a1,-1740 # 80007170 <etext+0x170>
    80001844:	00011517          	auipc	a0,0x11
    80001848:	b6450513          	addi	a0,a0,-1180 # 800123a8 <pid_lock>
    8000184c:	b0eff0ef          	jal	80000b5a <initlock>
  initlock(&wait_lock, "wait_lock");
    80001850:	00006597          	auipc	a1,0x6
    80001854:	92858593          	addi	a1,a1,-1752 # 80007178 <etext+0x178>
    80001858:	00011517          	auipc	a0,0x11
    8000185c:	b6850513          	addi	a0,a0,-1176 # 800123c0 <wait_lock>
    80001860:	afaff0ef          	jal	80000b5a <initlock>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001864:	00011497          	auipc	s1,0x11
    80001868:	f7448493          	addi	s1,s1,-140 # 800127d8 <proc>
    initlock(&p->lock, "proc");
    8000186c:	00006b17          	auipc	s6,0x6
    80001870:	91cb0b13          	addi	s6,s6,-1764 # 80007188 <etext+0x188>
    p->state = UNUSED;
    p->kstack = KSTACK((int)(p - proc));
    80001874:	8aa6                	mv	s5,s1
    80001876:	04fa5937          	lui	s2,0x4fa5
    8000187a:	fa590913          	addi	s2,s2,-91 # 4fa4fa5 <_entry-0x7b05b05b>
    8000187e:	0932                	slli	s2,s2,0xc
    80001880:	fa590913          	addi	s2,s2,-91
    80001884:	0932                	slli	s2,s2,0xc
    80001886:	fa590913          	addi	s2,s2,-91
    8000188a:	0932                	slli	s2,s2,0xc
    8000188c:	fa590913          	addi	s2,s2,-91
    80001890:	040009b7          	lui	s3,0x4000
    80001894:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001896:	09b2                	slli	s3,s3,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    80001898:	00017a17          	auipc	s4,0x17
    8000189c:	940a0a13          	addi	s4,s4,-1728 # 800181d8 <tickslock>
    initlock(&p->lock, "proc");
    800018a0:	85da                	mv	a1,s6
    800018a2:	8526                	mv	a0,s1
    800018a4:	ab6ff0ef          	jal	80000b5a <initlock>
    p->state = UNUSED;
    800018a8:	0004ac23          	sw	zero,24(s1)
    p->kstack = KSTACK((int)(p - proc));
    800018ac:	415487b3          	sub	a5,s1,s5
    800018b0:	878d                	srai	a5,a5,0x3
    800018b2:	032787b3          	mul	a5,a5,s2
    800018b6:	2785                	addiw	a5,a5,1
    800018b8:	00d7979b          	slliw	a5,a5,0xd
    800018bc:	40f987b3          	sub	a5,s3,a5
    800018c0:	e0bc                	sd	a5,64(s1)
  for (p = proc; p < &proc[NPROC]; p++) {
    800018c2:	16848493          	addi	s1,s1,360
    800018c6:	fd449de3          	bne	s1,s4,800018a0 <procinit+0x78>
  }
}
    800018ca:	70e2                	ld	ra,56(sp)
    800018cc:	7442                	ld	s0,48(sp)
    800018ce:	74a2                	ld	s1,40(sp)
    800018d0:	7902                	ld	s2,32(sp)
    800018d2:	69e2                	ld	s3,24(sp)
    800018d4:	6a42                	ld	s4,16(sp)
    800018d6:	6aa2                	ld	s5,8(sp)
    800018d8:	6b02                	ld	s6,0(sp)
    800018da:	6121                	addi	sp,sp,64
    800018dc:	8082                	ret

00000000800018de <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    800018de:	1141                	addi	sp,sp,-16
    800018e0:	e422                	sd	s0,8(sp)
    800018e2:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r"(x));
    800018e4:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    800018e6:	2501                	sext.w	a0,a0
    800018e8:	6422                	ld	s0,8(sp)
    800018ea:	0141                	addi	sp,sp,16
    800018ec:	8082                	ret

00000000800018ee <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
    800018ee:	1141                	addi	sp,sp,-16
    800018f0:	e422                	sd	s0,8(sp)
    800018f2:	0800                	addi	s0,sp,16
    800018f4:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    800018f6:	2781                	sext.w	a5,a5
    800018f8:	079e                	slli	a5,a5,0x7
  return c;
}
    800018fa:	00011517          	auipc	a0,0x11
    800018fe:	ade50513          	addi	a0,a0,-1314 # 800123d8 <cpus>
    80001902:	953e                	add	a0,a0,a5
    80001904:	6422                	ld	s0,8(sp)
    80001906:	0141                	addi	sp,sp,16
    80001908:	8082                	ret

000000008000190a <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
    8000190a:	1101                	addi	sp,sp,-32
    8000190c:	ec06                	sd	ra,24(sp)
    8000190e:	e822                	sd	s0,16(sp)
    80001910:	e426                	sd	s1,8(sp)
    80001912:	1000                	addi	s0,sp,32
  push_off();
    80001914:	a86ff0ef          	jal	80000b9a <push_off>
    80001918:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    8000191a:	2781                	sext.w	a5,a5
    8000191c:	079e                	slli	a5,a5,0x7
    8000191e:	00011717          	auipc	a4,0x11
    80001922:	a8a70713          	addi	a4,a4,-1398 # 800123a8 <pid_lock>
    80001926:	97ba                	add	a5,a5,a4
    80001928:	7b84                	ld	s1,48(a5)
  pop_off();
    8000192a:	ae6ff0ef          	jal	80000c10 <pop_off>
  return p;
}
    8000192e:	8526                	mv	a0,s1
    80001930:	60e2                	ld	ra,24(sp)
    80001932:	6442                	ld	s0,16(sp)
    80001934:	64a2                	ld	s1,8(sp)
    80001936:	6105                	addi	sp,sp,32
    80001938:	8082                	ret

000000008000193a <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    8000193a:	7179                	addi	sp,sp,-48
    8000193c:	f406                	sd	ra,40(sp)
    8000193e:	f022                	sd	s0,32(sp)
    80001940:	ec26                	sd	s1,24(sp)
    80001942:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    80001944:	fc7ff0ef          	jal	8000190a <myproc>
    80001948:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    8000194a:	b12ff0ef          	jal	80000c5c <release>

  if (first) {
    8000194e:	00009797          	auipc	a5,0x9
    80001952:	8f27a783          	lw	a5,-1806(a5) # 8000a240 <first.1>
    80001956:	cb9d                	beqz	a5,8000198c <forkret+0x52>
    first = 0;
    80001958:	00009797          	auipc	a5,0x9
    8000195c:	8e07a423          	sw	zero,-1816(a5) # 8000a240 <first.1>

    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    80001960:	4505                	li	a0,1
    80001962:	515010ef          	jal	80003676 <fsinit>

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    80001966:	00006517          	auipc	a0,0x6
    8000196a:	82a50513          	addi	a0,a0,-2006 # 80007190 <etext+0x190>
    8000196e:	fca43823          	sd	a0,-48(s0)
    80001972:	fc043c23          	sd	zero,-40(s0)
    80001976:	fd040593          	addi	a1,s0,-48
    8000197a:	705020ef          	jal	8000487e <kexec>
    8000197e:	6cbc                	ld	a5,88(s1)
    80001980:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    80001982:	6cbc                	ld	a5,88(s1)
    80001984:	7bb8                	ld	a4,112(a5)
    80001986:	57fd                	li	a5,-1
    80001988:	02f70d63          	beq	a4,a5,800019c2 <forkret+0x88>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    8000198c:	2f9000ef          	jal	80002484 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001990:	68a8                	ld	a0,80(s1)
    80001992:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80001994:	04000737          	lui	a4,0x4000
    80001998:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    8000199a:	0732                	slli	a4,a4,0xc
    8000199c:	00004797          	auipc	a5,0x4
    800019a0:	70078793          	addi	a5,a5,1792 # 8000609c <userret>
    800019a4:	00004697          	auipc	a3,0x4
    800019a8:	65c68693          	addi	a3,a3,1628 # 80006000 <_trampoline>
    800019ac:	8f95                	sub	a5,a5,a3
    800019ae:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    800019b0:	577d                	li	a4,-1
    800019b2:	177e                	slli	a4,a4,0x3f
    800019b4:	8d59                	or	a0,a0,a4
    800019b6:	9782                	jalr	a5
}
    800019b8:	70a2                	ld	ra,40(sp)
    800019ba:	7402                	ld	s0,32(sp)
    800019bc:	64e2                	ld	s1,24(sp)
    800019be:	6145                	addi	sp,sp,48
    800019c0:	8082                	ret
      panic("exec");
    800019c2:	00005517          	auipc	a0,0x5
    800019c6:	7d650513          	addi	a0,a0,2006 # 80007198 <etext+0x198>
    800019ca:	e27fe0ef          	jal	800007f0 <panic>

00000000800019ce <allocpid>:
{
    800019ce:	1101                	addi	sp,sp,-32
    800019d0:	ec06                	sd	ra,24(sp)
    800019d2:	e822                	sd	s0,16(sp)
    800019d4:	e426                	sd	s1,8(sp)
    800019d6:	e04a                	sd	s2,0(sp)
    800019d8:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    800019da:	00011917          	auipc	s2,0x11
    800019de:	9ce90913          	addi	s2,s2,-1586 # 800123a8 <pid_lock>
    800019e2:	854a                	mv	a0,s2
    800019e4:	9ecff0ef          	jal	80000bd0 <acquire>
  pid = nextpid;
    800019e8:	00009797          	auipc	a5,0x9
    800019ec:	85c78793          	addi	a5,a5,-1956 # 8000a244 <nextpid>
    800019f0:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    800019f2:	0014871b          	addiw	a4,s1,1
    800019f6:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    800019f8:	854a                	mv	a0,s2
    800019fa:	a62ff0ef          	jal	80000c5c <release>
}
    800019fe:	8526                	mv	a0,s1
    80001a00:	60e2                	ld	ra,24(sp)
    80001a02:	6442                	ld	s0,16(sp)
    80001a04:	64a2                	ld	s1,8(sp)
    80001a06:	6902                	ld	s2,0(sp)
    80001a08:	6105                	addi	sp,sp,32
    80001a0a:	8082                	ret

0000000080001a0c <proc_pagetable>:
{
    80001a0c:	1101                	addi	sp,sp,-32
    80001a0e:	ec06                	sd	ra,24(sp)
    80001a10:	e822                	sd	s0,16(sp)
    80001a12:	e426                	sd	s1,8(sp)
    80001a14:	e04a                	sd	s2,0(sp)
    80001a16:	1000                	addi	s0,sp,32
    80001a18:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001a1a:	f96ff0ef          	jal	800011b0 <uvmcreate>
    80001a1e:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80001a20:	cd05                	beqz	a0,80001a58 <proc_pagetable+0x4c>
  if (mappages(pagetable, TRAMPOLINE, PGSIZE, (uint64)trampoline,
    80001a22:	4729                	li	a4,10
    80001a24:	00004697          	auipc	a3,0x4
    80001a28:	5dc68693          	addi	a3,a3,1500 # 80006000 <_trampoline>
    80001a2c:	6605                	lui	a2,0x1
    80001a2e:	040005b7          	lui	a1,0x4000
    80001a32:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a34:	05b2                	slli	a1,a1,0xc
    80001a36:	dd4ff0ef          	jal	8000100a <mappages>
    80001a3a:	02054663          	bltz	a0,80001a66 <proc_pagetable+0x5a>
  if (mappages(pagetable, TRAPFRAME, PGSIZE, (uint64)(p->trapframe),
    80001a3e:	4719                	li	a4,6
    80001a40:	05893683          	ld	a3,88(s2)
    80001a44:	6605                	lui	a2,0x1
    80001a46:	020005b7          	lui	a1,0x2000
    80001a4a:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001a4c:	05b6                	slli	a1,a1,0xd
    80001a4e:	8526                	mv	a0,s1
    80001a50:	dbaff0ef          	jal	8000100a <mappages>
    80001a54:	00054f63          	bltz	a0,80001a72 <proc_pagetable+0x66>
}
    80001a58:	8526                	mv	a0,s1
    80001a5a:	60e2                	ld	ra,24(sp)
    80001a5c:	6442                	ld	s0,16(sp)
    80001a5e:	64a2                	ld	s1,8(sp)
    80001a60:	6902                	ld	s2,0(sp)
    80001a62:	6105                	addi	sp,sp,32
    80001a64:	8082                	ret
    uvmfree(pagetable, 0);
    80001a66:	4581                	li	a1,0
    80001a68:	8526                	mv	a0,s1
    80001a6a:	941ff0ef          	jal	800013aa <uvmfree>
    return 0;
    80001a6e:	4481                	li	s1,0
    80001a70:	b7e5                	j	80001a58 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001a72:	4681                	li	a3,0
    80001a74:	4605                	li	a2,1
    80001a76:	040005b7          	lui	a1,0x4000
    80001a7a:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a7c:	05b2                	slli	a1,a1,0xc
    80001a7e:	8526                	mv	a0,s1
    80001a80:	f56ff0ef          	jal	800011d6 <uvmunmap>
    uvmfree(pagetable, 0);
    80001a84:	4581                	li	a1,0
    80001a86:	8526                	mv	a0,s1
    80001a88:	923ff0ef          	jal	800013aa <uvmfree>
    return 0;
    80001a8c:	4481                	li	s1,0
    80001a8e:	b7e9                	j	80001a58 <proc_pagetable+0x4c>

0000000080001a90 <proc_freepagetable>:
{
    80001a90:	1101                	addi	sp,sp,-32
    80001a92:	ec06                	sd	ra,24(sp)
    80001a94:	e822                	sd	s0,16(sp)
    80001a96:	e426                	sd	s1,8(sp)
    80001a98:	e04a                	sd	s2,0(sp)
    80001a9a:	1000                	addi	s0,sp,32
    80001a9c:	84aa                	mv	s1,a0
    80001a9e:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001aa0:	4681                	li	a3,0
    80001aa2:	4605                	li	a2,1
    80001aa4:	040005b7          	lui	a1,0x4000
    80001aa8:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001aaa:	05b2                	slli	a1,a1,0xc
    80001aac:	f2aff0ef          	jal	800011d6 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001ab0:	4681                	li	a3,0
    80001ab2:	4605                	li	a2,1
    80001ab4:	020005b7          	lui	a1,0x2000
    80001ab8:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001aba:	05b6                	slli	a1,a1,0xd
    80001abc:	8526                	mv	a0,s1
    80001abe:	f18ff0ef          	jal	800011d6 <uvmunmap>
  uvmfree(pagetable, sz);
    80001ac2:	85ca                	mv	a1,s2
    80001ac4:	8526                	mv	a0,s1
    80001ac6:	8e5ff0ef          	jal	800013aa <uvmfree>
}
    80001aca:	60e2                	ld	ra,24(sp)
    80001acc:	6442                	ld	s0,16(sp)
    80001ace:	64a2                	ld	s1,8(sp)
    80001ad0:	6902                	ld	s2,0(sp)
    80001ad2:	6105                	addi	sp,sp,32
    80001ad4:	8082                	ret

0000000080001ad6 <freeproc>:
{
    80001ad6:	1101                	addi	sp,sp,-32
    80001ad8:	ec06                	sd	ra,24(sp)
    80001ada:	e822                	sd	s0,16(sp)
    80001adc:	e426                	sd	s1,8(sp)
    80001ade:	1000                	addi	s0,sp,32
    80001ae0:	84aa                	mv	s1,a0
  if (p->trapframe)
    80001ae2:	6d28                	ld	a0,88(a0)
    80001ae4:	c119                	beqz	a0,80001aea <freeproc+0x14>
    kfree((void *)p->trapframe);
    80001ae6:	f43fe0ef          	jal	80000a28 <kfree>
  p->trapframe = 0;
    80001aea:	0404bc23          	sd	zero,88(s1)
  if (p->pagetable)
    80001aee:	68a8                	ld	a0,80(s1)
    80001af0:	c501                	beqz	a0,80001af8 <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80001af2:	64ac                	ld	a1,72(s1)
    80001af4:	f9dff0ef          	jal	80001a90 <proc_freepagetable>
  p->pagetable = 0;
    80001af8:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001afc:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001b00:	0204a823          	sw	zero,48(s1)
  p->name[0] = 0;
    80001b04:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001b08:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001b0c:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001b10:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001b14:	0004ac23          	sw	zero,24(s1)
}
    80001b18:	60e2                	ld	ra,24(sp)
    80001b1a:	6442                	ld	s0,16(sp)
    80001b1c:	64a2                	ld	s1,8(sp)
    80001b1e:	6105                	addi	sp,sp,32
    80001b20:	8082                	ret

0000000080001b22 <allocproc>:
{
    80001b22:	1101                	addi	sp,sp,-32
    80001b24:	ec06                	sd	ra,24(sp)
    80001b26:	e822                	sd	s0,16(sp)
    80001b28:	e426                	sd	s1,8(sp)
    80001b2a:	e04a                	sd	s2,0(sp)
    80001b2c:	1000                	addi	s0,sp,32
  for (p = proc; p < &proc[NPROC]; p++) {
    80001b2e:	00011497          	auipc	s1,0x11
    80001b32:	caa48493          	addi	s1,s1,-854 # 800127d8 <proc>
    80001b36:	00016917          	auipc	s2,0x16
    80001b3a:	6a290913          	addi	s2,s2,1698 # 800181d8 <tickslock>
    acquire(&p->lock);
    80001b3e:	8526                	mv	a0,s1
    80001b40:	890ff0ef          	jal	80000bd0 <acquire>
    if (p->state == UNUSED) {
    80001b44:	4c9c                	lw	a5,24(s1)
    80001b46:	cb91                	beqz	a5,80001b5a <allocproc+0x38>
      release(&p->lock);
    80001b48:	8526                	mv	a0,s1
    80001b4a:	912ff0ef          	jal	80000c5c <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001b4e:	16848493          	addi	s1,s1,360
    80001b52:	ff2496e3          	bne	s1,s2,80001b3e <allocproc+0x1c>
  return 0;
    80001b56:	4481                	li	s1,0
    80001b58:	a089                	j	80001b9a <allocproc+0x78>
  p->pid = allocpid();
    80001b5a:	e75ff0ef          	jal	800019ce <allocpid>
    80001b5e:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001b60:	4785                	li	a5,1
    80001b62:	cc9c                	sw	a5,24(s1)
  if ((p->trapframe = (struct trapframe *)kalloc()) == 0) {
    80001b64:	fa7fe0ef          	jal	80000b0a <kalloc>
    80001b68:	892a                	mv	s2,a0
    80001b6a:	eca8                	sd	a0,88(s1)
    80001b6c:	cd15                	beqz	a0,80001ba8 <allocproc+0x86>
  p->pagetable = proc_pagetable(p);
    80001b6e:	8526                	mv	a0,s1
    80001b70:	e9dff0ef          	jal	80001a0c <proc_pagetable>
    80001b74:	892a                	mv	s2,a0
    80001b76:	e8a8                	sd	a0,80(s1)
  if (p->pagetable == 0) {
    80001b78:	c121                	beqz	a0,80001bb8 <allocproc+0x96>
  memset(&p->context, 0, sizeof(p->context));
    80001b7a:	07000613          	li	a2,112
    80001b7e:	4581                	li	a1,0
    80001b80:	06048513          	addi	a0,s1,96
    80001b84:	934ff0ef          	jal	80000cb8 <memset>
  p->context.ra = (uint64)forkret;
    80001b88:	00000797          	auipc	a5,0x0
    80001b8c:	db278793          	addi	a5,a5,-590 # 8000193a <forkret>
    80001b90:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001b92:	60bc                	ld	a5,64(s1)
    80001b94:	6705                	lui	a4,0x1
    80001b96:	97ba                	add	a5,a5,a4
    80001b98:	f4bc                	sd	a5,104(s1)
}
    80001b9a:	8526                	mv	a0,s1
    80001b9c:	60e2                	ld	ra,24(sp)
    80001b9e:	6442                	ld	s0,16(sp)
    80001ba0:	64a2                	ld	s1,8(sp)
    80001ba2:	6902                	ld	s2,0(sp)
    80001ba4:	6105                	addi	sp,sp,32
    80001ba6:	8082                	ret
    freeproc(p);
    80001ba8:	8526                	mv	a0,s1
    80001baa:	f2dff0ef          	jal	80001ad6 <freeproc>
    release(&p->lock);
    80001bae:	8526                	mv	a0,s1
    80001bb0:	8acff0ef          	jal	80000c5c <release>
    return 0;
    80001bb4:	84ca                	mv	s1,s2
    80001bb6:	b7d5                	j	80001b9a <allocproc+0x78>
    freeproc(p);
    80001bb8:	8526                	mv	a0,s1
    80001bba:	f1dff0ef          	jal	80001ad6 <freeproc>
    release(&p->lock);
    80001bbe:	8526                	mv	a0,s1
    80001bc0:	89cff0ef          	jal	80000c5c <release>
    return 0;
    80001bc4:	84ca                	mv	s1,s2
    80001bc6:	bfd1                	j	80001b9a <allocproc+0x78>

0000000080001bc8 <userinit>:
{
    80001bc8:	1101                	addi	sp,sp,-32
    80001bca:	ec06                	sd	ra,24(sp)
    80001bcc:	e822                	sd	s0,16(sp)
    80001bce:	e426                	sd	s1,8(sp)
    80001bd0:	1000                	addi	s0,sp,32
  p = allocproc();
    80001bd2:	f51ff0ef          	jal	80001b22 <allocproc>
    80001bd6:	84aa                	mv	s1,a0
  initproc = p;
    80001bd8:	00008797          	auipc	a5,0x8
    80001bdc:	6aa7bc23          	sd	a0,1720(a5) # 8000a290 <initproc>
  p->cwd = namei("/");
    80001be0:	00005517          	auipc	a0,0x5
    80001be4:	5c050513          	addi	a0,a0,1472 # 800071a0 <etext+0x1a0>
    80001be8:	7c9010ef          	jal	80003bb0 <namei>
    80001bec:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001bf0:	478d                	li	a5,3
    80001bf2:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001bf4:	8526                	mv	a0,s1
    80001bf6:	866ff0ef          	jal	80000c5c <release>
}
    80001bfa:	60e2                	ld	ra,24(sp)
    80001bfc:	6442                	ld	s0,16(sp)
    80001bfe:	64a2                	ld	s1,8(sp)
    80001c00:	6105                	addi	sp,sp,32
    80001c02:	8082                	ret

0000000080001c04 <growproc>:
{
    80001c04:	1101                	addi	sp,sp,-32
    80001c06:	ec06                	sd	ra,24(sp)
    80001c08:	e822                	sd	s0,16(sp)
    80001c0a:	e426                	sd	s1,8(sp)
    80001c0c:	e04a                	sd	s2,0(sp)
    80001c0e:	1000                	addi	s0,sp,32
    80001c10:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001c12:	cf9ff0ef          	jal	8000190a <myproc>
    80001c16:	892a                	mv	s2,a0
  sz = p->sz;
    80001c18:	652c                	ld	a1,72(a0)
  if (n > 0) {
    80001c1a:	02905963          	blez	s1,80001c4c <growproc+0x48>
    if (sz + n > TRAPFRAME) {
    80001c1e:	00b48633          	add	a2,s1,a1
    80001c22:	020007b7          	lui	a5,0x2000
    80001c26:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001c28:	07b6                	slli	a5,a5,0xd
    80001c2a:	02c7ea63          	bltu	a5,a2,80001c5e <growproc+0x5a>
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001c2e:	4691                	li	a3,4
    80001c30:	6928                	ld	a0,80(a0)
    80001c32:	e72ff0ef          	jal	800012a4 <uvmalloc>
    80001c36:	85aa                	mv	a1,a0
    80001c38:	c50d                	beqz	a0,80001c62 <growproc+0x5e>
  p->sz = sz;
    80001c3a:	04b93423          	sd	a1,72(s2)
  return 0;
    80001c3e:	4501                	li	a0,0
}
    80001c40:	60e2                	ld	ra,24(sp)
    80001c42:	6442                	ld	s0,16(sp)
    80001c44:	64a2                	ld	s1,8(sp)
    80001c46:	6902                	ld	s2,0(sp)
    80001c48:	6105                	addi	sp,sp,32
    80001c4a:	8082                	ret
  } else if (n < 0) {
    80001c4c:	fe04d7e3          	bgez	s1,80001c3a <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001c50:	00b48633          	add	a2,s1,a1
    80001c54:	6928                	ld	a0,80(a0)
    80001c56:	e0aff0ef          	jal	80001260 <uvmdealloc>
    80001c5a:	85aa                	mv	a1,a0
    80001c5c:	bff9                	j	80001c3a <growproc+0x36>
      return -1;
    80001c5e:	557d                	li	a0,-1
    80001c60:	b7c5                	j	80001c40 <growproc+0x3c>
      return -1;
    80001c62:	557d                	li	a0,-1
    80001c64:	bff1                	j	80001c40 <growproc+0x3c>

0000000080001c66 <kfork>:
{
    80001c66:	7139                	addi	sp,sp,-64
    80001c68:	fc06                	sd	ra,56(sp)
    80001c6a:	f822                	sd	s0,48(sp)
    80001c6c:	f04a                	sd	s2,32(sp)
    80001c6e:	e456                	sd	s5,8(sp)
    80001c70:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001c72:	c99ff0ef          	jal	8000190a <myproc>
    80001c76:	8aaa                	mv	s5,a0
  if ((np = allocproc()) == 0) {
    80001c78:	eabff0ef          	jal	80001b22 <allocproc>
    80001c7c:	0e050a63          	beqz	a0,80001d70 <kfork+0x10a>
    80001c80:	e852                	sd	s4,16(sp)
    80001c82:	8a2a                	mv	s4,a0
  if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0) {
    80001c84:	048ab603          	ld	a2,72(s5)
    80001c88:	692c                	ld	a1,80(a0)
    80001c8a:	050ab503          	ld	a0,80(s5)
    80001c8e:	f4eff0ef          	jal	800013dc <uvmcopy>
    80001c92:	04054a63          	bltz	a0,80001ce6 <kfork+0x80>
    80001c96:	f426                	sd	s1,40(sp)
    80001c98:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001c9a:	048ab783          	ld	a5,72(s5)
    80001c9e:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001ca2:	058ab683          	ld	a3,88(s5)
    80001ca6:	87b6                	mv	a5,a3
    80001ca8:	058a3703          	ld	a4,88(s4)
    80001cac:	12068693          	addi	a3,a3,288
    80001cb0:	0007b803          	ld	a6,0(a5)
    80001cb4:	6788                	ld	a0,8(a5)
    80001cb6:	6b8c                	ld	a1,16(a5)
    80001cb8:	6f90                	ld	a2,24(a5)
    80001cba:	01073023          	sd	a6,0(a4) # 1000 <_entry-0x7ffff000>
    80001cbe:	e708                	sd	a0,8(a4)
    80001cc0:	eb0c                	sd	a1,16(a4)
    80001cc2:	ef10                	sd	a2,24(a4)
    80001cc4:	02078793          	addi	a5,a5,32
    80001cc8:	02070713          	addi	a4,a4,32
    80001ccc:	fed792e3          	bne	a5,a3,80001cb0 <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001cd0:	058a3783          	ld	a5,88(s4)
    80001cd4:	0607b823          	sd	zero,112(a5)
  for (i = 0; i < NOFILE; i++)
    80001cd8:	0d0a8493          	addi	s1,s5,208
    80001cdc:	0d0a0913          	addi	s2,s4,208
    80001ce0:	150a8993          	addi	s3,s5,336
    80001ce4:	a831                	j	80001d00 <kfork+0x9a>
    freeproc(np);
    80001ce6:	8552                	mv	a0,s4
    80001ce8:	defff0ef          	jal	80001ad6 <freeproc>
    release(&np->lock);
    80001cec:	8552                	mv	a0,s4
    80001cee:	f6ffe0ef          	jal	80000c5c <release>
    return -1;
    80001cf2:	597d                	li	s2,-1
    80001cf4:	6a42                	ld	s4,16(sp)
    80001cf6:	a0b5                	j	80001d62 <kfork+0xfc>
  for (i = 0; i < NOFILE; i++)
    80001cf8:	04a1                	addi	s1,s1,8
    80001cfa:	0921                	addi	s2,s2,8
    80001cfc:	01348963          	beq	s1,s3,80001d0e <kfork+0xa8>
    if (p->ofile[i])
    80001d00:	6088                	ld	a0,0(s1)
    80001d02:	d97d                	beqz	a0,80001cf8 <kfork+0x92>
      np->ofile[i] = filedup(p->ofile[i]);
    80001d04:	4e6020ef          	jal	800041ea <filedup>
    80001d08:	00a93023          	sd	a0,0(s2)
    80001d0c:	b7f5                	j	80001cf8 <kfork+0x92>
  np->cwd = idup(p->cwd);
    80001d0e:	150ab503          	ld	a0,336(s5)
    80001d12:	5f2010ef          	jal	80003304 <idup>
    80001d16:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001d1a:	4641                	li	a2,16
    80001d1c:	158a8593          	addi	a1,s5,344
    80001d20:	158a0513          	addi	a0,s4,344
    80001d24:	8d2ff0ef          	jal	80000df6 <safestrcpy>
  pid = np->pid;
    80001d28:	030a2903          	lw	s2,48(s4)
  release(&np->lock);
    80001d2c:	8552                	mv	a0,s4
    80001d2e:	f2ffe0ef          	jal	80000c5c <release>
  acquire(&wait_lock);
    80001d32:	00010497          	auipc	s1,0x10
    80001d36:	68e48493          	addi	s1,s1,1678 # 800123c0 <wait_lock>
    80001d3a:	8526                	mv	a0,s1
    80001d3c:	e95fe0ef          	jal	80000bd0 <acquire>
  np->parent = p;
    80001d40:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001d44:	8526                	mv	a0,s1
    80001d46:	f17fe0ef          	jal	80000c5c <release>
  acquire(&np->lock);
    80001d4a:	8552                	mv	a0,s4
    80001d4c:	e85fe0ef          	jal	80000bd0 <acquire>
  np->state = RUNNABLE;
    80001d50:	478d                	li	a5,3
    80001d52:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001d56:	8552                	mv	a0,s4
    80001d58:	f05fe0ef          	jal	80000c5c <release>
  return pid;
    80001d5c:	74a2                	ld	s1,40(sp)
    80001d5e:	69e2                	ld	s3,24(sp)
    80001d60:	6a42                	ld	s4,16(sp)
}
    80001d62:	854a                	mv	a0,s2
    80001d64:	70e2                	ld	ra,56(sp)
    80001d66:	7442                	ld	s0,48(sp)
    80001d68:	7902                	ld	s2,32(sp)
    80001d6a:	6aa2                	ld	s5,8(sp)
    80001d6c:	6121                	addi	sp,sp,64
    80001d6e:	8082                	ret
    return -1;
    80001d70:	597d                	li	s2,-1
    80001d72:	bfc5                	j	80001d62 <kfork+0xfc>

0000000080001d74 <scheduler>:
{
    80001d74:	711d                	addi	sp,sp,-96
    80001d76:	ec86                	sd	ra,88(sp)
    80001d78:	e8a2                	sd	s0,80(sp)
    80001d7a:	e4a6                	sd	s1,72(sp)
    80001d7c:	e0ca                	sd	s2,64(sp)
    80001d7e:	fc4e                	sd	s3,56(sp)
    80001d80:	f852                	sd	s4,48(sp)
    80001d82:	f456                	sd	s5,40(sp)
    80001d84:	f05a                	sd	s6,32(sp)
    80001d86:	ec5e                	sd	s7,24(sp)
    80001d88:	e862                	sd	s8,16(sp)
    80001d8a:	e466                	sd	s9,8(sp)
    80001d8c:	1080                	addi	s0,sp,96
    80001d8e:	8792                	mv	a5,tp
  int id = r_tp();
    80001d90:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001d92:	00779a93          	slli	s5,a5,0x7
    80001d96:	00010717          	auipc	a4,0x10
    80001d9a:	61270713          	addi	a4,a4,1554 # 800123a8 <pid_lock>
    80001d9e:	9756                	add	a4,a4,s5
    80001da0:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001da4:	00010717          	auipc	a4,0x10
    80001da8:	63c70713          	addi	a4,a4,1596 # 800123e0 <cpus+0x8>
    80001dac:	9aba                	add	s5,s5,a4
        p->state = RUNNING;
    80001dae:	4c11                	li	s8,4
        c->proc = p;
    80001db0:	00010b17          	auipc	s6,0x10
    80001db4:	5f8b0b13          	addi	s6,s6,1528 # 800123a8 <pid_lock>
    80001db8:	079e                	slli	a5,a5,0x7
    80001dba:	00fb0a33          	add	s4,s6,a5
        found = 1;
    80001dbe:	4b85                	li	s7,1
    for (p = proc; p < &proc[NPROC]; p++) {
    80001dc0:	00016997          	auipc	s3,0x16
    80001dc4:	41898993          	addi	s3,s3,1048 # 800181d8 <tickslock>
    80001dc8:	a0a9                	j	80001e12 <scheduler+0x9e>
      release(&p->lock);
    80001dca:	8526                	mv	a0,s1
    80001dcc:	e91fe0ef          	jal	80000c5c <release>
    for (p = proc; p < &proc[NPROC]; p++) {
    80001dd0:	16848493          	addi	s1,s1,360
    80001dd4:	03348b63          	beq	s1,s3,80001e0a <scheduler+0x96>
      acquire(&p->lock);
    80001dd8:	8526                	mv	a0,s1
    80001dda:	df7fe0ef          	jal	80000bd0 <acquire>
      if (p->state == RUNNABLE) {
    80001dde:	4c9c                	lw	a5,24(s1)
    80001de0:	ff2795e3          	bne	a5,s2,80001dca <scheduler+0x56>
        p->state = RUNNING;
    80001de4:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    80001de8:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80001dec:	06048593          	addi	a1,s1,96
    80001df0:	8556                	mv	a0,s5
    80001df2:	5ec000ef          	jal	800023de <swtch>
    80001df6:	8792                	mv	a5,tp
        mycpu()->intena = 0;
    80001df8:	2781                	sext.w	a5,a5
    80001dfa:	079e                	slli	a5,a5,0x7
    80001dfc:	97da                	add	a5,a5,s6
    80001dfe:	0a07a623          	sw	zero,172(a5)
        c->proc = 0;
    80001e02:	020a3823          	sd	zero,48(s4)
        found = 1;
    80001e06:	8cde                	mv	s9,s7
    80001e08:	b7c9                	j	80001dca <scheduler+0x56>
    if (found == 0) {
    80001e0a:	000c9463          	bnez	s9,80001e12 <scheduler+0x9e>
      asm volatile("wfi");
    80001e0e:	10500073          	wfi
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80001e12:	10016073          	csrsi	sstatus,2
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80001e16:	10017073          	csrci	sstatus,2
    int found = 0;
    80001e1a:	4c81                	li	s9,0
    for (p = proc; p < &proc[NPROC]; p++) {
    80001e1c:	00011497          	auipc	s1,0x11
    80001e20:	9bc48493          	addi	s1,s1,-1604 # 800127d8 <proc>
      if (p->state == RUNNABLE) {
    80001e24:	490d                	li	s2,3
    80001e26:	bf4d                	j	80001dd8 <scheduler+0x64>

0000000080001e28 <sched>:
{
    80001e28:	7179                	addi	sp,sp,-48
    80001e2a:	f406                	sd	ra,40(sp)
    80001e2c:	f022                	sd	s0,32(sp)
    80001e2e:	ec26                	sd	s1,24(sp)
    80001e30:	e84a                	sd	s2,16(sp)
    80001e32:	e44e                	sd	s3,8(sp)
    80001e34:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001e36:	ad5ff0ef          	jal	8000190a <myproc>
    80001e3a:	84aa                	mv	s1,a0
  if (!holding(&p->lock))
    80001e3c:	d35fe0ef          	jal	80000b70 <holding>
    80001e40:	c92d                	beqz	a0,80001eb2 <sched+0x8a>
  asm volatile("mv %0, tp" : "=r"(x));
    80001e42:	8792                	mv	a5,tp
  if (mycpu()->noff != 1)
    80001e44:	2781                	sext.w	a5,a5
    80001e46:	079e                	slli	a5,a5,0x7
    80001e48:	00010717          	auipc	a4,0x10
    80001e4c:	56070713          	addi	a4,a4,1376 # 800123a8 <pid_lock>
    80001e50:	97ba                	add	a5,a5,a4
    80001e52:	0a87a703          	lw	a4,168(a5)
    80001e56:	4785                	li	a5,1
    80001e58:	06f71363          	bne	a4,a5,80001ebe <sched+0x96>
  if (p->state == RUNNING)
    80001e5c:	4c98                	lw	a4,24(s1)
    80001e5e:	4791                	li	a5,4
    80001e60:	06f70563          	beq	a4,a5,80001eca <sched+0xa2>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001e64:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001e68:	8b89                	andi	a5,a5,2
  if (intr_get())
    80001e6a:	e7b5                	bnez	a5,80001ed6 <sched+0xae>
  asm volatile("mv %0, tp" : "=r"(x));
    80001e6c:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001e6e:	00010917          	auipc	s2,0x10
    80001e72:	53a90913          	addi	s2,s2,1338 # 800123a8 <pid_lock>
    80001e76:	2781                	sext.w	a5,a5
    80001e78:	079e                	slli	a5,a5,0x7
    80001e7a:	97ca                	add	a5,a5,s2
    80001e7c:	0ac7a983          	lw	s3,172(a5)
    80001e80:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001e82:	2781                	sext.w	a5,a5
    80001e84:	079e                	slli	a5,a5,0x7
    80001e86:	00010597          	auipc	a1,0x10
    80001e8a:	55a58593          	addi	a1,a1,1370 # 800123e0 <cpus+0x8>
    80001e8e:	95be                	add	a1,a1,a5
    80001e90:	06048513          	addi	a0,s1,96
    80001e94:	54a000ef          	jal	800023de <swtch>
    80001e98:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001e9a:	2781                	sext.w	a5,a5
    80001e9c:	079e                	slli	a5,a5,0x7
    80001e9e:	993e                	add	s2,s2,a5
    80001ea0:	0b392623          	sw	s3,172(s2)
}
    80001ea4:	70a2                	ld	ra,40(sp)
    80001ea6:	7402                	ld	s0,32(sp)
    80001ea8:	64e2                	ld	s1,24(sp)
    80001eaa:	6942                	ld	s2,16(sp)
    80001eac:	69a2                	ld	s3,8(sp)
    80001eae:	6145                	addi	sp,sp,48
    80001eb0:	8082                	ret
    panic("sched p->lock");
    80001eb2:	00005517          	auipc	a0,0x5
    80001eb6:	2f650513          	addi	a0,a0,758 # 800071a8 <etext+0x1a8>
    80001eba:	937fe0ef          	jal	800007f0 <panic>
    panic("sched locks");
    80001ebe:	00005517          	auipc	a0,0x5
    80001ec2:	2fa50513          	addi	a0,a0,762 # 800071b8 <etext+0x1b8>
    80001ec6:	92bfe0ef          	jal	800007f0 <panic>
    panic("sched RUNNING");
    80001eca:	00005517          	auipc	a0,0x5
    80001ece:	2fe50513          	addi	a0,a0,766 # 800071c8 <etext+0x1c8>
    80001ed2:	91ffe0ef          	jal	800007f0 <panic>
    panic("sched interruptible");
    80001ed6:	00005517          	auipc	a0,0x5
    80001eda:	30250513          	addi	a0,a0,770 # 800071d8 <etext+0x1d8>
    80001ede:	913fe0ef          	jal	800007f0 <panic>

0000000080001ee2 <yield>:
{
    80001ee2:	1101                	addi	sp,sp,-32
    80001ee4:	ec06                	sd	ra,24(sp)
    80001ee6:	e822                	sd	s0,16(sp)
    80001ee8:	e426                	sd	s1,8(sp)
    80001eea:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001eec:	a1fff0ef          	jal	8000190a <myproc>
    80001ef0:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001ef2:	cdffe0ef          	jal	80000bd0 <acquire>
  p->state = RUNNABLE;
    80001ef6:	478d                	li	a5,3
    80001ef8:	cc9c                	sw	a5,24(s1)
  sched();
    80001efa:	f2fff0ef          	jal	80001e28 <sched>
  release(&p->lock);
    80001efe:	8526                	mv	a0,s1
    80001f00:	d5dfe0ef          	jal	80000c5c <release>
}
    80001f04:	60e2                	ld	ra,24(sp)
    80001f06:	6442                	ld	s0,16(sp)
    80001f08:	64a2                	ld	s1,8(sp)
    80001f0a:	6105                	addi	sp,sp,32
    80001f0c:	8082                	ret

0000000080001f0e <sleep_prepare>:

// Register current process as waiting for wakeups on chan.
void
sleep_prepare(void *chan)
{
    80001f0e:	1101                	addi	sp,sp,-32
    80001f10:	ec06                	sd	ra,24(sp)
    80001f12:	e822                	sd	s0,16(sp)
    80001f14:	e426                	sd	s1,8(sp)
    80001f16:	e04a                	sd	s2,0(sp)
    80001f18:	1000                	addi	s0,sp,32
    80001f1a:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001f1c:	9efff0ef          	jal	8000190a <myproc>
    80001f20:	892a                	mv	s2,a0

  acquire(&p->lock);
    80001f22:	caffe0ef          	jal	80000bd0 <acquire>
  if (chan == 0)
    80001f26:	cc81                	beqz	s1,80001f3e <sleep_prepare+0x30>
    panic("sleep_prepare: zero chan");
  p->chan = chan;
    80001f28:	02993023          	sd	s1,32(s2)
  release(&p->lock);
    80001f2c:	854a                	mv	a0,s2
    80001f2e:	d2ffe0ef          	jal	80000c5c <release>
}
    80001f32:	60e2                	ld	ra,24(sp)
    80001f34:	6442                	ld	s0,16(sp)
    80001f36:	64a2                	ld	s1,8(sp)
    80001f38:	6902                	ld	s2,0(sp)
    80001f3a:	6105                	addi	sp,sp,32
    80001f3c:	8082                	ret
    panic("sleep_prepare: zero chan");
    80001f3e:	00005517          	auipc	a0,0x5
    80001f42:	2b250513          	addi	a0,a0,690 # 800071f0 <etext+0x1f0>
    80001f46:	8abfe0ef          	jal	800007f0 <panic>

0000000080001f4a <sleep>:
// Put the thread to sleep.  Assumes sleep_prepare() was called before.
// If the channel registered by sleep_prepare() has been woken up in
// the meantime, do not go to sleep, and instead return immediately.
void
sleep(void)
{
    80001f4a:	1101                	addi	sp,sp,-32
    80001f4c:	ec06                	sd	ra,24(sp)
    80001f4e:	e822                	sd	s0,16(sp)
    80001f50:	e426                	sd	s1,8(sp)
    80001f52:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001f54:	9b7ff0ef          	jal	8000190a <myproc>
    80001f58:	84aa                	mv	s1,a0

  acquire(&p->lock);
    80001f5a:	c77fe0ef          	jal	80000bd0 <acquire>
  if (p->chan != 0) {
    80001f5e:	709c                	ld	a5,32(s1)
    80001f60:	c789                	beqz	a5,80001f6a <sleep+0x20>
    p->state = SLEEPING;
    80001f62:	4789                	li	a5,2
    80001f64:	cc9c                	sw	a5,24(s1)
    sched();
    80001f66:	ec3ff0ef          	jal	80001e28 <sched>
  }
  release(&p->lock);
    80001f6a:	8526                	mv	a0,s1
    80001f6c:	cf1fe0ef          	jal	80000c5c <release>
}
    80001f70:	60e2                	ld	ra,24(sp)
    80001f72:	6442                	ld	s0,16(sp)
    80001f74:	64a2                	ld	s1,8(sp)
    80001f76:	6105                	addi	sp,sp,32
    80001f78:	8082                	ret

0000000080001f7a <wakeup>:

// Wake up all processes sleeping on channel chan.
void
wakeup(void *chan)
{
    80001f7a:	7139                	addi	sp,sp,-64
    80001f7c:	fc06                	sd	ra,56(sp)
    80001f7e:	f822                	sd	s0,48(sp)
    80001f80:	f426                	sd	s1,40(sp)
    80001f82:	f04a                	sd	s2,32(sp)
    80001f84:	ec4e                	sd	s3,24(sp)
    80001f86:	e852                	sd	s4,16(sp)
    80001f88:	e456                	sd	s5,8(sp)
    80001f8a:	0080                	addi	s0,sp,64
    80001f8c:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    80001f8e:	00011497          	auipc	s1,0x11
    80001f92:	84a48493          	addi	s1,s1,-1974 # 800127d8 <proc>
    acquire(&p->lock);

    if (p->chan == chan) {
      p->chan = 0;

      if (p->state == SLEEPING) {
    80001f96:	4a09                	li	s4,2
        p->state = RUNNABLE;
    80001f98:	4a8d                	li	s5,3
  for (p = proc; p < &proc[NPROC]; p++) {
    80001f9a:	00016997          	auipc	s3,0x16
    80001f9e:	23e98993          	addi	s3,s3,574 # 800181d8 <tickslock>
    80001fa2:	a801                	j	80001fb2 <wakeup+0x38>
      }
    }

    release(&p->lock);
    80001fa4:	8526                	mv	a0,s1
    80001fa6:	cb7fe0ef          	jal	80000c5c <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001faa:	16848493          	addi	s1,s1,360
    80001fae:	03348063          	beq	s1,s3,80001fce <wakeup+0x54>
    acquire(&p->lock);
    80001fb2:	8526                	mv	a0,s1
    80001fb4:	c1dfe0ef          	jal	80000bd0 <acquire>
    if (p->chan == chan) {
    80001fb8:	709c                	ld	a5,32(s1)
    80001fba:	ff2795e3          	bne	a5,s2,80001fa4 <wakeup+0x2a>
      p->chan = 0;
    80001fbe:	0204b023          	sd	zero,32(s1)
      if (p->state == SLEEPING) {
    80001fc2:	4c9c                	lw	a5,24(s1)
    80001fc4:	ff4790e3          	bne	a5,s4,80001fa4 <wakeup+0x2a>
        p->state = RUNNABLE;
    80001fc8:	0154ac23          	sw	s5,24(s1)
    80001fcc:	bfe1                	j	80001fa4 <wakeup+0x2a>
  }
}
    80001fce:	70e2                	ld	ra,56(sp)
    80001fd0:	7442                	ld	s0,48(sp)
    80001fd2:	74a2                	ld	s1,40(sp)
    80001fd4:	7902                	ld	s2,32(sp)
    80001fd6:	69e2                	ld	s3,24(sp)
    80001fd8:	6a42                	ld	s4,16(sp)
    80001fda:	6aa2                	ld	s5,8(sp)
    80001fdc:	6121                	addi	sp,sp,64
    80001fde:	8082                	ret

0000000080001fe0 <reparent>:
{
    80001fe0:	7179                	addi	sp,sp,-48
    80001fe2:	f406                	sd	ra,40(sp)
    80001fe4:	f022                	sd	s0,32(sp)
    80001fe6:	ec26                	sd	s1,24(sp)
    80001fe8:	e84a                	sd	s2,16(sp)
    80001fea:	e44e                	sd	s3,8(sp)
    80001fec:	e052                	sd	s4,0(sp)
    80001fee:	1800                	addi	s0,sp,48
    80001ff0:	892a                	mv	s2,a0
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    80001ff2:	00010497          	auipc	s1,0x10
    80001ff6:	7e648493          	addi	s1,s1,2022 # 800127d8 <proc>
      pp->parent = initproc;
    80001ffa:	00008a17          	auipc	s4,0x8
    80001ffe:	296a0a13          	addi	s4,s4,662 # 8000a290 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002002:	00016997          	auipc	s3,0x16
    80002006:	1d698993          	addi	s3,s3,470 # 800181d8 <tickslock>
    8000200a:	a029                	j	80002014 <reparent+0x34>
    8000200c:	16848493          	addi	s1,s1,360
    80002010:	01348b63          	beq	s1,s3,80002026 <reparent+0x46>
    if (pp->parent == p) {
    80002014:	7c9c                	ld	a5,56(s1)
    80002016:	ff279be3          	bne	a5,s2,8000200c <reparent+0x2c>
      pp->parent = initproc;
    8000201a:	000a3503          	ld	a0,0(s4)
    8000201e:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    80002020:	f5bff0ef          	jal	80001f7a <wakeup>
    80002024:	b7e5                	j	8000200c <reparent+0x2c>
}
    80002026:	70a2                	ld	ra,40(sp)
    80002028:	7402                	ld	s0,32(sp)
    8000202a:	64e2                	ld	s1,24(sp)
    8000202c:	6942                	ld	s2,16(sp)
    8000202e:	69a2                	ld	s3,8(sp)
    80002030:	6a02                	ld	s4,0(sp)
    80002032:	6145                	addi	sp,sp,48
    80002034:	8082                	ret

0000000080002036 <kexit>:
{
    80002036:	7179                	addi	sp,sp,-48
    80002038:	f406                	sd	ra,40(sp)
    8000203a:	f022                	sd	s0,32(sp)
    8000203c:	ec26                	sd	s1,24(sp)
    8000203e:	e84a                	sd	s2,16(sp)
    80002040:	e44e                	sd	s3,8(sp)
    80002042:	e052                	sd	s4,0(sp)
    80002044:	1800                	addi	s0,sp,48
    80002046:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80002048:	8c3ff0ef          	jal	8000190a <myproc>
    8000204c:	89aa                	mv	s3,a0
  if (p == initproc)
    8000204e:	00008797          	auipc	a5,0x8
    80002052:	2427b783          	ld	a5,578(a5) # 8000a290 <initproc>
    80002056:	0d050493          	addi	s1,a0,208
    8000205a:	15050913          	addi	s2,a0,336
    8000205e:	00a79f63          	bne	a5,a0,8000207c <kexit+0x46>
    panic("init exiting");
    80002062:	00005517          	auipc	a0,0x5
    80002066:	1ae50513          	addi	a0,a0,430 # 80007210 <etext+0x210>
    8000206a:	f86fe0ef          	jal	800007f0 <panic>
      fileclose(f);
    8000206e:	1c2020ef          	jal	80004230 <fileclose>
      p->ofile[fd] = 0;
    80002072:	0004b023          	sd	zero,0(s1)
  for (int fd = 0; fd < NOFILE; fd++) {
    80002076:	04a1                	addi	s1,s1,8
    80002078:	01248563          	beq	s1,s2,80002082 <kexit+0x4c>
    if (p->ofile[fd]) {
    8000207c:	6088                	ld	a0,0(s1)
    8000207e:	f965                	bnez	a0,8000206e <kexit+0x38>
    80002080:	bfdd                	j	80002076 <kexit+0x40>
  begin_op();
    80002082:	503010ef          	jal	80003d84 <begin_op>
  iput(p->cwd);
    80002086:	1509b503          	ld	a0,336(s3)
    8000208a:	432010ef          	jal	800034bc <iput>
  end_op();
    8000208e:	57d010ef          	jal	80003e0a <end_op>
  p->cwd = 0;
    80002092:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    80002096:	00010497          	auipc	s1,0x10
    8000209a:	32a48493          	addi	s1,s1,810 # 800123c0 <wait_lock>
    8000209e:	8526                	mv	a0,s1
    800020a0:	b31fe0ef          	jal	80000bd0 <acquire>
  reparent(p);
    800020a4:	854e                	mv	a0,s3
    800020a6:	f3bff0ef          	jal	80001fe0 <reparent>
  wakeup(p->parent);
    800020aa:	0389b503          	ld	a0,56(s3)
    800020ae:	ecdff0ef          	jal	80001f7a <wakeup>
  acquire(&p->lock);
    800020b2:	854e                	mv	a0,s3
    800020b4:	b1dfe0ef          	jal	80000bd0 <acquire>
  p->xstate = status;
    800020b8:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    800020bc:	4795                	li	a5,5
    800020be:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    800020c2:	8526                	mv	a0,s1
    800020c4:	b99fe0ef          	jal	80000c5c <release>
  sched();
    800020c8:	d61ff0ef          	jal	80001e28 <sched>
  panic("zombie exit");
    800020cc:	00005517          	auipc	a0,0x5
    800020d0:	15450513          	addi	a0,a0,340 # 80007220 <etext+0x220>
    800020d4:	f1cfe0ef          	jal	800007f0 <panic>

00000000800020d8 <kkill>:
int
kkill(int pid)
{
  struct proc *p;

  if (pid == 0)
    800020d8:	c525                	beqz	a0,80002140 <kkill+0x68>
{
    800020da:	7179                	addi	sp,sp,-48
    800020dc:	f406                	sd	ra,40(sp)
    800020de:	f022                	sd	s0,32(sp)
    800020e0:	ec26                	sd	s1,24(sp)
    800020e2:	e84a                	sd	s2,16(sp)
    800020e4:	e44e                	sd	s3,8(sp)
    800020e6:	1800                	addi	s0,sp,48
    800020e8:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    800020ea:	00010497          	auipc	s1,0x10
    800020ee:	6ee48493          	addi	s1,s1,1774 # 800127d8 <proc>
    800020f2:	00016997          	auipc	s3,0x16
    800020f6:	0e698993          	addi	s3,s3,230 # 800181d8 <tickslock>
    acquire(&p->lock);
    800020fa:	8526                	mv	a0,s1
    800020fc:	ad5fe0ef          	jal	80000bd0 <acquire>
    if (p->pid == pid) {
    80002100:	589c                	lw	a5,48(s1)
    80002102:	01278b63          	beq	a5,s2,80002118 <kkill+0x40>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80002106:	8526                	mv	a0,s1
    80002108:	b55fe0ef          	jal	80000c5c <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000210c:	16848493          	addi	s1,s1,360
    80002110:	ff3495e3          	bne	s1,s3,800020fa <kkill+0x22>
  }
  return -1;
    80002114:	557d                	li	a0,-1
    80002116:	a819                	j	8000212c <kkill+0x54>
      p->killed = 1;
    80002118:	4785                	li	a5,1
    8000211a:	d49c                	sw	a5,40(s1)
      if (p->state == SLEEPING) {
    8000211c:	4c98                	lw	a4,24(s1)
    8000211e:	4789                	li	a5,2
    80002120:	00f70d63          	beq	a4,a5,8000213a <kkill+0x62>
      release(&p->lock);
    80002124:	8526                	mv	a0,s1
    80002126:	b37fe0ef          	jal	80000c5c <release>
      return 0;
    8000212a:	4501                	li	a0,0
}
    8000212c:	70a2                	ld	ra,40(sp)
    8000212e:	7402                	ld	s0,32(sp)
    80002130:	64e2                	ld	s1,24(sp)
    80002132:	6942                	ld	s2,16(sp)
    80002134:	69a2                	ld	s3,8(sp)
    80002136:	6145                	addi	sp,sp,48
    80002138:	8082                	ret
        p->state = RUNNABLE;
    8000213a:	478d                	li	a5,3
    8000213c:	cc9c                	sw	a5,24(s1)
    8000213e:	b7dd                	j	80002124 <kkill+0x4c>
    return -1;
    80002140:	557d                	li	a0,-1
}
    80002142:	8082                	ret

0000000080002144 <setkilled>:

void
setkilled(struct proc *p)
{
    80002144:	1101                	addi	sp,sp,-32
    80002146:	ec06                	sd	ra,24(sp)
    80002148:	e822                	sd	s0,16(sp)
    8000214a:	e426                	sd	s1,8(sp)
    8000214c:	1000                	addi	s0,sp,32
    8000214e:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002150:	a81fe0ef          	jal	80000bd0 <acquire>
  p->killed = 1;
    80002154:	4785                	li	a5,1
    80002156:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    80002158:	8526                	mv	a0,s1
    8000215a:	b03fe0ef          	jal	80000c5c <release>
}
    8000215e:	60e2                	ld	ra,24(sp)
    80002160:	6442                	ld	s0,16(sp)
    80002162:	64a2                	ld	s1,8(sp)
    80002164:	6105                	addi	sp,sp,32
    80002166:	8082                	ret

0000000080002168 <killed>:

int
killed(struct proc *p)
{
    80002168:	1101                	addi	sp,sp,-32
    8000216a:	ec06                	sd	ra,24(sp)
    8000216c:	e822                	sd	s0,16(sp)
    8000216e:	e426                	sd	s1,8(sp)
    80002170:	e04a                	sd	s2,0(sp)
    80002172:	1000                	addi	s0,sp,32
    80002174:	84aa                	mv	s1,a0
  int k;

  acquire(&p->lock);
    80002176:	a5bfe0ef          	jal	80000bd0 <acquire>
  k = p->killed;
    8000217a:	0284a903          	lw	s2,40(s1)
  release(&p->lock);
    8000217e:	8526                	mv	a0,s1
    80002180:	addfe0ef          	jal	80000c5c <release>
  return k;
}
    80002184:	854a                	mv	a0,s2
    80002186:	60e2                	ld	ra,24(sp)
    80002188:	6442                	ld	s0,16(sp)
    8000218a:	64a2                	ld	s1,8(sp)
    8000218c:	6902                	ld	s2,0(sp)
    8000218e:	6105                	addi	sp,sp,32
    80002190:	8082                	ret

0000000080002192 <kwait>:
{
    80002192:	715d                	addi	sp,sp,-80
    80002194:	e486                	sd	ra,72(sp)
    80002196:	e0a2                	sd	s0,64(sp)
    80002198:	fc26                	sd	s1,56(sp)
    8000219a:	f84a                	sd	s2,48(sp)
    8000219c:	f44e                	sd	s3,40(sp)
    8000219e:	f052                	sd	s4,32(sp)
    800021a0:	ec56                	sd	s5,24(sp)
    800021a2:	e85a                	sd	s6,16(sp)
    800021a4:	e45e                	sd	s7,8(sp)
    800021a6:	e062                	sd	s8,0(sp)
    800021a8:	0880                	addi	s0,sp,80
    800021aa:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    800021ac:	f5eff0ef          	jal	8000190a <myproc>
    800021b0:	892a                	mv	s2,a0
  acquire(&wait_lock);
    800021b2:	00010517          	auipc	a0,0x10
    800021b6:	20e50513          	addi	a0,a0,526 # 800123c0 <wait_lock>
    800021ba:	a17fe0ef          	jal	80000bd0 <acquire>
    havekids = 0;
    800021be:	4c01                	li	s8,0
        if (pp->state == ZOMBIE) {
    800021c0:	4a15                	li	s4,5
        havekids = 1;
    800021c2:	4a85                	li	s5,1
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    800021c4:	00016997          	auipc	s3,0x16
    800021c8:	01498993          	addi	s3,s3,20 # 800181d8 <tickslock>
    release(&wait_lock);
    800021cc:	00010b97          	auipc	s7,0x10
    800021d0:	1f4b8b93          	addi	s7,s7,500 # 800123c0 <wait_lock>
    800021d4:	a84d                	j	80002286 <kwait+0xf4>
          pid = pp->pid;
    800021d6:	0304a983          	lw	s3,48(s1)
          if (addr != 0 &&
    800021da:	000b0e63          	beqz	s6,800021f6 <kwait+0x64>
              copyout(p->pagetable, p->sz, addr, (char *)&pp->xstate,
    800021de:	4711                	li	a4,4
    800021e0:	02c48693          	addi	a3,s1,44
    800021e4:	865a                	mv	a2,s6
    800021e6:	04893583          	ld	a1,72(s2)
    800021ea:	05093503          	ld	a0,80(s2)
    800021ee:	b52ff0ef          	jal	80001540 <copyout>
          if (addr != 0 &&
    800021f2:	02054d63          	bltz	a0,8000222c <kwait+0x9a>
          pp->parent = 0;
    800021f6:	0204bc23          	sd	zero,56(s1)
          freeproc(pp);
    800021fa:	8526                	mv	a0,s1
    800021fc:	8dbff0ef          	jal	80001ad6 <freeproc>
          release(&pp->lock);
    80002200:	8526                	mv	a0,s1
    80002202:	a5bfe0ef          	jal	80000c5c <release>
          release(&wait_lock);
    80002206:	00010517          	auipc	a0,0x10
    8000220a:	1ba50513          	addi	a0,a0,442 # 800123c0 <wait_lock>
    8000220e:	a4ffe0ef          	jal	80000c5c <release>
}
    80002212:	854e                	mv	a0,s3
    80002214:	60a6                	ld	ra,72(sp)
    80002216:	6406                	ld	s0,64(sp)
    80002218:	74e2                	ld	s1,56(sp)
    8000221a:	7942                	ld	s2,48(sp)
    8000221c:	79a2                	ld	s3,40(sp)
    8000221e:	7a02                	ld	s4,32(sp)
    80002220:	6ae2                	ld	s5,24(sp)
    80002222:	6b42                	ld	s6,16(sp)
    80002224:	6ba2                	ld	s7,8(sp)
    80002226:	6c02                	ld	s8,0(sp)
    80002228:	6161                	addi	sp,sp,80
    8000222a:	8082                	ret
            release(&pp->lock);
    8000222c:	8526                	mv	a0,s1
    8000222e:	a2ffe0ef          	jal	80000c5c <release>
            release(&wait_lock);
    80002232:	00010517          	auipc	a0,0x10
    80002236:	18e50513          	addi	a0,a0,398 # 800123c0 <wait_lock>
    8000223a:	a23fe0ef          	jal	80000c5c <release>
            return -1;
    8000223e:	59fd                	li	s3,-1
    80002240:	bfc9                	j	80002212 <kwait+0x80>
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002242:	16848493          	addi	s1,s1,360
    80002246:	03348063          	beq	s1,s3,80002266 <kwait+0xd4>
      if (pp->parent == p) {
    8000224a:	7c9c                	ld	a5,56(s1)
    8000224c:	ff279be3          	bne	a5,s2,80002242 <kwait+0xb0>
        acquire(&pp->lock);
    80002250:	8526                	mv	a0,s1
    80002252:	97ffe0ef          	jal	80000bd0 <acquire>
        if (pp->state == ZOMBIE) {
    80002256:	4c9c                	lw	a5,24(s1)
    80002258:	f7478fe3          	beq	a5,s4,800021d6 <kwait+0x44>
        release(&pp->lock);
    8000225c:	8526                	mv	a0,s1
    8000225e:	9fffe0ef          	jal	80000c5c <release>
        havekids = 1;
    80002262:	8756                	mv	a4,s5
    80002264:	bff9                	j	80002242 <kwait+0xb0>
    if (!havekids || killed(p)) {
    80002266:	c715                	beqz	a4,80002292 <kwait+0x100>
    80002268:	854a                	mv	a0,s2
    8000226a:	effff0ef          	jal	80002168 <killed>
    8000226e:	e115                	bnez	a0,80002292 <kwait+0x100>
    sleep_prepare(p); //DOC: wait-sleep
    80002270:	854a                	mv	a0,s2
    80002272:	c9dff0ef          	jal	80001f0e <sleep_prepare>
    release(&wait_lock);
    80002276:	855e                	mv	a0,s7
    80002278:	9e5fe0ef          	jal	80000c5c <release>
    sleep();
    8000227c:	ccfff0ef          	jal	80001f4a <sleep>
    acquire(&wait_lock);
    80002280:	855e                	mv	a0,s7
    80002282:	94ffe0ef          	jal	80000bd0 <acquire>
    havekids = 0;
    80002286:	8762                	mv	a4,s8
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002288:	00010497          	auipc	s1,0x10
    8000228c:	55048493          	addi	s1,s1,1360 # 800127d8 <proc>
    80002290:	bf6d                	j	8000224a <kwait+0xb8>
      release(&wait_lock);
    80002292:	00010517          	auipc	a0,0x10
    80002296:	12e50513          	addi	a0,a0,302 # 800123c0 <wait_lock>
    8000229a:	9c3fe0ef          	jal	80000c5c <release>
      return -1;
    8000229e:	59fd                	li	s3,-1
    800022a0:	bf8d                	j	80002212 <kwait+0x80>

00000000800022a2 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    800022a2:	7179                	addi	sp,sp,-48
    800022a4:	f406                	sd	ra,40(sp)
    800022a6:	f022                	sd	s0,32(sp)
    800022a8:	ec26                	sd	s1,24(sp)
    800022aa:	e84a                	sd	s2,16(sp)
    800022ac:	e44e                	sd	s3,8(sp)
    800022ae:	e052                	sd	s4,0(sp)
    800022b0:	1800                	addi	s0,sp,48
    800022b2:	84aa                	mv	s1,a0
    800022b4:	892e                	mv	s2,a1
    800022b6:	89b2                	mv	s3,a2
    800022b8:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800022ba:	e50ff0ef          	jal	8000190a <myproc>
  if (user_dst) {
    800022be:	c085                	beqz	s1,800022de <either_copyout+0x3c>
    return copyout(p->pagetable, p->sz, dst, src, len);
    800022c0:	8752                	mv	a4,s4
    800022c2:	86ce                	mv	a3,s3
    800022c4:	864a                	mv	a2,s2
    800022c6:	652c                	ld	a1,72(a0)
    800022c8:	6928                	ld	a0,80(a0)
    800022ca:	a76ff0ef          	jal	80001540 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    800022ce:	70a2                	ld	ra,40(sp)
    800022d0:	7402                	ld	s0,32(sp)
    800022d2:	64e2                	ld	s1,24(sp)
    800022d4:	6942                	ld	s2,16(sp)
    800022d6:	69a2                	ld	s3,8(sp)
    800022d8:	6a02                	ld	s4,0(sp)
    800022da:	6145                	addi	sp,sp,48
    800022dc:	8082                	ret
    memmove((char *)dst, src, len);
    800022de:	000a061b          	sext.w	a2,s4
    800022e2:	85ce                	mv	a1,s3
    800022e4:	854a                	mv	a0,s2
    800022e6:	a2ffe0ef          	jal	80000d14 <memmove>
    return 0;
    800022ea:	8526                	mv	a0,s1
    800022ec:	b7cd                	j	800022ce <either_copyout+0x2c>

00000000800022ee <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    800022ee:	7179                	addi	sp,sp,-48
    800022f0:	f406                	sd	ra,40(sp)
    800022f2:	f022                	sd	s0,32(sp)
    800022f4:	ec26                	sd	s1,24(sp)
    800022f6:	e84a                	sd	s2,16(sp)
    800022f8:	e44e                	sd	s3,8(sp)
    800022fa:	e052                	sd	s4,0(sp)
    800022fc:	1800                	addi	s0,sp,48
    800022fe:	892a                	mv	s2,a0
    80002300:	84ae                	mv	s1,a1
    80002302:	89b2                	mv	s3,a2
    80002304:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    80002306:	e04ff0ef          	jal	8000190a <myproc>
  if (user_src) {
    8000230a:	c085                	beqz	s1,8000232a <either_copyin+0x3c>
    return copyin(p->pagetable, p->sz, dst, src, len);
    8000230c:	8752                	mv	a4,s4
    8000230e:	86ce                	mv	a3,s3
    80002310:	864a                	mv	a2,s2
    80002312:	652c                	ld	a1,72(a0)
    80002314:	6928                	ld	a0,80(a0)
    80002316:	b16ff0ef          	jal	8000162c <copyin>
  } else {
    memmove(dst, (char *)src, len);
    return 0;
  }
}
    8000231a:	70a2                	ld	ra,40(sp)
    8000231c:	7402                	ld	s0,32(sp)
    8000231e:	64e2                	ld	s1,24(sp)
    80002320:	6942                	ld	s2,16(sp)
    80002322:	69a2                	ld	s3,8(sp)
    80002324:	6a02                	ld	s4,0(sp)
    80002326:	6145                	addi	sp,sp,48
    80002328:	8082                	ret
    memmove(dst, (char *)src, len);
    8000232a:	000a061b          	sext.w	a2,s4
    8000232e:	85ce                	mv	a1,s3
    80002330:	854a                	mv	a0,s2
    80002332:	9e3fe0ef          	jal	80000d14 <memmove>
    return 0;
    80002336:	8526                	mv	a0,s1
    80002338:	b7cd                	j	8000231a <either_copyin+0x2c>

000000008000233a <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    8000233a:	715d                	addi	sp,sp,-80
    8000233c:	e486                	sd	ra,72(sp)
    8000233e:	e0a2                	sd	s0,64(sp)
    80002340:	fc26                	sd	s1,56(sp)
    80002342:	f84a                	sd	s2,48(sp)
    80002344:	f44e                	sd	s3,40(sp)
    80002346:	f052                	sd	s4,32(sp)
    80002348:	ec56                	sd	s5,24(sp)
    8000234a:	e85a                	sd	s6,16(sp)
    8000234c:	e45e                	sd	s7,8(sp)
    8000234e:	0880                	addi	s0,sp,80
    // clang-format on
  };
  struct proc *p;
  char *state;

  printk("\n");
    80002350:	00005517          	auipc	a0,0x5
    80002354:	d3850513          	addi	a0,a0,-712 # 80007088 <etext+0x88>
    80002358:	9b2fe0ef          	jal	8000050a <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000235c:	00010497          	auipc	s1,0x10
    80002360:	5d448493          	addi	s1,s1,1492 # 80012930 <proc+0x158>
    80002364:	00016917          	auipc	s2,0x16
    80002368:	fcc90913          	addi	s2,s2,-52 # 80018330 <bcache+0x128>
    if (p->state == UNUSED)
      continue;
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000236c:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    8000236e:	00005997          	auipc	s3,0x5
    80002372:	ec298993          	addi	s3,s3,-318 # 80007230 <etext+0x230>
    printk("%d %s %s", p->pid, state, p->name);
    80002376:	00005a97          	auipc	s5,0x5
    8000237a:	ec2a8a93          	addi	s5,s5,-318 # 80007238 <etext+0x238>
    printk("\n");
    8000237e:	00005a17          	auipc	s4,0x5
    80002382:	d0aa0a13          	addi	s4,s4,-758 # 80007088 <etext+0x88>
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002386:	00005b97          	auipc	s7,0x5
    8000238a:	3d2b8b93          	addi	s7,s7,978 # 80007758 <states.0>
    8000238e:	a829                	j	800023a8 <procdump+0x6e>
    printk("%d %s %s", p->pid, state, p->name);
    80002390:	ed86a583          	lw	a1,-296(a3)
    80002394:	8556                	mv	a0,s5
    80002396:	974fe0ef          	jal	8000050a <printk>
    printk("\n");
    8000239a:	8552                	mv	a0,s4
    8000239c:	96efe0ef          	jal	8000050a <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    800023a0:	16848493          	addi	s1,s1,360
    800023a4:	03248263          	beq	s1,s2,800023c8 <procdump+0x8e>
    if (p->state == UNUSED)
    800023a8:	86a6                	mv	a3,s1
    800023aa:	ec04a783          	lw	a5,-320(s1)
    800023ae:	dbed                	beqz	a5,800023a0 <procdump+0x66>
      state = "???";
    800023b0:	864e                	mv	a2,s3
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800023b2:	fcfb6fe3          	bltu	s6,a5,80002390 <procdump+0x56>
    800023b6:	02079713          	slli	a4,a5,0x20
    800023ba:	01d75793          	srli	a5,a4,0x1d
    800023be:	97de                	add	a5,a5,s7
    800023c0:	6390                	ld	a2,0(a5)
    800023c2:	f679                	bnez	a2,80002390 <procdump+0x56>
      state = "???";
    800023c4:	864e                	mv	a2,s3
    800023c6:	b7e9                	j	80002390 <procdump+0x56>
  }
}
    800023c8:	60a6                	ld	ra,72(sp)
    800023ca:	6406                	ld	s0,64(sp)
    800023cc:	74e2                	ld	s1,56(sp)
    800023ce:	7942                	ld	s2,48(sp)
    800023d0:	79a2                	ld	s3,40(sp)
    800023d2:	7a02                	ld	s4,32(sp)
    800023d4:	6ae2                	ld	s5,24(sp)
    800023d6:	6b42                	ld	s6,16(sp)
    800023d8:	6ba2                	ld	s7,8(sp)
    800023da:	6161                	addi	sp,sp,80
    800023dc:	8082                	ret

00000000800023de <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    800023de:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    800023e2:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    800023e6:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    800023e8:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    800023ea:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    800023ee:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    800023f2:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    800023f6:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    800023fa:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    800023fe:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    80002402:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    80002406:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    8000240a:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    8000240e:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    80002412:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    80002416:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    8000241a:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    8000241c:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    8000241e:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    80002422:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    80002426:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    8000242a:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    8000242e:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    80002432:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    80002436:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    8000243a:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    8000243e:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    80002442:	0685bd83          	ld	s11,104(a1)
        
        ret
    80002446:	8082                	ret

0000000080002448 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    80002448:	1141                	addi	sp,sp,-16
    8000244a:	e406                	sd	ra,8(sp)
    8000244c:	e022                	sd	s0,0(sp)
    8000244e:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    80002450:	00005597          	auipc	a1,0x5
    80002454:	e2858593          	addi	a1,a1,-472 # 80007278 <etext+0x278>
    80002458:	00016517          	auipc	a0,0x16
    8000245c:	d8050513          	addi	a0,a0,-640 # 800181d8 <tickslock>
    80002460:	efafe0ef          	jal	80000b5a <initlock>
}
    80002464:	60a2                	ld	ra,8(sp)
    80002466:	6402                	ld	s0,0(sp)
    80002468:	0141                	addi	sp,sp,16
    8000246a:	8082                	ret

000000008000246c <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    8000246c:	1141                	addi	sp,sp,-16
    8000246e:	e422                	sd	s0,8(sp)
    80002470:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002472:	00003797          	auipc	a5,0x3
    80002476:	1fe78793          	addi	a5,a5,510 # 80005670 <kernelvec>
    8000247a:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    8000247e:	6422                	ld	s0,8(sp)
    80002480:	0141                	addi	sp,sp,16
    80002482:	8082                	ret

0000000080002484 <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    80002484:	1141                	addi	sp,sp,-16
    80002486:	e406                	sd	ra,8(sp)
    80002488:	e022                	sd	s0,0(sp)
    8000248a:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    8000248c:	c7eff0ef          	jal	8000190a <myproc>
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80002490:	10017073          	csrci	sstatus,2
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80002494:	04000737          	lui	a4,0x4000
    80002498:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    8000249a:	0732                	slli	a4,a4,0xc
    8000249c:	00004797          	auipc	a5,0x4
    800024a0:	b6478793          	addi	a5,a5,-1180 # 80006000 <_trampoline>
    800024a4:	00004697          	auipc	a3,0x4
    800024a8:	b5c68693          	addi	a3,a3,-1188 # 80006000 <_trampoline>
    800024ac:	8f95                	sub	a5,a5,a3
    800024ae:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r"(x));
    800024b0:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    800024b4:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r"(x));
    800024b6:	18002773          	csrr	a4,satp
    800024ba:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    800024bc:	6d38                	ld	a4,88(a0)
    800024be:	613c                	ld	a5,64(a0)
    800024c0:	6685                	lui	a3,0x1
    800024c2:	97b6                	add	a5,a5,a3
    800024c4:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    800024c6:	6d3c                	ld	a5,88(a0)
    800024c8:	00000717          	auipc	a4,0x0
    800024cc:	0f870713          	addi	a4,a4,248 # 800025c0 <usertrap>
    800024d0:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    800024d2:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r"(x));
    800024d4:	8712                	mv	a4,tp
    800024d6:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800024d8:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.

  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    800024dc:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    800024e0:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r"(x));
    800024e4:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    800024e8:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r"(x));
    800024ea:	6f9c                	ld	a5,24(a5)
    800024ec:	14179073          	csrw	sepc,a5
}
    800024f0:	60a2                	ld	ra,8(sp)
    800024f2:	6402                	ld	s0,0(sp)
    800024f4:	0141                	addi	sp,sp,16
    800024f6:	8082                	ret

00000000800024f8 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    800024f8:	1101                	addi	sp,sp,-32
    800024fa:	ec06                	sd	ra,24(sp)
    800024fc:	e822                	sd	s0,16(sp)
    800024fe:	1000                	addi	s0,sp,32
  if (cpuid() == 0) {
    80002500:	bdeff0ef          	jal	800018de <cpuid>
    80002504:	cd11                	beqz	a0,80002520 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r"(x));
    80002506:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    8000250a:	000f4737          	lui	a4,0xf4
    8000250e:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80002512:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    80002514:	14d79073          	csrw	stimecmp,a5
}
    80002518:	60e2                	ld	ra,24(sp)
    8000251a:	6442                	ld	s0,16(sp)
    8000251c:	6105                	addi	sp,sp,32
    8000251e:	8082                	ret
    80002520:	e426                	sd	s1,8(sp)
    acquire(&tickslock);
    80002522:	00016497          	auipc	s1,0x16
    80002526:	cb648493          	addi	s1,s1,-842 # 800181d8 <tickslock>
    8000252a:	8526                	mv	a0,s1
    8000252c:	ea4fe0ef          	jal	80000bd0 <acquire>
    ticks++;
    80002530:	00008517          	auipc	a0,0x8
    80002534:	d6850513          	addi	a0,a0,-664 # 8000a298 <ticks>
    80002538:	411c                	lw	a5,0(a0)
    8000253a:	2785                	addiw	a5,a5,1
    8000253c:	c11c                	sw	a5,0(a0)
    wakeup(&ticks);
    8000253e:	a3dff0ef          	jal	80001f7a <wakeup>
    release(&tickslock);
    80002542:	8526                	mv	a0,s1
    80002544:	f18fe0ef          	jal	80000c5c <release>
    80002548:	64a2                	ld	s1,8(sp)
    8000254a:	bf75                	j	80002506 <clockintr+0xe>

000000008000254c <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    8000254c:	1101                	addi	sp,sp,-32
    8000254e:	ec06                	sd	ra,24(sp)
    80002550:	e822                	sd	s0,16(sp)
    80002552:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r"(x));
    80002554:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if (scause == 0x8000000000000009L) {
    80002558:	57fd                	li	a5,-1
    8000255a:	17fe                	slli	a5,a5,0x3f
    8000255c:	07a5                	addi	a5,a5,9
    8000255e:	00f70c63          	beq	a4,a5,80002576 <devintr+0x2a>
    // now allowed to interrupt again.
    if (irq)
      plic_complete(irq);

    return 1;
  } else if (scause == 0x8000000000000005L) {
    80002562:	57fd                	li	a5,-1
    80002564:	17fe                	slli	a5,a5,0x3f
    80002566:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    80002568:	4501                	li	a0,0
  } else if (scause == 0x8000000000000005L) {
    8000256a:	04f70763          	beq	a4,a5,800025b8 <devintr+0x6c>
  }
}
    8000256e:	60e2                	ld	ra,24(sp)
    80002570:	6442                	ld	s0,16(sp)
    80002572:	6105                	addi	sp,sp,32
    80002574:	8082                	ret
    80002576:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    80002578:	1a6030ef          	jal	8000571e <plic_claim>
    8000257c:	84aa                	mv	s1,a0
    if (irq == UART0_IRQ) {
    8000257e:	47a9                	li	a5,10
    80002580:	00f50963          	beq	a0,a5,80002592 <devintr+0x46>
    } else if (irq == VIRTIO0_IRQ) {
    80002584:	4785                	li	a5,1
    80002586:	00f50963          	beq	a0,a5,80002598 <devintr+0x4c>
    return 1;
    8000258a:	4505                	li	a0,1
    } else if (irq) {
    8000258c:	e889                	bnez	s1,8000259e <devintr+0x52>
    8000258e:	64a2                	ld	s1,8(sp)
    80002590:	bff9                	j	8000256e <devintr+0x22>
      uartintr();
    80002592:	c1afe0ef          	jal	800009ac <uartintr>
    if (irq)
    80002596:	a819                	j	800025ac <devintr+0x60>
      virtio_disk_intr();
    80002598:	670030ef          	jal	80005c08 <virtio_disk_intr>
    if (irq)
    8000259c:	a801                	j	800025ac <devintr+0x60>
      printk("unexpected interrupt irq=%d\n", irq);
    8000259e:	85a6                	mv	a1,s1
    800025a0:	00005517          	auipc	a0,0x5
    800025a4:	ce050513          	addi	a0,a0,-800 # 80007280 <etext+0x280>
    800025a8:	f63fd0ef          	jal	8000050a <printk>
      plic_complete(irq);
    800025ac:	8526                	mv	a0,s1
    800025ae:	192030ef          	jal	80005740 <plic_complete>
    return 1;
    800025b2:	4505                	li	a0,1
    800025b4:	64a2                	ld	s1,8(sp)
    800025b6:	bf65                	j	8000256e <devintr+0x22>
    clockintr();
    800025b8:	f41ff0ef          	jal	800024f8 <clockintr>
    return 2;
    800025bc:	4509                	li	a0,2
    800025be:	bf45                	j	8000256e <devintr+0x22>

00000000800025c0 <usertrap>:
{
    800025c0:	1101                	addi	sp,sp,-32
    800025c2:	ec06                	sd	ra,24(sp)
    800025c4:	e822                	sd	s0,16(sp)
    800025c6:	e426                	sd	s1,8(sp)
    800025c8:	e04a                	sd	s2,0(sp)
    800025ca:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800025cc:	100027f3          	csrr	a5,sstatus
  if ((r_sstatus() & SSTATUS_SPP) != 0)
    800025d0:	1007f793          	andi	a5,a5,256
    800025d4:	eba5                	bnez	a5,80002644 <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r"(x));
    800025d6:	00003797          	auipc	a5,0x3
    800025da:	09a78793          	addi	a5,a5,154 # 80005670 <kernelvec>
    800025de:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    800025e2:	b28ff0ef          	jal	8000190a <myproc>
    800025e6:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    800025e8:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r"(x));
    800025ea:	14102773          	csrr	a4,sepc
    800025ee:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r"(x));
    800025f0:	14202773          	csrr	a4,scause
  if (r_scause() == 8) {
    800025f4:	47a1                	li	a5,8
    800025f6:	04f70d63          	beq	a4,a5,80002650 <usertrap+0x90>
  } else if ((which_dev = devintr()) != 0) {
    800025fa:	f53ff0ef          	jal	8000254c <devintr>
    800025fe:	892a                	mv	s2,a0
    80002600:	e54d                	bnez	a0,800026aa <usertrap+0xea>
    80002602:	14202773          	csrr	a4,scause
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    80002606:	47bd                	li	a5,15
    80002608:	08f70463          	beq	a4,a5,80002690 <usertrap+0xd0>
    8000260c:	14202773          	csrr	a4,scause
    80002610:	47b5                	li	a5,13
    80002612:	06f70f63          	beq	a4,a5,80002690 <usertrap+0xd0>
    80002616:	142025f3          	csrr	a1,scause
    printk("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    8000261a:	5890                	lw	a2,48(s1)
    8000261c:	00005517          	auipc	a0,0x5
    80002620:	ca450513          	addi	a0,a0,-860 # 800072c0 <etext+0x2c0>
    80002624:	ee7fd0ef          	jal	8000050a <printk>
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002628:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    8000262c:	14302673          	csrr	a2,stval
    printk("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    80002630:	00005517          	auipc	a0,0x5
    80002634:	cc050513          	addi	a0,a0,-832 # 800072f0 <etext+0x2f0>
    80002638:	ed3fd0ef          	jal	8000050a <printk>
    setkilled(p);
    8000263c:	8526                	mv	a0,s1
    8000263e:	b07ff0ef          	jal	80002144 <setkilled>
    80002642:	a015                	j	80002666 <usertrap+0xa6>
    panic("usertrap: not from user mode");
    80002644:	00005517          	auipc	a0,0x5
    80002648:	c5c50513          	addi	a0,a0,-932 # 800072a0 <etext+0x2a0>
    8000264c:	9a4fe0ef          	jal	800007f0 <panic>
    if (killed(p))
    80002650:	b19ff0ef          	jal	80002168 <killed>
    80002654:	e915                	bnez	a0,80002688 <usertrap+0xc8>
    p->trapframe->epc += 4;
    80002656:	6cb8                	ld	a4,88(s1)
    80002658:	6f1c                	ld	a5,24(a4)
    8000265a:	0791                	addi	a5,a5,4
    8000265c:	ef1c                	sd	a5,24(a4)
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    8000265e:	10016073          	csrsi	sstatus,2
    syscall();
    80002662:	24a000ef          	jal	800028ac <syscall>
  if (killed(p))
    80002666:	8526                	mv	a0,s1
    80002668:	b01ff0ef          	jal	80002168 <killed>
    8000266c:	e521                	bnez	a0,800026b4 <usertrap+0xf4>
  prepare_return();
    8000266e:	e17ff0ef          	jal	80002484 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80002672:	68a8                	ld	a0,80(s1)
    80002674:	8131                	srli	a0,a0,0xc
    80002676:	57fd                	li	a5,-1
    80002678:	17fe                	slli	a5,a5,0x3f
    8000267a:	8d5d                	or	a0,a0,a5
}
    8000267c:	60e2                	ld	ra,24(sp)
    8000267e:	6442                	ld	s0,16(sp)
    80002680:	64a2                	ld	s1,8(sp)
    80002682:	6902                	ld	s2,0(sp)
    80002684:	6105                	addi	sp,sp,32
    80002686:	8082                	ret
      kexit(-1);
    80002688:	557d                	li	a0,-1
    8000268a:	9adff0ef          	jal	80002036 <kexit>
    8000268e:	b7e1                	j	80002656 <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r"(x));
    80002690:	14302673          	csrr	a2,stval
  asm volatile("csrr %0, scause" : "=r"(x));
    80002694:	142026f3          	csrr	a3,scause
             vmfault(p->pagetable, p->sz, r_stval(),
    80002698:	16cd                	addi	a3,a3,-13 # ff3 <_entry-0x7ffff00d>
    8000269a:	0016b693          	seqz	a3,a3
    8000269e:	64ac                	ld	a1,72(s1)
    800026a0:	68a8                	ld	a0,80(s1)
    800026a2:	e23fe0ef          	jal	800014c4 <vmfault>
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    800026a6:	f161                	bnez	a0,80002666 <usertrap+0xa6>
    800026a8:	b7bd                	j	80002616 <usertrap+0x56>
  if (killed(p))
    800026aa:	8526                	mv	a0,s1
    800026ac:	abdff0ef          	jal	80002168 <killed>
    800026b0:	c511                	beqz	a0,800026bc <usertrap+0xfc>
    800026b2:	a011                	j	800026b6 <usertrap+0xf6>
    800026b4:	4901                	li	s2,0
    kexit(-1);
    800026b6:	557d                	li	a0,-1
    800026b8:	97fff0ef          	jal	80002036 <kexit>
  if (which_dev == 2)
    800026bc:	4789                	li	a5,2
    800026be:	faf918e3          	bne	s2,a5,8000266e <usertrap+0xae>
    yield();
    800026c2:	821ff0ef          	jal	80001ee2 <yield>
    800026c6:	b765                	j	8000266e <usertrap+0xae>

00000000800026c8 <kerneltrap>:
{
    800026c8:	7179                	addi	sp,sp,-48
    800026ca:	f406                	sd	ra,40(sp)
    800026cc:	f022                	sd	s0,32(sp)
    800026ce:	ec26                	sd	s1,24(sp)
    800026d0:	e84a                	sd	s2,16(sp)
    800026d2:	e44e                	sd	s3,8(sp)
    800026d4:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r"(x));
    800026d6:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800026da:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r"(x));
    800026de:	142029f3          	csrr	s3,scause
  if ((sstatus & SSTATUS_SPP) == 0)
    800026e2:	1004f793          	andi	a5,s1,256
    800026e6:	c795                	beqz	a5,80002712 <kerneltrap+0x4a>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800026e8:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800026ec:	8b89                	andi	a5,a5,2
  if (intr_get() != 0)
    800026ee:	eb85                	bnez	a5,8000271e <kerneltrap+0x56>
  if ((which_dev = devintr()) == 0) {
    800026f0:	e5dff0ef          	jal	8000254c <devintr>
    800026f4:	c91d                	beqz	a0,8000272a <kerneltrap+0x62>
  if (which_dev == 2 && myproc() != 0)
    800026f6:	4789                	li	a5,2
    800026f8:	04f50a63          	beq	a0,a5,8000274c <kerneltrap+0x84>
  asm volatile("csrw sepc, %0" : : "r"(x));
    800026fc:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r"(x));
    80002700:	10049073          	csrw	sstatus,s1
}
    80002704:	70a2                	ld	ra,40(sp)
    80002706:	7402                	ld	s0,32(sp)
    80002708:	64e2                	ld	s1,24(sp)
    8000270a:	6942                	ld	s2,16(sp)
    8000270c:	69a2                	ld	s3,8(sp)
    8000270e:	6145                	addi	sp,sp,48
    80002710:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80002712:	00005517          	auipc	a0,0x5
    80002716:	c0650513          	addi	a0,a0,-1018 # 80007318 <etext+0x318>
    8000271a:	8d6fe0ef          	jal	800007f0 <panic>
    panic("kerneltrap: interrupts enabled");
    8000271e:	00005517          	auipc	a0,0x5
    80002722:	c2250513          	addi	a0,a0,-990 # 80007340 <etext+0x340>
    80002726:	8cafe0ef          	jal	800007f0 <panic>
  asm volatile("csrr %0, sepc" : "=r"(x));
    8000272a:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    8000272e:	143026f3          	csrr	a3,stval
    printk("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(),
    80002732:	85ce                	mv	a1,s3
    80002734:	00005517          	auipc	a0,0x5
    80002738:	c2c50513          	addi	a0,a0,-980 # 80007360 <etext+0x360>
    8000273c:	dcffd0ef          	jal	8000050a <printk>
    panic("kerneltrap");
    80002740:	00005517          	auipc	a0,0x5
    80002744:	c4850513          	addi	a0,a0,-952 # 80007388 <etext+0x388>
    80002748:	8a8fe0ef          	jal	800007f0 <panic>
  if (which_dev == 2 && myproc() != 0)
    8000274c:	9beff0ef          	jal	8000190a <myproc>
    80002750:	d555                	beqz	a0,800026fc <kerneltrap+0x34>
    yield();
    80002752:	f90ff0ef          	jal	80001ee2 <yield>
    80002756:	b75d                	j	800026fc <kerneltrap+0x34>

0000000080002758 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002758:	1101                	addi	sp,sp,-32
    8000275a:	ec06                	sd	ra,24(sp)
    8000275c:	e822                	sd	s0,16(sp)
    8000275e:	e426                	sd	s1,8(sp)
    80002760:	1000                	addi	s0,sp,32
    80002762:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002764:	9a6ff0ef          	jal	8000190a <myproc>
  switch (n) {
    80002768:	4795                	li	a5,5
    8000276a:	0497e163          	bltu	a5,s1,800027ac <argraw+0x54>
    8000276e:	048a                	slli	s1,s1,0x2
    80002770:	00005717          	auipc	a4,0x5
    80002774:	01870713          	addi	a4,a4,24 # 80007788 <states.0+0x30>
    80002778:	94ba                	add	s1,s1,a4
    8000277a:	409c                	lw	a5,0(s1)
    8000277c:	97ba                	add	a5,a5,a4
    8000277e:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002780:	6d3c                	ld	a5,88(a0)
    80002782:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002784:	60e2                	ld	ra,24(sp)
    80002786:	6442                	ld	s0,16(sp)
    80002788:	64a2                	ld	s1,8(sp)
    8000278a:	6105                	addi	sp,sp,32
    8000278c:	8082                	ret
    return p->trapframe->a1;
    8000278e:	6d3c                	ld	a5,88(a0)
    80002790:	7fa8                	ld	a0,120(a5)
    80002792:	bfcd                	j	80002784 <argraw+0x2c>
    return p->trapframe->a2;
    80002794:	6d3c                	ld	a5,88(a0)
    80002796:	63c8                	ld	a0,128(a5)
    80002798:	b7f5                	j	80002784 <argraw+0x2c>
    return p->trapframe->a3;
    8000279a:	6d3c                	ld	a5,88(a0)
    8000279c:	67c8                	ld	a0,136(a5)
    8000279e:	b7dd                	j	80002784 <argraw+0x2c>
    return p->trapframe->a4;
    800027a0:	6d3c                	ld	a5,88(a0)
    800027a2:	6bc8                	ld	a0,144(a5)
    800027a4:	b7c5                	j	80002784 <argraw+0x2c>
    return p->trapframe->a5;
    800027a6:	6d3c                	ld	a5,88(a0)
    800027a8:	6fc8                	ld	a0,152(a5)
    800027aa:	bfe9                	j	80002784 <argraw+0x2c>
  panic("argraw");
    800027ac:	00005517          	auipc	a0,0x5
    800027b0:	bec50513          	addi	a0,a0,-1044 # 80007398 <etext+0x398>
    800027b4:	83cfe0ef          	jal	800007f0 <panic>

00000000800027b8 <fetchaddr>:
{
    800027b8:	1101                	addi	sp,sp,-32
    800027ba:	ec06                	sd	ra,24(sp)
    800027bc:	e822                	sd	s0,16(sp)
    800027be:	e426                	sd	s1,8(sp)
    800027c0:	e04a                	sd	s2,0(sp)
    800027c2:	1000                	addi	s0,sp,32
    800027c4:	84aa                	mv	s1,a0
    800027c6:	892e                	mv	s2,a1
  struct proc *p = myproc();
    800027c8:	942ff0ef          	jal	8000190a <myproc>
  if (addr >= p->sz ||
    800027cc:	652c                	ld	a1,72(a0)
    800027ce:	02b4f663          	bgeu	s1,a1,800027fa <fetchaddr+0x42>
      addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    800027d2:	00848793          	addi	a5,s1,8
  if (addr >= p->sz ||
    800027d6:	02f5e463          	bltu	a1,a5,800027fe <fetchaddr+0x46>
  if (copyin(p->pagetable, p->sz, (char *)ip, addr, sizeof(*ip)) != 0)
    800027da:	4721                	li	a4,8
    800027dc:	86a6                	mv	a3,s1
    800027de:	864a                	mv	a2,s2
    800027e0:	6928                	ld	a0,80(a0)
    800027e2:	e4bfe0ef          	jal	8000162c <copyin>
    800027e6:	00a03533          	snez	a0,a0
    800027ea:	40a00533          	neg	a0,a0
}
    800027ee:	60e2                	ld	ra,24(sp)
    800027f0:	6442                	ld	s0,16(sp)
    800027f2:	64a2                	ld	s1,8(sp)
    800027f4:	6902                	ld	s2,0(sp)
    800027f6:	6105                	addi	sp,sp,32
    800027f8:	8082                	ret
    return -1;
    800027fa:	557d                	li	a0,-1
    800027fc:	bfcd                	j	800027ee <fetchaddr+0x36>
    800027fe:	557d                	li	a0,-1
    80002800:	b7fd                	j	800027ee <fetchaddr+0x36>

0000000080002802 <fetchstr>:
{
    80002802:	7179                	addi	sp,sp,-48
    80002804:	f406                	sd	ra,40(sp)
    80002806:	f022                	sd	s0,32(sp)
    80002808:	ec26                	sd	s1,24(sp)
    8000280a:	e84a                	sd	s2,16(sp)
    8000280c:	e44e                	sd	s3,8(sp)
    8000280e:	1800                	addi	s0,sp,48
    80002810:	892a                	mv	s2,a0
    80002812:	84ae                	mv	s1,a1
    80002814:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    80002816:	8f4ff0ef          	jal	8000190a <myproc>
  if (copyinstr(p->pagetable, p->sz, buf, addr, max) < 0)
    8000281a:	874e                	mv	a4,s3
    8000281c:	86ca                	mv	a3,s2
    8000281e:	8626                	mv	a2,s1
    80002820:	652c                	ld	a1,72(a0)
    80002822:	6928                	ld	a0,80(a0)
    80002824:	e9ffe0ef          	jal	800016c2 <copyinstr>
    80002828:	00054c63          	bltz	a0,80002840 <fetchstr+0x3e>
  return strlen(buf);
    8000282c:	8526                	mv	a0,s1
    8000282e:	dfafe0ef          	jal	80000e28 <strlen>
}
    80002832:	70a2                	ld	ra,40(sp)
    80002834:	7402                	ld	s0,32(sp)
    80002836:	64e2                	ld	s1,24(sp)
    80002838:	6942                	ld	s2,16(sp)
    8000283a:	69a2                	ld	s3,8(sp)
    8000283c:	6145                	addi	sp,sp,48
    8000283e:	8082                	ret
    return -1;
    80002840:	557d                	li	a0,-1
    80002842:	bfc5                	j	80002832 <fetchstr+0x30>

0000000080002844 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002844:	1101                	addi	sp,sp,-32
    80002846:	ec06                	sd	ra,24(sp)
    80002848:	e822                	sd	s0,16(sp)
    8000284a:	e426                	sd	s1,8(sp)
    8000284c:	1000                	addi	s0,sp,32
    8000284e:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002850:	f09ff0ef          	jal	80002758 <argraw>
    80002854:	c088                	sw	a0,0(s1)
}
    80002856:	60e2                	ld	ra,24(sp)
    80002858:	6442                	ld	s0,16(sp)
    8000285a:	64a2                	ld	s1,8(sp)
    8000285c:	6105                	addi	sp,sp,32
    8000285e:	8082                	ret

0000000080002860 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002860:	1101                	addi	sp,sp,-32
    80002862:	ec06                	sd	ra,24(sp)
    80002864:	e822                	sd	s0,16(sp)
    80002866:	e426                	sd	s1,8(sp)
    80002868:	1000                	addi	s0,sp,32
    8000286a:	84ae                	mv	s1,a1
  *ip = argraw(n);
    8000286c:	eedff0ef          	jal	80002758 <argraw>
    80002870:	e088                	sd	a0,0(s1)
}
    80002872:	60e2                	ld	ra,24(sp)
    80002874:	6442                	ld	s0,16(sp)
    80002876:	64a2                	ld	s1,8(sp)
    80002878:	6105                	addi	sp,sp,32
    8000287a:	8082                	ret

000000008000287c <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (not including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    8000287c:	7179                	addi	sp,sp,-48
    8000287e:	f406                	sd	ra,40(sp)
    80002880:	f022                	sd	s0,32(sp)
    80002882:	ec26                	sd	s1,24(sp)
    80002884:	e84a                	sd	s2,16(sp)
    80002886:	1800                	addi	s0,sp,48
    80002888:	84ae                	mv	s1,a1
    8000288a:	8932                	mv	s2,a2
  uint64 addr;
  argaddr(n, &addr);
    8000288c:	fd840593          	addi	a1,s0,-40
    80002890:	fd1ff0ef          	jal	80002860 <argaddr>
  return fetchstr(addr, buf, max);
    80002894:	864a                	mv	a2,s2
    80002896:	85a6                	mv	a1,s1
    80002898:	fd843503          	ld	a0,-40(s0)
    8000289c:	f67ff0ef          	jal	80002802 <fetchstr>
}
    800028a0:	70a2                	ld	ra,40(sp)
    800028a2:	7402                	ld	s0,32(sp)
    800028a4:	64e2                	ld	s1,24(sp)
    800028a6:	6942                	ld	s2,16(sp)
    800028a8:	6145                	addi	sp,sp,48
    800028aa:	8082                	ret

00000000800028ac <syscall>:
  // clang-format on
};

void
syscall(void)
{
    800028ac:	1101                	addi	sp,sp,-32
    800028ae:	ec06                	sd	ra,24(sp)
    800028b0:	e822                	sd	s0,16(sp)
    800028b2:	e426                	sd	s1,8(sp)
    800028b4:	e04a                	sd	s2,0(sp)
    800028b6:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    800028b8:	852ff0ef          	jal	8000190a <myproc>
    800028bc:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    800028be:	05853903          	ld	s2,88(a0)
    800028c2:	0a893783          	ld	a5,168(s2)
    800028c6:	0007869b          	sext.w	a3,a5
  if (num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    800028ca:	37fd                	addiw	a5,a5,-1
    800028cc:	4759                	li	a4,22
    800028ce:	00f76f63          	bltu	a4,a5,800028ec <syscall+0x40>
    800028d2:	00369713          	slli	a4,a3,0x3
    800028d6:	00005797          	auipc	a5,0x5
    800028da:	eca78793          	addi	a5,a5,-310 # 800077a0 <syscalls>
    800028de:	97ba                	add	a5,a5,a4
    800028e0:	639c                	ld	a5,0(a5)
    800028e2:	c789                	beqz	a5,800028ec <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    800028e4:	9782                	jalr	a5
    800028e6:	06a93823          	sd	a0,112(s2)
    800028ea:	a829                	j	80002904 <syscall+0x58>
  } else {
    printk("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    800028ec:	15848613          	addi	a2,s1,344
    800028f0:	588c                	lw	a1,48(s1)
    800028f2:	00005517          	auipc	a0,0x5
    800028f6:	aae50513          	addi	a0,a0,-1362 # 800073a0 <etext+0x3a0>
    800028fa:	c11fd0ef          	jal	8000050a <printk>
    p->trapframe->a0 = -1;
    800028fe:	6cbc                	ld	a5,88(s1)
    80002900:	577d                	li	a4,-1
    80002902:	fbb8                	sd	a4,112(a5)
  }
}
    80002904:	60e2                	ld	ra,24(sp)
    80002906:	6442                	ld	s0,16(sp)
    80002908:	64a2                	ld	s1,8(sp)
    8000290a:	6902                	ld	s2,0(sp)
    8000290c:	6105                	addi	sp,sp,32
    8000290e:	8082                	ret

0000000080002910 <mutexlabinit>:
static uint64 mutexlab_visits;
static uint64 mutexlab_arrivals;

void
mutexlabinit(void)
{
    80002910:	1141                	addi	sp,sp,-16
    80002912:	e406                	sd	ra,8(sp)
    80002914:	e022                	sd	s0,0(sp)
    80002916:	0800                	addi	s0,sp,16
  initlock(&mutexlab_lock, "mutexlab");
    80002918:	00004597          	auipc	a1,0x4
    8000291c:	76058593          	addi	a1,a1,1888 # 80007078 <etext+0x78>
    80002920:	00016517          	auipc	a0,0x16
    80002924:	8d050513          	addi	a0,a0,-1840 # 800181f0 <mutexlab_lock>
    80002928:	a32fe0ef          	jal	80000b5a <initlock>
  mutexlab_visits = 0;
    8000292c:	00008797          	auipc	a5,0x8
    80002930:	9607be23          	sd	zero,-1668(a5) # 8000a2a8 <mutexlab_visits>
  mutexlab_arrivals = 0;
    80002934:	00008797          	auipc	a5,0x8
    80002938:	9607b623          	sd	zero,-1684(a5) # 8000a2a0 <mutexlab_arrivals>
}
    8000293c:	60a2                	ld	ra,8(sp)
    8000293e:	6402                	ld	s0,0(sp)
    80002940:	0141                	addi	sp,sp,16
    80002942:	8082                	ret

0000000080002944 <sys_mutexlab>:

uint64
sys_mutexlab(void)
{
    80002944:	7179                	addi	sp,sp,-48
    80002946:	f406                	sd	ra,40(sp)
    80002948:	f022                	sd	s0,32(sp)
    8000294a:	ec26                	sd	s1,24(sp)
    8000294c:	e84a                	sd	s2,16(sp)
    8000294e:	1800                	addi	s0,sp,48
  int restore_interrupts = 0;

  // Pair callers before they contend for the lab lock. The first caller
  // yields until the second has entered the kernel, which removes
  // user-space and timer timing from the mutex contention experiment.
  ticket = __atomic_fetch_add(&mutexlab_arrivals, 1, __ATOMIC_ACQ_REL);
    80002950:	00008797          	auipc	a5,0x8
    80002954:	95078793          	addi	a5,a5,-1712 # 8000a2a0 <mutexlab_arrivals>
    80002958:	4705                	li	a4,1
    8000295a:	06e7b4af          	amoadd.d.aqrl	s1,a4,(a5)
  if ((ticket & 1) == 0) {
    8000295e:	0014f793          	andi	a5,s1,1
    80002962:	e3bd                	bnez	a5,800029c8 <sys_mutexlab+0x84>
    80002964:	e44e                	sd	s3,8(sp)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002966:	100029f3          	csrr	s3,sstatus
  return (x & SSTATUS_SIE) != 0;
    8000296a:	0029f993          	andi	s3,s3,2
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    8000296e:	10017073          	csrci	sstatus,2
    restore_interrupts = intr_get();
    intr_off();
    while (__atomic_load_n(&mutexlab_arrivals, __ATOMIC_ACQUIRE) <
    80002972:	00008917          	auipc	s2,0x8
    80002976:	92e90913          	addi	s2,s2,-1746 # 8000a2a0 <mutexlab_arrivals>
           ticket + 2) {
    8000297a:	0489                	addi	s1,s1,2
}
    8000297c:	a019                	j	80002982 <sys_mutexlab+0x3e>
      yield();
    8000297e:	d64ff0ef          	jal	80001ee2 <yield>
    while (__atomic_load_n(&mutexlab_arrivals, __ATOMIC_ACQUIRE) <
    80002982:	00093783          	ld	a5,0(s2)
    80002986:	0230000f          	fence	r,rw
    8000298a:	fe97eae3          	bltu	a5,s1,8000297e <sys_mutexlab+0x3a>
    }
  }

  acquire(&mutexlab_lock);
    8000298e:	00016917          	auipc	s2,0x16
    80002992:	86290913          	addi	s2,s2,-1950 # 800181f0 <mutexlab_lock>
    80002996:	854a                	mv	a0,s2
    80002998:	a38fe0ef          	jal	80000bd0 <acquire>
  visits = ++mutexlab_visits;
    8000299c:	00008797          	auipc	a5,0x8
    800029a0:	90c78793          	addi	a5,a5,-1780 # 8000a2a8 <mutexlab_visits>
    800029a4:	6384                	ld	s1,0(a5)
    800029a6:	0485                	addi	s1,s1,1
    800029a8:	e384                	sd	s1,0(a5)
  release(&mutexlab_lock);
    800029aa:	854a                	mv	a0,s2
    800029ac:	ab0fe0ef          	jal	80000c5c <release>

  if (restore_interrupts) {
    800029b0:	02098e63          	beqz	s3,800029ec <sys_mutexlab+0xa8>
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    800029b4:	10016073          	csrsi	sstatus,2
    intr_on();
  }

  return visits;
    800029b8:	69a2                	ld	s3,8(sp)
}
    800029ba:	8526                	mv	a0,s1
    800029bc:	70a2                	ld	ra,40(sp)
    800029be:	7402                	ld	s0,32(sp)
    800029c0:	64e2                	ld	s1,24(sp)
    800029c2:	6942                	ld	s2,16(sp)
    800029c4:	6145                	addi	sp,sp,48
    800029c6:	8082                	ret
  acquire(&mutexlab_lock);
    800029c8:	00016917          	auipc	s2,0x16
    800029cc:	82890913          	addi	s2,s2,-2008 # 800181f0 <mutexlab_lock>
    800029d0:	854a                	mv	a0,s2
    800029d2:	9fefe0ef          	jal	80000bd0 <acquire>
  visits = ++mutexlab_visits;
    800029d6:	00008797          	auipc	a5,0x8
    800029da:	8d278793          	addi	a5,a5,-1838 # 8000a2a8 <mutexlab_visits>
    800029de:	6384                	ld	s1,0(a5)
    800029e0:	0485                	addi	s1,s1,1
    800029e2:	e384                	sd	s1,0(a5)
  release(&mutexlab_lock);
    800029e4:	854a                	mv	a0,s2
    800029e6:	a76fe0ef          	jal	80000c5c <release>
  if (restore_interrupts) {
    800029ea:	bfc1                	j	800029ba <sys_mutexlab+0x76>
    800029ec:	69a2                	ld	s3,8(sp)
    800029ee:	b7f1                	j	800029ba <sys_mutexlab+0x76>

00000000800029f0 <sys_exit>:

uint64
sys_exit(void)
{
    800029f0:	1101                	addi	sp,sp,-32
    800029f2:	ec06                	sd	ra,24(sp)
    800029f4:	e822                	sd	s0,16(sp)
    800029f6:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    800029f8:	fec40593          	addi	a1,s0,-20
    800029fc:	4501                	li	a0,0
    800029fe:	e47ff0ef          	jal	80002844 <argint>
  kexit(n);
    80002a02:	fec42503          	lw	a0,-20(s0)
    80002a06:	e30ff0ef          	jal	80002036 <kexit>
  return 0; // not reached
}
    80002a0a:	4501                	li	a0,0
    80002a0c:	60e2                	ld	ra,24(sp)
    80002a0e:	6442                	ld	s0,16(sp)
    80002a10:	6105                	addi	sp,sp,32
    80002a12:	8082                	ret

0000000080002a14 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002a14:	1141                	addi	sp,sp,-16
    80002a16:	e406                	sd	ra,8(sp)
    80002a18:	e022                	sd	s0,0(sp)
    80002a1a:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002a1c:	eeffe0ef          	jal	8000190a <myproc>
}
    80002a20:	5908                	lw	a0,48(a0)
    80002a22:	60a2                	ld	ra,8(sp)
    80002a24:	6402                	ld	s0,0(sp)
    80002a26:	0141                	addi	sp,sp,16
    80002a28:	8082                	ret

0000000080002a2a <sys_fork>:

uint64
sys_fork(void)
{
    80002a2a:	1141                	addi	sp,sp,-16
    80002a2c:	e406                	sd	ra,8(sp)
    80002a2e:	e022                	sd	s0,0(sp)
    80002a30:	0800                	addi	s0,sp,16
  return kfork();
    80002a32:	a34ff0ef          	jal	80001c66 <kfork>
}
    80002a36:	60a2                	ld	ra,8(sp)
    80002a38:	6402                	ld	s0,0(sp)
    80002a3a:	0141                	addi	sp,sp,16
    80002a3c:	8082                	ret

0000000080002a3e <sys_wait>:

uint64
sys_wait(void)
{
    80002a3e:	1101                	addi	sp,sp,-32
    80002a40:	ec06                	sd	ra,24(sp)
    80002a42:	e822                	sd	s0,16(sp)
    80002a44:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002a46:	fe840593          	addi	a1,s0,-24
    80002a4a:	4501                	li	a0,0
    80002a4c:	e15ff0ef          	jal	80002860 <argaddr>
  return kwait(p);
    80002a50:	fe843503          	ld	a0,-24(s0)
    80002a54:	f3eff0ef          	jal	80002192 <kwait>
}
    80002a58:	60e2                	ld	ra,24(sp)
    80002a5a:	6442                	ld	s0,16(sp)
    80002a5c:	6105                	addi	sp,sp,32
    80002a5e:	8082                	ret

0000000080002a60 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002a60:	7179                	addi	sp,sp,-48
    80002a62:	f406                	sd	ra,40(sp)
    80002a64:	f022                	sd	s0,32(sp)
    80002a66:	ec26                	sd	s1,24(sp)
    80002a68:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80002a6a:	fd840593          	addi	a1,s0,-40
    80002a6e:	4501                	li	a0,0
    80002a70:	dd5ff0ef          	jal	80002844 <argint>
  argint(1, &t);
    80002a74:	fdc40593          	addi	a1,s0,-36
    80002a78:	4505                	li	a0,1
    80002a7a:	dcbff0ef          	jal	80002844 <argint>
  addr = myproc()->sz;
    80002a7e:	e8dfe0ef          	jal	8000190a <myproc>
    80002a82:	6524                	ld	s1,72(a0)

  if (t == SBRK_EAGER || n < 0) {
    80002a84:	fdc42703          	lw	a4,-36(s0)
    80002a88:	4785                	li	a5,1
    80002a8a:	02f70763          	beq	a4,a5,80002ab8 <sys_sbrk+0x58>
    80002a8e:	fd842783          	lw	a5,-40(s0)
    80002a92:	0207c363          	bltz	a5,80002ab8 <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
    80002a96:	97a6                	add	a5,a5,s1
    80002a98:	0297ee63          	bltu	a5,s1,80002ad4 <sys_sbrk+0x74>
      return -1;
    if (addr + n > TRAPFRAME)
    80002a9c:	02000737          	lui	a4,0x2000
    80002aa0:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    80002aa2:	0736                	slli	a4,a4,0xd
    80002aa4:	02f76a63          	bltu	a4,a5,80002ad8 <sys_sbrk+0x78>
      return -1;
    myproc()->sz += n;
    80002aa8:	e63fe0ef          	jal	8000190a <myproc>
    80002aac:	fd842703          	lw	a4,-40(s0)
    80002ab0:	653c                	ld	a5,72(a0)
    80002ab2:	97ba                	add	a5,a5,a4
    80002ab4:	e53c                	sd	a5,72(a0)
    80002ab6:	a039                	j	80002ac4 <sys_sbrk+0x64>
    if (growproc(n) < 0) {
    80002ab8:	fd842503          	lw	a0,-40(s0)
    80002abc:	948ff0ef          	jal	80001c04 <growproc>
    80002ac0:	00054863          	bltz	a0,80002ad0 <sys_sbrk+0x70>
  }
  return addr;
}
    80002ac4:	8526                	mv	a0,s1
    80002ac6:	70a2                	ld	ra,40(sp)
    80002ac8:	7402                	ld	s0,32(sp)
    80002aca:	64e2                	ld	s1,24(sp)
    80002acc:	6145                	addi	sp,sp,48
    80002ace:	8082                	ret
      return -1;
    80002ad0:	54fd                	li	s1,-1
    80002ad2:	bfcd                	j	80002ac4 <sys_sbrk+0x64>
      return -1;
    80002ad4:	54fd                	li	s1,-1
    80002ad6:	b7fd                	j	80002ac4 <sys_sbrk+0x64>
      return -1;
    80002ad8:	54fd                	li	s1,-1
    80002ada:	b7ed                	j	80002ac4 <sys_sbrk+0x64>

0000000080002adc <sys_pause>:

uint64
sys_pause(void)
{
    80002adc:	7139                	addi	sp,sp,-64
    80002ade:	fc06                	sd	ra,56(sp)
    80002ae0:	f822                	sd	s0,48(sp)
    80002ae2:	ec4e                	sd	s3,24(sp)
    80002ae4:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002ae6:	fcc40593          	addi	a1,s0,-52
    80002aea:	4501                	li	a0,0
    80002aec:	d59ff0ef          	jal	80002844 <argint>
  if (n < 0)
    80002af0:	fcc42783          	lw	a5,-52(s0)
    80002af4:	0607cf63          	bltz	a5,80002b72 <sys_pause+0x96>
    n = 0;
  acquire(&tickslock);
    80002af8:	00015517          	auipc	a0,0x15
    80002afc:	6e050513          	addi	a0,a0,1760 # 800181d8 <tickslock>
    80002b00:	8d0fe0ef          	jal	80000bd0 <acquire>
  ticks0 = ticks;
    80002b04:	00007997          	auipc	s3,0x7
    80002b08:	7949a983          	lw	s3,1940(s3) # 8000a298 <ticks>
  while (ticks - ticks0 < n) {
    80002b0c:	fcc42783          	lw	a5,-52(s0)
    80002b10:	c7a9                	beqz	a5,80002b5a <sys_pause+0x7e>
    80002b12:	f426                	sd	s1,40(sp)
    80002b14:	f04a                	sd	s2,32(sp)
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    80002b16:	00007917          	auipc	s2,0x7
    80002b1a:	78290913          	addi	s2,s2,1922 # 8000a298 <ticks>
    release(&tickslock);
    80002b1e:	00015497          	auipc	s1,0x15
    80002b22:	6ba48493          	addi	s1,s1,1722 # 800181d8 <tickslock>
    if (killed(myproc())) {
    80002b26:	de5fe0ef          	jal	8000190a <myproc>
    80002b2a:	e3eff0ef          	jal	80002168 <killed>
    80002b2e:	e529                	bnez	a0,80002b78 <sys_pause+0x9c>
    sleep_prepare(&ticks);
    80002b30:	854a                	mv	a0,s2
    80002b32:	bdcff0ef          	jal	80001f0e <sleep_prepare>
    release(&tickslock);
    80002b36:	8526                	mv	a0,s1
    80002b38:	924fe0ef          	jal	80000c5c <release>
    sleep();
    80002b3c:	c0eff0ef          	jal	80001f4a <sleep>
    acquire(&tickslock);
    80002b40:	8526                	mv	a0,s1
    80002b42:	88efe0ef          	jal	80000bd0 <acquire>
  while (ticks - ticks0 < n) {
    80002b46:	00092783          	lw	a5,0(s2)
    80002b4a:	413787bb          	subw	a5,a5,s3
    80002b4e:	fcc42703          	lw	a4,-52(s0)
    80002b52:	fce7eae3          	bltu	a5,a4,80002b26 <sys_pause+0x4a>
    80002b56:	74a2                	ld	s1,40(sp)
    80002b58:	7902                	ld	s2,32(sp)
  }
  release(&tickslock);
    80002b5a:	00015517          	auipc	a0,0x15
    80002b5e:	67e50513          	addi	a0,a0,1662 # 800181d8 <tickslock>
    80002b62:	8fafe0ef          	jal	80000c5c <release>
  return 0;
    80002b66:	4501                	li	a0,0
}
    80002b68:	70e2                	ld	ra,56(sp)
    80002b6a:	7442                	ld	s0,48(sp)
    80002b6c:	69e2                	ld	s3,24(sp)
    80002b6e:	6121                	addi	sp,sp,64
    80002b70:	8082                	ret
    n = 0;
    80002b72:	fc042623          	sw	zero,-52(s0)
    80002b76:	b749                	j	80002af8 <sys_pause+0x1c>
      release(&tickslock);
    80002b78:	00015517          	auipc	a0,0x15
    80002b7c:	66050513          	addi	a0,a0,1632 # 800181d8 <tickslock>
    80002b80:	8dcfe0ef          	jal	80000c5c <release>
      return -1;
    80002b84:	557d                	li	a0,-1
    80002b86:	74a2                	ld	s1,40(sp)
    80002b88:	7902                	ld	s2,32(sp)
    80002b8a:	bff9                	j	80002b68 <sys_pause+0x8c>

0000000080002b8c <sys_kill>:

uint64
sys_kill(void)
{
    80002b8c:	1101                	addi	sp,sp,-32
    80002b8e:	ec06                	sd	ra,24(sp)
    80002b90:	e822                	sd	s0,16(sp)
    80002b92:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002b94:	fec40593          	addi	a1,s0,-20
    80002b98:	4501                	li	a0,0
    80002b9a:	cabff0ef          	jal	80002844 <argint>
  return kkill(pid);
    80002b9e:	fec42503          	lw	a0,-20(s0)
    80002ba2:	d36ff0ef          	jal	800020d8 <kkill>
}
    80002ba6:	60e2                	ld	ra,24(sp)
    80002ba8:	6442                	ld	s0,16(sp)
    80002baa:	6105                	addi	sp,sp,32
    80002bac:	8082                	ret

0000000080002bae <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002bae:	1101                	addi	sp,sp,-32
    80002bb0:	ec06                	sd	ra,24(sp)
    80002bb2:	e822                	sd	s0,16(sp)
    80002bb4:	e426                	sd	s1,8(sp)
    80002bb6:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002bb8:	00015517          	auipc	a0,0x15
    80002bbc:	62050513          	addi	a0,a0,1568 # 800181d8 <tickslock>
    80002bc0:	810fe0ef          	jal	80000bd0 <acquire>
  xticks = ticks;
    80002bc4:	00007497          	auipc	s1,0x7
    80002bc8:	6d44a483          	lw	s1,1748(s1) # 8000a298 <ticks>
  release(&tickslock);
    80002bcc:	00015517          	auipc	a0,0x15
    80002bd0:	60c50513          	addi	a0,a0,1548 # 800181d8 <tickslock>
    80002bd4:	888fe0ef          	jal	80000c5c <release>
  return xticks;
}
    80002bd8:	02049513          	slli	a0,s1,0x20
    80002bdc:	9101                	srli	a0,a0,0x20
    80002bde:	60e2                	ld	ra,24(sp)
    80002be0:	6442                	ld	s0,16(sp)
    80002be2:	64a2                	ld	s1,8(sp)
    80002be4:	6105                	addi	sp,sp,32
    80002be6:	8082                	ret

0000000080002be8 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002be8:	7179                	addi	sp,sp,-48
    80002bea:	f406                	sd	ra,40(sp)
    80002bec:	f022                	sd	s0,32(sp)
    80002bee:	ec26                	sd	s1,24(sp)
    80002bf0:	e84a                	sd	s2,16(sp)
    80002bf2:	e44e                	sd	s3,8(sp)
    80002bf4:	e052                	sd	s4,0(sp)
    80002bf6:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002bf8:	00004597          	auipc	a1,0x4
    80002bfc:	7c858593          	addi	a1,a1,1992 # 800073c0 <etext+0x3c0>
    80002c00:	00015517          	auipc	a0,0x15
    80002c04:	60850513          	addi	a0,a0,1544 # 80018208 <bcache>
    80002c08:	f53fd0ef          	jal	80000b5a <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002c0c:	0001d797          	auipc	a5,0x1d
    80002c10:	5fc78793          	addi	a5,a5,1532 # 80020208 <bcache+0x8000>
    80002c14:	0001e717          	auipc	a4,0x1e
    80002c18:	85c70713          	addi	a4,a4,-1956 # 80020470 <bcache+0x8268>
    80002c1c:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002c20:	2ae7bc23          	sd	a4,696(a5)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002c24:	00015497          	auipc	s1,0x15
    80002c28:	5fc48493          	addi	s1,s1,1532 # 80018220 <bcache+0x18>
    b->next = bcache.head.next;
    80002c2c:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002c2e:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002c30:	00004a17          	auipc	s4,0x4
    80002c34:	798a0a13          	addi	s4,s4,1944 # 800073c8 <etext+0x3c8>
    b->next = bcache.head.next;
    80002c38:	2b893783          	ld	a5,696(s2)
    80002c3c:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002c3e:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002c42:	85d2                	mv	a1,s4
    80002c44:	01048513          	addi	a0,s1,16
    80002c48:	414010ef          	jal	8000405c <initsleeplock>
    bcache.head.next->prev = b;
    80002c4c:	2b893783          	ld	a5,696(s2)
    80002c50:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002c52:	2a993c23          	sd	s1,696(s2)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002c56:	45848493          	addi	s1,s1,1112
    80002c5a:	fd349fe3          	bne	s1,s3,80002c38 <binit+0x50>
  }
}
    80002c5e:	70a2                	ld	ra,40(sp)
    80002c60:	7402                	ld	s0,32(sp)
    80002c62:	64e2                	ld	s1,24(sp)
    80002c64:	6942                	ld	s2,16(sp)
    80002c66:	69a2                	ld	s3,8(sp)
    80002c68:	6a02                	ld	s4,0(sp)
    80002c6a:	6145                	addi	sp,sp,48
    80002c6c:	8082                	ret

0000000080002c6e <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf *
bread(uint dev, uint blockno)
{
    80002c6e:	7179                	addi	sp,sp,-48
    80002c70:	f406                	sd	ra,40(sp)
    80002c72:	f022                	sd	s0,32(sp)
    80002c74:	ec26                	sd	s1,24(sp)
    80002c76:	e84a                	sd	s2,16(sp)
    80002c78:	e44e                	sd	s3,8(sp)
    80002c7a:	1800                	addi	s0,sp,48
    80002c7c:	892a                	mv	s2,a0
    80002c7e:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002c80:	00015517          	auipc	a0,0x15
    80002c84:	58850513          	addi	a0,a0,1416 # 80018208 <bcache>
    80002c88:	f49fd0ef          	jal	80000bd0 <acquire>
  for (b = bcache.head.next; b != &bcache.head; b = b->next) {
    80002c8c:	0001e497          	auipc	s1,0x1e
    80002c90:	8344b483          	ld	s1,-1996(s1) # 800204c0 <bcache+0x82b8>
    80002c94:	0001d797          	auipc	a5,0x1d
    80002c98:	7dc78793          	addi	a5,a5,2012 # 80020470 <bcache+0x8268>
    80002c9c:	02f48b63          	beq	s1,a5,80002cd2 <bread+0x64>
    80002ca0:	873e                	mv	a4,a5
    80002ca2:	a021                	j	80002caa <bread+0x3c>
    80002ca4:	68a4                	ld	s1,80(s1)
    80002ca6:	02e48663          	beq	s1,a4,80002cd2 <bread+0x64>
    if (b->dev == dev && b->blockno == blockno) {
    80002caa:	449c                	lw	a5,8(s1)
    80002cac:	ff279ce3          	bne	a5,s2,80002ca4 <bread+0x36>
    80002cb0:	44dc                	lw	a5,12(s1)
    80002cb2:	ff3799e3          	bne	a5,s3,80002ca4 <bread+0x36>
      b->refcnt++;
    80002cb6:	40bc                	lw	a5,64(s1)
    80002cb8:	2785                	addiw	a5,a5,1
    80002cba:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002cbc:	00015517          	auipc	a0,0x15
    80002cc0:	54c50513          	addi	a0,a0,1356 # 80018208 <bcache>
    80002cc4:	f99fd0ef          	jal	80000c5c <release>
      acquiresleep(&b->lock);
    80002cc8:	01048513          	addi	a0,s1,16
    80002ccc:	3c6010ef          	jal	80004092 <acquiresleep>
      return b;
    80002cd0:	a889                	j	80002d22 <bread+0xb4>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002cd2:	0001d497          	auipc	s1,0x1d
    80002cd6:	7e64b483          	ld	s1,2022(s1) # 800204b8 <bcache+0x82b0>
    80002cda:	0001d797          	auipc	a5,0x1d
    80002cde:	79678793          	addi	a5,a5,1942 # 80020470 <bcache+0x8268>
    80002ce2:	00f48863          	beq	s1,a5,80002cf2 <bread+0x84>
    80002ce6:	873e                	mv	a4,a5
    if (b->refcnt == 0) {
    80002ce8:	40bc                	lw	a5,64(s1)
    80002cea:	cb91                	beqz	a5,80002cfe <bread+0x90>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002cec:	64a4                	ld	s1,72(s1)
    80002cee:	fee49de3          	bne	s1,a4,80002ce8 <bread+0x7a>
  panic("bget: no buffers");
    80002cf2:	00004517          	auipc	a0,0x4
    80002cf6:	6de50513          	addi	a0,a0,1758 # 800073d0 <etext+0x3d0>
    80002cfa:	af7fd0ef          	jal	800007f0 <panic>
      b->dev = dev;
    80002cfe:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002d02:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002d06:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002d0a:	4785                	li	a5,1
    80002d0c:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002d0e:	00015517          	auipc	a0,0x15
    80002d12:	4fa50513          	addi	a0,a0,1274 # 80018208 <bcache>
    80002d16:	f47fd0ef          	jal	80000c5c <release>
      acquiresleep(&b->lock);
    80002d1a:	01048513          	addi	a0,s1,16
    80002d1e:	374010ef          	jal	80004092 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if (!b->valid) {
    80002d22:	409c                	lw	a5,0(s1)
    80002d24:	cb89                	beqz	a5,80002d36 <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002d26:	8526                	mv	a0,s1
    80002d28:	70a2                	ld	ra,40(sp)
    80002d2a:	7402                	ld	s0,32(sp)
    80002d2c:	64e2                	ld	s1,24(sp)
    80002d2e:	6942                	ld	s2,16(sp)
    80002d30:	69a2                	ld	s3,8(sp)
    80002d32:	6145                	addi	sp,sp,48
    80002d34:	8082                	ret
    virtio_disk_rw(b, 0);
    80002d36:	4581                	li	a1,0
    80002d38:	8526                	mv	a0,s1
    80002d3a:	49f020ef          	jal	800059d8 <virtio_disk_rw>
    b->valid = 1;
    80002d3e:	4785                	li	a5,1
    80002d40:	c09c                	sw	a5,0(s1)
  return b;
    80002d42:	b7d5                	j	80002d26 <bread+0xb8>

0000000080002d44 <bwrite>:

// Write b's contents to disk.  Must be locked.
// Only the log calls bwrite.
void
bwrite(struct buf *b)
{
    80002d44:	1101                	addi	sp,sp,-32
    80002d46:	ec06                	sd	ra,24(sp)
    80002d48:	e822                	sd	s0,16(sp)
    80002d4a:	e426                	sd	s1,8(sp)
    80002d4c:	1000                	addi	s0,sp,32
    80002d4e:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80002d50:	0541                	addi	a0,a0,16
    80002d52:	3cc010ef          	jal	8000411e <holdingsleep>
    80002d56:	c911                	beqz	a0,80002d6a <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002d58:	4585                	li	a1,1
    80002d5a:	8526                	mv	a0,s1
    80002d5c:	47d020ef          	jal	800059d8 <virtio_disk_rw>
}
    80002d60:	60e2                	ld	ra,24(sp)
    80002d62:	6442                	ld	s0,16(sp)
    80002d64:	64a2                	ld	s1,8(sp)
    80002d66:	6105                	addi	sp,sp,32
    80002d68:	8082                	ret
    panic("bwrite");
    80002d6a:	00004517          	auipc	a0,0x4
    80002d6e:	67e50513          	addi	a0,a0,1662 # 800073e8 <etext+0x3e8>
    80002d72:	a7ffd0ef          	jal	800007f0 <panic>

0000000080002d76 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002d76:	1101                	addi	sp,sp,-32
    80002d78:	ec06                	sd	ra,24(sp)
    80002d7a:	e822                	sd	s0,16(sp)
    80002d7c:	e426                	sd	s1,8(sp)
    80002d7e:	e04a                	sd	s2,0(sp)
    80002d80:	1000                	addi	s0,sp,32
    80002d82:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80002d84:	01050913          	addi	s2,a0,16
    80002d88:	854a                	mv	a0,s2
    80002d8a:	394010ef          	jal	8000411e <holdingsleep>
    80002d8e:	c135                	beqz	a0,80002df2 <brelse+0x7c>
    panic("brelse");

  releasesleep(&b->lock);
    80002d90:	854a                	mv	a0,s2
    80002d92:	354010ef          	jal	800040e6 <releasesleep>

  acquire(&bcache.lock);
    80002d96:	00015517          	auipc	a0,0x15
    80002d9a:	47250513          	addi	a0,a0,1138 # 80018208 <bcache>
    80002d9e:	e33fd0ef          	jal	80000bd0 <acquire>
  b->refcnt--;
    80002da2:	40bc                	lw	a5,64(s1)
    80002da4:	37fd                	addiw	a5,a5,-1
    80002da6:	0007871b          	sext.w	a4,a5
    80002daa:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80002dac:	e71d                	bnez	a4,80002dda <brelse+0x64>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80002dae:	68b8                	ld	a4,80(s1)
    80002db0:	64bc                	ld	a5,72(s1)
    80002db2:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002db4:	68b8                	ld	a4,80(s1)
    80002db6:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002db8:	0001d797          	auipc	a5,0x1d
    80002dbc:	45078793          	addi	a5,a5,1104 # 80020208 <bcache+0x8000>
    80002dc0:	2b87b703          	ld	a4,696(a5)
    80002dc4:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002dc6:	0001d717          	auipc	a4,0x1d
    80002dca:	6aa70713          	addi	a4,a4,1706 # 80020470 <bcache+0x8268>
    80002dce:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80002dd0:	2b87b703          	ld	a4,696(a5)
    80002dd4:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80002dd6:	2a97bc23          	sd	s1,696(a5)
  }

  release(&bcache.lock);
    80002dda:	00015517          	auipc	a0,0x15
    80002dde:	42e50513          	addi	a0,a0,1070 # 80018208 <bcache>
    80002de2:	e7bfd0ef          	jal	80000c5c <release>
}
    80002de6:	60e2                	ld	ra,24(sp)
    80002de8:	6442                	ld	s0,16(sp)
    80002dea:	64a2                	ld	s1,8(sp)
    80002dec:	6902                	ld	s2,0(sp)
    80002dee:	6105                	addi	sp,sp,32
    80002df0:	8082                	ret
    panic("brelse");
    80002df2:	00004517          	auipc	a0,0x4
    80002df6:	5fe50513          	addi	a0,a0,1534 # 800073f0 <etext+0x3f0>
    80002dfa:	9f7fd0ef          	jal	800007f0 <panic>

0000000080002dfe <bpin>:

void
bpin(struct buf *b)
{
    80002dfe:	1101                	addi	sp,sp,-32
    80002e00:	ec06                	sd	ra,24(sp)
    80002e02:	e822                	sd	s0,16(sp)
    80002e04:	e426                	sd	s1,8(sp)
    80002e06:	1000                	addi	s0,sp,32
    80002e08:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002e0a:	00015517          	auipc	a0,0x15
    80002e0e:	3fe50513          	addi	a0,a0,1022 # 80018208 <bcache>
    80002e12:	dbffd0ef          	jal	80000bd0 <acquire>
  b->refcnt++;
    80002e16:	40bc                	lw	a5,64(s1)
    80002e18:	2785                	addiw	a5,a5,1
    80002e1a:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002e1c:	00015517          	auipc	a0,0x15
    80002e20:	3ec50513          	addi	a0,a0,1004 # 80018208 <bcache>
    80002e24:	e39fd0ef          	jal	80000c5c <release>
}
    80002e28:	60e2                	ld	ra,24(sp)
    80002e2a:	6442                	ld	s0,16(sp)
    80002e2c:	64a2                	ld	s1,8(sp)
    80002e2e:	6105                	addi	sp,sp,32
    80002e30:	8082                	ret

0000000080002e32 <bunpin>:

void
bunpin(struct buf *b)
{
    80002e32:	1101                	addi	sp,sp,-32
    80002e34:	ec06                	sd	ra,24(sp)
    80002e36:	e822                	sd	s0,16(sp)
    80002e38:	e426                	sd	s1,8(sp)
    80002e3a:	1000                	addi	s0,sp,32
    80002e3c:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002e3e:	00015517          	auipc	a0,0x15
    80002e42:	3ca50513          	addi	a0,a0,970 # 80018208 <bcache>
    80002e46:	d8bfd0ef          	jal	80000bd0 <acquire>
  b->refcnt--;
    80002e4a:	40bc                	lw	a5,64(s1)
    80002e4c:	37fd                	addiw	a5,a5,-1
    80002e4e:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002e50:	00015517          	auipc	a0,0x15
    80002e54:	3b850513          	addi	a0,a0,952 # 80018208 <bcache>
    80002e58:	e05fd0ef          	jal	80000c5c <release>
}
    80002e5c:	60e2                	ld	ra,24(sp)
    80002e5e:	6442                	ld	s0,16(sp)
    80002e60:	64a2                	ld	s1,8(sp)
    80002e62:	6105                	addi	sp,sp,32
    80002e64:	8082                	ret

0000000080002e66 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80002e66:	1101                	addi	sp,sp,-32
    80002e68:	ec06                	sd	ra,24(sp)
    80002e6a:	e822                	sd	s0,16(sp)
    80002e6c:	e426                	sd	s1,8(sp)
    80002e6e:	e04a                	sd	s2,0(sp)
    80002e70:	1000                	addi	s0,sp,32
    80002e72:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80002e74:	00d5d59b          	srliw	a1,a1,0xd
    80002e78:	0001e797          	auipc	a5,0x1e
    80002e7c:	a6c7a783          	lw	a5,-1428(a5) # 800208e4 <sb+0x1c>
    80002e80:	9dbd                	addw	a1,a1,a5
    80002e82:	dedff0ef          	jal	80002c6e <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80002e86:	0074f713          	andi	a4,s1,7
    80002e8a:	4785                	li	a5,1
    80002e8c:	00e797bb          	sllw	a5,a5,a4
  if ((bp->data[bi / 8] & m) == 0)
    80002e90:	14ce                	slli	s1,s1,0x33
    80002e92:	90d9                	srli	s1,s1,0x36
    80002e94:	00950733          	add	a4,a0,s1
    80002e98:	05874703          	lbu	a4,88(a4)
    80002e9c:	00e7f6b3          	and	a3,a5,a4
    80002ea0:	c29d                	beqz	a3,80002ec6 <bfree+0x60>
    80002ea2:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi / 8] &= ~m;
    80002ea4:	94aa                	add	s1,s1,a0
    80002ea6:	fff7c793          	not	a5,a5
    80002eaa:	8f7d                	and	a4,a4,a5
    80002eac:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80002eb0:	07a010ef          	jal	80003f2a <log_write>
  brelse(bp);
    80002eb4:	854a                	mv	a0,s2
    80002eb6:	ec1ff0ef          	jal	80002d76 <brelse>
}
    80002eba:	60e2                	ld	ra,24(sp)
    80002ebc:	6442                	ld	s0,16(sp)
    80002ebe:	64a2                	ld	s1,8(sp)
    80002ec0:	6902                	ld	s2,0(sp)
    80002ec2:	6105                	addi	sp,sp,32
    80002ec4:	8082                	ret
    panic("freeing free block");
    80002ec6:	00004517          	auipc	a0,0x4
    80002eca:	53250513          	addi	a0,a0,1330 # 800073f8 <etext+0x3f8>
    80002ece:	923fd0ef          	jal	800007f0 <panic>

0000000080002ed2 <balloc>:
{
    80002ed2:	711d                	addi	sp,sp,-96
    80002ed4:	ec86                	sd	ra,88(sp)
    80002ed6:	e8a2                	sd	s0,80(sp)
    80002ed8:	e4a6                	sd	s1,72(sp)
    80002eda:	1080                	addi	s0,sp,96
  for (b = 0; b < sb.size; b += BPB) {
    80002edc:	0001e797          	auipc	a5,0x1e
    80002ee0:	9f07a783          	lw	a5,-1552(a5) # 800208cc <sb+0x4>
    80002ee4:	0e078f63          	beqz	a5,80002fe2 <balloc+0x110>
    80002ee8:	e0ca                	sd	s2,64(sp)
    80002eea:	fc4e                	sd	s3,56(sp)
    80002eec:	f852                	sd	s4,48(sp)
    80002eee:	f456                	sd	s5,40(sp)
    80002ef0:	f05a                	sd	s6,32(sp)
    80002ef2:	ec5e                	sd	s7,24(sp)
    80002ef4:	e862                	sd	s8,16(sp)
    80002ef6:	e466                	sd	s9,8(sp)
    80002ef8:	8baa                	mv	s7,a0
    80002efa:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80002efc:	0001eb17          	auipc	s6,0x1e
    80002f00:	9ccb0b13          	addi	s6,s6,-1588 # 800208c8 <sb>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80002f04:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    80002f06:	4985                	li	s3,1
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80002f08:	6a09                	lui	s4,0x2
  for (b = 0; b < sb.size; b += BPB) {
    80002f0a:	6c89                	lui	s9,0x2
    80002f0c:	a0b5                	j	80002f78 <balloc+0xa6>
        bp->data[bi / 8] |= m;           // Mark block in use.
    80002f0e:	97ca                	add	a5,a5,s2
    80002f10:	8e55                	or	a2,a2,a3
    80002f12:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80002f16:	854a                	mv	a0,s2
    80002f18:	012010ef          	jal	80003f2a <log_write>
        brelse(bp);
    80002f1c:	854a                	mv	a0,s2
    80002f1e:	e59ff0ef          	jal	80002d76 <brelse>
  bp = bread(dev, bno);
    80002f22:	85a6                	mv	a1,s1
    80002f24:	855e                	mv	a0,s7
    80002f26:	d49ff0ef          	jal	80002c6e <bread>
    80002f2a:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80002f2c:	40000613          	li	a2,1024
    80002f30:	4581                	li	a1,0
    80002f32:	05850513          	addi	a0,a0,88
    80002f36:	d83fd0ef          	jal	80000cb8 <memset>
  log_write(bp);
    80002f3a:	854a                	mv	a0,s2
    80002f3c:	7ef000ef          	jal	80003f2a <log_write>
  brelse(bp);
    80002f40:	854a                	mv	a0,s2
    80002f42:	e35ff0ef          	jal	80002d76 <brelse>
}
    80002f46:	6906                	ld	s2,64(sp)
    80002f48:	79e2                	ld	s3,56(sp)
    80002f4a:	7a42                	ld	s4,48(sp)
    80002f4c:	7aa2                	ld	s5,40(sp)
    80002f4e:	7b02                	ld	s6,32(sp)
    80002f50:	6be2                	ld	s7,24(sp)
    80002f52:	6c42                	ld	s8,16(sp)
    80002f54:	6ca2                	ld	s9,8(sp)
}
    80002f56:	8526                	mv	a0,s1
    80002f58:	60e6                	ld	ra,88(sp)
    80002f5a:	6446                	ld	s0,80(sp)
    80002f5c:	64a6                	ld	s1,72(sp)
    80002f5e:	6125                	addi	sp,sp,96
    80002f60:	8082                	ret
    brelse(bp);
    80002f62:	854a                	mv	a0,s2
    80002f64:	e13ff0ef          	jal	80002d76 <brelse>
  for (b = 0; b < sb.size; b += BPB) {
    80002f68:	015c87bb          	addw	a5,s9,s5
    80002f6c:	00078a9b          	sext.w	s5,a5
    80002f70:	004b2703          	lw	a4,4(s6)
    80002f74:	04eaff63          	bgeu	s5,a4,80002fd2 <balloc+0x100>
    bp = bread(dev, BBLOCK(b, sb));
    80002f78:	41fad79b          	sraiw	a5,s5,0x1f
    80002f7c:	0137d79b          	srliw	a5,a5,0x13
    80002f80:	015787bb          	addw	a5,a5,s5
    80002f84:	40d7d79b          	sraiw	a5,a5,0xd
    80002f88:	01cb2583          	lw	a1,28(s6)
    80002f8c:	9dbd                	addw	a1,a1,a5
    80002f8e:	855e                	mv	a0,s7
    80002f90:	cdfff0ef          	jal	80002c6e <bread>
    80002f94:	892a                	mv	s2,a0
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80002f96:	004b2503          	lw	a0,4(s6)
    80002f9a:	000a849b          	sext.w	s1,s5
    80002f9e:	8762                	mv	a4,s8
    80002fa0:	fca4f1e3          	bgeu	s1,a0,80002f62 <balloc+0x90>
      m = 1 << (bi % 8);
    80002fa4:	00777693          	andi	a3,a4,7
    80002fa8:	00d996bb          	sllw	a3,s3,a3
      if ((bp->data[bi / 8] & m) == 0) { // Is block free?
    80002fac:	41f7579b          	sraiw	a5,a4,0x1f
    80002fb0:	01d7d79b          	srliw	a5,a5,0x1d
    80002fb4:	9fb9                	addw	a5,a5,a4
    80002fb6:	4037d79b          	sraiw	a5,a5,0x3
    80002fba:	00f90633          	add	a2,s2,a5
    80002fbe:	05864603          	lbu	a2,88(a2) # 1058 <_entry-0x7fffefa8>
    80002fc2:	00c6f5b3          	and	a1,a3,a2
    80002fc6:	d5a1                	beqz	a1,80002f0e <balloc+0x3c>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80002fc8:	2705                	addiw	a4,a4,1
    80002fca:	2485                	addiw	s1,s1,1
    80002fcc:	fd471ae3          	bne	a4,s4,80002fa0 <balloc+0xce>
    80002fd0:	bf49                	j	80002f62 <balloc+0x90>
    80002fd2:	6906                	ld	s2,64(sp)
    80002fd4:	79e2                	ld	s3,56(sp)
    80002fd6:	7a42                	ld	s4,48(sp)
    80002fd8:	7aa2                	ld	s5,40(sp)
    80002fda:	7b02                	ld	s6,32(sp)
    80002fdc:	6be2                	ld	s7,24(sp)
    80002fde:	6c42                	ld	s8,16(sp)
    80002fe0:	6ca2                	ld	s9,8(sp)
  printk("balloc: out of blocks\n");
    80002fe2:	00004517          	auipc	a0,0x4
    80002fe6:	42e50513          	addi	a0,a0,1070 # 80007410 <etext+0x410>
    80002fea:	d20fd0ef          	jal	8000050a <printk>
  return 0;
    80002fee:	4481                	li	s1,0
    80002ff0:	b79d                	j	80002f56 <balloc+0x84>

0000000080002ff2 <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    80002ff2:	7179                	addi	sp,sp,-48
    80002ff4:	f406                	sd	ra,40(sp)
    80002ff6:	f022                	sd	s0,32(sp)
    80002ff8:	ec26                	sd	s1,24(sp)
    80002ffa:	e84a                	sd	s2,16(sp)
    80002ffc:	e44e                	sd	s3,8(sp)
    80002ffe:	1800                	addi	s0,sp,48
    80003000:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if (bn < NDIRECT) {
    80003002:	47ad                	li	a5,11
    80003004:	02b7e663          	bltu	a5,a1,80003030 <bmap+0x3e>
    if ((addr = ip->addrs[bn]) == 0) {
    80003008:	02059793          	slli	a5,a1,0x20
    8000300c:	01e7d593          	srli	a1,a5,0x1e
    80003010:	00b504b3          	add	s1,a0,a1
    80003014:	0504a903          	lw	s2,80(s1)
    80003018:	06091a63          	bnez	s2,8000308c <bmap+0x9a>
      addr = balloc(ip->dev);
    8000301c:	4108                	lw	a0,0(a0)
    8000301e:	eb5ff0ef          	jal	80002ed2 <balloc>
    80003022:	0005091b          	sext.w	s2,a0
      if (addr == 0)
    80003026:	06090363          	beqz	s2,8000308c <bmap+0x9a>
        return 0;
      ip->addrs[bn] = addr;
    8000302a:	0524a823          	sw	s2,80(s1)
    8000302e:	a8b9                	j	8000308c <bmap+0x9a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80003030:	ff45849b          	addiw	s1,a1,-12
    80003034:	0004871b          	sext.w	a4,s1

  if (bn < NINDIRECT) {
    80003038:	0ff00793          	li	a5,255
    8000303c:	06e7ee63          	bltu	a5,a4,800030b8 <bmap+0xc6>
    // Load indirect block, allocating if necessary.
    if ((addr = ip->addrs[NDIRECT]) == 0) {
    80003040:	08052903          	lw	s2,128(a0)
    80003044:	00091d63          	bnez	s2,8000305e <bmap+0x6c>
      addr = balloc(ip->dev);
    80003048:	4108                	lw	a0,0(a0)
    8000304a:	e89ff0ef          	jal	80002ed2 <balloc>
    8000304e:	0005091b          	sext.w	s2,a0
      if (addr == 0)
    80003052:	02090d63          	beqz	s2,8000308c <bmap+0x9a>
    80003056:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80003058:	0929a023          	sw	s2,128(s3)
    8000305c:	a011                	j	80003060 <bmap+0x6e>
    8000305e:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    80003060:	85ca                	mv	a1,s2
    80003062:	0009a503          	lw	a0,0(s3)
    80003066:	c09ff0ef          	jal	80002c6e <bread>
    8000306a:	8a2a                	mv	s4,a0
    a = (uint *)bp->data;
    8000306c:	05850793          	addi	a5,a0,88
    if ((addr = a[bn]) == 0) {
    80003070:	02049713          	slli	a4,s1,0x20
    80003074:	01e75593          	srli	a1,a4,0x1e
    80003078:	00b784b3          	add	s1,a5,a1
    8000307c:	0004a903          	lw	s2,0(s1)
    80003080:	00090e63          	beqz	s2,8000309c <bmap+0xaa>
      if (addr) {
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80003084:	8552                	mv	a0,s4
    80003086:	cf1ff0ef          	jal	80002d76 <brelse>
    return addr;
    8000308a:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    8000308c:	854a                	mv	a0,s2
    8000308e:	70a2                	ld	ra,40(sp)
    80003090:	7402                	ld	s0,32(sp)
    80003092:	64e2                	ld	s1,24(sp)
    80003094:	6942                	ld	s2,16(sp)
    80003096:	69a2                	ld	s3,8(sp)
    80003098:	6145                	addi	sp,sp,48
    8000309a:	8082                	ret
      addr = balloc(ip->dev);
    8000309c:	0009a503          	lw	a0,0(s3)
    800030a0:	e33ff0ef          	jal	80002ed2 <balloc>
    800030a4:	0005091b          	sext.w	s2,a0
      if (addr) {
    800030a8:	fc090ee3          	beqz	s2,80003084 <bmap+0x92>
        a[bn] = addr;
    800030ac:	0124a023          	sw	s2,0(s1)
        log_write(bp);
    800030b0:	8552                	mv	a0,s4
    800030b2:	679000ef          	jal	80003f2a <log_write>
    800030b6:	b7f9                	j	80003084 <bmap+0x92>
    800030b8:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    800030ba:	00004517          	auipc	a0,0x4
    800030be:	36e50513          	addi	a0,a0,878 # 80007428 <etext+0x428>
    800030c2:	f2efd0ef          	jal	800007f0 <panic>

00000000800030c6 <iget>:
{
    800030c6:	7179                	addi	sp,sp,-48
    800030c8:	f406                	sd	ra,40(sp)
    800030ca:	f022                	sd	s0,32(sp)
    800030cc:	ec26                	sd	s1,24(sp)
    800030ce:	e84a                	sd	s2,16(sp)
    800030d0:	e44e                	sd	s3,8(sp)
    800030d2:	e052                	sd	s4,0(sp)
    800030d4:	1800                	addi	s0,sp,48
    800030d6:	89aa                	mv	s3,a0
    800030d8:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    800030da:	0001e517          	auipc	a0,0x1e
    800030de:	80e50513          	addi	a0,a0,-2034 # 800208e8 <itable>
    800030e2:	aeffd0ef          	jal	80000bd0 <acquire>
  empty = 0;
    800030e6:	4901                	li	s2,0
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    800030e8:	0001e497          	auipc	s1,0x1e
    800030ec:	81848493          	addi	s1,s1,-2024 # 80020900 <itable+0x18>
    800030f0:	0001f697          	auipc	a3,0x1f
    800030f4:	2a068693          	addi	a3,a3,672 # 80022390 <log>
    800030f8:	a039                	j	80003106 <iget+0x40>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    800030fa:	02090963          	beqz	s2,8000312c <iget+0x66>
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    800030fe:	08848493          	addi	s1,s1,136
    80003102:	02d48863          	beq	s1,a3,80003132 <iget+0x6c>
    if (ip->ref > 0 && ip->dev == dev && ip->inum == inum) {
    80003106:	449c                	lw	a5,8(s1)
    80003108:	fef059e3          	blez	a5,800030fa <iget+0x34>
    8000310c:	4098                	lw	a4,0(s1)
    8000310e:	ff3716e3          	bne	a4,s3,800030fa <iget+0x34>
    80003112:	40d8                	lw	a4,4(s1)
    80003114:	ff4713e3          	bne	a4,s4,800030fa <iget+0x34>
      ip->ref++;
    80003118:	2785                	addiw	a5,a5,1
    8000311a:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    8000311c:	0001d517          	auipc	a0,0x1d
    80003120:	7cc50513          	addi	a0,a0,1996 # 800208e8 <itable>
    80003124:	b39fd0ef          	jal	80000c5c <release>
      return ip;
    80003128:	8926                	mv	s2,s1
    8000312a:	a02d                	j	80003154 <iget+0x8e>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    8000312c:	fbe9                	bnez	a5,800030fe <iget+0x38>
      empty = ip;
    8000312e:	8926                	mv	s2,s1
    80003130:	b7f9                	j	800030fe <iget+0x38>
  if (empty == 0)
    80003132:	02090a63          	beqz	s2,80003166 <iget+0xa0>
  ip->dev = dev;
    80003136:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    8000313a:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    8000313e:	4785                	li	a5,1
    80003140:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    80003144:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    80003148:	0001d517          	auipc	a0,0x1d
    8000314c:	7a050513          	addi	a0,a0,1952 # 800208e8 <itable>
    80003150:	b0dfd0ef          	jal	80000c5c <release>
}
    80003154:	854a                	mv	a0,s2
    80003156:	70a2                	ld	ra,40(sp)
    80003158:	7402                	ld	s0,32(sp)
    8000315a:	64e2                	ld	s1,24(sp)
    8000315c:	6942                	ld	s2,16(sp)
    8000315e:	69a2                	ld	s3,8(sp)
    80003160:	6a02                	ld	s4,0(sp)
    80003162:	6145                	addi	sp,sp,48
    80003164:	8082                	ret
    panic("iget: no inodes");
    80003166:	00004517          	auipc	a0,0x4
    8000316a:	2da50513          	addi	a0,a0,730 # 80007440 <etext+0x440>
    8000316e:	e82fd0ef          	jal	800007f0 <panic>

0000000080003172 <iinit>:
{
    80003172:	7179                	addi	sp,sp,-48
    80003174:	f406                	sd	ra,40(sp)
    80003176:	f022                	sd	s0,32(sp)
    80003178:	ec26                	sd	s1,24(sp)
    8000317a:	e84a                	sd	s2,16(sp)
    8000317c:	e44e                	sd	s3,8(sp)
    8000317e:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80003180:	00004597          	auipc	a1,0x4
    80003184:	2d058593          	addi	a1,a1,720 # 80007450 <etext+0x450>
    80003188:	0001d517          	auipc	a0,0x1d
    8000318c:	76050513          	addi	a0,a0,1888 # 800208e8 <itable>
    80003190:	9cbfd0ef          	jal	80000b5a <initlock>
  for (i = 0; i < NINODE; i++) {
    80003194:	0001d497          	auipc	s1,0x1d
    80003198:	77c48493          	addi	s1,s1,1916 # 80020910 <itable+0x28>
    8000319c:	0001f997          	auipc	s3,0x1f
    800031a0:	20498993          	addi	s3,s3,516 # 800223a0 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    800031a4:	00004917          	auipc	s2,0x4
    800031a8:	2b490913          	addi	s2,s2,692 # 80007458 <etext+0x458>
    800031ac:	85ca                	mv	a1,s2
    800031ae:	8526                	mv	a0,s1
    800031b0:	6ad000ef          	jal	8000405c <initsleeplock>
  for (i = 0; i < NINODE; i++) {
    800031b4:	08848493          	addi	s1,s1,136
    800031b8:	ff349ae3          	bne	s1,s3,800031ac <iinit+0x3a>
}
    800031bc:	70a2                	ld	ra,40(sp)
    800031be:	7402                	ld	s0,32(sp)
    800031c0:	64e2                	ld	s1,24(sp)
    800031c2:	6942                	ld	s2,16(sp)
    800031c4:	69a2                	ld	s3,8(sp)
    800031c6:	6145                	addi	sp,sp,48
    800031c8:	8082                	ret

00000000800031ca <ialloc>:
{
    800031ca:	7139                	addi	sp,sp,-64
    800031cc:	fc06                	sd	ra,56(sp)
    800031ce:	f822                	sd	s0,48(sp)
    800031d0:	0080                	addi	s0,sp,64
  for (inum = 1; inum < sb.ninodes; inum++) {
    800031d2:	0001d717          	auipc	a4,0x1d
    800031d6:	70272703          	lw	a4,1794(a4) # 800208d4 <sb+0xc>
    800031da:	4785                	li	a5,1
    800031dc:	06e7f063          	bgeu	a5,a4,8000323c <ialloc+0x72>
    800031e0:	f426                	sd	s1,40(sp)
    800031e2:	f04a                	sd	s2,32(sp)
    800031e4:	ec4e                	sd	s3,24(sp)
    800031e6:	e852                	sd	s4,16(sp)
    800031e8:	e456                	sd	s5,8(sp)
    800031ea:	e05a                	sd	s6,0(sp)
    800031ec:	8aaa                	mv	s5,a0
    800031ee:	8b2e                	mv	s6,a1
    800031f0:	4905                	li	s2,1
    bp = bread(dev, IBLOCK(inum, sb));
    800031f2:	0001da17          	auipc	s4,0x1d
    800031f6:	6d6a0a13          	addi	s4,s4,1750 # 800208c8 <sb>
    800031fa:	00495593          	srli	a1,s2,0x4
    800031fe:	018a2783          	lw	a5,24(s4)
    80003202:	9dbd                	addw	a1,a1,a5
    80003204:	8556                	mv	a0,s5
    80003206:	a69ff0ef          	jal	80002c6e <bread>
    8000320a:	84aa                	mv	s1,a0
    dip = (struct dinode *)bp->data + inum % IPB;
    8000320c:	05850993          	addi	s3,a0,88
    80003210:	00f97793          	andi	a5,s2,15
    80003214:	079a                	slli	a5,a5,0x6
    80003216:	99be                	add	s3,s3,a5
    if (dip->type == 0) { // a free inode
    80003218:	00099783          	lh	a5,0(s3)
    8000321c:	cb9d                	beqz	a5,80003252 <ialloc+0x88>
    brelse(bp);
    8000321e:	b59ff0ef          	jal	80002d76 <brelse>
  for (inum = 1; inum < sb.ninodes; inum++) {
    80003222:	0905                	addi	s2,s2,1
    80003224:	00ca2703          	lw	a4,12(s4)
    80003228:	0009079b          	sext.w	a5,s2
    8000322c:	fce7e7e3          	bltu	a5,a4,800031fa <ialloc+0x30>
    80003230:	74a2                	ld	s1,40(sp)
    80003232:	7902                	ld	s2,32(sp)
    80003234:	69e2                	ld	s3,24(sp)
    80003236:	6a42                	ld	s4,16(sp)
    80003238:	6aa2                	ld	s5,8(sp)
    8000323a:	6b02                	ld	s6,0(sp)
  printk("ialloc: no inodes\n");
    8000323c:	00004517          	auipc	a0,0x4
    80003240:	22450513          	addi	a0,a0,548 # 80007460 <etext+0x460>
    80003244:	ac6fd0ef          	jal	8000050a <printk>
  return 0;
    80003248:	4501                	li	a0,0
}
    8000324a:	70e2                	ld	ra,56(sp)
    8000324c:	7442                	ld	s0,48(sp)
    8000324e:	6121                	addi	sp,sp,64
    80003250:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80003252:	04000613          	li	a2,64
    80003256:	4581                	li	a1,0
    80003258:	854e                	mv	a0,s3
    8000325a:	a5ffd0ef          	jal	80000cb8 <memset>
      dip->type = type;
    8000325e:	01699023          	sh	s6,0(s3)
      log_write(bp); // mark it allocated on the disk
    80003262:	8526                	mv	a0,s1
    80003264:	4c7000ef          	jal	80003f2a <log_write>
      brelse(bp);
    80003268:	8526                	mv	a0,s1
    8000326a:	b0dff0ef          	jal	80002d76 <brelse>
      return iget(dev, inum);
    8000326e:	0009059b          	sext.w	a1,s2
    80003272:	8556                	mv	a0,s5
    80003274:	e53ff0ef          	jal	800030c6 <iget>
    80003278:	74a2                	ld	s1,40(sp)
    8000327a:	7902                	ld	s2,32(sp)
    8000327c:	69e2                	ld	s3,24(sp)
    8000327e:	6a42                	ld	s4,16(sp)
    80003280:	6aa2                	ld	s5,8(sp)
    80003282:	6b02                	ld	s6,0(sp)
    80003284:	b7d9                	j	8000324a <ialloc+0x80>

0000000080003286 <iupdate>:
{
    80003286:	1101                	addi	sp,sp,-32
    80003288:	ec06                	sd	ra,24(sp)
    8000328a:	e822                	sd	s0,16(sp)
    8000328c:	e426                	sd	s1,8(sp)
    8000328e:	e04a                	sd	s2,0(sp)
    80003290:	1000                	addi	s0,sp,32
    80003292:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003294:	415c                	lw	a5,4(a0)
    80003296:	0047d79b          	srliw	a5,a5,0x4
    8000329a:	0001d597          	auipc	a1,0x1d
    8000329e:	6465a583          	lw	a1,1606(a1) # 800208e0 <sb+0x18>
    800032a2:	9dbd                	addw	a1,a1,a5
    800032a4:	4108                	lw	a0,0(a0)
    800032a6:	9c9ff0ef          	jal	80002c6e <bread>
    800032aa:	892a                	mv	s2,a0
  dip = (struct dinode *)bp->data + ip->inum % IPB;
    800032ac:	05850793          	addi	a5,a0,88
    800032b0:	40d8                	lw	a4,4(s1)
    800032b2:	8b3d                	andi	a4,a4,15
    800032b4:	071a                	slli	a4,a4,0x6
    800032b6:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    800032b8:	04449703          	lh	a4,68(s1)
    800032bc:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    800032c0:	04649703          	lh	a4,70(s1)
    800032c4:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    800032c8:	04849703          	lh	a4,72(s1)
    800032cc:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    800032d0:	04a49703          	lh	a4,74(s1)
    800032d4:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    800032d8:	44f8                	lw	a4,76(s1)
    800032da:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    800032dc:	03400613          	li	a2,52
    800032e0:	05048593          	addi	a1,s1,80
    800032e4:	00c78513          	addi	a0,a5,12
    800032e8:	a2dfd0ef          	jal	80000d14 <memmove>
  log_write(bp);
    800032ec:	854a                	mv	a0,s2
    800032ee:	43d000ef          	jal	80003f2a <log_write>
  brelse(bp);
    800032f2:	854a                	mv	a0,s2
    800032f4:	a83ff0ef          	jal	80002d76 <brelse>
}
    800032f8:	60e2                	ld	ra,24(sp)
    800032fa:	6442                	ld	s0,16(sp)
    800032fc:	64a2                	ld	s1,8(sp)
    800032fe:	6902                	ld	s2,0(sp)
    80003300:	6105                	addi	sp,sp,32
    80003302:	8082                	ret

0000000080003304 <idup>:
{
    80003304:	1101                	addi	sp,sp,-32
    80003306:	ec06                	sd	ra,24(sp)
    80003308:	e822                	sd	s0,16(sp)
    8000330a:	e426                	sd	s1,8(sp)
    8000330c:	1000                	addi	s0,sp,32
    8000330e:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003310:	0001d517          	auipc	a0,0x1d
    80003314:	5d850513          	addi	a0,a0,1496 # 800208e8 <itable>
    80003318:	8b9fd0ef          	jal	80000bd0 <acquire>
  ip->ref++;
    8000331c:	449c                	lw	a5,8(s1)
    8000331e:	2785                	addiw	a5,a5,1
    80003320:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003322:	0001d517          	auipc	a0,0x1d
    80003326:	5c650513          	addi	a0,a0,1478 # 800208e8 <itable>
    8000332a:	933fd0ef          	jal	80000c5c <release>
}
    8000332e:	8526                	mv	a0,s1
    80003330:	60e2                	ld	ra,24(sp)
    80003332:	6442                	ld	s0,16(sp)
    80003334:	64a2                	ld	s1,8(sp)
    80003336:	6105                	addi	sp,sp,32
    80003338:	8082                	ret

000000008000333a <ilock>:
{
    8000333a:	1101                	addi	sp,sp,-32
    8000333c:	ec06                	sd	ra,24(sp)
    8000333e:	e822                	sd	s0,16(sp)
    80003340:	e426                	sd	s1,8(sp)
    80003342:	1000                	addi	s0,sp,32
  if (ip == 0 || ip->ref < 1)
    80003344:	cd19                	beqz	a0,80003362 <ilock+0x28>
    80003346:	84aa                	mv	s1,a0
    80003348:	451c                	lw	a5,8(a0)
    8000334a:	00f05c63          	blez	a5,80003362 <ilock+0x28>
  acquiresleep(&ip->lock);
    8000334e:	0541                	addi	a0,a0,16
    80003350:	543000ef          	jal	80004092 <acquiresleep>
  if (ip->valid == 0) {
    80003354:	40bc                	lw	a5,64(s1)
    80003356:	cf89                	beqz	a5,80003370 <ilock+0x36>
}
    80003358:	60e2                	ld	ra,24(sp)
    8000335a:	6442                	ld	s0,16(sp)
    8000335c:	64a2                	ld	s1,8(sp)
    8000335e:	6105                	addi	sp,sp,32
    80003360:	8082                	ret
    80003362:	e04a                	sd	s2,0(sp)
    panic("ilock");
    80003364:	00004517          	auipc	a0,0x4
    80003368:	11450513          	addi	a0,a0,276 # 80007478 <etext+0x478>
    8000336c:	c84fd0ef          	jal	800007f0 <panic>
    80003370:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003372:	40dc                	lw	a5,4(s1)
    80003374:	0047d79b          	srliw	a5,a5,0x4
    80003378:	0001d597          	auipc	a1,0x1d
    8000337c:	5685a583          	lw	a1,1384(a1) # 800208e0 <sb+0x18>
    80003380:	9dbd                	addw	a1,a1,a5
    80003382:	4088                	lw	a0,0(s1)
    80003384:	8ebff0ef          	jal	80002c6e <bread>
    80003388:	892a                	mv	s2,a0
    dip = (struct dinode *)bp->data + ip->inum % IPB;
    8000338a:	05850593          	addi	a1,a0,88
    8000338e:	40dc                	lw	a5,4(s1)
    80003390:	8bbd                	andi	a5,a5,15
    80003392:	079a                	slli	a5,a5,0x6
    80003394:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80003396:	00059783          	lh	a5,0(a1)
    8000339a:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    8000339e:	00259783          	lh	a5,2(a1)
    800033a2:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    800033a6:	00459783          	lh	a5,4(a1)
    800033aa:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    800033ae:	00659783          	lh	a5,6(a1)
    800033b2:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    800033b6:	459c                	lw	a5,8(a1)
    800033b8:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    800033ba:	03400613          	li	a2,52
    800033be:	05b1                	addi	a1,a1,12
    800033c0:	05048513          	addi	a0,s1,80
    800033c4:	951fd0ef          	jal	80000d14 <memmove>
    brelse(bp);
    800033c8:	854a                	mv	a0,s2
    800033ca:	9adff0ef          	jal	80002d76 <brelse>
    ip->valid = 1;
    800033ce:	4785                	li	a5,1
    800033d0:	c0bc                	sw	a5,64(s1)
    if (ip->type == 0)
    800033d2:	04449783          	lh	a5,68(s1)
    800033d6:	c399                	beqz	a5,800033dc <ilock+0xa2>
    800033d8:	6902                	ld	s2,0(sp)
    800033da:	bfbd                	j	80003358 <ilock+0x1e>
      panic("ilock: no type");
    800033dc:	00004517          	auipc	a0,0x4
    800033e0:	0a450513          	addi	a0,a0,164 # 80007480 <etext+0x480>
    800033e4:	c0cfd0ef          	jal	800007f0 <panic>

00000000800033e8 <iunlock>:
{
    800033e8:	1101                	addi	sp,sp,-32
    800033ea:	ec06                	sd	ra,24(sp)
    800033ec:	e822                	sd	s0,16(sp)
    800033ee:	e426                	sd	s1,8(sp)
    800033f0:	e04a                	sd	s2,0(sp)
    800033f2:	1000                	addi	s0,sp,32
  if (ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    800033f4:	c505                	beqz	a0,8000341c <iunlock+0x34>
    800033f6:	84aa                	mv	s1,a0
    800033f8:	01050913          	addi	s2,a0,16
    800033fc:	854a                	mv	a0,s2
    800033fe:	521000ef          	jal	8000411e <holdingsleep>
    80003402:	cd09                	beqz	a0,8000341c <iunlock+0x34>
    80003404:	449c                	lw	a5,8(s1)
    80003406:	00f05b63          	blez	a5,8000341c <iunlock+0x34>
  releasesleep(&ip->lock);
    8000340a:	854a                	mv	a0,s2
    8000340c:	4db000ef          	jal	800040e6 <releasesleep>
}
    80003410:	60e2                	ld	ra,24(sp)
    80003412:	6442                	ld	s0,16(sp)
    80003414:	64a2                	ld	s1,8(sp)
    80003416:	6902                	ld	s2,0(sp)
    80003418:	6105                	addi	sp,sp,32
    8000341a:	8082                	ret
    panic("iunlock");
    8000341c:	00004517          	auipc	a0,0x4
    80003420:	07450513          	addi	a0,a0,116 # 80007490 <etext+0x490>
    80003424:	bccfd0ef          	jal	800007f0 <panic>

0000000080003428 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003428:	7179                	addi	sp,sp,-48
    8000342a:	f406                	sd	ra,40(sp)
    8000342c:	f022                	sd	s0,32(sp)
    8000342e:	ec26                	sd	s1,24(sp)
    80003430:	e84a                	sd	s2,16(sp)
    80003432:	e44e                	sd	s3,8(sp)
    80003434:	1800                	addi	s0,sp,48
    80003436:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for (i = 0; i < NDIRECT; i++) {
    80003438:	05050493          	addi	s1,a0,80
    8000343c:	08050913          	addi	s2,a0,128
    80003440:	a021                	j	80003448 <itrunc+0x20>
    80003442:	0491                	addi	s1,s1,4
    80003444:	01248b63          	beq	s1,s2,8000345a <itrunc+0x32>
    if (ip->addrs[i]) {
    80003448:	408c                	lw	a1,0(s1)
    8000344a:	dde5                	beqz	a1,80003442 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    8000344c:	0009a503          	lw	a0,0(s3)
    80003450:	a17ff0ef          	jal	80002e66 <bfree>
      ip->addrs[i] = 0;
    80003454:	0004a023          	sw	zero,0(s1)
    80003458:	b7ed                	j	80003442 <itrunc+0x1a>
    }
  }

  if (ip->addrs[NDIRECT]) {
    8000345a:	0809a583          	lw	a1,128(s3)
    8000345e:	ed89                	bnez	a1,80003478 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003460:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003464:	854e                	mv	a0,s3
    80003466:	e21ff0ef          	jal	80003286 <iupdate>
}
    8000346a:	70a2                	ld	ra,40(sp)
    8000346c:	7402                	ld	s0,32(sp)
    8000346e:	64e2                	ld	s1,24(sp)
    80003470:	6942                	ld	s2,16(sp)
    80003472:	69a2                	ld	s3,8(sp)
    80003474:	6145                	addi	sp,sp,48
    80003476:	8082                	ret
    80003478:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    8000347a:	0009a503          	lw	a0,0(s3)
    8000347e:	ff0ff0ef          	jal	80002c6e <bread>
    80003482:	8a2a                	mv	s4,a0
    for (j = 0; j < NINDIRECT; j++) {
    80003484:	05850493          	addi	s1,a0,88
    80003488:	45850913          	addi	s2,a0,1112
    8000348c:	a021                	j	80003494 <itrunc+0x6c>
    8000348e:	0491                	addi	s1,s1,4
    80003490:	01248963          	beq	s1,s2,800034a2 <itrunc+0x7a>
      if (a[j])
    80003494:	408c                	lw	a1,0(s1)
    80003496:	dde5                	beqz	a1,8000348e <itrunc+0x66>
        bfree(ip->dev, a[j]);
    80003498:	0009a503          	lw	a0,0(s3)
    8000349c:	9cbff0ef          	jal	80002e66 <bfree>
    800034a0:	b7fd                	j	8000348e <itrunc+0x66>
    brelse(bp);
    800034a2:	8552                	mv	a0,s4
    800034a4:	8d3ff0ef          	jal	80002d76 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    800034a8:	0809a583          	lw	a1,128(s3)
    800034ac:	0009a503          	lw	a0,0(s3)
    800034b0:	9b7ff0ef          	jal	80002e66 <bfree>
    ip->addrs[NDIRECT] = 0;
    800034b4:	0809a023          	sw	zero,128(s3)
    800034b8:	6a02                	ld	s4,0(sp)
    800034ba:	b75d                	j	80003460 <itrunc+0x38>

00000000800034bc <iput>:
{
    800034bc:	7179                	addi	sp,sp,-48
    800034be:	f406                	sd	ra,40(sp)
    800034c0:	f022                	sd	s0,32(sp)
    800034c2:	ec26                	sd	s1,24(sp)
    800034c4:	1800                	addi	s0,sp,48
    800034c6:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800034c8:	0001d517          	auipc	a0,0x1d
    800034cc:	42050513          	addi	a0,a0,1056 # 800208e8 <itable>
    800034d0:	f00fd0ef          	jal	80000bd0 <acquire>
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    800034d4:	449c                	lw	a5,8(s1)
    800034d6:	4705                	li	a4,1
    800034d8:	00e78f63          	beq	a5,a4,800034f6 <iput+0x3a>
  ip->ref--;
    800034dc:	37fd                	addiw	a5,a5,-1
    800034de:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800034e0:	0001d517          	auipc	a0,0x1d
    800034e4:	40850513          	addi	a0,a0,1032 # 800208e8 <itable>
    800034e8:	f74fd0ef          	jal	80000c5c <release>
}
    800034ec:	70a2                	ld	ra,40(sp)
    800034ee:	7402                	ld	s0,32(sp)
    800034f0:	64e2                	ld	s1,24(sp)
    800034f2:	6145                	addi	sp,sp,48
    800034f4:	8082                	ret
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    800034f6:	40b8                	lw	a4,64(s1)
    800034f8:	d375                	beqz	a4,800034dc <iput+0x20>
    800034fa:	e84a                	sd	s2,16(sp)
    800034fc:	e052                	sd	s4,0(sp)
  uint dev = ip->dev, inum = ip->inum;
    800034fe:	0004aa03          	lw	s4,0(s1)
    80003502:	0044a903          	lw	s2,4(s1)
  if (last) {
    80003506:	04a49703          	lh	a4,74(s1)
    8000350a:	ef35                	bnez	a4,80003586 <iput+0xca>
    8000350c:	e44e                	sd	s3,8(sp)
    acquiresleep(&ip->lock);
    8000350e:	01048993          	addi	s3,s1,16
    80003512:	854e                	mv	a0,s3
    80003514:	37f000ef          	jal	80004092 <acquiresleep>
    release(&itable.lock);
    80003518:	0001d517          	auipc	a0,0x1d
    8000351c:	3d050513          	addi	a0,a0,976 # 800208e8 <itable>
    80003520:	f3cfd0ef          	jal	80000c5c <release>
    itrunc(ip); // free the data blocks (type stays nonzero on disk)
    80003524:	8526                	mv	a0,s1
    80003526:	f03ff0ef          	jal	80003428 <itrunc>
    ip->valid = 0;
    8000352a:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    8000352e:	854e                	mv	a0,s3
    80003530:	3b7000ef          	jal	800040e6 <releasesleep>
    acquire(&itable.lock);
    80003534:	0001d517          	auipc	a0,0x1d
    80003538:	3b450513          	addi	a0,a0,948 # 800208e8 <itable>
    8000353c:	e94fd0ef          	jal	80000bd0 <acquire>
  ip->ref--;
    80003540:	449c                	lw	a5,8(s1)
    80003542:	37fd                	addiw	a5,a5,-1
    80003544:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003546:	0001d517          	auipc	a0,0x1d
    8000354a:	3a250513          	addi	a0,a0,930 # 800208e8 <itable>
    8000354e:	f0efd0ef          	jal	80000c5c <release>
  struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003552:	0049559b          	srliw	a1,s2,0x4
    80003556:	0001d797          	auipc	a5,0x1d
    8000355a:	38a7a783          	lw	a5,906(a5) # 800208e0 <sb+0x18>
    8000355e:	9dbd                	addw	a1,a1,a5
    80003560:	8552                	mv	a0,s4
    80003562:	f0cff0ef          	jal	80002c6e <bread>
    80003566:	84aa                	mv	s1,a0
  struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003568:	00f97913          	andi	s2,s2,15
  dip->type = 0;
    8000356c:	091a                	slli	s2,s2,0x6
    8000356e:	992a                	add	s2,s2,a0
    80003570:	04091c23          	sh	zero,88(s2)
  log_write(bp);
    80003574:	1b7000ef          	jal	80003f2a <log_write>
  brelse(bp);
    80003578:	8526                	mv	a0,s1
    8000357a:	ffcff0ef          	jal	80002d76 <brelse>
}
    8000357e:	6942                	ld	s2,16(sp)
    80003580:	69a2                	ld	s3,8(sp)
    80003582:	6a02                	ld	s4,0(sp)
    80003584:	b7a5                	j	800034ec <iput+0x30>
    80003586:	6942                	ld	s2,16(sp)
    80003588:	6a02                	ld	s4,0(sp)
    8000358a:	bf89                	j	800034dc <iput+0x20>

000000008000358c <iunlockput>:
{
    8000358c:	1101                	addi	sp,sp,-32
    8000358e:	ec06                	sd	ra,24(sp)
    80003590:	e822                	sd	s0,16(sp)
    80003592:	e426                	sd	s1,8(sp)
    80003594:	1000                	addi	s0,sp,32
    80003596:	84aa                	mv	s1,a0
  iunlock(ip);
    80003598:	e51ff0ef          	jal	800033e8 <iunlock>
  iput(ip);
    8000359c:	8526                	mv	a0,s1
    8000359e:	f1fff0ef          	jal	800034bc <iput>
}
    800035a2:	60e2                	ld	ra,24(sp)
    800035a4:	6442                	ld	s0,16(sp)
    800035a6:	64a2                	ld	s1,8(sp)
    800035a8:	6105                	addi	sp,sp,32
    800035aa:	8082                	ret

00000000800035ac <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800035ac:	0001d717          	auipc	a4,0x1d
    800035b0:	32872703          	lw	a4,808(a4) # 800208d4 <sb+0xc>
    800035b4:	4785                	li	a5,1
    800035b6:	0ae7ff63          	bgeu	a5,a4,80003674 <ireclaim+0xc8>
{
    800035ba:	7139                	addi	sp,sp,-64
    800035bc:	fc06                	sd	ra,56(sp)
    800035be:	f822                	sd	s0,48(sp)
    800035c0:	f426                	sd	s1,40(sp)
    800035c2:	f04a                	sd	s2,32(sp)
    800035c4:	ec4e                	sd	s3,24(sp)
    800035c6:	e852                	sd	s4,16(sp)
    800035c8:	e456                	sd	s5,8(sp)
    800035ca:	e05a                	sd	s6,0(sp)
    800035cc:	0080                	addi	s0,sp,64
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800035ce:	4485                	li	s1,1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800035d0:	00050a1b          	sext.w	s4,a0
    800035d4:	0001da97          	auipc	s5,0x1d
    800035d8:	2f4a8a93          	addi	s5,s5,756 # 800208c8 <sb>
      printk("ireclaim: orphaned inode %d\n", inum);
    800035dc:	00004b17          	auipc	s6,0x4
    800035e0:	ebcb0b13          	addi	s6,s6,-324 # 80007498 <etext+0x498>
    800035e4:	a099                	j	8000362a <ireclaim+0x7e>
    800035e6:	85ce                	mv	a1,s3
    800035e8:	855a                	mv	a0,s6
    800035ea:	f21fc0ef          	jal	8000050a <printk>
      ip = iget(dev, inum);
    800035ee:	85ce                	mv	a1,s3
    800035f0:	8552                	mv	a0,s4
    800035f2:	ad5ff0ef          	jal	800030c6 <iget>
    800035f6:	89aa                	mv	s3,a0
    brelse(bp);
    800035f8:	854a                	mv	a0,s2
    800035fa:	f7cff0ef          	jal	80002d76 <brelse>
    if (ip) {
    800035fe:	00098f63          	beqz	s3,8000361c <ireclaim+0x70>
      begin_op();
    80003602:	782000ef          	jal	80003d84 <begin_op>
      ilock(ip);
    80003606:	854e                	mv	a0,s3
    80003608:	d33ff0ef          	jal	8000333a <ilock>
      iunlock(ip);
    8000360c:	854e                	mv	a0,s3
    8000360e:	ddbff0ef          	jal	800033e8 <iunlock>
      iput(ip);
    80003612:	854e                	mv	a0,s3
    80003614:	ea9ff0ef          	jal	800034bc <iput>
      end_op();
    80003618:	7f2000ef          	jal	80003e0a <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000361c:	0485                	addi	s1,s1,1
    8000361e:	00caa703          	lw	a4,12(s5)
    80003622:	0004879b          	sext.w	a5,s1
    80003626:	02e7fd63          	bgeu	a5,a4,80003660 <ireclaim+0xb4>
    8000362a:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    8000362e:	0044d593          	srli	a1,s1,0x4
    80003632:	018aa783          	lw	a5,24(s5)
    80003636:	9dbd                	addw	a1,a1,a5
    80003638:	8552                	mv	a0,s4
    8000363a:	e34ff0ef          	jal	80002c6e <bread>
    8000363e:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003640:	05850793          	addi	a5,a0,88
    80003644:	00f9f713          	andi	a4,s3,15
    80003648:	071a                	slli	a4,a4,0x6
    8000364a:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) { // is an orphaned inode
    8000364c:	00079703          	lh	a4,0(a5)
    80003650:	c701                	beqz	a4,80003658 <ireclaim+0xac>
    80003652:	00679783          	lh	a5,6(a5)
    80003656:	dbc1                	beqz	a5,800035e6 <ireclaim+0x3a>
    brelse(bp);
    80003658:	854a                	mv	a0,s2
    8000365a:	f1cff0ef          	jal	80002d76 <brelse>
    if (ip) {
    8000365e:	bf7d                	j	8000361c <ireclaim+0x70>
}
    80003660:	70e2                	ld	ra,56(sp)
    80003662:	7442                	ld	s0,48(sp)
    80003664:	74a2                	ld	s1,40(sp)
    80003666:	7902                	ld	s2,32(sp)
    80003668:	69e2                	ld	s3,24(sp)
    8000366a:	6a42                	ld	s4,16(sp)
    8000366c:	6aa2                	ld	s5,8(sp)
    8000366e:	6b02                	ld	s6,0(sp)
    80003670:	6121                	addi	sp,sp,64
    80003672:	8082                	ret
    80003674:	8082                	ret

0000000080003676 <fsinit>:
{
    80003676:	7179                	addi	sp,sp,-48
    80003678:	f406                	sd	ra,40(sp)
    8000367a:	f022                	sd	s0,32(sp)
    8000367c:	ec26                	sd	s1,24(sp)
    8000367e:	e84a                	sd	s2,16(sp)
    80003680:	e44e                	sd	s3,8(sp)
    80003682:	1800                	addi	s0,sp,48
    80003684:	84aa                	mv	s1,a0
  bp = bread(dev, 1);
    80003686:	4585                	li	a1,1
    80003688:	de6ff0ef          	jal	80002c6e <bread>
    8000368c:	892a                	mv	s2,a0
  memmove(sb, bp->data, sizeof(*sb));
    8000368e:	0001d997          	auipc	s3,0x1d
    80003692:	23a98993          	addi	s3,s3,570 # 800208c8 <sb>
    80003696:	02000613          	li	a2,32
    8000369a:	05850593          	addi	a1,a0,88
    8000369e:	854e                	mv	a0,s3
    800036a0:	e74fd0ef          	jal	80000d14 <memmove>
  brelse(bp);
    800036a4:	854a                	mv	a0,s2
    800036a6:	ed0ff0ef          	jal	80002d76 <brelse>
  if (sb.magic != FSMAGIC)
    800036aa:	0009a703          	lw	a4,0(s3)
    800036ae:	102037b7          	lui	a5,0x10203
    800036b2:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    800036b6:	02f71363          	bne	a4,a5,800036dc <fsinit+0x66>
  initlog(dev, &sb);
    800036ba:	0001d597          	auipc	a1,0x1d
    800036be:	20e58593          	addi	a1,a1,526 # 800208c8 <sb>
    800036c2:	8526                	mv	a0,s1
    800036c4:	642000ef          	jal	80003d06 <initlog>
  ireclaim(dev);
    800036c8:	8526                	mv	a0,s1
    800036ca:	ee3ff0ef          	jal	800035ac <ireclaim>
}
    800036ce:	70a2                	ld	ra,40(sp)
    800036d0:	7402                	ld	s0,32(sp)
    800036d2:	64e2                	ld	s1,24(sp)
    800036d4:	6942                	ld	s2,16(sp)
    800036d6:	69a2                	ld	s3,8(sp)
    800036d8:	6145                	addi	sp,sp,48
    800036da:	8082                	ret
    panic("invalid file system");
    800036dc:	00004517          	auipc	a0,0x4
    800036e0:	ddc50513          	addi	a0,a0,-548 # 800074b8 <etext+0x4b8>
    800036e4:	90cfd0ef          	jal	800007f0 <panic>

00000000800036e8 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    800036e8:	1141                	addi	sp,sp,-16
    800036ea:	e422                	sd	s0,8(sp)
    800036ec:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    800036ee:	411c                	lw	a5,0(a0)
    800036f0:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    800036f2:	415c                	lw	a5,4(a0)
    800036f4:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    800036f6:	04451783          	lh	a5,68(a0)
    800036fa:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    800036fe:	04a51783          	lh	a5,74(a0)
    80003702:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003706:	04c56783          	lwu	a5,76(a0)
    8000370a:	e99c                	sd	a5,16(a1)
}
    8000370c:	6422                	ld	s0,8(sp)
    8000370e:	0141                	addi	sp,sp,16
    80003710:	8082                	ret

0000000080003712 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003712:	457c                	lw	a5,76(a0)
    80003714:	0ed7eb63          	bltu	a5,a3,8000380a <readi+0xf8>
{
    80003718:	7159                	addi	sp,sp,-112
    8000371a:	f486                	sd	ra,104(sp)
    8000371c:	f0a2                	sd	s0,96(sp)
    8000371e:	eca6                	sd	s1,88(sp)
    80003720:	e0d2                	sd	s4,64(sp)
    80003722:	fc56                	sd	s5,56(sp)
    80003724:	f85a                	sd	s6,48(sp)
    80003726:	f45e                	sd	s7,40(sp)
    80003728:	1880                	addi	s0,sp,112
    8000372a:	8b2a                	mv	s6,a0
    8000372c:	8bae                	mv	s7,a1
    8000372e:	8a32                	mv	s4,a2
    80003730:	84b6                	mv	s1,a3
    80003732:	8aba                	mv	s5,a4
  if (off > ip->size || off + n < off)
    80003734:	9f35                	addw	a4,a4,a3
    return 0;
    80003736:	4501                	li	a0,0
  if (off > ip->size || off + n < off)
    80003738:	0cd76063          	bltu	a4,a3,800037f8 <readi+0xe6>
    8000373c:	e4ce                	sd	s3,72(sp)
  if (off + n > ip->size)
    8000373e:	00e7f463          	bgeu	a5,a4,80003746 <readi+0x34>
    n = ip->size - off;
    80003742:	40d78abb          	subw	s5,a5,a3

  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003746:	080a8f63          	beqz	s5,800037e4 <readi+0xd2>
    8000374a:	e8ca                	sd	s2,80(sp)
    8000374c:	f062                	sd	s8,32(sp)
    8000374e:	ec66                	sd	s9,24(sp)
    80003750:	e86a                	sd	s10,16(sp)
    80003752:	e46e                	sd	s11,8(sp)
    80003754:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003756:	40000c93          	li	s9,1024
    if (either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    8000375a:	5c7d                	li	s8,-1
    8000375c:	a80d                	j	8000378e <readi+0x7c>
    8000375e:	020d1d93          	slli	s11,s10,0x20
    80003762:	020ddd93          	srli	s11,s11,0x20
    80003766:	05890613          	addi	a2,s2,88
    8000376a:	86ee                	mv	a3,s11
    8000376c:	963a                	add	a2,a2,a4
    8000376e:	85d2                	mv	a1,s4
    80003770:	855e                	mv	a0,s7
    80003772:	b31fe0ef          	jal	800022a2 <either_copyout>
    80003776:	05850763          	beq	a0,s8,800037c4 <readi+0xb2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    8000377a:	854a                	mv	a0,s2
    8000377c:	dfaff0ef          	jal	80002d76 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003780:	013d09bb          	addw	s3,s10,s3
    80003784:	009d04bb          	addw	s1,s10,s1
    80003788:	9a6e                	add	s4,s4,s11
    8000378a:	0559f763          	bgeu	s3,s5,800037d8 <readi+0xc6>
    uint addr = bmap(ip, off / BSIZE);
    8000378e:	00a4d59b          	srliw	a1,s1,0xa
    80003792:	855a                	mv	a0,s6
    80003794:	85fff0ef          	jal	80002ff2 <bmap>
    80003798:	0005059b          	sext.w	a1,a0
    if (addr == 0)
    8000379c:	c5b1                	beqz	a1,800037e8 <readi+0xd6>
    bp = bread(ip->dev, addr);
    8000379e:	000b2503          	lw	a0,0(s6)
    800037a2:	cccff0ef          	jal	80002c6e <bread>
    800037a6:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    800037a8:	3ff4f713          	andi	a4,s1,1023
    800037ac:	40ec87bb          	subw	a5,s9,a4
    800037b0:	413a86bb          	subw	a3,s5,s3
    800037b4:	8d3e                	mv	s10,a5
    800037b6:	2781                	sext.w	a5,a5
    800037b8:	0006861b          	sext.w	a2,a3
    800037bc:	faf671e3          	bgeu	a2,a5,8000375e <readi+0x4c>
    800037c0:	8d36                	mv	s10,a3
    800037c2:	bf71                	j	8000375e <readi+0x4c>
      brelse(bp);
    800037c4:	854a                	mv	a0,s2
    800037c6:	db0ff0ef          	jal	80002d76 <brelse>
      tot = -1;
    800037ca:	59fd                	li	s3,-1
      break;
    800037cc:	6946                	ld	s2,80(sp)
    800037ce:	7c02                	ld	s8,32(sp)
    800037d0:	6ce2                	ld	s9,24(sp)
    800037d2:	6d42                	ld	s10,16(sp)
    800037d4:	6da2                	ld	s11,8(sp)
    800037d6:	a831                	j	800037f2 <readi+0xe0>
    800037d8:	6946                	ld	s2,80(sp)
    800037da:	7c02                	ld	s8,32(sp)
    800037dc:	6ce2                	ld	s9,24(sp)
    800037de:	6d42                	ld	s10,16(sp)
    800037e0:	6da2                	ld	s11,8(sp)
    800037e2:	a801                	j	800037f2 <readi+0xe0>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    800037e4:	89d6                	mv	s3,s5
    800037e6:	a031                	j	800037f2 <readi+0xe0>
    800037e8:	6946                	ld	s2,80(sp)
    800037ea:	7c02                	ld	s8,32(sp)
    800037ec:	6ce2                	ld	s9,24(sp)
    800037ee:	6d42                	ld	s10,16(sp)
    800037f0:	6da2                	ld	s11,8(sp)
  }
  return tot;
    800037f2:	0009851b          	sext.w	a0,s3
    800037f6:	69a6                	ld	s3,72(sp)
}
    800037f8:	70a6                	ld	ra,104(sp)
    800037fa:	7406                	ld	s0,96(sp)
    800037fc:	64e6                	ld	s1,88(sp)
    800037fe:	6a06                	ld	s4,64(sp)
    80003800:	7ae2                	ld	s5,56(sp)
    80003802:	7b42                	ld	s6,48(sp)
    80003804:	7ba2                	ld	s7,40(sp)
    80003806:	6165                	addi	sp,sp,112
    80003808:	8082                	ret
    return 0;
    8000380a:	4501                	li	a0,0
}
    8000380c:	8082                	ret

000000008000380e <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    8000380e:	457c                	lw	a5,76(a0)
    80003810:	10d7e363          	bltu	a5,a3,80003916 <writei+0x108>
{
    80003814:	7159                	addi	sp,sp,-112
    80003816:	f486                	sd	ra,104(sp)
    80003818:	f0a2                	sd	s0,96(sp)
    8000381a:	e8ca                	sd	s2,80(sp)
    8000381c:	e0d2                	sd	s4,64(sp)
    8000381e:	fc56                	sd	s5,56(sp)
    80003820:	f85a                	sd	s6,48(sp)
    80003822:	f45e                	sd	s7,40(sp)
    80003824:	1880                	addi	s0,sp,112
    80003826:	8aaa                	mv	s5,a0
    80003828:	8bae                	mv	s7,a1
    8000382a:	8a32                	mv	s4,a2
    8000382c:	8936                	mv	s2,a3
    8000382e:	8b3a                	mv	s6,a4
  if (off > ip->size || off + n < off)
    80003830:	00e687bb          	addw	a5,a3,a4
    80003834:	0ed7e363          	bltu	a5,a3,8000391a <writei+0x10c>
    return -1;
  if (off + n > MAXFILE * BSIZE)
    80003838:	00043737          	lui	a4,0x43
    8000383c:	0ef76163          	bltu	a4,a5,8000391e <writei+0x110>
    80003840:	e4ce                	sd	s3,72(sp)
    return -1;

  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003842:	0c0b0263          	beqz	s6,80003906 <writei+0xf8>
    80003846:	eca6                	sd	s1,88(sp)
    80003848:	f062                	sd	s8,32(sp)
    8000384a:	ec66                	sd	s9,24(sp)
    8000384c:	e86a                	sd	s10,16(sp)
    8000384e:	e46e                	sd	s11,8(sp)
    80003850:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003852:	40000c93          	li	s9,1024
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003856:	5c7d                	li	s8,-1
    80003858:	a825                	j	80003890 <writei+0x82>
    8000385a:	020d1d93          	slli	s11,s10,0x20
    8000385e:	020ddd93          	srli	s11,s11,0x20
    80003862:	05848513          	addi	a0,s1,88
    80003866:	86ee                	mv	a3,s11
    80003868:	8652                	mv	a2,s4
    8000386a:	85de                	mv	a1,s7
    8000386c:	953a                	add	a0,a0,a4
    8000386e:	a81fe0ef          	jal	800022ee <either_copyin>
    80003872:	05850a63          	beq	a0,s8,800038c6 <writei+0xb8>
      // Might have partially updated the block, so we need to log it.
      log_write(bp);
      brelse(bp);
      break;
    }
    log_write(bp);
    80003876:	8526                	mv	a0,s1
    80003878:	6b2000ef          	jal	80003f2a <log_write>
    brelse(bp);
    8000387c:	8526                	mv	a0,s1
    8000387e:	cf8ff0ef          	jal	80002d76 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003882:	013d09bb          	addw	s3,s10,s3
    80003886:	012d093b          	addw	s2,s10,s2
    8000388a:	9a6e                	add	s4,s4,s11
    8000388c:	0569f363          	bgeu	s3,s6,800038d2 <writei+0xc4>
    uint addr = bmap(ip, off / BSIZE);
    80003890:	00a9559b          	srliw	a1,s2,0xa
    80003894:	8556                	mv	a0,s5
    80003896:	f5cff0ef          	jal	80002ff2 <bmap>
    8000389a:	0005059b          	sext.w	a1,a0
    if (addr == 0)
    8000389e:	c995                	beqz	a1,800038d2 <writei+0xc4>
    bp = bread(ip->dev, addr);
    800038a0:	000aa503          	lw	a0,0(s5)
    800038a4:	bcaff0ef          	jal	80002c6e <bread>
    800038a8:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    800038aa:	3ff97713          	andi	a4,s2,1023
    800038ae:	40ec87bb          	subw	a5,s9,a4
    800038b2:	413b06bb          	subw	a3,s6,s3
    800038b6:	8d3e                	mv	s10,a5
    800038b8:	2781                	sext.w	a5,a5
    800038ba:	0006861b          	sext.w	a2,a3
    800038be:	f8f67ee3          	bgeu	a2,a5,8000385a <writei+0x4c>
    800038c2:	8d36                	mv	s10,a3
    800038c4:	bf59                	j	8000385a <writei+0x4c>
      log_write(bp);
    800038c6:	8526                	mv	a0,s1
    800038c8:	662000ef          	jal	80003f2a <log_write>
      brelse(bp);
    800038cc:	8526                	mv	a0,s1
    800038ce:	ca8ff0ef          	jal	80002d76 <brelse>
  }

  if (off > ip->size)
    800038d2:	04caa783          	lw	a5,76(s5)
    800038d6:	0327fa63          	bgeu	a5,s2,8000390a <writei+0xfc>
    ip->size = off;
    800038da:	052aa623          	sw	s2,76(s5)
    800038de:	64e6                	ld	s1,88(sp)
    800038e0:	7c02                	ld	s8,32(sp)
    800038e2:	6ce2                	ld	s9,24(sp)
    800038e4:	6d42                	ld	s10,16(sp)
    800038e6:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    800038e8:	8556                	mv	a0,s5
    800038ea:	99dff0ef          	jal	80003286 <iupdate>

  return tot;
    800038ee:	0009851b          	sext.w	a0,s3
    800038f2:	69a6                	ld	s3,72(sp)
}
    800038f4:	70a6                	ld	ra,104(sp)
    800038f6:	7406                	ld	s0,96(sp)
    800038f8:	6946                	ld	s2,80(sp)
    800038fa:	6a06                	ld	s4,64(sp)
    800038fc:	7ae2                	ld	s5,56(sp)
    800038fe:	7b42                	ld	s6,48(sp)
    80003900:	7ba2                	ld	s7,40(sp)
    80003902:	6165                	addi	sp,sp,112
    80003904:	8082                	ret
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003906:	89da                	mv	s3,s6
    80003908:	b7c5                	j	800038e8 <writei+0xda>
    8000390a:	64e6                	ld	s1,88(sp)
    8000390c:	7c02                	ld	s8,32(sp)
    8000390e:	6ce2                	ld	s9,24(sp)
    80003910:	6d42                	ld	s10,16(sp)
    80003912:	6da2                	ld	s11,8(sp)
    80003914:	bfd1                	j	800038e8 <writei+0xda>
    return -1;
    80003916:	557d                	li	a0,-1
}
    80003918:	8082                	ret
    return -1;
    8000391a:	557d                	li	a0,-1
    8000391c:	bfe1                	j	800038f4 <writei+0xe6>
    return -1;
    8000391e:	557d                	li	a0,-1
    80003920:	bfd1                	j	800038f4 <writei+0xe6>

0000000080003922 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003922:	1141                	addi	sp,sp,-16
    80003924:	e406                	sd	ra,8(sp)
    80003926:	e022                	sd	s0,0(sp)
    80003928:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    8000392a:	4639                	li	a2,14
    8000392c:	c58fd0ef          	jal	80000d84 <strncmp>
}
    80003930:	60a2                	ld	ra,8(sp)
    80003932:	6402                	ld	s0,0(sp)
    80003934:	0141                	addi	sp,sp,16
    80003936:	8082                	ret

0000000080003938 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode *
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003938:	7139                	addi	sp,sp,-64
    8000393a:	fc06                	sd	ra,56(sp)
    8000393c:	f822                	sd	s0,48(sp)
    8000393e:	f426                	sd	s1,40(sp)
    80003940:	f04a                	sd	s2,32(sp)
    80003942:	ec4e                	sd	s3,24(sp)
    80003944:	e852                	sd	s4,16(sp)
    80003946:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if (dp->type != T_DIR)
    80003948:	04451703          	lh	a4,68(a0)
    8000394c:	4785                	li	a5,1
    8000394e:	00f71a63          	bne	a4,a5,80003962 <dirlookup+0x2a>
    80003952:	892a                	mv	s2,a0
    80003954:	89ae                	mv	s3,a1
    80003956:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003958:	457c                	lw	a5,76(a0)
    8000395a:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    8000395c:	4501                	li	a0,0
  for (off = 0; off < dp->size; off += sizeof(de)) {
    8000395e:	e39d                	bnez	a5,80003984 <dirlookup+0x4c>
    80003960:	a095                	j	800039c4 <dirlookup+0x8c>
    panic("dirlookup not DIR");
    80003962:	00004517          	auipc	a0,0x4
    80003966:	b6e50513          	addi	a0,a0,-1170 # 800074d0 <etext+0x4d0>
    8000396a:	e87fc0ef          	jal	800007f0 <panic>
      panic("dirlookup read");
    8000396e:	00004517          	auipc	a0,0x4
    80003972:	b7a50513          	addi	a0,a0,-1158 # 800074e8 <etext+0x4e8>
    80003976:	e7bfc0ef          	jal	800007f0 <panic>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    8000397a:	24c1                	addiw	s1,s1,16
    8000397c:	04c92783          	lw	a5,76(s2)
    80003980:	04f4f163          	bgeu	s1,a5,800039c2 <dirlookup+0x8a>
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003984:	4741                	li	a4,16
    80003986:	86a6                	mv	a3,s1
    80003988:	fc040613          	addi	a2,s0,-64
    8000398c:	4581                	li	a1,0
    8000398e:	854a                	mv	a0,s2
    80003990:	d83ff0ef          	jal	80003712 <readi>
    80003994:	47c1                	li	a5,16
    80003996:	fcf51ce3          	bne	a0,a5,8000396e <dirlookup+0x36>
    if (de.inum == 0)
    8000399a:	fc045783          	lhu	a5,-64(s0)
    8000399e:	dff1                	beqz	a5,8000397a <dirlookup+0x42>
    if (namecmp(name, de.name) == 0) {
    800039a0:	fc240593          	addi	a1,s0,-62
    800039a4:	854e                	mv	a0,s3
    800039a6:	f7dff0ef          	jal	80003922 <namecmp>
    800039aa:	f961                	bnez	a0,8000397a <dirlookup+0x42>
      if (poff)
    800039ac:	000a0463          	beqz	s4,800039b4 <dirlookup+0x7c>
        *poff = off;
    800039b0:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    800039b4:	fc045583          	lhu	a1,-64(s0)
    800039b8:	00092503          	lw	a0,0(s2)
    800039bc:	f0aff0ef          	jal	800030c6 <iget>
    800039c0:	a011                	j	800039c4 <dirlookup+0x8c>
  return 0;
    800039c2:	4501                	li	a0,0
}
    800039c4:	70e2                	ld	ra,56(sp)
    800039c6:	7442                	ld	s0,48(sp)
    800039c8:	74a2                	ld	s1,40(sp)
    800039ca:	7902                	ld	s2,32(sp)
    800039cc:	69e2                	ld	s3,24(sp)
    800039ce:	6a42                	ld	s4,16(sp)
    800039d0:	6121                	addi	sp,sp,64
    800039d2:	8082                	ret

00000000800039d4 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode *
namex(char *path, int nameiparent, char *name)
{
    800039d4:	711d                	addi	sp,sp,-96
    800039d6:	ec86                	sd	ra,88(sp)
    800039d8:	e8a2                	sd	s0,80(sp)
    800039da:	e4a6                	sd	s1,72(sp)
    800039dc:	e0ca                	sd	s2,64(sp)
    800039de:	fc4e                	sd	s3,56(sp)
    800039e0:	f852                	sd	s4,48(sp)
    800039e2:	f456                	sd	s5,40(sp)
    800039e4:	f05a                	sd	s6,32(sp)
    800039e6:	ec5e                	sd	s7,24(sp)
    800039e8:	e862                	sd	s8,16(sp)
    800039ea:	e466                	sd	s9,8(sp)
    800039ec:	1080                	addi	s0,sp,96
    800039ee:	84aa                	mv	s1,a0
    800039f0:	8b2e                	mv	s6,a1
    800039f2:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if (*path == '/')
    800039f4:	00054703          	lbu	a4,0(a0)
    800039f8:	02f00793          	li	a5,47
    800039fc:	00f70e63          	beq	a4,a5,80003a18 <namex+0x44>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003a00:	f0bfd0ef          	jal	8000190a <myproc>
    80003a04:	15053503          	ld	a0,336(a0)
    80003a08:	8fdff0ef          	jal	80003304 <idup>
    80003a0c:	8a2a                	mv	s4,a0
  while (*path == '/')
    80003a0e:	02f00913          	li	s2,47
  if (len >= DIRSIZ)
    80003a12:	4c35                	li	s8,13

  while ((path = skipelem(path, name)) != 0) {
    ilock(ip);
    if (ip->type != T_DIR) {
    80003a14:	4b85                	li	s7,1
    80003a16:	a075                	j	80003ac2 <namex+0xee>
    ip = iget(ROOTDEV, ROOTINO);
    80003a18:	4585                	li	a1,1
    80003a1a:	4505                	li	a0,1
    80003a1c:	eaaff0ef          	jal	800030c6 <iget>
    80003a20:	8a2a                	mv	s4,a0
    80003a22:	b7f5                	j	80003a0e <namex+0x3a>
      iunlockput(ip);
    80003a24:	8552                	mv	a0,s4
    80003a26:	b67ff0ef          	jal	8000358c <iunlockput>
      return 0;
    80003a2a:	4a01                	li	s4,0
  if (nameiparent) {
    iput(ip);
    return 0;
  }
  return ip;
}
    80003a2c:	8552                	mv	a0,s4
    80003a2e:	60e6                	ld	ra,88(sp)
    80003a30:	6446                	ld	s0,80(sp)
    80003a32:	64a6                	ld	s1,72(sp)
    80003a34:	6906                	ld	s2,64(sp)
    80003a36:	79e2                	ld	s3,56(sp)
    80003a38:	7a42                	ld	s4,48(sp)
    80003a3a:	7aa2                	ld	s5,40(sp)
    80003a3c:	7b02                	ld	s6,32(sp)
    80003a3e:	6be2                	ld	s7,24(sp)
    80003a40:	6c42                	ld	s8,16(sp)
    80003a42:	6ca2                	ld	s9,8(sp)
    80003a44:	6125                	addi	sp,sp,96
    80003a46:	8082                	ret
      iunlockput(ip);
    80003a48:	8552                	mv	a0,s4
    80003a4a:	b43ff0ef          	jal	8000358c <iunlockput>
      return 0;
    80003a4e:	4a01                	li	s4,0
    80003a50:	bff1                	j	80003a2c <namex+0x58>
      iunlock(ip);
    80003a52:	8552                	mv	a0,s4
    80003a54:	995ff0ef          	jal	800033e8 <iunlock>
      return ip;
    80003a58:	bfd1                	j	80003a2c <namex+0x58>
      iunlockput(ip);
    80003a5a:	8552                	mv	a0,s4
    80003a5c:	b31ff0ef          	jal	8000358c <iunlockput>
      return 0;
    80003a60:	8a4e                	mv	s4,s3
    80003a62:	b7e9                	j	80003a2c <namex+0x58>
  len = path - s;
    80003a64:	40998633          	sub	a2,s3,s1
    80003a68:	00060c9b          	sext.w	s9,a2
  if (len >= DIRSIZ)
    80003a6c:	099c5363          	bge	s8,s9,80003af2 <namex+0x11e>
    memmove(name, s, DIRSIZ);
    80003a70:	4639                	li	a2,14
    80003a72:	85a6                	mv	a1,s1
    80003a74:	8556                	mv	a0,s5
    80003a76:	a9efd0ef          	jal	80000d14 <memmove>
    80003a7a:	84ce                	mv	s1,s3
  while (*path == '/')
    80003a7c:	0004c783          	lbu	a5,0(s1)
    80003a80:	09279363          	bne	a5,s2,80003b06 <namex+0x132>
    path++;
    80003a84:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003a86:	0004c783          	lbu	a5,0(s1)
    80003a8a:	ff278de3          	beq	a5,s2,80003a84 <namex+0xb0>
    ilock(ip);
    80003a8e:	8552                	mv	a0,s4
    80003a90:	8abff0ef          	jal	8000333a <ilock>
    if (ip->type != T_DIR) {
    80003a94:	044a1783          	lh	a5,68(s4)
    80003a98:	f97796e3          	bne	a5,s7,80003a24 <namex+0x50>
    if (ip->nlink == 0) {
    80003a9c:	04aa1783          	lh	a5,74(s4)
    80003aa0:	d7c5                	beqz	a5,80003a48 <namex+0x74>
    if (nameiparent && *path == '\0') {
    80003aa2:	000b0563          	beqz	s6,80003aac <namex+0xd8>
    80003aa6:	0004c783          	lbu	a5,0(s1)
    80003aaa:	d7c5                	beqz	a5,80003a52 <namex+0x7e>
    if ((next = dirlookup(ip, name, 0)) == 0) {
    80003aac:	4601                	li	a2,0
    80003aae:	85d6                	mv	a1,s5
    80003ab0:	8552                	mv	a0,s4
    80003ab2:	e87ff0ef          	jal	80003938 <dirlookup>
    80003ab6:	89aa                	mv	s3,a0
    80003ab8:	d14d                	beqz	a0,80003a5a <namex+0x86>
    iunlockput(ip);
    80003aba:	8552                	mv	a0,s4
    80003abc:	ad1ff0ef          	jal	8000358c <iunlockput>
    ip = next;
    80003ac0:	8a4e                	mv	s4,s3
  while (*path == '/')
    80003ac2:	0004c783          	lbu	a5,0(s1)
    80003ac6:	01279763          	bne	a5,s2,80003ad4 <namex+0x100>
    path++;
    80003aca:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003acc:	0004c783          	lbu	a5,0(s1)
    80003ad0:	ff278de3          	beq	a5,s2,80003aca <namex+0xf6>
  if (*path == 0)
    80003ad4:	cb95                	beqz	a5,80003b08 <namex+0x134>
  while (*path != '/' && *path != 0)
    80003ad6:	0004c783          	lbu	a5,0(s1)
    80003ada:	89a6                	mv	s3,s1
  len = path - s;
    80003adc:	4c81                	li	s9,0
    80003ade:	4601                	li	a2,0
  while (*path != '/' && *path != 0)
    80003ae0:	01278963          	beq	a5,s2,80003af2 <namex+0x11e>
    80003ae4:	d3c1                	beqz	a5,80003a64 <namex+0x90>
    path++;
    80003ae6:	0985                	addi	s3,s3,1
  while (*path != '/' && *path != 0)
    80003ae8:	0009c783          	lbu	a5,0(s3)
    80003aec:	ff279ce3          	bne	a5,s2,80003ae4 <namex+0x110>
    80003af0:	bf95                	j	80003a64 <namex+0x90>
    memmove(name, s, len);
    80003af2:	2601                	sext.w	a2,a2
    80003af4:	85a6                	mv	a1,s1
    80003af6:	8556                	mv	a0,s5
    80003af8:	a1cfd0ef          	jal	80000d14 <memmove>
    name[len] = 0;
    80003afc:	9cd6                	add	s9,s9,s5
    80003afe:	000c8023          	sb	zero,0(s9) # 2000 <_entry-0x7fffe000>
    80003b02:	84ce                	mv	s1,s3
    80003b04:	bfa5                	j	80003a7c <namex+0xa8>
  while ((path = skipelem(path, name)) != 0) {
    80003b06:	f4c1                	bnez	s1,80003a8e <namex+0xba>
  if (nameiparent) {
    80003b08:	f20b02e3          	beqz	s6,80003a2c <namex+0x58>
    iput(ip);
    80003b0c:	8552                	mv	a0,s4
    80003b0e:	9afff0ef          	jal	800034bc <iput>
    return 0;
    80003b12:	4a01                	li	s4,0
    80003b14:	bf21                	j	80003a2c <namex+0x58>

0000000080003b16 <dirlink>:
{
    80003b16:	7139                	addi	sp,sp,-64
    80003b18:	fc06                	sd	ra,56(sp)
    80003b1a:	f822                	sd	s0,48(sp)
    80003b1c:	f04a                	sd	s2,32(sp)
    80003b1e:	ec4e                	sd	s3,24(sp)
    80003b20:	e852                	sd	s4,16(sp)
    80003b22:	0080                	addi	s0,sp,64
    80003b24:	892a                	mv	s2,a0
    80003b26:	8a2e                	mv	s4,a1
    80003b28:	89b2                	mv	s3,a2
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80003b2a:	4601                	li	a2,0
    80003b2c:	e0dff0ef          	jal	80003938 <dirlookup>
    80003b30:	e535                	bnez	a0,80003b9c <dirlink+0x86>
    80003b32:	f426                	sd	s1,40(sp)
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003b34:	04c92483          	lw	s1,76(s2)
    80003b38:	c48d                	beqz	s1,80003b62 <dirlink+0x4c>
    80003b3a:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003b3c:	4741                	li	a4,16
    80003b3e:	86a6                	mv	a3,s1
    80003b40:	fc040613          	addi	a2,s0,-64
    80003b44:	4581                	li	a1,0
    80003b46:	854a                	mv	a0,s2
    80003b48:	bcbff0ef          	jal	80003712 <readi>
    80003b4c:	47c1                	li	a5,16
    80003b4e:	04f51b63          	bne	a0,a5,80003ba4 <dirlink+0x8e>
    if (de.inum == 0)
    80003b52:	fc045783          	lhu	a5,-64(s0)
    80003b56:	c791                	beqz	a5,80003b62 <dirlink+0x4c>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003b58:	24c1                	addiw	s1,s1,16
    80003b5a:	04c92783          	lw	a5,76(s2)
    80003b5e:	fcf4efe3          	bltu	s1,a5,80003b3c <dirlink+0x26>
  strncpy(de.name, name, DIRSIZ);
    80003b62:	4639                	li	a2,14
    80003b64:	85d2                	mv	a1,s4
    80003b66:	fc240513          	addi	a0,s0,-62
    80003b6a:	a50fd0ef          	jal	80000dba <strncpy>
  de.inum = inum;
    80003b6e:	fd341023          	sh	s3,-64(s0)
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003b72:	4741                	li	a4,16
    80003b74:	86a6                	mv	a3,s1
    80003b76:	fc040613          	addi	a2,s0,-64
    80003b7a:	4581                	li	a1,0
    80003b7c:	854a                	mv	a0,s2
    80003b7e:	c91ff0ef          	jal	8000380e <writei>
    80003b82:	1541                	addi	a0,a0,-16
    80003b84:	00a03533          	snez	a0,a0
    80003b88:	40a00533          	neg	a0,a0
    80003b8c:	74a2                	ld	s1,40(sp)
}
    80003b8e:	70e2                	ld	ra,56(sp)
    80003b90:	7442                	ld	s0,48(sp)
    80003b92:	7902                	ld	s2,32(sp)
    80003b94:	69e2                	ld	s3,24(sp)
    80003b96:	6a42                	ld	s4,16(sp)
    80003b98:	6121                	addi	sp,sp,64
    80003b9a:	8082                	ret
    iput(ip);
    80003b9c:	921ff0ef          	jal	800034bc <iput>
    return -1;
    80003ba0:	557d                	li	a0,-1
    80003ba2:	b7f5                	j	80003b8e <dirlink+0x78>
      panic("dirlink read");
    80003ba4:	00004517          	auipc	a0,0x4
    80003ba8:	95450513          	addi	a0,a0,-1708 # 800074f8 <etext+0x4f8>
    80003bac:	c45fc0ef          	jal	800007f0 <panic>

0000000080003bb0 <namei>:

struct inode *
namei(char *path)
{
    80003bb0:	1101                	addi	sp,sp,-32
    80003bb2:	ec06                	sd	ra,24(sp)
    80003bb4:	e822                	sd	s0,16(sp)
    80003bb6:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003bb8:	fe040613          	addi	a2,s0,-32
    80003bbc:	4581                	li	a1,0
    80003bbe:	e17ff0ef          	jal	800039d4 <namex>
}
    80003bc2:	60e2                	ld	ra,24(sp)
    80003bc4:	6442                	ld	s0,16(sp)
    80003bc6:	6105                	addi	sp,sp,32
    80003bc8:	8082                	ret

0000000080003bca <nameiparent>:

struct inode *
nameiparent(char *path, char *name)
{
    80003bca:	1141                	addi	sp,sp,-16
    80003bcc:	e406                	sd	ra,8(sp)
    80003bce:	e022                	sd	s0,0(sp)
    80003bd0:	0800                	addi	s0,sp,16
    80003bd2:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003bd4:	4585                	li	a1,1
    80003bd6:	dffff0ef          	jal	800039d4 <namex>
}
    80003bda:	60a2                	ld	ra,8(sp)
    80003bdc:	6402                	ld	s0,0(sp)
    80003bde:	0141                	addi	sp,sp,16
    80003be0:	8082                	ret

0000000080003be2 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003be2:	1101                	addi	sp,sp,-32
    80003be4:	ec06                	sd	ra,24(sp)
    80003be6:	e822                	sd	s0,16(sp)
    80003be8:	e426                	sd	s1,8(sp)
    80003bea:	e04a                	sd	s2,0(sp)
    80003bec:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003bee:	0001e917          	auipc	s2,0x1e
    80003bf2:	7a290913          	addi	s2,s2,1954 # 80022390 <log>
    80003bf6:	01892583          	lw	a1,24(s2)
    80003bfa:	02492503          	lw	a0,36(s2)
    80003bfe:	870ff0ef          	jal	80002c6e <bread>
    80003c02:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *)(buf->data);
  int i;
  hb->n = log.lh.n;
    80003c04:	02c92603          	lw	a2,44(s2)
    80003c08:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003c0a:	00c05f63          	blez	a2,80003c28 <write_head+0x46>
    80003c0e:	0001e717          	auipc	a4,0x1e
    80003c12:	7b270713          	addi	a4,a4,1970 # 800223c0 <log+0x30>
    80003c16:	87aa                	mv	a5,a0
    80003c18:	060a                	slli	a2,a2,0x2
    80003c1a:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003c1c:	4314                	lw	a3,0(a4)
    80003c1e:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003c20:	0711                	addi	a4,a4,4
    80003c22:	0791                	addi	a5,a5,4
    80003c24:	fec79ce3          	bne	a5,a2,80003c1c <write_head+0x3a>
  }
  bwrite(buf);
    80003c28:	8526                	mv	a0,s1
    80003c2a:	91aff0ef          	jal	80002d44 <bwrite>
  brelse(buf);
    80003c2e:	8526                	mv	a0,s1
    80003c30:	946ff0ef          	jal	80002d76 <brelse>
}
    80003c34:	60e2                	ld	ra,24(sp)
    80003c36:	6442                	ld	s0,16(sp)
    80003c38:	64a2                	ld	s1,8(sp)
    80003c3a:	6902                	ld	s2,0(sp)
    80003c3c:	6105                	addi	sp,sp,32
    80003c3e:	8082                	ret

0000000080003c40 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003c40:	0001e797          	auipc	a5,0x1e
    80003c44:	77c7a783          	lw	a5,1916(a5) # 800223bc <log+0x2c>
    80003c48:	0af05e63          	blez	a5,80003d04 <install_trans+0xc4>
{
    80003c4c:	715d                	addi	sp,sp,-80
    80003c4e:	e486                	sd	ra,72(sp)
    80003c50:	e0a2                	sd	s0,64(sp)
    80003c52:	fc26                	sd	s1,56(sp)
    80003c54:	f84a                	sd	s2,48(sp)
    80003c56:	f44e                	sd	s3,40(sp)
    80003c58:	f052                	sd	s4,32(sp)
    80003c5a:	ec56                	sd	s5,24(sp)
    80003c5c:	e85a                	sd	s6,16(sp)
    80003c5e:	e45e                	sd	s7,8(sp)
    80003c60:	0880                	addi	s0,sp,80
    80003c62:	8b2a                	mv	s6,a0
    80003c64:	0001ea97          	auipc	s5,0x1e
    80003c68:	75ca8a93          	addi	s5,s5,1884 # 800223c0 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003c6c:	4981                	li	s3,0
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003c6e:	00004b97          	auipc	s7,0x4
    80003c72:	89ab8b93          	addi	s7,s7,-1894 # 80007508 <etext+0x508>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80003c76:	0001ea17          	auipc	s4,0x1e
    80003c7a:	71aa0a13          	addi	s4,s4,1818 # 80022390 <log>
    80003c7e:	a025                	j	80003ca6 <install_trans+0x66>
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003c80:	000aa603          	lw	a2,0(s5)
    80003c84:	85ce                	mv	a1,s3
    80003c86:	855e                	mv	a0,s7
    80003c88:	883fc0ef          	jal	8000050a <printk>
    80003c8c:	a839                	j	80003caa <install_trans+0x6a>
    brelse(lbuf);
    80003c8e:	854a                	mv	a0,s2
    80003c90:	8e6ff0ef          	jal	80002d76 <brelse>
    brelse(dbuf);
    80003c94:	8526                	mv	a0,s1
    80003c96:	8e0ff0ef          	jal	80002d76 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003c9a:	2985                	addiw	s3,s3,1
    80003c9c:	0a91                	addi	s5,s5,4
    80003c9e:	02ca2783          	lw	a5,44(s4)
    80003ca2:	04f9d663          	bge	s3,a5,80003cee <install_trans+0xae>
    if (recovering) {
    80003ca6:	fc0b1de3          	bnez	s6,80003c80 <install_trans+0x40>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80003caa:	018a2583          	lw	a1,24(s4)
    80003cae:	013585bb          	addw	a1,a1,s3
    80003cb2:	2585                	addiw	a1,a1,1
    80003cb4:	024a2503          	lw	a0,36(s4)
    80003cb8:	fb7fe0ef          	jal	80002c6e <bread>
    80003cbc:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]);   // read dst
    80003cbe:	000aa583          	lw	a1,0(s5)
    80003cc2:	024a2503          	lw	a0,36(s4)
    80003cc6:	fa9fe0ef          	jal	80002c6e <bread>
    80003cca:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80003ccc:	40000613          	li	a2,1024
    80003cd0:	05890593          	addi	a1,s2,88
    80003cd4:	05850513          	addi	a0,a0,88
    80003cd8:	83cfd0ef          	jal	80000d14 <memmove>
    bwrite(dbuf);                           // write dst to disk
    80003cdc:	8526                	mv	a0,s1
    80003cde:	866ff0ef          	jal	80002d44 <bwrite>
    if (recovering == 0)
    80003ce2:	fa0b16e3          	bnez	s6,80003c8e <install_trans+0x4e>
      bunpin(dbuf);
    80003ce6:	8526                	mv	a0,s1
    80003ce8:	94aff0ef          	jal	80002e32 <bunpin>
    80003cec:	b74d                	j	80003c8e <install_trans+0x4e>
}
    80003cee:	60a6                	ld	ra,72(sp)
    80003cf0:	6406                	ld	s0,64(sp)
    80003cf2:	74e2                	ld	s1,56(sp)
    80003cf4:	7942                	ld	s2,48(sp)
    80003cf6:	79a2                	ld	s3,40(sp)
    80003cf8:	7a02                	ld	s4,32(sp)
    80003cfa:	6ae2                	ld	s5,24(sp)
    80003cfc:	6b42                	ld	s6,16(sp)
    80003cfe:	6ba2                	ld	s7,8(sp)
    80003d00:	6161                	addi	sp,sp,80
    80003d02:	8082                	ret
    80003d04:	8082                	ret

0000000080003d06 <initlog>:
{
    80003d06:	7179                	addi	sp,sp,-48
    80003d08:	f406                	sd	ra,40(sp)
    80003d0a:	f022                	sd	s0,32(sp)
    80003d0c:	ec26                	sd	s1,24(sp)
    80003d0e:	e84a                	sd	s2,16(sp)
    80003d10:	e44e                	sd	s3,8(sp)
    80003d12:	1800                	addi	s0,sp,48
    80003d14:	892a                	mv	s2,a0
    80003d16:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003d18:	0001e497          	auipc	s1,0x1e
    80003d1c:	67848493          	addi	s1,s1,1656 # 80022390 <log>
    80003d20:	00004597          	auipc	a1,0x4
    80003d24:	80858593          	addi	a1,a1,-2040 # 80007528 <etext+0x528>
    80003d28:	8526                	mv	a0,s1
    80003d2a:	e31fc0ef          	jal	80000b5a <initlock>
  log.start = sb->logstart;
    80003d2e:	0149a583          	lw	a1,20(s3)
    80003d32:	cc8c                	sw	a1,24(s1)
  log.dev = dev;
    80003d34:	0324a223          	sw	s2,36(s1)
  struct buf *buf = bread(log.dev, log.start);
    80003d38:	854a                	mv	a0,s2
    80003d3a:	f35fe0ef          	jal	80002c6e <bread>
  log.lh.n = lh->n;
    80003d3e:	4d30                	lw	a2,88(a0)
    80003d40:	d4d0                	sw	a2,44(s1)
  for (i = 0; i < log.lh.n; i++) {
    80003d42:	00c05f63          	blez	a2,80003d60 <initlog+0x5a>
    80003d46:	87aa                	mv	a5,a0
    80003d48:	0001e717          	auipc	a4,0x1e
    80003d4c:	67870713          	addi	a4,a4,1656 # 800223c0 <log+0x30>
    80003d50:	060a                	slli	a2,a2,0x2
    80003d52:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003d54:	4ff4                	lw	a3,92(a5)
    80003d56:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003d58:	0791                	addi	a5,a5,4
    80003d5a:	0711                	addi	a4,a4,4
    80003d5c:	fec79ce3          	bne	a5,a2,80003d54 <initlog+0x4e>
  brelse(buf);
    80003d60:	816ff0ef          	jal	80002d76 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003d64:	4505                	li	a0,1
    80003d66:	edbff0ef          	jal	80003c40 <install_trans>
  log.lh.n = 0;
    80003d6a:	0001e797          	auipc	a5,0x1e
    80003d6e:	6407a923          	sw	zero,1618(a5) # 800223bc <log+0x2c>
  write_head(); // clear the log
    80003d72:	e71ff0ef          	jal	80003be2 <write_head>
}
    80003d76:	70a2                	ld	ra,40(sp)
    80003d78:	7402                	ld	s0,32(sp)
    80003d7a:	64e2                	ld	s1,24(sp)
    80003d7c:	6942                	ld	s2,16(sp)
    80003d7e:	69a2                	ld	s3,8(sp)
    80003d80:	6145                	addi	sp,sp,48
    80003d82:	8082                	ret

0000000080003d84 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003d84:	1101                	addi	sp,sp,-32
    80003d86:	ec06                	sd	ra,24(sp)
    80003d88:	e822                	sd	s0,16(sp)
    80003d8a:	e426                	sd	s1,8(sp)
    80003d8c:	e04a                	sd	s2,0(sp)
    80003d8e:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003d90:	0001e517          	auipc	a0,0x1e
    80003d94:	60050513          	addi	a0,a0,1536 # 80022390 <log>
    80003d98:	e39fc0ef          	jal	80000bd0 <acquire>
  while (1) {
    if (log.committing) {
    80003d9c:	0001e497          	auipc	s1,0x1e
    80003da0:	5f448493          	addi	s1,s1,1524 # 80022390 <log>
      sleep_prepare(&log);
      release(&log.lock);
      sleep();
      acquire(&log.lock);
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80003da4:	4979                	li	s2,30
    80003da6:	a821                	j	80003dbe <begin_op+0x3a>
      sleep_prepare(&log);
    80003da8:	8526                	mv	a0,s1
    80003daa:	964fe0ef          	jal	80001f0e <sleep_prepare>
      release(&log.lock);
    80003dae:	8526                	mv	a0,s1
    80003db0:	eadfc0ef          	jal	80000c5c <release>
      sleep();
    80003db4:	996fe0ef          	jal	80001f4a <sleep>
      acquire(&log.lock);
    80003db8:	8526                	mv	a0,s1
    80003dba:	e17fc0ef          	jal	80000bd0 <acquire>
    if (log.committing) {
    80003dbe:	509c                	lw	a5,32(s1)
    80003dc0:	f7e5                	bnez	a5,80003da8 <begin_op+0x24>
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80003dc2:	4cd8                	lw	a4,28(s1)
    80003dc4:	2705                	addiw	a4,a4,1
    80003dc6:	0027179b          	slliw	a5,a4,0x2
    80003dca:	9fb9                	addw	a5,a5,a4
    80003dcc:	0017979b          	slliw	a5,a5,0x1
    80003dd0:	54d4                	lw	a3,44(s1)
    80003dd2:	9fb5                	addw	a5,a5,a3
    80003dd4:	00f95e63          	bge	s2,a5,80003df0 <begin_op+0x6c>
      // this op might exhaust log space; wait for commit.
      sleep_prepare(&log);
    80003dd8:	8526                	mv	a0,s1
    80003dda:	934fe0ef          	jal	80001f0e <sleep_prepare>
      release(&log.lock);
    80003dde:	8526                	mv	a0,s1
    80003de0:	e7dfc0ef          	jal	80000c5c <release>
      sleep();
    80003de4:	966fe0ef          	jal	80001f4a <sleep>
      acquire(&log.lock);
    80003de8:	8526                	mv	a0,s1
    80003dea:	de7fc0ef          	jal	80000bd0 <acquire>
    80003dee:	bfc1                	j	80003dbe <begin_op+0x3a>
    } else {
      log.outstanding += 1;
    80003df0:	0001e517          	auipc	a0,0x1e
    80003df4:	5a050513          	addi	a0,a0,1440 # 80022390 <log>
    80003df8:	cd58                	sw	a4,28(a0)
      release(&log.lock);
    80003dfa:	e63fc0ef          	jal	80000c5c <release>
      break;
    }
  }
}
    80003dfe:	60e2                	ld	ra,24(sp)
    80003e00:	6442                	ld	s0,16(sp)
    80003e02:	64a2                	ld	s1,8(sp)
    80003e04:	6902                	ld	s2,0(sp)
    80003e06:	6105                	addi	sp,sp,32
    80003e08:	8082                	ret

0000000080003e0a <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80003e0a:	7139                	addi	sp,sp,-64
    80003e0c:	fc06                	sd	ra,56(sp)
    80003e0e:	f822                	sd	s0,48(sp)
    80003e10:	f426                	sd	s1,40(sp)
    80003e12:	f04a                	sd	s2,32(sp)
    80003e14:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80003e16:	0001e497          	auipc	s1,0x1e
    80003e1a:	57a48493          	addi	s1,s1,1402 # 80022390 <log>
    80003e1e:	8526                	mv	a0,s1
    80003e20:	db1fc0ef          	jal	80000bd0 <acquire>
  log.outstanding -= 1;
    80003e24:	4cdc                	lw	a5,28(s1)
    80003e26:	37fd                	addiw	a5,a5,-1
    80003e28:	0007891b          	sext.w	s2,a5
    80003e2c:	ccdc                	sw	a5,28(s1)
  if (log.committing)
    80003e2e:	509c                	lw	a5,32(s1)
    80003e30:	e3b1                	bnez	a5,80003e74 <end_op+0x6a>
    panic("log.committing");
  if (log.outstanding == 0) {
    80003e32:	04091a63          	bnez	s2,80003e86 <end_op+0x7c>
    do_commit = 1;
    log.committing = 1;
    80003e36:	0001e497          	auipc	s1,0x1e
    80003e3a:	55a48493          	addi	s1,s1,1370 # 80022390 <log>
    80003e3e:	4785                	li	a5,1
    80003e40:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80003e42:	8526                	mv	a0,s1
    80003e44:	e19fc0ef          	jal	80000c5c <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80003e48:	54dc                	lw	a5,44(s1)
    80003e4a:	04f04e63          	bgtz	a5,80003ea6 <end_op+0x9c>
    acquire(&log.lock);
    80003e4e:	0001e497          	auipc	s1,0x1e
    80003e52:	54248493          	addi	s1,s1,1346 # 80022390 <log>
    80003e56:	8526                	mv	a0,s1
    80003e58:	d79fc0ef          	jal	80000bd0 <acquire>
    log.committing = 0;
    80003e5c:	0204a023          	sw	zero,32(s1)
    log.ncommit += 1;
    80003e60:	549c                	lw	a5,40(s1)
    80003e62:	2785                	addiw	a5,a5,1
    80003e64:	d49c                	sw	a5,40(s1)
    wakeup(&log);
    80003e66:	8526                	mv	a0,s1
    80003e68:	912fe0ef          	jal	80001f7a <wakeup>
    release(&log.lock);
    80003e6c:	8526                	mv	a0,s1
    80003e6e:	deffc0ef          	jal	80000c5c <release>
}
    80003e72:	a025                	j	80003e9a <end_op+0x90>
    80003e74:	ec4e                	sd	s3,24(sp)
    80003e76:	e852                	sd	s4,16(sp)
    80003e78:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80003e7a:	00003517          	auipc	a0,0x3
    80003e7e:	6b650513          	addi	a0,a0,1718 # 80007530 <etext+0x530>
    80003e82:	96ffc0ef          	jal	800007f0 <panic>
    wakeup(&log);
    80003e86:	0001e497          	auipc	s1,0x1e
    80003e8a:	50a48493          	addi	s1,s1,1290 # 80022390 <log>
    80003e8e:	8526                	mv	a0,s1
    80003e90:	8eafe0ef          	jal	80001f7a <wakeup>
  release(&log.lock);
    80003e94:	8526                	mv	a0,s1
    80003e96:	dc7fc0ef          	jal	80000c5c <release>
}
    80003e9a:	70e2                	ld	ra,56(sp)
    80003e9c:	7442                	ld	s0,48(sp)
    80003e9e:	74a2                	ld	s1,40(sp)
    80003ea0:	7902                	ld	s2,32(sp)
    80003ea2:	6121                	addi	sp,sp,64
    80003ea4:	8082                	ret
    80003ea6:	ec4e                	sd	s3,24(sp)
    80003ea8:	e852                	sd	s4,16(sp)
    80003eaa:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80003eac:	0001ea97          	auipc	s5,0x1e
    80003eb0:	514a8a93          	addi	s5,s5,1300 # 800223c0 <log+0x30>
    struct buf *to = bread(log.dev, log.start + tail + 1); // log block
    80003eb4:	0001ea17          	auipc	s4,0x1e
    80003eb8:	4dca0a13          	addi	s4,s4,1244 # 80022390 <log>
    80003ebc:	018a2583          	lw	a1,24(s4)
    80003ec0:	012585bb          	addw	a1,a1,s2
    80003ec4:	2585                	addiw	a1,a1,1
    80003ec6:	024a2503          	lw	a0,36(s4)
    80003eca:	da5fe0ef          	jal	80002c6e <bread>
    80003ece:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80003ed0:	000aa583          	lw	a1,0(s5)
    80003ed4:	024a2503          	lw	a0,36(s4)
    80003ed8:	d97fe0ef          	jal	80002c6e <bread>
    80003edc:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80003ede:	40000613          	li	a2,1024
    80003ee2:	05850593          	addi	a1,a0,88
    80003ee6:	05848513          	addi	a0,s1,88
    80003eea:	e2bfc0ef          	jal	80000d14 <memmove>
    bwrite(to); // write the log
    80003eee:	8526                	mv	a0,s1
    80003ef0:	e55fe0ef          	jal	80002d44 <bwrite>
    brelse(from);
    80003ef4:	854e                	mv	a0,s3
    80003ef6:	e81fe0ef          	jal	80002d76 <brelse>
    brelse(to);
    80003efa:	8526                	mv	a0,s1
    80003efc:	e7bfe0ef          	jal	80002d76 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003f00:	2905                	addiw	s2,s2,1
    80003f02:	0a91                	addi	s5,s5,4
    80003f04:	02ca2783          	lw	a5,44(s4)
    80003f08:	faf94ae3          	blt	s2,a5,80003ebc <end_op+0xb2>
    write_log();      // Write modified blocks from cache to log
    write_head();     // Write header to disk -- the real commit
    80003f0c:	cd7ff0ef          	jal	80003be2 <write_head>
    install_trans(0); // Now install writes to home locations
    80003f10:	4501                	li	a0,0
    80003f12:	d2fff0ef          	jal	80003c40 <install_trans>
    log.lh.n = 0;
    80003f16:	0001e797          	auipc	a5,0x1e
    80003f1a:	4a07a323          	sw	zero,1190(a5) # 800223bc <log+0x2c>
    write_head(); // Erase the transaction from the log
    80003f1e:	cc5ff0ef          	jal	80003be2 <write_head>
    80003f22:	69e2                	ld	s3,24(sp)
    80003f24:	6a42                	ld	s4,16(sp)
    80003f26:	6aa2                	ld	s5,8(sp)
    80003f28:	b71d                	j	80003e4e <end_op+0x44>

0000000080003f2a <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80003f2a:	1101                	addi	sp,sp,-32
    80003f2c:	ec06                	sd	ra,24(sp)
    80003f2e:	e822                	sd	s0,16(sp)
    80003f30:	e426                	sd	s1,8(sp)
    80003f32:	e04a                	sd	s2,0(sp)
    80003f34:	1000                	addi	s0,sp,32
    80003f36:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80003f38:	0001e917          	auipc	s2,0x1e
    80003f3c:	45890913          	addi	s2,s2,1112 # 80022390 <log>
    80003f40:	854a                	mv	a0,s2
    80003f42:	c8ffc0ef          	jal	80000bd0 <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80003f46:	02c92603          	lw	a2,44(s2)
    80003f4a:	47f5                	li	a5,29
    80003f4c:	04c7cc63          	blt	a5,a2,80003fa4 <log_write+0x7a>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80003f50:	0001e797          	auipc	a5,0x1e
    80003f54:	45c7a783          	lw	a5,1116(a5) # 800223ac <log+0x1c>
    80003f58:	04f05c63          	blez	a5,80003fb0 <log_write+0x86>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80003f5c:	4781                	li	a5,0
    80003f5e:	04c05f63          	blez	a2,80003fbc <log_write+0x92>
    if (log.lh.block[i] == b->blockno) // log absorption
    80003f62:	44cc                	lw	a1,12(s1)
    80003f64:	0001e717          	auipc	a4,0x1e
    80003f68:	45c70713          	addi	a4,a4,1116 # 800223c0 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    80003f6c:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno) // log absorption
    80003f6e:	4314                	lw	a3,0(a4)
    80003f70:	04b68663          	beq	a3,a1,80003fbc <log_write+0x92>
  for (i = 0; i < log.lh.n; i++) {
    80003f74:	2785                	addiw	a5,a5,1
    80003f76:	0711                	addi	a4,a4,4
    80003f78:	fef61be3          	bne	a2,a5,80003f6e <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80003f7c:	0621                	addi	a2,a2,8
    80003f7e:	060a                	slli	a2,a2,0x2
    80003f80:	0001e797          	auipc	a5,0x1e
    80003f84:	41078793          	addi	a5,a5,1040 # 80022390 <log>
    80003f88:	97b2                	add	a5,a5,a2
    80003f8a:	44d8                	lw	a4,12(s1)
    80003f8c:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) { // Add new block to log?
    bpin(b);
    80003f8e:	8526                	mv	a0,s1
    80003f90:	e6ffe0ef          	jal	80002dfe <bpin>
    log.lh.n++;
    80003f94:	0001e717          	auipc	a4,0x1e
    80003f98:	3fc70713          	addi	a4,a4,1020 # 80022390 <log>
    80003f9c:	575c                	lw	a5,44(a4)
    80003f9e:	2785                	addiw	a5,a5,1
    80003fa0:	d75c                	sw	a5,44(a4)
    80003fa2:	a80d                	j	80003fd4 <log_write+0xaa>
    panic("too big a transaction");
    80003fa4:	00003517          	auipc	a0,0x3
    80003fa8:	59c50513          	addi	a0,a0,1436 # 80007540 <etext+0x540>
    80003fac:	845fc0ef          	jal	800007f0 <panic>
    panic("log_write outside of trans");
    80003fb0:	00003517          	auipc	a0,0x3
    80003fb4:	5a850513          	addi	a0,a0,1448 # 80007558 <etext+0x558>
    80003fb8:	839fc0ef          	jal	800007f0 <panic>
  log.lh.block[i] = b->blockno;
    80003fbc:	00878693          	addi	a3,a5,8
    80003fc0:	068a                	slli	a3,a3,0x2
    80003fc2:	0001e717          	auipc	a4,0x1e
    80003fc6:	3ce70713          	addi	a4,a4,974 # 80022390 <log>
    80003fca:	9736                	add	a4,a4,a3
    80003fcc:	44d4                	lw	a3,12(s1)
    80003fce:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) { // Add new block to log?
    80003fd0:	faf60fe3          	beq	a2,a5,80003f8e <log_write+0x64>
  }
  release(&log.lock);
    80003fd4:	0001e517          	auipc	a0,0x1e
    80003fd8:	3bc50513          	addi	a0,a0,956 # 80022390 <log>
    80003fdc:	c81fc0ef          	jal	80000c5c <release>
}
    80003fe0:	60e2                	ld	ra,24(sp)
    80003fe2:	6442                	ld	s0,16(sp)
    80003fe4:	64a2                	ld	s1,8(sp)
    80003fe6:	6902                	ld	s2,0(sp)
    80003fe8:	6105                	addi	sp,sp,32
    80003fea:	8082                	ret

0000000080003fec <sys_sync>:

uint64
sys_sync(void)
{
    80003fec:	1101                	addi	sp,sp,-32
    80003fee:	ec06                	sd	ra,24(sp)
    80003ff0:	e822                	sd	s0,16(sp)
    80003ff2:	e426                	sd	s1,8(sp)
    80003ff4:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003ff6:	0001e497          	auipc	s1,0x1e
    80003ffa:	39a48493          	addi	s1,s1,922 # 80022390 <log>
    80003ffe:	8526                	mv	a0,s1
    80004000:	bd1fc0ef          	jal	80000bd0 <acquire>
  if (log.committing || log.outstanding > 0) {
    80004004:	509c                	lw	a5,32(s1)
    80004006:	e799                	bnez	a5,80004014 <sys_sync+0x28>
    80004008:	0001e797          	auipc	a5,0x1e
    8000400c:	3a47a783          	lw	a5,932(a5) # 800223ac <log+0x1c>
    80004010:	02f05a63          	blez	a5,80004044 <sys_sync+0x58>
    80004014:	e04a                	sd	s2,0(sp)
    int n = log.ncommit + 1;
    80004016:	0001e917          	auipc	s2,0x1e
    8000401a:	3a292903          	lw	s2,930(s2) # 800223b8 <log+0x28>
    while (log.ncommit < n) {
      sleep_prepare(&log);
    8000401e:	0001e497          	auipc	s1,0x1e
    80004022:	37248493          	addi	s1,s1,882 # 80022390 <log>
    80004026:	8526                	mv	a0,s1
    80004028:	ee7fd0ef          	jal	80001f0e <sleep_prepare>
      release(&log.lock);
    8000402c:	8526                	mv	a0,s1
    8000402e:	c2ffc0ef          	jal	80000c5c <release>
      sleep();
    80004032:	f19fd0ef          	jal	80001f4a <sleep>
      acquire(&log.lock);
    80004036:	8526                	mv	a0,s1
    80004038:	b99fc0ef          	jal	80000bd0 <acquire>
    while (log.ncommit < n) {
    8000403c:	549c                	lw	a5,40(s1)
    8000403e:	fef954e3          	bge	s2,a5,80004026 <sys_sync+0x3a>
    80004042:	6902                	ld	s2,0(sp)
    }
  }
  release(&log.lock);
    80004044:	0001e517          	auipc	a0,0x1e
    80004048:	34c50513          	addi	a0,a0,844 # 80022390 <log>
    8000404c:	c11fc0ef          	jal	80000c5c <release>
  return 0;
}
    80004050:	4501                	li	a0,0
    80004052:	60e2                	ld	ra,24(sp)
    80004054:	6442                	ld	s0,16(sp)
    80004056:	64a2                	ld	s1,8(sp)
    80004058:	6105                	addi	sp,sp,32
    8000405a:	8082                	ret

000000008000405c <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    8000405c:	1101                	addi	sp,sp,-32
    8000405e:	ec06                	sd	ra,24(sp)
    80004060:	e822                	sd	s0,16(sp)
    80004062:	e426                	sd	s1,8(sp)
    80004064:	e04a                	sd	s2,0(sp)
    80004066:	1000                	addi	s0,sp,32
    80004068:	84aa                	mv	s1,a0
    8000406a:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    8000406c:	00003597          	auipc	a1,0x3
    80004070:	50c58593          	addi	a1,a1,1292 # 80007578 <etext+0x578>
    80004074:	0521                	addi	a0,a0,8
    80004076:	ae5fc0ef          	jal	80000b5a <initlock>
  lk->name = name;
    8000407a:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    8000407e:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004082:	0204a423          	sw	zero,40(s1)
}
    80004086:	60e2                	ld	ra,24(sp)
    80004088:	6442                	ld	s0,16(sp)
    8000408a:	64a2                	ld	s1,8(sp)
    8000408c:	6902                	ld	s2,0(sp)
    8000408e:	6105                	addi	sp,sp,32
    80004090:	8082                	ret

0000000080004092 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80004092:	1101                	addi	sp,sp,-32
    80004094:	ec06                	sd	ra,24(sp)
    80004096:	e822                	sd	s0,16(sp)
    80004098:	e426                	sd	s1,8(sp)
    8000409a:	e04a                	sd	s2,0(sp)
    8000409c:	1000                	addi	s0,sp,32
    8000409e:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800040a0:	00850913          	addi	s2,a0,8
    800040a4:	854a                	mv	a0,s2
    800040a6:	b2bfc0ef          	jal	80000bd0 <acquire>
  while (lk->locked) {
    800040aa:	409c                	lw	a5,0(s1)
    800040ac:	cf91                	beqz	a5,800040c8 <acquiresleep+0x36>
    sleep_prepare(lk);
    800040ae:	8526                	mv	a0,s1
    800040b0:	e5ffd0ef          	jal	80001f0e <sleep_prepare>
    release(&lk->lk);
    800040b4:	854a                	mv	a0,s2
    800040b6:	ba7fc0ef          	jal	80000c5c <release>
    sleep();
    800040ba:	e91fd0ef          	jal	80001f4a <sleep>
    acquire(&lk->lk);
    800040be:	854a                	mv	a0,s2
    800040c0:	b11fc0ef          	jal	80000bd0 <acquire>
  while (lk->locked) {
    800040c4:	409c                	lw	a5,0(s1)
    800040c6:	f7e5                	bnez	a5,800040ae <acquiresleep+0x1c>
  }
  lk->locked = 1;
    800040c8:	4785                	li	a5,1
    800040ca:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    800040cc:	83ffd0ef          	jal	8000190a <myproc>
    800040d0:	591c                	lw	a5,48(a0)
    800040d2:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    800040d4:	854a                	mv	a0,s2
    800040d6:	b87fc0ef          	jal	80000c5c <release>
}
    800040da:	60e2                	ld	ra,24(sp)
    800040dc:	6442                	ld	s0,16(sp)
    800040de:	64a2                	ld	s1,8(sp)
    800040e0:	6902                	ld	s2,0(sp)
    800040e2:	6105                	addi	sp,sp,32
    800040e4:	8082                	ret

00000000800040e6 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    800040e6:	1101                	addi	sp,sp,-32
    800040e8:	ec06                	sd	ra,24(sp)
    800040ea:	e822                	sd	s0,16(sp)
    800040ec:	e426                	sd	s1,8(sp)
    800040ee:	e04a                	sd	s2,0(sp)
    800040f0:	1000                	addi	s0,sp,32
    800040f2:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800040f4:	00850913          	addi	s2,a0,8
    800040f8:	854a                	mv	a0,s2
    800040fa:	ad7fc0ef          	jal	80000bd0 <acquire>
  lk->locked = 0;
    800040fe:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004102:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80004106:	8526                	mv	a0,s1
    80004108:	e73fd0ef          	jal	80001f7a <wakeup>
  release(&lk->lk);
    8000410c:	854a                	mv	a0,s2
    8000410e:	b4ffc0ef          	jal	80000c5c <release>
}
    80004112:	60e2                	ld	ra,24(sp)
    80004114:	6442                	ld	s0,16(sp)
    80004116:	64a2                	ld	s1,8(sp)
    80004118:	6902                	ld	s2,0(sp)
    8000411a:	6105                	addi	sp,sp,32
    8000411c:	8082                	ret

000000008000411e <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    8000411e:	7179                	addi	sp,sp,-48
    80004120:	f406                	sd	ra,40(sp)
    80004122:	f022                	sd	s0,32(sp)
    80004124:	ec26                	sd	s1,24(sp)
    80004126:	e84a                	sd	s2,16(sp)
    80004128:	1800                	addi	s0,sp,48
    8000412a:	84aa                	mv	s1,a0
  int r;

  acquire(&lk->lk);
    8000412c:	00850913          	addi	s2,a0,8
    80004130:	854a                	mv	a0,s2
    80004132:	a9ffc0ef          	jal	80000bd0 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004136:	409c                	lw	a5,0(s1)
    80004138:	ef81                	bnez	a5,80004150 <holdingsleep+0x32>
    8000413a:	4481                	li	s1,0
  release(&lk->lk);
    8000413c:	854a                	mv	a0,s2
    8000413e:	b1ffc0ef          	jal	80000c5c <release>
  return r;
}
    80004142:	8526                	mv	a0,s1
    80004144:	70a2                	ld	ra,40(sp)
    80004146:	7402                	ld	s0,32(sp)
    80004148:	64e2                	ld	s1,24(sp)
    8000414a:	6942                	ld	s2,16(sp)
    8000414c:	6145                	addi	sp,sp,48
    8000414e:	8082                	ret
    80004150:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    80004152:	0284a983          	lw	s3,40(s1)
    80004156:	fb4fd0ef          	jal	8000190a <myproc>
    8000415a:	5904                	lw	s1,48(a0)
    8000415c:	413484b3          	sub	s1,s1,s3
    80004160:	0014b493          	seqz	s1,s1
    80004164:	69a2                	ld	s3,8(sp)
    80004166:	bfd9                	j	8000413c <holdingsleep+0x1e>

0000000080004168 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004168:	1141                	addi	sp,sp,-16
    8000416a:	e406                	sd	ra,8(sp)
    8000416c:	e022                	sd	s0,0(sp)
    8000416e:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80004170:	00003597          	auipc	a1,0x3
    80004174:	41858593          	addi	a1,a1,1048 # 80007588 <etext+0x588>
    80004178:	0001e517          	auipc	a0,0x1e
    8000417c:	36050513          	addi	a0,a0,864 # 800224d8 <ftable>
    80004180:	9dbfc0ef          	jal	80000b5a <initlock>
}
    80004184:	60a2                	ld	ra,8(sp)
    80004186:	6402                	ld	s0,0(sp)
    80004188:	0141                	addi	sp,sp,16
    8000418a:	8082                	ret

000000008000418c <filealloc>:

// Allocate a file structure.
struct file *
filealloc(void)
{
    8000418c:	1101                	addi	sp,sp,-32
    8000418e:	ec06                	sd	ra,24(sp)
    80004190:	e822                	sd	s0,16(sp)
    80004192:	e426                	sd	s1,8(sp)
    80004194:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80004196:	0001e517          	auipc	a0,0x1e
    8000419a:	34250513          	addi	a0,a0,834 # 800224d8 <ftable>
    8000419e:	a33fc0ef          	jal	80000bd0 <acquire>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    800041a2:	0001e497          	auipc	s1,0x1e
    800041a6:	34e48493          	addi	s1,s1,846 # 800224f0 <ftable+0x18>
    800041aa:	0001f717          	auipc	a4,0x1f
    800041ae:	2e670713          	addi	a4,a4,742 # 80023490 <disk>
    if (f->ref == 0) {
    800041b2:	40dc                	lw	a5,4(s1)
    800041b4:	cf89                	beqz	a5,800041ce <filealloc+0x42>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    800041b6:	02848493          	addi	s1,s1,40
    800041ba:	fee49ce3          	bne	s1,a4,800041b2 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    800041be:	0001e517          	auipc	a0,0x1e
    800041c2:	31a50513          	addi	a0,a0,794 # 800224d8 <ftable>
    800041c6:	a97fc0ef          	jal	80000c5c <release>
  return 0;
    800041ca:	4481                	li	s1,0
    800041cc:	a809                	j	800041de <filealloc+0x52>
      f->ref = 1;
    800041ce:	4785                	li	a5,1
    800041d0:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    800041d2:	0001e517          	auipc	a0,0x1e
    800041d6:	30650513          	addi	a0,a0,774 # 800224d8 <ftable>
    800041da:	a83fc0ef          	jal	80000c5c <release>
}
    800041de:	8526                	mv	a0,s1
    800041e0:	60e2                	ld	ra,24(sp)
    800041e2:	6442                	ld	s0,16(sp)
    800041e4:	64a2                	ld	s1,8(sp)
    800041e6:	6105                	addi	sp,sp,32
    800041e8:	8082                	ret

00000000800041ea <filedup>:

// Increment ref count for file f.
struct file *
filedup(struct file *f)
{
    800041ea:	1101                	addi	sp,sp,-32
    800041ec:	ec06                	sd	ra,24(sp)
    800041ee:	e822                	sd	s0,16(sp)
    800041f0:	e426                	sd	s1,8(sp)
    800041f2:	1000                	addi	s0,sp,32
    800041f4:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    800041f6:	0001e517          	auipc	a0,0x1e
    800041fa:	2e250513          	addi	a0,a0,738 # 800224d8 <ftable>
    800041fe:	9d3fc0ef          	jal	80000bd0 <acquire>
  if (f->ref < 1)
    80004202:	40dc                	lw	a5,4(s1)
    80004204:	02f05063          	blez	a5,80004224 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    80004208:	2785                	addiw	a5,a5,1
    8000420a:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    8000420c:	0001e517          	auipc	a0,0x1e
    80004210:	2cc50513          	addi	a0,a0,716 # 800224d8 <ftable>
    80004214:	a49fc0ef          	jal	80000c5c <release>
  return f;
}
    80004218:	8526                	mv	a0,s1
    8000421a:	60e2                	ld	ra,24(sp)
    8000421c:	6442                	ld	s0,16(sp)
    8000421e:	64a2                	ld	s1,8(sp)
    80004220:	6105                	addi	sp,sp,32
    80004222:	8082                	ret
    panic("filedup");
    80004224:	00003517          	auipc	a0,0x3
    80004228:	36c50513          	addi	a0,a0,876 # 80007590 <etext+0x590>
    8000422c:	dc4fc0ef          	jal	800007f0 <panic>

0000000080004230 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80004230:	7139                	addi	sp,sp,-64
    80004232:	fc06                	sd	ra,56(sp)
    80004234:	f822                	sd	s0,48(sp)
    80004236:	f426                	sd	s1,40(sp)
    80004238:	0080                	addi	s0,sp,64
    8000423a:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    8000423c:	0001e517          	auipc	a0,0x1e
    80004240:	29c50513          	addi	a0,a0,668 # 800224d8 <ftable>
    80004244:	98dfc0ef          	jal	80000bd0 <acquire>
  if (f->ref < 1)
    80004248:	40dc                	lw	a5,4(s1)
    8000424a:	04f05a63          	blez	a5,8000429e <fileclose+0x6e>
    panic("fileclose");
  if (--f->ref > 0) {
    8000424e:	37fd                	addiw	a5,a5,-1
    80004250:	0007871b          	sext.w	a4,a5
    80004254:	c0dc                	sw	a5,4(s1)
    80004256:	04e04e63          	bgtz	a4,800042b2 <fileclose+0x82>
    8000425a:	f04a                	sd	s2,32(sp)
    8000425c:	ec4e                	sd	s3,24(sp)
    8000425e:	e852                	sd	s4,16(sp)
    80004260:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80004262:	0004a903          	lw	s2,0(s1)
    80004266:	0094ca83          	lbu	s5,9(s1)
    8000426a:	0104ba03          	ld	s4,16(s1)
    8000426e:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    80004272:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80004276:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    8000427a:	0001e517          	auipc	a0,0x1e
    8000427e:	25e50513          	addi	a0,a0,606 # 800224d8 <ftable>
    80004282:	9dbfc0ef          	jal	80000c5c <release>

  if (ff.type == FD_PIPE) {
    80004286:	4785                	li	a5,1
    80004288:	04f90063          	beq	s2,a5,800042c8 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if (ff.type == FD_INODE || ff.type == FD_DEVICE) {
    8000428c:	3979                	addiw	s2,s2,-2
    8000428e:	4785                	li	a5,1
    80004290:	0527f563          	bgeu	a5,s2,800042da <fileclose+0xaa>
    80004294:	7902                	ld	s2,32(sp)
    80004296:	69e2                	ld	s3,24(sp)
    80004298:	6a42                	ld	s4,16(sp)
    8000429a:	6aa2                	ld	s5,8(sp)
    8000429c:	a00d                	j	800042be <fileclose+0x8e>
    8000429e:	f04a                	sd	s2,32(sp)
    800042a0:	ec4e                	sd	s3,24(sp)
    800042a2:	e852                	sd	s4,16(sp)
    800042a4:	e456                	sd	s5,8(sp)
    panic("fileclose");
    800042a6:	00003517          	auipc	a0,0x3
    800042aa:	2f250513          	addi	a0,a0,754 # 80007598 <etext+0x598>
    800042ae:	d42fc0ef          	jal	800007f0 <panic>
    release(&ftable.lock);
    800042b2:	0001e517          	auipc	a0,0x1e
    800042b6:	22650513          	addi	a0,a0,550 # 800224d8 <ftable>
    800042ba:	9a3fc0ef          	jal	80000c5c <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    800042be:	70e2                	ld	ra,56(sp)
    800042c0:	7442                	ld	s0,48(sp)
    800042c2:	74a2                	ld	s1,40(sp)
    800042c4:	6121                	addi	sp,sp,64
    800042c6:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    800042c8:	85d6                	mv	a1,s5
    800042ca:	8552                	mv	a0,s4
    800042cc:	358000ef          	jal	80004624 <pipeclose>
    800042d0:	7902                	ld	s2,32(sp)
    800042d2:	69e2                	ld	s3,24(sp)
    800042d4:	6a42                	ld	s4,16(sp)
    800042d6:	6aa2                	ld	s5,8(sp)
    800042d8:	b7dd                	j	800042be <fileclose+0x8e>
    begin_op();
    800042da:	aabff0ef          	jal	80003d84 <begin_op>
    iput(ff.ip);
    800042de:	854e                	mv	a0,s3
    800042e0:	9dcff0ef          	jal	800034bc <iput>
    end_op();
    800042e4:	b27ff0ef          	jal	80003e0a <end_op>
    800042e8:	7902                	ld	s2,32(sp)
    800042ea:	69e2                	ld	s3,24(sp)
    800042ec:	6a42                	ld	s4,16(sp)
    800042ee:	6aa2                	ld	s5,8(sp)
    800042f0:	b7f9                	j	800042be <fileclose+0x8e>

00000000800042f2 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    800042f2:	715d                	addi	sp,sp,-80
    800042f4:	e486                	sd	ra,72(sp)
    800042f6:	e0a2                	sd	s0,64(sp)
    800042f8:	fc26                	sd	s1,56(sp)
    800042fa:	f44e                	sd	s3,40(sp)
    800042fc:	0880                	addi	s0,sp,80
    800042fe:	84aa                	mv	s1,a0
    80004300:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    80004302:	e08fd0ef          	jal	8000190a <myproc>
  struct stat st;

  if (f->type == FD_INODE || f->type == FD_DEVICE) {
    80004306:	409c                	lw	a5,0(s1)
    80004308:	37f9                	addiw	a5,a5,-2
    8000430a:	4705                	li	a4,1
    8000430c:	04f76863          	bltu	a4,a5,8000435c <filestat+0x6a>
    80004310:	f84a                	sd	s2,48(sp)
    80004312:	892a                	mv	s2,a0
    memset(&st, 0, sizeof(st));
    80004314:	4661                	li	a2,24
    80004316:	4581                	li	a1,0
    80004318:	fb840513          	addi	a0,s0,-72
    8000431c:	99dfc0ef          	jal	80000cb8 <memset>
    ilock(f->ip);
    80004320:	6c88                	ld	a0,24(s1)
    80004322:	818ff0ef          	jal	8000333a <ilock>
    stati(f->ip, &st);
    80004326:	fb840593          	addi	a1,s0,-72
    8000432a:	6c88                	ld	a0,24(s1)
    8000432c:	bbcff0ef          	jal	800036e8 <stati>
    iunlock(f->ip);
    80004330:	6c88                	ld	a0,24(s1)
    80004332:	8b6ff0ef          	jal	800033e8 <iunlock>
    if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0)
    80004336:	4761                	li	a4,24
    80004338:	fb840693          	addi	a3,s0,-72
    8000433c:	864e                	mv	a2,s3
    8000433e:	04893583          	ld	a1,72(s2)
    80004342:	05093503          	ld	a0,80(s2)
    80004346:	9fafd0ef          	jal	80001540 <copyout>
    8000434a:	41f5551b          	sraiw	a0,a0,0x1f
    8000434e:	7942                	ld	s2,48(sp)
      return -1;
    return 0;
  }
  return -1;
}
    80004350:	60a6                	ld	ra,72(sp)
    80004352:	6406                	ld	s0,64(sp)
    80004354:	74e2                	ld	s1,56(sp)
    80004356:	79a2                	ld	s3,40(sp)
    80004358:	6161                	addi	sp,sp,80
    8000435a:	8082                	ret
  return -1;
    8000435c:	557d                	li	a0,-1
    8000435e:	bfcd                	j	80004350 <filestat+0x5e>

0000000080004360 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80004360:	7179                	addi	sp,sp,-48
    80004362:	f406                	sd	ra,40(sp)
    80004364:	f022                	sd	s0,32(sp)
    80004366:	e84a                	sd	s2,16(sp)
    80004368:	1800                	addi	s0,sp,48
  int r = 0;

  if (f->readable == 0 || n < 0)
    8000436a:	00854783          	lbu	a5,8(a0)
    8000436e:	c3c5                	beqz	a5,8000440e <fileread+0xae>
    80004370:	ec26                	sd	s1,24(sp)
    80004372:	e44e                	sd	s3,8(sp)
    80004374:	84aa                	mv	s1,a0
    80004376:	89ae                	mv	s3,a1
    80004378:	8932                	mv	s2,a2
    8000437a:	08064c63          	bltz	a2,80004412 <fileread+0xb2>
    return -1;

  if (f->type == FD_PIPE) {
    8000437e:	411c                	lw	a5,0(a0)
    80004380:	4705                	li	a4,1
    80004382:	04e78363          	beq	a5,a4,800043c8 <fileread+0x68>
    r = piperead(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004386:	470d                	li	a4,3
    80004388:	04e78763          	beq	a5,a4,800043d6 <fileread+0x76>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if (f->type == FD_INODE) {
    8000438c:	4709                	li	a4,2
    8000438e:	06e79a63          	bne	a5,a4,80004402 <fileread+0xa2>
    ilock(f->ip);
    80004392:	6d08                	ld	a0,24(a0)
    80004394:	fa7fe0ef          	jal	8000333a <ilock>
    if ((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004398:	874a                	mv	a4,s2
    8000439a:	5094                	lw	a3,32(s1)
    8000439c:	864e                	mv	a2,s3
    8000439e:	4585                	li	a1,1
    800043a0:	6c88                	ld	a0,24(s1)
    800043a2:	b70ff0ef          	jal	80003712 <readi>
    800043a6:	892a                	mv	s2,a0
    800043a8:	00a05563          	blez	a0,800043b2 <fileread+0x52>
      f->off += r;
    800043ac:	509c                	lw	a5,32(s1)
    800043ae:	9fa9                	addw	a5,a5,a0
    800043b0:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    800043b2:	6c88                	ld	a0,24(s1)
    800043b4:	834ff0ef          	jal	800033e8 <iunlock>
    800043b8:	64e2                	ld	s1,24(sp)
    800043ba:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    800043bc:	854a                	mv	a0,s2
    800043be:	70a2                	ld	ra,40(sp)
    800043c0:	7402                	ld	s0,32(sp)
    800043c2:	6942                	ld	s2,16(sp)
    800043c4:	6145                	addi	sp,sp,48
    800043c6:	8082                	ret
    r = piperead(f->pipe, addr, n);
    800043c8:	6908                	ld	a0,16(a0)
    800043ca:	3b6000ef          	jal	80004780 <piperead>
    800043ce:	892a                	mv	s2,a0
    800043d0:	64e2                	ld	s1,24(sp)
    800043d2:	69a2                	ld	s3,8(sp)
    800043d4:	b7e5                	j	800043bc <fileread+0x5c>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    800043d6:	02451783          	lh	a5,36(a0)
    800043da:	03079693          	slli	a3,a5,0x30
    800043de:	92c1                	srli	a3,a3,0x30
    800043e0:	4725                	li	a4,9
    800043e2:	02d76c63          	bltu	a4,a3,8000441a <fileread+0xba>
    800043e6:	0792                	slli	a5,a5,0x4
    800043e8:	0001e717          	auipc	a4,0x1e
    800043ec:	05070713          	addi	a4,a4,80 # 80022438 <devsw>
    800043f0:	97ba                	add	a5,a5,a4
    800043f2:	639c                	ld	a5,0(a5)
    800043f4:	c79d                	beqz	a5,80004422 <fileread+0xc2>
    r = devsw[f->major].read(1, addr, n);
    800043f6:	4505                	li	a0,1
    800043f8:	9782                	jalr	a5
    800043fa:	892a                	mv	s2,a0
    800043fc:	64e2                	ld	s1,24(sp)
    800043fe:	69a2                	ld	s3,8(sp)
    80004400:	bf75                	j	800043bc <fileread+0x5c>
    panic("fileread");
    80004402:	00003517          	auipc	a0,0x3
    80004406:	1a650513          	addi	a0,a0,422 # 800075a8 <etext+0x5a8>
    8000440a:	be6fc0ef          	jal	800007f0 <panic>
    return -1;
    8000440e:	597d                	li	s2,-1
    80004410:	b775                	j	800043bc <fileread+0x5c>
    80004412:	597d                	li	s2,-1
    80004414:	64e2                	ld	s1,24(sp)
    80004416:	69a2                	ld	s3,8(sp)
    80004418:	b755                	j	800043bc <fileread+0x5c>
      return -1;
    8000441a:	597d                	li	s2,-1
    8000441c:	64e2                	ld	s1,24(sp)
    8000441e:	69a2                	ld	s3,8(sp)
    80004420:	bf71                	j	800043bc <fileread+0x5c>
    80004422:	597d                	li	s2,-1
    80004424:	64e2                	ld	s1,24(sp)
    80004426:	69a2                	ld	s3,8(sp)
    80004428:	bf51                	j	800043bc <fileread+0x5c>

000000008000442a <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if (f->writable == 0 || n < 0)
    8000442a:	00954783          	lbu	a5,9(a0)
    8000442e:	10078663          	beqz	a5,8000453a <filewrite+0x110>
{
    80004432:	715d                	addi	sp,sp,-80
    80004434:	e486                	sd	ra,72(sp)
    80004436:	e0a2                	sd	s0,64(sp)
    80004438:	f84a                	sd	s2,48(sp)
    8000443a:	f052                	sd	s4,32(sp)
    8000443c:	e85a                	sd	s6,16(sp)
    8000443e:	0880                	addi	s0,sp,80
    80004440:	892a                	mv	s2,a0
    80004442:	8b2e                	mv	s6,a1
    80004444:	8a32                	mv	s4,a2
  if (f->writable == 0 || n < 0)
    80004446:	0e064c63          	bltz	a2,8000453e <filewrite+0x114>
    return -1;

  if (f->type == FD_PIPE) {
    8000444a:	411c                	lw	a5,0(a0)
    8000444c:	4705                	li	a4,1
    8000444e:	02e78763          	beq	a5,a4,8000447c <filewrite+0x52>
    ret = pipewrite(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004452:	470d                	li	a4,3
    80004454:	02e78863          	beq	a5,a4,80004484 <filewrite+0x5a>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if (f->type == FD_INODE) {
    80004458:	4709                	li	a4,2
    8000445a:	0ce79563          	bne	a5,a4,80004524 <filewrite+0xfa>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS - 1 - 1 - 2) / 2) * BSIZE;
    int i = 0;
    while (i < n) {
    8000445e:	0ec05663          	blez	a2,8000454a <filewrite+0x120>
    80004462:	fc26                	sd	s1,56(sp)
    80004464:	f44e                	sd	s3,40(sp)
    80004466:	ec56                	sd	s5,24(sp)
    80004468:	e45e                	sd	s7,8(sp)
    8000446a:	e062                	sd	s8,0(sp)
    int i = 0;
    8000446c:	4981                	li	s3,0
      int n1 = n - i;
      if (n1 > max)
    8000446e:	6b85                	lui	s7,0x1
    80004470:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    80004474:	6c05                	lui	s8,0x1
    80004476:	c00c0c1b          	addiw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    8000447a:	a8b5                	j	800044f6 <filewrite+0xcc>
    ret = pipewrite(f->pipe, addr, n);
    8000447c:	6908                	ld	a0,16(a0)
    8000447e:	1fe000ef          	jal	8000467c <pipewrite>
    80004482:	a851                	j	80004516 <filewrite+0xec>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004484:	02451783          	lh	a5,36(a0)
    80004488:	03079693          	slli	a3,a5,0x30
    8000448c:	92c1                	srli	a3,a3,0x30
    8000448e:	4725                	li	a4,9
    80004490:	0ad76963          	bltu	a4,a3,80004542 <filewrite+0x118>
    80004494:	0792                	slli	a5,a5,0x4
    80004496:	0001e717          	auipc	a4,0x1e
    8000449a:	fa270713          	addi	a4,a4,-94 # 80022438 <devsw>
    8000449e:	97ba                	add	a5,a5,a4
    800044a0:	679c                	ld	a5,8(a5)
    800044a2:	c3d5                	beqz	a5,80004546 <filewrite+0x11c>
    ret = devsw[f->major].write(1, addr, n);
    800044a4:	4505                	li	a0,1
    800044a6:	9782                	jalr	a5
    800044a8:	a0bd                	j	80004516 <filewrite+0xec>
      if (n1 > max)
    800044aa:	00048a9b          	sext.w	s5,s1
        n1 = max;

      begin_op();
    800044ae:	8d7ff0ef          	jal	80003d84 <begin_op>
      ilock(f->ip);
    800044b2:	01893503          	ld	a0,24(s2)
    800044b6:	e85fe0ef          	jal	8000333a <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800044ba:	8756                	mv	a4,s5
    800044bc:	02092683          	lw	a3,32(s2)
    800044c0:	01698633          	add	a2,s3,s6
    800044c4:	4585                	li	a1,1
    800044c6:	01893503          	ld	a0,24(s2)
    800044ca:	b44ff0ef          	jal	8000380e <writei>
    800044ce:	84aa                	mv	s1,a0
    800044d0:	00a05763          	blez	a0,800044de <filewrite+0xb4>
        f->off += r;
    800044d4:	02092783          	lw	a5,32(s2)
    800044d8:	9fa9                	addw	a5,a5,a0
    800044da:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    800044de:	01893503          	ld	a0,24(s2)
    800044e2:	f07fe0ef          	jal	800033e8 <iunlock>
      end_op();
    800044e6:	925ff0ef          	jal	80003e0a <end_op>

      if (r != n1) {
    800044ea:	009a9e63          	bne	s5,s1,80004506 <filewrite+0xdc>
        // error from writei
        break;
      }
      i += r;
    800044ee:	013489bb          	addw	s3,s1,s3
    while (i < n) {
    800044f2:	0149da63          	bge	s3,s4,80004506 <filewrite+0xdc>
      int n1 = n - i;
    800044f6:	413a04bb          	subw	s1,s4,s3
      if (n1 > max)
    800044fa:	0004879b          	sext.w	a5,s1
    800044fe:	fafbd6e3          	bge	s7,a5,800044aa <filewrite+0x80>
    80004502:	84e2                	mv	s1,s8
    80004504:	b75d                	j	800044aa <filewrite+0x80>
    }
    ret = (i == n ? n : -1);
    80004506:	053a1463          	bne	s4,s3,8000454e <filewrite+0x124>
    8000450a:	8552                	mv	a0,s4
    8000450c:	74e2                	ld	s1,56(sp)
    8000450e:	79a2                	ld	s3,40(sp)
    80004510:	6ae2                	ld	s5,24(sp)
    80004512:	6ba2                	ld	s7,8(sp)
    80004514:	6c02                	ld	s8,0(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004516:	60a6                	ld	ra,72(sp)
    80004518:	6406                	ld	s0,64(sp)
    8000451a:	7942                	ld	s2,48(sp)
    8000451c:	7a02                	ld	s4,32(sp)
    8000451e:	6b42                	ld	s6,16(sp)
    80004520:	6161                	addi	sp,sp,80
    80004522:	8082                	ret
    80004524:	fc26                	sd	s1,56(sp)
    80004526:	f44e                	sd	s3,40(sp)
    80004528:	ec56                	sd	s5,24(sp)
    8000452a:	e45e                	sd	s7,8(sp)
    8000452c:	e062                	sd	s8,0(sp)
    panic("filewrite");
    8000452e:	00003517          	auipc	a0,0x3
    80004532:	08a50513          	addi	a0,a0,138 # 800075b8 <etext+0x5b8>
    80004536:	abafc0ef          	jal	800007f0 <panic>
    return -1;
    8000453a:	557d                	li	a0,-1
}
    8000453c:	8082                	ret
    return -1;
    8000453e:	557d                	li	a0,-1
    80004540:	bfd9                	j	80004516 <filewrite+0xec>
      return -1;
    80004542:	557d                	li	a0,-1
    80004544:	bfc9                	j	80004516 <filewrite+0xec>
    80004546:	557d                	li	a0,-1
    80004548:	b7f9                	j	80004516 <filewrite+0xec>
    ret = (i == n ? n : -1);
    8000454a:	8532                	mv	a0,a2
    8000454c:	b7e9                	j	80004516 <filewrite+0xec>
    8000454e:	557d                	li	a0,-1
    80004550:	74e2                	ld	s1,56(sp)
    80004552:	79a2                	ld	s3,40(sp)
    80004554:	6ae2                	ld	s5,24(sp)
    80004556:	6ba2                	ld	s7,8(sp)
    80004558:	6c02                	ld	s8,0(sp)
    8000455a:	bf75                	j	80004516 <filewrite+0xec>

000000008000455c <pipealloc>:
  int writeopen; // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    8000455c:	7179                	addi	sp,sp,-48
    8000455e:	f406                	sd	ra,40(sp)
    80004560:	f022                	sd	s0,32(sp)
    80004562:	ec26                	sd	s1,24(sp)
    80004564:	e052                	sd	s4,0(sp)
    80004566:	1800                	addi	s0,sp,48
    80004568:	84aa                	mv	s1,a0
    8000456a:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    8000456c:	0005b023          	sd	zero,0(a1)
    80004570:	00053023          	sd	zero,0(a0)
  if ((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004574:	c19ff0ef          	jal	8000418c <filealloc>
    80004578:	e088                	sd	a0,0(s1)
    8000457a:	c549                	beqz	a0,80004604 <pipealloc+0xa8>
    8000457c:	c11ff0ef          	jal	8000418c <filealloc>
    80004580:	00aa3023          	sd	a0,0(s4)
    80004584:	cd25                	beqz	a0,800045fc <pipealloc+0xa0>
    80004586:	e84a                	sd	s2,16(sp)
    goto bad;
  if ((pi = (struct pipe *)kalloc()) == 0)
    80004588:	d82fc0ef          	jal	80000b0a <kalloc>
    8000458c:	892a                	mv	s2,a0
    8000458e:	c12d                	beqz	a0,800045f0 <pipealloc+0x94>
    80004590:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004592:	4985                	li	s3,1
    80004594:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004598:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    8000459c:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    800045a0:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    800045a4:	00003597          	auipc	a1,0x3
    800045a8:	02458593          	addi	a1,a1,36 # 800075c8 <etext+0x5c8>
    800045ac:	daefc0ef          	jal	80000b5a <initlock>
  (*f0)->type = FD_PIPE;
    800045b0:	609c                	ld	a5,0(s1)
    800045b2:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    800045b6:	609c                	ld	a5,0(s1)
    800045b8:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    800045bc:	609c                	ld	a5,0(s1)
    800045be:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    800045c2:	609c                	ld	a5,0(s1)
    800045c4:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    800045c8:	000a3783          	ld	a5,0(s4)
    800045cc:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    800045d0:	000a3783          	ld	a5,0(s4)
    800045d4:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    800045d8:	000a3783          	ld	a5,0(s4)
    800045dc:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    800045e0:	000a3783          	ld	a5,0(s4)
    800045e4:	0127b823          	sd	s2,16(a5)
  return 0;
    800045e8:	4501                	li	a0,0
    800045ea:	6942                	ld	s2,16(sp)
    800045ec:	69a2                	ld	s3,8(sp)
    800045ee:	a01d                	j	80004614 <pipealloc+0xb8>

bad:
  if (pi)
    kfree((char *)pi);
  if (*f0)
    800045f0:	6088                	ld	a0,0(s1)
    800045f2:	c119                	beqz	a0,800045f8 <pipealloc+0x9c>
    800045f4:	6942                	ld	s2,16(sp)
    800045f6:	a029                	j	80004600 <pipealloc+0xa4>
    800045f8:	6942                	ld	s2,16(sp)
    800045fa:	a029                	j	80004604 <pipealloc+0xa8>
    800045fc:	6088                	ld	a0,0(s1)
    800045fe:	c10d                	beqz	a0,80004620 <pipealloc+0xc4>
    fileclose(*f0);
    80004600:	c31ff0ef          	jal	80004230 <fileclose>
  if (*f1)
    80004604:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004608:	557d                	li	a0,-1
  if (*f1)
    8000460a:	c789                	beqz	a5,80004614 <pipealloc+0xb8>
    fileclose(*f1);
    8000460c:	853e                	mv	a0,a5
    8000460e:	c23ff0ef          	jal	80004230 <fileclose>
  return -1;
    80004612:	557d                	li	a0,-1
}
    80004614:	70a2                	ld	ra,40(sp)
    80004616:	7402                	ld	s0,32(sp)
    80004618:	64e2                	ld	s1,24(sp)
    8000461a:	6a02                	ld	s4,0(sp)
    8000461c:	6145                	addi	sp,sp,48
    8000461e:	8082                	ret
  return -1;
    80004620:	557d                	li	a0,-1
    80004622:	bfcd                	j	80004614 <pipealloc+0xb8>

0000000080004624 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004624:	1101                	addi	sp,sp,-32
    80004626:	ec06                	sd	ra,24(sp)
    80004628:	e822                	sd	s0,16(sp)
    8000462a:	e426                	sd	s1,8(sp)
    8000462c:	e04a                	sd	s2,0(sp)
    8000462e:	1000                	addi	s0,sp,32
    80004630:	84aa                	mv	s1,a0
    80004632:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004634:	d9cfc0ef          	jal	80000bd0 <acquire>
  if (writable) {
    80004638:	02090763          	beqz	s2,80004666 <pipeclose+0x42>
    pi->writeopen = 0;
    8000463c:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004640:	21848513          	addi	a0,s1,536
    80004644:	937fd0ef          	jal	80001f7a <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if (pi->readopen == 0 && pi->writeopen == 0) {
    80004648:	2204b783          	ld	a5,544(s1)
    8000464c:	e785                	bnez	a5,80004674 <pipeclose+0x50>
    release(&pi->lock);
    8000464e:	8526                	mv	a0,s1
    80004650:	e0cfc0ef          	jal	80000c5c <release>
    kfree((char *)pi);
    80004654:	8526                	mv	a0,s1
    80004656:	bd2fc0ef          	jal	80000a28 <kfree>
  } else
    release(&pi->lock);
}
    8000465a:	60e2                	ld	ra,24(sp)
    8000465c:	6442                	ld	s0,16(sp)
    8000465e:	64a2                	ld	s1,8(sp)
    80004660:	6902                	ld	s2,0(sp)
    80004662:	6105                	addi	sp,sp,32
    80004664:	8082                	ret
    pi->readopen = 0;
    80004666:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    8000466a:	21c48513          	addi	a0,s1,540
    8000466e:	90dfd0ef          	jal	80001f7a <wakeup>
    80004672:	bfd9                	j	80004648 <pipeclose+0x24>
    release(&pi->lock);
    80004674:	8526                	mv	a0,s1
    80004676:	de6fc0ef          	jal	80000c5c <release>
}
    8000467a:	b7c5                	j	8000465a <pipeclose+0x36>

000000008000467c <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    8000467c:	711d                	addi	sp,sp,-96
    8000467e:	ec86                	sd	ra,88(sp)
    80004680:	e8a2                	sd	s0,80(sp)
    80004682:	e4a6                	sd	s1,72(sp)
    80004684:	e0ca                	sd	s2,64(sp)
    80004686:	fc4e                	sd	s3,56(sp)
    80004688:	f852                	sd	s4,48(sp)
    8000468a:	f456                	sd	s5,40(sp)
    8000468c:	1080                	addi	s0,sp,96
    8000468e:	84aa                	mv	s1,a0
    80004690:	8aae                	mv	s5,a1
    80004692:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004694:	a76fd0ef          	jal	8000190a <myproc>
    80004698:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    8000469a:	8526                	mv	a0,s1
    8000469c:	d34fc0ef          	jal	80000bd0 <acquire>
  while (i < n) {
    800046a0:	0d405e63          	blez	s4,8000477c <pipewrite+0x100>
    800046a4:	f05a                	sd	s6,32(sp)
    800046a6:	ec5e                	sd	s7,24(sp)
    800046a8:	e862                	sd	s8,16(sp)
  int i = 0;
    800046aa:	4901                	li	s2,0
      release(&pi->lock);
      sleep();
      acquire(&pi->lock);
    } else {
      char ch;
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    800046ac:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    800046ae:	21848c13          	addi	s8,s1,536
      sleep_prepare(&pi->nwrite);
    800046b2:	21c48b93          	addi	s7,s1,540
    800046b6:	a091                	j	800046fa <pipewrite+0x7e>
      release(&pi->lock);
    800046b8:	8526                	mv	a0,s1
    800046ba:	da2fc0ef          	jal	80000c5c <release>
      return -1;
    800046be:	597d                	li	s2,-1
    800046c0:	7b02                	ld	s6,32(sp)
    800046c2:	6be2                	ld	s7,24(sp)
    800046c4:	6c42                	ld	s8,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    800046c6:	854a                	mv	a0,s2
    800046c8:	60e6                	ld	ra,88(sp)
    800046ca:	6446                	ld	s0,80(sp)
    800046cc:	64a6                	ld	s1,72(sp)
    800046ce:	6906                	ld	s2,64(sp)
    800046d0:	79e2                	ld	s3,56(sp)
    800046d2:	7a42                	ld	s4,48(sp)
    800046d4:	7aa2                	ld	s5,40(sp)
    800046d6:	6125                	addi	sp,sp,96
    800046d8:	8082                	ret
      wakeup(&pi->nread);
    800046da:	8562                	mv	a0,s8
    800046dc:	89ffd0ef          	jal	80001f7a <wakeup>
      sleep_prepare(&pi->nwrite);
    800046e0:	855e                	mv	a0,s7
    800046e2:	82dfd0ef          	jal	80001f0e <sleep_prepare>
      release(&pi->lock);
    800046e6:	8526                	mv	a0,s1
    800046e8:	d74fc0ef          	jal	80000c5c <release>
      sleep();
    800046ec:	85ffd0ef          	jal	80001f4a <sleep>
      acquire(&pi->lock);
    800046f0:	8526                	mv	a0,s1
    800046f2:	cdefc0ef          	jal	80000bd0 <acquire>
  while (i < n) {
    800046f6:	07495863          	bge	s2,s4,80004766 <pipewrite+0xea>
    if (pi->readopen == 0 || killed(pr)) {
    800046fa:	2204a783          	lw	a5,544(s1)
    800046fe:	dfcd                	beqz	a5,800046b8 <pipewrite+0x3c>
    80004700:	854e                	mv	a0,s3
    80004702:	a67fd0ef          	jal	80002168 <killed>
    80004706:	f94d                	bnez	a0,800046b8 <pipewrite+0x3c>
    if (pi->nwrite == pi->nread + PIPESIZE) { //DOC: pipewrite-full
    80004708:	2184a783          	lw	a5,536(s1)
    8000470c:	21c4a703          	lw	a4,540(s1)
    80004710:	2007879b          	addiw	a5,a5,512
    80004714:	fcf703e3          	beq	a4,a5,800046da <pipewrite+0x5e>
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004718:	4705                	li	a4,1
    8000471a:	015906b3          	add	a3,s2,s5
    8000471e:	faf40613          	addi	a2,s0,-81
    80004722:	0489b583          	ld	a1,72(s3)
    80004726:	0509b503          	ld	a0,80(s3)
    8000472a:	f03fc0ef          	jal	8000162c <copyin>
    8000472e:	03650163          	beq	a0,s6,80004750 <pipewrite+0xd4>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004732:	21c4a783          	lw	a5,540(s1)
    80004736:	0017871b          	addiw	a4,a5,1
    8000473a:	20e4ae23          	sw	a4,540(s1)
    8000473e:	1ff7f793          	andi	a5,a5,511
    80004742:	97a6                	add	a5,a5,s1
    80004744:	faf44703          	lbu	a4,-81(s0)
    80004748:	00e78c23          	sb	a4,24(a5)
      i++;
    8000474c:	2905                	addiw	s2,s2,1
    8000474e:	b765                	j	800046f6 <pipewrite+0x7a>
        if (i == 0)
    80004750:	00090663          	beqz	s2,8000475c <pipewrite+0xe0>
    80004754:	7b02                	ld	s6,32(sp)
    80004756:	6be2                	ld	s7,24(sp)
    80004758:	6c42                	ld	s8,16(sp)
    8000475a:	a809                	j	8000476c <pipewrite+0xf0>
          i = -1;
    8000475c:	892a                	mv	s2,a0
        break;
    8000475e:	7b02                	ld	s6,32(sp)
    80004760:	6be2                	ld	s7,24(sp)
    80004762:	6c42                	ld	s8,16(sp)
    80004764:	a021                	j	8000476c <pipewrite+0xf0>
    80004766:	7b02                	ld	s6,32(sp)
    80004768:	6be2                	ld	s7,24(sp)
    8000476a:	6c42                	ld	s8,16(sp)
  wakeup(&pi->nread);
    8000476c:	21848513          	addi	a0,s1,536
    80004770:	80bfd0ef          	jal	80001f7a <wakeup>
  release(&pi->lock);
    80004774:	8526                	mv	a0,s1
    80004776:	ce6fc0ef          	jal	80000c5c <release>
  return i;
    8000477a:	b7b1                	j	800046c6 <pipewrite+0x4a>
  int i = 0;
    8000477c:	4901                	li	s2,0
    8000477e:	b7fd                	j	8000476c <pipewrite+0xf0>

0000000080004780 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004780:	715d                	addi	sp,sp,-80
    80004782:	e486                	sd	ra,72(sp)
    80004784:	e0a2                	sd	s0,64(sp)
    80004786:	fc26                	sd	s1,56(sp)
    80004788:	f84a                	sd	s2,48(sp)
    8000478a:	f44e                	sd	s3,40(sp)
    8000478c:	f052                	sd	s4,32(sp)
    8000478e:	ec56                	sd	s5,24(sp)
    80004790:	e85a                	sd	s6,16(sp)
    80004792:	0880                	addi	s0,sp,80
    80004794:	84aa                	mv	s1,a0
    80004796:	8a2e                	mv	s4,a1
    80004798:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    8000479a:	970fd0ef          	jal	8000190a <myproc>
    8000479e:	89aa                	mv	s3,a0
  char ch;

  acquire(&pi->lock);
    800047a0:	8526                	mv	a0,s1
    800047a2:	c2efc0ef          	jal	80000bd0 <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    if (killed(pr)) {
      release(&pi->lock);
      return -1;
    }
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    800047a6:	21848b13          	addi	s6,s1,536
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    800047aa:	4901                	li	s2,0
    800047ac:	09505663          	blez	s5,80004838 <piperead+0xb8>
    800047b0:	2184a703          	lw	a4,536(s1)
    800047b4:	21c4a783          	lw	a5,540(s1)
    800047b8:	02f71b63          	bne	a4,a5,800047ee <piperead+0x6e>
    800047bc:	2244a903          	lw	s2,548(s1)
    800047c0:	02090863          	beqz	s2,800047f0 <piperead+0x70>
    if (killed(pr)) {
    800047c4:	854e                	mv	a0,s3
    800047c6:	9a3fd0ef          	jal	80002168 <killed>
    800047ca:	ed09                	bnez	a0,800047e4 <piperead+0x64>
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    800047cc:	855a                	mv	a0,s6
    800047ce:	f40fd0ef          	jal	80001f0e <sleep_prepare>
    release(&pi->lock);
    800047d2:	8526                	mv	a0,s1
    800047d4:	c88fc0ef          	jal	80000c5c <release>
    sleep();
    800047d8:	f72fd0ef          	jal	80001f4a <sleep>
    acquire(&pi->lock);
    800047dc:	8526                	mv	a0,s1
    800047de:	bf2fc0ef          	jal	80000bd0 <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    800047e2:	b7f9                	j	800047b0 <piperead+0x30>
      release(&pi->lock);
    800047e4:	8526                	mv	a0,s1
    800047e6:	c76fc0ef          	jal	80000c5c <release>
      return -1;
    800047ea:	597d                	li	s2,-1
    800047ec:	a8a9                	j	80004846 <piperead+0xc6>
    800047ee:	4901                	li	s2,0
  }
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    if (pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    800047f0:	5b7d                	li	s6,-1
    if (pi->nread == pi->nwrite)
    800047f2:	2184a783          	lw	a5,536(s1)
    800047f6:	21c4a703          	lw	a4,540(s1)
    800047fa:	02f70f63          	beq	a4,a5,80004838 <piperead+0xb8>
    ch = pi->data[pi->nread % PIPESIZE];
    800047fe:	1ff7f793          	andi	a5,a5,511
    80004802:	97a6                	add	a5,a5,s1
    80004804:	0187c783          	lbu	a5,24(a5)
    80004808:	faf40fa3          	sb	a5,-65(s0)
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    8000480c:	4705                	li	a4,1
    8000480e:	fbf40693          	addi	a3,s0,-65
    80004812:	8652                	mv	a2,s4
    80004814:	0489b583          	ld	a1,72(s3)
    80004818:	0509b503          	ld	a0,80(s3)
    8000481c:	d25fc0ef          	jal	80001540 <copyout>
    80004820:	03650e63          	beq	a0,s6,8000485c <piperead+0xdc>
      if (i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    80004824:	2184a783          	lw	a5,536(s1)
    80004828:	2785                	addiw	a5,a5,1
    8000482a:	20f4ac23          	sw	a5,536(s1)
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    8000482e:	2905                	addiw	s2,s2,1
    80004830:	0a05                	addi	s4,s4,1
    80004832:	fd2a90e3          	bne	s5,s2,800047f2 <piperead+0x72>
    80004836:	8956                	mv	s2,s5
  }
  wakeup(&pi->nwrite); //DOC: piperead-wakeup
    80004838:	21c48513          	addi	a0,s1,540
    8000483c:	f3efd0ef          	jal	80001f7a <wakeup>
  release(&pi->lock);
    80004840:	8526                	mv	a0,s1
    80004842:	c1afc0ef          	jal	80000c5c <release>
  return i;
}
    80004846:	854a                	mv	a0,s2
    80004848:	60a6                	ld	ra,72(sp)
    8000484a:	6406                	ld	s0,64(sp)
    8000484c:	74e2                	ld	s1,56(sp)
    8000484e:	7942                	ld	s2,48(sp)
    80004850:	79a2                	ld	s3,40(sp)
    80004852:	7a02                	ld	s4,32(sp)
    80004854:	6ae2                	ld	s5,24(sp)
    80004856:	6b42                	ld	s6,16(sp)
    80004858:	6161                	addi	sp,sp,80
    8000485a:	8082                	ret
      if (i == 0)
    8000485c:	fc091ee3          	bnez	s2,80004838 <piperead+0xb8>
        i = -1;
    80004860:	892a                	mv	s2,a0
    80004862:	bfd9                	j	80004838 <piperead+0xb8>

0000000080004864 <flags2perm>:
static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int
flags2perm(int flags)
{
    80004864:	1141                	addi	sp,sp,-16
    80004866:	e422                	sd	s0,8(sp)
    80004868:	0800                	addi	s0,sp,16
    8000486a:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    8000486c:	8905                	andi	a0,a0,1
    8000486e:	050e                	slli	a0,a0,0x3
    perm = PTE_X;
  if (flags & 0x2)
    80004870:	8b89                	andi	a5,a5,2
    80004872:	c399                	beqz	a5,80004878 <flags2perm+0x14>
    perm |= PTE_W;
    80004874:	00456513          	ori	a0,a0,4
  return perm;
}
    80004878:	6422                	ld	s0,8(sp)
    8000487a:	0141                	addi	sp,sp,16
    8000487c:	8082                	ret

000000008000487e <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    8000487e:	df010113          	addi	sp,sp,-528
    80004882:	20113423          	sd	ra,520(sp)
    80004886:	20813023          	sd	s0,512(sp)
    8000488a:	ffa6                	sd	s1,504(sp)
    8000488c:	fbca                	sd	s2,496(sp)
    8000488e:	0c00                	addi	s0,sp,528
    80004890:	892a                	mv	s2,a0
    80004892:	dea43c23          	sd	a0,-520(s0)
    80004896:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    8000489a:	870fd0ef          	jal	8000190a <myproc>
    8000489e:	84aa                	mv	s1,a0

  begin_op();
    800048a0:	ce4ff0ef          	jal	80003d84 <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0) {
    800048a4:	854a                	mv	a0,s2
    800048a6:	b0aff0ef          	jal	80003bb0 <namei>
    800048aa:	c931                	beqz	a0,800048fe <kexec+0x80>
    800048ac:	f3d2                	sd	s4,480(sp)
    800048ae:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    800048b0:	a8bfe0ef          	jal	8000333a <ilock>

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    800048b4:	04000713          	li	a4,64
    800048b8:	4681                	li	a3,0
    800048ba:	e5040613          	addi	a2,s0,-432
    800048be:	4581                	li	a1,0
    800048c0:	8552                	mv	a0,s4
    800048c2:	e51fe0ef          	jal	80003712 <readi>
    800048c6:	04000793          	li	a5,64
    800048ca:	00f51a63          	bne	a0,a5,800048de <kexec+0x60>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    800048ce:	e5042703          	lw	a4,-432(s0)
    800048d2:	464c47b7          	lui	a5,0x464c4
    800048d6:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    800048da:	02f70663          	beq	a4,a5,80004906 <kexec+0x88>

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip) {
    iunlockput(ip);
    800048de:	8552                	mv	a0,s4
    800048e0:	cadfe0ef          	jal	8000358c <iunlockput>
    end_op();
    800048e4:	d26ff0ef          	jal	80003e0a <end_op>
  }
  return -1;
    800048e8:	557d                	li	a0,-1
    800048ea:	7a1e                	ld	s4,480(sp)
}
    800048ec:	20813083          	ld	ra,520(sp)
    800048f0:	20013403          	ld	s0,512(sp)
    800048f4:	74fe                	ld	s1,504(sp)
    800048f6:	795e                	ld	s2,496(sp)
    800048f8:	21010113          	addi	sp,sp,528
    800048fc:	8082                	ret
    end_op();
    800048fe:	d0cff0ef          	jal	80003e0a <end_op>
    return -1;
    80004902:	557d                	li	a0,-1
    80004904:	b7e5                	j	800048ec <kexec+0x6e>
    80004906:	ebda                	sd	s6,464(sp)
  if ((pagetable = proc_pagetable(p)) == 0)
    80004908:	8526                	mv	a0,s1
    8000490a:	902fd0ef          	jal	80001a0c <proc_pagetable>
    8000490e:	8b2a                	mv	s6,a0
    80004910:	2c050963          	beqz	a0,80004be2 <kexec+0x364>
    80004914:	f7ce                	sd	s3,488(sp)
    80004916:	efd6                	sd	s5,472(sp)
    80004918:	e7de                	sd	s7,456(sp)
    8000491a:	e3e2                	sd	s8,448(sp)
    8000491c:	ff66                	sd	s9,440(sp)
    8000491e:	fb6a                	sd	s10,432(sp)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004920:	e7042d03          	lw	s10,-400(s0)
    80004924:	e8845783          	lhu	a5,-376(s0)
    80004928:	12078863          	beqz	a5,80004a58 <kexec+0x1da>
    8000492c:	f76e                	sd	s11,424(sp)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    8000492e:	4901                	li	s2,0
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004930:	4d81                	li	s11,0
    if (ph.vaddr % PGSIZE != 0)
    80004932:	6c85                	lui	s9,0x1
    80004934:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004938:	def43823          	sd	a5,-528(s0)

  for (i = 0; i < sz; i += PGSIZE) {
    pa = walkaddr(pagetable, va + i);
    if (pa == 0)
      panic("loadseg: address should exist");
    if (sz - i < PGSIZE)
    8000493c:	6a85                	lui	s5,0x1
    8000493e:	a085                	j	8000499e <kexec+0x120>
      panic("loadseg: address should exist");
    80004940:	00003517          	auipc	a0,0x3
    80004944:	c9050513          	addi	a0,a0,-880 # 800075d0 <etext+0x5d0>
    80004948:	ea9fb0ef          	jal	800007f0 <panic>
    if (sz - i < PGSIZE)
    8000494c:	2481                	sext.w	s1,s1
      n = sz - i;
    else
      n = PGSIZE;
    if (readi(ip, 0, (uint64)pa, offset + i, n) != n)
    8000494e:	8726                	mv	a4,s1
    80004950:	012c06bb          	addw	a3,s8,s2
    80004954:	4581                	li	a1,0
    80004956:	8552                	mv	a0,s4
    80004958:	dbbfe0ef          	jal	80003712 <readi>
    8000495c:	2501                	sext.w	a0,a0
    8000495e:	24a49863          	bne	s1,a0,80004bae <kexec+0x330>
  for (i = 0; i < sz; i += PGSIZE) {
    80004962:	012a893b          	addw	s2,s5,s2
    80004966:	03397363          	bgeu	s2,s3,8000498c <kexec+0x10e>
    pa = walkaddr(pagetable, va + i);
    8000496a:	02091593          	slli	a1,s2,0x20
    8000496e:	9181                	srli	a1,a1,0x20
    80004970:	95de                	add	a1,a1,s7
    80004972:	855a                	mv	a0,s6
    80004974:	e58fc0ef          	jal	80000fcc <walkaddr>
    80004978:	862a                	mv	a2,a0
    if (pa == 0)
    8000497a:	d179                	beqz	a0,80004940 <kexec+0xc2>
    if (sz - i < PGSIZE)
    8000497c:	412984bb          	subw	s1,s3,s2
    80004980:	0004879b          	sext.w	a5,s1
    80004984:	fcfcf4e3          	bgeu	s9,a5,8000494c <kexec+0xce>
    80004988:	84d6                	mv	s1,s5
    8000498a:	b7c9                	j	8000494c <kexec+0xce>
    sz = sz1;
    8000498c:	e0843903          	ld	s2,-504(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004990:	2d85                	addiw	s11,s11,1
    80004992:	038d0d1b          	addiw	s10,s10,56 # 1038 <_entry-0x7fffefc8>
    80004996:	e8845783          	lhu	a5,-376(s0)
    8000499a:	08fdd063          	bge	s11,a5,80004a1a <kexec+0x19c>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    8000499e:	2d01                	sext.w	s10,s10
    800049a0:	03800713          	li	a4,56
    800049a4:	86ea                	mv	a3,s10
    800049a6:	e1840613          	addi	a2,s0,-488
    800049aa:	4581                	li	a1,0
    800049ac:	8552                	mv	a0,s4
    800049ae:	d65fe0ef          	jal	80003712 <readi>
    800049b2:	03800793          	li	a5,56
    800049b6:	1cf51463          	bne	a0,a5,80004b7e <kexec+0x300>
    if (ph.type != ELF_PROG_LOAD)
    800049ba:	e1842783          	lw	a5,-488(s0)
    800049be:	4705                	li	a4,1
    800049c0:	fce798e3          	bne	a5,a4,80004990 <kexec+0x112>
    if (ph.memsz < ph.filesz)
    800049c4:	e4043483          	ld	s1,-448(s0)
    800049c8:	e3843783          	ld	a5,-456(s0)
    800049cc:	1af4ed63          	bltu	s1,a5,80004b86 <kexec+0x308>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    800049d0:	e2843783          	ld	a5,-472(s0)
    800049d4:	94be                	add	s1,s1,a5
    800049d6:	1af4ec63          	bltu	s1,a5,80004b8e <kexec+0x310>
    if (ph.vaddr % PGSIZE != 0)
    800049da:	df043703          	ld	a4,-528(s0)
    800049de:	8ff9                	and	a5,a5,a4
    800049e0:	1a079b63          	bnez	a5,80004b96 <kexec+0x318>
    if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz,
    800049e4:	e1c42503          	lw	a0,-484(s0)
    800049e8:	e7dff0ef          	jal	80004864 <flags2perm>
    800049ec:	86aa                	mv	a3,a0
    800049ee:	8626                	mv	a2,s1
    800049f0:	85ca                	mv	a1,s2
    800049f2:	855a                	mv	a0,s6
    800049f4:	8b1fc0ef          	jal	800012a4 <uvmalloc>
    800049f8:	e0a43423          	sd	a0,-504(s0)
    800049fc:	1a050163          	beqz	a0,80004b9e <kexec+0x320>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004a00:	e2843b83          	ld	s7,-472(s0)
    80004a04:	e2042c03          	lw	s8,-480(s0)
    80004a08:	e3842983          	lw	s3,-456(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004a0c:	00098463          	beqz	s3,80004a14 <kexec+0x196>
    80004a10:	4901                	li	s2,0
    80004a12:	bfa1                	j	8000496a <kexec+0xec>
    sz = sz1;
    80004a14:	e0843903          	ld	s2,-504(s0)
    80004a18:	bfa5                	j	80004990 <kexec+0x112>
    80004a1a:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    80004a1c:	8552                	mv	a0,s4
    80004a1e:	b6ffe0ef          	jal	8000358c <iunlockput>
  end_op();
    80004a22:	be8ff0ef          	jal	80003e0a <end_op>
  p = myproc();
    80004a26:	ee5fc0ef          	jal	8000190a <myproc>
    80004a2a:	89aa                	mv	s3,a0
  uint64 oldsz = p->sz;
    80004a2c:	04853a03          	ld	s4,72(a0)
  sz = PGROUNDUP(sz);
    80004a30:	6b85                	lui	s7,0x1
    80004a32:	1bfd                	addi	s7,s7,-1 # fff <_entry-0x7ffff001>
    80004a34:	9bca                	add	s7,s7,s2
    80004a36:	77fd                	lui	a5,0xfffff
    80004a38:	00fbfbb3          	and	s7,s7,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) ==
    80004a3c:	4691                	li	a3,4
    80004a3e:	6609                	lui	a2,0x2
    80004a40:	965e                	add	a2,a2,s7
    80004a42:	85de                	mv	a1,s7
    80004a44:	855a                	mv	a0,s6
    80004a46:	85ffc0ef          	jal	800012a4 <uvmalloc>
    80004a4a:	e0a43423          	sd	a0,-504(s0)
    80004a4e:	e519                	bnez	a0,80004a5c <kexec+0x1de>
  if (pagetable)
    80004a50:	e1743423          	sd	s7,-504(s0)
    80004a54:	4a01                	li	s4,0
    80004a56:	aaa9                	j	80004bb0 <kexec+0x332>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004a58:	4901                	li	s2,0
    80004a5a:	b7c9                	j	80004a1c <kexec+0x19e>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    80004a5c:	75f9                	lui	a1,0xffffe
    80004a5e:	8baa                	mv	s7,a0
    80004a60:	95aa                	add	a1,a1,a0
    80004a62:	855a                	mv	a0,s6
    80004a64:	a17fc0ef          	jal	8000147a <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    80004a68:	7afd                	lui	s5,0xfffff
    80004a6a:	9ade                	add	s5,s5,s7
  for (argc = 0; argv[argc]; argc++) {
    80004a6c:	e0043783          	ld	a5,-512(s0)
    80004a70:	6388                	ld	a0,0(a5)
    80004a72:	c15d                	beqz	a0,80004b18 <kexec+0x29a>
    80004a74:	e9040913          	addi	s2,s0,-368
    80004a78:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    80004a7a:	baefc0ef          	jal	80000e28 <strlen>
    80004a7e:	0015079b          	addiw	a5,a0,1
    80004a82:	40fb87b3          	sub	a5,s7,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004a86:	ff07fb93          	andi	s7,a5,-16
    if (sp < stackbase)
    80004a8a:	115bee63          	bltu	s7,s5,80004ba6 <kexec+0x328>
    if (copyout(pagetable, sz, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004a8e:	e0043c83          	ld	s9,-512(s0)
    80004a92:	000cbc03          	ld	s8,0(s9)
    80004a96:	8562                	mv	a0,s8
    80004a98:	b90fc0ef          	jal	80000e28 <strlen>
    80004a9c:	0015071b          	addiw	a4,a0,1
    80004aa0:	86e2                	mv	a3,s8
    80004aa2:	865e                	mv	a2,s7
    80004aa4:	e0843583          	ld	a1,-504(s0)
    80004aa8:	855a                	mv	a0,s6
    80004aaa:	a97fc0ef          	jal	80001540 <copyout>
    80004aae:	0e054e63          	bltz	a0,80004baa <kexec+0x32c>
    ustack[argc] = sp;
    80004ab2:	01793023          	sd	s7,0(s2)
  for (argc = 0; argv[argc]; argc++) {
    80004ab6:	0485                	addi	s1,s1,1
    80004ab8:	008c8793          	addi	a5,s9,8
    80004abc:	e0f43023          	sd	a5,-512(s0)
    80004ac0:	008cb503          	ld	a0,8(s9)
    80004ac4:	0921                	addi	s2,s2,8
    80004ac6:	f955                	bnez	a0,80004a7a <kexec+0x1fc>
  ustack[argc] = 0;
    80004ac8:	00349793          	slli	a5,s1,0x3
    80004acc:	f9078793          	addi	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7ffdb9c0>
    80004ad0:	97a2                	add	a5,a5,s0
    80004ad2:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    80004ad6:	00148713          	addi	a4,s1,1
    80004ada:	070e                	slli	a4,a4,0x3
    80004adc:	40eb8933          	sub	s2,s7,a4
  sp -= sp % 16;
    80004ae0:	ff097913          	andi	s2,s2,-16
  sz = sz1;
    80004ae4:	e0843583          	ld	a1,-504(s0)
    80004ae8:	8bae                	mv	s7,a1
  if (sp < stackbase)
    80004aea:	f75963e3          	bltu	s2,s5,80004a50 <kexec+0x1d2>
  if (copyout(pagetable, sz, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) <
    80004aee:	e9040693          	addi	a3,s0,-368
    80004af2:	864a                	mv	a2,s2
    80004af4:	855a                	mv	a0,s6
    80004af6:	a4bfc0ef          	jal	80001540 <copyout>
    80004afa:	0e054663          	bltz	a0,80004be6 <kexec+0x368>
  p->trapframe->a1 = sp;
    80004afe:	0589b783          	ld	a5,88(s3)
    80004b02:	0727bc23          	sd	s2,120(a5)
  for (last = s = path; *s; s++)
    80004b06:	df843783          	ld	a5,-520(s0)
    80004b0a:	0007c703          	lbu	a4,0(a5)
    80004b0e:	c315                	beqz	a4,80004b32 <kexec+0x2b4>
    80004b10:	0785                	addi	a5,a5,1
    if (*s == '/')
    80004b12:	02f00693          	li	a3,47
    80004b16:	a809                	j	80004b28 <kexec+0x2aa>
  sp = sz;
    80004b18:	e0843b83          	ld	s7,-504(s0)
  for (argc = 0; argv[argc]; argc++) {
    80004b1c:	4481                	li	s1,0
    80004b1e:	b76d                	j	80004ac8 <kexec+0x24a>
  for (last = s = path; *s; s++)
    80004b20:	0785                	addi	a5,a5,1
    80004b22:	fff7c703          	lbu	a4,-1(a5)
    80004b26:	c711                	beqz	a4,80004b32 <kexec+0x2b4>
    if (*s == '/')
    80004b28:	fed71ce3          	bne	a4,a3,80004b20 <kexec+0x2a2>
      last = s + 1;
    80004b2c:	def43c23          	sd	a5,-520(s0)
    80004b30:	bfc5                	j	80004b20 <kexec+0x2a2>
  safestrcpy(p->name, last, sizeof(p->name));
    80004b32:	4641                	li	a2,16
    80004b34:	df843583          	ld	a1,-520(s0)
    80004b38:	15898513          	addi	a0,s3,344
    80004b3c:	abafc0ef          	jal	80000df6 <safestrcpy>
  oldpagetable = p->pagetable;
    80004b40:	0509b503          	ld	a0,80(s3)
  p->pagetable = pagetable;
    80004b44:	0569b823          	sd	s6,80(s3)
  p->sz = sz;
    80004b48:	e0843783          	ld	a5,-504(s0)
    80004b4c:	04f9b423          	sd	a5,72(s3)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    80004b50:	0589b783          	ld	a5,88(s3)
    80004b54:	e6843703          	ld	a4,-408(s0)
    80004b58:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    80004b5a:	0589b783          	ld	a5,88(s3)
    80004b5e:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004b62:	85d2                	mv	a1,s4
    80004b64:	f2dfc0ef          	jal	80001a90 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004b68:	0004851b          	sext.w	a0,s1
    80004b6c:	79be                	ld	s3,488(sp)
    80004b6e:	7a1e                	ld	s4,480(sp)
    80004b70:	6afe                	ld	s5,472(sp)
    80004b72:	6b5e                	ld	s6,464(sp)
    80004b74:	6bbe                	ld	s7,456(sp)
    80004b76:	6c1e                	ld	s8,448(sp)
    80004b78:	7cfa                	ld	s9,440(sp)
    80004b7a:	7d5a                	ld	s10,432(sp)
    80004b7c:	bb85                	j	800048ec <kexec+0x6e>
    80004b7e:	e1243423          	sd	s2,-504(s0)
    80004b82:	7dba                	ld	s11,424(sp)
    80004b84:	a035                	j	80004bb0 <kexec+0x332>
    80004b86:	e1243423          	sd	s2,-504(s0)
    80004b8a:	7dba                	ld	s11,424(sp)
    80004b8c:	a015                	j	80004bb0 <kexec+0x332>
    80004b8e:	e1243423          	sd	s2,-504(s0)
    80004b92:	7dba                	ld	s11,424(sp)
    80004b94:	a831                	j	80004bb0 <kexec+0x332>
    80004b96:	e1243423          	sd	s2,-504(s0)
    80004b9a:	7dba                	ld	s11,424(sp)
    80004b9c:	a811                	j	80004bb0 <kexec+0x332>
    80004b9e:	e1243423          	sd	s2,-504(s0)
    80004ba2:	7dba                	ld	s11,424(sp)
    80004ba4:	a031                	j	80004bb0 <kexec+0x332>
  ip = 0;
    80004ba6:	4a01                	li	s4,0
    80004ba8:	a021                	j	80004bb0 <kexec+0x332>
    80004baa:	4a01                	li	s4,0
  if (pagetable)
    80004bac:	a011                	j	80004bb0 <kexec+0x332>
    80004bae:	7dba                	ld	s11,424(sp)
    proc_freepagetable(pagetable, sz);
    80004bb0:	e0843583          	ld	a1,-504(s0)
    80004bb4:	855a                	mv	a0,s6
    80004bb6:	edbfc0ef          	jal	80001a90 <proc_freepagetable>
  return -1;
    80004bba:	557d                	li	a0,-1
  if (ip) {
    80004bbc:	000a1b63          	bnez	s4,80004bd2 <kexec+0x354>
    80004bc0:	79be                	ld	s3,488(sp)
    80004bc2:	7a1e                	ld	s4,480(sp)
    80004bc4:	6afe                	ld	s5,472(sp)
    80004bc6:	6b5e                	ld	s6,464(sp)
    80004bc8:	6bbe                	ld	s7,456(sp)
    80004bca:	6c1e                	ld	s8,448(sp)
    80004bcc:	7cfa                	ld	s9,440(sp)
    80004bce:	7d5a                	ld	s10,432(sp)
    80004bd0:	bb31                	j	800048ec <kexec+0x6e>
    80004bd2:	79be                	ld	s3,488(sp)
    80004bd4:	6afe                	ld	s5,472(sp)
    80004bd6:	6b5e                	ld	s6,464(sp)
    80004bd8:	6bbe                	ld	s7,456(sp)
    80004bda:	6c1e                	ld	s8,448(sp)
    80004bdc:	7cfa                	ld	s9,440(sp)
    80004bde:	7d5a                	ld	s10,432(sp)
    80004be0:	b9fd                	j	800048de <kexec+0x60>
    80004be2:	6b5e                	ld	s6,464(sp)
    80004be4:	b9ed                	j	800048de <kexec+0x60>
  sz = sz1;
    80004be6:	e0843b83          	ld	s7,-504(s0)
    80004bea:	b59d                	j	80004a50 <kexec+0x1d2>

0000000080004bec <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80004bec:	7179                	addi	sp,sp,-48
    80004bee:	f406                	sd	ra,40(sp)
    80004bf0:	f022                	sd	s0,32(sp)
    80004bf2:	ec26                	sd	s1,24(sp)
    80004bf4:	e84a                	sd	s2,16(sp)
    80004bf6:	1800                	addi	s0,sp,48
    80004bf8:	892e                	mv	s2,a1
    80004bfa:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80004bfc:	fdc40593          	addi	a1,s0,-36
    80004c00:	c45fd0ef          	jal	80002844 <argint>
  if (fd < 0 || fd >= NOFILE || (f = myproc()->ofile[fd]) == 0)
    80004c04:	fdc42703          	lw	a4,-36(s0)
    80004c08:	47bd                	li	a5,15
    80004c0a:	02e7e963          	bltu	a5,a4,80004c3c <argfd+0x50>
    80004c0e:	cfdfc0ef          	jal	8000190a <myproc>
    80004c12:	fdc42703          	lw	a4,-36(s0)
    80004c16:	01a70793          	addi	a5,a4,26
    80004c1a:	078e                	slli	a5,a5,0x3
    80004c1c:	953e                	add	a0,a0,a5
    80004c1e:	611c                	ld	a5,0(a0)
    80004c20:	c385                	beqz	a5,80004c40 <argfd+0x54>
    return -1;
  if (pfd)
    80004c22:	00090463          	beqz	s2,80004c2a <argfd+0x3e>
    *pfd = fd;
    80004c26:	00e92023          	sw	a4,0(s2)
  if (pf)
    *pf = f;
  return 0;
    80004c2a:	4501                	li	a0,0
  if (pf)
    80004c2c:	c091                	beqz	s1,80004c30 <argfd+0x44>
    *pf = f;
    80004c2e:	e09c                	sd	a5,0(s1)
}
    80004c30:	70a2                	ld	ra,40(sp)
    80004c32:	7402                	ld	s0,32(sp)
    80004c34:	64e2                	ld	s1,24(sp)
    80004c36:	6942                	ld	s2,16(sp)
    80004c38:	6145                	addi	sp,sp,48
    80004c3a:	8082                	ret
    return -1;
    80004c3c:	557d                	li	a0,-1
    80004c3e:	bfcd                	j	80004c30 <argfd+0x44>
    80004c40:	557d                	li	a0,-1
    80004c42:	b7fd                	j	80004c30 <argfd+0x44>

0000000080004c44 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80004c44:	1101                	addi	sp,sp,-32
    80004c46:	ec06                	sd	ra,24(sp)
    80004c48:	e822                	sd	s0,16(sp)
    80004c4a:	e426                	sd	s1,8(sp)
    80004c4c:	1000                	addi	s0,sp,32
    80004c4e:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80004c50:	cbbfc0ef          	jal	8000190a <myproc>
    80004c54:	862a                	mv	a2,a0

  for (fd = 0; fd < NOFILE; fd++) {
    80004c56:	0d050793          	addi	a5,a0,208
    80004c5a:	4501                	li	a0,0
    80004c5c:	46c1                	li	a3,16
    if (p->ofile[fd] == 0) {
    80004c5e:	6398                	ld	a4,0(a5)
    80004c60:	cb19                	beqz	a4,80004c76 <fdalloc+0x32>
  for (fd = 0; fd < NOFILE; fd++) {
    80004c62:	2505                	addiw	a0,a0,1
    80004c64:	07a1                	addi	a5,a5,8
    80004c66:	fed51ce3          	bne	a0,a3,80004c5e <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80004c6a:	557d                	li	a0,-1
}
    80004c6c:	60e2                	ld	ra,24(sp)
    80004c6e:	6442                	ld	s0,16(sp)
    80004c70:	64a2                	ld	s1,8(sp)
    80004c72:	6105                	addi	sp,sp,32
    80004c74:	8082                	ret
      p->ofile[fd] = f;
    80004c76:	01a50793          	addi	a5,a0,26
    80004c7a:	078e                	slli	a5,a5,0x3
    80004c7c:	963e                	add	a2,a2,a5
    80004c7e:	e204                	sd	s1,0(a2)
      return fd;
    80004c80:	b7f5                	j	80004c6c <fdalloc+0x28>

0000000080004c82 <create>:
  return -1;
}

static struct inode *
create(char *path, short type, short major, short minor)
{
    80004c82:	715d                	addi	sp,sp,-80
    80004c84:	e486                	sd	ra,72(sp)
    80004c86:	e0a2                	sd	s0,64(sp)
    80004c88:	fc26                	sd	s1,56(sp)
    80004c8a:	f84a                	sd	s2,48(sp)
    80004c8c:	f44e                	sd	s3,40(sp)
    80004c8e:	f052                	sd	s4,32(sp)
    80004c90:	ec56                	sd	s5,24(sp)
    80004c92:	0880                	addi	s0,sp,80
    80004c94:	892e                	mv	s2,a1
    80004c96:	89b2                	mv	s3,a2
    80004c98:	8a36                	mv	s4,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if ((dp = nameiparent(path, name)) == 0)
    80004c9a:	fb040593          	addi	a1,s0,-80
    80004c9e:	f2dfe0ef          	jal	80003bca <nameiparent>
    80004ca2:	8aaa                	mv	s5,a0
    80004ca4:	cd45                	beqz	a0,80004d5c <create+0xda>
    return 0;

  ilock(dp);
    80004ca6:	e94fe0ef          	jal	8000333a <ilock>

  if (dp->nlink == 0) {
    80004caa:	04aa9783          	lh	a5,74(s5) # fffffffffffff04a <end+0xffffffff7ffdba7a>
    80004cae:	cf8d                	beqz	a5,80004ce8 <create+0x66>
    iunlockput(dp);
    return 0;
  }

  // a new directory's ".." would push dp->nlink past its maximum
  if (type == T_DIR && dp->nlink >= NLINK_MAX) {
    80004cb0:	4705                	li	a4,1
    80004cb2:	04e91563          	bne	s2,a4,80004cfc <create+0x7a>
    80004cb6:	6721                	lui	a4,0x8
    80004cb8:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    80004cba:	02e78c63          	beq	a5,a4,80004cf2 <create+0x70>
    iunlockput(dp);
    return 0;
  }

  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80004cbe:	4601                	li	a2,0
    80004cc0:	fb040593          	addi	a1,s0,-80
    80004cc4:	8556                	mv	a0,s5
    80004cc6:	c73fe0ef          	jal	80003938 <dirlookup>
    80004cca:	84aa                	mv	s1,a0
    80004ccc:	e951                	bnez	a0,80004d60 <create+0xde>
      return ip;
    iunlockput(ip);
    return 0;
  }

  if ((ip = ialloc(dp->dev, type)) == 0) {
    80004cce:	85ca                	mv	a1,s2
    80004cd0:	000aa503          	lw	a0,0(s5)
    80004cd4:	cf6fe0ef          	jal	800031ca <ialloc>
    80004cd8:	84aa                	mv	s1,a0
    80004cda:	0c051e63          	bnez	a0,80004db6 <create+0x134>
    iunlockput(dp);
    80004cde:	8556                	mv	a0,s5
    80004ce0:	8adfe0ef          	jal	8000358c <iunlockput>
    return 0;
    80004ce4:	4481                	li	s1,0
    80004ce6:	a0a1                	j	80004d2e <create+0xac>
    iunlockput(dp);
    80004ce8:	8556                	mv	a0,s5
    80004cea:	8a3fe0ef          	jal	8000358c <iunlockput>
    return 0;
    80004cee:	4481                	li	s1,0
    80004cf0:	a83d                	j	80004d2e <create+0xac>
    iunlockput(dp);
    80004cf2:	8556                	mv	a0,s5
    80004cf4:	899fe0ef          	jal	8000358c <iunlockput>
    return 0;
    80004cf8:	4481                	li	s1,0
    80004cfa:	a815                	j	80004d2e <create+0xac>
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80004cfc:	4601                	li	a2,0
    80004cfe:	fb040593          	addi	a1,s0,-80
    80004d02:	8556                	mv	a0,s5
    80004d04:	c35fe0ef          	jal	80003938 <dirlookup>
    80004d08:	84aa                	mv	s1,a0
    80004d0a:	c535                	beqz	a0,80004d76 <create+0xf4>
    iunlockput(dp);
    80004d0c:	8556                	mv	a0,s5
    80004d0e:	87ffe0ef          	jal	8000358c <iunlockput>
    ilock(ip);
    80004d12:	8526                	mv	a0,s1
    80004d14:	e26fe0ef          	jal	8000333a <ilock>
    if (type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004d18:	4789                	li	a5,2
    80004d1a:	04f91963          	bne	s2,a5,80004d6c <create+0xea>
    80004d1e:	0444d783          	lhu	a5,68(s1)
    80004d22:	37f9                	addiw	a5,a5,-2
    80004d24:	17c2                	slli	a5,a5,0x30
    80004d26:	93c1                	srli	a5,a5,0x30
    80004d28:	4705                	li	a4,1
    80004d2a:	04f76163          	bltu	a4,a5,80004d6c <create+0xea>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004d2e:	8526                	mv	a0,s1
    80004d30:	60a6                	ld	ra,72(sp)
    80004d32:	6406                	ld	s0,64(sp)
    80004d34:	74e2                	ld	s1,56(sp)
    80004d36:	7942                	ld	s2,48(sp)
    80004d38:	79a2                	ld	s3,40(sp)
    80004d3a:	7a02                	ld	s4,32(sp)
    80004d3c:	6ae2                	ld	s5,24(sp)
    80004d3e:	6161                	addi	sp,sp,80
    80004d40:	8082                	ret
  ip->nlink = 0;
    80004d42:	04049523          	sh	zero,74(s1)
  iupdate(ip);
    80004d46:	8526                	mv	a0,s1
    80004d48:	d3efe0ef          	jal	80003286 <iupdate>
  iunlockput(ip);
    80004d4c:	8526                	mv	a0,s1
    80004d4e:	83ffe0ef          	jal	8000358c <iunlockput>
  iunlockput(dp);
    80004d52:	8556                	mv	a0,s5
    80004d54:	839fe0ef          	jal	8000358c <iunlockput>
  return 0;
    80004d58:	4481                	li	s1,0
    80004d5a:	bfd1                	j	80004d2e <create+0xac>
    return 0;
    80004d5c:	84aa                	mv	s1,a0
    80004d5e:	bfc1                	j	80004d2e <create+0xac>
    iunlockput(dp);
    80004d60:	8556                	mv	a0,s5
    80004d62:	82bfe0ef          	jal	8000358c <iunlockput>
    ilock(ip);
    80004d66:	8526                	mv	a0,s1
    80004d68:	dd2fe0ef          	jal	8000333a <ilock>
    iunlockput(ip);
    80004d6c:	8526                	mv	a0,s1
    80004d6e:	81ffe0ef          	jal	8000358c <iunlockput>
    return 0;
    80004d72:	4481                	li	s1,0
    80004d74:	bf6d                	j	80004d2e <create+0xac>
  if ((ip = ialloc(dp->dev, type)) == 0) {
    80004d76:	85ca                	mv	a1,s2
    80004d78:	000aa503          	lw	a0,0(s5)
    80004d7c:	c4efe0ef          	jal	800031ca <ialloc>
    80004d80:	84aa                	mv	s1,a0
    80004d82:	dd31                	beqz	a0,80004cde <create+0x5c>
  ilock(ip);
    80004d84:	8526                	mv	a0,s1
    80004d86:	db4fe0ef          	jal	8000333a <ilock>
  ip->major = major;
    80004d8a:	05349323          	sh	s3,70(s1)
  ip->minor = minor;
    80004d8e:	05449423          	sh	s4,72(s1)
  ip->nlink = 1;
    80004d92:	4785                	li	a5,1
    80004d94:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004d98:	8526                	mv	a0,s1
    80004d9a:	cecfe0ef          	jal	80003286 <iupdate>
  if (dirlink(dp, name, ip->inum) < 0)
    80004d9e:	40d0                	lw	a2,4(s1)
    80004da0:	fb040593          	addi	a1,s0,-80
    80004da4:	8556                	mv	a0,s5
    80004da6:	d71fe0ef          	jal	80003b16 <dirlink>
    80004daa:	f8054ce3          	bltz	a0,80004d42 <create+0xc0>
  iunlockput(dp);
    80004dae:	8556                	mv	a0,s5
    80004db0:	fdcfe0ef          	jal	8000358c <iunlockput>
  return ip;
    80004db4:	bfad                	j	80004d2e <create+0xac>
  ilock(ip);
    80004db6:	8526                	mv	a0,s1
    80004db8:	d82fe0ef          	jal	8000333a <ilock>
  ip->major = major;
    80004dbc:	05349323          	sh	s3,70(s1)
  ip->minor = minor;
    80004dc0:	05449423          	sh	s4,72(s1)
  ip->nlink = 1;
    80004dc4:	4785                	li	a5,1
    80004dc6:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004dca:	8526                	mv	a0,s1
    80004dcc:	cbafe0ef          	jal	80003286 <iupdate>
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80004dd0:	40d0                	lw	a2,4(s1)
    80004dd2:	00003597          	auipc	a1,0x3
    80004dd6:	82658593          	addi	a1,a1,-2010 # 800075f8 <etext+0x5f8>
    80004dda:	8526                	mv	a0,s1
    80004ddc:	d3bfe0ef          	jal	80003b16 <dirlink>
    80004de0:	f60541e3          	bltz	a0,80004d42 <create+0xc0>
    80004de4:	004aa603          	lw	a2,4(s5)
    80004de8:	00003597          	auipc	a1,0x3
    80004dec:	80858593          	addi	a1,a1,-2040 # 800075f0 <etext+0x5f0>
    80004df0:	8526                	mv	a0,s1
    80004df2:	d25fe0ef          	jal	80003b16 <dirlink>
    80004df6:	f40546e3          	bltz	a0,80004d42 <create+0xc0>
  if (dirlink(dp, name, ip->inum) < 0)
    80004dfa:	40d0                	lw	a2,4(s1)
    80004dfc:	fb040593          	addi	a1,s0,-80
    80004e00:	8556                	mv	a0,s5
    80004e02:	d15fe0ef          	jal	80003b16 <dirlink>
    80004e06:	f2054ee3          	bltz	a0,80004d42 <create+0xc0>
    dp->nlink++; // for ".."
    80004e0a:	04aad783          	lhu	a5,74(s5)
    80004e0e:	2785                	addiw	a5,a5,1
    80004e10:	04fa9523          	sh	a5,74(s5)
    iupdate(dp);
    80004e14:	8556                	mv	a0,s5
    80004e16:	c70fe0ef          	jal	80003286 <iupdate>
    80004e1a:	bf51                	j	80004dae <create+0x12c>

0000000080004e1c <sys_dup>:
{
    80004e1c:	7179                	addi	sp,sp,-48
    80004e1e:	f406                	sd	ra,40(sp)
    80004e20:	f022                	sd	s0,32(sp)
    80004e22:	1800                	addi	s0,sp,48
  if (argfd(0, 0, &f) < 0)
    80004e24:	fd840613          	addi	a2,s0,-40
    80004e28:	4581                	li	a1,0
    80004e2a:	4501                	li	a0,0
    80004e2c:	dc1ff0ef          	jal	80004bec <argfd>
    return -1;
    80004e30:	57fd                	li	a5,-1
  if (argfd(0, 0, &f) < 0)
    80004e32:	02054363          	bltz	a0,80004e58 <sys_dup+0x3c>
    80004e36:	ec26                	sd	s1,24(sp)
    80004e38:	e84a                	sd	s2,16(sp)
  if ((fd = fdalloc(f)) < 0)
    80004e3a:	fd843903          	ld	s2,-40(s0)
    80004e3e:	854a                	mv	a0,s2
    80004e40:	e05ff0ef          	jal	80004c44 <fdalloc>
    80004e44:	84aa                	mv	s1,a0
    return -1;
    80004e46:	57fd                	li	a5,-1
  if ((fd = fdalloc(f)) < 0)
    80004e48:	00054d63          	bltz	a0,80004e62 <sys_dup+0x46>
  filedup(f);
    80004e4c:	854a                	mv	a0,s2
    80004e4e:	b9cff0ef          	jal	800041ea <filedup>
  return fd;
    80004e52:	87a6                	mv	a5,s1
    80004e54:	64e2                	ld	s1,24(sp)
    80004e56:	6942                	ld	s2,16(sp)
}
    80004e58:	853e                	mv	a0,a5
    80004e5a:	70a2                	ld	ra,40(sp)
    80004e5c:	7402                	ld	s0,32(sp)
    80004e5e:	6145                	addi	sp,sp,48
    80004e60:	8082                	ret
    80004e62:	64e2                	ld	s1,24(sp)
    80004e64:	6942                	ld	s2,16(sp)
    80004e66:	bfcd                	j	80004e58 <sys_dup+0x3c>

0000000080004e68 <sys_read>:
{
    80004e68:	7179                	addi	sp,sp,-48
    80004e6a:	f406                	sd	ra,40(sp)
    80004e6c:	f022                	sd	s0,32(sp)
    80004e6e:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004e70:	fd840593          	addi	a1,s0,-40
    80004e74:	4505                	li	a0,1
    80004e76:	9ebfd0ef          	jal	80002860 <argaddr>
  argint(2, &n);
    80004e7a:	fe440593          	addi	a1,s0,-28
    80004e7e:	4509                	li	a0,2
    80004e80:	9c5fd0ef          	jal	80002844 <argint>
  if (argfd(0, 0, &f) < 0)
    80004e84:	fe840613          	addi	a2,s0,-24
    80004e88:	4581                	li	a1,0
    80004e8a:	4501                	li	a0,0
    80004e8c:	d61ff0ef          	jal	80004bec <argfd>
    80004e90:	87aa                	mv	a5,a0
    return -1;
    80004e92:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80004e94:	0007ca63          	bltz	a5,80004ea8 <sys_read+0x40>
  return fileread(f, p, n);
    80004e98:	fe442603          	lw	a2,-28(s0)
    80004e9c:	fd843583          	ld	a1,-40(s0)
    80004ea0:	fe843503          	ld	a0,-24(s0)
    80004ea4:	cbcff0ef          	jal	80004360 <fileread>
}
    80004ea8:	70a2                	ld	ra,40(sp)
    80004eaa:	7402                	ld	s0,32(sp)
    80004eac:	6145                	addi	sp,sp,48
    80004eae:	8082                	ret

0000000080004eb0 <sys_write>:
{
    80004eb0:	7179                	addi	sp,sp,-48
    80004eb2:	f406                	sd	ra,40(sp)
    80004eb4:	f022                	sd	s0,32(sp)
    80004eb6:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004eb8:	fd840593          	addi	a1,s0,-40
    80004ebc:	4505                	li	a0,1
    80004ebe:	9a3fd0ef          	jal	80002860 <argaddr>
  argint(2, &n);
    80004ec2:	fe440593          	addi	a1,s0,-28
    80004ec6:	4509                	li	a0,2
    80004ec8:	97dfd0ef          	jal	80002844 <argint>
  if (argfd(0, 0, &f) < 0)
    80004ecc:	fe840613          	addi	a2,s0,-24
    80004ed0:	4581                	li	a1,0
    80004ed2:	4501                	li	a0,0
    80004ed4:	d19ff0ef          	jal	80004bec <argfd>
    80004ed8:	87aa                	mv	a5,a0
    return -1;
    80004eda:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80004edc:	0007ca63          	bltz	a5,80004ef0 <sys_write+0x40>
  return filewrite(f, p, n);
    80004ee0:	fe442603          	lw	a2,-28(s0)
    80004ee4:	fd843583          	ld	a1,-40(s0)
    80004ee8:	fe843503          	ld	a0,-24(s0)
    80004eec:	d3eff0ef          	jal	8000442a <filewrite>
}
    80004ef0:	70a2                	ld	ra,40(sp)
    80004ef2:	7402                	ld	s0,32(sp)
    80004ef4:	6145                	addi	sp,sp,48
    80004ef6:	8082                	ret

0000000080004ef8 <sys_close>:
{
    80004ef8:	1101                	addi	sp,sp,-32
    80004efa:	ec06                	sd	ra,24(sp)
    80004efc:	e822                	sd	s0,16(sp)
    80004efe:	1000                	addi	s0,sp,32
  if (argfd(0, &fd, &f) < 0)
    80004f00:	fe040613          	addi	a2,s0,-32
    80004f04:	fec40593          	addi	a1,s0,-20
    80004f08:	4501                	li	a0,0
    80004f0a:	ce3ff0ef          	jal	80004bec <argfd>
    return -1;
    80004f0e:	57fd                	li	a5,-1
  if (argfd(0, &fd, &f) < 0)
    80004f10:	02054063          	bltz	a0,80004f30 <sys_close+0x38>
  myproc()->ofile[fd] = 0;
    80004f14:	9f7fc0ef          	jal	8000190a <myproc>
    80004f18:	fec42783          	lw	a5,-20(s0)
    80004f1c:	07e9                	addi	a5,a5,26
    80004f1e:	078e                	slli	a5,a5,0x3
    80004f20:	953e                	add	a0,a0,a5
    80004f22:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80004f26:	fe043503          	ld	a0,-32(s0)
    80004f2a:	b06ff0ef          	jal	80004230 <fileclose>
  return 0;
    80004f2e:	4781                	li	a5,0
}
    80004f30:	853e                	mv	a0,a5
    80004f32:	60e2                	ld	ra,24(sp)
    80004f34:	6442                	ld	s0,16(sp)
    80004f36:	6105                	addi	sp,sp,32
    80004f38:	8082                	ret

0000000080004f3a <sys_fstat>:
{
    80004f3a:	1101                	addi	sp,sp,-32
    80004f3c:	ec06                	sd	ra,24(sp)
    80004f3e:	e822                	sd	s0,16(sp)
    80004f40:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80004f42:	fe040593          	addi	a1,s0,-32
    80004f46:	4505                	li	a0,1
    80004f48:	919fd0ef          	jal	80002860 <argaddr>
  if (argfd(0, 0, &f) < 0)
    80004f4c:	fe840613          	addi	a2,s0,-24
    80004f50:	4581                	li	a1,0
    80004f52:	4501                	li	a0,0
    80004f54:	c99ff0ef          	jal	80004bec <argfd>
    80004f58:	87aa                	mv	a5,a0
    return -1;
    80004f5a:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80004f5c:	0007c863          	bltz	a5,80004f6c <sys_fstat+0x32>
  return filestat(f, st);
    80004f60:	fe043583          	ld	a1,-32(s0)
    80004f64:	fe843503          	ld	a0,-24(s0)
    80004f68:	b8aff0ef          	jal	800042f2 <filestat>
}
    80004f6c:	60e2                	ld	ra,24(sp)
    80004f6e:	6442                	ld	s0,16(sp)
    80004f70:	6105                	addi	sp,sp,32
    80004f72:	8082                	ret

0000000080004f74 <sys_link>:
{
    80004f74:	7169                	addi	sp,sp,-304
    80004f76:	f606                	sd	ra,296(sp)
    80004f78:	f222                	sd	s0,288(sp)
    80004f7a:	1a00                	addi	s0,sp,304
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004f7c:	08000613          	li	a2,128
    80004f80:	ed040593          	addi	a1,s0,-304
    80004f84:	4501                	li	a0,0
    80004f86:	8f7fd0ef          	jal	8000287c <argstr>
    return -1;
    80004f8a:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004f8c:	10054163          	bltz	a0,8000508e <sys_link+0x11a>
    80004f90:	08000613          	li	a2,128
    80004f94:	f5040593          	addi	a1,s0,-176
    80004f98:	4505                	li	a0,1
    80004f9a:	8e3fd0ef          	jal	8000287c <argstr>
    return -1;
    80004f9e:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004fa0:	0e054763          	bltz	a0,8000508e <sys_link+0x11a>
    80004fa4:	ee26                	sd	s1,280(sp)
  begin_op();
    80004fa6:	ddffe0ef          	jal	80003d84 <begin_op>
  if ((ip = namei(old)) == 0) {
    80004faa:	ed040513          	addi	a0,s0,-304
    80004fae:	c03fe0ef          	jal	80003bb0 <namei>
    80004fb2:	84aa                	mv	s1,a0
    80004fb4:	cd35                	beqz	a0,80005030 <sys_link+0xbc>
  ilock(ip);
    80004fb6:	b84fe0ef          	jal	8000333a <ilock>
  if (ip->type == T_DIR) {
    80004fba:	04449703          	lh	a4,68(s1)
    80004fbe:	4785                	li	a5,1
    80004fc0:	06f70d63          	beq	a4,a5,8000503a <sys_link+0xc6>
  if (ip->nlink >= NLINK_MAX) {
    80004fc4:	04a49783          	lh	a5,74(s1)
    80004fc8:	6721                	lui	a4,0x8
    80004fca:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    80004fcc:	06e78f63          	beq	a5,a4,8000504a <sys_link+0xd6>
    80004fd0:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80004fd2:	2785                	addiw	a5,a5,1
    80004fd4:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004fd8:	8526                	mv	a0,s1
    80004fda:	aacfe0ef          	jal	80003286 <iupdate>
  iunlock(ip);
    80004fde:	8526                	mv	a0,s1
    80004fe0:	c08fe0ef          	jal	800033e8 <iunlock>
  if ((dp = nameiparent(new, name)) == 0)
    80004fe4:	fd040593          	addi	a1,s0,-48
    80004fe8:	f5040513          	addi	a0,s0,-176
    80004fec:	bdffe0ef          	jal	80003bca <nameiparent>
    80004ff0:	892a                	mv	s2,a0
    80004ff2:	c93d                	beqz	a0,80005068 <sys_link+0xf4>
  ilock(dp);
    80004ff4:	b46fe0ef          	jal	8000333a <ilock>
  if (dp->nlink == 0) {
    80004ff8:	04a91783          	lh	a5,74(s2)
    80004ffc:	cfb9                	beqz	a5,8000505a <sys_link+0xe6>
  if (dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0) {
    80004ffe:	00092703          	lw	a4,0(s2)
    80005002:	409c                	lw	a5,0(s1)
    80005004:	04f71f63          	bne	a4,a5,80005062 <sys_link+0xee>
    80005008:	40d0                	lw	a2,4(s1)
    8000500a:	fd040593          	addi	a1,s0,-48
    8000500e:	854a                	mv	a0,s2
    80005010:	b07fe0ef          	jal	80003b16 <dirlink>
    80005014:	04054763          	bltz	a0,80005062 <sys_link+0xee>
  iunlockput(dp);
    80005018:	854a                	mv	a0,s2
    8000501a:	d72fe0ef          	jal	8000358c <iunlockput>
  iput(ip);
    8000501e:	8526                	mv	a0,s1
    80005020:	c9cfe0ef          	jal	800034bc <iput>
  end_op();
    80005024:	de7fe0ef          	jal	80003e0a <end_op>
  return 0;
    80005028:	4781                	li	a5,0
    8000502a:	64f2                	ld	s1,280(sp)
    8000502c:	6952                	ld	s2,272(sp)
    8000502e:	a085                	j	8000508e <sys_link+0x11a>
    end_op();
    80005030:	ddbfe0ef          	jal	80003e0a <end_op>
    return -1;
    80005034:	57fd                	li	a5,-1
    80005036:	64f2                	ld	s1,280(sp)
    80005038:	a899                	j	8000508e <sys_link+0x11a>
    iunlockput(ip);
    8000503a:	8526                	mv	a0,s1
    8000503c:	d50fe0ef          	jal	8000358c <iunlockput>
    end_op();
    80005040:	dcbfe0ef          	jal	80003e0a <end_op>
    return -1;
    80005044:	57fd                	li	a5,-1
    80005046:	64f2                	ld	s1,280(sp)
    80005048:	a099                	j	8000508e <sys_link+0x11a>
    iunlockput(ip);
    8000504a:	8526                	mv	a0,s1
    8000504c:	d40fe0ef          	jal	8000358c <iunlockput>
    end_op();
    80005050:	dbbfe0ef          	jal	80003e0a <end_op>
    return -1;
    80005054:	57fd                	li	a5,-1
    80005056:	64f2                	ld	s1,280(sp)
    80005058:	a81d                	j	8000508e <sys_link+0x11a>
    iunlockput(dp);
    8000505a:	854a                	mv	a0,s2
    8000505c:	d30fe0ef          	jal	8000358c <iunlockput>
    goto bad;
    80005060:	a021                	j	80005068 <sys_link+0xf4>
    iunlockput(dp);
    80005062:	854a                	mv	a0,s2
    80005064:	d28fe0ef          	jal	8000358c <iunlockput>
  ilock(ip);
    80005068:	8526                	mv	a0,s1
    8000506a:	ad0fe0ef          	jal	8000333a <ilock>
  ip->nlink--;
    8000506e:	04a4d783          	lhu	a5,74(s1)
    80005072:	37fd                	addiw	a5,a5,-1
    80005074:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005078:	8526                	mv	a0,s1
    8000507a:	a0cfe0ef          	jal	80003286 <iupdate>
  iunlockput(ip);
    8000507e:	8526                	mv	a0,s1
    80005080:	d0cfe0ef          	jal	8000358c <iunlockput>
  end_op();
    80005084:	d87fe0ef          	jal	80003e0a <end_op>
  return -1;
    80005088:	57fd                	li	a5,-1
    8000508a:	64f2                	ld	s1,280(sp)
    8000508c:	6952                	ld	s2,272(sp)
}
    8000508e:	853e                	mv	a0,a5
    80005090:	70b2                	ld	ra,296(sp)
    80005092:	7412                	ld	s0,288(sp)
    80005094:	6155                	addi	sp,sp,304
    80005096:	8082                	ret

0000000080005098 <sys_unlink>:
{
    80005098:	7151                	addi	sp,sp,-240
    8000509a:	f586                	sd	ra,232(sp)
    8000509c:	f1a2                	sd	s0,224(sp)
    8000509e:	1980                	addi	s0,sp,240
  if (argstr(0, path, MAXPATH) < 0)
    800050a0:	08000613          	li	a2,128
    800050a4:	f3040593          	addi	a1,s0,-208
    800050a8:	4501                	li	a0,0
    800050aa:	fd2fd0ef          	jal	8000287c <argstr>
    800050ae:	16054063          	bltz	a0,8000520e <sys_unlink+0x176>
    800050b2:	eda6                	sd	s1,216(sp)
  begin_op();
    800050b4:	cd1fe0ef          	jal	80003d84 <begin_op>
  if ((dp = nameiparent(path, name)) == 0) {
    800050b8:	fb040593          	addi	a1,s0,-80
    800050bc:	f3040513          	addi	a0,s0,-208
    800050c0:	b0bfe0ef          	jal	80003bca <nameiparent>
    800050c4:	84aa                	mv	s1,a0
    800050c6:	c945                	beqz	a0,80005176 <sys_unlink+0xde>
  ilock(dp);
    800050c8:	a72fe0ef          	jal	8000333a <ilock>
  if (namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    800050cc:	00002597          	auipc	a1,0x2
    800050d0:	52c58593          	addi	a1,a1,1324 # 800075f8 <etext+0x5f8>
    800050d4:	fb040513          	addi	a0,s0,-80
    800050d8:	84bfe0ef          	jal	80003922 <namecmp>
    800050dc:	10050e63          	beqz	a0,800051f8 <sys_unlink+0x160>
    800050e0:	00002597          	auipc	a1,0x2
    800050e4:	51058593          	addi	a1,a1,1296 # 800075f0 <etext+0x5f0>
    800050e8:	fb040513          	addi	a0,s0,-80
    800050ec:	837fe0ef          	jal	80003922 <namecmp>
    800050f0:	10050463          	beqz	a0,800051f8 <sys_unlink+0x160>
    800050f4:	e9ca                	sd	s2,208(sp)
  if ((ip = dirlookup(dp, name, &off)) == 0)
    800050f6:	f2c40613          	addi	a2,s0,-212
    800050fa:	fb040593          	addi	a1,s0,-80
    800050fe:	8526                	mv	a0,s1
    80005100:	839fe0ef          	jal	80003938 <dirlookup>
    80005104:	892a                	mv	s2,a0
    80005106:	0e050863          	beqz	a0,800051f6 <sys_unlink+0x15e>
  ilock(ip);
    8000510a:	a30fe0ef          	jal	8000333a <ilock>
  if (ip->nlink < 1)
    8000510e:	04a91783          	lh	a5,74(s2)
    80005112:	06f05763          	blez	a5,80005180 <sys_unlink+0xe8>
  if (ip->type == T_DIR && !isdirempty(ip)) {
    80005116:	04491703          	lh	a4,68(s2)
    8000511a:	4785                	li	a5,1
    8000511c:	06f70963          	beq	a4,a5,8000518e <sys_unlink+0xf6>
  memset(&de, 0, sizeof(de));
    80005120:	4641                	li	a2,16
    80005122:	4581                	li	a1,0
    80005124:	fc040513          	addi	a0,s0,-64
    80005128:	b91fb0ef          	jal	80000cb8 <memset>
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000512c:	4741                	li	a4,16
    8000512e:	f2c42683          	lw	a3,-212(s0)
    80005132:	fc040613          	addi	a2,s0,-64
    80005136:	4581                	li	a1,0
    80005138:	8526                	mv	a0,s1
    8000513a:	ed4fe0ef          	jal	8000380e <writei>
    8000513e:	47c1                	li	a5,16
    80005140:	08f51b63          	bne	a0,a5,800051d6 <sys_unlink+0x13e>
  if (ip->type == T_DIR) {
    80005144:	04491703          	lh	a4,68(s2)
    80005148:	4785                	li	a5,1
    8000514a:	08f70d63          	beq	a4,a5,800051e4 <sys_unlink+0x14c>
  iunlockput(dp);
    8000514e:	8526                	mv	a0,s1
    80005150:	c3cfe0ef          	jal	8000358c <iunlockput>
  ip->nlink--;
    80005154:	04a95783          	lhu	a5,74(s2)
    80005158:	37fd                	addiw	a5,a5,-1
    8000515a:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    8000515e:	854a                	mv	a0,s2
    80005160:	926fe0ef          	jal	80003286 <iupdate>
  iunlockput(ip);
    80005164:	854a                	mv	a0,s2
    80005166:	c26fe0ef          	jal	8000358c <iunlockput>
  end_op();
    8000516a:	ca1fe0ef          	jal	80003e0a <end_op>
  return 0;
    8000516e:	4501                	li	a0,0
    80005170:	64ee                	ld	s1,216(sp)
    80005172:	694e                	ld	s2,208(sp)
    80005174:	a849                	j	80005206 <sys_unlink+0x16e>
    end_op();
    80005176:	c95fe0ef          	jal	80003e0a <end_op>
    return -1;
    8000517a:	557d                	li	a0,-1
    8000517c:	64ee                	ld	s1,216(sp)
    8000517e:	a061                	j	80005206 <sys_unlink+0x16e>
    80005180:	e5ce                	sd	s3,200(sp)
    panic("unlink: nlink < 1");
    80005182:	00002517          	auipc	a0,0x2
    80005186:	47e50513          	addi	a0,a0,1150 # 80007600 <etext+0x600>
    8000518a:	e66fb0ef          	jal	800007f0 <panic>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    8000518e:	04c92703          	lw	a4,76(s2)
    80005192:	02000793          	li	a5,32
    80005196:	f8e7f5e3          	bgeu	a5,a4,80005120 <sys_unlink+0x88>
    8000519a:	e5ce                	sd	s3,200(sp)
    8000519c:	02000993          	li	s3,32
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800051a0:	4741                	li	a4,16
    800051a2:	86ce                	mv	a3,s3
    800051a4:	f1840613          	addi	a2,s0,-232
    800051a8:	4581                	li	a1,0
    800051aa:	854a                	mv	a0,s2
    800051ac:	d66fe0ef          	jal	80003712 <readi>
    800051b0:	47c1                	li	a5,16
    800051b2:	00f51c63          	bne	a0,a5,800051ca <sys_unlink+0x132>
    if (de.inum != 0)
    800051b6:	f1845783          	lhu	a5,-232(s0)
    800051ba:	efa1                	bnez	a5,80005212 <sys_unlink+0x17a>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    800051bc:	29c1                	addiw	s3,s3,16
    800051be:	04c92783          	lw	a5,76(s2)
    800051c2:	fcf9efe3          	bltu	s3,a5,800051a0 <sys_unlink+0x108>
    800051c6:	69ae                	ld	s3,200(sp)
    800051c8:	bfa1                	j	80005120 <sys_unlink+0x88>
      panic("isdirempty: readi");
    800051ca:	00002517          	auipc	a0,0x2
    800051ce:	44e50513          	addi	a0,a0,1102 # 80007618 <etext+0x618>
    800051d2:	e1efb0ef          	jal	800007f0 <panic>
    800051d6:	e5ce                	sd	s3,200(sp)
    panic("unlink: writei");
    800051d8:	00002517          	auipc	a0,0x2
    800051dc:	45850513          	addi	a0,a0,1112 # 80007630 <etext+0x630>
    800051e0:	e10fb0ef          	jal	800007f0 <panic>
    dp->nlink--;
    800051e4:	04a4d783          	lhu	a5,74(s1)
    800051e8:	37fd                	addiw	a5,a5,-1
    800051ea:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800051ee:	8526                	mv	a0,s1
    800051f0:	896fe0ef          	jal	80003286 <iupdate>
    800051f4:	bfa9                	j	8000514e <sys_unlink+0xb6>
    800051f6:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    800051f8:	8526                	mv	a0,s1
    800051fa:	b92fe0ef          	jal	8000358c <iunlockput>
  end_op();
    800051fe:	c0dfe0ef          	jal	80003e0a <end_op>
  return -1;
    80005202:	557d                	li	a0,-1
    80005204:	64ee                	ld	s1,216(sp)
}
    80005206:	70ae                	ld	ra,232(sp)
    80005208:	740e                	ld	s0,224(sp)
    8000520a:	616d                	addi	sp,sp,240
    8000520c:	8082                	ret
    return -1;
    8000520e:	557d                	li	a0,-1
    80005210:	bfdd                	j	80005206 <sys_unlink+0x16e>
    iunlockput(ip);
    80005212:	854a                	mv	a0,s2
    80005214:	b78fe0ef          	jal	8000358c <iunlockput>
    goto bad;
    80005218:	694e                	ld	s2,208(sp)
    8000521a:	69ae                	ld	s3,200(sp)
    8000521c:	bff1                	j	800051f8 <sys_unlink+0x160>

000000008000521e <sys_open>:

uint64
sys_open(void)
{
    8000521e:	7131                	addi	sp,sp,-192
    80005220:	fd06                	sd	ra,184(sp)
    80005222:	f922                	sd	s0,176(sp)
    80005224:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    80005226:	f4c40593          	addi	a1,s0,-180
    8000522a:	4505                	li	a0,1
    8000522c:	e18fd0ef          	jal	80002844 <argint>
  if ((n = argstr(0, path, MAXPATH)) < 0)
    80005230:	08000613          	li	a2,128
    80005234:	f5040593          	addi	a1,s0,-176
    80005238:	4501                	li	a0,0
    8000523a:	e42fd0ef          	jal	8000287c <argstr>
    8000523e:	87aa                	mv	a5,a0
    return -1;
    80005240:	557d                	li	a0,-1
  if ((n = argstr(0, path, MAXPATH)) < 0)
    80005242:	0a07c263          	bltz	a5,800052e6 <sys_open+0xc8>
    80005246:	f526                	sd	s1,168(sp)

  begin_op();
    80005248:	b3dfe0ef          	jal	80003d84 <begin_op>

  if (omode & O_CREATE) {
    8000524c:	f4c42783          	lw	a5,-180(s0)
    80005250:	2007f793          	andi	a5,a5,512
    80005254:	c3d5                	beqz	a5,800052f8 <sys_open+0xda>
    ip = create(path, T_FILE, 0, 0);
    80005256:	4681                	li	a3,0
    80005258:	4601                	li	a2,0
    8000525a:	4589                	li	a1,2
    8000525c:	f5040513          	addi	a0,s0,-176
    80005260:	a23ff0ef          	jal	80004c82 <create>
    80005264:	84aa                	mv	s1,a0
    if (ip == 0) {
    80005266:	c541                	beqz	a0,800052ee <sys_open+0xd0>
      end_op();
      return -1;
    }
  }

  if (ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)) {
    80005268:	04449703          	lh	a4,68(s1)
    8000526c:	478d                	li	a5,3
    8000526e:	00f71763          	bne	a4,a5,8000527c <sys_open+0x5e>
    80005272:	0464d703          	lhu	a4,70(s1)
    80005276:	47a5                	li	a5,9
    80005278:	0ae7ed63          	bltu	a5,a4,80005332 <sys_open+0x114>
    8000527c:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if ((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0) {
    8000527e:	f0ffe0ef          	jal	8000418c <filealloc>
    80005282:	892a                	mv	s2,a0
    80005284:	c179                	beqz	a0,8000534a <sys_open+0x12c>
    80005286:	ed4e                	sd	s3,152(sp)
    80005288:	9bdff0ef          	jal	80004c44 <fdalloc>
    8000528c:	89aa                	mv	s3,a0
    8000528e:	0a054a63          	bltz	a0,80005342 <sys_open+0x124>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if (ip->type == T_DEVICE) {
    80005292:	04449703          	lh	a4,68(s1)
    80005296:	478d                	li	a5,3
    80005298:	0cf70263          	beq	a4,a5,8000535c <sys_open+0x13e>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    8000529c:	4789                	li	a5,2
    8000529e:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    800052a2:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    800052a6:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    800052aa:	f4c42783          	lw	a5,-180(s0)
    800052ae:	0017c713          	xori	a4,a5,1
    800052b2:	8b05                	andi	a4,a4,1
    800052b4:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    800052b8:	0037f713          	andi	a4,a5,3
    800052bc:	00e03733          	snez	a4,a4
    800052c0:	00e904a3          	sb	a4,9(s2)

  if ((omode & O_TRUNC) && ip->type == T_FILE) {
    800052c4:	4007f793          	andi	a5,a5,1024
    800052c8:	c791                	beqz	a5,800052d4 <sys_open+0xb6>
    800052ca:	04449703          	lh	a4,68(s1)
    800052ce:	4789                	li	a5,2
    800052d0:	08f70d63          	beq	a4,a5,8000536a <sys_open+0x14c>
    itrunc(ip);
  }

  iunlock(ip);
    800052d4:	8526                	mv	a0,s1
    800052d6:	912fe0ef          	jal	800033e8 <iunlock>
  end_op();
    800052da:	b31fe0ef          	jal	80003e0a <end_op>

  return fd;
    800052de:	854e                	mv	a0,s3
    800052e0:	74aa                	ld	s1,168(sp)
    800052e2:	790a                	ld	s2,160(sp)
    800052e4:	69ea                	ld	s3,152(sp)
}
    800052e6:	70ea                	ld	ra,184(sp)
    800052e8:	744a                	ld	s0,176(sp)
    800052ea:	6129                	addi	sp,sp,192
    800052ec:	8082                	ret
      end_op();
    800052ee:	b1dfe0ef          	jal	80003e0a <end_op>
      return -1;
    800052f2:	557d                	li	a0,-1
    800052f4:	74aa                	ld	s1,168(sp)
    800052f6:	bfc5                	j	800052e6 <sys_open+0xc8>
    if ((ip = namei(path)) == 0) {
    800052f8:	f5040513          	addi	a0,s0,-176
    800052fc:	8b5fe0ef          	jal	80003bb0 <namei>
    80005300:	84aa                	mv	s1,a0
    80005302:	c11d                	beqz	a0,80005328 <sys_open+0x10a>
    ilock(ip);
    80005304:	836fe0ef          	jal	8000333a <ilock>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    80005308:	04449703          	lh	a4,68(s1)
    8000530c:	4785                	li	a5,1
    8000530e:	f4f71de3          	bne	a4,a5,80005268 <sys_open+0x4a>
    80005312:	f4c42783          	lw	a5,-180(s0)
    80005316:	d3bd                	beqz	a5,8000527c <sys_open+0x5e>
      iunlockput(ip);
    80005318:	8526                	mv	a0,s1
    8000531a:	a72fe0ef          	jal	8000358c <iunlockput>
      end_op();
    8000531e:	aedfe0ef          	jal	80003e0a <end_op>
      return -1;
    80005322:	557d                	li	a0,-1
    80005324:	74aa                	ld	s1,168(sp)
    80005326:	b7c1                	j	800052e6 <sys_open+0xc8>
      end_op();
    80005328:	ae3fe0ef          	jal	80003e0a <end_op>
      return -1;
    8000532c:	557d                	li	a0,-1
    8000532e:	74aa                	ld	s1,168(sp)
    80005330:	bf5d                	j	800052e6 <sys_open+0xc8>
    iunlockput(ip);
    80005332:	8526                	mv	a0,s1
    80005334:	a58fe0ef          	jal	8000358c <iunlockput>
    end_op();
    80005338:	ad3fe0ef          	jal	80003e0a <end_op>
    return -1;
    8000533c:	557d                	li	a0,-1
    8000533e:	74aa                	ld	s1,168(sp)
    80005340:	b75d                	j	800052e6 <sys_open+0xc8>
      fileclose(f);
    80005342:	854a                	mv	a0,s2
    80005344:	eedfe0ef          	jal	80004230 <fileclose>
    80005348:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    8000534a:	8526                	mv	a0,s1
    8000534c:	a40fe0ef          	jal	8000358c <iunlockput>
    end_op();
    80005350:	abbfe0ef          	jal	80003e0a <end_op>
    return -1;
    80005354:	557d                	li	a0,-1
    80005356:	74aa                	ld	s1,168(sp)
    80005358:	790a                	ld	s2,160(sp)
    8000535a:	b771                	j	800052e6 <sys_open+0xc8>
    f->type = FD_DEVICE;
    8000535c:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    80005360:	04649783          	lh	a5,70(s1)
    80005364:	02f91223          	sh	a5,36(s2)
    80005368:	bf3d                	j	800052a6 <sys_open+0x88>
    itrunc(ip);
    8000536a:	8526                	mv	a0,s1
    8000536c:	8bcfe0ef          	jal	80003428 <itrunc>
    80005370:	b795                	j	800052d4 <sys_open+0xb6>

0000000080005372 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005372:	7175                	addi	sp,sp,-144
    80005374:	e506                	sd	ra,136(sp)
    80005376:	e122                	sd	s0,128(sp)
    80005378:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    8000537a:	a0bfe0ef          	jal	80003d84 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0) {
    8000537e:	08000613          	li	a2,128
    80005382:	f7040593          	addi	a1,s0,-144
    80005386:	4501                	li	a0,0
    80005388:	cf4fd0ef          	jal	8000287c <argstr>
    8000538c:	02054363          	bltz	a0,800053b2 <sys_mkdir+0x40>
    80005390:	4681                	li	a3,0
    80005392:	4601                	li	a2,0
    80005394:	4585                	li	a1,1
    80005396:	f7040513          	addi	a0,s0,-144
    8000539a:	8e9ff0ef          	jal	80004c82 <create>
    8000539e:	c911                	beqz	a0,800053b2 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800053a0:	9ecfe0ef          	jal	8000358c <iunlockput>
  end_op();
    800053a4:	a67fe0ef          	jal	80003e0a <end_op>
  return 0;
    800053a8:	4501                	li	a0,0
}
    800053aa:	60aa                	ld	ra,136(sp)
    800053ac:	640a                	ld	s0,128(sp)
    800053ae:	6149                	addi	sp,sp,144
    800053b0:	8082                	ret
    end_op();
    800053b2:	a59fe0ef          	jal	80003e0a <end_op>
    return -1;
    800053b6:	557d                	li	a0,-1
    800053b8:	bfcd                	j	800053aa <sys_mkdir+0x38>

00000000800053ba <sys_mknod>:

uint64
sys_mknod(void)
{
    800053ba:	7135                	addi	sp,sp,-160
    800053bc:	ed06                	sd	ra,152(sp)
    800053be:	e922                	sd	s0,144(sp)
    800053c0:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    800053c2:	9c3fe0ef          	jal	80003d84 <begin_op>
  argint(1, &major);
    800053c6:	f6c40593          	addi	a1,s0,-148
    800053ca:	4505                	li	a0,1
    800053cc:	c78fd0ef          	jal	80002844 <argint>
  argint(2, &minor);
    800053d0:	f6840593          	addi	a1,s0,-152
    800053d4:	4509                	li	a0,2
    800053d6:	c6efd0ef          	jal	80002844 <argint>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    800053da:	08000613          	li	a2,128
    800053de:	f7040593          	addi	a1,s0,-144
    800053e2:	4501                	li	a0,0
    800053e4:	c98fd0ef          	jal	8000287c <argstr>
    800053e8:	02054563          	bltz	a0,80005412 <sys_mknod+0x58>
      (ip = create(path, T_DEVICE, major, minor)) == 0) {
    800053ec:	f6841683          	lh	a3,-152(s0)
    800053f0:	f6c41603          	lh	a2,-148(s0)
    800053f4:	458d                	li	a1,3
    800053f6:	f7040513          	addi	a0,s0,-144
    800053fa:	889ff0ef          	jal	80004c82 <create>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    800053fe:	c911                	beqz	a0,80005412 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005400:	98cfe0ef          	jal	8000358c <iunlockput>
  end_op();
    80005404:	a07fe0ef          	jal	80003e0a <end_op>
  return 0;
    80005408:	4501                	li	a0,0
}
    8000540a:	60ea                	ld	ra,152(sp)
    8000540c:	644a                	ld	s0,144(sp)
    8000540e:	610d                	addi	sp,sp,160
    80005410:	8082                	ret
    end_op();
    80005412:	9f9fe0ef          	jal	80003e0a <end_op>
    return -1;
    80005416:	557d                	li	a0,-1
    80005418:	bfcd                	j	8000540a <sys_mknod+0x50>

000000008000541a <sys_chdir>:

uint64
sys_chdir(void)
{
    8000541a:	7135                	addi	sp,sp,-160
    8000541c:	ed06                	sd	ra,152(sp)
    8000541e:	e922                	sd	s0,144(sp)
    80005420:	e14a                	sd	s2,128(sp)
    80005422:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80005424:	ce6fc0ef          	jal	8000190a <myproc>
    80005428:	892a                	mv	s2,a0

  begin_op();
    8000542a:	95bfe0ef          	jal	80003d84 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0) {
    8000542e:	08000613          	li	a2,128
    80005432:	f6040593          	addi	a1,s0,-160
    80005436:	4501                	li	a0,0
    80005438:	c44fd0ef          	jal	8000287c <argstr>
    8000543c:	04054363          	bltz	a0,80005482 <sys_chdir+0x68>
    80005440:	e526                	sd	s1,136(sp)
    80005442:	f6040513          	addi	a0,s0,-160
    80005446:	f6afe0ef          	jal	80003bb0 <namei>
    8000544a:	84aa                	mv	s1,a0
    8000544c:	c915                	beqz	a0,80005480 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    8000544e:	eedfd0ef          	jal	8000333a <ilock>
  if (ip->type != T_DIR) {
    80005452:	04449703          	lh	a4,68(s1)
    80005456:	4785                	li	a5,1
    80005458:	02f71963          	bne	a4,a5,8000548a <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    8000545c:	8526                	mv	a0,s1
    8000545e:	f8bfd0ef          	jal	800033e8 <iunlock>
  iput(p->cwd);
    80005462:	15093503          	ld	a0,336(s2)
    80005466:	856fe0ef          	jal	800034bc <iput>
  end_op();
    8000546a:	9a1fe0ef          	jal	80003e0a <end_op>
  p->cwd = ip;
    8000546e:	14993823          	sd	s1,336(s2)
  return 0;
    80005472:	4501                	li	a0,0
    80005474:	64aa                	ld	s1,136(sp)
}
    80005476:	60ea                	ld	ra,152(sp)
    80005478:	644a                	ld	s0,144(sp)
    8000547a:	690a                	ld	s2,128(sp)
    8000547c:	610d                	addi	sp,sp,160
    8000547e:	8082                	ret
    80005480:	64aa                	ld	s1,136(sp)
    end_op();
    80005482:	989fe0ef          	jal	80003e0a <end_op>
    return -1;
    80005486:	557d                	li	a0,-1
    80005488:	b7fd                	j	80005476 <sys_chdir+0x5c>
    iunlockput(ip);
    8000548a:	8526                	mv	a0,s1
    8000548c:	900fe0ef          	jal	8000358c <iunlockput>
    end_op();
    80005490:	97bfe0ef          	jal	80003e0a <end_op>
    return -1;
    80005494:	557d                	li	a0,-1
    80005496:	64aa                	ld	s1,136(sp)
    80005498:	bff9                	j	80005476 <sys_chdir+0x5c>

000000008000549a <sys_exec>:

uint64
sys_exec(void)
{
    8000549a:	7121                	addi	sp,sp,-448
    8000549c:	ff06                	sd	ra,440(sp)
    8000549e:	fb22                	sd	s0,432(sp)
    800054a0:	0380                	addi	s0,sp,448
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    800054a2:	e4840593          	addi	a1,s0,-440
    800054a6:	4505                	li	a0,1
    800054a8:	bb8fd0ef          	jal	80002860 <argaddr>
  if (argstr(0, path, MAXPATH) < 0) {
    800054ac:	08000613          	li	a2,128
    800054b0:	f5040593          	addi	a1,s0,-176
    800054b4:	4501                	li	a0,0
    800054b6:	bc6fd0ef          	jal	8000287c <argstr>
    800054ba:	87aa                	mv	a5,a0
    return -1;
    800054bc:	557d                	li	a0,-1
  if (argstr(0, path, MAXPATH) < 0) {
    800054be:	0c07c463          	bltz	a5,80005586 <sys_exec+0xec>
    800054c2:	f726                	sd	s1,424(sp)
    800054c4:	f34a                	sd	s2,416(sp)
    800054c6:	ef4e                	sd	s3,408(sp)
    800054c8:	eb52                	sd	s4,400(sp)
  }
  memset(argv, 0, sizeof(argv));
    800054ca:	10000613          	li	a2,256
    800054ce:	4581                	li	a1,0
    800054d0:	e5040513          	addi	a0,s0,-432
    800054d4:	fe4fb0ef          	jal	80000cb8 <memset>
  for (i = 0;; i++) {
    if (i >= NELEM(argv)) {
    800054d8:	e5040493          	addi	s1,s0,-432
  memset(argv, 0, sizeof(argv));
    800054dc:	89a6                	mv	s3,s1
    800054de:	4901                	li	s2,0
    if (i >= NELEM(argv)) {
    800054e0:	02000a13          	li	s4,32
      goto bad;
    }
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    800054e4:	00391513          	slli	a0,s2,0x3
    800054e8:	e4040593          	addi	a1,s0,-448
    800054ec:	e4843783          	ld	a5,-440(s0)
    800054f0:	953e                	add	a0,a0,a5
    800054f2:	ac6fd0ef          	jal	800027b8 <fetchaddr>
    800054f6:	02054663          	bltz	a0,80005522 <sys_exec+0x88>
      goto bad;
    }
    if (uarg == 0) {
    800054fa:	e4043783          	ld	a5,-448(s0)
    800054fe:	c3a9                	beqz	a5,80005540 <sys_exec+0xa6>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    80005500:	e0afb0ef          	jal	80000b0a <kalloc>
    80005504:	85aa                	mv	a1,a0
    80005506:	00a9b023          	sd	a0,0(s3)
    if (argv[i] == 0)
    8000550a:	cd01                	beqz	a0,80005522 <sys_exec+0x88>
      goto bad;
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    8000550c:	6605                	lui	a2,0x1
    8000550e:	e4043503          	ld	a0,-448(s0)
    80005512:	af0fd0ef          	jal	80002802 <fetchstr>
    80005516:	00054663          	bltz	a0,80005522 <sys_exec+0x88>
    if (i >= NELEM(argv)) {
    8000551a:	0905                	addi	s2,s2,1
    8000551c:	09a1                	addi	s3,s3,8
    8000551e:	fd4913e3          	bne	s2,s4,800054e4 <sys_exec+0x4a>
    kfree(argv[i]);

  return ret;

bad:
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005522:	f5040913          	addi	s2,s0,-176
    80005526:	6088                	ld	a0,0(s1)
    80005528:	c931                	beqz	a0,8000557c <sys_exec+0xe2>
    kfree(argv[i]);
    8000552a:	cfefb0ef          	jal	80000a28 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000552e:	04a1                	addi	s1,s1,8
    80005530:	ff249be3          	bne	s1,s2,80005526 <sys_exec+0x8c>
  return -1;
    80005534:	557d                	li	a0,-1
    80005536:	74ba                	ld	s1,424(sp)
    80005538:	791a                	ld	s2,416(sp)
    8000553a:	69fa                	ld	s3,408(sp)
    8000553c:	6a5a                	ld	s4,400(sp)
    8000553e:	a0a1                	j	80005586 <sys_exec+0xec>
      argv[i] = 0;
    80005540:	0009079b          	sext.w	a5,s2
    80005544:	078e                	slli	a5,a5,0x3
    80005546:	fd078793          	addi	a5,a5,-48
    8000554a:	97a2                	add	a5,a5,s0
    8000554c:	e807b023          	sd	zero,-384(a5)
  int ret = kexec(path, argv);
    80005550:	e5040593          	addi	a1,s0,-432
    80005554:	f5040513          	addi	a0,s0,-176
    80005558:	b26ff0ef          	jal	8000487e <kexec>
    8000555c:	892a                	mv	s2,a0
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000555e:	f5040993          	addi	s3,s0,-176
    80005562:	6088                	ld	a0,0(s1)
    80005564:	c511                	beqz	a0,80005570 <sys_exec+0xd6>
    kfree(argv[i]);
    80005566:	cc2fb0ef          	jal	80000a28 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000556a:	04a1                	addi	s1,s1,8
    8000556c:	ff349be3          	bne	s1,s3,80005562 <sys_exec+0xc8>
  return ret;
    80005570:	854a                	mv	a0,s2
    80005572:	74ba                	ld	s1,424(sp)
    80005574:	791a                	ld	s2,416(sp)
    80005576:	69fa                	ld	s3,408(sp)
    80005578:	6a5a                	ld	s4,400(sp)
    8000557a:	a031                	j	80005586 <sys_exec+0xec>
  return -1;
    8000557c:	557d                	li	a0,-1
    8000557e:	74ba                	ld	s1,424(sp)
    80005580:	791a                	ld	s2,416(sp)
    80005582:	69fa                	ld	s3,408(sp)
    80005584:	6a5a                	ld	s4,400(sp)
}
    80005586:	70fa                	ld	ra,440(sp)
    80005588:	745a                	ld	s0,432(sp)
    8000558a:	6139                	addi	sp,sp,448
    8000558c:	8082                	ret

000000008000558e <sys_pipe>:

uint64
sys_pipe(void)
{
    8000558e:	7139                	addi	sp,sp,-64
    80005590:	fc06                	sd	ra,56(sp)
    80005592:	f822                	sd	s0,48(sp)
    80005594:	f426                	sd	s1,40(sp)
    80005596:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005598:	b72fc0ef          	jal	8000190a <myproc>
    8000559c:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    8000559e:	fd840593          	addi	a1,s0,-40
    800055a2:	4501                	li	a0,0
    800055a4:	abcfd0ef          	jal	80002860 <argaddr>
  if (pipealloc(&rf, &wf) < 0)
    800055a8:	fc840593          	addi	a1,s0,-56
    800055ac:	fd040513          	addi	a0,s0,-48
    800055b0:	fadfe0ef          	jal	8000455c <pipealloc>
    return -1;
    800055b4:	57fd                	li	a5,-1
  if (pipealloc(&rf, &wf) < 0)
    800055b6:	0a054663          	bltz	a0,80005662 <sys_pipe+0xd4>
  fd0 = -1;
    800055ba:	fcf42223          	sw	a5,-60(s0)
  if ((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0) {
    800055be:	fd043503          	ld	a0,-48(s0)
    800055c2:	e82ff0ef          	jal	80004c44 <fdalloc>
    800055c6:	fca42223          	sw	a0,-60(s0)
    800055ca:	08054363          	bltz	a0,80005650 <sys_pipe+0xc2>
    800055ce:	fc843503          	ld	a0,-56(s0)
    800055d2:	e72ff0ef          	jal	80004c44 <fdalloc>
    800055d6:	fca42023          	sw	a0,-64(s0)
    800055da:	06054263          	bltz	a0,8000563e <sys_pipe+0xb0>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    800055de:	4711                	li	a4,4
    800055e0:	fc440693          	addi	a3,s0,-60
    800055e4:	fd843603          	ld	a2,-40(s0)
    800055e8:	64ac                	ld	a1,72(s1)
    800055ea:	68a8                	ld	a0,80(s1)
    800055ec:	f55fb0ef          	jal	80001540 <copyout>
    800055f0:	00054f63          	bltz	a0,8000560e <sys_pipe+0x80>
      copyout(p->pagetable, p->sz, fdarray + sizeof(fd0), (char *)&fd1,
    800055f4:	4711                	li	a4,4
    800055f6:	fc040693          	addi	a3,s0,-64
    800055fa:	fd843603          	ld	a2,-40(s0)
    800055fe:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80005600:	64ac                	ld	a1,72(s1)
    80005602:	68a8                	ld	a0,80(s1)
    80005604:	f3dfb0ef          	jal	80001540 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005608:	4781                	li	a5,0
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    8000560a:	04055c63          	bgez	a0,80005662 <sys_pipe+0xd4>
    p->ofile[fd0] = 0;
    8000560e:	fc442783          	lw	a5,-60(s0)
    80005612:	07e9                	addi	a5,a5,26
    80005614:	078e                	slli	a5,a5,0x3
    80005616:	97a6                	add	a5,a5,s1
    80005618:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    8000561c:	fc042783          	lw	a5,-64(s0)
    80005620:	07e9                	addi	a5,a5,26
    80005622:	078e                	slli	a5,a5,0x3
    80005624:	94be                	add	s1,s1,a5
    80005626:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    8000562a:	fd043503          	ld	a0,-48(s0)
    8000562e:	c03fe0ef          	jal	80004230 <fileclose>
    fileclose(wf);
    80005632:	fc843503          	ld	a0,-56(s0)
    80005636:	bfbfe0ef          	jal	80004230 <fileclose>
    return -1;
    8000563a:	57fd                	li	a5,-1
    8000563c:	a01d                	j	80005662 <sys_pipe+0xd4>
    if (fd0 >= 0)
    8000563e:	fc442783          	lw	a5,-60(s0)
    80005642:	0007c763          	bltz	a5,80005650 <sys_pipe+0xc2>
      p->ofile[fd0] = 0;
    80005646:	07e9                	addi	a5,a5,26
    80005648:	078e                	slli	a5,a5,0x3
    8000564a:	97a6                	add	a5,a5,s1
    8000564c:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005650:	fd043503          	ld	a0,-48(s0)
    80005654:	bddfe0ef          	jal	80004230 <fileclose>
    fileclose(wf);
    80005658:	fc843503          	ld	a0,-56(s0)
    8000565c:	bd5fe0ef          	jal	80004230 <fileclose>
    return -1;
    80005660:	57fd                	li	a5,-1
}
    80005662:	853e                	mv	a0,a5
    80005664:	70e2                	ld	ra,56(sp)
    80005666:	7442                	ld	s0,48(sp)
    80005668:	74a2                	ld	s1,40(sp)
    8000566a:	6121                	addi	sp,sp,64
    8000566c:	8082                	ret
	...

0000000080005670 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005670:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005672:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005674:	e80e                	sd	gp,16(sp)
        # sd tp, 24(sp)
        sd t0, 32(sp)
    80005676:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    80005678:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    8000567a:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    8000567c:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    8000567e:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005680:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005682:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005684:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005686:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    80005688:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    8000568a:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    8000568c:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    8000568e:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005690:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005692:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005694:	834fd0ef          	jal	800026c8 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    80005698:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    8000569a:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    8000569c:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    8000569e:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    800056a0:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    800056a2:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    800056a4:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    800056a6:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    800056a8:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    800056aa:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    800056ac:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    800056ae:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    800056b0:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    800056b2:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    800056b4:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    800056b6:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    800056b8:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    800056ba:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    800056bc:	10200073          	sret
	...

00000000800056ce <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    800056ce:	1141                	addi	sp,sp,-16
    800056d0:	e422                	sd	s0,8(sp)
    800056d2:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(volatile uint32 *)(PLIC + UART0_IRQ * 4) = 1;
    800056d4:	0c0007b7          	lui	a5,0xc000
    800056d8:	4705                	li	a4,1
    800056da:	d798                	sw	a4,40(a5)
  *(volatile uint32 *)(PLIC + VIRTIO0_IRQ * 4) = 1;
    800056dc:	0c0007b7          	lui	a5,0xc000
    800056e0:	c3d8                	sw	a4,4(a5)
}
    800056e2:	6422                	ld	s0,8(sp)
    800056e4:	0141                	addi	sp,sp,16
    800056e6:	8082                	ret

00000000800056e8 <plicinithart>:

void
plicinithart(void)
{
    800056e8:	1141                	addi	sp,sp,-16
    800056ea:	e406                	sd	ra,8(sp)
    800056ec:	e022                	sd	s0,0(sp)
    800056ee:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800056f0:	9eefc0ef          	jal	800018de <cpuid>

  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(volatile uint32 *)PLIC_SENABLE(hart) =
    800056f4:	0085179b          	slliw	a5,a0,0x8
    800056f8:	0c002737          	lui	a4,0xc002
    800056fc:	08070713          	addi	a4,a4,128 # c002080 <_entry-0x73ffdf80>
    80005700:	97ba                	add	a5,a5,a4
    80005702:	40200713          	li	a4,1026
    80005706:	c398                	sw	a4,0(a5)
    (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);

  // set this hart's S-mode priority threshold to 0.
  *(volatile uint32 *)PLIC_SPRIORITY(hart) = 0;
    80005708:	00d5151b          	slliw	a0,a0,0xd
    8000570c:	0c2017b7          	lui	a5,0xc201
    80005710:	953e                	add	a0,a0,a5
    80005712:	00052023          	sw	zero,0(a0)
}
    80005716:	60a2                	ld	ra,8(sp)
    80005718:	6402                	ld	s0,0(sp)
    8000571a:	0141                	addi	sp,sp,16
    8000571c:	8082                	ret

000000008000571e <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    8000571e:	1141                	addi	sp,sp,-16
    80005720:	e406                	sd	ra,8(sp)
    80005722:	e022                	sd	s0,0(sp)
    80005724:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005726:	9b8fc0ef          	jal	800018de <cpuid>
  int irq = *(volatile uint32 *)PLIC_SCLAIM(hart);
    8000572a:	00d5151b          	slliw	a0,a0,0xd
    8000572e:	0c2017b7          	lui	a5,0xc201
    80005732:	0791                	addi	a5,a5,4 # c201004 <_entry-0x73dfeffc>
    80005734:	953e                	add	a0,a0,a5
    80005736:	4108                	lw	a0,0(a0)
  return irq;
}
    80005738:	60a2                	ld	ra,8(sp)
    8000573a:	6402                	ld	s0,0(sp)
    8000573c:	0141                	addi	sp,sp,16
    8000573e:	8082                	ret

0000000080005740 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80005740:	1101                	addi	sp,sp,-32
    80005742:	ec06                	sd	ra,24(sp)
    80005744:	e822                	sd	s0,16(sp)
    80005746:	e426                	sd	s1,8(sp)
    80005748:	1000                	addi	s0,sp,32
    8000574a:	84aa                	mv	s1,a0
  int hart = cpuid();
    8000574c:	992fc0ef          	jal	800018de <cpuid>
  *(volatile uint32 *)PLIC_SCLAIM(hart) = irq;
    80005750:	00d5179b          	slliw	a5,a0,0xd
    80005754:	0c201737          	lui	a4,0xc201
    80005758:	0711                	addi	a4,a4,4 # c201004 <_entry-0x73dfeffc>
    8000575a:	97ba                	add	a5,a5,a4
    8000575c:	2481                	sext.w	s1,s1
    8000575e:	c384                	sw	s1,0(a5)
}
    80005760:	60e2                	ld	ra,24(sp)
    80005762:	6442                	ld	s0,16(sp)
    80005764:	64a2                	ld	s1,8(sp)
    80005766:	6105                	addi	sp,sp,32
    80005768:	8082                	ret

000000008000576a <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    8000576a:	1141                	addi	sp,sp,-16
    8000576c:	e406                	sd	ra,8(sp)
    8000576e:	e022                	sd	s0,0(sp)
    80005770:	0800                	addi	s0,sp,16
  if (i >= NUM)
    80005772:	479d                	li	a5,7
    80005774:	04a7ca63          	blt	a5,a0,800057c8 <free_desc+0x5e>
    panic("free_desc 1");
  if (disk.free[i])
    80005778:	0001e797          	auipc	a5,0x1e
    8000577c:	d1878793          	addi	a5,a5,-744 # 80023490 <disk>
    80005780:	97aa                	add	a5,a5,a0
    80005782:	0187c783          	lbu	a5,24(a5)
    80005786:	e7b9                	bnez	a5,800057d4 <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005788:	00451693          	slli	a3,a0,0x4
    8000578c:	0001e797          	auipc	a5,0x1e
    80005790:	d0478793          	addi	a5,a5,-764 # 80023490 <disk>
    80005794:	6398                	ld	a4,0(a5)
    80005796:	9736                	add	a4,a4,a3
    80005798:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    8000579c:	6398                	ld	a4,0(a5)
    8000579e:	9736                	add	a4,a4,a3
    800057a0:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    800057a4:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    800057a8:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    800057ac:	97aa                	add	a5,a5,a0
    800057ae:	4705                	li	a4,1
    800057b0:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    800057b4:	0001e517          	auipc	a0,0x1e
    800057b8:	cf450513          	addi	a0,a0,-780 # 800234a8 <disk+0x18>
    800057bc:	fbefc0ef          	jal	80001f7a <wakeup>
}
    800057c0:	60a2                	ld	ra,8(sp)
    800057c2:	6402                	ld	s0,0(sp)
    800057c4:	0141                	addi	sp,sp,16
    800057c6:	8082                	ret
    panic("free_desc 1");
    800057c8:	00002517          	auipc	a0,0x2
    800057cc:	e7850513          	addi	a0,a0,-392 # 80007640 <etext+0x640>
    800057d0:	820fb0ef          	jal	800007f0 <panic>
    panic("free_desc 2");
    800057d4:	00002517          	auipc	a0,0x2
    800057d8:	e7c50513          	addi	a0,a0,-388 # 80007650 <etext+0x650>
    800057dc:	814fb0ef          	jal	800007f0 <panic>

00000000800057e0 <virtio_disk_init>:
{
    800057e0:	1101                	addi	sp,sp,-32
    800057e2:	ec06                	sd	ra,24(sp)
    800057e4:	e822                	sd	s0,16(sp)
    800057e6:	e426                	sd	s1,8(sp)
    800057e8:	e04a                	sd	s2,0(sp)
    800057ea:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    800057ec:	00002597          	auipc	a1,0x2
    800057f0:	e7458593          	addi	a1,a1,-396 # 80007660 <etext+0x660>
    800057f4:	0001e517          	auipc	a0,0x1e
    800057f8:	dc450513          	addi	a0,a0,-572 # 800235b8 <disk+0x128>
    800057fc:	b5efb0ef          	jal	80000b5a <initlock>
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005800:	100017b7          	lui	a5,0x10001
    80005804:	4398                	lw	a4,0(a5)
    80005806:	2701                	sext.w	a4,a4
    80005808:	747277b7          	lui	a5,0x74727
    8000580c:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005810:	18f71063          	bne	a4,a5,80005990 <virtio_disk_init+0x1b0>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005814:	100017b7          	lui	a5,0x10001
    80005818:	0791                	addi	a5,a5,4 # 10001004 <_entry-0x6fffeffc>
    8000581a:	439c                	lw	a5,0(a5)
    8000581c:	2781                	sext.w	a5,a5
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    8000581e:	4709                	li	a4,2
    80005820:	16e79863          	bne	a5,a4,80005990 <virtio_disk_init+0x1b0>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005824:	100017b7          	lui	a5,0x10001
    80005828:	07a1                	addi	a5,a5,8 # 10001008 <_entry-0x6fffeff8>
    8000582a:	439c                	lw	a5,0(a5)
    8000582c:	2781                	sext.w	a5,a5
    8000582e:	16e79163          	bne	a5,a4,80005990 <virtio_disk_init+0x1b0>
      *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551) {
    80005832:	100017b7          	lui	a5,0x10001
    80005836:	47d8                	lw	a4,12(a5)
    80005838:	2701                	sext.w	a4,a4
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    8000583a:	554d47b7          	lui	a5,0x554d4
    8000583e:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005842:	14f71763          	bne	a4,a5,80005990 <virtio_disk_init+0x1b0>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005846:	100017b7          	lui	a5,0x10001
    8000584a:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    8000584e:	4705                	li	a4,1
    80005850:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005852:	470d                	li	a4,3
    80005854:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80005856:	10001737          	lui	a4,0x10001
    8000585a:	4b14                	lw	a3,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    8000585c:	c7ffe737          	lui	a4,0xc7ffe
    80005860:	55f70713          	addi	a4,a4,1375 # ffffffffc7ffe55f <end+0xffffffff47fdaf8f>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005864:	8ef9                	and	a3,a3,a4
    80005866:	10001737          	lui	a4,0x10001
    8000586a:	d314                	sw	a3,32(a4)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000586c:	472d                	li	a4,11
    8000586e:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005870:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80005874:	439c                	lw	a5,0(a5)
    80005876:	0007891b          	sext.w	s2,a5
  if (!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    8000587a:	8ba1                	andi	a5,a5,8
    8000587c:	12078063          	beqz	a5,8000599c <virtio_disk_init+0x1bc>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005880:	100017b7          	lui	a5,0x10001
    80005884:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if (*R(VIRTIO_MMIO_QUEUE_READY))
    80005888:	100017b7          	lui	a5,0x10001
    8000588c:	04478793          	addi	a5,a5,68 # 10001044 <_entry-0x6fffefbc>
    80005890:	439c                	lw	a5,0(a5)
    80005892:	2781                	sext.w	a5,a5
    80005894:	10079a63          	bnez	a5,800059a8 <virtio_disk_init+0x1c8>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005898:	100017b7          	lui	a5,0x10001
    8000589c:	03478793          	addi	a5,a5,52 # 10001034 <_entry-0x6fffefcc>
    800058a0:	439c                	lw	a5,0(a5)
    800058a2:	2781                	sext.w	a5,a5
  if (max == 0)
    800058a4:	10078863          	beqz	a5,800059b4 <virtio_disk_init+0x1d4>
  if (max < NUM)
    800058a8:	471d                	li	a4,7
    800058aa:	10f77b63          	bgeu	a4,a5,800059c0 <virtio_disk_init+0x1e0>
  disk.desc = kalloc();
    800058ae:	a5cfb0ef          	jal	80000b0a <kalloc>
    800058b2:	0001e497          	auipc	s1,0x1e
    800058b6:	bde48493          	addi	s1,s1,-1058 # 80023490 <disk>
    800058ba:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    800058bc:	a4efb0ef          	jal	80000b0a <kalloc>
    800058c0:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    800058c2:	a48fb0ef          	jal	80000b0a <kalloc>
    800058c6:	87aa                	mv	a5,a0
    800058c8:	e888                	sd	a0,16(s1)
  if (!disk.desc || !disk.avail || !disk.used)
    800058ca:	6088                	ld	a0,0(s1)
    800058cc:	10050063          	beqz	a0,800059cc <virtio_disk_init+0x1ec>
    800058d0:	0001e717          	auipc	a4,0x1e
    800058d4:	bc873703          	ld	a4,-1080(a4) # 80023498 <disk+0x8>
    800058d8:	0e070a63          	beqz	a4,800059cc <virtio_disk_init+0x1ec>
    800058dc:	0e078863          	beqz	a5,800059cc <virtio_disk_init+0x1ec>
  memset(disk.desc, 0, PGSIZE);
    800058e0:	6605                	lui	a2,0x1
    800058e2:	4581                	li	a1,0
    800058e4:	bd4fb0ef          	jal	80000cb8 <memset>
  memset(disk.avail, 0, PGSIZE);
    800058e8:	0001e497          	auipc	s1,0x1e
    800058ec:	ba848493          	addi	s1,s1,-1112 # 80023490 <disk>
    800058f0:	6605                	lui	a2,0x1
    800058f2:	4581                	li	a1,0
    800058f4:	6488                	ld	a0,8(s1)
    800058f6:	bc2fb0ef          	jal	80000cb8 <memset>
  memset(disk.used, 0, PGSIZE);
    800058fa:	6605                	lui	a2,0x1
    800058fc:	4581                	li	a1,0
    800058fe:	6888                	ld	a0,16(s1)
    80005900:	bb8fb0ef          	jal	80000cb8 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80005904:	100017b7          	lui	a5,0x10001
    80005908:	4721                	li	a4,8
    8000590a:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    8000590c:	4098                	lw	a4,0(s1)
    8000590e:	100017b7          	lui	a5,0x10001
    80005912:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80005916:	40d8                	lw	a4,4(s1)
    80005918:	100017b7          	lui	a5,0x10001
    8000591c:	08e7a223          	sw	a4,132(a5) # 10001084 <_entry-0x6fffef7c>
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80005920:	649c                	ld	a5,8(s1)
    80005922:	0007869b          	sext.w	a3,a5
    80005926:	10001737          	lui	a4,0x10001
    8000592a:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    8000592e:	9781                	srai	a5,a5,0x20
    80005930:	10001737          	lui	a4,0x10001
    80005934:	08f72a23          	sw	a5,148(a4) # 10001094 <_entry-0x6fffef6c>
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80005938:	689c                	ld	a5,16(s1)
    8000593a:	0007869b          	sext.w	a3,a5
    8000593e:	10001737          	lui	a4,0x10001
    80005942:	0ad72023          	sw	a3,160(a4) # 100010a0 <_entry-0x6fffef60>
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80005946:	9781                	srai	a5,a5,0x20
    80005948:	10001737          	lui	a4,0x10001
    8000594c:	0af72223          	sw	a5,164(a4) # 100010a4 <_entry-0x6fffef5c>
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80005950:	10001737          	lui	a4,0x10001
    80005954:	4785                	li	a5,1
    80005956:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80005958:	00f48c23          	sb	a5,24(s1)
    8000595c:	00f48ca3          	sb	a5,25(s1)
    80005960:	00f48d23          	sb	a5,26(s1)
    80005964:	00f48da3          	sb	a5,27(s1)
    80005968:	00f48e23          	sb	a5,28(s1)
    8000596c:	00f48ea3          	sb	a5,29(s1)
    80005970:	00f48f23          	sb	a5,30(s1)
    80005974:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80005978:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    8000597c:	100017b7          	lui	a5,0x10001
    80005980:	0727a823          	sw	s2,112(a5) # 10001070 <_entry-0x6fffef90>
}
    80005984:	60e2                	ld	ra,24(sp)
    80005986:	6442                	ld	s0,16(sp)
    80005988:	64a2                	ld	s1,8(sp)
    8000598a:	6902                	ld	s2,0(sp)
    8000598c:	6105                	addi	sp,sp,32
    8000598e:	8082                	ret
    panic("could not find virtio disk");
    80005990:	00002517          	auipc	a0,0x2
    80005994:	ce050513          	addi	a0,a0,-800 # 80007670 <etext+0x670>
    80005998:	e59fa0ef          	jal	800007f0 <panic>
    panic("virtio disk FEATURES_OK unset");
    8000599c:	00002517          	auipc	a0,0x2
    800059a0:	cf450513          	addi	a0,a0,-780 # 80007690 <etext+0x690>
    800059a4:	e4dfa0ef          	jal	800007f0 <panic>
    panic("virtio disk should not be ready");
    800059a8:	00002517          	auipc	a0,0x2
    800059ac:	d0850513          	addi	a0,a0,-760 # 800076b0 <etext+0x6b0>
    800059b0:	e41fa0ef          	jal	800007f0 <panic>
    panic("virtio disk has no queue 0");
    800059b4:	00002517          	auipc	a0,0x2
    800059b8:	d1c50513          	addi	a0,a0,-740 # 800076d0 <etext+0x6d0>
    800059bc:	e35fa0ef          	jal	800007f0 <panic>
    panic("virtio disk max queue too short");
    800059c0:	00002517          	auipc	a0,0x2
    800059c4:	d3050513          	addi	a0,a0,-720 # 800076f0 <etext+0x6f0>
    800059c8:	e29fa0ef          	jal	800007f0 <panic>
    panic("virtio disk kalloc");
    800059cc:	00002517          	auipc	a0,0x2
    800059d0:	d4450513          	addi	a0,a0,-700 # 80007710 <etext+0x710>
    800059d4:	e1dfa0ef          	jal	800007f0 <panic>

00000000800059d8 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    800059d8:	7159                	addi	sp,sp,-112
    800059da:	f486                	sd	ra,104(sp)
    800059dc:	f0a2                	sd	s0,96(sp)
    800059de:	eca6                	sd	s1,88(sp)
    800059e0:	e8ca                	sd	s2,80(sp)
    800059e2:	e4ce                	sd	s3,72(sp)
    800059e4:	e0d2                	sd	s4,64(sp)
    800059e6:	fc56                	sd	s5,56(sp)
    800059e8:	f85a                	sd	s6,48(sp)
    800059ea:	f45e                	sd	s7,40(sp)
    800059ec:	f062                	sd	s8,32(sp)
    800059ee:	ec66                	sd	s9,24(sp)
    800059f0:	1880                	addi	s0,sp,112
    800059f2:	8a2a                	mv	s4,a0
    800059f4:	8bae                	mv	s7,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    800059f6:	00c52c83          	lw	s9,12(a0)
    800059fa:	001c9c9b          	slliw	s9,s9,0x1
    800059fe:	1c82                	slli	s9,s9,0x20
    80005a00:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    80005a04:	0001e517          	auipc	a0,0x1e
    80005a08:	bb450513          	addi	a0,a0,-1100 # 800235b8 <disk+0x128>
    80005a0c:	9c4fb0ef          	jal	80000bd0 <acquire>
  for (int i = 0; i < 3; i++) {
    80005a10:	4981                	li	s3,0
  for (int i = 0; i < NUM; i++) {
    80005a12:	44a1                	li	s1,8
      disk.free[i] = 0;
    80005a14:	0001eb17          	auipc	s6,0x1e
    80005a18:	a7cb0b13          	addi	s6,s6,-1412 # 80023490 <disk>
  for (int i = 0; i < 3; i++) {
    80005a1c:	4a8d                	li	s5,3
  int idx[3];
  while (1) {
    if (alloc3_desc(idx) == 0) {
      break;
    }
    sleep_prepare(&disk.free[0]);
    80005a1e:	0001ec17          	auipc	s8,0x1e
    80005a22:	a8ac0c13          	addi	s8,s8,-1398 # 800234a8 <disk+0x18>
    80005a26:	a0bd                	j	80005a94 <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    80005a28:	00fb0733          	add	a4,s6,a5
    80005a2c:	00070c23          	sb	zero,24(a4) # 10001018 <_entry-0x6fffefe8>
    idx[i] = alloc_desc();
    80005a30:	c19c                	sw	a5,0(a1)
    if (idx[i] < 0) {
    80005a32:	0207c563          	bltz	a5,80005a5c <virtio_disk_rw+0x84>
  for (int i = 0; i < 3; i++) {
    80005a36:	2905                	addiw	s2,s2,1
    80005a38:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80005a3a:	07590163          	beq	s2,s5,80005a9c <virtio_disk_rw+0xc4>
    idx[i] = alloc_desc();
    80005a3e:	85b2                	mv	a1,a2
  for (int i = 0; i < NUM; i++) {
    80005a40:	0001e717          	auipc	a4,0x1e
    80005a44:	a5070713          	addi	a4,a4,-1456 # 80023490 <disk>
    80005a48:	87ce                	mv	a5,s3
    if (disk.free[i]) {
    80005a4a:	01874683          	lbu	a3,24(a4)
    80005a4e:	fee9                	bnez	a3,80005a28 <virtio_disk_rw+0x50>
  for (int i = 0; i < NUM; i++) {
    80005a50:	2785                	addiw	a5,a5,1
    80005a52:	0705                	addi	a4,a4,1
    80005a54:	fe979be3          	bne	a5,s1,80005a4a <virtio_disk_rw+0x72>
    idx[i] = alloc_desc();
    80005a58:	57fd                	li	a5,-1
    80005a5a:	c19c                	sw	a5,0(a1)
      for (int j = 0; j < i; j++)
    80005a5c:	01205d63          	blez	s2,80005a76 <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    80005a60:	f9042503          	lw	a0,-112(s0)
    80005a64:	d07ff0ef          	jal	8000576a <free_desc>
      for (int j = 0; j < i; j++)
    80005a68:	4785                	li	a5,1
    80005a6a:	0127d663          	bge	a5,s2,80005a76 <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    80005a6e:	f9442503          	lw	a0,-108(s0)
    80005a72:	cf9ff0ef          	jal	8000576a <free_desc>
    sleep_prepare(&disk.free[0]);
    80005a76:	8562                	mv	a0,s8
    80005a78:	c96fc0ef          	jal	80001f0e <sleep_prepare>
    release(&disk.vdisk_lock);
    80005a7c:	0001e917          	auipc	s2,0x1e
    80005a80:	b3c90913          	addi	s2,s2,-1220 # 800235b8 <disk+0x128>
    80005a84:	854a                	mv	a0,s2
    80005a86:	9d6fb0ef          	jal	80000c5c <release>
    sleep();
    80005a8a:	cc0fc0ef          	jal	80001f4a <sleep>
    acquire(&disk.vdisk_lock);
    80005a8e:	854a                	mv	a0,s2
    80005a90:	940fb0ef          	jal	80000bd0 <acquire>
  for (int i = 0; i < 3; i++) {
    80005a94:	f9040613          	addi	a2,s0,-112
    80005a98:	894e                	mv	s2,s3
    80005a9a:	b755                	j	80005a3e <virtio_disk_rw+0x66>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005a9c:	f9042503          	lw	a0,-112(s0)
    80005aa0:	00451693          	slli	a3,a0,0x4

  if (write)
    80005aa4:	0001e797          	auipc	a5,0x1e
    80005aa8:	9ec78793          	addi	a5,a5,-1556 # 80023490 <disk>
    80005aac:	00a50713          	addi	a4,a0,10
    80005ab0:	0712                	slli	a4,a4,0x4
    80005ab2:	973e                	add	a4,a4,a5
    80005ab4:	01703633          	snez	a2,s7
    80005ab8:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80005aba:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    80005abe:	01973823          	sd	s9,16(a4)

  disk.desc[idx[0]].addr = (uint64)buf0;
    80005ac2:	6398                	ld	a4,0(a5)
    80005ac4:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005ac6:	0a868613          	addi	a2,a3,168
    80005aca:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64)buf0;
    80005acc:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80005ace:	6390                	ld	a2,0(a5)
    80005ad0:	00d605b3          	add	a1,a2,a3
    80005ad4:	4741                	li	a4,16
    80005ad6:	c598                	sw	a4,8(a1)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80005ad8:	4805                	li	a6,1
    80005ada:	01059623          	sh	a6,12(a1)
  disk.desc[idx[0]].next = idx[1];
    80005ade:	f9442703          	lw	a4,-108(s0)
    80005ae2:	00e59723          	sh	a4,14(a1)

  disk.desc[idx[1]].addr = (uint64)b->data;
    80005ae6:	0712                	slli	a4,a4,0x4
    80005ae8:	963a                	add	a2,a2,a4
    80005aea:	058a0593          	addi	a1,s4,88
    80005aee:	e20c                	sd	a1,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80005af0:	0007b883          	ld	a7,0(a5)
    80005af4:	9746                	add	a4,a4,a7
    80005af6:	40000613          	li	a2,1024
    80005afa:	c710                	sw	a2,8(a4)
  if (write)
    80005afc:	001bb613          	seqz	a2,s7
    80005b00:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80005b04:	00166613          	ori	a2,a2,1
    80005b08:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80005b0c:	f9842583          	lw	a1,-104(s0)
    80005b10:	00b71723          	sh	a1,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80005b14:	00250613          	addi	a2,a0,2
    80005b18:	0612                	slli	a2,a2,0x4
    80005b1a:	963e                	add	a2,a2,a5
    80005b1c:	577d                	li	a4,-1
    80005b1e:	00e60823          	sb	a4,16(a2)
  disk.desc[idx[2]].addr = (uint64)&disk.info[idx[0]].status;
    80005b22:	0592                	slli	a1,a1,0x4
    80005b24:	98ae                	add	a7,a7,a1
    80005b26:	03068713          	addi	a4,a3,48
    80005b2a:	973e                	add	a4,a4,a5
    80005b2c:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80005b30:	6398                	ld	a4,0(a5)
    80005b32:	972e                	add	a4,a4,a1
    80005b34:	01072423          	sw	a6,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80005b38:	4689                	li	a3,2
    80005b3a:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80005b3e:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80005b42:	010a2223          	sw	a6,4(s4)
  disk.info[idx[0]].b = b;
    80005b46:	01463423          	sd	s4,8(a2)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005b4a:	6794                	ld	a3,8(a5)
    80005b4c:	0026d703          	lhu	a4,2(a3)
    80005b50:	8b1d                	andi	a4,a4,7
    80005b52:	0706                	slli	a4,a4,0x1
    80005b54:	96ba                	add	a3,a3,a4
    80005b56:	00a69223          	sh	a0,4(a3)

// fence for memory-mapped IO
static inline void
io_fence()
{
  asm volatile("fence iorw, iorw" ::: "memory");
    80005b5a:	0ff0000f          	fence

  io_fence();

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005b5e:	6798                	ld	a4,8(a5)
    80005b60:	00275783          	lhu	a5,2(a4)
    80005b64:	2785                	addiw	a5,a5,1
    80005b66:	00f71123          	sh	a5,2(a4)
    80005b6a:	0ff0000f          	fence

  io_fence();

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80005b6e:	100017b7          	lui	a5,0x10001
    80005b72:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while (b->disk == 1) {
    80005b76:	004a2783          	lw	a5,4(s4)
    sleep_prepare(b);
    release(&disk.vdisk_lock);
    80005b7a:	0001e497          	auipc	s1,0x1e
    80005b7e:	a3e48493          	addi	s1,s1,-1474 # 800235b8 <disk+0x128>
  while (b->disk == 1) {
    80005b82:	4905                	li	s2,1
    80005b84:	03079163          	bne	a5,a6,80005ba6 <virtio_disk_rw+0x1ce>
    sleep_prepare(b);
    80005b88:	8552                	mv	a0,s4
    80005b8a:	b84fc0ef          	jal	80001f0e <sleep_prepare>
    release(&disk.vdisk_lock);
    80005b8e:	8526                	mv	a0,s1
    80005b90:	8ccfb0ef          	jal	80000c5c <release>
    sleep();
    80005b94:	bb6fc0ef          	jal	80001f4a <sleep>
    acquire(&disk.vdisk_lock);
    80005b98:	8526                	mv	a0,s1
    80005b9a:	836fb0ef          	jal	80000bd0 <acquire>
  while (b->disk == 1) {
    80005b9e:	004a2783          	lw	a5,4(s4)
    80005ba2:	ff2783e3          	beq	a5,s2,80005b88 <virtio_disk_rw+0x1b0>
  }

  disk.info[idx[0]].b = 0;
    80005ba6:	f9042903          	lw	s2,-112(s0)
    80005baa:	00290713          	addi	a4,s2,2
    80005bae:	0712                	slli	a4,a4,0x4
    80005bb0:	0001e797          	auipc	a5,0x1e
    80005bb4:	8e078793          	addi	a5,a5,-1824 # 80023490 <disk>
    80005bb8:	97ba                	add	a5,a5,a4
    80005bba:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80005bbe:	0001e997          	auipc	s3,0x1e
    80005bc2:	8d298993          	addi	s3,s3,-1838 # 80023490 <disk>
    80005bc6:	00491713          	slli	a4,s2,0x4
    80005bca:	0009b783          	ld	a5,0(s3)
    80005bce:	97ba                	add	a5,a5,a4
    80005bd0:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80005bd4:	854a                	mv	a0,s2
    80005bd6:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005bda:	b91ff0ef          	jal	8000576a <free_desc>
    if (flag & VRING_DESC_F_NEXT)
    80005bde:	8885                	andi	s1,s1,1
    80005be0:	f0fd                	bnez	s1,80005bc6 <virtio_disk_rw+0x1ee>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80005be2:	0001e517          	auipc	a0,0x1e
    80005be6:	9d650513          	addi	a0,a0,-1578 # 800235b8 <disk+0x128>
    80005bea:	872fb0ef          	jal	80000c5c <release>
}
    80005bee:	70a6                	ld	ra,104(sp)
    80005bf0:	7406                	ld	s0,96(sp)
    80005bf2:	64e6                	ld	s1,88(sp)
    80005bf4:	6946                	ld	s2,80(sp)
    80005bf6:	69a6                	ld	s3,72(sp)
    80005bf8:	6a06                	ld	s4,64(sp)
    80005bfa:	7ae2                	ld	s5,56(sp)
    80005bfc:	7b42                	ld	s6,48(sp)
    80005bfe:	7ba2                	ld	s7,40(sp)
    80005c00:	7c02                	ld	s8,32(sp)
    80005c02:	6ce2                	ld	s9,24(sp)
    80005c04:	6165                	addi	sp,sp,112
    80005c06:	8082                	ret

0000000080005c08 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80005c08:	1101                	addi	sp,sp,-32
    80005c0a:	ec06                	sd	ra,24(sp)
    80005c0c:	e822                	sd	s0,16(sp)
    80005c0e:	e426                	sd	s1,8(sp)
    80005c10:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80005c12:	0001e497          	auipc	s1,0x1e
    80005c16:	87e48493          	addi	s1,s1,-1922 # 80023490 <disk>
    80005c1a:	0001e517          	auipc	a0,0x1e
    80005c1e:	99e50513          	addi	a0,a0,-1634 # 800235b8 <disk+0x128>
    80005c22:	faffa0ef          	jal	80000bd0 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005c26:	100017b7          	lui	a5,0x10001
    80005c2a:	53b8                	lw	a4,96(a5)
    80005c2c:	8b0d                	andi	a4,a4,3
    80005c2e:	100017b7          	lui	a5,0x10001
    80005c32:	d3f8                	sw	a4,100(a5)
    80005c34:	0ff0000f          	fence
  io_fence();

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while (disk.used_idx != disk.used->idx) {
    80005c38:	689c                	ld	a5,16(s1)
    80005c3a:	0204d703          	lhu	a4,32(s1)
    80005c3e:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80005c42:	04f70663          	beq	a4,a5,80005c8e <virtio_disk_intr+0x86>
    80005c46:	0ff0000f          	fence
    io_fence();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005c4a:	6898                	ld	a4,16(s1)
    80005c4c:	0204d783          	lhu	a5,32(s1)
    80005c50:	8b9d                	andi	a5,a5,7
    80005c52:	078e                	slli	a5,a5,0x3
    80005c54:	97ba                	add	a5,a5,a4
    80005c56:	43dc                	lw	a5,4(a5)

    if (disk.info[id].status != 0)
    80005c58:	00278713          	addi	a4,a5,2
    80005c5c:	0712                	slli	a4,a4,0x4
    80005c5e:	9726                	add	a4,a4,s1
    80005c60:	01074703          	lbu	a4,16(a4)
    80005c64:	e321                	bnez	a4,80005ca4 <virtio_disk_intr+0x9c>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005c66:	0789                	addi	a5,a5,2
    80005c68:	0792                	slli	a5,a5,0x4
    80005c6a:	97a6                	add	a5,a5,s1
    80005c6c:	6788                	ld	a0,8(a5)
    b->disk = 0; // disk is done with buf
    80005c6e:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80005c72:	b08fc0ef          	jal	80001f7a <wakeup>

    disk.used_idx += 1;
    80005c76:	0204d783          	lhu	a5,32(s1)
    80005c7a:	2785                	addiw	a5,a5,1
    80005c7c:	17c2                	slli	a5,a5,0x30
    80005c7e:	93c1                	srli	a5,a5,0x30
    80005c80:	02f49023          	sh	a5,32(s1)
  while (disk.used_idx != disk.used->idx) {
    80005c84:	6898                	ld	a4,16(s1)
    80005c86:	00275703          	lhu	a4,2(a4)
    80005c8a:	faf71ee3          	bne	a4,a5,80005c46 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80005c8e:	0001e517          	auipc	a0,0x1e
    80005c92:	92a50513          	addi	a0,a0,-1750 # 800235b8 <disk+0x128>
    80005c96:	fc7fa0ef          	jal	80000c5c <release>
}
    80005c9a:	60e2                	ld	ra,24(sp)
    80005c9c:	6442                	ld	s0,16(sp)
    80005c9e:	64a2                	ld	s1,8(sp)
    80005ca0:	6105                	addi	sp,sp,32
    80005ca2:	8082                	ret
      panic("virtio_disk_intr status");
    80005ca4:	00002517          	auipc	a0,0x2
    80005ca8:	a8450513          	addi	a0,a0,-1404 # 80007728 <etext+0x728>
    80005cac:	b45fa0ef          	jal	800007f0 <panic>
	...

0000000080006000 <_trampoline>:
    80006000:	14051073          	csrw	sscratch,a0
    80006004:	02000537          	lui	a0,0x2000
    80006008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000600a:	0536                	slli	a0,a0,0xd
    8000600c:	02153423          	sd	ra,40(a0)
    80006010:	02253823          	sd	sp,48(a0)
    80006014:	02353c23          	sd	gp,56(a0)
    80006018:	04453023          	sd	tp,64(a0)
    8000601c:	04553423          	sd	t0,72(a0)
    80006020:	04653823          	sd	t1,80(a0)
    80006024:	04753c23          	sd	t2,88(a0)
    80006028:	f120                	sd	s0,96(a0)
    8000602a:	f524                	sd	s1,104(a0)
    8000602c:	fd2c                	sd	a1,120(a0)
    8000602e:	e150                	sd	a2,128(a0)
    80006030:	e554                	sd	a3,136(a0)
    80006032:	e958                	sd	a4,144(a0)
    80006034:	ed5c                	sd	a5,152(a0)
    80006036:	0b053023          	sd	a6,160(a0)
    8000603a:	0b153423          	sd	a7,168(a0)
    8000603e:	0b253823          	sd	s2,176(a0)
    80006042:	0b353c23          	sd	s3,184(a0)
    80006046:	0d453023          	sd	s4,192(a0)
    8000604a:	0d553423          	sd	s5,200(a0)
    8000604e:	0d653823          	sd	s6,208(a0)
    80006052:	0d753c23          	sd	s7,216(a0)
    80006056:	0f853023          	sd	s8,224(a0)
    8000605a:	0f953423          	sd	s9,232(a0)
    8000605e:	0fa53823          	sd	s10,240(a0)
    80006062:	0fb53c23          	sd	s11,248(a0)
    80006066:	11c53023          	sd	t3,256(a0)
    8000606a:	11d53423          	sd	t4,264(a0)
    8000606e:	11e53823          	sd	t5,272(a0)
    80006072:	11f53c23          	sd	t6,280(a0)
    80006076:	140022f3          	csrr	t0,sscratch
    8000607a:	06553823          	sd	t0,112(a0)
    8000607e:	00853103          	ld	sp,8(a0)
    80006082:	02053203          	ld	tp,32(a0)
    80006086:	01053283          	ld	t0,16(a0)
    8000608a:	00053303          	ld	t1,0(a0)
    8000608e:	12000073          	sfence.vma
    80006092:	18031073          	csrw	satp,t1
    80006096:	12000073          	sfence.vma
    8000609a:	9282                	jalr	t0

000000008000609c <userret>:
    8000609c:	0000100f          	fence.i
    800060a0:	12000073          	sfence.vma
    800060a4:	18051073          	csrw	satp,a0
    800060a8:	12000073          	sfence.vma
    800060ac:	02000537          	lui	a0,0x2000
    800060b0:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800060b2:	0536                	slli	a0,a0,0xd
    800060b4:	02853083          	ld	ra,40(a0)
    800060b8:	03053103          	ld	sp,48(a0)
    800060bc:	03853183          	ld	gp,56(a0)
    800060c0:	04053203          	ld	tp,64(a0)
    800060c4:	04853283          	ld	t0,72(a0)
    800060c8:	05053303          	ld	t1,80(a0)
    800060cc:	05853383          	ld	t2,88(a0)
    800060d0:	7120                	ld	s0,96(a0)
    800060d2:	7524                	ld	s1,104(a0)
    800060d4:	7d2c                	ld	a1,120(a0)
    800060d6:	6150                	ld	a2,128(a0)
    800060d8:	6554                	ld	a3,136(a0)
    800060da:	6958                	ld	a4,144(a0)
    800060dc:	6d5c                	ld	a5,152(a0)
    800060de:	0a053803          	ld	a6,160(a0)
    800060e2:	0a853883          	ld	a7,168(a0)
    800060e6:	0b053903          	ld	s2,176(a0)
    800060ea:	0b853983          	ld	s3,184(a0)
    800060ee:	0c053a03          	ld	s4,192(a0)
    800060f2:	0c853a83          	ld	s5,200(a0)
    800060f6:	0d053b03          	ld	s6,208(a0)
    800060fa:	0d853b83          	ld	s7,216(a0)
    800060fe:	0e053c03          	ld	s8,224(a0)
    80006102:	0e853c83          	ld	s9,232(a0)
    80006106:	0f053d03          	ld	s10,240(a0)
    8000610a:	0f853d83          	ld	s11,248(a0)
    8000610e:	10053e03          	ld	t3,256(a0)
    80006112:	10853e83          	ld	t4,264(a0)
    80006116:	11053f03          	ld	t5,272(a0)
    8000611a:	11853f83          	ld	t6,280(a0)
    8000611e:	7928                	ld	a0,112(a0)
    80006120:	10200073          	sret
	...
