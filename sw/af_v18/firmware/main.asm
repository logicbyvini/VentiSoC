
main.elf:     file format elf32-littleriscv


Disassembly of section .text:

00000000 <_start>:
   0:	f14020f3          	csrr	ra,mhartid
   4:	80004217          	auipc	tp,0x80004
   8:	ffc20213          	add	tp,tp,-4 # 80004000 <__crt0_stack_top>
   c:	ff027113          	and	sp,tp,-16
  10:	80000197          	auipc	gp,0x80000
  14:	7f018193          	add	gp,gp,2032 # 80000800 <__global_pointer$>
  18:	000022b7          	lui	t0,0x2
  1c:	80028293          	add	t0,t0,-2048 # 1800 <ecg_samples+0x4c4>
  20:	30029073          	csrw	mstatus,t0
  24:	00000317          	auipc	t1,0x0
  28:	15030313          	add	t1,t1,336 # 174 <__crt0_panic>
  2c:	30531073          	csrw	mtvec,t1
  30:	30401073          	csrw	mie,zero
  34:	0000d397          	auipc	t2,0xd
  38:	23038393          	add	t2,t2,560 # d264 <__crt0_copy_data_src_begin>
  3c:	80000417          	auipc	s0,0x80000
  40:	fc440413          	add	s0,s0,-60 # 80000000 <leds>
  44:	80000497          	auipc	s1,0x80000
  48:	fbc48493          	add	s1,s1,-68 # 80000000 <leds>
  4c:	80000517          	auipc	a0,0x80000
  50:	fb450513          	add	a0,a0,-76 # 80000000 <leds>
  54:	80000597          	auipc	a1,0x80000
  58:	0b058593          	add	a1,a1,176 # 80000104 <__crt0_bss_end>
  5c:	4601                	li	a2,0
  5e:	4681                	li	a3,0
  60:	4701                	li	a4,0
  62:	4781                	li	a5,0
  64:	4801                	li	a6,0
  66:	4881                	li	a7,0
  68:	4901                	li	s2,0
  6a:	4981                	li	s3,0
  6c:	4a01                	li	s4,0
  6e:	4a81                	li	s5,0
  70:	4b01                	li	s6,0
  72:	4b81                	li	s7,0
  74:	4c01                	li	s8,0
  76:	4c81                	li	s9,0
  78:	4d01                	li	s10,0
  7a:	4d81                	li	s11,0
  7c:	4e01                	li	t3,0
  7e:	4e81                	li	t4,0
  80:	4f01                	li	t5,0
  82:	4f81                	li	t6,0

00000084 <__crt0_smp_check>:
  84:	04008263          	beqz	ra,c8 <__crt0_data_copy>

00000088 <__crt0_smp_setup>:
  88:	00000797          	auipc	a5,0x0
  8c:	01c78793          	add	a5,a5,28 # a4 <__crt0_smp_wakeup>
  90:	30579073          	csrw	mtvec,a5
  94:	30445073          	csrw	mie,8
  98:	30046073          	csrs	mstatus,8

0000009c <__crt0_smp_sleep>:
  9c:	10500073          	wfi
  a0:	bff5                	j	9c <__crt0_smp_sleep>
  a2:	0001                	nop

000000a4 <__crt0_smp_wakeup>:
  a4:	00000797          	auipc	a5,0x0
  a8:	0d078793          	add	a5,a5,208 # 174 <__crt0_panic>
  ac:	30579073          	csrw	mtvec,a5
  b0:	30405073          	csrw	mie,0
  b4:	fff44737          	lui	a4,0xfff44
  b8:	00872103          	lw	sp,8(a4) # fff44008 <__crt0_stack_top+0x7ff40008>
  bc:	4750                	lw	a2,12(a4)
  be:	fff40737          	lui	a4,0xfff40
  c2:	00072223          	sw	zero,4(a4) # fff40004 <__crt0_stack_top+0x7ff3c004>
  c6:	a881                	j	116 <__crt0_main_entry>

000000c8 <__crt0_data_copy>:
  c8:	00838b63          	beq	t2,s0,de <__crt0_bss_clear>
  cc:	00947963          	bgeu	s0,s1,de <__crt0_bss_clear>

000000d0 <__crt0_data_copy_loop>:
  d0:	0003a783          	lw	a5,0(t2)
  d4:	c01c                	sw	a5,0(s0)
  d6:	0391                	add	t2,t2,4
  d8:	0411                	add	s0,s0,4
  da:	fe946be3          	bltu	s0,s1,d0 <__crt0_data_copy_loop>

000000de <__crt0_bss_clear>:
  de:	00b57763          	bgeu	a0,a1,ec <__crt0_bss_clear_end>

000000e2 <__crt0_bss_clear_loop>:
  e2:	00052023          	sw	zero,0(a0)
  e6:	0511                	add	a0,a0,4
  e8:	feb56de3          	bltu	a0,a1,e2 <__crt0_bss_clear_loop>

000000ec <__crt0_bss_clear_end>:
// (t0-t6, a0-a7, ra). Loop counters use s0/s1 (callee-saved), which are
// preserved by the called functions according to the RISC-V calling convention.
// ************************************************************************************************
#ifndef MAKE_BOOTLOADER
__crt0_constructors_primary:
  la    x8, __init_array_start
  ec:	00001417          	auipc	s0,0x1
  f0:	ca040413          	add	s0,s0,-864 # d8c <__fini_array_end>
  la    x9, __init_array_end
  f4:	00001497          	auipc	s1,0x1
  f8:	c9848493          	add	s1,s1,-872 # d8c <__fini_array_end>

000000fc <__crt0_constructors>:

__crt0_constructors:
  bgeu  x8, x9, __crt0_constructors_end  // skip if empty
  fc:	00947963          	bgeu	s0,s1,10e <__crt0_constructors_end>

00000100 <__crt0_constructors_loop>:

__crt0_constructors_loop:
  lw    x1, 0(x8)
 100:	00042083          	lw	ra,0(s0)
  jalr  x1, 0(x1) // call constructor function; put return address in ra
 104:	000080e7          	jalr	ra
  addi  x8, x8, 4
 108:	0411                	add	s0,s0,4
  bltu  x8, x9, __crt0_constructors_loop
 10a:	fe946be3          	bltu	s0,s1,100 <__crt0_constructors_loop>

0000010e <__crt0_constructors_end>:

// ************************************************************************************************
// Setup arguments and call main function.
// ************************************************************************************************
__crt0_main_primary:
  la    x12, main         // primary core's (core0) entry point (#1169)
 10e:	00000617          	auipc	a2,0x0
 112:	07e60613          	add	a2,a2,126 # 18c <main>

00000116 <__crt0_main_entry>:
__crt0_main_entry:
  fence                   // synchronize loads/stores
 116:	0ff0000f          	fence
  fence.i                 // synchronize instruction fetch
 11a:	0000100f          	fence.i
  li    x10, 0            // x10 = a0 = argc = 0
 11e:	4501                	li	a0,0
  li    x11, 0            // x11 = a1 = argv = 0
 120:	4581                	li	a1,0
  jalr  x1, x12           // call actual main function
 122:	000600e7          	jalr	a2

00000126 <__crt0_main_exit>:

.global __crt0_main_exit
__crt0_main_exit:         // main's "return" and "exit" will arrive here
  csrci mstatus, 1 << 3   // disable machine-level interrupts
 126:	30047073          	csrc	mstatus,8
  csrw  mie, zero         // disable all interrupt sources
 12a:	30401073          	csrw	mie,zero
  la    x11, __crt0_panic // re-install default crt0 trap handler
 12e:	00000597          	auipc	a1,0x0
 132:	04658593          	add	a1,a1,70 # 174 <__crt0_panic>
  csrw  mtvec, x11
 136:	30559073          	csrw	mtvec,a1
  csrw  mscratch, x10     // backup main's return code to mscratch (for debugger or destructors)
 13a:	34051073          	csrw	mscratch,a0

0000013e <__crt0_destructors_primary>:
// (t0-t6, a0-a7, ra). Loop counters use s0/s1 (callee-saved), which are
// preserved by the called functions according to the RISC-V calling convention.
// ************************************************************************************************
#ifndef MAKE_BOOTLOADER
__crt0_destructors_primary:
  csrr  x8, mhartid
 13e:	f1402473          	csrr	s0,mhartid
  bnez  x8, __crt0_destructors_end // execute destructors only on core 0
 142:	e00d                	bnez	s0,164 <__crt0_destructors_end>

  la    x8, __fini_array_end       // execute destructors in REVERSE order
 144:	00001417          	auipc	s0,0x1
 148:	c4840413          	add	s0,s0,-952 # d8c <__fini_array_end>
  la    x9, __fini_array_start
 14c:	00001497          	auipc	s1,0x1
 150:	c4048493          	add	s1,s1,-960 # d8c <__fini_array_end>

00000154 <__crt0_destructors_loop>:

__crt0_destructors_loop:
  beq   x8, x9, __crt0_destructors_end
 154:	00940863          	beq	s0,s1,164 <__crt0_destructors_end>
  addi  x8, x8, -4
 158:	1471                	add	s0,s0,-4
  lw    x5, 0(x8)
 15a:	00042283          	lw	t0,0(s0)
  jalr  x1, 0(x5)                  // call destructor function; put return address in ra
 15e:	000280e7          	jalr	t0
  j     __crt0_destructors_loop
 162:	bfcd                	j	154 <__crt0_destructors_loop>

00000164 <__crt0_destructors_end>:
// ************************************************************************************************
// Halt CPU. Bootloader should never return; if it does -> panic.
// ************************************************************************************************
#ifndef MAKE_BOOTLOADER
__crt0_halting:
  csrr x8, mhartid
 164:	f1402473          	csrr	s0,mhartid
  bnez x8, __crt0_halt
 168:	e011                	bnez	s0,16c <__crt0_halt>

0000016a <__crt0_halt_primary>:

.global __crt0_halt_primary
__crt0_halt_primary:
  ebreak     // execution done; try to transfer control to external debugger; otherwise -> panic
 16a:	9002                	ebreak

0000016c <__crt0_halt>:

.global __crt0_halt
__crt0_halt: // same code as trap handler but with different label/address to track origin
  wfi
 16c:	10500073          	wfi
  j __crt0_halt
 170:	bff5                	j	16c <__crt0_halt>
 172:	0001                	nop

00000174 <__crt0_panic>:
// ************************************************************************************************
.balign 4     // trap handler has to be 32-bit aligned
.option norvc // no compressed instruction to make this valid code on any platform configuration
.global __crt0_panic
__crt0_panic:
  wfi
 174:	10500073          	wfi
  j __crt0_panic
 178:	ffdff06f          	j	174 <__crt0_panic>
 17c:	0000                	.insn	2, 0x

0000017e <led_update>:
#define LED_RUN    (1u << 3)

static uint32_t leds;

