# Application makefile: afib_cosim (NEORV32 + AFib accelerator over SLINK/AXI4-Stream)
# Must match the processor configuration in soc_top (VentiSoC sw/af_v18/rtl/soc_top.vhd):
#   RISCV_ISA_C/M/Zicntr = true, IMEM 64 KiB (ROM, BOOT_MODE_SELECT = 2), DMEM 16 KiB.
# Build:  make clean_all && make elf asm bin image   (NEVER "make install": it would overwrite
#         rtl/core/neorv32_imem_image.vhd of this repository; the image is copied to the bundle)

MARCH = rv32imc_zicsr_zifencei
EFFORT = -Os
USER_FLAGS += -ggdb -gdwarf-3
USER_FLAGS += -Wl,--defsym,__neorv32_rom_size=64k
USER_FLAGS += -Wl,--defsym,__neorv32_ram_size=16k

NEORV32_HOME ?= ../../..
include $(NEORV32_HOME)/sw/common/common.mk
