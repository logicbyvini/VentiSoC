-- =============================================================================
-- Copyright (c) 2026 VentiSoC Project
-- SPDX-License-Identifier: Apache-2.0
-- =============================================================================
-- soc_top: Basys 3 (xc7a35tcpg236-1) HW/SW co-design prototype
--
--   100 MHz (W5) -> MMCM -> 50 MHz single clock domain (CLK_HZ)
--   NEORV32 (rv32imc_zicsr_zicntr, IMEM 64 KiB ROM with the afib_cosim image,
--            DMEM 16 KiB, UART0, 16 GPIO, SLINK)
--   SLINK TX  --AXI4-Stream-->  afib_axis_top (accelerator, unmodified core)
--   SLINK RX  <--AXI4-Stream--  afib_axis_top
--
--   Why 50 MHz: the accelerator core does not close timing at 100 MHz on
--   Artix-7 -1 (worst path gap_q -> activation mux -> LUT multiplier ->
--   21-bit adder -> acc_q, 11.5 ns, 14 logic levels). This is a limitation of
--   the FPGA prototype only; the ASIC spec targets 10 MHz.
--
--   btnC (U18) = reset (active high). sw(15) = firmware quick mode.
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;

library neorv32;

library unisim;
use unisim.vcomponents.all;

entity soc_top is
  generic (
    CLK_HZ : natural := 50_000_000      -- must equal the MMCM output below
  );
  port (
    clk     : in  std_logic;            -- 100 MHz board oscillator
    btnC    : in  std_logic;            -- reset, active high
    RsRx    : in  std_logic;            -- UART from host PC (FTDI)
    RsTx    : out std_logic;            -- UART to host PC (FTDI)
    sw      : in  std_logic_vector(15 downto 0);
    led     : out std_logic_vector(15 downto 0)
  );
end entity;

architecture rtl of soc_top is

  component afib_axis_top is
    port (
      aclk          : in  std_logic;
      aresetn       : in  std_logic;
      s_axis_tdata  : in  std_logic_vector(31 downto 0);
      s_axis_tvalid : in  std_logic;
      s_axis_tlast  : in  std_logic;
      s_axis_tready : out std_logic;
      m_axis_tdata  : out std_logic_vector(31 downto 0);
      m_axis_tvalid : out std_logic;
      m_axis_tlast  : out std_logic;
      m_axis_tready : in  std_logic
    );
  end component;

  signal clk_fb, clk_fb_buf, clk_mmcm, clk_sys, locked : std_logic;
  signal rst_sync : std_logic_vector(2 downto 0) := (others => '0');
  signal rstn     : std_logic;

  signal gpio_o, gpio_i : std_ulogic_vector(31 downto 0);

  -- SLINK TX (CPU -> accelerator) / RX (accelerator -> CPU)
  signal tx_dat : std_ulogic_vector(31 downto 0);
  signal tx_val, tx_lst, tx_rdy : std_ulogic;
  signal rx_dat : std_logic_vector(31 downto 0);
  signal rx_val, rx_lst, rx_rdy : std_logic;
  signal s_tready : std_logic;

begin

  -- ---------------------------------------------------------------------------
  -- Clock: 100 MHz -> VCO 1000 MHz -> 50 MHz
  -- ---------------------------------------------------------------------------
  u_mmcm : MMCME2_BASE
    generic map (
      CLKIN1_PERIOD    => 10.0,
      DIVCLK_DIVIDE    => 1,
      CLKFBOUT_MULT_F  => 10.0,
      CLKOUT0_DIVIDE_F => 20.0
    )
    port map (
      CLKIN1   => clk,
      CLKFBIN  => clk_fb_buf,
      CLKFBOUT => clk_fb,
      CLKOUT0  => clk_mmcm,
      LOCKED   => locked,
      PWRDWN   => '0',
      RST      => '0'
    );

  u_bufg_fb  : BUFG port map (I => clk_fb,   O => clk_fb_buf);
  u_bufg_sys : BUFG port map (I => clk_mmcm, O => clk_sys);

  -- ---------------------------------------------------------------------------
  -- Reset: asynchronous assertion (button or MMCM not locked), synchronous release
  -- ---------------------------------------------------------------------------
  process (clk_sys, btnC, locked)
  begin
    if (btnC = '1') or (locked = '0') then
      rst_sync <= (others => '0');
    elsif rising_edge(clk_sys) then
      rst_sync <= rst_sync(1 downto 0) & '1';
    end if;
  end process;
  rstn <= rst_sync(2);

  -- ---------------------------------------------------------------------------
  -- NEORV32
  -- ---------------------------------------------------------------------------
  u_cpu : entity neorv32.neorv32_top
    generic map (
      CLOCK_FREQUENCY  => CLK_HZ,
      BOOT_MODE_SELECT => 2,              -- IMEM pre-initialized with the application (no bootloader)
      RISCV_ISA_C      => true,
      RISCV_ISA_M      => true,
      RISCV_ISA_Zicntr => true,
      IMEM_EN          => true,
      IMEM_SIZE        => 64*1024,
      DMEM_EN          => true,
      DMEM_SIZE        => 16*1024,
      IO_GPIO_NUM      => 16,
      IO_UART0_EN      => true,
      IO_UART0_RX_FIFO => 1,
      IO_UART0_TX_FIFO => 16,
      IO_SLINK_EN      => true,
      IO_SLINK_RX_FIFO => 4,
      IO_SLINK_TX_FIFO => 4
    )
    port map (
      clk_i          => clk_sys,
      rstn_i         => rstn,
      slink_rx_dat_i => std_ulogic_vector(rx_dat),
      slink_rx_src_i => (others => '0'),
      slink_rx_val_i => rx_val,
      slink_rx_lst_i => rx_lst,
      slink_rx_rdy_o => rx_rdy,
      slink_tx_dat_o => tx_dat,
      slink_tx_dst_o => open,
      slink_tx_val_o => tx_val,
      slink_tx_lst_o => tx_lst,
      slink_tx_rdy_i => tx_rdy,
      gpio_o         => gpio_o,
      gpio_i         => gpio_i,
      uart0_txd_o    => RsTx,
      uart0_rxd_i    => RsRx
    );

  gpio_i <= x"0000" & std_ulogic_vector(sw);
  led    <= std_logic_vector(gpio_o(15 downto 0));

  -- ---------------------------------------------------------------------------
  -- AFib accelerator (AXI4-Stream wrapper around the unmodified core)
  -- ---------------------------------------------------------------------------
  u_afib : afib_axis_top
    port map (
      aclk          => clk_sys,
      aresetn       => rstn,
      s_axis_tdata  => std_logic_vector(tx_dat),
      s_axis_tvalid => tx_val,
      s_axis_tlast  => tx_lst,
      s_axis_tready => s_tready,
      m_axis_tdata  => rx_dat,
      m_axis_tvalid => rx_val,
      m_axis_tlast  => rx_lst,
      m_axis_tready => rx_rdy
    );
  tx_rdy <= s_tready;

end architecture;