static void led_update(uint32_t done) {
  neorv32_gpio_port_set((leds & 0xFFu) | ((done & 0xFFu) << 8));
 17e:	800007b7          	lui	a5,0x80000
 182:	0007c783          	lbu	a5,0(a5) # 80000000 <leds>
 186:	0522                	sll	a0,a0,0x8
 188:	8d5d                	or	a0,a0,a5
 18a:	ae6d                	j	544 <neorv32_gpio_port_set>

0000018c <main>:
static void print_signed(int32_t v) {
  if (v < 0) neorv32_uart0_printf("-%u", (uint32_t)(-v));
  else       neorv32_uart0_printf("+%u", (uint32_t)v);
}

int main(void) {
 18c:	711d                	add	sp,sp,-96
 18e:	c8ca                	sw	s2,80(sp)
 190:	ce86                	sw	ra,92(sp)
 192:	cca2                	sw	s0,88(sp)
 194:	caa6                	sw	s1,84(sp)
 196:	c6ce                	sw	s3,76(sp)
 198:	c4d2                	sw	s4,72(sp)
 19a:	c2d6                	sw	s5,68(sp)
 19c:	c0da                	sw	s6,64(sp)
 19e:	de5e                	sw	s7,60(sp)
 1a0:	dc62                	sw	s8,56(sp)
 1a2:	da66                	sw	s9,52(sp)
 1a4:	d86a                	sw	s10,48(sp)
 1a6:	d66e                	sw	s11,44(sp)
  neorv32_rte_setup();
 1a8:	6c6000ef          	jal	86e <neorv32_rte_setup>
/**********************************************************************//**
 * Check if this is a simulation.
 * @return Non-zero if we are inside the matrix.
 **************************************************************************/
static inline uint32_t __attribute__ ((always_inline)) neorv32_sysinfo_is_sim(void) {
  return (uint32_t)(NEORV32_SYSINFO->SOC >> SYSINFO_SOC_SIM);
 1ac:	7781                	lui	a5,0xfffe0
 1ae:	479c                	lw	a5,8(a5)
 1b0:	01f7d913          	srl	s2,a5,0x1f

  // Run mode: hardware ignores the switches; only a simulation reads the GPIO straps.
  uint32_t is_sim = neorv32_sysinfo_is_sim() & 1u;
  uint32_t straps = (is_sim && neorv32_gpio_available()) ? neorv32_gpio_port_get() : 0u;
 1b4:	0207d663          	bgez	a5,1e0 <main+0x54>
 1b8:	2649                	jal	53a <neorv32_gpio_available>
 1ba:	c911                	beqz	a0,1ce <main+0x42>
 1bc:	2e41                	jal	54c <neorv32_gpio_port_get>
  uint32_t baud = BAUD_RATE, n_win = ECG_N_WIN;
  const char *mode = "HARDWARE";
  if (is_sim) {
    if (straps & (1u << SIM_UART115K_PIN))  { mode = "SIMULATION/uart115k"; n_win = 1;         baud = BAUD_RATE; }
 1be:	01151793          	sll	a5,a0,0x11
 1c2:	0c07c963          	bltz	a5,294 <main+0x108>
    else if (straps & (1u << SIM_FULL_PIN)) { mode = "SIMULATION/full";     n_win = ECG_N_WIN; baud = BAUD_RATE_FAST; }
 1c6:	01051793          	sll	a5,a0,0x10
 1ca:	0c07ca63          	bltz	a5,29e <main+0x112>
    else                                    { mode = "SIMULATION/quick";    n_win = ECG_N_SIM; baud = BAUD_RATE_FAST; }
 1ce:	6405                	lui	s0,0x1
 1d0:	dbc40413          	add	s0,s0,-580 # dbc <__fini_array_end+0x30>
 1d4:	4491                	li	s1,4
    else if (straps & (1u << SIM_FULL_PIN)) { mode = "SIMULATION/full";     n_win = ECG_N_WIN; baud = BAUD_RATE_FAST; }
 1d6:	000f4837          	lui	a6,0xf4
 1da:	24080813          	add	a6,a6,576 # f4240 <__neorv32_rom_size+0xe4240>
 1de:	a809                	j	1f0 <main+0x64>
  const char *mode = "HARDWARE";
 1e0:	6405                	lui	s0,0x1
 1e2:	d8c40413          	add	s0,s0,-628 # d8c <__fini_array_end>
  uint32_t baud = BAUD_RATE, n_win = ECG_N_WIN;
 1e6:	02000493          	li	s1,32
    if (straps & (1u << SIM_UART115K_PIN))  { mode = "SIMULATION/uart115k"; n_win = 1;         baud = BAUD_RATE; }
 1ea:	6871                	lui	a6,0x1c
 1ec:	20080813          	add	a6,a6,512 # 1c200 <__neorv32_rom_size+0xc200>
  }
  neorv32_uart0_setup(baud, 0);
 1f0:	85c2                	mv	a1,a6
 1f2:	4601                	li	a2,0
 1f4:	fff50537          	lui	a0,0xfff50
 1f8:	c242                	sw	a6,4(sp)
 1fa:	72a000ef          	jal	924 <neorv32_uart_setup>
  neorv32_uart0_printf("\nafib_cosim mode: %s (SYSINFO sim=%u%s), %u windows, %u baud\n",
 1fe:	4812                	lw	a6,4(sp)
 200:	0a090563          	beqz	s2,2aa <main+0x11e>
 204:	6705                	lui	a4,0x1
 206:	f9470713          	add	a4,a4,-108 # f94 <__fini_array_end+0x208>
 20a:	6585                	lui	a1,0x1
 20c:	86ca                	mv	a3,s2
 20e:	8622                	mv	a2,s0
 210:	e0458593          	add	a1,a1,-508 # e04 <__fini_array_end+0x78>
 214:	87a6                	mv	a5,s1
 216:	fff50537          	lui	a0,0xfff50
 21a:	103000ef          	jal	b1c <neorv32_uart_printf>
                       mode, is_sim, is_sim ? "" : ", switches ignored", n_win, baud);

  leds = LED_RUN;
 21e:	47a1                	li	a5,8
  led_update(0);
 220:	4501                	li	a0,0
  leds = LED_RUN;
 222:	80000b37          	lui	s6,0x80000
 226:	00fb2023          	sw	a5,0(s6) # 80000000 <leds>
  led_update(0);
 22a:	3f91                	jal	17e <led_update>

  neorv32_uart0_printf("=== afib_cosim: NEORV32 + AFib accelerator (AXI4-Stream) ===\n");
 22c:	6585                	lui	a1,0x1
 22e:	e4458593          	add	a1,a1,-444 # e44 <__fini_array_end+0xb8>
 232:	fff50537          	lui	a0,0xfff50
 236:	0e7000ef          	jal	b1c <neorv32_uart_printf>
/**********************************************************************//**
 * Get current processor clock frequency.
 * @return Clock frequency in Hz.
 **************************************************************************/
static inline uint32_t __attribute__ ((always_inline)) neorv32_sysinfo_get_clk(void) {
  return NEORV32_SYSINFO->CLK;
 23a:	7781                	lui	a5,0xfffe0
 23c:	4398                	lw	a4,0(a5)
  neorv32_uart0_printf("model %s, param hash %x, clock %u Hz\n",
 23e:	4ebf46b7          	lui	a3,0x4ebf4
 242:	6605                	lui	a2,0x1
 244:	6585                	lui	a1,0x1
 246:	16d9                	add	a3,a3,-10 # 4ebf3ff6 <__neorv32_rom_size+0x4ebe3ff6>
 248:	e8460613          	add	a2,a2,-380 # e84 <__fini_array_end+0xf8>
 24c:	ea058593          	add	a1,a1,-352 # ea0 <__fini_array_end+0x114>
 250:	fff50537          	lui	a0,0xfff50
 254:	0c9000ef          	jal	b1c <neorv32_uart_printf>
                       ECG_VERSION_TAG, ECG_PARAM_HASH32, neorv32_sysinfo_get_clk());

  if (!neorv32_slink_available() || !neorv32_gpio_available()) {
 258:	2595                	jal	8bc <neorv32_slink_available>
 25a:	ed21                	bnez	a0,2b2 <main+0x126>
    neorv32_uart0_printf("ERROR: SLINK or GPIO not implemented\nRESULT: FAIL\n");
 25c:	6585                	lui	a1,0x1
 25e:	ec858593          	add	a1,a1,-312 # ec8 <__fini_array_end+0x13c>
 262:	fff50537          	lui	a0,0xfff50
 266:	0b7000ef          	jal	b1c <neorv32_uart_printf>
    leds = LED_FAIL;
 26a:	4791                	li	a5,4
    led_update(0);
 26c:	4501                	li	a0,0
    leds = LED_FAIL;
 26e:	00fb2023          	sw	a5,0(s6)
    led_update(0);
 272:	3731                	jal	17e <led_update>
    return 1;
 274:	4505                	li	a0,1
  neorv32_uart0_printf("RESULT: %s\n", all_pass ? "PASS" : "FAIL");

  leds = all_pass ? LED_PASS : LED_FAIL;
  led_update(n_win);
  return all_pass ? 0 : 1;
}
 276:	40f6                	lw	ra,92(sp)
 278:	4466                	lw	s0,88(sp)
 27a:	44d6                	lw	s1,84(sp)
 27c:	4946                	lw	s2,80(sp)
 27e:	49b6                	lw	s3,76(sp)
 280:	4a26                	lw	s4,72(sp)
 282:	4a96                	lw	s5,68(sp)
 284:	4b06                	lw	s6,64(sp)
 286:	5bf2                	lw	s7,60(sp)
 288:	5c62                	lw	s8,56(sp)
 28a:	5cd2                	lw	s9,52(sp)
 28c:	5d42                	lw	s10,48(sp)
 28e:	5db2                	lw	s11,44(sp)
 290:	6125                	add	sp,sp,96
 292:	8082                	ret
    if (straps & (1u << SIM_UART115K_PIN))  { mode = "SIMULATION/uart115k"; n_win = 1;         baud = BAUD_RATE; }
 294:	6405                	lui	s0,0x1
 296:	84ca                	mv	s1,s2
 298:	d9840413          	add	s0,s0,-616 # d98 <__fini_array_end+0xc>
 29c:	b7b9                	j	1ea <main+0x5e>
    else if (straps & (1u << SIM_FULL_PIN)) { mode = "SIMULATION/full";     n_win = ECG_N_WIN; baud = BAUD_RATE_FAST; }
 29e:	6405                	lui	s0,0x1
 2a0:	dac40413          	add	s0,s0,-596 # dac <__fini_array_end+0x20>
 2a4:	02000493          	li	s1,32
 2a8:	b73d                	j	1d6 <main+0x4a>
  neorv32_uart0_printf("\nafib_cosim mode: %s (SYSINFO sim=%u%s), %u windows, %u baud\n",
 2aa:	6705                	lui	a4,0x1
 2ac:	dd070713          	add	a4,a4,-560 # dd0 <__fini_array_end+0x44>
 2b0:	bfa9                	j	20a <main+0x7e>
  if (!neorv32_slink_available() || !neorv32_gpio_available()) {
 2b2:	2461                	jal	53a <neorv32_gpio_available>
 2b4:	d545                	beqz	a0,25c <main+0xd0>
  neorv32_slink_setup(0);
 2b6:	4501                	li	a0,0
 2b8:	2d01                	jal	8c8 <neorv32_slink_setup>
/**********************************************************************//**
 * Read data from RX link (non-blocking).
 * @return Data received from link.
 **************************************************************************/
static inline uint32_t __attribute__((always_inline)) neorv32_slink_get(void) {
  return NEORV32_SLINK->DATA;
 2ba:	ffec0437          	lui	s0,0xffec0
  while (!neorv32_slink_rx_empty()) (void)neorv32_slink_get();   // drain stale results
 2be:	2505                	jal	8de <neorv32_slink_rx_empty>
 2c0:	c53d                	beqz	a0,32e <main+0x1a2>
  neorv32_uart0_printf("id patient label expected logit got err hw_cycles cpu_cycles status\n");
 2c2:	6585                	lui	a1,0x1
 2c4:	efc58593          	add	a1,a1,-260 # efc <__fini_array_end+0x170>
 2c8:	fff50537          	lui	a0,0xfff50
 2cc:	051000ef          	jal	b1c <neorv32_uart_printf>
    else neorv32_uart0_printf(" %u %u %u %u %s\n", got, ferr, hw_cyc, t1 - t0, pass ? "OK" : "MISMATCH");
 2d0:	6785                	lui	a5,0x1
 2d2:	de878793          	add	a5,a5,-536 # de8 <__fini_array_end+0x5c>
 2d6:	cc3e                	sw	a5,24(sp)
 2d8:	6785                	lui	a5,0x1
 2da:	6935                	lui	s2,0xd
 2dc:	6a05                	lui	s4,0x1
 2de:	de478793          	add	a5,a5,-540 # de4 <__fini_array_end+0x58>
 2e2:	ebc90913          	add	s2,s2,-324 # cebc <ecg_meta>
 2e6:	33ca0a13          	add	s4,s4,828 # 133c <ecg_samples>
  for (uint32_t w = 0; w < n_win; w++) {
 2ea:	c202                	sw	zero,4(sp)
  uint32_t ok = 0, mism = 0, errs = 0, lbl_ok = 0;
 2ec:	c402                	sw	zero,8(sp)
 2ee:	4a81                	li	s5,0
 2f0:	4981                	li	s3,0
 2f2:	4c81                	li	s9,0
    else neorv32_uart0_printf(" %u %u %u %u %s\n", got, ferr, hw_cyc, t1 - t0, pass ? "OK" : "MISMATCH");
 2f4:	ce3e                	sw	a5,28(sp)
 * @return Read data (uint32_t).
 **************************************************************************/
static inline uint32_t __attribute__ ((always_inline)) neorv32_cpu_csr_read(const int csr_id) {

  uint32_t csr_data;
  asm volatile ("csrr %[dst], %[id]" : [dst] "=r" (csr_data) : [id] "i" (csr_id));
 2f6:	b00027f3          	csrr	a5,mcycle
    for (uint32_t i = 0; i < ECG_N_WORDS; i++) {
 2fa:	4b81                	li	s7,0
 2fc:	c83e                	sw	a5,16(sp)
      if (i == ECG_N_WORDS - 1) neorv32_slink_put_last(s[i]);
 2fe:	17600d93          	li	s11,374
/**********************************************************************//**
 * Write data to TX link (non-blocking).
 * @param[in] tx_data Data to send.
 **************************************************************************/
static inline void __attribute__((always_inline)) neorv32_slink_put(uint32_t tx_data) {
  NEORV32_SLINK->DATA = tx_data;
 302:	ffec0c37          	lui	s8,0xffec0
      while (neorv32_slink_tx_full());
 306:	23d5                	jal	8ea <neorv32_slink_tx_full>
 308:	842a                	mv	s0,a0
 30a:	fd75                	bnez	a0,306 <main+0x17a>
      if (i == ECG_N_WORDS - 1) neorv32_slink_put_last(s[i]);
 30c:	03bb9363          	bne	s7,s11,332 <main+0x1a6>
 310:	5d8a2703          	lw	a4,1496(s4)
/**********************************************************************//**
 * Write data to TX link (non-blocking) and set "last" (end-of-stream) delimiter.
 * @param[in] tx_data Data to send.
 **************************************************************************/
static inline void __attribute__((always_inline)) neorv32_slink_put_last(uint32_t tx_data) {
  NEORV32_SLINK->DATA_LAST = tx_data;
 314:	ffec07b7          	lui	a5,0xffec0
 318:	c7d8                	sw	a4,12(a5)
 31a:	b0002bf3          	csrr	s7,mcycle
    while (neorv32_slink_rx_empty()) {
 31e:	23c1                	jal	8de <neorv32_slink_rx_empty>
 320:	8d2a                	mv	s10,a0
 322:	e105                	bnez	a0,342 <main+0x1b6>
  return NEORV32_SLINK->DATA;
 324:	ffec07b7          	lui	a5,0xffec0
 328:	0087ac03          	lw	s8,8(a5) # ffec0008 <__crt0_stack_top+0x7febc008>
 32c:	a03d                	j	35a <main+0x1ce>
 32e:	441c                	lw	a5,8(s0)
 330:	b779                	j	2be <main+0x132>
      else                      neorv32_slink_put(s[i]);
 332:	002b9793          	sll	a5,s7,0x2
 336:	97d2                	add	a5,a5,s4
 338:	439c                	lw	a5,0(a5)
    for (uint32_t i = 0; i < ECG_N_WORDS; i++) {
 33a:	0b85                	add	s7,s7,1
  NEORV32_SLINK->DATA = tx_data;
 33c:	00fc2423          	sw	a5,8(s8) # ffec0008 <__crt0_stack_top+0x7febc008>
 340:	b7d9                	j	306 <main+0x17a>
 342:	b0002773          	csrr	a4,mcycle
      if ((cycles() - t_wait) > RESULT_TIMEOUT) { timeout = 1; break; }
 346:	0bebc7b7          	lui	a5,0xbebc
 34a:	41770733          	sub	a4,a4,s7
 34e:	20078793          	add	a5,a5,512 # bebc200 <__neorv32_rom_size+0xbeac200>
 352:	fce7f6e3          	bgeu	a5,a4,31e <main+0x192>
 356:	4d05                	li	s10,1
    uint32_t r = timeout ? 0xFFFFFFFFu : neorv32_slink_get();
 358:	5c7d                	li	s8,-1
 35a:	b00027f3          	csrr	a5,mcycle
    uint32_t got = r & 1u, ferr = (r >> 1) & 1u, hw_cyc = r >> 8;
 35e:	001c5b93          	srl	s7,s8,0x1
 362:	ca3e                	sw	a5,20(sp)
 364:	001bfb93          	and	s7,s7,1
 368:	001c7793          	and	a5,s8,1
 36c:	c63e                	sw	a5,12(sp)
    int pass = !timeout && !ferr && (got == m->exp_pred);
 36e:	017d66b3          	or	a3,s10,s7
 372:	00994783          	lbu	a5,9(s2)
 376:	00894703          	lbu	a4,8(s2)
 37a:	0e069363          	bnez	a3,460 <main+0x2d4>
 37e:	001c7693          	and	a3,s8,1
 382:	0ed78763          	beq	a5,a3,470 <main+0x2e4>
    if (pass) ok++; else mism++;
 386:	0985                	add	s3,s3,1
    if (ferr || timeout) errs++;
 388:	0e0d0e63          	beqz	s10,484 <main+0x2f8>
 38c:	0a85                	add	s5,s5,1
 38e:	4d81                	li	s11,0
    neorv32_uart0_printf("%u %s %u %u ", w, m->patient, (uint32_t)m->label, (uint32_t)m->exp_pred);
 390:	4612                	lw	a2,4(sp)
 392:	6585                	lui	a1,0x1
 394:	00a90693          	add	a3,s2,10
 398:	f4458593          	add	a1,a1,-188 # f44 <__fini_array_end+0x1b8>
 39c:	fff50537          	lui	a0,0xfff50
 3a0:	77c000ef          	jal	b1c <neorv32_uart_printf>
    print_signed(m->exp_logit);
 3a4:	00492603          	lw	a2,4(s2)
  if (v < 0) neorv32_uart0_printf("-%u", (uint32_t)(-v));
 3a8:	0e065063          	bgez	a2,488 <main+0x2fc>
 3ac:	6785                	lui	a5,0x1
 3ae:	40c00633          	neg	a2,a2
 3b2:	f5478593          	add	a1,a5,-172 # f54 <__fini_array_end+0x1c8>
  else       neorv32_uart0_printf("+%u", (uint32_t)v);
 3b6:	fff50537          	lui	a0,0xfff50
 3ba:	762000ef          	jal	b1c <neorv32_uart_printf>
    if (timeout) neorv32_uart0_printf(" - - - %u TIMEOUT\n", t1 - t0);
 3be:	47d2                	lw	a5,20(sp)
 3c0:	4742                	lw	a4,16(sp)
 3c2:	8f99                	sub	a5,a5,a4
 3c4:	0c0d0663          	beqz	s10,490 <main+0x304>
 3c8:	6585                	lui	a1,0x1
 3ca:	863e                	mv	a2,a5
 3cc:	f5c58593          	add	a1,a1,-164 # f5c <__fini_array_end+0x1d0>
 3d0:	fff50537          	lui	a0,0xfff50
 3d4:	748000ef          	jal	b1c <neorv32_uart_printf>
    leds ^= LED_HEART;
 3d8:	000b2783          	lw	a5,0(s6)
  for (uint32_t w = 0; w < n_win; w++) {
 3dc:	0941                	add	s2,s2,16
 3de:	5dca0a13          	add	s4,s4,1500
    leds ^= LED_HEART;
 3e2:	0017c793          	xor	a5,a5,1
 3e6:	00fb2023          	sw	a5,0(s6)
    led_update(w + 1);
 3ea:	4792                	lw	a5,4(sp)
 3ec:	0785                	add	a5,a5,1
 3ee:	853e                	mv	a0,a5
 3f0:	c23e                	sw	a5,4(sp)
 3f2:	3371                	jal	17e <led_update>
  for (uint32_t w = 0; w < n_win; w++) {
 3f4:	4792                	lw	a5,4(sp)
 3f6:	f09790e3          	bne	a5,s1,2f6 <main+0x16a>
  neorv32_uart0_printf("--- summary ---\n");
 3fa:	6585                	lui	a1,0x1
 3fc:	f8458593          	add	a1,a1,-124 # f84 <__fini_array_end+0x1f8>
 400:	fff50537          	lui	a0,0xfff50
 404:	718000ef          	jal	b1c <neorv32_uart_printf>
  neorv32_uart0_printf("windows %u, match %u, mismatch %u, framing/timeout errors %u\n", n_win, ok, mism, errs);
 408:	6585                	lui	a1,0x1
 40a:	86e6                	mv	a3,s9
 40c:	8626                	mv	a2,s1
 40e:	f9858593          	add	a1,a1,-104 # f98 <__fini_array_end+0x20c>
 412:	fff50537          	lui	a0,0xfff50
 416:	87d6                	mv	a5,s5
 418:	874e                	mv	a4,s3
 41a:	702000ef          	jal	b1c <neorv32_uart_printf>
  neorv32_uart0_printf("clinical (got vs label): %u/%u\n", lbl_ok, n_win);
 41e:	4622                	lw	a2,8(sp)
 420:	6585                	lui	a1,0x1
 422:	86a6                	mv	a3,s1
 424:	fd858593          	add	a1,a1,-40 # fd8 <__fini_array_end+0x24c>
 428:	fff50537          	lui	a0,0xfff50
 42c:	6f0000ef          	jal	b1c <neorv32_uart_printf>
  int all_pass = (mism == 0) && (ok == n_win);
 430:	00099463          	bnez	s3,438 <main+0x2ac>
 434:	07948d63          	beq	s1,s9,4ae <main+0x322>
  neorv32_uart0_printf("RESULT: %s\n", all_pass ? "PASS" : "FAIL");
 438:	6605                	lui	a2,0x1
 43a:	dfc60613          	add	a2,a2,-516 # dfc <__fini_array_end+0x70>
 43e:	6585                	lui	a1,0x1
 440:	ff858593          	add	a1,a1,-8 # ff8 <__fini_array_end+0x26c>
 444:	fff50537          	lui	a0,0xfff50
 448:	6d4000ef          	jal	b1c <neorv32_uart_printf>
  leds = all_pass ? LED_PASS : LED_FAIL;
 44c:	4791                	li	a5,4
 44e:	c011                	beqz	s0,452 <main+0x2c6>
 450:	4789                	li	a5,2
  led_update(n_win);
 452:	8526                	mv	a0,s1
  leds = all_pass ? LED_PASS : LED_FAIL;
 454:	00fb2023          	sw	a5,0(s6)
  led_update(n_win);
 458:	331d                	jal	17e <led_update>
  return all_pass ? 0 : 1;
 45a:	00144513          	xor	a0,s0,1
 45e:	bd21                	j	276 <main+0xea>
    if (pass) ok++; else mism++;
 460:	0985                	add	s3,s3,1
    if (ferr || timeout) errs++;
 462:	f20b83e3          	beqz	s7,388 <main+0x1fc>
 466:	0a85                	add	s5,s5,1
    if (!timeout && got == m->label) lbl_ok++;
 468:	4d81                	li	s11,0
 46a:	000d0563          	beqz	s10,474 <main+0x2e8>
 46e:	b70d                	j	390 <main+0x204>
    if (pass) ok++; else mism++;
 470:	0c85                	add	s9,s9,1
    int pass = !timeout && !ferr && (got == m->exp_pred);
 472:	4d85                	li	s11,1
    if (!timeout && got == m->label) lbl_ok++;
 474:	001c7693          	and	a3,s8,1
 478:	f0d71ce3          	bne	a4,a3,390 <main+0x204>
 47c:	46a2                	lw	a3,8(sp)
 47e:	0685                	add	a3,a3,1
 480:	c436                	sw	a3,8(sp)
 482:	b739                	j	390 <main+0x204>
 484:	4d81                	li	s11,0
 486:	b7fd                	j	474 <main+0x2e8>
  else       neorv32_uart0_printf("+%u", (uint32_t)v);
 488:	6785                	lui	a5,0x1
 48a:	f5878593          	add	a1,a5,-168 # f58 <__fini_array_end+0x1cc>
 48e:	b725                	j	3b6 <main+0x22a>
    else neorv32_uart0_printf(" %u %u %u %u %s\n", got, ferr, hw_cyc, t1 - t0, pass ? "OK" : "MISMATCH");
 490:	4862                	lw	a6,24(sp)
 492:	000d8363          	beqz	s11,498 <main+0x30c>
 496:	4872                	lw	a6,28(sp)
 498:	4632                	lw	a2,12(sp)
 49a:	6585                	lui	a1,0x1
 49c:	008c5713          	srl	a4,s8,0x8
 4a0:	86de                	mv	a3,s7
 4a2:	f7058593          	add	a1,a1,-144 # f70 <__fini_array_end+0x1e4>
 4a6:	fff50537          	lui	a0,0xfff50
 4aa:	2d8d                	jal	b1c <neorv32_uart_printf>
 4ac:	b735                	j	3d8 <main+0x24c>
  neorv32_uart0_printf("RESULT: %s\n", all_pass ? "PASS" : "FAIL");
 4ae:	6605                	lui	a2,0x1
  int all_pass = (mism == 0) && (ok == n_win);
 4b0:	4405                	li	s0,1
  neorv32_uart0_printf("RESULT: %s\n", all_pass ? "PASS" : "FAIL");
 4b2:	df460613          	add	a2,a2,-524 # df4 <__fini_array_end+0x68>
 4b6:	b761                	j	43e <main+0x2b2>

000004b8 <neorv32_aux_itoa>:
 * Simplified version of "itoa": convert number to string.
 * @param[in,out] buffer Pointer to array for the result string [33 chars].
 * @param[in] num Number to convert.
 * @param[in] base Base of number representation (2..16).
 **************************************************************************/
void neorv32_aux_itoa(char *buffer, uint32_t num, uint32_t base) {
 4b8:	715d                	add	sp,sp,-80
 4ba:	c0ca                	sw	s2,64(sp)
 4bc:	892e                	mv	s2,a1

  const char digits[16] = {'0','1','2','3','4','5','6','7','8','9','a','b','c','d','e','f'};
 4be:	6585                	lui	a1,0x1
void neorv32_aux_itoa(char *buffer, uint32_t num, uint32_t base) {
 4c0:	c4a2                	sw	s0,72(sp)
 4c2:	c2a6                	sw	s1,68(sp)
  const char digits[16] = {'0','1','2','3','4','5','6','7','8','9','a','b','c','d','e','f'};
 4c4:	00458593          	add	a1,a1,4 # 1004 <__fini_array_end+0x278>
void neorv32_aux_itoa(char *buffer, uint32_t num, uint32_t base) {
 4c8:	84b2                	mv	s1,a2
 4ca:	842a                	mv	s0,a0
  const char digits[16] = {'0','1','2','3','4','5','6','7','8','9','a','b','c','d','e','f'};
 4cc:	4641                	li	a2,16
 4ce:	0068                	add	a0,sp,12
void neorv32_aux_itoa(char *buffer, uint32_t num, uint32_t base) {
 4d0:	c686                	sw	ra,76(sp)
  const char digits[16] = {'0','1','2','3','4','5','6','7','8','9','a','b','c','d','e','f'};
 4d2:	70e000ef          	jal	be0 <memcpy>
  char *tmp_ptr = 0;
  unsigned int i = 0;

  // prevent uninitialized stack bytes
  for (i=0; i<sizeof(tmp); i++) {
    tmp[i] = 0;
 4d6:	02400613          	li	a2,36
 4da:	4581                	li	a1,0
 4dc:	0868                	add	a0,sp,28
 4de:	2da9                	jal	b38 <memset>
  }

  if ((base < 2) || (base > 16)) { // invalid base?
 4e0:	ffe48693          	add	a3,s1,-2
 4e4:	4739                	li	a4,14
 4e6:	03f10793          	add	a5,sp,63
 4ea:	00d77a63          	bgeu	a4,a3,4fe <neorv32_aux_itoa+0x46>
      buffer++;
    }
  }

  // terminate result string
  *buffer = '\0';
 4ee:	00040023          	sb	zero,0(s0) # ffec0000 <__crt0_stack_top+0x7febc000>
}
 4f2:	40b6                	lw	ra,76(sp)
 4f4:	4426                	lw	s0,72(sp)
 4f6:	4496                	lw	s1,68(sp)
 4f8:	4906                	lw	s2,64(sp)
 4fa:	6161                	add	sp,sp,80
 4fc:	8082                	ret
    *tmp_ptr = digits[num%base];
 4fe:	02997733          	remu	a4,s2,s1
    tmp_ptr--;
 502:	17fd                	add	a5,a5,-1
    *tmp_ptr = digits[num%base];
 504:	04070713          	add	a4,a4,64
 508:	970a                	add	a4,a4,sp
 50a:	fcc74703          	lbu	a4,-52(a4)
 50e:	00e78023          	sb	a4,0(a5)
    num /= base;
 512:	874a                	mv	a4,s2
 514:	02995933          	divu	s2,s2,s1
  } while (num != 0);
 518:	fe9773e3          	bgeu	a4,s1,4fe <neorv32_aux_itoa+0x46>
  for (i=0; i<sizeof(tmp); i++) {
 51c:	4781                	li	a5,0
 51e:	02400693          	li	a3,36
    if (tmp[i] != '\0') {
 522:	0878                	add	a4,sp,28
 524:	973e                	add	a4,a4,a5
 526:	00074703          	lbu	a4,0(a4)
 52a:	c701                	beqz	a4,532 <neorv32_aux_itoa+0x7a>
      *buffer = tmp[i];
 52c:	00e40023          	sb	a4,0(s0)
      buffer++;
 530:	0405                	add	s0,s0,1
  for (i=0; i<sizeof(tmp); i++) {
 532:	0785                	add	a5,a5,1
 534:	fed797e3          	bne	a5,a3,522 <neorv32_aux_itoa+0x6a>
 538:	bf5d                	j	4ee <neorv32_aux_itoa+0x36>

0000053a <neorv32_gpio_available>:
 * Check if GPIO unit was synthesized.
 * @return 0 if GPIO was not synthesized, non-zero if GPIO is available.
 **************************************************************************/
int neorv32_gpio_available(void) {

  return (int)(NEORV32_SYSINFO->SOC & (1U << SYSINFO_SOC_IO_GPIO));
 53a:	7781                	lui	a5,0xfffe0
 53c:	4788                	lw	a0,8(a5)
}
 53e:	67a1                	lui	a5,0x8
 540:	8d7d                	and	a0,a0,a5
 542:	8082                	ret

00000544 <neorv32_gpio_port_set>:
 * Set complete GPIO output port.
 * @param[in] pin_mask New output port value (32-bit).
 **************************************************************************/
void neorv32_gpio_port_set(uint32_t pin_mask) {

  NEORV32_GPIO->PORT_OUT = pin_mask;
 544:	fffc07b7          	lui	a5,0xfffc0
 548:	c3c8                	sw	a0,4(a5)
}
 54a:	8082                	ret

0000054c <neorv32_gpio_port_get>:
 * Get complete GPIO input port.
 * @return Current input port state (32-bit).
 **************************************************************************/
uint32_t neorv32_gpio_port_get(void) {

  return NEORV32_GPIO->PORT_IN;
 54c:	fffc07b7          	lui	a5,0xfffc0
 550:	4388                	lw	a0,0(a5)
}
 552:	8082                	ret

00000554 <__neorv32_rte_core>:
/**********************************************************************//**
 * Core of the NEORV32 RTE (first-level trap handler).
 **************************************************************************/
static void __attribute__((naked,aligned(4))) __neorv32_rte_core(void) {

  asm volatile (
 554:	34011073          	csrw	mscratch,sp
 558:	7119                	add	sp,sp,-128
 55a:	c206                	sw	ra,4(sp)
 55c:	340110f3          	csrrw	ra,mscratch,sp
 560:	c406                	sw	ra,8(sp)
 562:	c60e                	sw	gp,12(sp)
 564:	c812                	sw	tp,16(sp)
 566:	ca16                	sw	t0,20(sp)
 568:	cc1a                	sw	t1,24(sp)
 56a:	ce1e                	sw	t2,28(sp)
 56c:	d022                	sw	s0,32(sp)
 56e:	d226                	sw	s1,36(sp)
 570:	d42a                	sw	a0,40(sp)
 572:	d62e                	sw	a1,44(sp)
 574:	d832                	sw	a2,48(sp)
 576:	da36                	sw	a3,52(sp)
 578:	dc3a                	sw	a4,56(sp)
 57a:	de3e                	sw	a5,60(sp)
 57c:	c0c2                	sw	a6,64(sp)
 57e:	c2c6                	sw	a7,68(sp)
 580:	c4ca                	sw	s2,72(sp)
 582:	c6ce                	sw	s3,76(sp)
 584:	c8d2                	sw	s4,80(sp)
 586:	cad6                	sw	s5,84(sp)
 588:	ccda                	sw	s6,88(sp)
 58a:	cede                	sw	s7,92(sp)
 58c:	d0e2                	sw	s8,96(sp)
 58e:	d2e6                	sw	s9,100(sp)
 590:	d4ea                	sw	s10,104(sp)
 592:	d6ee                	sw	s11,108(sp)
 594:	d8f2                	sw	t3,112(sp)
 596:	daf6                	sw	t4,116(sp)
 598:	dcfa                	sw	t5,120(sp)
 59a:	defe                	sw	t6,124(sp)
 59c:	34202573          	csrr	a0,mcause
 5a0:	01855593          	srl	a1,a0,0x18
 5a4:	01f57613          	and	a2,a0,31
 5a8:	060a                	sll	a2,a2,0x2
 5aa:	962e                	add	a2,a2,a1
 5ac:	80000517          	auipc	a0,0x80000
 5b0:	a5850513          	add	a0,a0,-1448 # 80000004 <__neorv32_rte_vector_lut>
 5b4:	962a                	add	a2,a2,a0
 5b6:	4210                	lw	a2,0(a2)
 5b8:	000600e7          	jalr	a2
 5bc:	34202573          	csrr	a0,mcause
 5c0:	02054163          	bltz	a0,5e2 <__neorv32_rte_core+0x8e>
 5c4:	4585                	li	a1,1
 5c6:	00b50e63          	beq	a0,a1,5e2 <__neorv32_rte_core+0x8e>
 5ca:	341025f3          	csrr	a1,mepc
 5ce:	00458513          	add	a0,a1,4
 5d2:	0005c583          	lbu	a1,0(a1)
 5d6:	898d                	and	a1,a1,3
 5d8:	15f5                	add	a1,a1,-3
 5da:	c191                	beqz	a1,5de <__neorv32_rte_core+0x8a>
 5dc:	1579                	add	a0,a0,-2
 5de:	34151073          	csrw	mepc,a0
 5e2:	4092                	lw	ra,4(sp)
 5e4:	41b2                	lw	gp,12(sp)
 5e6:	4242                	lw	tp,16(sp)
 5e8:	42d2                	lw	t0,20(sp)
 5ea:	4362                	lw	t1,24(sp)
 5ec:	43f2                	lw	t2,28(sp)
 5ee:	5402                	lw	s0,32(sp)
 5f0:	5492                	lw	s1,36(sp)
 5f2:	5522                	lw	a0,40(sp)
 5f4:	55b2                	lw	a1,44(sp)
 5f6:	5642                	lw	a2,48(sp)
 5f8:	56d2                	lw	a3,52(sp)
 5fa:	5762                	lw	a4,56(sp)
 5fc:	57f2                	lw	a5,60(sp)
 5fe:	4806                	lw	a6,64(sp)
 600:	4896                	lw	a7,68(sp)
 602:	4926                	lw	s2,72(sp)
 604:	49b6                	lw	s3,76(sp)
 606:	4a46                	lw	s4,80(sp)
 608:	4ad6                	lw	s5,84(sp)
 60a:	4b66                	lw	s6,88(sp)
 60c:	4bf6                	lw	s7,92(sp)
 60e:	5c06                	lw	s8,96(sp)
 610:	5c96                	lw	s9,100(sp)
 612:	5d26                	lw	s10,104(sp)
 614:	5db6                	lw	s11,108(sp)
 616:	5e46                	lw	t3,112(sp)
 618:	5ed6                	lw	t4,116(sp)
 61a:	5f66                	lw	t5,120(sp)
 61c:	5ff6                	lw	t6,124(sp)
 61e:	4122                	lw	sp,8(sp)
 620:	30200073          	mret
 624:	0000                	unimp

00000626 <__neorv32_rte_puth>:
static void __neorv32_rte_puth(uint32_t num) {
 626:	7179                	add	sp,sp,-48
  const char hex[] = "0123456789ABCDEF";
 628:	6585                	lui	a1,0x1
static void __neorv32_rte_puth(uint32_t num) {
 62a:	d226                	sw	s1,36(sp)
  const char hex[] = "0123456789ABCDEF";
 62c:	4645                	li	a2,17
static void __neorv32_rte_puth(uint32_t num) {
 62e:	84aa                	mv	s1,a0
  const char hex[] = "0123456789ABCDEF";
 630:	01858593          	add	a1,a1,24 # 1018 <__fini_array_end+0x28c>
 634:	0068                	add	a0,sp,12
static void __neorv32_rte_puth(uint32_t num) {
 636:	d606                	sw	ra,44(sp)
 638:	d422                	sw	s0,40(sp)
 63a:	d04a                	sw	s2,32(sp)
  const char hex[] = "0123456789ABCDEF";
 63c:	2355                	jal	be0 <memcpy>
  if (neorv32_uart0_available() != 0) { // cannot output anything if UART0 is not implemented
 63e:	fff50537          	lui	a0,0xfff50
 642:	2c65                	jal	8fa <neorv32_uart_available>
 644:	c91d                	beqz	a0,67a <__neorv32_rte_puth+0x54>
    neorv32_uart_putc(NEORV32_UART0, '0');
 646:	03000593          	li	a1,48
 64a:	fff50537          	lui	a0,0xfff50
 64e:	2615                	jal	972 <neorv32_uart_putc>
    neorv32_uart_putc(NEORV32_UART0, 'x');
 650:	07800593          	li	a1,120
 654:	fff50537          	lui	a0,0xfff50
 658:	2e29                	jal	972 <neorv32_uart_putc>
 65a:	4471                	li	s0,28
    for (i=0; i<8; i++) {
 65c:	5971                	li	s2,-4
      neorv32_uart_putc(NEORV32_UART0, hex[(num >> (28 - 4*i)) & 0xFu]);
 65e:	0084d7b3          	srl	a5,s1,s0
 662:	8bbd                	and	a5,a5,15
 664:	02078793          	add	a5,a5,32 # fffc0020 <__crt0_stack_top+0x7ffbc020>
 668:	978a                	add	a5,a5,sp
 66a:	fec7c583          	lbu	a1,-20(a5)
 66e:	fff50537          	lui	a0,0xfff50
    for (i=0; i<8; i++) {
 672:	1471                	add	s0,s0,-4
      neorv32_uart_putc(NEORV32_UART0, hex[(num >> (28 - 4*i)) & 0xFu]);
 674:	2cfd                	jal	972 <neorv32_uart_putc>
    for (i=0; i<8; i++) {
 676:	ff2414e3          	bne	s0,s2,65e <__neorv32_rte_puth+0x38>
}
 67a:	50b2                	lw	ra,44(sp)
 67c:	5422                	lw	s0,40(sp)
 67e:	5492                	lw	s1,36(sp)
 680:	5902                	lw	s2,32(sp)
 682:	6145                	add	sp,sp,48
 684:	8082                	ret

00000686 <__neorv32_rte_puts>:
static void __neorv32_rte_puts(const char *s) {
 686:	1101                	add	sp,sp,-32
 688:	c62a                	sw	a0,12(sp)
  if (neorv32_uart0_available() != 0) { // cannot output anything if UART0 is not implemented
 68a:	fff50537          	lui	a0,0xfff50
static void __neorv32_rte_puts(const char *s) {
 68e:	ce06                	sw	ra,28(sp)
  if (neorv32_uart0_available() != 0) { // cannot output anything if UART0 is not implemented
 690:	24ad                	jal	8fa <neorv32_uart_available>
 692:	45b2                	lw	a1,12(sp)
 694:	c511                	beqz	a0,6a0 <__neorv32_rte_puts+0x1a>
}
 696:	40f2                	lw	ra,28(sp)
    neorv32_uart_puts(NEORV32_UART0, s);
 698:	fff50537          	lui	a0,0xfff50
}
 69c:	6105                	add	sp,sp,32
    neorv32_uart_puts(NEORV32_UART0, s);
 69e:	a4cd                	j	980 <neorv32_uart_puts>
}
 6a0:	40f2                	lw	ra,28(sp)
 6a2:	6105                	add	sp,sp,32
 6a4:	8082                	ret

000006a6 <__neorv32_rte_panic>:
  __neorv32_rte_puts(RTE_TERM_HL_ON "<NEORV32-RTE-PANIC> ");
 6a6:	6505                	lui	a0,0x1
static void __neorv32_rte_panic(void) {
 6a8:	1141                	add	sp,sp,-16
  __neorv32_rte_puts(RTE_TERM_HL_ON "<NEORV32-RTE-PANIC> ");
 6aa:	02c50513          	add	a0,a0,44 # 102c <__fini_array_end+0x2a0>
static void __neorv32_rte_panic(void) {
 6ae:	c606                	sw	ra,12(sp)
 6b0:	c422                	sw	s0,8(sp)
 6b2:	c226                	sw	s1,4(sp)
  __neorv32_rte_puts(RTE_TERM_HL_ON "<NEORV32-RTE-PANIC> ");
 6b4:	3fc9                	jal	686 <__neorv32_rte_puts>
 6b6:	f14027f3          	csrr	a5,mhartid
  if (neorv32_cpu_csr_read(CSR_MHARTID) & 1U) {
 6ba:	8b85                	and	a5,a5,1
 6bc:	cf85                	beqz	a5,6f4 <__neorv32_rte_panic+0x4e>
    __neorv32_rte_puts("[cpu1|");
 6be:	6505                	lui	a0,0x1
 6c0:	04850513          	add	a0,a0,72 # 1048 <__fini_array_end+0x2bc>
    __neorv32_rte_puts("[cpu0|");
 6c4:	37c9                	jal	686 <__neorv32_rte_puts>
 6c6:	300027f3          	csrr	a5,mstatus
  if (neorv32_cpu_csr_read(CSR_MSTATUS) & (3U << CSR_MSTATUS_MPP_L)) {
 6ca:	00b7d713          	srl	a4,a5,0xb
 6ce:	8b0d                	and	a4,a4,3
 6d0:	c715                	beqz	a4,6fc <__neorv32_rte_panic+0x56>
    __neorv32_rte_puts("M] "); // machine-mode
 6d2:	6505                	lui	a0,0x1
 6d4:	05850513          	add	a0,a0,88 # 1058 <__fini_array_end+0x2cc>
    __neorv32_rte_puts("U] "); // user-mode
 6d8:	377d                	jal	686 <__neorv32_rte_puts>
 6da:	34202473          	csrr	s0,mcause
  switch (cause) {
 6de:	47ad                	li	a5,11
 6e0:	0287e963          	bltu	a5,s0,712 <__neorv32_rte_panic+0x6c>
 6e4:	6735                	lui	a4,0xd
 6e6:	00241793          	sll	a5,s0,0x2
 6ea:	0bc70713          	add	a4,a4,188 # d0bc <ecg_meta+0x200>
 6ee:	97ba                	add	a5,a5,a4
 6f0:	439c                	lw	a5,0(a5)
 6f2:	8782                	jr	a5
    __neorv32_rte_puts("[cpu0|");
 6f4:	6505                	lui	a0,0x1
 6f6:	05050513          	add	a0,a0,80 # 1050 <__fini_array_end+0x2c4>
 6fa:	b7e9                	j	6c4 <__neorv32_rte_panic+0x1e>
    __neorv32_rte_puts("U] "); // user-mode
 6fc:	6505                	lui	a0,0x1
 6fe:	05c50513          	add	a0,a0,92 # 105c <__fini_array_end+0x2d0>
 702:	bfd9                	j	6d8 <__neorv32_rte_panic+0x32>
  switch (cause) {
 704:	6735                	lui	a4,0xd
 706:	078a                	sll	a5,a5,0x2
 708:	0ec70713          	add	a4,a4,236 # d0ec <ecg_meta+0x230>
 70c:	97ba                	add	a5,a5,a4
 70e:	439c                	lw	a5,0(a5)
 710:	8782                	jr	a5
 712:	800007b7          	lui	a5,0x80000
 716:	17f5                	add	a5,a5,-3 # 7ffffffd <__neorv32_rom_size+0x7ffefffd>
 718:	97a2                	add	a5,a5,s0
 71a:	4771                	li	a4,28
 71c:	fef774e3          	bgeu	a4,a5,704 <__neorv32_rte_panic+0x5e>
    default:                     __neorv32_rte_puts("Unknown trap cause "); __neorv32_rte_puth(cause); fatal = 1; break;
 720:	6505                	lui	a0,0x1
 722:	2b450513          	add	a0,a0,692 # 12b4 <__fini_array_end+0x528>
 726:	3785                	jal	686 <__neorv32_rte_puts>
 728:	8522                	mv	a0,s0
 72a:	3df5                	jal	626 <__neorv32_rte_puth>
 72c:	a029                	j	736 <__neorv32_rte_panic+0x90>
    case TRAP_CODE_I_ACCESS:     __neorv32_rte_puts("Instruction access fault"); fatal = 1; break;
 72e:	6505                	lui	a0,0x1
 730:	06050513          	add	a0,a0,96 # 1060 <__fini_array_end+0x2d4>
    case TRAP_CODE_I_MISALIGNED: __neorv32_rte_puts("Instruction address misaligned"); fatal = 1; break;
 734:	3f89                	jal	686 <__neorv32_rte_puts>
    case TRAP_CODE_I_ACCESS:     __neorv32_rte_puts("Instruction access fault"); fatal = 1; break;
 736:	4485                	li	s1,1
  __neorv32_rte_puts(" MEPC=");
 738:	6505                	lui	a0,0x1
 73a:	2c850513          	add	a0,a0,712 # 12c8 <__fini_array_end+0x53c>
 73e:	37a1                	jal	686 <__neorv32_rte_puts>
 740:	34102573          	csrr	a0,mepc
  __neorv32_rte_puth(neorv32_cpu_csr_read(CSR_MEPC));
 744:	35cd                	jal	626 <__neorv32_rte_puth>
  __neorv32_rte_puts(" MTVAL=");
 746:	6505                	lui	a0,0x1
 748:	2d050513          	add	a0,a0,720 # 12d0 <__fini_array_end+0x544>
 74c:	3f2d                	jal	686 <__neorv32_rte_puts>
 74e:	34302573          	csrr	a0,mtval
  __neorv32_rte_puth(neorv32_cpu_csr_read(CSR_MTVAL));
 752:	3dd1                	jal	626 <__neorv32_rte_puth>
  if (((int32_t)cause) < 0) { // is interrupt
 754:	00045b63          	bgez	s0,76a <__neorv32_rte_panic+0xc4>
    __neorv32_rte_puts(" Disabling IRQ source");
 758:	6505                	lui	a0,0x1
 75a:	2d850513          	add	a0,a0,728 # 12d8 <__fini_array_end+0x54c>
 75e:	3725                	jal	686 <__neorv32_rte_puts>
    neorv32_cpu_csr_clr(CSR_MIE, 1U << (cause & 0x1fU));
 760:	4785                	li	a5,1
 762:	008797b3          	sll	a5,a5,s0
 * @param[in] mask Bit mask (high-active) to clear bits (uint32_t).
 **************************************************************************/
static inline void __attribute__ ((always_inline)) neorv32_cpu_csr_clr(const int csr_id, uint32_t mask) {

  uint32_t csr_data = mask;
  asm volatile ("csrc %[id], %[src]" :  : [id] "i" (csr_id), [src] "r" (csr_data));
 766:	3047b073          	csrc	mie,a5
  if (fatal) {
 76a:	c881                	beqz	s1,77a <__neorv32_rte_panic_halt+0x6>
    __neorv32_rte_puts(" FATAL! Halting CPU </NEORV32-RTE-PANIC>" RTE_TERM_HL_OFF "\n");
 76c:	6505                	lui	a0,0x1
 76e:	2f050513          	add	a0,a0,752 # 12f0 <__fini_array_end+0x564>
 772:	3f11                	jal	686 <__neorv32_rte_puts>

00000774 <__neorv32_rte_panic_halt>:
    asm volatile (
 774:	10500073          	wfi
 778:	bff5                	j	774 <__neorv32_rte_panic_halt>
}
 77a:	4422                	lw	s0,8(sp)
 77c:	40b2                	lw	ra,12(sp)
 77e:	4492                	lw	s1,4(sp)
  __neorv32_rte_puts(" </NEORV32-RTE-PANIC>\n" RTE_TERM_HL_OFF);
 780:	6505                	lui	a0,0x1
 782:	32050513          	add	a0,a0,800 # 1320 <__fini_array_end+0x594>
}
 786:	0141                	add	sp,sp,16
  __neorv32_rte_puts(" </NEORV32-RTE-PANIC>\n" RTE_TERM_HL_OFF);
 788:	bdfd                	j	686 <__neorv32_rte_puts>
    case TRAP_CODE_I_ILLEGAL:    __neorv32_rte_puts("Illegal instruction"); break;
 78a:	6505                	lui	a0,0x1
 78c:	07c50513          	add	a0,a0,124 # 107c <__fini_array_end+0x2f0>
    case TRAP_CODE_BREAKPOINT:   __neorv32_rte_puts("Environment breakpoint"); break;
 790:	3ddd                	jal	686 <__neorv32_rte_puts>
  uint32_t fatal = 0;
 792:	4481                	li	s1,0
 794:	b755                	j	738 <__neorv32_rte_panic+0x92>
    case TRAP_CODE_I_MISALIGNED: __neorv32_rte_puts("Instruction address misaligned"); fatal = 1; break;
 796:	6505                	lui	a0,0x1
 798:	09050513          	add	a0,a0,144 # 1090 <__fini_array_end+0x304>
 79c:	bf61                	j	734 <__neorv32_rte_panic+0x8e>
    case TRAP_CODE_BREAKPOINT:   __neorv32_rte_puts("Environment breakpoint"); break;
 79e:	6505                	lui	a0,0x1
 7a0:	0b050513          	add	a0,a0,176 # 10b0 <__fini_array_end+0x324>
 7a4:	b7f5                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_L_MISALIGNED: __neorv32_rte_puts("Load address misaligned"); break;
 7a6:	6505                	lui	a0,0x1
 7a8:	0c850513          	add	a0,a0,200 # 10c8 <__fini_array_end+0x33c>
 7ac:	b7d5                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_L_ACCESS:     __neorv32_rte_puts("Load access fault"); break;
 7ae:	6505                	lui	a0,0x1
 7b0:	0e050513          	add	a0,a0,224 # 10e0 <__fini_array_end+0x354>
 7b4:	bff1                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_S_MISALIGNED: __neorv32_rte_puts("Store address misaligned"); break;
 7b6:	6505                	lui	a0,0x1
 7b8:	0f450513          	add	a0,a0,244 # 10f4 <__fini_array_end+0x368>
 7bc:	bfd1                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_S_ACCESS:     __neorv32_rte_puts("Store access fault"); break;
 7be:	6505                	lui	a0,0x1
 7c0:	11050513          	add	a0,a0,272 # 1110 <__fini_array_end+0x384>
 7c4:	b7f1                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_UENV_CALL:    __neorv32_rte_puts("Environment call from U-mode"); break;
 7c6:	6505                	lui	a0,0x1
 7c8:	12450513          	add	a0,a0,292 # 1124 <__fini_array_end+0x398>
 7cc:	b7d1                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_MENV_CALL:    __neorv32_rte_puts("Environment call from M-mode"); break;
 7ce:	6505                	lui	a0,0x1
 7d0:	14450513          	add	a0,a0,324 # 1144 <__fini_array_end+0x3b8>
 7d4:	bf75                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_MSI:          __neorv32_rte_puts("Machine software IRQ"); break;
 7d6:	6505                	lui	a0,0x1
 7d8:	16450513          	add	a0,a0,356 # 1164 <__fini_array_end+0x3d8>
 7dc:	bf55                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_MTI:          __neorv32_rte_puts("Machine timer IRQ"); break;
 7de:	6505                	lui	a0,0x1
 7e0:	17c50513          	add	a0,a0,380 # 117c <__fini_array_end+0x3f0>
 7e4:	b775                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_MEI:          __neorv32_rte_puts("Machine external IRQ"); break;
 7e6:	6505                	lui	a0,0x1
 7e8:	19050513          	add	a0,a0,400 # 1190 <__fini_array_end+0x404>
 7ec:	b755                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_FIRQ_0:       __neorv32_rte_puts("FIRQ-0 (reserved)"); break;
 7ee:	6505                	lui	a0,0x1
 7f0:	1a850513          	add	a0,a0,424 # 11a8 <__fini_array_end+0x41c>
 7f4:	bf71                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_FIRQ_1:       __neorv32_rte_puts("FIRQ-1 (CFS)"); break;
 7f6:	6505                	lui	a0,0x1
 7f8:	1bc50513          	add	a0,a0,444 # 11bc <__fini_array_end+0x430>
 7fc:	bf51                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_FIRQ_2:       __neorv32_rte_puts("FIRQ-2 (UART0)"); break;
 7fe:	6505                	lui	a0,0x1
 800:	1cc50513          	add	a0,a0,460 # 11cc <__fini_array_end+0x440>
 804:	b771                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_FIRQ_3:       __neorv32_rte_puts("FIRQ-3 (UART1)"); break;
 806:	6505                	lui	a0,0x1
 808:	1dc50513          	add	a0,a0,476 # 11dc <__fini_array_end+0x450>
 80c:	b751                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_FIRQ_4:       __neorv32_rte_puts("FIRQ-4 (TWD)"); break;
 80e:	6505                	lui	a0,0x1
 810:	1ec50513          	add	a0,a0,492 # 11ec <__fini_array_end+0x460>
 814:	bfb5                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_FIRQ_5:       __neorv32_rte_puts("FIRQ-5 (TRACEBUF)"); break;
 816:	6505                	lui	a0,0x1
 818:	1fc50513          	add	a0,a0,508 # 11fc <__fini_array_end+0x470>
 81c:	bf95                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_FIRQ_6:       __neorv32_rte_puts("FIRQ-6 (SPI)"); break;
 81e:	6505                	lui	a0,0x1
 820:	21050513          	add	a0,a0,528 # 1210 <__fini_array_end+0x484>
 824:	b7b5                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_FIRQ_7:       __neorv32_rte_puts("FIRQ-7 (TWI)"); break;
 826:	6505                	lui	a0,0x1
 828:	22050513          	add	a0,a0,544 # 1220 <__fini_array_end+0x494>
 82c:	b795                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_FIRQ_8:       __neorv32_rte_puts("FIRQ-8 (GPIO)"); break;
 82e:	6505                	lui	a0,0x1
 830:	23050513          	add	a0,a0,560 # 1230 <__fini_array_end+0x4a4>
 834:	bfb1                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_FIRQ_9:       __neorv32_rte_puts("FIRQ-9 (NEOLED)"); break;
 836:	6505                	lui	a0,0x1
 838:	24050513          	add	a0,a0,576 # 1240 <__fini_array_end+0x4b4>
 83c:	bf91                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_FIRQ_10:      __neorv32_rte_puts("FIRQ-10 (DMA)"); break;
 83e:	6505                	lui	a0,0x1
 840:	25050513          	add	a0,a0,592 # 1250 <__fini_array_end+0x4c4>
 844:	b7b1                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_FIRQ_11:      __neorv32_rte_puts("FIRQ-11 (SDI)"); break;
 846:	6505                	lui	a0,0x1
 848:	26050513          	add	a0,a0,608 # 1260 <__fini_array_end+0x4d4>
 84c:	b791                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_FIRQ_12:      __neorv32_rte_puts("FIRQ-12 (GPTMR)"); break;
 84e:	6505                	lui	a0,0x1
 850:	27050513          	add	a0,a0,624 # 1270 <__fini_array_end+0x4e4>
 854:	bf35                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_FIRQ_13:      __neorv32_rte_puts("FIRQ-13 (ONEWIRE)"); break;
 856:	6505                	lui	a0,0x1
 858:	28050513          	add	a0,a0,640 # 1280 <__fini_array_end+0x4f4>
 85c:	bf15                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_FIRQ_14:      __neorv32_rte_puts("FIRQ-14 (SLINK)"); break;
 85e:	6505                	lui	a0,0x1
 860:	29450513          	add	a0,a0,660 # 1294 <__fini_array_end+0x508>
 864:	b735                	j	790 <__neorv32_rte_panic_halt+0x1c>
    case TRAP_CODE_FIRQ_15:      __neorv32_rte_puts("FIRQ-15 (TRNG)"); break;
 866:	6505                	lui	a0,0x1
 868:	2a450513          	add	a0,a0,676 # 12a4 <__fini_array_end+0x518>
 86c:	b715                	j	790 <__neorv32_rte_panic_halt+0x1c>

0000086e <neorv32_rte_setup>:
  asm volatile ("csrw %[id], %[src]" :  : [id] "i" (csr_id), [src] "r" (csr_data));
 86e:	6789                	lui	a5,0x2
 870:	80078793          	add	a5,a5,-2048 # 1800 <ecg_samples+0x4c4>
 874:	30079073          	csrw	mstatus,a5
 878:	4781                	li	a5,0
 87a:	30479073          	csrw	mie,a5
  asm volatile ("csrr %[dst], %[id]" : [dst] "=r" (csr_data) : [id] "i" (csr_id));
 87e:	f14027f3          	csrr	a5,mhartid

  // disable all IRQ channels
  neorv32_cpu_csr_write(CSR_MIE, 0);

  // install debug handler for all trap sources (executed only on core 0)
  if (neorv32_cpu_csr_read(CSR_MHARTID) == 0) {
 882:	e78d                	bnez	a5,8ac <neorv32_rte_setup+0x3e>
    for (i=0; i<32; i++) {
      __neorv32_rte_vector_lut[0][i] = (uint32_t)(&__neorv32_rte_panic);
 884:	80000637          	lui	a2,0x80000
 888:	6a600693          	li	a3,1702
 88c:	00460613          	add	a2,a2,4 # 80000004 <__neorv32_rte_vector_lut>
    for (i=0; i<32; i++) {
 890:	02000593          	li	a1,32
      __neorv32_rte_vector_lut[0][i] = (uint32_t)(&__neorv32_rte_panic);
 894:	00279713          	sll	a4,a5,0x2
 898:	9732                	add	a4,a4,a2
 89a:	c314                	sw	a3,0(a4)
      __neorv32_rte_vector_lut[1][i] = (uint32_t)(&__neorv32_rte_panic);
 89c:	02078713          	add	a4,a5,32
 8a0:	070a                	sll	a4,a4,0x2
 8a2:	9732                	add	a4,a4,a2
 8a4:	c314                	sw	a3,0(a4)
    for (i=0; i<32; i++) {
 8a6:	0785                	add	a5,a5,1
 8a8:	feb796e3          	bne	a5,a1,894 <neorv32_rte_setup+0x26>
    }
  }
  asm volatile ("fence"); // flush vector table to main memory
 8ac:	0ff0000f          	fence

  // configure trap handler base address (direct mode)
  neorv32_cpu_csr_write(CSR_MTVEC, (uint32_t)(&__neorv32_rte_core) & 0xfffffffcU);
 8b0:	55400793          	li	a5,1364
 8b4:	9bf1                	and	a5,a5,-4
  asm volatile ("csrw %[id], %[src]" :  : [id] "i" (csr_id), [src] "r" (csr_data));
 8b6:	30579073          	csrw	mtvec,a5
}
 8ba:	8082                	ret

000008bc <neorv32_slink_available>:
 * Check if stream link interface was synthesized.
 * @return Zero if SLINK was not synthesized, non-zero if SLINK is available.
 **************************************************************************/
int neorv32_slink_available(void) {

  return (int)(NEORV32_SYSINFO->SOC & (1U << SYSINFO_SOC_IO_SLINK));
 8bc:	7781                	lui	a5,0xfffe0
 8be:	4788                	lw	a0,8(a5)
}
 8c0:	200007b7          	lui	a5,0x20000
 8c4:	8d7d                	and	a0,a0,a5
 8c6:	8082                	ret

000008c8 <neorv32_slink_setup>:
                        (1U << SLINK_CTRL_IRQ_RX_FULL)   |
                        (1U << SLINK_CTRL_IRQ_TX_EMPTY)  |
                        (1U << SLINK_CTRL_IRQ_TX_NFULL);

  uint32_t tmp = (uint32_t)(1U << SLINK_CTRL_EN);
  NEORV32_SLINK->CTRL = tmp | (irq_mask & mask);
 8c8:	000f0737          	lui	a4,0xf0
  NEORV32_SLINK->CTRL = 0; // reset and disable
 8cc:	ffec07b7          	lui	a5,0xffec0
  NEORV32_SLINK->CTRL = tmp | (irq_mask & mask);
 8d0:	8d79                	and	a0,a0,a4
  NEORV32_SLINK->CTRL = 0; // reset and disable
 8d2:	0007a023          	sw	zero,0(a5) # ffec0000 <__crt0_stack_top+0x7febc000>
  NEORV32_SLINK->CTRL = tmp | (irq_mask & mask);
 8d6:	00156513          	or	a0,a0,1
 8da:	c388                	sw	a0,0(a5)
}
 8dc:	8082                	ret

000008de <neorv32_slink_rx_empty>:
 * Check if RX FIFO is empty.
 * @return Zero if RX FIFO is not empty, non-zero if RX FIFO is empty.
 **************************************************************************/
int neorv32_slink_rx_empty(void) {

  return (int)(NEORV32_SLINK->CTRL & (1U << SLINK_CTRL_RX_EMPTY));
 8de:	ffec07b7          	lui	a5,0xffec0
 8e2:	4388                	lw	a0,0(a5)
}
 8e4:	10057513          	and	a0,a0,256
 8e8:	8082                	ret

000008ea <neorv32_slink_tx_full>:
 * Check if TX FIFO is full.
 * @return Zero if TX FIFO is not full, non-zero if TX FIFO is full.
 **************************************************************************/
int neorv32_slink_tx_full(void) {

  return (int)(NEORV32_SLINK->CTRL & (1U << SLINK_CTRL_TX_FULL));
 8ea:	ffec07b7          	lui	a5,0xffec0
 8ee:	4388                	lw	a0,0(a5)
 8f0:	6785                	lui	a5,0x1
 8f2:	80078793          	add	a5,a5,-2048 # 800 <__neorv32_rte_panic_halt+0x8c>
}
 8f6:	8d7d                	and	a0,a0,a5
 8f8:	8082                	ret

000008fa <neorv32_uart_available>:
 * @param[in,out] Hardware handle to UART register struct, #neorv32_uart_t.
 * @return 0 if UART0/1 was not synthesized, non-zero if UART0/1 is available.
 **************************************************************************/
int neorv32_uart_available(neorv32_uart_t *UARTx) {

  if (UARTx == NEORV32_UART0) {
 8fa:	fff50737          	lui	a4,0xfff50
int neorv32_uart_available(neorv32_uart_t *UARTx) {
 8fe:	87aa                	mv	a5,a0
  if (UARTx == NEORV32_UART0) {
 900:	00e51863          	bne	a0,a4,910 <neorv32_uart_available+0x16>
    return (int)(NEORV32_SYSINFO->SOC & (1 << SYSINFO_SOC_IO_UART0));
 904:	7781                	lui	a5,0xfffe0
 906:	4788                	lw	a0,8(a5)
 908:	000207b7          	lui	a5,0x20
  }
  else if (UARTx == NEORV32_UART1) {
    return (int)(NEORV32_SYSINFO->SOC & (1 << SYSINFO_SOC_IO_UART1));
 90c:	8d7d                	and	a0,a0,a5
  }
  else {
    return 0;
  }
}
 90e:	8082                	ret
  else if (UARTx == NEORV32_UART1) {
 910:	fff60737          	lui	a4,0xfff60
    return 0;
 914:	4501                	li	a0,0
  else if (UARTx == NEORV32_UART1) {
 916:	fee79ce3          	bne	a5,a4,90e <neorv32_uart_available+0x14>
    return (int)(NEORV32_SYSINFO->SOC & (1 << SYSINFO_SOC_IO_UART1));
 91a:	7781                	lui	a5,0xfffe0
 91c:	4788                	lw	a0,8(a5)
 91e:	020007b7          	lui	a5,0x2000
 922:	b7ed                	j	90c <neorv32_uart_available+0x12>

00000924 <neorv32_uart_setup>:

  uint32_t prsc_sel = 0;
  uint32_t baud_div = 0;

  // reset
  UARTx->CTRL = 0;
 924:	00052023          	sw	zero,0(a0)
 928:	7781                	lui	a5,0xfffe0
 92a:	439c                	lw	a5,0(a5)

  // raw clock prescaler
  uint32_t clock = neorv32_sysinfo_get_clk(); // system clock in Hz
#ifndef MAKE_BOOTLOADER // use div instructions / library functions
  baud_div = clock / (2*baudrate);
 92c:	0586                	sll	a1,a1,0x1
  uint32_t prsc_sel = 0;
 92e:	4701                	li	a4,0
  baud_div = clock / (2*baudrate);
 930:	02b7d7b3          	divu	a5,a5,a1
    baud_div++;
  }
#endif

  // find baud prescaler (10-bit wide))
  while (baud_div >= 0x400U) {
 934:	3ff00593          	li	a1,1023
 938:	02f5e463          	bltu	a1,a5,960 <neorv32_uart_setup+0x3c>
  }

  uint32_t tmp = 0;
  tmp |= (uint32_t)(1              & 1U)     << UART_CTRL_EN;
  tmp |= (uint32_t)(prsc_sel       & 7U)     << UART_CTRL_PRSC_LSB;
  tmp |= (uint32_t)((baud_div - 1) & 0x3ffU) << UART_CTRL_BAUD_LSB;
 93c:	17fd                	add	a5,a5,-1 # fffdffff <__crt0_stack_top+0x7ffdbfff>
 93e:	66c1                	lui	a3,0x10
 940:	fc068693          	add	a3,a3,-64 # ffc0 <__crt0_copy_data_src_begin+0x2d5c>
 944:	079a                	sll	a5,a5,0x6
 946:	8ff5                	and	a5,a5,a3
  tmp |= (uint32_t)(irq_mask       & (0xfU   << UART_CTRL_IRQ_RX_NEMPTY));
 948:	00f006b7          	lui	a3,0xf00
 94c:	8e75                	and	a2,a2,a3
  tmp |= (uint32_t)(prsc_sel       & 7U)     << UART_CTRL_PRSC_LSB;
 94e:	070e                	sll	a4,a4,0x3
  tmp |= (uint32_t)(irq_mask       & (0xfU   << UART_CTRL_IRQ_RX_NEMPTY));
 950:	8fd1                	or	a5,a5,a2
  tmp |= (uint32_t)(prsc_sel       & 7U)     << UART_CTRL_PRSC_LSB;
 952:	03877713          	and	a4,a4,56
  tmp |= (uint32_t)(irq_mask       & (0xfU   << UART_CTRL_IRQ_RX_NEMPTY));
 956:	8fd9                	or	a5,a5,a4
 958:	0017e793          	or	a5,a5,1
  if (((uint32_t)UARTx) == NEORV32_UART1_BASE) {
    tmp |= 1U << UART_CTRL_SIM_MODE;
  }
#endif

  UARTx->CTRL = tmp;
 95c:	c11c                	sw	a5,0(a0)
}
 95e:	8082                	ret
    if ((prsc_sel == 2) || (prsc_sel == 4))
 960:	ffe70693          	add	a3,a4,-2 # fff5fffe <__crt0_stack_top+0x7ff5bffe>
 964:	9af5                	and	a3,a3,-3
 966:	e681                	bnez	a3,96e <neorv32_uart_setup+0x4a>
      baud_div >>= 3;
 968:	838d                	srl	a5,a5,0x3
    prsc_sel++;
 96a:	0705                	add	a4,a4,1
 96c:	b7f1                	j	938 <neorv32_uart_setup+0x14>
      baud_div >>= 1;
 96e:	8385                	srl	a5,a5,0x1
 970:	bfed                	j	96a <neorv32_uart_setup+0x46>

00000972 <neorv32_uart_putc>:

#ifdef UART_SEMIHOSTING
  (void)UARTx;
  neorv32_semihosting_putc(c);
#else
  while ((UARTx->CTRL & (1<<UART_CTRL_TX_NFULL)) == 0); // wait for free space in TX FIFO
 972:	411c                	lw	a5,0(a0)
 974:	00c79713          	sll	a4,a5,0xc
 978:	fe075de3          	bgez	a4,972 <neorv32_uart_putc>
void neorv32_uart_tx_put(neorv32_uart_t *UARTx, char c) {

#ifdef UART_SEMIHOSTING
  neorv32_semihosting_putc(c);
#else
  UARTx->DATA = (uint32_t)c << UART_DATA_RTX_LSB;
 97c:	c14c                	sw	a1,4(a0)
}
 97e:	8082                	ret

00000980 <neorv32_uart_puts>:
 * @note No trailing line break is added; use #neorv32_uart_println if you need one (e.g. when composing a single line from several calls).
 * @warning "\\n" line breaks are automatically converted to "\\r\\n".
 * @param[in,out] UARTx Hardware handle to UART register struct, #neorv32_uart_t.
 * @param[in] s Pointer to string.
 **************************************************************************/
void neorv32_uart_puts(neorv32_uart_t *UARTx, const char *s) {
 980:	1101                	add	sp,sp,-32
 982:	cc22                	sw	s0,24(sp)
 984:	ca26                	sw	s1,20(sp)
 986:	c64e                	sw	s3,12(sp)
 988:	ce06                	sw	ra,28(sp)
 98a:	c84a                	sw	s2,16(sp)
 98c:	84aa                	mv	s1,a0
 98e:	842e                	mv	s0,a1
#ifdef UART_SEMIHOSTING
  neorv32_semihosting_puts(s);
#else
  char c = 0;
  while ((c = *s++)) {
    if (c == '\n') {
 990:	49a9                	li	s3,10
  while ((c = *s++)) {
 992:	00044903          	lbu	s2,0(s0)
 996:	0405                	add	s0,s0,1
 998:	00091963          	bnez	s2,9aa <neorv32_uart_puts+0x2a>
      neorv32_uart_putc(UARTx, '\r');
    }
    neorv32_uart_putc(UARTx, c);
  }
#endif
}
 99c:	40f2                	lw	ra,28(sp)
 99e:	4462                	lw	s0,24(sp)
 9a0:	44d2                	lw	s1,20(sp)
 9a2:	4942                	lw	s2,16(sp)
 9a4:	49b2                	lw	s3,12(sp)
 9a6:	6105                	add	sp,sp,32
 9a8:	8082                	ret
    if (c == '\n') {
 9aa:	01391563          	bne	s2,s3,9b4 <neorv32_uart_puts+0x34>
      neorv32_uart_putc(UARTx, '\r');
 9ae:	45b5                	li	a1,13
 9b0:	8526                	mv	a0,s1
 9b2:	37c1                	jal	972 <neorv32_uart_putc>
    neorv32_uart_putc(UARTx, c);
 9b4:	85ca                	mv	a1,s2
 9b6:	8526                	mv	a0,s1
 9b8:	3f6d                	jal	972 <neorv32_uart_putc>
 9ba:	bfe1                	j	992 <neorv32_uart_puts+0x12>

000009bc <neorv32_uart_vprintf>:
 * @note This function is blocking.
 * @param[in,out] UARTx Hardware handle to UART register struct, #neorv32_uart_t.
 * @param[in] format Pointer to format string.
 * @param[in] args A value identifying a variable arguments list.
 **************************************************************************/
void neorv32_uart_vprintf(neorv32_uart_t *UARTx, const char *format, va_list args) {
 9bc:	7159                	add	sp,sp,-112
 9be:	d4a2                	sw	s0,104(sp)
 9c0:	d2a6                	sw	s1,100(sp)
 9c2:	d0ca                	sw	s2,96(sp)
 9c4:	cece                	sw	s3,92(sp)
 9c6:	84aa                	mv	s1,a0
 9c8:	892e                	mv	s2,a1
 9ca:	8432                	mv	s0,a2
  int32_t n = 0;
  unsigned int i = 0;

  // prevent uninitialized stack bytes
  for (i=0; i<sizeof(string_buf); i++) {
    string_buf[i] = 0;
 9cc:	4581                	li	a1,0
 9ce:	02400613          	li	a2,36
 9d2:	0068                	add	a0,sp,12
  }

  while ((c = *format++)) {
    if (c == '%') {
      c = tolower((unsigned char)(*format++));
 9d4:	69b5                	lui	s3,0xd
void neorv32_uart_vprintf(neorv32_uart_t *UARTx, const char *format, va_list args) {
 9d6:	ccd2                	sw	s4,88(sp)
 9d8:	cad6                	sw	s5,84(sp)
 9da:	c6de                	sw	s7,76(sp)
 9dc:	c4e2                	sw	s8,72(sp)
 9de:	c2e6                	sw	s9,68(sp)
 9e0:	c0ea                	sw	s10,64(sp)
 9e2:	d686                	sw	ra,108(sp)
 9e4:	c8da                	sw	s6,80(sp)
 9e6:	de6e                	sw	s11,60(sp)
    if (c == '%') {
 9e8:	02500b93          	li	s7,37
    string_buf[i] = 0;
 9ec:	22b1                	jal	b38 <memset>
          neorv32_uart_putc(UARTx, c);
          break;
      }
    }
    else {
      if (c == '\n') {
 9ee:	4c29                	li	s8,10
      c = tolower((unsigned char)(*format++));
 9f0:	16198993          	add	s3,s3,353 # d161 <_ctype_+0x1>
 9f4:	4c85                	li	s9,1
      switch (c) {
 9f6:	07000a13          	li	s4,112
 9fa:	07500d13          	li	s10,117
 9fe:	06300a93          	li	s5,99
  while ((c = *format++)) {
 a02:	00094d83          	lbu	s11,0(s2)
 a06:	020d9163          	bnez	s11,a28 <neorv32_uart_vprintf+0x6c>
        neorv32_uart_putc(UARTx, '\r');
      }
      neorv32_uart_putc(UARTx, c);
    }
  }
}
 a0a:	50b6                	lw	ra,108(sp)
 a0c:	5426                	lw	s0,104(sp)
 a0e:	5496                	lw	s1,100(sp)
 a10:	5906                	lw	s2,96(sp)
 a12:	49f6                	lw	s3,92(sp)
 a14:	4a66                	lw	s4,88(sp)
 a16:	4ad6                	lw	s5,84(sp)
 a18:	4b46                	lw	s6,80(sp)
 a1a:	4bb6                	lw	s7,76(sp)
 a1c:	4c26                	lw	s8,72(sp)
 a1e:	4c96                	lw	s9,68(sp)
 a20:	4d06                	lw	s10,64(sp)
 a22:	5df2                	lw	s11,60(sp)
 a24:	6165                	add	sp,sp,112
 a26:	8082                	ret
    if (c == '%') {
 a28:	0f7d9163          	bne	s11,s7,b0a <neorv32_uart_vprintf+0x14e>
      c = tolower((unsigned char)(*format++));
 a2c:	00290b13          	add	s6,s2,2
 a30:	00194903          	lbu	s2,1(s2)
 a34:	013907b3          	add	a5,s2,s3
 a38:	0007c783          	lbu	a5,0(a5)
 a3c:	8b8d                	and	a5,a5,3
 a3e:	01979463          	bne	a5,s9,a46 <neorv32_uart_vprintf+0x8a>
 a42:	02090913          	add	s2,s2,32
      switch (c) {
 a46:	0ff97793          	zext.b	a5,s2
 a4a:	09478e63          	beq	a5,s4,ae6 <neorv32_uart_vprintf+0x12a>
 a4e:	04fa4e63          	blt	s4,a5,aaa <neorv32_uart_vprintf+0xee>
 a52:	07578c63          	beq	a5,s5,aca <neorv32_uart_vprintf+0x10e>
 a56:	02fac163          	blt	s5,a5,a78 <neorv32_uart_vprintf+0xbc>
 a5a:	02500713          	li	a4,37
          neorv32_uart_putc(UARTx, c);
 a5e:	02500593          	li	a1,37
      switch (c) {
 a62:	00e78863          	beq	a5,a4,a72 <neorv32_uart_vprintf+0xb6>
          neorv32_uart_putc(UARTx, '%');
 a66:	02500593          	li	a1,37
 a6a:	8526                	mv	a0,s1
 a6c:	3719                	jal	972 <neorv32_uart_putc>
          neorv32_uart_putc(UARTx, c);
 a6e:	0ff97593          	zext.b	a1,s2
      neorv32_uart_putc(UARTx, c);
 a72:	8526                	mv	a0,s1
 a74:	3dfd                	jal	972 <neorv32_uart_putc>
 a76:	a08d                	j	ad8 <neorv32_uart_vprintf+0x11c>
      switch (c) {
 a78:	06400713          	li	a4,100
 a7c:	00e78663          	beq	a5,a4,a88 <neorv32_uart_vprintf+0xcc>
 a80:	06900713          	li	a4,105
 a84:	fee791e3          	bne	a5,a4,a66 <neorv32_uart_vprintf+0xaa>
          n = (int32_t)va_arg(args, int32_t);
 a88:	00440913          	add	s2,s0,4
 a8c:	4000                	lw	s0,0(s0)
          if (n < 0) {
 a8e:	00045863          	bgez	s0,a9e <neorv32_uart_vprintf+0xe2>
            neorv32_uart_putc(UARTx, '-');
 a92:	02d00593          	li	a1,45
 a96:	8526                	mv	a0,s1
            n = -n;
 a98:	40800433          	neg	s0,s0
            neorv32_uart_putc(UARTx, '-');
 a9c:	3dd9                	jal	972 <neorv32_uart_putc>
          neorv32_aux_itoa(string_buf, (uint32_t)n, 10);
 a9e:	4629                	li	a2,10
 aa0:	85a2                	mv	a1,s0
          neorv32_aux_itoa(string_buf, va_arg(args, uint32_t), 10);
 aa2:	0068                	add	a0,sp,12
 aa4:	3c11                	jal	4b8 <neorv32_aux_itoa>
          neorv32_uart_puts(UARTx, string_buf);
 aa6:	006c                	add	a1,sp,12
 aa8:	a831                	j	ac4 <neorv32_uart_vprintf+0x108>
      switch (c) {
 aaa:	03a78963          	beq	a5,s10,adc <neorv32_uart_vprintf+0x120>
 aae:	07800713          	li	a4,120
 ab2:	02e78a63          	beq	a5,a4,ae6 <neorv32_uart_vprintf+0x12a>
 ab6:	07300713          	li	a4,115
 aba:	fae796e3          	bne	a5,a4,a66 <neorv32_uart_vprintf+0xaa>
          neorv32_uart_puts(UARTx, va_arg(args, char*));
 abe:	400c                	lw	a1,0(s0)
 ac0:	00440913          	add	s2,s0,4
          neorv32_uart_puts(UARTx, string_buf);
 ac4:	8526                	mv	a0,s1
 ac6:	3d6d                	jal	980 <neorv32_uart_puts>
          break;
 ac8:	a039                	j	ad6 <neorv32_uart_vprintf+0x11a>
          neorv32_uart_putc(UARTx, (char)va_arg(args, int));
 aca:	00044583          	lbu	a1,0(s0)
 ace:	8526                	mv	a0,s1
 ad0:	00440913          	add	s2,s0,4
 ad4:	3d79                	jal	972 <neorv32_uart_putc>
 ad6:	844a                	mv	s0,s2
          neorv32_uart_puts(UARTx, va_arg(args, char*));
 ad8:	895a                	mv	s2,s6
 ada:	b725                	j	a02 <neorv32_uart_vprintf+0x46>
          neorv32_aux_itoa(string_buf, va_arg(args, uint32_t), 10);
 adc:	400c                	lw	a1,0(s0)
 ade:	00440913          	add	s2,s0,4
 ae2:	4629                	li	a2,10
 ae4:	bf7d                	j	aa2 <neorv32_uart_vprintf+0xe6>
          neorv32_aux_itoa(string_buf, va_arg(args, uint32_t), 16);
 ae6:	400c                	lw	a1,0(s0)
 ae8:	4641                	li	a2,16
 aea:	0068                	add	a0,sp,12
 aec:	9cdff0ef          	jal	4b8 <neorv32_aux_itoa>
          i = 8 - strlen(string_buf);
 af0:	0068                	add	a0,sp,12
          neorv32_aux_itoa(string_buf, va_arg(args, uint32_t), 16);
 af2:	00440913          	add	s2,s0,4
          i = 8 - strlen(string_buf);
 af6:	2c05                	jal	d26 <strlen>
 af8:	4421                	li	s0,8
 afa:	8c09                	sub	s0,s0,a0
          while (i--) { // add leading zeros
 afc:	d44d                	beqz	s0,aa6 <neorv32_uart_vprintf+0xea>
            neorv32_uart_putc(UARTx, '0');
 afe:	03000593          	li	a1,48
 b02:	8526                	mv	a0,s1
 b04:	35bd                	jal	972 <neorv32_uart_putc>
 b06:	147d                	add	s0,s0,-1
 b08:	bfd5                	j	afc <neorv32_uart_vprintf+0x140>
      if (c == '\n') {
 b0a:	018d9563          	bne	s11,s8,b14 <neorv32_uart_vprintf+0x158>
        neorv32_uart_putc(UARTx, '\r');
 b0e:	45b5                	li	a1,13
 b10:	8526                	mv	a0,s1
 b12:	3585                	jal	972 <neorv32_uart_putc>
  while ((c = *format++)) {
 b14:	00190b13          	add	s6,s2,1
      neorv32_uart_putc(UARTx, c);
 b18:	85ee                	mv	a1,s11
 b1a:	bfa1                	j	a72 <neorv32_uart_vprintf+0xb6>

00000b1c <neorv32_uart_printf>:
 * @warning: This functions only provides a minimal subset of the 'printf' formatting features!
 * @note This function is blocking.
 * @param[in,out] UARTx Hardware handle to UART register struct, #neorv32_uart_t.
 * @param[in] format Pointer to format string. See neorv32_uart_vprintf.
 **************************************************************************/
void neorv32_uart_printf(neorv32_uart_t *UARTx, const char *format, ...) {
 b1c:	7139                	add	sp,sp,-64
 b1e:	d432                	sw	a2,40(sp)

  va_list args;
  va_start(args, format);
 b20:	1030                	add	a2,sp,40
void neorv32_uart_printf(neorv32_uart_t *UARTx, const char *format, ...) {
 b22:	ce06                	sw	ra,28(sp)
 b24:	d636                	sw	a3,44(sp)
 b26:	d83a                	sw	a4,48(sp)
 b28:	da3e                	sw	a5,52(sp)
 b2a:	dc42                	sw	a6,56(sp)
 b2c:	de46                	sw	a7,60(sp)
  va_start(args, format);
 b2e:	c632                	sw	a2,12(sp)
  neorv32_uart_vprintf(UARTx, format, args);
 b30:	3571                	jal	9bc <neorv32_uart_vprintf>
  va_end(args);
}
 b32:	40f2                	lw	ra,28(sp)
 b34:	6121                	add	sp,sp,64
 b36:	8082                	ret

00000b38 <memset>:
 b38:	433d                	li	t1,15
 b3a:	872a                	mv	a4,a0
 b3c:	02c37363          	bgeu	t1,a2,b62 <memset+0x2a>
 b40:	00f77793          	and	a5,a4,15
 b44:	efbd                	bnez	a5,bc2 <memset+0x8a>
 b46:	e5ad                	bnez	a1,bb0 <memset+0x78>
 b48:	ff067693          	and	a3,a2,-16
 b4c:	8a3d                	and	a2,a2,15
 b4e:	96ba                	add	a3,a3,a4
 b50:	c30c                	sw	a1,0(a4)
 b52:	c34c                	sw	a1,4(a4)
 b54:	c70c                	sw	a1,8(a4)
 b56:	c74c                	sw	a1,12(a4)
 b58:	0741                	add	a4,a4,16
 b5a:	fed76be3          	bltu	a4,a3,b50 <memset+0x18>
 b5e:	e211                	bnez	a2,b62 <memset+0x2a>
 b60:	8082                	ret
 b62:	40c306b3          	sub	a3,t1,a2
 b66:	068a                	sll	a3,a3,0x2
 b68:	00000297          	auipc	t0,0x0
 b6c:	9696                	add	a3,a3,t0
 b6e:	00a68067          	jr	10(a3) # f0000a <__neorv32_rom_size+0xef000a>
 b72:	00b70723          	sb	a1,14(a4)
 b76:	00b706a3          	sb	a1,13(a4)
 b7a:	00b70623          	sb	a1,12(a4)
 b7e:	00b705a3          	sb	a1,11(a4)
 b82:	00b70523          	sb	a1,10(a4)
 b86:	00b704a3          	sb	a1,9(a4)
 b8a:	00b70423          	sb	a1,8(a4)
 b8e:	00b703a3          	sb	a1,7(a4)
 b92:	00b70323          	sb	a1,6(a4)
 b96:	00b702a3          	sb	a1,5(a4)
 b9a:	00b70223          	sb	a1,4(a4)
 b9e:	00b701a3          	sb	a1,3(a4)
 ba2:	00b70123          	sb	a1,2(a4)
 ba6:	00b700a3          	sb	a1,1(a4)
 baa:	00b70023          	sb	a1,0(a4)
 bae:	8082                	ret
 bb0:	0ff5f593          	zext.b	a1,a1
 bb4:	00859693          	sll	a3,a1,0x8
 bb8:	8dd5                	or	a1,a1,a3
 bba:	01059693          	sll	a3,a1,0x10
 bbe:	8dd5                	or	a1,a1,a3
 bc0:	b761                	j	b48 <memset+0x10>
 bc2:	00279693          	sll	a3,a5,0x2
 bc6:	00000297          	auipc	t0,0x0
 bca:	9696                	add	a3,a3,t0
 bcc:	8286                	mv	t0,ra
 bce:	fa8680e7          	jalr	-88(a3)
 bd2:	8096                	mv	ra,t0
 bd4:	17c1                	add	a5,a5,-16
 bd6:	8f1d                	sub	a4,a4,a5
 bd8:	963e                	add	a2,a2,a5
 bda:	f8c374e3          	bgeu	t1,a2,b62 <memset+0x2a>
 bde:	b7a5                	j	b46 <memset+0xe>

00000be0 <memcpy>:
 be0:	00a5c7b3          	xor	a5,a1,a0
 be4:	8b8d                	and	a5,a5,3
 be6:	00c508b3          	add	a7,a0,a2
 bea:	e7b1                	bnez	a5,c36 <memcpy+0x56>
 bec:	478d                	li	a5,3
 bee:	04c7f463          	bgeu	a5,a2,c36 <memcpy+0x56>
 bf2:	00357793          	and	a5,a0,3
 bf6:	872a                	mv	a4,a0
 bf8:	ebb9                	bnez	a5,c4e <memcpy+0x6e>
 bfa:	ffc8f613          	and	a2,a7,-4
 bfe:	40e606b3          	sub	a3,a2,a4
 c02:	02000793          	li	a5,32
 c06:	06d7c863          	blt	a5,a3,c76 <memcpy+0x96>
 c0a:	86ae                	mv	a3,a1
 c0c:	87ba                	mv	a5,a4
 c0e:	02c77163          	bgeu	a4,a2,c30 <memcpy+0x50>
 c12:	0006a803          	lw	a6,0(a3)
 c16:	0791                	add	a5,a5,4
 c18:	0691                	add	a3,a3,4
 c1a:	ff07ae23          	sw	a6,-4(a5)
 c1e:	fec7eae3          	bltu	a5,a2,c12 <memcpy+0x32>
 c22:	fff60793          	add	a5,a2,-1
 c26:	8f99                	sub	a5,a5,a4
 c28:	9bf1                	and	a5,a5,-4
 c2a:	0791                	add	a5,a5,4
 c2c:	973e                	add	a4,a4,a5
 c2e:	95be                	add	a1,a1,a5
 c30:	01176663          	bltu	a4,a7,c3c <memcpy+0x5c>
 c34:	8082                	ret
 c36:	872a                	mv	a4,a0
 c38:	03157e63          	bgeu	a0,a7,c74 <memcpy+0x94>
 c3c:	0005c783          	lbu	a5,0(a1)
 c40:	0705                	add	a4,a4,1
 c42:	0585                	add	a1,a1,1
 c44:	fef70fa3          	sb	a5,-1(a4)
 c48:	fee89ae3          	bne	a7,a4,c3c <memcpy+0x5c>
 c4c:	8082                	ret
 c4e:	0005c683          	lbu	a3,0(a1)
 c52:	0705                	add	a4,a4,1
 c54:	00377793          	and	a5,a4,3
 c58:	fed70fa3          	sb	a3,-1(a4)
 c5c:	0585                	add	a1,a1,1
 c5e:	dfd1                	beqz	a5,bfa <memcpy+0x1a>
 c60:	0005c683          	lbu	a3,0(a1)
 c64:	0705                	add	a4,a4,1
 c66:	00377793          	and	a5,a4,3
 c6a:	fed70fa3          	sb	a3,-1(a4)
 c6e:	0585                	add	a1,a1,1
 c70:	fff9                	bnez	a5,c4e <memcpy+0x6e>
 c72:	b761                	j	bfa <memcpy+0x1a>
 c74:	8082                	ret
 c76:	1141                	add	sp,sp,-16
 c78:	c622                	sw	s0,12(sp)
 c7a:	02000413          	li	s0,32
 c7e:	0005a383          	lw	t2,0(a1)
 c82:	0045a283          	lw	t0,4(a1)
 c86:	0085af83          	lw	t6,8(a1)
 c8a:	00c5af03          	lw	t5,12(a1)
 c8e:	0105ae83          	lw	t4,16(a1)
 c92:	0145ae03          	lw	t3,20(a1)
 c96:	0185a303          	lw	t1,24(a1)
 c9a:	01c5a803          	lw	a6,28(a1)
 c9e:	5194                	lw	a3,32(a1)
 ca0:	02470713          	add	a4,a4,36
 ca4:	40e607b3          	sub	a5,a2,a4
 ca8:	fc772e23          	sw	t2,-36(a4)
 cac:	fe572023          	sw	t0,-32(a4)
 cb0:	fff72223          	sw	t6,-28(a4)
 cb4:	ffe72423          	sw	t5,-24(a4)
 cb8:	ffd72623          	sw	t4,-20(a4)
 cbc:	ffc72823          	sw	t3,-16(a4)
 cc0:	fe672a23          	sw	t1,-12(a4)
 cc4:	ff072c23          	sw	a6,-8(a4)
 cc8:	fed72e23          	sw	a3,-4(a4)
 ccc:	02458593          	add	a1,a1,36
 cd0:	faf447e3          	blt	s0,a5,c7e <memcpy+0x9e>
 cd4:	86ae                	mv	a3,a1
 cd6:	87ba                	mv	a5,a4
 cd8:	02c77163          	bgeu	a4,a2,cfa <memcpy+0x11a>
 cdc:	0006a803          	lw	a6,0(a3)
 ce0:	0791                	add	a5,a5,4
 ce2:	0691                	add	a3,a3,4
 ce4:	ff07ae23          	sw	a6,-4(a5)
 ce8:	fec7eae3          	bltu	a5,a2,cdc <memcpy+0xfc>
 cec:	fff60793          	add	a5,a2,-1
 cf0:	8f99                	sub	a5,a5,a4
 cf2:	9bf1                	and	a5,a5,-4
 cf4:	0791                	add	a5,a5,4
 cf6:	973e                	add	a4,a4,a5
 cf8:	95be                	add	a1,a1,a5
 cfa:	01176563          	bltu	a4,a7,d04 <memcpy+0x124>
 cfe:	4432                	lw	s0,12(sp)
 d00:	0141                	add	sp,sp,16
 d02:	8082                	ret
 d04:	0005c783          	lbu	a5,0(a1)
 d08:	0705                	add	a4,a4,1
 d0a:	0585                	add	a1,a1,1
 d0c:	fef70fa3          	sb	a5,-1(a4)
 d10:	fee887e3          	beq	a7,a4,cfe <memcpy+0x11e>
 d14:	0005c783          	lbu	a5,0(a1)
 d18:	0705                	add	a4,a4,1
 d1a:	0585                	add	a1,a1,1
 d1c:	fef70fa3          	sb	a5,-1(a4)
 d20:	fee892e3          	bne	a7,a4,d04 <memcpy+0x124>
 d24:	bfe9                	j	cfe <memcpy+0x11e>

00000d26 <strlen>:
 d26:	00357793          	and	a5,a0,3
 d2a:	872a                	mv	a4,a0
 d2c:	ef9d                	bnez	a5,d6a <strlen+0x44>
 d2e:	7f7f86b7          	lui	a3,0x7f7f8
 d32:	f7f68693          	add	a3,a3,-129 # 7f7f7f7f <__neorv32_rom_size+0x7f7e7f7f>
 d36:	55fd                	li	a1,-1
 d38:	4310                	lw	a2,0(a4)
 d3a:	0711                	add	a4,a4,4
 d3c:	00d677b3          	and	a5,a2,a3
 d40:	97b6                	add	a5,a5,a3
 d42:	8fd1                	or	a5,a5,a2
 d44:	8fd5                	or	a5,a5,a3
 d46:	feb789e3          	beq	a5,a1,d38 <strlen+0x12>
 d4a:	ffc74683          	lbu	a3,-4(a4)
 d4e:	40a707b3          	sub	a5,a4,a0
 d52:	ca8d                	beqz	a3,d84 <strlen+0x5e>
 d54:	ffd74683          	lbu	a3,-3(a4)
 d58:	c29d                	beqz	a3,d7e <strlen+0x58>
 d5a:	ffe74503          	lbu	a0,-2(a4)
 d5e:	00a03533          	snez	a0,a0
 d62:	953e                	add	a0,a0,a5
 d64:	1579                	add	a0,a0,-2
 d66:	8082                	ret
 d68:	d2f9                	beqz	a3,d2e <strlen+0x8>
 d6a:	00074783          	lbu	a5,0(a4)
 d6e:	0705                	add	a4,a4,1
 d70:	00377693          	and	a3,a4,3
 d74:	fbf5                	bnez	a5,d68 <strlen+0x42>
 d76:	8f09                	sub	a4,a4,a0
 d78:	fff70513          	add	a0,a4,-1
 d7c:	8082                	ret
 d7e:	ffd78513          	add	a0,a5,-3
 d82:	8082                	ret
 d84:	ffc78513          	add	a0,a5,-4
 d88:	8082                	ret
 d8a:	0000                	unimp
