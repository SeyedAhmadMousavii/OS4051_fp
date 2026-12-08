
user/_mutexrace:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <participant>:
#include "kernel/stat.h"
#include "user/user.h"

static void
participant(int readyfd, int startfd)
{
   0:	7179                	addi	sp,sp,-48
   2:	f406                	sd	ra,40(sp)
   4:	f022                	sd	s0,32(sp)
   6:	ec26                	sd	s1,24(sp)
   8:	1800                	addi	s0,sp,48
   a:	84ae                	mv	s1,a1
  char token;
  int visit;

  if (write(readyfd, "r", 1) != 1) {
   c:	4605                	li	a2,1
   e:	00001597          	auipc	a1,0x1
  12:	a9258593          	addi	a1,a1,-1390 # aa0 <malloc+0x104>
  16:	4ba000ef          	jal	4d0 <write>
  1a:	4785                	li	a5,1
  1c:	00f50c63          	beq	a0,a5,34 <participant+0x34>
    fprintf(2, "mutexrace: ready barrier failed\n");
  20:	00001597          	auipc	a1,0x1
  24:	a8858593          	addi	a1,a1,-1400 # aa8 <malloc+0x10c>
  28:	4509                	li	a0,2
  2a:	095000ef          	jal	8be <fprintf>
    exit(1);
  2e:	4505                	li	a0,1
  30:	480000ef          	jal	4b0 <exit>
  }

  if (read(startfd, &token, 1) != 1) {
  34:	4605                	li	a2,1
  36:	fdf40593          	addi	a1,s0,-33
  3a:	8526                	mv	a0,s1
  3c:	48c000ef          	jal	4c8 <read>
  40:	4785                	li	a5,1
  42:	00f50c63          	beq	a0,a5,5a <participant+0x5a>
    fprintf(2, "mutexrace: start barrier failed\n");
  46:	00001597          	auipc	a1,0x1
  4a:	a8a58593          	addi	a1,a1,-1398 # ad0 <malloc+0x134>
  4e:	4509                	li	a0,2
  50:	06f000ef          	jal	8be <fprintf>
    exit(1);
  54:	4505                	li	a0,1
  56:	45a000ef          	jal	4b0 <exit>
  }

  printf("process %d: entering mutexlab\n", getpid());
  5a:	4d6000ef          	jal	530 <getpid>
  5e:	85aa                	mv	a1,a0
  60:	00001517          	auipc	a0,0x1
  64:	a9850513          	addi	a0,a0,-1384 # af8 <malloc+0x15c>
  68:	081000ef          	jal	8e8 <printf>
  visit = mutexlab();
  6c:	4ec000ef          	jal	558 <mutexlab>
  70:	84aa                	mv	s1,a0
  printf("process %d: returned (visit %d)\n", getpid(), visit);
  72:	4be000ef          	jal	530 <getpid>
  76:	85aa                	mv	a1,a0
  78:	8626                	mv	a2,s1
  7a:	00001517          	auipc	a0,0x1
  7e:	a9e50513          	addi	a0,a0,-1378 # b18 <malloc+0x17c>
  82:	067000ef          	jal	8e8 <printf>
  exit(0);
  86:	4501                	li	a0,0
  88:	428000ef          	jal	4b0 <exit>

000000000000008c <main>:
}

int
main(void)
{
  8c:	7139                	addi	sp,sp,-64
  8e:	fc06                	sd	ra,56(sp)
  90:	f822                	sd	s0,48(sp)
  92:	0080                	addi	s0,sp,64
  int pid2;
  int status1;
  int status2;
  char token;

  if (pipe(ready) < 0 || pipe(start) < 0) {
  94:	fd840513          	addi	a0,s0,-40
  98:	428000ef          	jal	4c0 <pipe>
  9c:	00054863          	bltz	a0,ac <main+0x20>
  a0:	fd040513          	addi	a0,s0,-48
  a4:	41c000ef          	jal	4c0 <pipe>
  a8:	00055d63          	bgez	a0,c2 <main+0x36>
  ac:	f426                	sd	s1,40(sp)
    fprintf(2, "mutexrace: pipe failed\n");
  ae:	00001597          	auipc	a1,0x1
  b2:	a9258593          	addi	a1,a1,-1390 # b40 <malloc+0x1a4>
  b6:	4509                	li	a0,2
  b8:	007000ef          	jal	8be <fprintf>
    exit(1);
  bc:	4505                	li	a0,1
  be:	3f2000ef          	jal	4b0 <exit>
  c2:	f426                	sd	s1,40(sp)
  }

  pid1 = fork();
  c4:	3e4000ef          	jal	4a8 <fork>
  c8:	84aa                	mv	s1,a0
  if (pid1 < 0) {
  ca:	02054163          	bltz	a0,ec <main+0x60>
    fprintf(2, "mutexrace: first fork failed\n");
    exit(1);
  }
  if (pid1 == 0) {
  ce:	e90d                	bnez	a0,100 <main+0x74>
    close(ready[0]);
  d0:	fd842503          	lw	a0,-40(s0)
  d4:	404000ef          	jal	4d8 <close>
    close(start[1]);
  d8:	fd442503          	lw	a0,-44(s0)
  dc:	3fc000ef          	jal	4d8 <close>
    participant(ready[1], start[0]);
  e0:	fd042583          	lw	a1,-48(s0)
  e4:	fdc42503          	lw	a0,-36(s0)
  e8:	f19ff0ef          	jal	0 <participant>
    fprintf(2, "mutexrace: first fork failed\n");
  ec:	00001597          	auipc	a1,0x1
  f0:	a6c58593          	addi	a1,a1,-1428 # b58 <malloc+0x1bc>
  f4:	4509                	li	a0,2
  f6:	7c8000ef          	jal	8be <fprintf>
    exit(1);
  fa:	4505                	li	a0,1
  fc:	3b4000ef          	jal	4b0 <exit>
  }

  pid2 = fork();
 100:	3a8000ef          	jal	4a8 <fork>
  if (pid2 < 0) {
 104:	02054163          	bltz	a0,126 <main+0x9a>
    fprintf(2, "mutexrace: second fork failed\n");
    kill(pid1);
    wait(0);
    exit(1);
  }
  if (pid2 == 0) {
 108:	ed1d                	bnez	a0,146 <main+0xba>
    close(ready[0]);
 10a:	fd842503          	lw	a0,-40(s0)
 10e:	3ca000ef          	jal	4d8 <close>
    close(start[1]);
 112:	fd442503          	lw	a0,-44(s0)
 116:	3c2000ef          	jal	4d8 <close>
    participant(ready[1], start[0]);
 11a:	fd042583          	lw	a1,-48(s0)
 11e:	fdc42503          	lw	a0,-36(s0)
 122:	edfff0ef          	jal	0 <participant>
    fprintf(2, "mutexrace: second fork failed\n");
 126:	00001597          	auipc	a1,0x1
 12a:	a5258593          	addi	a1,a1,-1454 # b78 <malloc+0x1dc>
 12e:	4509                	li	a0,2
 130:	78e000ef          	jal	8be <fprintf>
    kill(pid1);
 134:	8526                	mv	a0,s1
 136:	3aa000ef          	jal	4e0 <kill>
    wait(0);
 13a:	4501                	li	a0,0
 13c:	37c000ef          	jal	4b8 <wait>
    exit(1);
 140:	4505                	li	a0,1
 142:	36e000ef          	jal	4b0 <exit>
  }

  close(ready[1]);
 146:	fdc42503          	lw	a0,-36(s0)
 14a:	38e000ef          	jal	4d8 <close>
  close(start[0]);
 14e:	fd042503          	lw	a0,-48(s0)
 152:	386000ef          	jal	4d8 <close>

  if (read(ready[0], &token, 1) != 1 ||
 156:	4605                	li	a2,1
 158:	fc740593          	addi	a1,s0,-57
 15c:	fd842503          	lw	a0,-40(s0)
 160:	368000ef          	jal	4c8 <read>
 164:	4785                	li	a5,1
 166:	00f50c63          	beq	a0,a5,17e <main+0xf2>
      read(ready[0], &token, 1) != 1) {
    fprintf(2, "mutexrace: children did not reach barrier\n");
 16a:	00001597          	auipc	a1,0x1
 16e:	a2e58593          	addi	a1,a1,-1490 # b98 <malloc+0x1fc>
 172:	4509                	li	a0,2
 174:	74a000ef          	jal	8be <fprintf>
    exit(1);
 178:	4505                	li	a0,1
 17a:	336000ef          	jal	4b0 <exit>
      read(ready[0], &token, 1) != 1) {
 17e:	4605                	li	a2,1
 180:	fc740593          	addi	a1,s0,-57
 184:	fd842503          	lw	a0,-40(s0)
 188:	340000ef          	jal	4c8 <read>
  if (read(ready[0], &token, 1) != 1 ||
 18c:	4785                	li	a5,1
 18e:	fcf51ee3          	bne	a0,a5,16a <main+0xde>
  }

  if (write(start[1], "ss", 2) != 2) {
 192:	4609                	li	a2,2
 194:	00001597          	auipc	a1,0x1
 198:	a3458593          	addi	a1,a1,-1484 # bc8 <malloc+0x22c>
 19c:	fd442503          	lw	a0,-44(s0)
 1a0:	330000ef          	jal	4d0 <write>
 1a4:	4789                	li	a5,2
 1a6:	00f50c63          	beq	a0,a5,1be <main+0x132>
    fprintf(2, "mutexrace: could not release barrier\n");
 1aa:	00001597          	auipc	a1,0x1
 1ae:	a2658593          	addi	a1,a1,-1498 # bd0 <malloc+0x234>
 1b2:	4509                	li	a0,2
 1b4:	70a000ef          	jal	8be <fprintf>
    exit(1);
 1b8:	4505                	li	a0,1
 1ba:	2f6000ef          	jal	4b0 <exit>
  }

  close(ready[0]);
 1be:	fd842503          	lw	a0,-40(s0)
 1c2:	316000ef          	jal	4d8 <close>
  close(start[1]);
 1c6:	fd442503          	lw	a0,-44(s0)
 1ca:	30e000ef          	jal	4d8 <close>

  status1 = -1;
 1ce:	57fd                	li	a5,-1
 1d0:	fcf42623          	sw	a5,-52(s0)
  status2 = -1;
 1d4:	fcf42423          	sw	a5,-56(s0)
  wait(&status1);
 1d8:	fcc40513          	addi	a0,s0,-52
 1dc:	2dc000ef          	jal	4b8 <wait>
  wait(&status2);
 1e0:	fc840513          	addi	a0,s0,-56
 1e4:	2d4000ef          	jal	4b8 <wait>

  if (status1 != 0 || status2 != 0) {
 1e8:	fcc42603          	lw	a2,-52(s0)
 1ec:	fc842683          	lw	a3,-56(s0)
 1f0:	00d667b3          	or	a5,a2,a3
 1f4:	cb99                	beqz	a5,20a <main+0x17e>
    fprintf(2, "mutexrace: child failed (%d, %d)\n", status1, status2);
 1f6:	00001597          	auipc	a1,0x1
 1fa:	a0258593          	addi	a1,a1,-1534 # bf8 <malloc+0x25c>
 1fe:	4509                	li	a0,2
 200:	6be000ef          	jal	8be <fprintf>
    exit(1);
 204:	4505                	li	a0,1
 206:	2aa000ef          	jal	4b0 <exit>
  }

  printf("mutexrace: PASS\n");
 20a:	00001517          	auipc	a0,0x1
 20e:	a1650513          	addi	a0,a0,-1514 # c20 <malloc+0x284>
 212:	6d6000ef          	jal	8e8 <printf>
  exit(0);
 216:	4501                	li	a0,0
 218:	298000ef          	jal	4b0 <exit>

000000000000021c <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 21c:	1141                	addi	sp,sp,-16
 21e:	e406                	sd	ra,8(sp)
 220:	e022                	sd	s0,0(sp)
 222:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 224:	e69ff0ef          	jal	8c <main>
  exit(r);
 228:	288000ef          	jal	4b0 <exit>

000000000000022c <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
 22c:	1141                	addi	sp,sp,-16
 22e:	e422                	sd	s0,8(sp)
 230:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
 232:	87aa                	mv	a5,a0
 234:	0585                	addi	a1,a1,1
 236:	0785                	addi	a5,a5,1
 238:	fff5c703          	lbu	a4,-1(a1)
 23c:	fee78fa3          	sb	a4,-1(a5)
 240:	fb75                	bnez	a4,234 <strcpy+0x8>
    ;
  return os;
}
 242:	6422                	ld	s0,8(sp)
 244:	0141                	addi	sp,sp,16
 246:	8082                	ret

0000000000000248 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 248:	1141                	addi	sp,sp,-16
 24a:	e422                	sd	s0,8(sp)
 24c:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
 24e:	00054783          	lbu	a5,0(a0)
 252:	cb91                	beqz	a5,266 <strcmp+0x1e>
 254:	0005c703          	lbu	a4,0(a1)
 258:	00f71763          	bne	a4,a5,266 <strcmp+0x1e>
    p++, q++;
 25c:	0505                	addi	a0,a0,1
 25e:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
 260:	00054783          	lbu	a5,0(a0)
 264:	fbe5                	bnez	a5,254 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 266:	0005c503          	lbu	a0,0(a1)
}
 26a:	40a7853b          	subw	a0,a5,a0
 26e:	6422                	ld	s0,8(sp)
 270:	0141                	addi	sp,sp,16
 272:	8082                	ret

0000000000000274 <strlen>:

uint
strlen(const char *s)
{
 274:	1141                	addi	sp,sp,-16
 276:	e422                	sd	s0,8(sp)
 278:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
 27a:	00054783          	lbu	a5,0(a0)
 27e:	cf91                	beqz	a5,29a <strlen+0x26>
 280:	0505                	addi	a0,a0,1
 282:	87aa                	mv	a5,a0
 284:	86be                	mv	a3,a5
 286:	0785                	addi	a5,a5,1
 288:	fff7c703          	lbu	a4,-1(a5)
 28c:	ff65                	bnez	a4,284 <strlen+0x10>
 28e:	40a6853b          	subw	a0,a3,a0
 292:	2505                	addiw	a0,a0,1
    ;
  return n;
}
 294:	6422                	ld	s0,8(sp)
 296:	0141                	addi	sp,sp,16
 298:	8082                	ret
  for (n = 0; s[n]; n++)
 29a:	4501                	li	a0,0
 29c:	bfe5                	j	294 <strlen+0x20>

000000000000029e <memset>:

void *
memset(void *dst, int c, uint n)
{
 29e:	1141                	addi	sp,sp,-16
 2a0:	e422                	sd	s0,8(sp)
 2a2:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
 2a4:	ca19                	beqz	a2,2ba <memset+0x1c>
 2a6:	87aa                	mv	a5,a0
 2a8:	1602                	slli	a2,a2,0x20
 2aa:	9201                	srli	a2,a2,0x20
 2ac:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 2b0:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
 2b4:	0785                	addi	a5,a5,1
 2b6:	fee79de3          	bne	a5,a4,2b0 <memset+0x12>
  }
  return dst;
}
 2ba:	6422                	ld	s0,8(sp)
 2bc:	0141                	addi	sp,sp,16
 2be:	8082                	ret

00000000000002c0 <strchr>:

char *
strchr(const char *s, char c)
{
 2c0:	1141                	addi	sp,sp,-16
 2c2:	e422                	sd	s0,8(sp)
 2c4:	0800                	addi	s0,sp,16
  for (; *s; s++)
 2c6:	00054783          	lbu	a5,0(a0)
 2ca:	cb99                	beqz	a5,2e0 <strchr+0x20>
    if (*s == c)
 2cc:	00f58763          	beq	a1,a5,2da <strchr+0x1a>
  for (; *s; s++)
 2d0:	0505                	addi	a0,a0,1
 2d2:	00054783          	lbu	a5,0(a0)
 2d6:	fbfd                	bnez	a5,2cc <strchr+0xc>
      return (char *)s;
  return 0;
 2d8:	4501                	li	a0,0
}
 2da:	6422                	ld	s0,8(sp)
 2dc:	0141                	addi	sp,sp,16
 2de:	8082                	ret
  return 0;
 2e0:	4501                	li	a0,0
 2e2:	bfe5                	j	2da <strchr+0x1a>

00000000000002e4 <gets>:

char *
gets(char *buf, int max)
{
 2e4:	711d                	addi	sp,sp,-96
 2e6:	ec86                	sd	ra,88(sp)
 2e8:	e8a2                	sd	s0,80(sp)
 2ea:	e4a6                	sd	s1,72(sp)
 2ec:	e0ca                	sd	s2,64(sp)
 2ee:	fc4e                	sd	s3,56(sp)
 2f0:	f852                	sd	s4,48(sp)
 2f2:	f456                	sd	s5,40(sp)
 2f4:	f05a                	sd	s6,32(sp)
 2f6:	ec5e                	sd	s7,24(sp)
 2f8:	1080                	addi	s0,sp,96
 2fa:	8baa                	mv	s7,a0
 2fc:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
 2fe:	892a                	mv	s2,a0
 300:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if (cc < 1)
      break;
    buf[i++] = c;
    if (c == '\n' || c == '\r')
 302:	4aa9                	li	s5,10
 304:	4b35                	li	s6,13
  for (i = 0; i + 1 < max;) {
 306:	89a6                	mv	s3,s1
 308:	2485                	addiw	s1,s1,1
 30a:	0344d663          	bge	s1,s4,336 <gets+0x52>
    cc = read(0, &c, 1);
 30e:	4605                	li	a2,1
 310:	faf40593          	addi	a1,s0,-81
 314:	4501                	li	a0,0
 316:	1b2000ef          	jal	4c8 <read>
    if (cc < 1)
 31a:	00a05e63          	blez	a0,336 <gets+0x52>
    buf[i++] = c;
 31e:	faf44783          	lbu	a5,-81(s0)
 322:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
 326:	01578763          	beq	a5,s5,334 <gets+0x50>
 32a:	0905                	addi	s2,s2,1
 32c:	fd679de3          	bne	a5,s6,306 <gets+0x22>
    buf[i++] = c;
 330:	89a6                	mv	s3,s1
 332:	a011                	j	336 <gets+0x52>
 334:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 336:	99de                	add	s3,s3,s7
 338:	00098023          	sb	zero,0(s3)
  return buf;
}
 33c:	855e                	mv	a0,s7
 33e:	60e6                	ld	ra,88(sp)
 340:	6446                	ld	s0,80(sp)
 342:	64a6                	ld	s1,72(sp)
 344:	6906                	ld	s2,64(sp)
 346:	79e2                	ld	s3,56(sp)
 348:	7a42                	ld	s4,48(sp)
 34a:	7aa2                	ld	s5,40(sp)
 34c:	7b02                	ld	s6,32(sp)
 34e:	6be2                	ld	s7,24(sp)
 350:	6125                	addi	sp,sp,96
 352:	8082                	ret

0000000000000354 <stat>:

int
stat(const char *n, struct stat *st)
{
 354:	1101                	addi	sp,sp,-32
 356:	ec06                	sd	ra,24(sp)
 358:	e822                	sd	s0,16(sp)
 35a:	e04a                	sd	s2,0(sp)
 35c:	1000                	addi	s0,sp,32
 35e:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 360:	4581                	li	a1,0
 362:	18e000ef          	jal	4f0 <open>
  if (fd < 0)
 366:	02054263          	bltz	a0,38a <stat+0x36>
 36a:	e426                	sd	s1,8(sp)
 36c:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 36e:	85ca                	mv	a1,s2
 370:	198000ef          	jal	508 <fstat>
 374:	892a                	mv	s2,a0
  close(fd);
 376:	8526                	mv	a0,s1
 378:	160000ef          	jal	4d8 <close>
  return r;
 37c:	64a2                	ld	s1,8(sp)
}
 37e:	854a                	mv	a0,s2
 380:	60e2                	ld	ra,24(sp)
 382:	6442                	ld	s0,16(sp)
 384:	6902                	ld	s2,0(sp)
 386:	6105                	addi	sp,sp,32
 388:	8082                	ret
    return -1;
 38a:	597d                	li	s2,-1
 38c:	bfcd                	j	37e <stat+0x2a>

000000000000038e <atoi>:

int
atoi(const char *s)
{
 38e:	1141                	addi	sp,sp,-16
 390:	e422                	sd	s0,8(sp)
 392:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
 394:	00054683          	lbu	a3,0(a0)
 398:	fd06879b          	addiw	a5,a3,-48
 39c:	0ff7f793          	zext.b	a5,a5
 3a0:	4625                	li	a2,9
 3a2:	02f66863          	bltu	a2,a5,3d2 <atoi+0x44>
 3a6:	872a                	mv	a4,a0
  n = 0;
 3a8:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
 3aa:	0705                	addi	a4,a4,1
 3ac:	0025179b          	slliw	a5,a0,0x2
 3b0:	9fa9                	addw	a5,a5,a0
 3b2:	0017979b          	slliw	a5,a5,0x1
 3b6:	9fb5                	addw	a5,a5,a3
 3b8:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
 3bc:	00074683          	lbu	a3,0(a4)
 3c0:	fd06879b          	addiw	a5,a3,-48
 3c4:	0ff7f793          	zext.b	a5,a5
 3c8:	fef671e3          	bgeu	a2,a5,3aa <atoi+0x1c>
  return n;
}
 3cc:	6422                	ld	s0,8(sp)
 3ce:	0141                	addi	sp,sp,16
 3d0:	8082                	ret
  n = 0;
 3d2:	4501                	li	a0,0
 3d4:	bfe5                	j	3cc <atoi+0x3e>

00000000000003d6 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
 3d6:	1141                	addi	sp,sp,-16
 3d8:	e422                	sd	s0,8(sp)
 3da:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 3dc:	02b57463          	bgeu	a0,a1,404 <memmove+0x2e>
    while (n-- > 0)
 3e0:	00c05f63          	blez	a2,3fe <memmove+0x28>
 3e4:	1602                	slli	a2,a2,0x20
 3e6:	9201                	srli	a2,a2,0x20
 3e8:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 3ec:	872a                	mv	a4,a0
      *dst++ = *src++;
 3ee:	0585                	addi	a1,a1,1
 3f0:	0705                	addi	a4,a4,1
 3f2:	fff5c683          	lbu	a3,-1(a1)
 3f6:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
 3fa:	fef71ae3          	bne	a4,a5,3ee <memmove+0x18>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 3fe:	6422                	ld	s0,8(sp)
 400:	0141                	addi	sp,sp,16
 402:	8082                	ret
    dst += n;
 404:	00c50733          	add	a4,a0,a2
    src += n;
 408:	95b2                	add	a1,a1,a2
    while (n-- > 0)
 40a:	fec05ae3          	blez	a2,3fe <memmove+0x28>
 40e:	fff6079b          	addiw	a5,a2,-1
 412:	1782                	slli	a5,a5,0x20
 414:	9381                	srli	a5,a5,0x20
 416:	fff7c793          	not	a5,a5
 41a:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 41c:	15fd                	addi	a1,a1,-1
 41e:	177d                	addi	a4,a4,-1
 420:	0005c683          	lbu	a3,0(a1)
 424:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
 428:	fee79ae3          	bne	a5,a4,41c <memmove+0x46>
 42c:	bfc9                	j	3fe <memmove+0x28>

000000000000042e <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 42e:	1141                	addi	sp,sp,-16
 430:	e422                	sd	s0,8(sp)
 432:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 434:	ca05                	beqz	a2,464 <memcmp+0x36>
 436:	fff6069b          	addiw	a3,a2,-1
 43a:	1682                	slli	a3,a3,0x20
 43c:	9281                	srli	a3,a3,0x20
 43e:	0685                	addi	a3,a3,1
 440:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 442:	00054783          	lbu	a5,0(a0)
 446:	0005c703          	lbu	a4,0(a1)
 44a:	00e79863          	bne	a5,a4,45a <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 44e:	0505                	addi	a0,a0,1
    p2++;
 450:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 452:	fed518e3          	bne	a0,a3,442 <memcmp+0x14>
  }
  return 0;
 456:	4501                	li	a0,0
 458:	a019                	j	45e <memcmp+0x30>
      return *p1 - *p2;
 45a:	40e7853b          	subw	a0,a5,a4
}
 45e:	6422                	ld	s0,8(sp)
 460:	0141                	addi	sp,sp,16
 462:	8082                	ret
  return 0;
 464:	4501                	li	a0,0
 466:	bfe5                	j	45e <memcmp+0x30>

0000000000000468 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 468:	1141                	addi	sp,sp,-16
 46a:	e406                	sd	ra,8(sp)
 46c:	e022                	sd	s0,0(sp)
 46e:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 470:	f67ff0ef          	jal	3d6 <memmove>
}
 474:	60a2                	ld	ra,8(sp)
 476:	6402                	ld	s0,0(sp)
 478:	0141                	addi	sp,sp,16
 47a:	8082                	ret

000000000000047c <sbrk>:

char *
sbrk(int n)
{
 47c:	1141                	addi	sp,sp,-16
 47e:	e406                	sd	ra,8(sp)
 480:	e022                	sd	s0,0(sp)
 482:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 484:	4585                	li	a1,1
 486:	0b2000ef          	jal	538 <sys_sbrk>
}
 48a:	60a2                	ld	ra,8(sp)
 48c:	6402                	ld	s0,0(sp)
 48e:	0141                	addi	sp,sp,16
 490:	8082                	ret

0000000000000492 <sbrklazy>:

char *
sbrklazy(int n)
{
 492:	1141                	addi	sp,sp,-16
 494:	e406                	sd	ra,8(sp)
 496:	e022                	sd	s0,0(sp)
 498:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 49a:	4589                	li	a1,2
 49c:	09c000ef          	jal	538 <sys_sbrk>
}
 4a0:	60a2                	ld	ra,8(sp)
 4a2:	6402                	ld	s0,0(sp)
 4a4:	0141                	addi	sp,sp,16
 4a6:	8082                	ret

00000000000004a8 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 4a8:	4885                	li	a7,1
 ecall
 4aa:	00000073          	ecall
 ret
 4ae:	8082                	ret

00000000000004b0 <exit>:
.global exit
exit:
 li a7, SYS_exit
 4b0:	4889                	li	a7,2
 ecall
 4b2:	00000073          	ecall
 ret
 4b6:	8082                	ret

00000000000004b8 <wait>:
.global wait
wait:
 li a7, SYS_wait
 4b8:	488d                	li	a7,3
 ecall
 4ba:	00000073          	ecall
 ret
 4be:	8082                	ret

00000000000004c0 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 4c0:	4891                	li	a7,4
 ecall
 4c2:	00000073          	ecall
 ret
 4c6:	8082                	ret

00000000000004c8 <read>:
.global read
read:
 li a7, SYS_read
 4c8:	4895                	li	a7,5
 ecall
 4ca:	00000073          	ecall
 ret
 4ce:	8082                	ret

00000000000004d0 <write>:
.global write
write:
 li a7, SYS_write
 4d0:	48c1                	li	a7,16
 ecall
 4d2:	00000073          	ecall
 ret
 4d6:	8082                	ret

00000000000004d8 <close>:
.global close
close:
 li a7, SYS_close
 4d8:	48d5                	li	a7,21
 ecall
 4da:	00000073          	ecall
 ret
 4de:	8082                	ret

00000000000004e0 <kill>:
.global kill
kill:
 li a7, SYS_kill
 4e0:	4899                	li	a7,6
 ecall
 4e2:	00000073          	ecall
 ret
 4e6:	8082                	ret

00000000000004e8 <exec>:
.global exec
exec:
 li a7, SYS_exec
 4e8:	489d                	li	a7,7
 ecall
 4ea:	00000073          	ecall
 ret
 4ee:	8082                	ret

00000000000004f0 <open>:
.global open
open:
 li a7, SYS_open
 4f0:	48bd                	li	a7,15
 ecall
 4f2:	00000073          	ecall
 ret
 4f6:	8082                	ret

00000000000004f8 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 4f8:	48c5                	li	a7,17
 ecall
 4fa:	00000073          	ecall
 ret
 4fe:	8082                	ret

0000000000000500 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 500:	48c9                	li	a7,18
 ecall
 502:	00000073          	ecall
 ret
 506:	8082                	ret

0000000000000508 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 508:	48a1                	li	a7,8
 ecall
 50a:	00000073          	ecall
 ret
 50e:	8082                	ret

0000000000000510 <link>:
.global link
link:
 li a7, SYS_link
 510:	48cd                	li	a7,19
 ecall
 512:	00000073          	ecall
 ret
 516:	8082                	ret

0000000000000518 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 518:	48d1                	li	a7,20
 ecall
 51a:	00000073          	ecall
 ret
 51e:	8082                	ret

0000000000000520 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 520:	48a5                	li	a7,9
 ecall
 522:	00000073          	ecall
 ret
 526:	8082                	ret

0000000000000528 <dup>:
.global dup
dup:
 li a7, SYS_dup
 528:	48a9                	li	a7,10
 ecall
 52a:	00000073          	ecall
 ret
 52e:	8082                	ret

0000000000000530 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 530:	48ad                	li	a7,11
 ecall
 532:	00000073          	ecall
 ret
 536:	8082                	ret

0000000000000538 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 538:	48b1                	li	a7,12
 ecall
 53a:	00000073          	ecall
 ret
 53e:	8082                	ret

0000000000000540 <pause>:
.global pause
pause:
 li a7, SYS_pause
 540:	48b5                	li	a7,13
 ecall
 542:	00000073          	ecall
 ret
 546:	8082                	ret

0000000000000548 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 548:	48b9                	li	a7,14
 ecall
 54a:	00000073          	ecall
 ret
 54e:	8082                	ret

0000000000000550 <sync>:
.global sync
sync:
 li a7, SYS_sync
 550:	48d9                	li	a7,22
 ecall
 552:	00000073          	ecall
 ret
 556:	8082                	ret

0000000000000558 <mutexlab>:
.global mutexlab
mutexlab:
 li a7, SYS_mutexlab
 558:	48dd                	li	a7,23
 ecall
 55a:	00000073          	ecall
 ret
 55e:	8082                	ret

0000000000000560 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 560:	1101                	addi	sp,sp,-32
 562:	ec06                	sd	ra,24(sp)
 564:	e822                	sd	s0,16(sp)
 566:	1000                	addi	s0,sp,32
 568:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 56c:	4605                	li	a2,1
 56e:	fef40593          	addi	a1,s0,-17
 572:	f5fff0ef          	jal	4d0 <write>
}
 576:	60e2                	ld	ra,24(sp)
 578:	6442                	ld	s0,16(sp)
 57a:	6105                	addi	sp,sp,32
 57c:	8082                	ret

000000000000057e <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 57e:	715d                	addi	sp,sp,-80
 580:	e486                	sd	ra,72(sp)
 582:	e0a2                	sd	s0,64(sp)
 584:	f84a                	sd	s2,48(sp)
 586:	0880                	addi	s0,sp,80
 588:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
 58a:	c299                	beqz	a3,590 <printint+0x12>
 58c:	0805c363          	bltz	a1,612 <printint+0x94>
  neg = 0;
 590:	4881                	li	a7,0
 592:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
 596:	4781                	li	a5,0
  do {
    buf[i++] = digits[x % base];
 598:	00000517          	auipc	a0,0x0
 59c:	6a850513          	addi	a0,a0,1704 # c40 <digits>
 5a0:	883e                	mv	a6,a5
 5a2:	2785                	addiw	a5,a5,1
 5a4:	02c5f733          	remu	a4,a1,a2
 5a8:	972a                	add	a4,a4,a0
 5aa:	00074703          	lbu	a4,0(a4)
 5ae:	00e68023          	sb	a4,0(a3)
  } while ((x /= base) != 0);
 5b2:	872e                	mv	a4,a1
 5b4:	02c5d5b3          	divu	a1,a1,a2
 5b8:	0685                	addi	a3,a3,1
 5ba:	fec773e3          	bgeu	a4,a2,5a0 <printint+0x22>
  if (neg)
 5be:	00088b63          	beqz	a7,5d4 <printint+0x56>
    buf[i++] = '-';
 5c2:	fd078793          	addi	a5,a5,-48
 5c6:	97a2                	add	a5,a5,s0
 5c8:	02d00713          	li	a4,45
 5cc:	fee78423          	sb	a4,-24(a5)
 5d0:	0028079b          	addiw	a5,a6,2

  while (--i >= 0)
 5d4:	02f05a63          	blez	a5,608 <printint+0x8a>
 5d8:	fc26                	sd	s1,56(sp)
 5da:	f44e                	sd	s3,40(sp)
 5dc:	fb840713          	addi	a4,s0,-72
 5e0:	00f704b3          	add	s1,a4,a5
 5e4:	fff70993          	addi	s3,a4,-1
 5e8:	99be                	add	s3,s3,a5
 5ea:	37fd                	addiw	a5,a5,-1
 5ec:	1782                	slli	a5,a5,0x20
 5ee:	9381                	srli	a5,a5,0x20
 5f0:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
 5f4:	fff4c583          	lbu	a1,-1(s1)
 5f8:	854a                	mv	a0,s2
 5fa:	f67ff0ef          	jal	560 <putc>
  while (--i >= 0)
 5fe:	14fd                	addi	s1,s1,-1
 600:	ff349ae3          	bne	s1,s3,5f4 <printint+0x76>
 604:	74e2                	ld	s1,56(sp)
 606:	79a2                	ld	s3,40(sp)
}
 608:	60a6                	ld	ra,72(sp)
 60a:	6406                	ld	s0,64(sp)
 60c:	7942                	ld	s2,48(sp)
 60e:	6161                	addi	sp,sp,80
 610:	8082                	ret
    x = -xx;
 612:	40b005b3          	neg	a1,a1
    neg = 1;
 616:	4885                	li	a7,1
    x = -xx;
 618:	bfad                	j	592 <printint+0x14>

000000000000061a <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 61a:	711d                	addi	sp,sp,-96
 61c:	ec86                	sd	ra,88(sp)
 61e:	e8a2                	sd	s0,80(sp)
 620:	e0ca                	sd	s2,64(sp)
 622:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
 624:	0005c903          	lbu	s2,0(a1)
 628:	28090663          	beqz	s2,8b4 <vprintf+0x29a>
 62c:	e4a6                	sd	s1,72(sp)
 62e:	fc4e                	sd	s3,56(sp)
 630:	f852                	sd	s4,48(sp)
 632:	f456                	sd	s5,40(sp)
 634:	f05a                	sd	s6,32(sp)
 636:	ec5e                	sd	s7,24(sp)
 638:	e862                	sd	s8,16(sp)
 63a:	e466                	sd	s9,8(sp)
 63c:	8b2a                	mv	s6,a0
 63e:	8a2e                	mv	s4,a1
 640:	8bb2                	mv	s7,a2
  state = 0;
 642:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
 644:	4481                	li	s1,0
 646:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
 648:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
 64c:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
 650:	06c00c93          	li	s9,108
 654:	a005                	j	674 <vprintf+0x5a>
        putc(fd, c0);
 656:	85ca                	mv	a1,s2
 658:	855a                	mv	a0,s6
 65a:	f07ff0ef          	jal	560 <putc>
 65e:	a019                	j	664 <vprintf+0x4a>
    } else if (state == '%') {
 660:	03598263          	beq	s3,s5,684 <vprintf+0x6a>
  for (i = 0; fmt[i]; i++) {
 664:	2485                	addiw	s1,s1,1
 666:	8726                	mv	a4,s1
 668:	009a07b3          	add	a5,s4,s1
 66c:	0007c903          	lbu	s2,0(a5)
 670:	22090a63          	beqz	s2,8a4 <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
 674:	0009079b          	sext.w	a5,s2
    if (state == 0) {
 678:	fe0994e3          	bnez	s3,660 <vprintf+0x46>
      if (c0 == '%') {
 67c:	fd579de3          	bne	a5,s5,656 <vprintf+0x3c>
        state = '%';
 680:	89be                	mv	s3,a5
 682:	b7cd                	j	664 <vprintf+0x4a>
        c1 = fmt[i + 1] & 0xff;
 684:	00ea06b3          	add	a3,s4,a4
 688:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 68c:	8636                	mv	a2,a3
      if (c1)
 68e:	c681                	beqz	a3,696 <vprintf+0x7c>
        c2 = fmt[i + 2] & 0xff;
 690:	9752                	add	a4,a4,s4
 692:	00274603          	lbu	a2,2(a4)
      if (c0 == 'd') {
 696:	05878363          	beq	a5,s8,6dc <vprintf+0xc2>
      } else if (c0 == 'l' && c1 == 'd') {
 69a:	05978d63          	beq	a5,s9,6f4 <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if (c0 == 'u') {
 69e:	07500713          	li	a4,117
 6a2:	0ee78763          	beq	a5,a4,790 <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if (c0 == 'x') {
 6a6:	07800713          	li	a4,120
 6aa:	12e78963          	beq	a5,a4,7dc <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if (c0 == 'p') {
 6ae:	07000713          	li	a4,112
 6b2:	14e78e63          	beq	a5,a4,80e <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if (c0 == 'c') {
 6b6:	06300713          	li	a4,99
 6ba:	18e78e63          	beq	a5,a4,856 <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if (c0 == 's') {
 6be:	07300713          	li	a4,115
 6c2:	1ae78463          	beq	a5,a4,86a <vprintf+0x250>
        if ((s = va_arg(ap, char *)) == 0)
          s = "(null)";
        for (; *s; s++)
          putc(fd, *s);
      } else if (c0 == '%') {
 6c6:	02500713          	li	a4,37
 6ca:	04e79563          	bne	a5,a4,714 <vprintf+0xfa>
        putc(fd, '%');
 6ce:	02500593          	li	a1,37
 6d2:	855a                	mv	a0,s6
 6d4:	e8dff0ef          	jal	560 <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 6d8:	4981                	li	s3,0
 6da:	b769                	j	664 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
 6dc:	008b8913          	addi	s2,s7,8
 6e0:	4685                	li	a3,1
 6e2:	4629                	li	a2,10
 6e4:	000ba583          	lw	a1,0(s7)
 6e8:	855a                	mv	a0,s6
 6ea:	e95ff0ef          	jal	57e <printint>
 6ee:	8bca                	mv	s7,s2
      state = 0;
 6f0:	4981                	li	s3,0
 6f2:	bf8d                	j	664 <vprintf+0x4a>
      } else if (c0 == 'l' && c1 == 'd') {
 6f4:	06400793          	li	a5,100
 6f8:	02f68963          	beq	a3,a5,72a <vprintf+0x110>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 6fc:	06c00793          	li	a5,108
 700:	04f68263          	beq	a3,a5,744 <vprintf+0x12a>
      } else if (c0 == 'l' && c1 == 'u') {
 704:	07500793          	li	a5,117
 708:	0af68063          	beq	a3,a5,7a8 <vprintf+0x18e>
      } else if (c0 == 'l' && c1 == 'x') {
 70c:	07800793          	li	a5,120
 710:	0ef68263          	beq	a3,a5,7f4 <vprintf+0x1da>
        putc(fd, '%');
 714:	02500593          	li	a1,37
 718:	855a                	mv	a0,s6
 71a:	e47ff0ef          	jal	560 <putc>
        putc(fd, c0);
 71e:	85ca                	mv	a1,s2
 720:	855a                	mv	a0,s6
 722:	e3fff0ef          	jal	560 <putc>
      state = 0;
 726:	4981                	li	s3,0
 728:	bf35                	j	664 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 72a:	008b8913          	addi	s2,s7,8
 72e:	4685                	li	a3,1
 730:	4629                	li	a2,10
 732:	000bb583          	ld	a1,0(s7)
 736:	855a                	mv	a0,s6
 738:	e47ff0ef          	jal	57e <printint>
        i += 1;
 73c:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 73e:	8bca                	mv	s7,s2
      state = 0;
 740:	4981                	li	s3,0
        i += 1;
 742:	b70d                	j	664 <vprintf+0x4a>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 744:	06400793          	li	a5,100
 748:	02f60763          	beq	a2,a5,776 <vprintf+0x15c>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
 74c:	07500793          	li	a5,117
 750:	06f60963          	beq	a2,a5,7c2 <vprintf+0x1a8>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
 754:	07800793          	li	a5,120
 758:	faf61ee3          	bne	a2,a5,714 <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
 75c:	008b8913          	addi	s2,s7,8
 760:	4681                	li	a3,0
 762:	4641                	li	a2,16
 764:	000bb583          	ld	a1,0(s7)
 768:	855a                	mv	a0,s6
 76a:	e15ff0ef          	jal	57e <printint>
        i += 2;
 76e:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 770:	8bca                	mv	s7,s2
      state = 0;
 772:	4981                	li	s3,0
        i += 2;
 774:	bdc5                	j	664 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 776:	008b8913          	addi	s2,s7,8
 77a:	4685                	li	a3,1
 77c:	4629                	li	a2,10
 77e:	000bb583          	ld	a1,0(s7)
 782:	855a                	mv	a0,s6
 784:	dfbff0ef          	jal	57e <printint>
        i += 2;
 788:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 78a:	8bca                	mv	s7,s2
      state = 0;
 78c:	4981                	li	s3,0
        i += 2;
 78e:	bdd9                	j	664 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
 790:	008b8913          	addi	s2,s7,8
 794:	4681                	li	a3,0
 796:	4629                	li	a2,10
 798:	000be583          	lwu	a1,0(s7)
 79c:	855a                	mv	a0,s6
 79e:	de1ff0ef          	jal	57e <printint>
 7a2:	8bca                	mv	s7,s2
      state = 0;
 7a4:	4981                	li	s3,0
 7a6:	bd7d                	j	664 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 7a8:	008b8913          	addi	s2,s7,8
 7ac:	4681                	li	a3,0
 7ae:	4629                	li	a2,10
 7b0:	000bb583          	ld	a1,0(s7)
 7b4:	855a                	mv	a0,s6
 7b6:	dc9ff0ef          	jal	57e <printint>
        i += 1;
 7ba:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 7bc:	8bca                	mv	s7,s2
      state = 0;
 7be:	4981                	li	s3,0
        i += 1;
 7c0:	b555                	j	664 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 7c2:	008b8913          	addi	s2,s7,8
 7c6:	4681                	li	a3,0
 7c8:	4629                	li	a2,10
 7ca:	000bb583          	ld	a1,0(s7)
 7ce:	855a                	mv	a0,s6
 7d0:	dafff0ef          	jal	57e <printint>
        i += 2;
 7d4:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 7d6:	8bca                	mv	s7,s2
      state = 0;
 7d8:	4981                	li	s3,0
        i += 2;
 7da:	b569                	j	664 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
 7dc:	008b8913          	addi	s2,s7,8
 7e0:	4681                	li	a3,0
 7e2:	4641                	li	a2,16
 7e4:	000be583          	lwu	a1,0(s7)
 7e8:	855a                	mv	a0,s6
 7ea:	d95ff0ef          	jal	57e <printint>
 7ee:	8bca                	mv	s7,s2
      state = 0;
 7f0:	4981                	li	s3,0
 7f2:	bd8d                	j	664 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
 7f4:	008b8913          	addi	s2,s7,8
 7f8:	4681                	li	a3,0
 7fa:	4641                	li	a2,16
 7fc:	000bb583          	ld	a1,0(s7)
 800:	855a                	mv	a0,s6
 802:	d7dff0ef          	jal	57e <printint>
        i += 1;
 806:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 808:	8bca                	mv	s7,s2
      state = 0;
 80a:	4981                	li	s3,0
        i += 1;
 80c:	bda1                	j	664 <vprintf+0x4a>
 80e:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
 810:	008b8d13          	addi	s10,s7,8
 814:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 818:	03000593          	li	a1,48
 81c:	855a                	mv	a0,s6
 81e:	d43ff0ef          	jal	560 <putc>
  putc(fd, 'x');
 822:	07800593          	li	a1,120
 826:	855a                	mv	a0,s6
 828:	d39ff0ef          	jal	560 <putc>
 82c:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 82e:	00000b97          	auipc	s7,0x0
 832:	412b8b93          	addi	s7,s7,1042 # c40 <digits>
 836:	03c9d793          	srli	a5,s3,0x3c
 83a:	97de                	add	a5,a5,s7
 83c:	0007c583          	lbu	a1,0(a5)
 840:	855a                	mv	a0,s6
 842:	d1fff0ef          	jal	560 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 846:	0992                	slli	s3,s3,0x4
 848:	397d                	addiw	s2,s2,-1
 84a:	fe0916e3          	bnez	s2,836 <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
 84e:	8bea                	mv	s7,s10
      state = 0;
 850:	4981                	li	s3,0
 852:	6d02                	ld	s10,0(sp)
 854:	bd01                	j	664 <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
 856:	008b8913          	addi	s2,s7,8
 85a:	000bc583          	lbu	a1,0(s7)
 85e:	855a                	mv	a0,s6
 860:	d01ff0ef          	jal	560 <putc>
 864:	8bca                	mv	s7,s2
      state = 0;
 866:	4981                	li	s3,0
 868:	bbf5                	j	664 <vprintf+0x4a>
        if ((s = va_arg(ap, char *)) == 0)
 86a:	008b8993          	addi	s3,s7,8
 86e:	000bb903          	ld	s2,0(s7)
 872:	00090f63          	beqz	s2,890 <vprintf+0x276>
        for (; *s; s++)
 876:	00094583          	lbu	a1,0(s2)
 87a:	c195                	beqz	a1,89e <vprintf+0x284>
          putc(fd, *s);
 87c:	855a                	mv	a0,s6
 87e:	ce3ff0ef          	jal	560 <putc>
        for (; *s; s++)
 882:	0905                	addi	s2,s2,1
 884:	00094583          	lbu	a1,0(s2)
 888:	f9f5                	bnez	a1,87c <vprintf+0x262>
        if ((s = va_arg(ap, char *)) == 0)
 88a:	8bce                	mv	s7,s3
      state = 0;
 88c:	4981                	li	s3,0
 88e:	bbd9                	j	664 <vprintf+0x4a>
          s = "(null)";
 890:	00000917          	auipc	s2,0x0
 894:	3a890913          	addi	s2,s2,936 # c38 <malloc+0x29c>
        for (; *s; s++)
 898:	02800593          	li	a1,40
 89c:	b7c5                	j	87c <vprintf+0x262>
        if ((s = va_arg(ap, char *)) == 0)
 89e:	8bce                	mv	s7,s3
      state = 0;
 8a0:	4981                	li	s3,0
 8a2:	b3c9                	j	664 <vprintf+0x4a>
 8a4:	64a6                	ld	s1,72(sp)
 8a6:	79e2                	ld	s3,56(sp)
 8a8:	7a42                	ld	s4,48(sp)
 8aa:	7aa2                	ld	s5,40(sp)
 8ac:	7b02                	ld	s6,32(sp)
 8ae:	6be2                	ld	s7,24(sp)
 8b0:	6c42                	ld	s8,16(sp)
 8b2:	6ca2                	ld	s9,8(sp)
    }
  }
}
 8b4:	60e6                	ld	ra,88(sp)
 8b6:	6446                	ld	s0,80(sp)
 8b8:	6906                	ld	s2,64(sp)
 8ba:	6125                	addi	sp,sp,96
 8bc:	8082                	ret

00000000000008be <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 8be:	715d                	addi	sp,sp,-80
 8c0:	ec06                	sd	ra,24(sp)
 8c2:	e822                	sd	s0,16(sp)
 8c4:	1000                	addi	s0,sp,32
 8c6:	e010                	sd	a2,0(s0)
 8c8:	e414                	sd	a3,8(s0)
 8ca:	e818                	sd	a4,16(s0)
 8cc:	ec1c                	sd	a5,24(s0)
 8ce:	03043023          	sd	a6,32(s0)
 8d2:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 8d6:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 8da:	8622                	mv	a2,s0
 8dc:	d3fff0ef          	jal	61a <vprintf>
}
 8e0:	60e2                	ld	ra,24(sp)
 8e2:	6442                	ld	s0,16(sp)
 8e4:	6161                	addi	sp,sp,80
 8e6:	8082                	ret

00000000000008e8 <printf>:

void
printf(const char *fmt, ...)
{
 8e8:	711d                	addi	sp,sp,-96
 8ea:	ec06                	sd	ra,24(sp)
 8ec:	e822                	sd	s0,16(sp)
 8ee:	1000                	addi	s0,sp,32
 8f0:	e40c                	sd	a1,8(s0)
 8f2:	e810                	sd	a2,16(s0)
 8f4:	ec14                	sd	a3,24(s0)
 8f6:	f018                	sd	a4,32(s0)
 8f8:	f41c                	sd	a5,40(s0)
 8fa:	03043823          	sd	a6,48(s0)
 8fe:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 902:	00840613          	addi	a2,s0,8
 906:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 90a:	85aa                	mv	a1,a0
 90c:	4505                	li	a0,1
 90e:	d0dff0ef          	jal	61a <vprintf>
}
 912:	60e2                	ld	ra,24(sp)
 914:	6442                	ld	s0,16(sp)
 916:	6125                	addi	sp,sp,96
 918:	8082                	ret

000000000000091a <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 91a:	1141                	addi	sp,sp,-16
 91c:	e422                	sd	s0,8(sp)
 91e:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
 920:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 924:	00001797          	auipc	a5,0x1
 928:	6dc7b783          	ld	a5,1756(a5) # 2000 <freep>
 92c:	a02d                	j	956 <free+0x3c>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if (bp + bp->s.size == p->s.ptr) {
    bp->s.size += p->s.ptr->s.size;
 92e:	4618                	lw	a4,8(a2)
 930:	9f2d                	addw	a4,a4,a1
 932:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 936:	6398                	ld	a4,0(a5)
 938:	6310                	ld	a2,0(a4)
 93a:	a83d                	j	978 <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    p->s.size += bp->s.size;
 93c:	ff852703          	lw	a4,-8(a0)
 940:	9f31                	addw	a4,a4,a2
 942:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 944:	ff053683          	ld	a3,-16(a0)
 948:	a091                	j	98c <free+0x72>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 94a:	6398                	ld	a4,0(a5)
 94c:	00e7e463          	bltu	a5,a4,954 <free+0x3a>
 950:	00e6ea63          	bltu	a3,a4,964 <free+0x4a>
{
 954:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 956:	fed7fae3          	bgeu	a5,a3,94a <free+0x30>
 95a:	6398                	ld	a4,0(a5)
 95c:	00e6e463          	bltu	a3,a4,964 <free+0x4a>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 960:	fee7eae3          	bltu	a5,a4,954 <free+0x3a>
  if (bp + bp->s.size == p->s.ptr) {
 964:	ff852583          	lw	a1,-8(a0)
 968:	6390                	ld	a2,0(a5)
 96a:	02059813          	slli	a6,a1,0x20
 96e:	01c85713          	srli	a4,a6,0x1c
 972:	9736                	add	a4,a4,a3
 974:	fae60de3          	beq	a2,a4,92e <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 978:	fec53823          	sd	a2,-16(a0)
  if (p + p->s.size == bp) {
 97c:	4790                	lw	a2,8(a5)
 97e:	02061593          	slli	a1,a2,0x20
 982:	01c5d713          	srli	a4,a1,0x1c
 986:	973e                	add	a4,a4,a5
 988:	fae68ae3          	beq	a3,a4,93c <free+0x22>
    p->s.ptr = bp->s.ptr;
 98c:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 98e:	00001717          	auipc	a4,0x1
 992:	66f73923          	sd	a5,1650(a4) # 2000 <freep>
}
 996:	6422                	ld	s0,8(sp)
 998:	0141                	addi	sp,sp,16
 99a:	8082                	ret

000000000000099c <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
 99c:	7139                	addi	sp,sp,-64
 99e:	fc06                	sd	ra,56(sp)
 9a0:	f822                	sd	s0,48(sp)
 9a2:	f426                	sd	s1,40(sp)
 9a4:	ec4e                	sd	s3,24(sp)
 9a6:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
 9a8:	02051493          	slli	s1,a0,0x20
 9ac:	9081                	srli	s1,s1,0x20
 9ae:	04bd                	addi	s1,s1,15
 9b0:	8091                	srli	s1,s1,0x4
 9b2:	0014899b          	addiw	s3,s1,1
 9b6:	0485                	addi	s1,s1,1
  if ((prevp = freep) == 0) {
 9b8:	00001517          	auipc	a0,0x1
 9bc:	64853503          	ld	a0,1608(a0) # 2000 <freep>
 9c0:	c915                	beqz	a0,9f4 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 9c2:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 9c4:	4798                	lw	a4,8(a5)
 9c6:	08977a63          	bgeu	a4,s1,a5a <malloc+0xbe>
 9ca:	f04a                	sd	s2,32(sp)
 9cc:	e852                	sd	s4,16(sp)
 9ce:	e456                	sd	s5,8(sp)
 9d0:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
 9d2:	8a4e                	mv	s4,s3
 9d4:	0009871b          	sext.w	a4,s3
 9d8:	6685                	lui	a3,0x1
 9da:	00d77363          	bgeu	a4,a3,9e0 <malloc+0x44>
 9de:	6a05                	lui	s4,0x1
 9e0:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 9e4:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
 9e8:	00001917          	auipc	s2,0x1
 9ec:	61890913          	addi	s2,s2,1560 # 2000 <freep>
  if (p == SBRK_ERROR)
 9f0:	5afd                	li	s5,-1
 9f2:	a081                	j	a32 <malloc+0x96>
 9f4:	f04a                	sd	s2,32(sp)
 9f6:	e852                	sd	s4,16(sp)
 9f8:	e456                	sd	s5,8(sp)
 9fa:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 9fc:	00001797          	auipc	a5,0x1
 a00:	61478793          	addi	a5,a5,1556 # 2010 <base>
 a04:	00001717          	auipc	a4,0x1
 a08:	5ef73e23          	sd	a5,1532(a4) # 2000 <freep>
 a0c:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 a0e:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
 a12:	b7c1                	j	9d2 <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
 a14:	6398                	ld	a4,0(a5)
 a16:	e118                	sd	a4,0(a0)
 a18:	a8a9                	j	a72 <malloc+0xd6>
  hp->s.size = nu;
 a1a:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
 a1e:	0541                	addi	a0,a0,16
 a20:	efbff0ef          	jal	91a <free>
  return freep;
 a24:	00093503          	ld	a0,0(s2)
      if ((p = morecore(nunits)) == 0)
 a28:	c12d                	beqz	a0,a8a <malloc+0xee>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 a2a:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 a2c:	4798                	lw	a4,8(a5)
 a2e:	02977263          	bgeu	a4,s1,a52 <malloc+0xb6>
    if (p == freep)
 a32:	00093703          	ld	a4,0(s2)
 a36:	853e                	mv	a0,a5
 a38:	fef719e3          	bne	a4,a5,a2a <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
 a3c:	8552                	mv	a0,s4
 a3e:	a3fff0ef          	jal	47c <sbrk>
  if (p == SBRK_ERROR)
 a42:	fd551ce3          	bne	a0,s5,a1a <malloc+0x7e>
        return 0;
 a46:	4501                	li	a0,0
 a48:	7902                	ld	s2,32(sp)
 a4a:	6a42                	ld	s4,16(sp)
 a4c:	6aa2                	ld	s5,8(sp)
 a4e:	6b02                	ld	s6,0(sp)
 a50:	a03d                	j	a7e <malloc+0xe2>
 a52:	7902                	ld	s2,32(sp)
 a54:	6a42                	ld	s4,16(sp)
 a56:	6aa2                	ld	s5,8(sp)
 a58:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
 a5a:	fae48de3          	beq	s1,a4,a14 <malloc+0x78>
        p->s.size -= nunits;
 a5e:	4137073b          	subw	a4,a4,s3
 a62:	c798                	sw	a4,8(a5)
        p += p->s.size;
 a64:	02071693          	slli	a3,a4,0x20
 a68:	01c6d713          	srli	a4,a3,0x1c
 a6c:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 a6e:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 a72:	00001717          	auipc	a4,0x1
 a76:	58a73723          	sd	a0,1422(a4) # 2000 <freep>
      return (void *)(p + 1);
 a7a:	01078513          	addi	a0,a5,16
  }
}
 a7e:	70e2                	ld	ra,56(sp)
 a80:	7442                	ld	s0,48(sp)
 a82:	74a2                	ld	s1,40(sp)
 a84:	69e2                	ld	s3,24(sp)
 a86:	6121                	addi	sp,sp,64
 a88:	8082                	ret
 a8a:	7902                	ld	s2,32(sp)
 a8c:	6a42                	ld	s4,16(sp)
 a8e:	6aa2                	ld	s5,8(sp)
 a90:	6b02                	ld	s6,0(sp)
 a92:	b7f5                	j	a7e <malloc+0xe2>
