// Fusion Compiler Version X-2025.06-SP2 Verilog Writer
// Generated on 11/21/2026 at 15:7:2
// Library Name: afib_target_top.nlib
// Block Name: afib_target_top
// User Label: finish
// Write Command: write_verilog -exclude { pg_objects physical_only_cells empty_modules leaf_module_declarations } /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/outputs/pnr/afib_target_top.pnr.v
module afib_target_top ( clk , rst_n , en , valid_in , data_in , valid_out , 
    pred_out , busy ) ;
input  clk ;
input  rst_n ;
input  en ;
input  valid_in ;
input  data_in ;
output valid_out ;
output pred_out ;
output busy ;

wire ZCTSNET_0 ;
wire [1:0] rst_sync_q ;
wire ZCTSNET_1 ;
wire shift_en ;
wire ctmn_14761 ;
wire ctmn_16699 ;
wire ctmn_16705 ;
wire ctmn_16696 ;
wire ctmn_16706 ;
wire ctmn_16697 ;
wire ctmn_16700 ;
wire ctmn_14766 ;
wire ctmn_16573_CDR1 ;
wire ctmn_16698 ;
wire ctmn_16701 ;
wire ctmn_16702 ;
wire \cnt_idx[layer][1] ;
wire \cnt_idx[layer][0] ;
wire \cnt_idx[oc][3] ;
wire \cnt_idx[oc][2] ;
wire \cnt_idx[oc][1] ;
wire \cnt_idx[oc][0] ;
wire \cnt_idx[ic][3] ;
wire \cnt_idx[ic][2] ;
wire \cnt_idx[ic][1] ;
wire \cnt_idx[ic][0] ;
wire \cnt_idx[k][2] ;
wire \cnt_idx[k][1] ;
wire \cnt_idx[k][0] ;
wire busy_d ;
wire valid_d ;
wire ctmn_16693 ;
wire [2:0] state ;
wire [10:0] sample_cnt ;
wire \DP_OP_397_376_58205_J1/ctmn_16777 ;
wire \DP_OP_397_376_58205_J1/ctmn_16778 ;
wire ctmn_16703 ;
wire ctmn_16704 ;
wire _0_net_ ;
wire clk_dp ;
wire ctmn_16694 ;
wire ctmn_16695 ;
wire ctmn_16574_CDR1 ;
wire ctmn_16575_CDR1 ;
wire phfnn_1766_CDR1 ;
wire ctmn_16577_CDR1 ;
wire ctmn_16578_CDR1 ;
wire ctmn_16579_CDR1 ;
wire ctmn_16580_CDR1 ;
wire ctmn_16581_CDR1 ;
wire ctmn_16582_CDR1 ;
wire ctmn_14774 ;
wire ctmn_16583_CDR1 ;
wire ctmn_16584_CDR1 ;
wire ctmn_16585_CDR1 ;
wire phfnn_1767_CDR1 ;
wire ctmn_16587_CDR1 ;
wire ctmn_16588_CDR1 ;
wire ctmn_16589_CDR1 ;
wire \DP_OP_397_376_58205_J1/ctmn_16779 ;
wire ctmn_16590_CDR1 ;
wire ctmn_16591_CDR1 ;
wire ctmn_16592_CDR1 ;
wire ctmn_16593_CDR1 ;
wire ctmn_16594_CDR1 ;
wire ctmn_16595_CDR1 ;
wire phfnn_1768_CDR1 ;
wire ctmn_16597_CDR1 ;
wire ctmn_16598_CDR1 ;
wire ctmn_16599_CDR1 ;
wire ctmn_16600_CDR1 ;
wire ctmn_16601_CDR1 ;
wire ctmn_16602_CDR1 ;
wire ctmn_16603_CDR1 ;
wire ctmn_16604_CDR1 ;
wire ctmn_14782 ;
wire ctmn_16605_CDR1 ;
wire phfnn_1769_CDR1 ;
wire ctmn_16607_CDR1 ;
wire ctmn_16608_CDR1 ;
wire ctmn_16609_CDR1 ;
wire ctmn_16610 ;
wire ctmn_16611_CDR1 ;
wire ctmn_16612_CDR1 ;
wire ctmn_16613_CDR1 ;
wire ctmn_16614_CDR1 ;
wire ctmn_16615_CDR1 ;
wire ctmn_16616_CDR1 ;
wire phfnn_1580 ;
wire ctmn_15210 ;
wire \DP_OP_397_376_58205_J1/ctmn_16708 ;
wire sbcto_ht1_0 ;
wire phfnn_1575 ;
wire phfnn_1576 ;
wire \DP_OP_397_376_58205_J1/ctmn_16710 ;
wire \clk_clock_gate_u_fsm/fl_layer_q_reg ;
wire ZCTSNET_3 ;
wire phfnn_1809 ;
wire \DP_OP_397_376_58205_J1/ctmn_16773 ;
wire \DP_OP_397_376_58205_J1/ctmn_16774 ;
wire \DP_OP_397_376_58205_J1/ctmn_16775 ;
wire ropt_net_1943 ;
wire phfnn_1831 ;
wire phfnn_1595 ;
wire ctmn_16617_CDR1 ;
wire ctmn_15177 ;
wire ctmn_14881 ;
wire ctmn_16618_CDR1 ;
wire ctmn_16619_CDR1 ;
wire ctmn_16620_CDR1 ;
wire ctmn_16621_CDR1 ;
wire ctmn_16622_CDR1 ;
wire ctmn_16623_CDR1 ;
wire ctmn_16624_CDR1 ;
wire ctmn_14882 ;
wire phfnn_1764 ;
wire ctmn_14887 ;
wire ctmn_14888 ;
wire ctmn_14889 ;
wire ctmn_15211 ;
wire ctmn_15212 ;
wire ctmn_15213 ;
wire \DP_OP_397_376_58205_J1/ctmn_16770 ;
wire \DP_OP_397_376_58205_J1/ctmn_16720 ;
wire phfnn_1812 ;
wire \DP_OP_397_376_58205_J1/ctmn_16722 ;
wire \DP_OP_397_376_58205_J1/ctmn_16771 ;
wire \DP_OP_397_376_58205_J1/ctmn_16728 ;
wire \DP_OP_397_376_58205_J1/ctmn_16740 ;
wire \DP_OP_397_376_58205_J1/ctmn_16729 ;
wire \DP_OP_397_376_58205_J1/ctmn_16734 ;
wire \DP_OP_397_376_58205_J1/ctmn_16735 ;
wire \DP_OP_397_376_58205_J1/ctmn_16730 ;
wire [6:0] deser_q ;
wire [20:0] acc_q ;
wire \DP_OP_397_376_58205_J1/ctmn_16731 ;
wire \DP_OP_397_376_58205_J1/ctmn_16732 ;
wire \DP_OP_397_376_58205_J1/ctmn_16733 ;
wire \DP_OP_397_376_58205_J1/ctmn_16736 ;
wire \DP_OP_397_376_58205_J1/ctmn_16737 ;
wire \DP_OP_397_376_58205_J1/ctmn_16738 ;
wire \DP_OP_397_376_58205_J1/ctmn_16739 ;
wire \DP_OP_397_376_58205_J1/ctmn_16741 ;
wire ctmn_15214 ;
wire ctmn_15215 ;
wire ctmn_14890 ;
wire HFSNET_29 ;
wire ctmn_14892 ;
wire ctmn_14893 ;
wire ctmn_14894 ;
wire ctmn_14895 ;
wire phfnn_1761 ;
wire ctmn_14899 ;
wire ctmn_14896 ;
wire ctmn_14900 ;
wire phfnn_1610 ;
wire phfnn_1578 ;
wire HFSNET_11 ;
wire ctmn_14903 ;
wire ctmn_15632 ;
wire ctmn_16193 ;
wire ctmn_16625_CDR1 ;
wire ctmn_14905 ;
wire \DP_OP_397_376_58205_J1/ctmn_16742 ;
wire phfnn_1826 ;
wire \DP_OP_397_376_58205_J1/ctmn_16744 ;
wire \DP_OP_397_376_58205_J1/ctmn_16745 ;
wire \DP_OP_397_376_58205_J1/ctmn_16746 ;
wire \DP_OP_397_376_58205_J1/ctmn_16747 ;
wire \DP_OP_397_376_58205_J1/ctmn_16748 ;
wire \DP_OP_397_376_58205_J1/ctmn_16749 ;
wire ctmn_16626_CDR1 ;
wire phfnn_1587 ;
wire ctmn_14907 ;
wire ctmn_14908 ;
wire ctmn_14909 ;
wire \DP_OP_397_376_58205_J1/ctmn_16750 ;
wire \DP_OP_397_376_58205_J1/ctmn_16751 ;
wire \DP_OP_397_376_58205_J1/ctmn_16752 ;
wire \clk_dp_clock_gate_u_folded_mac/gap_q_reg ;
wire \clk_dp_clock_gate_u_folded_mac/gap_q_reg_1 ;
wire \clk_dp_clock_gate_u_folded_mac/gap_q_reg_2 ;
wire \clk_dp_clock_gate_u_folded_mac/gap_q_reg_3 ;
wire \clk_dp_clock_gate_u_folded_mac/gap_q_reg_4 ;
wire \clk_dp_clock_gate_u_folded_mac/gap_q_reg_5 ;
wire \clk_dp_clock_gate_u_folded_mac/gap_q_reg_6 ;
wire \clk_dp_clock_gate_u_folded_mac/gap_q_reg_7 ;
wire \clk_dp_clock_gate_u_folded_mac/gap_q_reg_8 ;
wire \clk_dp_clock_gate_u_folded_mac/gap_q_reg_9 ;
wire [12:0] \gap_sum[15] ;
wire [12:0] \gap_sum[14] ;
wire [12:0] \gap_sum[13] ;
wire [12:0] \gap_sum[12] ;
wire [12:0] \gap_sum[11] ;
wire [12:0] \gap_sum[10] ;
wire [12:0] \gap_sum[9] ;
wire [12:0] \gap_sum[8] ;
wire [12:0] \gap_sum[7] ;
wire [12:0] \gap_sum[6] ;
wire [12:0] \gap_sum[5] ;
wire [12:0] \gap_sum[4] ;
wire [12:0] \gap_sum[3] ;
wire [12:0] \gap_sum[2] ;
wire [12:0] \gap_sum[1] ;
wire [12:0] \gap_sum[0] ;
wire ctsctobgt_ht1_0 ;
wire \clk_dp_clock_gate_u_folded_mac/gap_q_reg_10 ;
wire \clk_dp_clock_gate_u_folded_mac/gap_q_reg_11 ;
wire \u_out_reg/N1 ;
wire ctmn_14914 ;
wire ctmn_16627_CDR1 ;
wire ctmn_16628_CDR1 ;
wire ctmn_16124 ;
wire phfnn_1581 ;
wire ctmn_15216 ;
wire ctmn_15217 ;
wire HFSNET_4 ;
wire ctmn_15198 ;
wire ctmn_15199 ;
wire ctmn_15200 ;
wire ctmn_15201 ;
wire ctmn_15202 ;
wire ctmn_15203 ;
wire ctmn_15204 ;
wire HFSNET_47 ;
wire [0:0] \u_fsm/fl_cnt_d ;
wire [0:0] \u_fsm/fl_cnt_q ;
wire ctmn_15205 ;
wire ctmn_15206 ;
wire ctmn_15207 ;
wire phfnn_1783 ;
wire ctmn_15208 ;
wire [2:0] \u_fsm/bit_cnt_d ;
wire \DP_OP_397_376_58205_J1/N_27 ;
wire \DP_OP_397_376_58205_J1/ctmn_16753 ;
wire [1:0] \u_fsm/bit_cnt_q ;
wire \u_fsm/idx_d[layer][1] ;
wire \u_fsm/idx_d[layer][0] ;
wire \u_fsm/idx_d[oc][3] ;
wire \u_fsm/idx_d[oc][2] ;
wire \u_fsm/idx_d[oc][1] ;
wire \u_fsm/idx_d[oc][0] ;
wire \u_fsm/idx_d[ic][3] ;
wire \u_fsm/idx_d[ic][2] ;
wire \u_fsm/idx_d[ic][1] ;
wire \u_fsm/idx_d[ic][0] ;
wire \u_fsm/idx_d[k][2] ;
wire \u_fsm/idx_d[k][1] ;
wire \u_fsm/idx_d[k][0] ;
wire \u_fsm/N7 ;
wire [1:0] \u_fsm/phase_d[2] ;
wire [1:1] \u_fsm/phase_q[2] ;
wire \DP_OP_397_376_58205_J1/N_29 ;
wire [1:0] \u_fsm/phase_d[1] ;
wire \DP_OP_397_376_58205_J1/ctmn_16754 ;
wire \DP_OP_397_376_58205_J1/N_31 ;
wire [1:0] \u_fsm/phase_d[0] ;
wire [1:1] \u_fsm/phase_q[0] ;
wire phfnn_1829 ;
wire \u_fsm/N8 ;
wire [1:0] \u_fsm/warm_d[2] ;
wire [1:0] \u_fsm/warm_q[2] ;
wire [1:0] \u_fsm/warm_d[1] ;
wire [1:0] \u_fsm/warm_q[1] ;
wire ctmn_15219 ;
wire ctmn_15220 ;
wire [1:0] \u_fsm/warm_q[0] ;
wire ctmn_15221 ;
wire ctmn_15222 ;
wire ctmn_15223 ;
wire ctmn_15224 ;
wire \DP_OP_397_376_58205_J1/N_33 ;
wire ctmn_16194 ;
wire ctmn_15225 ;
wire ctmn_16195 ;
wire ctmn_15226 ;
wire ctmn_15227 ;
wire phfnn_1605 ;
wire phfnn_1607 ;
wire [1:0] \u_fsm/fl_layer_d ;
wire [1:0] \u_fsm/fl_layer_q ;
wire ctmn_15229 ;
wire ctmn_15230 ;
wire ctmn_15231 ;
wire ctmn_15232 ;
wire ctmn_15233 ;
wire ZCTSNET_5 ;
wire ZCTSNET_6 ;
wire \DP_OP_397_376_58205_J1/ctmn_16756 ;
wire ctmn_15236 ;
wire \DP_OP_397_376_58205_J1/N_34 ;
wire ctmn_15237 ;
wire ctmn_15238 ;
wire ctmn_15239 ;
wire ctmn_15240 ;
wire ctmn_15241 ;
wire phfnn_1597 ;
wire ctmn_15243 ;
wire phfnn_1603 ;
wire ctmn_15245 ;
wire ctmn_15246 ;
wire ctmn_15247 ;
wire phfnn_1596 ;
wire ctmn_15249 ;
wire ctmn_15250 ;
wire phfnn_1830 ;
wire ctmn_15251 ;
wire ctmn_15252 ;
wire ctmn_15253 ;
wire ctmn_15254 ;
wire ctmn_15255 ;
wire ctmn_15256 ;
wire ctmn_15258 ;
wire ctmn_15259 ;
wire ctmn_15260 ;
wire \DP_OP_397_376_58205_J1/ctmn_16758 ;
wire ctmn_15261 ;
wire \DP_OP_397_376_58205_J1/ctmn_16759 ;
wire \DP_OP_397_376_58205_J1/ctmn_16760 ;
wire phfnn_1612 ;
wire ctmn_15263 ;
wire ctmn_15264 ;
wire ctmn_15265 ;
wire ctmn_15266 ;
wire ctmn_15267 ;
wire ctmn_15268 ;
wire ctmn_15269 ;
wire ctmn_15270 ;
wire ctmn_15271 ;
wire ctmn_15272 ;
wire ctmn_15273 ;
wire phfnn_1579 ;
wire phfnn_1582 ;
wire ctmn_15276 ;
wire ctmn_15277 ;
wire ctmn_15278_CDR1 ;
wire \DP_OP_397_376_58205_J1/N_44 ;
wire ctmn_15279_CDR1 ;
wire ctmn_15280_CDR1 ;
wire ctmn_15281_CDR1 ;
wire ZCTSNET_7 ;
wire ctmn_15282_CDR1 ;
wire ctmn_16049_CDR1 ;
wire ctmn_15283_CDR1 ;
wire ctmn_15284_CDR1 ;
wire ctmn_15285_CDR1 ;
wire phfnn_1832 ;
wire \DP_OP_397_376_58205_J1/N_45 ;
wire \DP_OP_397_376_58205_J1/N_46 ;
wire ctmn_15314 ;
wire ctmn_15286_CDR1 ;
wire ctmn_15287_CDR1 ;
wire ctmn_15288 ;
wire ctmn_15289 ;
wire ctmn_15290 ;
wire ctmn_15291 ;
wire ctmn_15292 ;
wire phfnn_1583 ;
wire ctmn_15294 ;
wire phfnn_1588 ;
wire ctmn_15296 ;
wire ctmn_15297 ;
wire ctmn_15298 ;
wire ctmn_15299 ;
wire ctmn_15300 ;
wire ctmn_15301 ;
wire ctmn_15302 ;
wire phfnn_1584 ;
wire ctmn_15304 ;
wire ctmn_15305 ;
wire ctmn_15306 ;
wire ctmn_15307 ;
wire ctmn_15308 ;
wire ctmn_15309 ;
wire ctmn_15310 ;
wire ctmn_15311 ;
wire ctmn_15312 ;
wire ctmn_15313 ;
wire ctmn_15315 ;
wire ctmn_15316 ;
wire ctmn_15317 ;
wire ctmn_15318 ;
wire ctmn_15319 ;
wire ctmn_15320 ;
wire ctmn_15321 ;
wire ctmn_15322 ;
wire ctmn_15323 ;
wire ctmn_15324 ;
wire ctmn_15325 ;
wire phfnn_1724 ;
wire phfnn_1600 ;
wire phfnn_1585 ;
wire ctmn_15329 ;
wire phfnn_1599 ;
wire phfnn_1654 ;
wire ctmn_15332 ;
wire ctmn_15333 ;
wire phfnn_1586 ;
wire ctmn_15335 ;
wire phfnn_1634 ;
wire ctmn_15337 ;
wire ctmn_15338 ;
wire ctmn_15339 ;
wire phfnn_1665 ;
wire ctmn_15341 ;
wire ctmn_15342 ;
wire ctmn_15343 ;
wire ctmn_15344 ;
wire ZCTSNET_8 ;
wire phfnn_1725 ;
wire \clk_dp_clock_gate_u_folded_mac/gap_q_reg_12 ;
wire \clk_dp_clock_gate_u_folded_mac/gap_q_reg_13 ;
wire \clk_dp_clock_gate_u_folded_mac/gap_q_reg_14 ;
wire \clk_dp_clock_gate_u_folded_mac/gap_q_reg_15 ;
wire \clk_dp_clock_gate_u_folded_mac/trk1_q_reg ;
wire clkgt_enable_net_32 ;
wire ctmn_15347 ;
wire phfnn_1664 ;
wire ctmn_15349 ;
wire phfnn_1589 ;
wire ctmn_15351 ;
wire ctmn_14758 ;
wire ctmn_15352 ;
wire ctmn_14759 ;
wire ctmn_15353 ;
wire ctmn_15354 ;
wire ctmn_14760 ;
wire ctmn_15355 ;
wire ctmn_15356 ;
wire ctmn_15357 ;
wire phfnn_1590 ;
wire ctmn_15358 ;
wire ctmn_14763 ;
wire ctmn_15359 ;
wire ctmn_15360 ;
wire ctmn_15361 ;
wire ctmn_15362 ;
wire \clk_clock_gate_u_fsm/phase_q_reg ;
wire ctmn_15363 ;
wire \clk_clock_gate_u_fsm/warm_q_reg ;
wire \clk_dp_clock_gate_u_folded_mac/acc_q_reg ;
wire \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ;
wire \clk_dp_clock_gate_u_shift_reg/lb3_q_reg ;
wire \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ;
wire ctmn_15364 ;
wire phfnn_1677 ;
wire ctmn_15366 ;
wire phfnn_1618 ;
wire phfnn_1653 ;
wire ctmn_15369 ;
wire ctmn_15370 ;
wire ctmn_15371 ;
wire phfnn_1702 ;
wire ctmn_15373 ;
wire phfnn_1657 ;
wire ctmn_15375 ;
wire phfnn_1792 ;
wire ctmn_15377 ;
wire ctmn_15378 ;
wire phfnn_1782 ;
wire ctmn_15380 ;
wire ctmn_15381 ;
wire ctmn_15382 ;
wire phfnn_1684 ;
wire ctmn_15384 ;
wire ctmn_15385 ;
wire phfnn_1763 ;
wire phfnn_1591 ;
wire ctmn_15388 ;
wire ctmn_15389 ;
wire ctmn_15390 ;
wire ctmn_15391 ;
wire ctmn_15392 ;
wire phfnn_1808 ;
wire ctmn_15394 ;
wire ctmn_15395 ;
wire ctmn_15396 ;
wire phfnn_1743 ;
wire phfnn_1711 ;
wire ctmn_15399 ;
wire ctmn_15400 ;
wire phfnn_1671 ;
wire ctmn_15402 ;
wire phfnn_1781 ;
wire ctmn_15404 ;
wire phfnn_1749 ;
wire ctmn_15406 ;
wire phfnn_1787 ;
wire \DP_OP_397_376_58205_J1/N_47 ;
wire \DP_OP_397_376_58205_J1/N_48 ;
wire \DP_OP_397_376_58205_J1/N_49 ;
wire ctmn_15408 ;
wire ctmn_15409 ;
wire tmp_net1849 ;
wire ctmn_15411 ;
wire ctmn_15412 ;
wire ctmn_15413 ;
wire \DP_OP_397_376_58205_J1/ctmn_16762 ;
wire \DP_OP_397_376_58205_J1/N_51 ;
wire phfnn_1835 ;
wire \DP_OP_397_376_58205_J1/ctmn_16763 ;
wire phfnn_1740 ;
wire ctmn_15415 ;
wire \DP_OP_397_376_58205_J1/N_53 ;
wire \DP_OP_397_376_58205_J1/ctmn_16764 ;
wire ctmn_15416 ;
wire phfnn_1592 ;
wire \DP_OP_397_376_58205_J1/ctmn_16766 ;
wire \DP_OP_397_376_58205_J1/ctmn_16767 ;
wire \DP_OP_397_376_58205_J1/ctmn_16768 ;
wire \DP_OP_397_376_58205_J1/N_63 ;
wire \DP_OP_397_376_58205_J1/ctmn_16769 ;
wire \DP_OP_397_376_58205_J1/N_64 ;
wire \DP_OP_397_376_58205_J1/N_65 ;
wire \DP_OP_397_376_58205_J1/N_66 ;
wire \DP_OP_397_376_58205_J1/N_67 ;
wire \DP_OP_397_376_58205_J1/N_68 ;
wire \DP_OP_397_376_58205_J1/N_69 ;
wire \DP_OP_397_376_58205_J1/N_70 ;
wire ctmn_15417 ;
wire \DP_OP_397_376_58205_J1/N_71 ;
wire \DP_OP_397_376_58205_J1/N_72 ;
wire \DP_OP_397_376_58205_J1/N_82 ;
wire ctmn_15418 ;
wire \DP_OP_397_376_58205_J1/N_83 ;
wire \DP_OP_397_376_58205_J1/N_84 ;
wire \DP_OP_397_376_58205_J1/N_85 ;
wire \DP_OP_397_376_58205_J1/N_86 ;
wire \DP_OP_397_376_58205_J1/N_87 ;
wire \DP_OP_397_376_58205_J1/N_88 ;
wire \DP_OP_397_376_58205_J1/N_89 ;
wire \DP_OP_397_376_58205_J1/N_90 ;
wire \DP_OP_397_376_58205_J1/N_91 ;
wire \DP_OP_397_376_58205_J1/N_92 ;
wire \DP_OP_397_376_58205_J1/N_93 ;
wire ctmn_15419 ;
wire \DP_OP_397_376_58205_J1/N_94 ;
wire \DP_OP_397_376_58205_J1/N_95 ;
wire \DP_OP_397_376_58205_J1/N_96 ;
wire \DP_OP_397_376_58205_J1/N_97 ;
wire \DP_OP_397_376_58205_J1/N_98 ;
wire \DP_OP_397_376_58205_J1/N_99 ;
wire \DP_OP_397_376_58205_J1/N_100 ;
wire \DP_OP_397_376_58205_J1/N_101 ;
wire \DP_OP_397_376_58205_J1/N_102 ;
wire \DP_OP_397_376_58205_J1/N_103 ;
wire \DP_OP_397_376_58205_J1/N_104 ;
wire \DP_OP_397_376_58205_J1/N_105 ;
wire \DP_OP_397_376_58205_J1/N_106 ;
wire \DP_OP_397_376_58205_J1/N_107 ;
wire \DP_OP_397_376_58205_J1/N_108 ;
wire \DP_OP_397_376_58205_J1/N_109 ;
wire \DP_OP_397_376_58205_J1/N_110 ;
wire \DP_OP_397_376_58205_J1/N_111 ;
wire \DP_OP_397_376_58205_J1/N_112 ;
wire \DP_OP_397_376_58205_J1/N_113 ;
wire \DP_OP_397_376_58205_J1/N_114 ;
wire \DP_OP_397_376_58205_J1/N_115 ;
wire tmp_net1850 ;
wire ctmn_15421 ;
wire \DP_OP_397_376_58205_J1/N_116 ;
wire \DP_OP_397_376_58205_J1/N_117 ;
wire \DP_OP_397_376_58205_J1/N_118 ;
wire \DP_OP_397_376_58205_J1/N_119 ;
wire \DP_OP_397_376_58205_J1/N_120 ;
wire \DP_OP_397_376_58205_J1/N_121 ;
wire \DP_OP_397_376_58205_J1/N_122 ;
wire \DP_OP_397_376_58205_J1/N_123 ;
wire \DP_OP_397_376_58205_J1/N_124 ;
wire \DP_OP_397_376_58205_J1/N_125 ;
wire \DP_OP_397_376_58205_J1/N_126 ;
wire \DP_OP_397_376_58205_J1/N_127 ;
wire \DP_OP_397_376_58205_J1/N_128 ;
wire \DP_OP_397_376_58205_J1/N_129 ;
wire \DP_OP_397_376_58205_J1/N_130 ;
wire \DP_OP_397_376_58205_J1/N_131 ;
wire phfnn_1816 ;
wire \DP_OP_397_376_58205_J1/N_133 ;
wire \DP_OP_397_376_58205_J1/N_134 ;
wire \DP_OP_397_376_58205_J1/N_135 ;
wire \DP_OP_397_376_58205_J1/N_136 ;
wire \DP_OP_397_376_58205_J1/N_137 ;
wire \DP_OP_397_376_58205_J1/N_138 ;
wire \DP_OP_397_376_58205_J1/N_139 ;
wire \DP_OP_397_376_58205_J1/N_140 ;
wire ctmn_15422 ;
wire ctmn_15423 ;
wire ctmn_15424 ;
wire HFSNET_0 ;
wire phfnn_1777 ;
wire ctmn_15427 ;
wire phfnn_1593 ;
wire \DP_OP_397_376_58205_J1/N_141 ;
wire \DP_OP_397_376_58205_J1/N_142 ;
wire \DP_OP_397_376_58205_J1/N_143 ;
wire \DP_OP_397_376_58205_J1/N_144 ;
wire phfnn_1825 ;
wire phfnn_1779 ;
wire ctmn_15430 ;
wire HFSNET_3 ;
wire ctmn_15432 ;
wire phfnn_1732 ;
wire ctmn_15434 ;
wire HFSNET_1 ;
wire ctmn_15436 ;
wire ctmn_15437 ;
wire phfnn_1655 ;
wire ctmn_15439 ;
wire \DP_OP_397_376_58205_J1/N_146 ;
wire ctmn_15440 ;
wire phfnn_1696 ;
wire \DP_OP_397_376_58205_J1/N_147 ;
wire ctmn_15442 ;
wire ctmn_15443 ;
wire \DP_OP_397_376_58205_J1/N_148 ;
wire phfnn_1662 ;
wire ctmn_15445 ;
wire ctmn_15446 ;
wire \DP_OP_397_376_58205_J1/N_149 ;
wire \DP_OP_397_376_58205_J1/N_150 ;
wire \DP_OP_397_376_58205_J1/N_151 ;
wire phfnn_1694 ;
wire ctmn_15448 ;
wire \DP_OP_397_376_58205_J1/N_152 ;
wire ctmn_15449 ;
wire phfnn_1661 ;
wire ctmn_15451 ;
wire ctmn_15452 ;
wire ctmn_15453 ;
wire ctmn_15454 ;
wire ctmn_15455 ;
wire ctmn_15456 ;
wire ctmn_15457 ;
wire ctmn_15458 ;
wire \DP_OP_397_376_58205_J1/N_153 ;
wire phfnn_1824 ;
wire \DP_OP_397_376_58205_J1/N_155 ;
wire \DP_OP_397_376_58205_J1/N_156 ;
wire \DP_OP_397_376_58205_J1/N_157 ;
wire \DP_OP_397_376_58205_J1/N_158 ;
wire phfnn_1823 ;
wire phfnn_1822 ;
wire phfnn_1821 ;
wire ctmn_15459 ;
wire phfnn_1820 ;
wire phfnn_1819 ;
wire \DP_OP_397_376_58205_J1/N_166 ;
wire phfnn_1659 ;
wire \DP_OP_397_376_58205_J1/N_170 ;
wire \DP_OP_397_376_58205_J1/N_173 ;
wire \DP_OP_397_376_58205_J1/N_177 ;
wire ctmn_15461 ;
wire ctmn_15462 ;
wire \DP_OP_397_376_58205_J1/N_180 ;
wire \DP_OP_397_376_58205_J1/N_184 ;
wire \DP_OP_397_376_58205_J1/N_187 ;
wire \DP_OP_397_376_58205_J1/N_191 ;
wire \DP_OP_397_376_58205_J1/N_194 ;
wire \DP_OP_397_376_58205_J1/N_198 ;
wire \DP_OP_397_376_58205_J1/N_201 ;
wire phfnn_1620 ;
wire ctmn_15464 ;
wire ctmn_15465 ;
wire ctmn_15466 ;
wire ctmn_15467 ;
wire ctmn_15468 ;
wire ctmn_15469 ;
wire ctmn_15470 ;
wire ctmn_15471 ;
wire \DP_OP_397_376_58205_J1/N_205 ;
wire \DP_OP_397_376_58205_J1/N_208 ;
wire \DP_OP_397_376_58205_J1/N_212 ;
wire \DP_OP_397_376_58205_J1/N_215 ;
wire ctmn_15472 ;
wire \DP_OP_397_376_58205_J1/N_219 ;
wire \DP_OP_397_376_58205_J1/N_222 ;
wire \DP_OP_397_376_58205_J1/N_226 ;
wire ctmn_15473 ;
wire ctmn_15474 ;
wire \DP_OP_397_376_58205_J1/N_229 ;
wire \DP_OP_397_376_58205_J1/N_233 ;
wire \DP_OP_397_376_58205_J1/ctmn_16711 ;
wire phfnn_1594 ;
wire ZCTSNET_9 ;
wire phfnn_1813 ;
wire \DP_OP_397_376_58205_J1/ctmn_16715 ;
wire phfnn_1827 ;
wire \DP_OP_397_376_58205_J1/ctmn_16717 ;
wire \DP_OP_397_376_58205_J1/ctmn_16718 ;
wire \DP_OP_397_376_58205_J1/ctmn_16719 ;
wire \DP_OP_397_376_58205_J1/ctmn_16723 ;
wire phfnn_1828 ;
wire ctmn_15475 ;
wire ctmn_15476 ;
wire ctmn_15477 ;
wire ctmn_15478 ;
wire ctmn_15479 ;
wire phfnn_1658 ;
wire phfnn_1833 ;
wire \DP_OP_397_376_58205_J1/ctmn_16726 ;
wire phfnn_1837 ;
wire ctmn_15481 ;
wire ctmn_15482 ;
wire phfnn_1709 ;
wire ctmn_15484 ;
wire tmp_net1851 ;
wire HFSNET_5 ;
wire ZCTSNET_10 ;
wire ZCTSNET_11 ;
wire ZCTSNET_12 ;
wire \u_folded_mac/add_232/ctmn_16786 ;
wire \u_folded_mac/add_232/ctmn_16780 ;
wire \u_folded_mac/add_232/ctmn_16781 ;
wire ZCTSNET_13 ;
wire ctmn_15487 ;
wire ctmn_15488 ;
wire \u_folded_mac/add_232/N_27 ;
wire ctmn_15489 ;
wire HFSNET_12 ;
wire \u_folded_mac/add_232/N_31 ;
wire ctmn_15491 ;
wire ctmn_15492 ;
wire \u_folded_mac/add_232/N_34 ;
wire phfnn_1678 ;
wire \u_folded_mac/add_232/N_38 ;
wire \u_folded_mac/add_232/N_41 ;
wire \u_folded_mac/add_232/N_45 ;
wire phfnn_1676 ;
wire ctmn_15495 ;
wire tmp_net1852 ;
wire ctmn_15497 ;
wire \u_folded_mac/add_232/N_48 ;
wire ZCTSNET_14 ;
wire ZCTSNET_15 ;
wire ropt_net_1944 ;
wire ZCTSNET_16 ;
wire ZCTSNET_17 ;
wire ctmn_1285 ;
wire ctmn_1286 ;
wire ctmn_1287 ;
wire phfnn_1801 ;
wire phfnn_1639 ;
wire ctmn_1290 ;
wire ZCTSNET_18 ;
wire phfnn_1632 ;
wire ZCTSNET_19 ;
wire phfnn_1726 ;
wire ZCTSNET_20 ;
wire phfnn_1660 ;
wire ctmn_15500 ;
wire ctmn_15501 ;
wire ctmn_15502 ;
wire phfnn_1796 ;
wire ZCTSNET_21 ;
wire ctmn_15505 ;
wire ctmn_15506 ;
wire ctmn_15507 ;
wire HFSNET_7 ;
wire phfnn_1774 ;
wire phfnn_1759 ;
wire ZCTSNET_22 ;
wire ZCTSNET_23 ;
wire ZCTSNET_24 ;
wire phfnn_1790 ;
wire ctmn_1302 ;
wire ZCTSNET_25 ;
wire ctmn_1304 ;
wire phfnn_1602 ;
wire phfnn_1604 ;
wire phfnn_1606 ;
wire phfnn_1745 ;
wire phfnn_1609 ;
wire phfnn_1611 ;
wire phfnn_1613 ;
wire phfnn_1614 ;
wire phfnn_1615 ;
wire phfnn_1616 ;
wire phfnn_1617 ;
wire phfnn_1619 ;
wire phfnn_1621 ;
wire phfnn_1622 ;
wire phfnn_1623 ;
wire HFSNET_22 ;
wire phfnn_1626 ;
wire ctmn_15509 ;
wire ctmn_15510 ;
wire ctmn_15511 ;
wire ctmn_15512 ;
wire phfnn_1645 ;
wire ctmn_15514 ;
wire ctmn_15515 ;
wire phfnn_1681 ;
wire ctmn_15517 ;
wire phfnn_1656 ;
wire HFSNET_10 ;
wire ctmn_15520 ;
wire ctmn_15521 ;
wire ctmn_15522 ;
wire ctmn_15523 ;
wire ctmn_15524 ;
wire ctmn_15525 ;
wire ctmn_15526 ;
wire ctmn_15527 ;
wire ctmn_15528 ;
wire ctmn_15529 ;
wire ctmn_15530 ;
wire phfnn_1692 ;
wire ctmn_15532 ;
wire phfnn_1628 ;
wire ctmn_15534 ;
wire ctmn_15535 ;
wire ctmn_15536 ;
wire ctmn_15537 ;
wire ctmn_15538 ;
wire ctmn_15539 ;
wire ctmn_15540 ;
wire phfnn_1690 ;
wire ctmn_15542 ;
wire ZCTSNET_26 ;
wire ZCTSNET_27 ;
wire ctmn_15545 ;
wire ctmn_15546 ;
wire ctmn_15547 ;
wire ctmn_15548 ;
wire ctmn_15549 ;
wire phfnn_1698 ;
wire ctmn_15551 ;
wire phfnn_1679 ;
wire ctmn_15553 ;
wire ctmn_15554 ;
wire ctmn_15555 ;
wire ctmn_15556 ;
wire ctmn_15557 ;
wire ctmn_15558 ;
wire ctmn_15559 ;
wire ctmn_15560 ;
wire ctmn_15561 ;
wire phfnn_1699 ;
wire ctmn_15563 ;
wire ctmn_15564 ;
wire ctmn_15565 ;
wire ctmn_15566 ;
wire phfnn_1629 ;
wire phfnn_1682 ;
wire ctmn_15569 ;
wire phfnn_1683 ;
wire \u_shift_reg/N1 ;
wire \u_shift_reg/N2 ;
wire [7:0] \u_shift_reg/lb1_q[4] ;
wire \u_shift_reg/N3 ;
wire \u_shift_reg/N4 ;
wire \u_shift_reg/N5 ;
wire \u_shift_reg/N6 ;
wire \u_shift_reg/N7 ;
wire \u_shift_reg/N8 ;
wire \u_shift_reg/N9 ;
wire \u_shift_reg/N10 ;
wire [7:0] \u_shift_reg/lb1_q[3] ;
wire \u_shift_reg/N11 ;
wire \u_shift_reg/N12 ;
wire \u_shift_reg/N13 ;
wire \u_shift_reg/N14 ;
wire \u_shift_reg/N15 ;
wire \u_shift_reg/N16 ;
wire \u_shift_reg/N17 ;
wire \u_shift_reg/N18 ;
wire [7:0] \u_shift_reg/lb1_q[2] ;
wire \u_shift_reg/N19 ;
wire \u_shift_reg/N20 ;
wire \u_shift_reg/N21 ;
wire \u_shift_reg/N22 ;
wire \u_shift_reg/N23 ;
wire \u_shift_reg/N24 ;
wire \u_shift_reg/N25 ;
wire \u_shift_reg/N26 ;
wire [7:0] \u_shift_reg/lb1_q[1] ;
wire \u_shift_reg/N27 ;
wire \u_shift_reg/N28 ;
wire \u_shift_reg/N29 ;
wire \u_shift_reg/N30 ;
wire \u_shift_reg/N31 ;
wire \u_shift_reg/N32 ;
wire \u_shift_reg/N33 ;
wire \u_shift_reg/N34 ;
wire [7:0] \u_shift_reg/lb1_q[0] ;
wire \u_shift_reg/N35 ;
wire \u_shift_reg/N36 ;
wire \u_shift_reg/N37 ;
wire \u_shift_reg/N38 ;
wire \u_shift_reg/N39 ;
wire \u_shift_reg/N40 ;
wire \u_shift_reg/N41 ;
wire \u_shift_reg/N42 ;
wire \u_shift_reg/N43 ;
wire [6:0] \u_shift_reg/lb2_q[3][4] ;
wire \u_shift_reg/N44 ;
wire \u_shift_reg/N45 ;
wire \u_shift_reg/N46 ;
wire \u_shift_reg/N47 ;
wire \u_shift_reg/N48 ;
wire \u_shift_reg/N49 ;
wire \u_shift_reg/N50 ;
wire [6:0] \u_shift_reg/lb2_q[3][3] ;
wire \u_shift_reg/N51 ;
wire \u_shift_reg/N52 ;
wire \u_shift_reg/N53 ;
wire \u_shift_reg/N54 ;
wire \u_shift_reg/N55 ;
wire \u_shift_reg/N56 ;
wire \u_shift_reg/N57 ;
wire [6:0] \u_shift_reg/lb2_q[3][2] ;
wire \u_shift_reg/N58 ;
wire \u_shift_reg/N59 ;
wire \u_shift_reg/N60 ;
wire \u_shift_reg/N61 ;
wire \u_shift_reg/N62 ;
wire \u_shift_reg/N63 ;
wire \u_shift_reg/N64 ;
wire [6:0] \u_shift_reg/lb2_q[3][1] ;
wire \u_shift_reg/N65 ;
wire \u_shift_reg/N66 ;
wire \u_shift_reg/N67 ;
wire \u_shift_reg/N68 ;
wire \u_shift_reg/N69 ;
wire \u_shift_reg/N70 ;
wire \u_shift_reg/N71 ;
wire [6:0] \u_shift_reg/lb2_q[3][0] ;
wire \u_shift_reg/N72 ;
wire \u_shift_reg/N73 ;
wire \u_shift_reg/N74 ;
wire \u_shift_reg/N75 ;
wire \u_shift_reg/N76 ;
wire \u_shift_reg/N77 ;
wire \u_shift_reg/N78 ;
wire [6:0] \u_shift_reg/lb2_q[2][4] ;
wire \u_shift_reg/N79 ;
wire \u_shift_reg/N80 ;
wire \u_shift_reg/N81 ;
wire \u_shift_reg/N82 ;
wire \u_shift_reg/N83 ;
wire \u_shift_reg/N84 ;
wire \u_shift_reg/N85 ;
wire [6:0] \u_shift_reg/lb2_q[2][3] ;
wire \u_shift_reg/N86 ;
wire \u_shift_reg/N87 ;
wire \u_shift_reg/N88 ;
wire \u_shift_reg/N89 ;
wire \u_shift_reg/N90 ;
wire \u_shift_reg/N91 ;
wire \u_shift_reg/N92 ;
wire [6:0] \u_shift_reg/lb2_q[2][2] ;
wire \u_shift_reg/N93 ;
wire \u_shift_reg/N94 ;
wire \u_shift_reg/N95 ;
wire \u_shift_reg/N96 ;
wire \u_shift_reg/N97 ;
wire \u_shift_reg/N98 ;
wire \u_shift_reg/N99 ;
wire [6:0] \u_shift_reg/lb2_q[2][1] ;
wire \u_shift_reg/N100 ;
wire \u_shift_reg/N101 ;
wire \u_shift_reg/N102 ;
wire \u_shift_reg/N103 ;
wire \u_shift_reg/N104 ;
wire \u_shift_reg/N105 ;
wire \u_shift_reg/N106 ;
wire [6:0] \u_shift_reg/lb2_q[2][0] ;
wire \u_shift_reg/N107 ;
wire \u_shift_reg/N108 ;
wire \u_shift_reg/N109 ;
wire \u_shift_reg/N110 ;
wire \u_shift_reg/N111 ;
wire \u_shift_reg/N112 ;
wire \u_shift_reg/N113 ;
wire [6:0] \u_shift_reg/lb2_q[1][4] ;
wire \u_shift_reg/N114 ;
wire \u_shift_reg/N115 ;
wire \u_shift_reg/N116 ;
wire \u_shift_reg/N117 ;
wire \u_shift_reg/N118 ;
wire \u_shift_reg/N119 ;
wire \u_shift_reg/N120 ;
wire [6:0] \u_shift_reg/lb2_q[1][3] ;
wire \u_shift_reg/N121 ;
wire \u_shift_reg/N122 ;
wire \u_shift_reg/N123 ;
wire \u_shift_reg/N124 ;
wire \u_shift_reg/N125 ;
wire \u_shift_reg/N126 ;
wire \u_shift_reg/N127 ;
wire [6:0] \u_shift_reg/lb2_q[1][2] ;
wire \u_shift_reg/N128 ;
wire \u_shift_reg/N129 ;
wire \u_shift_reg/N130 ;
wire \u_shift_reg/N131 ;
wire \u_shift_reg/N132 ;
wire \u_shift_reg/N133 ;
wire \u_shift_reg/N134 ;
wire [6:0] \u_shift_reg/lb2_q[1][1] ;
wire \u_shift_reg/N135 ;
wire \u_shift_reg/N136 ;
wire \u_shift_reg/N137 ;
wire \u_shift_reg/N138 ;
wire \u_shift_reg/N139 ;
wire \u_shift_reg/N140 ;
wire \u_shift_reg/N141 ;
wire [6:0] \u_shift_reg/lb2_q[1][0] ;
wire ctmn_15571 ;
wire \u_shift_reg/N143 ;
wire \u_shift_reg/N144 ;
wire \u_shift_reg/N145 ;
wire \u_shift_reg/N146 ;
wire \u_shift_reg/N147 ;
wire \u_shift_reg/N148 ;
wire \u_shift_reg/N149 ;
wire [6:0] \u_shift_reg/lb2_q[0][4] ;
wire \u_shift_reg/N150 ;
wire \u_shift_reg/N151 ;
wire \u_shift_reg/N152 ;
wire \u_shift_reg/N153 ;
wire \u_shift_reg/N154 ;
wire \u_shift_reg/N155 ;
wire \u_shift_reg/N156 ;
wire [6:0] \u_shift_reg/lb2_q[0][3] ;
wire \u_shift_reg/N157 ;
wire \u_shift_reg/N158 ;
wire \u_shift_reg/N159 ;
wire \u_shift_reg/N160 ;
wire \u_shift_reg/N161 ;
wire \u_shift_reg/N162 ;
wire \u_shift_reg/N163 ;
wire [6:0] \u_shift_reg/lb2_q[0][2] ;
wire \u_shift_reg/N164 ;
wire \u_shift_reg/N165 ;
wire \u_shift_reg/N166 ;
wire \u_shift_reg/N167 ;
wire \u_shift_reg/N168 ;
wire \u_shift_reg/N169 ;
wire \u_shift_reg/N170 ;
wire [6:0] \u_shift_reg/lb2_q[0][1] ;
wire \u_shift_reg/N171 ;
wire \u_shift_reg/N172 ;
wire \u_shift_reg/N173 ;
wire \u_shift_reg/N174 ;
wire \u_shift_reg/N175 ;
wire \u_shift_reg/N176 ;
wire \u_shift_reg/N177 ;
wire [6:0] \u_shift_reg/lb2_q[0][0] ;
wire \u_shift_reg/N178 ;
wire \u_shift_reg/N179 ;
wire \u_shift_reg/N180 ;
wire \u_shift_reg/N181 ;
wire \u_shift_reg/N182 ;
wire \u_shift_reg/N183 ;
wire phfnn_1680 ;
wire \u_shift_reg/N185 ;
wire [6:0] \u_shift_reg/lb3_q[7][4] ;
wire \u_shift_reg/N186 ;
wire \u_shift_reg/N187 ;
wire \u_shift_reg/N188 ;
wire \u_shift_reg/N189 ;
wire \u_shift_reg/N190 ;
wire \u_shift_reg/N191 ;
wire \u_shift_reg/N192 ;
wire [6:0] \u_shift_reg/lb3_q[7][3] ;
wire \u_shift_reg/N193 ;
wire \u_shift_reg/N194 ;
wire \u_shift_reg/N195 ;
wire \u_shift_reg/N196 ;
wire \u_shift_reg/N197 ;
wire \u_shift_reg/N198 ;
wire \u_shift_reg/N199 ;
wire [6:0] \u_shift_reg/lb3_q[7][2] ;
wire \u_shift_reg/N200 ;
wire \u_shift_reg/N201 ;
wire \u_shift_reg/N202 ;
wire \u_shift_reg/N203 ;
wire \u_shift_reg/N204 ;
wire \u_shift_reg/N205 ;
wire \u_shift_reg/N206 ;
wire [6:0] \u_shift_reg/lb3_q[7][1] ;
wire \u_shift_reg/N207 ;
wire \u_shift_reg/N208 ;
wire \u_shift_reg/N209 ;
wire \u_shift_reg/N210 ;
wire \u_shift_reg/N211 ;
wire \u_shift_reg/N212 ;
wire \u_shift_reg/N213 ;
wire [6:0] \u_shift_reg/lb3_q[7][0] ;
wire \u_shift_reg/N214 ;
wire \u_shift_reg/N215 ;
wire \u_shift_reg/N216 ;
wire \u_shift_reg/N217 ;
wire \u_shift_reg/N218 ;
wire \u_shift_reg/N219 ;
wire \u_shift_reg/N220 ;
wire [6:0] \u_shift_reg/lb3_q[6][4] ;
wire \u_shift_reg/N221 ;
wire \u_shift_reg/N222 ;
wire \u_shift_reg/N223 ;
wire \u_shift_reg/N224 ;
wire \u_shift_reg/N225 ;
wire \u_shift_reg/N226 ;
wire \u_shift_reg/N227 ;
wire [6:0] \u_shift_reg/lb3_q[6][3] ;
wire \u_shift_reg/N228 ;
wire \u_shift_reg/N229 ;
wire \u_shift_reg/N230 ;
wire \u_shift_reg/N231 ;
wire \u_shift_reg/N232 ;
wire \u_shift_reg/N233 ;
wire \u_shift_reg/N234 ;
wire [6:0] \u_shift_reg/lb3_q[6][2] ;
wire \u_shift_reg/N235 ;
wire \u_shift_reg/N236 ;
wire \u_shift_reg/N237 ;
wire \u_shift_reg/N238 ;
wire \u_shift_reg/N239 ;
wire \u_shift_reg/N240 ;
wire \u_shift_reg/N241 ;
wire [6:0] \u_shift_reg/lb3_q[6][1] ;
wire \u_shift_reg/N242 ;
wire \u_shift_reg/N243 ;
wire \u_shift_reg/N244 ;
wire \u_shift_reg/N245 ;
wire \u_shift_reg/N246 ;
wire \u_shift_reg/N247 ;
wire \u_shift_reg/N248 ;
wire [6:0] \u_shift_reg/lb3_q[6][0] ;
wire \u_shift_reg/N249 ;
wire \u_shift_reg/N250 ;
wire \u_shift_reg/N251 ;
wire \u_shift_reg/N252 ;
wire \u_shift_reg/N253 ;
wire \u_shift_reg/N254 ;
wire \u_shift_reg/N255 ;
wire [6:0] \u_shift_reg/lb3_q[5][4] ;
wire \u_shift_reg/N256 ;
wire \u_shift_reg/N257 ;
wire \u_shift_reg/N258 ;
wire \u_shift_reg/N259 ;
wire \u_shift_reg/N260 ;
wire \u_shift_reg/N261 ;
wire \u_shift_reg/N262 ;
wire [6:0] \u_shift_reg/lb3_q[5][3] ;
wire \u_shift_reg/N263 ;
wire \u_shift_reg/N264 ;
wire \u_shift_reg/N265 ;
wire \u_shift_reg/N266 ;
wire \u_shift_reg/N267 ;
wire \u_shift_reg/N268 ;
wire \u_shift_reg/N269 ;
wire [6:0] \u_shift_reg/lb3_q[5][2] ;
wire \u_shift_reg/N270 ;
wire \u_shift_reg/N271 ;
wire \u_shift_reg/N272 ;
wire \u_shift_reg/N273 ;
wire \u_shift_reg/N274 ;
wire \u_shift_reg/N275 ;
wire \u_shift_reg/N276 ;
wire [6:0] \u_shift_reg/lb3_q[5][1] ;
wire \u_shift_reg/N277 ;
wire \u_shift_reg/N278 ;
wire \u_shift_reg/N279 ;
wire \u_shift_reg/N280 ;
wire \u_shift_reg/N281 ;
wire \u_shift_reg/N282 ;
wire \u_shift_reg/N283 ;
wire [6:0] \u_shift_reg/lb3_q[5][0] ;
wire \u_shift_reg/N284 ;
wire \u_shift_reg/N285 ;
wire \u_shift_reg/N286 ;
wire \u_shift_reg/N287 ;
wire \u_shift_reg/N288 ;
wire \u_shift_reg/N289 ;
wire \u_shift_reg/N290 ;
wire \u_shift_reg/N291 ;
wire [6:0] \u_shift_reg/lb3_q[4][4] ;
wire \u_shift_reg/N292 ;
wire \u_shift_reg/N293 ;
wire \u_shift_reg/N294 ;
wire \u_shift_reg/N295 ;
wire \u_shift_reg/N296 ;
wire \u_shift_reg/N297 ;
wire \u_shift_reg/N298 ;
wire [6:0] \u_shift_reg/lb3_q[4][3] ;
wire \u_shift_reg/N299 ;
wire \u_shift_reg/N300 ;
wire \u_shift_reg/N301 ;
wire \u_shift_reg/N302 ;
wire \u_shift_reg/N303 ;
wire \u_shift_reg/N304 ;
wire \u_shift_reg/N305 ;
wire [6:0] \u_shift_reg/lb3_q[4][2] ;
wire \u_shift_reg/N306 ;
wire \u_shift_reg/N307 ;
wire \u_shift_reg/N308 ;
wire \u_shift_reg/N309 ;
wire \u_shift_reg/N310 ;
wire \u_shift_reg/N311 ;
wire \u_shift_reg/N312 ;
wire [6:0] \u_shift_reg/lb3_q[4][1] ;
wire \u_shift_reg/N313 ;
wire \u_shift_reg/N314 ;
wire \u_shift_reg/N315 ;
wire \u_shift_reg/N316 ;
wire \u_shift_reg/N317 ;
wire \u_shift_reg/N318 ;
wire \u_shift_reg/N319 ;
wire [6:0] \u_shift_reg/lb3_q[4][0] ;
wire \u_shift_reg/N320 ;
wire \u_shift_reg/N321 ;
wire \u_shift_reg/N322 ;
wire \u_shift_reg/N323 ;
wire \u_shift_reg/N324 ;
wire \u_shift_reg/N325 ;
wire \u_shift_reg/N326 ;
wire [6:0] \u_shift_reg/lb3_q[3][4] ;
wire \u_shift_reg/N327 ;
wire \u_shift_reg/N328 ;
wire \u_shift_reg/N329 ;
wire \u_shift_reg/N330 ;
wire \u_shift_reg/N331 ;
wire \u_shift_reg/N332 ;
wire \u_shift_reg/N333 ;
wire [6:0] \u_shift_reg/lb3_q[3][3] ;
wire \u_shift_reg/N334 ;
wire \u_shift_reg/N335 ;
wire \u_shift_reg/N336 ;
wire \u_shift_reg/N337 ;
wire \u_shift_reg/N338 ;
wire \u_shift_reg/N339 ;
wire \u_shift_reg/N340 ;
wire [6:0] \u_shift_reg/lb3_q[3][2] ;
wire \u_shift_reg/N341 ;
wire \u_shift_reg/N342 ;
wire \u_shift_reg/N343 ;
wire \u_shift_reg/N344 ;
wire \u_shift_reg/N345 ;
wire \u_shift_reg/N346 ;
wire \u_shift_reg/N347 ;
wire [6:0] \u_shift_reg/lb3_q[3][1] ;
wire \u_shift_reg/N348 ;
wire \u_shift_reg/N349 ;
wire \u_shift_reg/N350 ;
wire \u_shift_reg/N351 ;
wire \u_shift_reg/N352 ;
wire \u_shift_reg/N353 ;
wire \u_shift_reg/N354 ;
wire [6:0] \u_shift_reg/lb3_q[3][0] ;
wire \u_shift_reg/N355 ;
wire \u_shift_reg/N356 ;
wire \u_shift_reg/N357 ;
wire \u_shift_reg/N358 ;
wire \u_shift_reg/N359 ;
wire \u_shift_reg/N360 ;
wire \u_shift_reg/N361 ;
wire [6:0] \u_shift_reg/lb3_q[2][4] ;
wire \u_shift_reg/N362 ;
wire \u_shift_reg/N363 ;
wire \u_shift_reg/N364 ;
wire \u_shift_reg/N365 ;
wire \u_shift_reg/N366 ;
wire \u_shift_reg/N367 ;
wire \u_shift_reg/N368 ;
wire [6:0] \u_shift_reg/lb3_q[2][3] ;
wire \u_shift_reg/N369 ;
wire \u_shift_reg/N370 ;
wire \u_shift_reg/N371 ;
wire \u_shift_reg/N372 ;
wire \u_shift_reg/N373 ;
wire \u_shift_reg/N374 ;
wire \u_shift_reg/N375 ;
wire [6:0] \u_shift_reg/lb3_q[2][2] ;
wire \u_shift_reg/N376 ;
wire \u_shift_reg/N377 ;
wire \u_shift_reg/N378 ;
wire \u_shift_reg/N379 ;
wire \u_shift_reg/N380 ;
wire \u_shift_reg/N381 ;
wire \u_shift_reg/N382 ;
wire [6:0] \u_shift_reg/lb3_q[2][1] ;
wire \u_shift_reg/N383 ;
wire ctmn_15573 ;
wire \u_shift_reg/N385 ;
wire \u_shift_reg/N386 ;
wire \u_shift_reg/N387 ;
wire \u_shift_reg/N388 ;
wire \u_shift_reg/N389 ;
wire \u_shift_reg/N390 ;
wire [6:0] \u_shift_reg/lb3_q[2][0] ;
wire \u_shift_reg/N391 ;
wire \u_shift_reg/N392 ;
wire \u_shift_reg/N393 ;
wire \u_shift_reg/N394 ;
wire \u_shift_reg/N395 ;
wire \u_shift_reg/N396 ;
wire \u_shift_reg/N397 ;
wire [6:0] \u_shift_reg/lb3_q[1][4] ;
wire \u_shift_reg/N398 ;
wire \u_shift_reg/N399 ;
wire \u_shift_reg/N400 ;
wire \u_shift_reg/N401 ;
wire \u_shift_reg/N402 ;
wire \u_shift_reg/N403 ;
wire \u_shift_reg/N404 ;
wire [6:0] \u_shift_reg/lb3_q[1][3] ;
wire \u_shift_reg/N405 ;
wire \u_shift_reg/N406 ;
wire \u_shift_reg/N407 ;
wire \u_shift_reg/N408 ;
wire \u_shift_reg/N409 ;
wire \u_shift_reg/N410 ;
wire \u_shift_reg/N411 ;
wire [6:0] \u_shift_reg/lb3_q[1][2] ;
wire \u_shift_reg/N412 ;
wire \u_shift_reg/N413 ;
wire \u_shift_reg/N414 ;
wire \u_shift_reg/N415 ;
wire \u_shift_reg/N416 ;
wire \u_shift_reg/N417 ;
wire \u_shift_reg/N418 ;
wire [6:0] \u_shift_reg/lb3_q[1][1] ;
wire \u_shift_reg/N419 ;
wire \u_shift_reg/N420 ;
wire \u_shift_reg/N421 ;
wire \u_shift_reg/N422 ;
wire \u_shift_reg/N423 ;
wire \u_shift_reg/N424 ;
wire \u_shift_reg/N425 ;
wire [6:0] \u_shift_reg/lb3_q[1][0] ;
wire \u_shift_reg/N426 ;
wire \u_shift_reg/N427 ;
wire \u_shift_reg/N428 ;
wire \u_shift_reg/N429 ;
wire \u_shift_reg/N430 ;
wire \u_shift_reg/N431 ;
wire \u_shift_reg/N432 ;
wire [6:0] \u_shift_reg/lb3_q[0][4] ;
wire \u_shift_reg/N433 ;
wire \u_shift_reg/N434 ;
wire \u_shift_reg/N435 ;
wire \u_shift_reg/N436 ;
wire \u_shift_reg/N437 ;
wire \u_shift_reg/N438 ;
wire \u_shift_reg/N439 ;
wire [6:0] \u_shift_reg/lb3_q[0][3] ;
wire \u_shift_reg/N440 ;
wire \u_shift_reg/N441 ;
wire \u_shift_reg/N442 ;
wire \u_shift_reg/N443 ;
wire \u_shift_reg/N444 ;
wire \u_shift_reg/N445 ;
wire \u_shift_reg/N446 ;
wire [6:0] \u_shift_reg/lb3_q[0][2] ;
wire \u_shift_reg/N447 ;
wire \u_shift_reg/N448 ;
wire \u_shift_reg/N449 ;
wire \u_shift_reg/N450 ;
wire \u_shift_reg/N451 ;
wire \u_shift_reg/N452 ;
wire \u_shift_reg/N453 ;
wire [6:0] \u_shift_reg/lb3_q[0][1] ;
wire \u_shift_reg/N454 ;
wire \u_shift_reg/N455 ;
wire \u_shift_reg/N456 ;
wire \u_shift_reg/N457 ;
wire \u_shift_reg/N458 ;
wire \u_shift_reg/N459 ;
wire \u_shift_reg/N460 ;
wire [6:0] \u_shift_reg/lb3_q[0][0] ;
wire \u_shift_reg/N461 ;
wire \u_shift_reg/N462 ;
wire \u_shift_reg/N463 ;
wire \u_shift_reg/N464 ;
wire \u_shift_reg/N465 ;
wire \u_shift_reg/N466 ;
wire phfnn_1633 ;
wire ctmn_15574 ;
wire phfnn_1635 ;
wire ctmn_15575 ;
wire \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_16 ;
wire ctmn_15576 ;
wire phfnn_1636 ;
wire ctmn_15577 ;
wire ctmn_15578 ;
wire ctmn_15579 ;
wire phfnn_1746 ;
wire ctmn_15581 ;
wire ctmn_15582 ;
wire ctmn_15583 ;
wire phfnn_1765 ;
wire phfnn_1637 ;
wire ctmn_15585 ;
wire ctmn_15586 ;
wire ctmn_15587 ;
wire ctmn_15588 ;
wire ctmn_15589 ;
wire ctmn_15590 ;
wire ctmn_15591 ;
wire \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_32 ;
wire \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_31 ;
wire \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_27 ;
wire \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_28 ;
wire \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_39 ;
wire \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_35 ;
wire \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_36 ;
wire \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_33 ;
wire ctmn_15592 ;
wire ctmn_15593 ;
wire ctmn_15594 ;
wire ctmn_15595 ;
wire phfnn_1693 ;
wire ctmn_15597 ;
wire ctmn_15598 ;
wire ctmn_15599 ;
wire ctmn_15600 ;
wire ctmn_15601 ;
wire ctmn_15602 ;
wire ctmn_15603 ;
wire phfnn_1638 ;
wire phfnn_1640 ;
wire ctmn_15606 ;
wire ctmn_15607 ;
wire ctmn_15608 ;
wire phfnn_1641 ;
wire ctmn_15610 ;
wire ctmn_15611 ;
wire ctmn_15612 ;
wire phfnn_1728 ;
wire ctmn_15614 ;
wire phfnn_1689 ;
wire ctmn_15616 ;
wire phfnn_1644 ;
wire ctmn_15618 ;
wire ctmn_15619 ;
wire phfnn_1727 ;
wire ctmn_15621 ;
wire ctmn_15622 ;
wire ctmn_15623 ;
wire ctmn_15624 ;
wire ctmn_15625 ;
wire ctmn_15626 ;
wire tmp_net1853 ;
wire ctmn_15628 ;
wire ctmn_15629 ;
wire ctmn_15630 ;
wire ctmn_15631 ;
wire ctmn_15633 ;
wire ctmn_15634 ;
wire ctmn_15635 ;
wire ctmn_15636 ;
wire ctmn_15637 ;
wire phfnn_1685 ;
wire ctmn_15639 ;
wire ctmn_15640 ;
wire phfnn_1669 ;
wire ctmn_15642 ;
wire ctmn_15643 ;
wire ctmn_15644 ;
wire ctmn_15645 ;
wire phfnn_1643 ;
wire ctmn_15647 ;
wire ctmn_15648 ;
wire ctmn_15649 ;
wire ctmn_15650 ;
wire ctmn_15651 ;
wire ctmn_15652 ;
wire ctmn_15653 ;
wire ctmn_15654 ;
wire ctmn_15655 ;
wire ctmn_15656 ;
wire ctmn_15657 ;
wire ctmn_15658 ;
wire ctmn_15659 ;
wire ctmn_15660 ;
wire ctmn_15661 ;
wire phfnn_1708 ;
wire ctmn_15663 ;
wire phfnn_1646 ;
wire HFSNET_20 ;
wire phfnn_1648 ;
wire phfnn_1649 ;
wire phfnn_1650 ;
wire ctmn_15664 ;
wire ctmn_15665 ;
wire ctmn_15666 ;
wire phfnn_1753 ;
wire ctmn_15668 ;
wire ctmn_15669 ;
wire ctmn_15670 ;
wire phfnn_1707 ;
wire phfnn_1651 ;
wire ctmn_15672 ;
wire ctmn_15673 ;
wire ctmn_15674 ;
wire phfnn_1741 ;
wire HFSNET_8 ;
wire phfnn_1710 ;
wire ctmn_15678 ;
wire ctmn_15679 ;
wire ctmn_15680 ;
wire ctmn_15681 ;
wire ctmn_15682 ;
wire ctmn_15683 ;
wire phfnn_1795 ;
wire ctmn_15685 ;
wire ctmn_15686 ;
wire ctmn_15687 ;
wire phfnn_1776 ;
wire ctmn_15689 ;
wire ctmn_15690 ;
wire phfnn_1742 ;
wire ctmn_15692 ;
wire ctmn_15693 ;
wire ctmn_15694 ;
wire ctmn_15695 ;
wire ctmn_15696 ;
wire ctmn_15697 ;
wire ctmn_15698 ;
wire ctmn_15699 ;
wire ctmn_15700 ;
wire ctmn_15701 ;
wire ctmn_15702 ;
wire ctmn_15703 ;
wire ctmn_15704 ;
wire ctmn_15154 ;
wire phfnn_1652 ;
wire ctmn_15705 ;
wire ctmn_15706 ;
wire ctmn_15707 ;
wire ctmn_15708 ;
wire ctmn_15709 ;
wire ctmn_15710 ;
wire ctmn_15711 ;
wire ctmn_15712 ;
wire ctmn_15713 ;
wire phfnn_1757 ;
wire phfnn_1744 ;
wire ctmn_16196_CDR1 ;
wire ctmn_15716 ;
wire ctmn_15189 ;
wire ctmn_15717 ;
wire ZCTSNET_28 ;
wire ctmn_15179 ;
wire ctmn_15173 ;
wire ctmn_15180 ;
wire ctmn_15181 ;
wire phfnn_1794 ;
wire ctmn_15183 ;
wire ctmn_15184 ;
wire ctmn_15185 ;
wire phfnn_1807 ;
wire ctmn_15187 ;
wire ctmn_15188 ;
wire ctmn_15190 ;
wire ctmn_15194 ;
wire ctmn_15195 ;
wire ctmn_15718 ;
wire phfnn_1752 ;
wire ctmn_15720 ;
wire ctmn_15721 ;
wire ctmn_15722 ;
wire ctmn_15723 ;
wire ctmn_15724 ;
wire ctmn_15725 ;
wire ctmn_15726 ;
wire ctmn_15727 ;
wire ctmn_15728 ;
wire ctmn_15729 ;
wire ctmn_15730 ;
wire phfnn_1715 ;
wire phfnn_1670 ;
wire ctmn_15733 ;
wire ctmn_15734 ;
wire ctmn_15735 ;
wire ctmn_15736 ;
wire ctmn_15737 ;
wire phfnn_1663 ;
wire phfnn_1672 ;
wire phfnn_1673 ;
wire phfnn_1674 ;
wire phfnn_1675 ;
wire phfnn_1686 ;
wire phfnn_1691 ;
wire phfnn_1700 ;
wire phfnn_1712 ;
wire ctmn_15739 ;
wire ctmn_15740 ;
wire phfnn_1705 ;
wire ctmn_15742 ;
wire ctmn_15743 ;
wire ctmn_15744 ;
wire ctmn_15745 ;
wire ctmn_15746 ;
wire ctmn_15747 ;
wire phfnn_1701 ;
wire ctmn_16197_CDR1 ;
wire ctmn_15749 ;
wire ctmn_15750 ;
wire ctmn_15751 ;
wire ctmn_15752 ;
wire ctmn_16125 ;
wire ctmn_15753 ;
wire ctmn_16126 ;
wire ctmn_15754 ;
wire ctmn_15755 ;
wire ctmn_15756 ;
wire ctmn_15757 ;
wire ctmn_15758 ;
wire ctmn_15759 ;
wire ctmn_15760 ;
wire ctmn_15761 ;
wire ctmn_15762 ;
wire phfnn_1703 ;
wire ctmn_15764 ;
wire phfnn_1704 ;
wire ctmn_15766 ;
wire ctmn_16198 ;
wire ctmn_16251_CDR1 ;
wire ctmn_16304_CDR1 ;
wire \u_folded_mac/N7 ;
wire \u_folded_mac/N8 ;
wire \u_folded_mac/N9 ;
wire \u_folded_mac/N10 ;
wire \u_folded_mac/N11 ;
wire \u_folded_mac/N12 ;
wire \u_folded_mac/N13 ;
wire \u_folded_mac/N14 ;
wire \u_folded_mac/N15 ;
wire \u_folded_mac/N16 ;
wire \u_folded_mac/N17 ;
wire \u_folded_mac/N18 ;
wire \u_folded_mac/N19 ;
wire \u_folded_mac/N20 ;
wire \u_folded_mac/N21 ;
wire \u_folded_mac/N22 ;
wire \u_folded_mac/N23 ;
wire \u_folded_mac/N24 ;
wire \u_folded_mac/N25 ;
wire \u_folded_mac/N26 ;
wire \u_folded_mac/N27 ;
wire \u_folded_mac/N28 ;
wire ctmn_16357 ;
wire ctmn_16411 ;
wire ctmn_16465 ;
wire ctmn_16519 ;
wire ctmn_16629_CDR1 ;
wire ctmn_16199_CDR1 ;
wire ctmn_16252_CDR1 ;
wire ctmn_16305_CDR1 ;
wire ctmn_16358_CDR1 ;
wire [6:0] \u_folded_mac/trk3_q[15] ;
wire \u_folded_mac/N31 ;
wire ctmn_16412_CDR1 ;
wire [6:0] \u_folded_mac/trk3_q[14] ;
wire \u_folded_mac/N33 ;
wire \u_folded_mac/N34 ;
wire [6:0] \u_folded_mac/trk3_q[13] ;
wire \u_folded_mac/N35 ;
wire [6:0] \u_folded_mac/trk3_q[12] ;
wire \u_folded_mac/N36 ;
wire [6:0] \u_folded_mac/trk3_q[11] ;
wire ctmn_16466_CDR1 ;
wire [6:0] \u_folded_mac/trk3_q[10] ;
wire ctmn_16520_CDR1 ;
wire \u_folded_mac/N39 ;
wire \u_folded_mac/N40 ;
wire [6:0] \u_folded_mac/trk3_q[9] ;
wire \u_folded_mac/N41 ;
wire [6:0] \u_folded_mac/trk3_q[8] ;
wire ctmn_16630_CDR1 ;
wire [6:0] \u_folded_mac/trk3_q[7] ;
wire \u_folded_mac/N43 ;
wire \u_folded_mac/N44 ;
wire [6:0] \u_folded_mac/trk3_q[6] ;
wire \u_folded_mac/N45 ;
wire [6:0] \u_folded_mac/trk3_q[5] ;
wire \u_folded_mac/N46 ;
wire [6:0] \u_folded_mac/trk3_q[4] ;
wire ctmn_16200 ;
wire [6:0] \u_folded_mac/trk3_q[3] ;
wire ctmn_16253_CDR1 ;
wire \u_folded_mac/N49 ;
wire \u_folded_mac/N50 ;
wire [6:0] \u_folded_mac/trk3_q[2] ;
wire ctmn_16306_CDR1 ;
wire [6:0] \u_folded_mac/trk3_q[1] ;
wire \u_folded_mac/N52 ;
wire \u_folded_mac/N53 ;
wire [6:0] \u_folded_mac/trk3_q[0] ;
wire [6:0] \u_folded_mac/trk1_q[3] ;
wire [6:1] \u_folded_mac/trk1_q[2] ;
wire phfnn_1706 ;
wire phfnn_1713 ;
wire phfnn_1714 ;
wire [6:0] \u_folded_mac/trk1_q[1] ;
wire [6:1] \u_folded_mac/trk1_q[0] ;
wire phfnn_1716 ;
wire phfnn_1717 ;
wire phfnn_1718 ;
wire [6:0] \u_folded_mac/trk2_q[7] ;
wire [6:0] \u_folded_mac/trk2_q[6] ;
wire [6:0] \u_folded_mac/trk2_q[5] ;
wire [6:0] \u_folded_mac/trk2_q[4] ;
wire [6:0] \u_folded_mac/trk2_q[3] ;
wire [6:0] \u_folded_mac/trk2_q[2] ;
wire [6:0] \u_folded_mac/trk2_q[1] ;
wire [6:0] \u_folded_mac/trk2_q[0] ;
wire \u_folded_mac/N54 ;
wire ctmn_16359_CDR1 ;
wire ctmn_16413_CDR1 ;
wire ctmn_16467_CDR1 ;
wire ctmn_16521_CDR1 ;
wire ctmn_16631_CDR1 ;
wire ctmn_16201_CDR1 ;
wire ctmn_16254_CDR1 ;
wire ctmn_16307_CDR1 ;
wire ctmn_16360_CDR1 ;
wire ctmn_16414_CDR1 ;
wire ctmn_16468_CDR1 ;
wire ctmn_16522_CDR1 ;
wire ctmn_16632_CDR1 ;
wire \u_folded_mac/N68 ;
wire \u_folded_mac/N69 ;
wire \u_folded_mac/N70 ;
wire \u_folded_mac/N71 ;
wire \u_folded_mac/N72 ;
wire \u_folded_mac/N73 ;
wire \u_folded_mac/N74 ;
wire \u_folded_mac/N75 ;
wire \u_folded_mac/N76 ;
wire \u_folded_mac/N77 ;
wire \u_folded_mac/N78 ;
wire \u_folded_mac/N79 ;
wire \u_folded_mac/N80 ;
wire \u_folded_mac/N81 ;
wire \u_folded_mac/N82 ;
wire ctmn_15767 ;
wire ctmn_15768 ;
wire [7:0] \u_folded_mac/op_a ;
wire [7:0] \u_folded_mac/op_w ;
wire phfnn_1719 ;
wire ZCTSNET_29 ;
wire HFSNET_30 ;
wire phfnn_1722 ;
wire phfnn_1723 ;
wire HFSNET_14 ;
wire phfnn_1730 ;
wire phfnn_1733 ;
wire phfnn_1735 ;
wire HFSNET_24 ;
wire phfnn_1737 ;
wire phfnn_1738 ;
wire ZCTSNET_30 ;
wire phfnn_1747 ;
wire phfnn_1748 ;
wire phfnn_1750 ;
wire phfnn_1815 ;
wire [20:1] \u_folded_mac/acc_base ;
wire phfnn_1751 ;
wire phfnn_1754 ;
wire phfnn_1756 ;
wire phfnn_1758 ;
wire phfnn_1760 ;
wire phfnn_1762 ;
wire phfnn_1770 ;
wire phfnn_1771 ;
wire phfnn_1772 ;
wire phfnn_1773 ;
wire phfnn_1775 ;
wire phfnn_1778 ;
wire HFSNET_19 ;
wire phfnn_1784 ;
wire phfnn_1785 ;
wire phfnn_1786 ;
wire phfnn_1791 ;
wire phfnn_1793 ;
wire phfnn_1799 ;
wire phfnn_1802 ;
wire phfnn_1803 ;
wire \u_folded_mac/N85 ;
wire \u_folded_mac/N86 ;
wire \u_folded_mac/N87 ;
wire \u_folded_mac/N88 ;
wire \u_folded_mac/N89 ;
wire \u_folded_mac/N90 ;
wire \u_folded_mac/N91 ;
wire \u_folded_mac/N92 ;
wire \u_folded_mac/N93 ;
wire \u_folded_mac/N94 ;
wire \u_folded_mac/N95 ;
wire \u_folded_mac/N96 ;
wire \u_folded_mac/N97 ;
wire \u_folded_mac/N98 ;
wire \u_folded_mac/N99 ;
wire \u_folded_mac/N100 ;
wire \u_folded_mac/N101 ;
wire \u_folded_mac/N102 ;
wire \u_folded_mac/N103 ;
wire \u_folded_mac/N104 ;
wire \u_folded_mac/N105 ;
wire \u_folded_mac/N106 ;
wire \u_folded_mac/N107 ;
wire \u_folded_mac/N108 ;
wire \u_folded_mac/N109 ;
wire \u_folded_mac/N110 ;
wire ctmn_15769 ;
wire ctmn_15770 ;
wire ctmn_15771 ;
wire ctmn_15772 ;
wire ctmn_15773 ;
wire ctmn_16255 ;
wire ctmn_16308 ;
wire ctmn_16361 ;
wire ctmn_16415 ;
wire ctmn_16469 ;
wire ctmn_16523 ;
wire ctmn_16633 ;
wire ctmn_16256_CDR1 ;
wire ctmn_16309_CDR1 ;
wire ctmn_16362_CDR1 ;
wire ctmn_16416_CDR1 ;
wire ctmn_16470_CDR1 ;
wire ctmn_16524_CDR1 ;
wire ctmn_16634_CDR1 ;
wire ctmn_16257_CDR1 ;
wire ctmn_16310_CDR1 ;
wire ctmn_16363_CDR1 ;
wire ctmn_16417_CDR1 ;
wire ctmn_16471_CDR1 ;
wire ctmn_16525_CDR1 ;
wire ctmn_16635_CDR1 ;
wire ctmn_15774 ;
wire ZCTSNET_31 ;
wire phfnn_1805 ;
wire ctmn_15777 ;
wire phfnn_1806 ;
wire ctmn_15779 ;
wire ctmn_15780 ;
wire ctmn_15781 ;
wire ctmn_15782 ;
wire phfnn_1810 ;
wire phfnn_1814 ;
wire phfnn_1817 ;
wire ctmn_15786 ;
wire ZCTSNET_32 ;
wire ctmn_15788 ;
wire ctmn_15789 ;
wire phfnn_1818 ;
wire ctmn_15791 ;
wire ctmn_15792 ;
wire ctmn_15793 ;
wire ctmn_16258_CDR1 ;
wire ctmn_16311_CDR1 ;
wire ctmn_16364_CDR1 ;
wire ctmn_16418_CDR1 ;
wire ctmn_16472_CDR1 ;
wire ctmn_16526_CDR1 ;
wire ctmn_16636_CDR1 ;
wire ctmn_16259 ;
wire ctmn_16312 ;
wire ctmn_16365_CDR1 ;
wire ctmn_16127 ;
wire ctmn_15794 ;
wire HFSNET_9 ;
wire tmp_net1854 ;
wire ZCTSNET_33 ;
wire HFSNET_36 ;
wire HFSNET_38 ;
wire HFSNET_40 ;
wire HFSNET_32 ;
wire tmp_net1856 ;
wire N1845 ;
wire N1846 ;
wire N1847 ;
wire N1848 ;
wire HFSNET_13 ;
wire HFSNET_16 ;
wire HFSNET_18 ;
wire HFSNET_21 ;
wire ctmn_16128 ;
wire ctmn_15795 ;
wire ctmn_15796 ;
wire ctmn_15797 ;
wire ctmn_15798 ;
wire ctmn_15799 ;
wire ctmn_15800 ;
wire ctmn_15801 ;
wire ctmn_15802 ;
wire ctmn_16419_CDR1 ;
wire ctmn_16473_CDR1 ;
wire ctmn_16527_CDR1 ;
wire ctmn_16637_CDR1 ;
wire ctmn_16260 ;
wire ctmn_16313 ;
wire ctmn_16366_CDR1 ;
wire ctmn_16420_CDR1 ;
wire ctmn_16474_CDR1 ;
wire ctmn_16528_CDR1 ;
wire ctmn_16638 ;
wire ctmn_16261_CDR1 ;
wire ctmn_16314_CDR1 ;
wire ctmn_16367_CDR1 ;
wire ctmn_16421_CDR1 ;
wire ctmn_16475_CDR1 ;
wire ctmn_16529_CDR1 ;
wire ctmn_16639_CDR1 ;
wire ctmn_16262_CDR1 ;
wire ctmn_16315_CDR1 ;
wire ctmn_16368_CDR1 ;
wire ctmn_16422_CDR1 ;
wire ctmn_16476_CDR1 ;
wire ctmn_16530_CDR1 ;
wire ctmn_16640_CDR1 ;
wire ctmn_16263_CDR1 ;
wire ctmn_16316_CDR1 ;
wire ctmn_16369_CDR1 ;
wire ctmn_15803 ;
wire ctmn_15804 ;
wire ctmn_15805 ;
wire ctmn_15806 ;
wire ctmn_15807 ;
wire ctmn_15808 ;
wire ctmn_15809 ;
wire ctmn_15810 ;
wire HFSNET_23 ;
wire ctmn_15812 ;
wire HFSNET_25 ;
wire ctmn_15814 ;
wire ctmn_16202_CDR1 ;
wire ctmn_16129 ;
wire ctmn_16050_CDR1 ;
wire ctmn_16130 ;
wire ctmn_15815 ;
wire ctmn_15816 ;
wire ctmn_15817 ;
wire HFSNET_27 ;
wire ctmn_15819 ;
wire ctmn_15820 ;
wire ctmn_15821 ;
wire ctmn_15822 ;
wire ctmn_15823 ;
wire ctmn_16203_CDR1 ;
wire ctmn_15824 ;
wire ctmn_15825 ;
wire ctmn_15826_CDR1 ;
wire HFSNET_28 ;
wire ctmn_15828_CDR1 ;
wire ctmn_15829 ;
wire ctmn_15830 ;
wire ctmn_15831 ;
wire HFSNET_31 ;
wire ctmn_15833 ;
wire ctmn_16131 ;
wire ctmn_15834 ;
wire ctmn_15835 ;
wire ctmn_16204_CDR1 ;
wire ctmn_15836 ;
wire ctmn_15837 ;
wire ctmn_15838 ;
wire tmp_net1857 ;
wire ctmn_15840 ;
wire ctmn_16205 ;
wire ctmn_15868 ;
wire ctmn_15841 ;
wire ctmn_15842 ;
wire ctmn_15843 ;
wire ctmn_15844 ;
wire HFSNET_35 ;
wire ctmn_16132 ;
wire ctmn_15846 ;
wire ctmn_15962_CDR1 ;
wire ctmn_15847 ;
wire ctmn_15848 ;
wire tmp_net1858 ;
wire ctmn_15850 ;
wire ctmn_15851 ;
wire ctmn_15852 ;
wire ctmn_15853 ;
wire ctmn_15854 ;
wire ctmn_15855 ;
wire ctmn_15856 ;
wire ctmn_15857 ;
wire ctmn_15858 ;
wire tmp_net1859 ;
wire ctmn_15869 ;
wire ctmn_15860 ;
wire ctmn_15870 ;
wire tmp_net1860 ;
wire ctmn_16207_CDR1 ;
wire HFSNET_43 ;
wire ctmn_16133 ;
wire ctmn_15861 ;
wire ctmn_15862 ;
wire HFSNET_45 ;
wire ctmn_15864 ;
wire ctmn_15865 ;
wire ctmn_15866 ;
wire ctmn_15867 ;
wire ctmn_15871 ;
wire ctmn_15872 ;
wire ctmn_15873 ;
wire ctmn_15874 ;
wire ctmn_15875 ;
wire ctmn_15876 ;
wire ctmn_15877 ;
wire ctmn_15878 ;
wire ctmn_15879 ;
wire ctmn_15880 ;
wire ctmn_15881 ;
wire ctmn_16264_CDR1 ;
wire ctmn_15882 ;
wire ctmn_16265_CDR1 ;
wire ctmn_15883 ;
wire ctmn_16266_CDR1 ;
wire tmp_net1874 ;
wire ctmn_16267_CDR1 ;
wire ctmn_15885 ;
wire ctmn_16268_CDR1 ;
wire tmp_net1861 ;
wire HFSNET_48 ;
wire HFSNET_49 ;
wire HFSNET_50 ;
wire HFSNET_51 ;
wire HFSNET_52 ;
wire HFSNET_53 ;
wire HFSNET_54 ;
wire ctmn_15886 ;
wire ctmn_16269_CDR1 ;
wire ctmn_15887 ;
wire ctmn_16270_CDR1 ;
wire ctmn_15888 ;
wire ctmn_16271_CDR1 ;
wire ctmn_15889 ;
wire ctmn_16272_CDR1 ;
wire ctmn_15890 ;
wire ctmn_16273_CDR1 ;
wire ctmn_15891 ;
wire ctmn_16274_CDR1 ;
wire ctmn_15892 ;
wire ctmn_16275_CDR1 ;
wire ctmn_15893 ;
wire ctmn_16276_CDR1 ;
wire ctmn_15894 ;
wire ctmn_16277_CDR1 ;
wire ctmn_15895 ;
wire ctmn_16278_CDR1 ;
wire ctmn_15896 ;
wire ctmn_16279_CDR1 ;
wire ctmn_15897 ;
wire ctmn_15898 ;
wire ctmn_15899 ;
wire ctmn_15900 ;
wire ctmn_15901 ;
wire ctmn_15902 ;
wire ctmn_15903 ;
wire ctmn_15904 ;
wire ctmn_15905 ;
wire ctmn_15906 ;
wire ctmn_15907 ;
wire HFSNET_55 ;
wire ctmn_15909 ;
wire ctmn_15910 ;
wire ctmn_15911 ;
wire ctmn_15912 ;
wire ctmn_15913 ;
wire ctmn_16641_CDR1 ;
wire ctmn_15914 ;
wire ctmn_15915 ;
wire ctmn_15916 ;
wire ctmn_15917 ;
wire ctmn_15918 ;
wire ctmn_15919 ;
wire ctmn_15920 ;
wire ctmn_15921 ;
wire ctmn_15922 ;
wire ctmn_15923 ;
wire ctmn_15924 ;
wire ctmn_15925 ;
wire ctmn_15926 ;
wire ctmn_15927 ;
wire ctmn_15928 ;
wire HFSNET_56 ;
wire ctmn_15930 ;
wire ctmn_15931 ;
wire HFSNET_57 ;
wire ctmn_15933 ;
wire ctmn_15934 ;
wire ctmn_15935 ;
wire ctmn_15936 ;
wire ctmn_15937 ;
wire ctmn_15938 ;
wire ctmn_15939 ;
wire ctmn_15940 ;
wire ctmn_15941 ;
wire ctmn_15942 ;
wire ctmn_15943 ;
wire ctmn_15944 ;
wire ctmn_15945 ;
wire ctmn_15946 ;
wire ctmn_15947 ;
wire ctmn_15948 ;
wire ctmn_15949 ;
wire ctmn_15950 ;
wire ctmn_15951 ;
wire ctmn_15952 ;
wire ctmn_15953 ;
wire ctmn_15954 ;
wire ctmn_15955 ;
wire ctmn_15956 ;
wire ctmn_15957 ;
wire ctmn_15958 ;
wire ctmn_15959 ;
wire ctmn_15960 ;
wire ctmn_15961 ;
wire ctmn_15963_CDR1 ;
wire ctmn_15964 ;
wire ctmn_15965_CDR1 ;
wire ctmn_15966_CDR1 ;
wire ctmn_15967_CDR1 ;
wire ctmn_15968_CDR1 ;
wire ctmn_15969 ;
wire ctmn_15970 ;
wire ctmn_15971 ;
wire ctmn_15972 ;
wire ctmn_15973 ;
wire ctmn_15974 ;
wire HFSNET_58 ;
wire ctmn_15976_CDR1 ;
wire tmp_net1875 ;
wire ctmn_16642_CDR1 ;
wire ctmn_16643 ;
wire ctmn_16644_CDR1 ;
wire ctmn_16645 ;
wire ctmn_16646_CDR1 ;
wire ctmn_16647 ;
wire ctmn_16648 ;
wire ctmn_16649 ;
wire ctmn_16052 ;
wire ctmn_16650 ;
wire ctmn_16208_CDR1 ;
wire ctmn_16651 ;
wire ctmn_16652 ;
wire ctmn_16653_CDR1 ;
wire ctmn_16209_CDR1 ;
wire ctmn_16654 ;
wire ctmn_16655 ;
wire ctmn_16656 ;
wire ctmn_16210 ;
wire ctmn_16211_CDR1 ;
wire ctmn_16657_CDR1 ;
wire ctmn_16658 ;
wire ctmn_16212_CDR1 ;
wire ctmn_16659 ;
wire ctmn_16660 ;
wire ctmn_16661_CDR1 ;
wire ctmn_16213_CDR1 ;
wire ctmn_16214_CDR1 ;
wire ctmn_16215_CDR1 ;
wire ctmn_16662_CDR1 ;
wire ctmn_16663 ;
wire ctmn_16216_CDR1 ;
wire ctmn_16664 ;
wire ctmn_16665 ;
wire ctmn_16666 ;
wire N7342 ;
wire ctmn_16217_CDR1 ;
wire ctmn_16218_CDR1 ;
wire ctmn_16667 ;
wire HFSNET_59 ;
wire ctmn_15979 ;
wire ctmn_15980_CDR1 ;
wire ctmn_16668 ;
wire ctmn_15981_CDR1 ;
wire ctmn_16669 ;
wire ctmn_15982 ;
wire ctmn_15983 ;
wire ctmn_16670 ;
wire ctmn_16671 ;
wire ctmn_16672 ;
wire ctmn_15984 ;
wire ctmn_15985 ;
wire ctmn_16053 ;
wire ctmn_15986 ;
wire ctmn_15987 ;
wire ctmn_15988 ;
wire ctmn_16673 ;
wire ctmn_16674 ;
wire HFSNET_60 ;
wire ctmn_15990 ;
wire ctmn_16675 ;
wire ctmn_16676 ;
wire ctmn_15991 ;
wire ctmn_16677 ;
wire ctmn_16678 ;
wire ctmn_16679 ;
wire ctmn_16680 ;
wire ctmn_16681 ;
wire N7343 ;
wire N7344 ;
wire ctmn_16682 ;
wire ctmn_16683 ;
wire ctmn_16684_CDR1 ;
wire ctmn_16219_CDR1 ;
wire ctmn_16685_CDR1 ;
wire ctmn_16686_CDR1 ;
wire ctmn_16687_CDR1 ;
wire ctmn_16220_CDR1 ;
wire ctmn_16688 ;
wire HFSNET_61 ;
wire ctmn_16222_CDR1 ;
wire ctmn_15992 ;
wire ctmn_16223_CDR1 ;
wire ctmn_15993 ;
wire ctmn_15994 ;
wire ctmn_16134 ;
wire ctmn_16689_CDR1 ;
wire ctmn_16135 ;
wire ctmn_16136 ;
wire ctmn_15995 ;
wire ctmn_16137 ;
wire ctmn_15996 ;
wire ctmn_16690_CDR1 ;
wire ctmn_16691 ;
wire ctmn_16138 ;
wire ctmn_15997 ;
wire ctmn_16692_CDR1 ;
wire ctmn_15998 ;
wire ctmn_15999 ;
wire ctmn_16000 ;
wire ctmn_16001 ;
wire ctmn_16139 ;
wire ctmn_16002 ;
wire ctmn_16003 ;
wire ctmn_16004 ;
wire HFSNET_62 ;
wire ctmn_16006 ;
wire ctmn_16007 ;
wire ctmn_16008 ;
wire ctmn_16009 ;
wire ctmn_16054_CDR1 ;
wire ctmn_16010 ;
wire HFSNET_63 ;
wire ctmn_16011 ;
wire ctmn_16056 ;
wire ctmn_16057_CDR1 ;
wire ctmn_16012 ;
wire ctmn_16058 ;
wire ctmn_16013 ;
wire HFSNET_64 ;
wire ctmn_16014 ;
wire ctmn_16015 ;
wire ctmn_16016 ;
wire ctmn_16017 ;
wire ctmn_16018 ;
wire ctmn_16019 ;
wire ctmn_16020 ;
wire ctmn_16140 ;
wire ctmn_16224_CDR1 ;
wire ctmn_16141 ;
wire HFSNET_65 ;
wire ctmn_16021 ;
wire ctmn_16143 ;
wire ctmn_16225_CDR1 ;
wire ctmn_16226_CDR1 ;
wire ctmn_16227_CDR1 ;
wire ctmn_16144 ;
wire ctmn_16228_CDR1 ;
wire ctmn_16022 ;
wire ctmn_16023 ;
wire ctmn_16024 ;
wire ctmn_16025 ;
wire ctmn_16026 ;
wire ctmn_16027 ;
wire ctmn_16229_CDR1 ;
wire ctmn_16028_CDR1 ;
wire ctmn_16029 ;
wire ctmn_16230_CDR1 ;
wire ctmn_16030_CDR1 ;
wire ctmn_16031 ;
wire ctmn_16032 ;
wire ctmn_16231_CDR1 ;
wire ctmn_16033 ;
wire ctmn_16034 ;
wire ctmn_16035 ;
wire ctmn_16036 ;
wire ctmn_16145 ;
wire ctmn_16146 ;
wire ctmn_16232_CDR1 ;
wire ctmn_16147 ;
wire ctmn_16233 ;
wire ctmn_16148 ;
wire ctmn_16037 ;
wire ctmn_16149 ;
wire ctmn_16060_CDR1 ;
wire ctmn_16038 ;
wire ctmn_16039 ;
wire ctmn_16040 ;
wire ctmn_16041 ;
wire ctmn_16042 ;
wire HFSNET_66 ;
wire ctmn_16061_CDR1 ;
wire ctmn_16044 ;
wire ctmn_16045 ;
wire ctmn_16046 ;
wire ctmn_16047 ;
wire ctmn_16062 ;
wire ctmn_16063_CDR1 ;
wire ctmn_16064_CDR1 ;
wire HFSNET_67 ;
wire ctmn_16066 ;
wire ctmn_16067 ;
wire ctmn_16068 ;
wire ctmn_16069 ;
wire ctmn_16070 ;
wire ctmn_16071 ;
wire ctmn_16072 ;
wire ctmn_16073 ;
wire tmp_net1876 ;
wire ctmn_16075 ;
wire ctmn_16076 ;
wire ctmn_16234_CDR1 ;
wire ctmn_16235_CDR1 ;
wire HFSNET_68 ;
wire ctmn_16078 ;
wire ctmn_16079 ;
wire ctmn_16080 ;
wire ctmn_16081 ;
wire ctmn_16082 ;
wire ctmn_16083 ;
wire ctmn_16084 ;
wire ctmn_16085 ;
wire ctmn_16086 ;
wire ctmn_16087 ;
wire ctmn_16088 ;
wire ctmn_16089 ;
wire ctmn_16090 ;
wire ctmn_16091 ;
wire ctmn_16092 ;
wire ctmn_16236_CDR1 ;
wire ctmn_16093 ;
wire ctmn_16094 ;
wire ctmn_16095 ;
wire ctmn_16150 ;
wire ctmn_16237_CDR1 ;
wire ctmn_16238 ;
wire ctmn_16239_CDR1 ;
wire ctmn_16240_CDR1 ;
wire ctmn_16151 ;
wire ctmn_16152 ;
wire ctmn_16153 ;
wire ctmn_16096 ;
wire ctmn_16154 ;
wire ctmn_16097 ;
wire ctmn_16098 ;
wire ctmn_16099 ;
wire ctmn_16100 ;
wire ctmn_16101 ;
wire ctmn_16102 ;
wire HFSNET_69 ;
wire HFSNET_70 ;
wire ctmn_16105 ;
wire ctmn_16106 ;
wire ctmn_16107 ;
wire ctmn_16241_CDR1 ;
wire ctmn_16242_CDR1 ;
wire ctmn_16243_CDR1 ;
wire ctmn_16155 ;
wire ctmn_16244_CDR1 ;
wire ctmn_16156 ;
wire ctmn_16157 ;
wire ctmn_16245_CDR1 ;
wire ctmn_16108 ;
wire ctmn_16109 ;
wire ctmn_16110 ;
wire ctmn_16111 ;
wire ctmn_16112 ;
wire ctmn_16113 ;
wire ctmn_16114 ;
wire ctmn_16115 ;
wire ctmn_16116 ;
wire ctmn_16117 ;
wire ctmn_16158 ;
wire ctmn_16118 ;
wire ctmn_16119 ;
wire ctmn_16246_CDR1 ;
wire ctmn_16120 ;
wire ctmn_16247_CDR1 ;
wire ctmn_16121 ;
wire ctmn_16248_CDR1 ;
wire ctmn_16122 ;
wire ctmn_16159 ;
wire ctmn_16160 ;
wire ctmn_16249_CDR1 ;
wire ctmn_16161 ;
wire ctmn_16162 ;
wire ctmn_16163 ;
wire ctmn_16164 ;
wire ctmn_16165 ;
wire ctmn_16166 ;
wire ctmn_16167 ;
wire ctmn_16168 ;
wire ctmn_16169 ;
wire ctmn_16170 ;
wire ctmn_16171 ;
wire ctmn_16172 ;
wire ctmn_16173 ;
wire ctmn_16174 ;
wire ctmn_16250_CDR1 ;
wire ctmn_16280_CDR1 ;
wire ctmn_16281_CDR1 ;
wire ctmn_16282_CDR1 ;
wire ctmn_16283_CDR1 ;
wire ctmn_16284_CDR1 ;
wire ctmn_16285_CDR1 ;
wire ctmn_16286 ;
wire ctmn_16287_CDR1 ;
wire ctmn_16175 ;
wire ctmn_16176 ;
wire ctmn_16177 ;
wire ctmn_16178 ;
wire ctmn_16179 ;
wire ctmn_16180_CDR1 ;
wire ctmn_16181_CDR1 ;
wire ctmn_16182 ;
wire ctmn_16183 ;
wire ctmn_16184 ;
wire ctmn_16185 ;
wire ctmn_16186 ;
wire ctmn_16187 ;
wire ctmn_16188_CDR1 ;
wire ctmn_16288_CDR1 ;
wire ctmn_16289_CDR1 ;
wire HFSNET_71 ;
wire ctmn_16290_CDR1 ;
wire ctmn_16190 ;
wire ctmn_16191 ;
wire ctmn_16291 ;
wire ctmn_16192_CDR1 ;
wire ctmn_16292_CDR1 ;
wire ctmn_16293_CDR1 ;
wire ctmn_16294_CDR1 ;
wire ctmn_16295_CDR1 ;
wire ctmn_16296_CDR1 ;
wire ctmn_16297_CDR1 ;
wire ctmn_16298_CDR1 ;
wire ctmn_16299_CDR1 ;
wire ctmn_16300_CDR1 ;
wire ctmn_16301_CDR1 ;
wire ctmn_16302_CDR1 ;
wire ctmn_16303_CDR1 ;
wire ctmn_16317_CDR1 ;
wire ctmn_16318_CDR1 ;
wire ctmn_16319_CDR1 ;
wire ctmn_16320_CDR1 ;
wire ctmn_16321_CDR1 ;
wire ctmn_16322_CDR1 ;
wire ctmn_16323_CDR1 ;
wire ctmn_16324_CDR1 ;
wire ctmn_16325_CDR1 ;
wire ctmn_16326_CDR1 ;
wire ctmn_16327_CDR1 ;
wire ctmn_16328 ;
wire ctmn_16329_CDR1 ;
wire ctmn_16330_CDR1 ;
wire ctmn_16331_CDR1 ;
wire ctmn_16332_CDR1 ;
wire ctmn_16333_CDR1 ;
wire ctmn_16334 ;
wire ctmn_16335_CDR1 ;
wire ctmn_16336_CDR1 ;
wire ctmn_16337_CDR1 ;
wire ctmn_16338_CDR1 ;
wire ctmn_16339 ;
wire ctmn_16340_CDR1 ;
wire ctmn_16341_CDR1 ;
wire ctmn_16342_CDR1 ;
wire ctmn_16343_CDR1 ;
wire ctmn_16344_CDR1 ;
wire ctmn_16345_CDR1 ;
wire ctmn_16346_CDR1 ;
wire ctmn_16347_CDR1 ;
wire ctmn_16348_CDR1 ;
wire ctmn_16349_CDR1 ;
wire ctmn_16350_CDR1 ;
wire ctmn_16351_CDR1 ;
wire ctmn_16352_CDR1 ;
wire ctmn_16353_CDR1 ;
wire ctmn_16354_CDR1 ;
wire ctmn_16355_CDR1 ;
wire ctmn_16356_CDR1 ;
wire ctmn_16370_CDR1 ;
wire ctmn_16371_CDR1 ;
wire ctmn_16372_CDR1 ;
wire ctmn_16373_CDR1 ;
wire ctmn_16374_CDR1 ;
wire ctmn_16375_CDR1 ;
wire ctmn_16376_CDR1 ;
wire ctmn_16377_CDR1 ;
wire ctmn_16378_CDR1 ;
wire ctmn_16379_CDR1 ;
wire ctmn_16380_CDR1 ;
wire ctmn_16381_CDR1 ;
wire ctmn_16382_CDR1 ;
wire ctmn_16383 ;
wire ctmn_16384_CDR1 ;
wire ctmn_16385_CDR1 ;
wire ctmn_16386 ;
wire ctmn_16387_CDR1 ;
wire ctmn_16388 ;
wire ctmn_16389_CDR1 ;
wire ctmn_16390_CDR1 ;
wire ctmn_16391_CDR1 ;
wire ctmn_16392_CDR1 ;
wire ctmn_16393 ;
wire ctmn_16394 ;
wire ctmn_16395 ;
wire ctmn_16396_CDR1 ;
wire ctmn_16397_CDR1 ;
wire ctmn_16398_CDR1 ;
wire ctmn_16399_CDR1 ;
wire ctmn_16400_CDR1 ;
wire ctmn_16401_CDR1 ;
wire ctmn_16402_CDR1 ;
wire ctmn_16403_CDR1 ;
wire ctmn_16404_CDR1 ;
wire ctmn_16405_CDR1 ;
wire ctmn_16406 ;
wire ctmn_16407_CDR1 ;
wire HFSNET_72 ;
wire ctmn_16408_CDR1 ;
wire HFSNET_73 ;
wire ctmn_16409_CDR1 ;
wire ctmn_16410_CDR1 ;
wire HFSNET_74 ;
wire ctmn_16423_CDR1 ;
wire ctmn_16424_CDR1 ;
wire ctmn_16425_CDR1 ;
wire ctmn_16426_CDR1 ;
wire ctmn_16427_CDR1 ;
wire ctmn_16428_CDR1 ;
wire ctmn_16429_CDR1 ;
wire ctmn_16430_CDR1 ;
wire ctmn_16431_CDR1 ;
wire ctmn_16432_CDR1 ;
wire ctmn_16433_CDR1 ;
wire ctmn_16434_CDR1 ;
wire ctmn_16435_CDR1 ;
wire ctmn_16436_CDR1 ;
wire ctmn_16437 ;
wire ctmn_16438 ;
wire ctmn_16439_CDR1 ;
wire ctmn_16440_CDR1 ;
wire ctmn_16441_CDR1 ;
wire ctmn_16442 ;
wire ctmn_16443_CDR1 ;
wire ctmn_16444_CDR1 ;
wire ctmn_16445_CDR1 ;
wire ctmn_16446_CDR1 ;
wire HFSNET_75 ;
wire HFSNET_76 ;
wire HFSNET_77 ;
wire HFSNET_78 ;
wire HFSNET_79 ;
wire HFSNET_80 ;
wire HFSNET_81 ;
wire HFSNET_82 ;
wire HFSNET_83 ;
wire HFSNET_84 ;
wire HFSNET_85 ;
wire HFSNET_86 ;
wire HFSNET_87 ;
wire HFSNET_88 ;
wire HFSNET_89 ;
wire HFSNET_90 ;
wire ctmn_16447 ;
wire HFSNET_91 ;
wire ctmn_16448 ;
wire ctmn_16449 ;
wire ctmn_16450_CDR1 ;
wire ctmn_16451_CDR1 ;
wire ctmn_16452_CDR1 ;
wire ctmn_16453_CDR1 ;
wire ctmn_16454_CDR1 ;
wire HFSNET_92 ;
wire ctmn_16455_CDR1 ;
wire ctmn_16456_CDR1 ;
wire ctmn_16457_CDR1 ;
wire ctmn_16458 ;
wire ctmn_16459_CDR1 ;
wire ctmn_16460 ;
wire ctmn_16461_CDR1 ;
wire HFSNET_93 ;
wire ctmn_16462_CDR1 ;
wire ctmn_16463_CDR1 ;
wire ctmn_16464_CDR1 ;
wire ctmn_16477_CDR1 ;
wire ctmn_16478_CDR1 ;
wire ctmn_16479_CDR1 ;
wire ctmn_16480_CDR1 ;
wire HFSNET_94 ;
wire ctmn_16481_CDR1 ;
wire ctmn_16482_CDR1 ;
wire ctmn_16483_CDR1 ;
wire ctmn_16484_CDR1 ;
wire ctmn_16485_CDR1 ;
wire ctmn_16486_CDR1 ;
wire ctmn_16487_CDR1 ;
wire HFSNET_95 ;
wire ctmn_16488_CDR1 ;
wire ctmn_16489_CDR1 ;
wire ctmn_16490_CDR1 ;
wire ctmn_16491 ;
wire ctmn_16492 ;
wire ctmn_16493_CDR1 ;
wire ctmn_16494_CDR1 ;
wire HFSNET_96 ;
wire ctmn_16495 ;
wire ctmn_16496 ;
wire ctmn_16497 ;
wire ctmn_16498_CDR1 ;
wire ctmn_16499_CDR1 ;
wire ctmn_16500 ;
wire ctmn_16501 ;
wire HFSNET_97 ;
wire ctmn_16502_CDR1 ;
wire ctmn_16503_CDR1 ;
wire ctmn_16504_CDR1 ;
wire ctmn_16505_CDR1 ;
wire ctmn_16506_CDR1 ;
wire ctmn_16507_CDR1 ;
wire ctmn_16508_CDR1 ;
wire HFSNET_98 ;
wire ctmn_16509_CDR1 ;
wire ctmn_16510_CDR1 ;
wire ctmn_16511 ;
wire ctmn_16512 ;
wire ctmn_16513_CDR1 ;
wire ctmn_16514 ;
wire ctmn_16515_CDR1 ;
wire HFSNET_99 ;
wire ctmn_16516_CDR1 ;
wire ctmn_16517_CDR1 ;
wire ctmn_16518_CDR1 ;
wire ctmn_16531_CDR1 ;
wire ctmn_16532_CDR1 ;
wire ctmn_16533_CDR1 ;
wire ctmn_16534_CDR1 ;
wire HFSNET_100 ;
wire ctmn_16535_CDR1 ;
wire ctmn_16536_CDR1 ;
wire ctmn_16537_CDR1 ;
wire ctmn_16538_CDR1 ;
wire ctmn_16539_CDR1 ;
wire ctmn_16540_CDR1 ;
wire ctmn_16541_CDR1 ;
wire HFSNET_101 ;
wire ctmn_16542_CDR1 ;
wire ctmn_16543_CDR1 ;
wire ctmn_16544_CDR1 ;
wire ctmn_16545 ;
wire ctmn_16546_CDR1 ;
wire ctmn_16547_CDR1 ;
wire ctmn_16548_CDR1 ;
wire HFSNET_102 ;
wire ctmn_16549_CDR1 ;
wire ctmn_16550 ;
wire ctmn_16551_CDR1 ;
wire ctmn_16552_CDR1 ;
wire ctmn_16553_CDR1 ;
wire ctmn_16554_CDR1 ;
wire ctmn_16555 ;
wire HFSNET_103 ;
wire HFSNET_104 ;
wire HFSNET_105 ;
wire HFSNET_106 ;
wire HFSNET_107 ;
wire HFSNET_108 ;
wire HFSNET_109 ;
wire HFSNET_110 ;
wire HFSNET_111 ;
wire HFSNET_112 ;
wire HFSNET_113 ;
wire HFSNET_114 ;
wire HFSNET_115 ;
wire HFSNET_116 ;
wire HFSNET_117 ;
wire HFSNET_118 ;
wire HFSNET_119 ;
wire HFSNET_120 ;
wire HFSNET_121 ;
wire HFSNET_122 ;
wire HFSNET_123 ;
wire HFSNET_124 ;
wire HFSNET_125 ;
wire HFSNET_126 ;
wire HFSNET_127 ;
wire HFSNET_128 ;
wire HFSNET_129 ;
wire HFSNET_130 ;
wire HFSNET_131 ;
wire HFSNET_132 ;
wire tmp_net1862 ;
wire tmp_net1863 ;
wire tmp_net1864 ;
wire tmp_net1865 ;
wire tmp_net1866 ;
wire tmp_net1867 ;
wire tmp_net1877 ;
wire tmp_net1878 ;
wire copt_net_1880 ;
wire copt_net_1881 ;
wire copt_net_1882 ;
wire copt_net_1883 ;
wire copt_net_1884 ;
wire copt_net_1885 ;
wire copt_net_1886 ;
wire copt_net_1887 ;
wire copt_net_1888 ;
wire copt_net_1889 ;
wire copt_net_1890 ;
wire copt_net_1891 ;
wire copt_net_1892 ;
wire copt_net_1893 ;
wire copt_net_1894 ;
wire copt_net_1895 ;
wire copt_net_1896 ;
wire copt_net_1897 ;
wire copt_net_1898 ;
wire copt_net_1899 ;
wire copt_net_1900 ;
wire copt_net_1901 ;
wire copt_net_1902 ;
wire copt_net_1903 ;
wire copt_net_1904 ;
wire copt_net_1905 ;
wire copt_net_1906 ;
wire copt_net_1907 ;
wire copt_net_1908 ;
wire copt_net_1909 ;
wire copt_net_1910 ;
wire copt_net_1911 ;
wire copt_net_1912 ;
wire copt_net_1913 ;
wire copt_net_1914 ;
wire copt_net_1915 ;
wire copt_net_1916 ;
wire copt_net_1917 ;
wire copt_net_1918 ;
wire copt_net_1919 ;
wire copt_net_1920 ;
wire copt_net_1921 ;
wire copt_net_1922 ;
wire copt_net_1923 ;
wire copt_net_1924 ;
wire copt_net_1925 ;
wire ctmn_16556_CDR1 ;
wire ctmn_16557_CDR1 ;
wire copt_net_1926 ;
wire ctmn_16558_CDR1 ;
wire ctmn_16559_CDR1 ;
wire ctmn_16560_CDR1 ;
wire ctmn_16561_CDR1 ;
wire copt_net_1927 ;
wire copt_net_1928 ;
wire ctmn_16562_CDR1 ;
wire ctmn_16563_CDR1 ;
wire ctmn_16564_CDR1 ;
wire ctmn_16565 ;
wire ctmn_16566 ;
wire ctmn_16567_CDR1 ;
wire ctmn_16568 ;
wire ctmn_16569_CDR1 ;
wire ctmn_16570_CDR1 ;
wire ctmn_16571_CDR1 ;
wire ctmn_16572_CDR1 ;
wire copt_net_1929 ;
wire ctmn_14883 ;
wire copt_net_1930 ;
wire ctmn_14910 ;
wire copt_net_1931 ;
wire ctmn_14912 ;
wire ctmn_14916 ;
wire clkgt_enable_net_51 ;
wire \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_34 ;
wire \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_37 ;
wire \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_38 ;
wire \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_40 ;
wire \clk_clock_gate_u_fsm/idx_q_reg ;
wire clkgt_enable_net_652 ;
wire clkgt_nextstate_net_60 ;
wire clkgt_nextstate_net_62 ;
wire \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_29 ;
wire \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_30 ;
wire clkgt_nextstate_net_64 ;
wire clkgt_nextstate_net_66 ;
wire clkgt_nextstate_net_68 ;
wire \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_17 ;
wire clkgt_enable_net_70 ;
wire ctmn_14768 ;
wire ctmn_14769 ;
wire ctmn_14770 ;
wire ctmn_14771 ;
wire copt_net_1936 ;
wire ctmn_14773 ;
wire \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_18 ;
wire clkgt_enable_net_89 ;
wire ctmn_14775 ;
wire ctmn_14776 ;
wire ctmn_14777 ;
wire ctmn_14779 ;
wire ctmn_14781 ;
wire \clk_dp_clock_gate_u_folded_mac/trk2_q_reg ;
wire clkgt_enable_net_108 ;
wire ctmn_14783 ;
wire ctmn_14784 ;
wire ctmn_14785 ;
wire ctmn_14787 ;
wire ctmn_14788 ;
wire ctmn_14789 ;
wire \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_19 ;
wire clkgt_enable_net_176 ;
wire ctmn_14790 ;
wire ctmn_14792 ;
wire copt_net_1941 ;
wire ctmn_14794 ;
wire ctmn_14795 ;
wire copt_net_1942 ;
wire \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_20 ;
wire clkgt_enable_net_244 ;
wire ctmn_14797 ;
wire ctmn_14798 ;
wire ctmn_14800 ;
wire ctmn_14802 ;
wire \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_21 ;
wire clkgt_enable_net_312 ;
wire ctmn_14804 ;
wire ctmn_14805 ;
wire ctmn_14807 ;
wire ctmn_14808 ;
wire ctmn_14810 ;
wire \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_22 ;
wire clkgt_enable_net_380 ;
wire ctmn_14812 ;
wire ctmn_14813 ;
wire ctmn_14814 ;
wire ctmn_14815 ;
wire ctmn_14817 ;
wire \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_23 ;
wire clkgt_enable_net_448 ;
wire ctmn_14818 ;
wire ctmn_14819 ;
wire ctmn_14820 ;
wire ctmn_14822 ;
wire ctmn_14823 ;
wire ctmn_14824 ;
wire \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_24 ;
wire clkgt_enable_net_516 ;
wire ctmn_14825 ;
wire ctmn_14826 ;
wire ctmn_14827 ;
wire ctmn_14829 ;
wire ctmn_14830 ;
wire ctmn_14831 ;
wire \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_25 ;
wire clkgt_enable_net_584 ;
wire ctmn_14832 ;
wire ctmn_14833 ;
wire ctmn_14834 ;
wire ctmn_14836 ;
wire ctmn_14837 ;
wire ctmn_14838 ;
wire \clk_dp_clock_gate_u_folded_mac/trk3_q_reg ;
wire \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_26 ;
wire \clk_clock_gate_u_fsm/idx_q_reg_41 ;
wire clkgt_enable_net_683 ;
wire \clk_clock_gate_u_fsm/idx_q_reg_42 ;
wire clkgt_enable_net_702 ;
wire \clk_clock_gate_u_fsm/smp_cnt_q_reg ;
wire clkgt_enable_net_723 ;
wire clkgt_nextstate_net_728 ;
wire clkgt_nextstate_net_733 ;
wire clkgt_nextstate_net_738 ;
wire clkgt_nextstate_net_743 ;
wire clkgt_nextstate_net_748 ;
wire clkgt_nextstate_net_753 ;
wire clkgt_nextstate_net_763 ;
wire clkgt_nextstate_net_768 ;
wire clkgt_nextstate_net_778 ;
wire \clk_clock_gate_u_shift_reg/deser_q_reg ;
wire N797 ;
wire N798 ;
wire N799 ;
wire N800 ;
wire N801 ;
wire N802 ;
wire N803 ;
wire N804 ;
wire N805 ;
wire N806 ;
wire N807 ;
wire N808 ;
wire N809 ;
wire N810 ;
wire N811 ;
wire N812 ;
wire N813 ;
wire N814 ;
wire N815 ;
wire N816 ;
wire N817 ;
wire ctmn_14839 ;
wire ctmn_14840 ;
wire ctmn_14841 ;
wire ctmn_14842 ;
wire ctmn_14843 ;
wire ctmn_14844 ;
wire ctmn_14845 ;
wire ctmn_14846 ;
wire ctmn_14848 ;
wire ctmn_14850 ;
wire ctmn_14851 ;
wire ctmn_14853 ;
wire ctmn_14855 ;
wire ctmn_14856 ;
wire ctmn_14857 ;
wire ctmn_14858 ;
wire ctmn_14859 ;
wire ctmn_14860 ;
wire ctmn_14861 ;
wire ctmn_14862 ;
wire ctmn_14863 ;
wire ctmn_14864 ;
wire ctmn_14866 ;
wire ctmn_14867 ;
wire ctmn_14868 ;
wire ctmn_14869 ;
wire ctmn_14871 ;
wire ctmn_14872 ;
wire ctmn_14873 ;
wire ctmn_14875 ;
wire ctmn_14886 ;
wire ctmn_14918 ;
wire ctmn_14920 ;
wire ctmn_14921 ;
wire ctmn_14923 ;
wire ctmn_14924 ;
wire ctmn_14925 ;
wire ctmn_14926 ;
wire ctmn_14929 ;
wire ctmn_14930 ;
wire ctmn_14933 ;
wire ctmn_14934_CDR1 ;
wire ctmn_14936 ;
wire ctmn_14937 ;
wire ctmn_14939 ;
wire ctmn_14940 ;
wire ctmn_14941 ;
wire ctmn_14942_CDR1 ;
wire ctmn_14943 ;
wire ctmn_14945 ;
wire ctmn_14946 ;
wire ctmn_14947 ;
wire ctmn_14949 ;
wire ctmn_14950_CDR1 ;
wire ctmn_14952 ;
wire ctmn_14953 ;
wire ctmn_14956 ;
wire ctmn_14957_CDR1 ;
wire ctmn_14959 ;
wire ctmn_14961 ;
wire ctmn_14962_CDR1 ;
wire ctmn_14964 ;
wire ctmn_14966 ;
wire ctmn_14967_CDR1 ;
wire ctmn_14968 ;
wire ctmn_14969 ;
wire ctmn_14971 ;
wire ctmn_14973_CDR1 ;
wire ctmn_14974 ;
wire ctmn_14976 ;
wire ctmn_14978_CDR1 ;
wire ctmn_14979 ;
wire ctmn_14981_CDR1 ;
wire ctmn_14982 ;
wire ctmn_14984 ;
wire ctmn_14986_CDR1 ;
wire ctmn_14987 ;
wire ctmn_14988 ;
wire ctmn_14989 ;
wire ctmn_14990 ;
wire ctmn_14991 ;
wire ctmn_14992 ;
wire ctmn_14993 ;
wire ctmn_14994 ;
wire ctmn_14995 ;
wire ctmn_14996 ;
wire ctmn_14997 ;
wire ctmn_14998 ;
wire ctmn_14999 ;
wire ctmn_15000 ;
wire ctmn_15001 ;
wire ctmn_15002 ;
wire ctmn_15003 ;
wire ctmn_15004 ;
wire ctmn_15005 ;
wire ctmn_15006 ;
wire ctmn_15007_CDR1 ;
wire ctmn_15008_CDR1 ;
wire ctmn_15009 ;
wire ctmn_15010 ;
wire ctmn_15011_CDR1 ;
wire ctmn_15012 ;
wire ctmn_15013_CDR1 ;
wire ctmn_15014_CDR1 ;
wire ctmn_15015 ;
wire ctmn_15016_CDR1 ;
wire ctmn_15017_CDR1 ;
wire ctmn_15018_CDR1 ;
wire ctmn_15019_CDR1 ;
wire ctmn_15020 ;
wire ctmn_15021 ;
wire ctmn_15022 ;
wire ctmn_15023 ;
wire ctmn_15024 ;
wire ctmn_15026_CDR1 ;
wire ctmn_15027_CDR1 ;
wire ctmn_15028_CDR1 ;
wire ctmn_15029_CDR1 ;
wire ctmn_15030_CDR1 ;
wire ctmn_15031_CDR1 ;
wire ctmn_15032_CDR1 ;
wire ctmn_15033_CDR1 ;
wire ctmn_15034_CDR1 ;
wire ctmn_15035_CDR1 ;
wire ctmn_15036 ;
wire ctmn_15037 ;
wire ctmn_15038 ;
wire ctmn_15039 ;
wire ctmn_15040 ;
wire ctmn_15041_CDR1 ;
wire ctmn_15042_CDR1 ;
wire ctmn_15043_CDR1 ;
wire ctmn_15044 ;
wire ctmn_15045 ;
wire ctmn_15046 ;
wire ctmn_15050 ;
wire ctmn_15052 ;
wire ctmn_15053 ;
wire ctmn_15054 ;
wire ctmn_15055 ;
wire ctmn_15056 ;
wire ctmn_15057 ;
wire ctmn_15058 ;
wire ctmn_15059 ;
wire ctmn_15060 ;
wire ctmn_15061 ;
wire ctmn_15062 ;
wire ctmn_15063 ;
wire ctmn_15064 ;
wire ctmn_15065 ;
wire ctmn_15066 ;
wire ctmn_15067 ;
wire ctmn_15068_CDR1 ;
wire ctmn_15069_CDR1 ;
wire ctmn_15070_CDR1 ;
wire ctmn_15071_CDR1 ;
wire ctmn_15072 ;
wire ctmn_15073 ;
wire ctmn_15075 ;
wire ctmn_15076 ;
wire ctmn_15077 ;
wire ctmn_15078_CDR1 ;
wire ctmn_15079_CDR1 ;
wire ctmn_15080_CDR1 ;
wire ctmn_15081 ;
wire ctmn_15082 ;
wire ctmn_15083_CDR1 ;
wire ctmn_15084 ;
wire ctmn_15085_CDR1 ;
wire ctmn_15086 ;
wire ctmn_15087_CDR1 ;
wire ctmn_15088_CDR1 ;
wire ctmn_15089_CDR1 ;
wire ctmn_15090_CDR1 ;
wire ctmn_15091 ;
wire ctmn_15092 ;
wire ctmn_15093 ;
wire ctmn_15094 ;
wire ctmn_15095 ;
wire ctmn_15096 ;
wire ctmn_15099 ;
wire ctmn_15100 ;
wire ctmn_15101_CDR1 ;
wire ctmn_15102_CDR1 ;
wire ctmn_15103_CDR1 ;
wire ctmn_15104_CDR1 ;
wire ctmn_15105 ;
wire ctmn_15106 ;
wire ctmn_15107_CDR1 ;
wire ctmn_15108_CDR1 ;
wire ctmn_15109 ;
wire ctmn_15110 ;
wire ctmn_15111 ;
wire ctmn_15112 ;
wire ctmn_15113 ;
wire ctmn_15114_CDR1 ;
wire ctmn_15115_CDR1 ;
wire ctmn_15116_CDR1 ;
wire ctmn_15117 ;
wire ctmn_15118 ;
wire ctmn_15119 ;
wire ctmn_15121 ;
wire ctmn_15122 ;
wire ctmn_15123 ;
wire ctmn_15124 ;
wire ctmn_15125 ;
wire ctmn_15126 ;
wire ctmn_15127 ;
wire ctmn_15128 ;
wire ctmn_15129_CDR1 ;
wire ctmn_15130_CDR1 ;
wire ctmn_15131 ;
wire ctmn_15132_CDR1 ;
wire ctmn_15133 ;
wire ctmn_15134 ;
wire ctmn_15135 ;
wire ctmn_15136 ;
wire ctmn_15137 ;
wire ctmn_15138 ;
wire ctmn_15139_CDR1 ;
wire ctmn_15140_CDR1 ;
wire ctmn_15141_CDR1 ;
wire ctmn_15142_CDR1 ;
wire ctmn_15143 ;
wire ctmn_15144 ;
wire ctmn_15145 ;
wire ctmn_15146 ;
wire ctmn_15150 ;
wire ctmn_15151 ;
wire ctmn_15156 ;
wire ctmn_15158 ;
wire ctmn_15160 ;
wire ctmn_15162 ;
wire ctmn_15164 ;
wire ctmn_15165 ;
wire ctmn_15167 ;
wire ctmn_15169 ;
wire ctmn_15170 ;
wire ctmn_15171 ;
wire ctmn_15172 ;
wire N2257 ;
wire N2265 ;
wire N4922 ;
wire N4944 ;
wire N7345 ;
wire N7346 ;
wire N7347 ;
wire N7348 ;
wire N7349 ;
wire N7350 ;
wire N7351 ;
wire N7352 ;
wire N7353 ;
wire N7354 ;
wire SEQMAP_NET_7452 ;
wire SEQMAP_NET_7456 ;
wire SYNOPSYS_UNCONNECTED_1 ;
wire SYNOPSYS_UNCONNECTED_2 ;
wire SYNOPSYS_UNCONNECTED_3 ;
wire SYNOPSYS_UNCONNECTED_4 ;
wire SYNOPSYS_UNCONNECTED_5 ;
wire SYNOPSYS_UNCONNECTED_6 ;
wire SYNOPSYS_UNCONNECTED_7 ;
wire SYNOPSYS_UNCONNECTED_8 ;
wire SYNOPSYS_UNCONNECTED_9 ;
wire SYNOPSYS_UNCONNECTED_10 ;
wire SYNOPSYS_UNCONNECTED_11 ;
wire SYNOPSYS_UNCONNECTED_12 ;
wire SYNOPSYS_UNCONNECTED_13 ;
wire SYNOPSYS_UNCONNECTED_14 ;
wire SYNOPSYS_UNCONNECTED_15 ;
wire SYNOPSYS_UNCONNECTED_16 ;
wire SYNOPSYS_UNCONNECTED_17 ;
wire SYNOPSYS_UNCONNECTED_18 ;
wire SYNOPSYS_UNCONNECTED_19 ;
wire SYNOPSYS_UNCONNECTED_20 ;
wire SYNOPSYS_UNCONNECTED_21 ;
wire SYNOPSYS_UNCONNECTED_22 ;
wire SYNOPSYS_UNCONNECTED_23 ;
wire SYNOPSYS_UNCONNECTED_24 ;
wire SYNOPSYS_UNCONNECTED_25 ;
wire SYNOPSYS_UNCONNECTED_26 ;
wire SYNOPSYS_UNCONNECTED_27 ;
wire SYNOPSYS_UNCONNECTED_28 ;
wire SYNOPSYS_UNCONNECTED_29 ;
wire SYNOPSYS_UNCONNECTED_30 ;
wire SYNOPSYS_UNCONNECTED_31 ;
wire SYNOPSYS_UNCONNECTED_32 ;
wire SYNOPSYS_UNCONNECTED_33 ;
wire SYNOPSYS_UNCONNECTED_34 ;
wire SYNOPSYS_UNCONNECTED_35 ;
wire SYNOPSYS_UNCONNECTED_36 ;
wire SYNOPSYS_UNCONNECTED_37 ;
wire SYNOPSYS_UNCONNECTED_38 ;
wire SYNOPSYS_UNCONNECTED_39 ;
wire SYNOPSYS_UNCONNECTED_40 ;
wire SYNOPSYS_UNCONNECTED_41 ;
wire SYNOPSYS_UNCONNECTED_42 ;
wire SYNOPSYS_UNCONNECTED_43 ;
wire SYNOPSYS_UNCONNECTED_44 ;
wire SYNOPSYS_UNCONNECTED_45 ;
wire SYNOPSYS_UNCONNECTED_46 ;
wire SYNOPSYS_UNCONNECTED_47 ;
wire SYNOPSYS_UNCONNECTED_48 ;
wire SYNOPSYS_UNCONNECTED_49 ;
wire SYNOPSYS_UNCONNECTED_50 ;
wire SYNOPSYS_UNCONNECTED_51 ;
wire SYNOPSYS_UNCONNECTED_52 ;
wire SYNOPSYS_UNCONNECTED_53 ;
wire SYNOPSYS_UNCONNECTED_54 ;
wire SYNOPSYS_UNCONNECTED_55 ;
wire SYNOPSYS_UNCONNECTED_56 ;
wire SYNOPSYS_UNCONNECTED_57 ;
wire SYNOPSYS_UNCONNECTED_58 ;
wire SYNOPSYS_UNCONNECTED_59 ;
wire SYNOPSYS_UNCONNECTED_60 ;
wire SYNOPSYS_UNCONNECTED_61 ;
wire SYNOPSYS_UNCONNECTED_62 ;
wire SYNOPSYS_UNCONNECTED_63 ;
wire SYNOPSYS_UNCONNECTED_64 ;
wire SYNOPSYS_UNCONNECTED_65 ;
wire SYNOPSYS_UNCONNECTED_66 ;
wire SYNOPSYS_UNCONNECTED_67 ;
wire SYNOPSYS_UNCONNECTED_68 ;
wire SYNOPSYS_UNCONNECTED_69 ;
wire SYNOPSYS_UNCONNECTED_70 ;
wire SYNOPSYS_UNCONNECTED_71 ;
wire SYNOPSYS_UNCONNECTED_72 ;
wire SYNOPSYS_UNCONNECTED_73 ;
wire SYNOPSYS_UNCONNECTED_74 ;
wire SYNOPSYS_UNCONNECTED_75 ;
wire SYNOPSYS_UNCONNECTED_76 ;
wire SYNOPSYS_UNCONNECTED_77 ;
wire SYNOPSYS_UNCONNECTED_78 ;
wire SYNOPSYS_UNCONNECTED_79 ;
wire SYNOPSYS_UNCONNECTED_80 ;
wire SYNOPSYS_UNCONNECTED_81 ;
wire SYNOPSYS_UNCONNECTED_82 ;
wire SYNOPSYS_UNCONNECTED_83 ;
wire SYNOPSYS_UNCONNECTED_84 ;
wire SYNOPSYS_UNCONNECTED_85 ;
wire SYNOPSYS_UNCONNECTED_86 ;
wire SYNOPSYS_UNCONNECTED_87 ;
wire SYNOPSYS_UNCONNECTED_88 ;
wire SYNOPSYS_UNCONNECTED_89 ;
wire SYNOPSYS_UNCONNECTED_90 ;
wire SYNOPSYS_UNCONNECTED_91 ;
wire SYNOPSYS_UNCONNECTED_92 ;
wire SYNOPSYS_UNCONNECTED_93 ;
wire SYNOPSYS_UNCONNECTED_94 ;
wire SYNOPSYS_UNCONNECTED_95 ;
wire SYNOPSYS_UNCONNECTED_96 ;
wire SYNOPSYS_UNCONNECTED_97 ;
wire SYNOPSYS_UNCONNECTED_98 ;
wire SYNOPSYS_UNCONNECTED_99 ;
wire SYNOPSYS_UNCONNECTED_100 ;
wire SYNOPSYS_UNCONNECTED_101 ;
wire SYNOPSYS_UNCONNECTED_102 ;
wire SYNOPSYS_UNCONNECTED_103 ;
wire SYNOPSYS_UNCONNECTED_104 ;
wire SYNOPSYS_UNCONNECTED_105 ;
wire SYNOPSYS_UNCONNECTED_106 ;
wire SYNOPSYS_UNCONNECTED_107 ;
wire SYNOPSYS_UNCONNECTED_108 ;
wire SYNOPSYS_UNCONNECTED_109 ;
wire SYNOPSYS_UNCONNECTED_110 ;
wire SYNOPSYS_UNCONNECTED_111 ;
wire SYNOPSYS_UNCONNECTED_112 ;
wire SYNOPSYS_UNCONNECTED_113 ;
wire SYNOPSYS_UNCONNECTED_114 ;
wire SYNOPSYS_UNCONNECTED_115 ;
wire SYNOPSYS_UNCONNECTED_116 ;
wire SYNOPSYS_UNCONNECTED_117 ;
wire SYNOPSYS_UNCONNECTED_118 ;
wire SYNOPSYS_UNCONNECTED_119 ;
wire SYNOPSYS_UNCONNECTED_120 ;
wire SYNOPSYS_UNCONNECTED_121 ;
wire SYNOPSYS_UNCONNECTED_122 ;
wire SYNOPSYS_UNCONNECTED_123 ;
wire SYNOPSYS_UNCONNECTED_124 ;
wire SYNOPSYS_UNCONNECTED_125 ;
wire SYNOPSYS_UNCONNECTED_126 ;
wire SYNOPSYS_UNCONNECTED_127 ;
wire SYNOPSYS_UNCONNECTED_128 ;
wire SYNOPSYS_UNCONNECTED_129 ;
wire SYNOPSYS_UNCONNECTED_130 ;
wire SYNOPSYS_UNCONNECTED_131 ;
wire SYNOPSYS_UNCONNECTED_132 ;
wire SYNOPSYS_UNCONNECTED_133 ;
wire SYNOPSYS_UNCONNECTED_134 ;
wire SYNOPSYS_UNCONNECTED_135 ;
wire SYNOPSYS_UNCONNECTED_136 ;
wire SYNOPSYS_UNCONNECTED_137 ;
wire SYNOPSYS_UNCONNECTED_138 ;
wire SYNOPSYS_UNCONNECTED_139 ;
wire SYNOPSYS_UNCONNECTED_140 ;
wire SYNOPSYS_UNCONNECTED_141 ;
wire SYNOPSYS_UNCONNECTED_142 ;
wire SYNOPSYS_UNCONNECTED_143 ;
wire SYNOPSYS_UNCONNECTED_144 ;
wire SYNOPSYS_UNCONNECTED_145 ;
wire SYNOPSYS_UNCONNECTED_146 ;
wire SYNOPSYS_UNCONNECTED_147 ;
wire SYNOPSYS_UNCONNECTED_148 ;
wire SYNOPSYS_UNCONNECTED_149 ;
wire SYNOPSYS_UNCONNECTED_150 ;
wire SYNOPSYS_UNCONNECTED_151 ;
wire SYNOPSYS_UNCONNECTED_152 ;
wire SYNOPSYS_UNCONNECTED_153 ;
wire SYNOPSYS_UNCONNECTED_154 ;
wire SYNOPSYS_UNCONNECTED_155 ;
wire SYNOPSYS_UNCONNECTED_156 ;
wire SYNOPSYS_UNCONNECTED_157 ;
wire SYNOPSYS_UNCONNECTED_158 ;
wire SYNOPSYS_UNCONNECTED_159 ;
wire SYNOPSYS_UNCONNECTED_160 ;
wire SYNOPSYS_UNCONNECTED_161 ;
wire SYNOPSYS_UNCONNECTED_162 ;
wire SYNOPSYS_UNCONNECTED_163 ;
wire SYNOPSYS_UNCONNECTED_164 ;
wire SYNOPSYS_UNCONNECTED_165 ;
wire SYNOPSYS_UNCONNECTED_166 ;
wire SYNOPSYS_UNCONNECTED_167 ;
wire SYNOPSYS_UNCONNECTED_168 ;
wire SYNOPSYS_UNCONNECTED_169 ;
wire SYNOPSYS_UNCONNECTED_170 ;
wire SYNOPSYS_UNCONNECTED_171 ;
wire SYNOPSYS_UNCONNECTED_172 ;
wire SYNOPSYS_UNCONNECTED_173 ;
wire SYNOPSYS_UNCONNECTED_174 ;
wire SYNOPSYS_UNCONNECTED_175 ;
wire SYNOPSYS_UNCONNECTED_176 ;
wire SYNOPSYS_UNCONNECTED_177 ;
wire SYNOPSYS_UNCONNECTED_178 ;
wire SYNOPSYS_UNCONNECTED_179 ;
wire SYNOPSYS_UNCONNECTED_180 ;
wire SYNOPSYS_UNCONNECTED_181 ;
wire SYNOPSYS_UNCONNECTED_182 ;
wire SYNOPSYS_UNCONNECTED_183 ;
wire SYNOPSYS_UNCONNECTED_184 ;
wire SYNOPSYS_UNCONNECTED_185 ;
wire SYNOPSYS_UNCONNECTED_186 ;
wire SYNOPSYS_UNCONNECTED_187 ;
wire SYNOPSYS_UNCONNECTED_188 ;
wire SYNOPSYS_UNCONNECTED_189 ;
wire SYNOPSYS_UNCONNECTED_190 ;
wire SYNOPSYS_UNCONNECTED_191 ;
wire SYNOPSYS_UNCONNECTED_192 ;
wire SYNOPSYS_UNCONNECTED_193 ;
wire SYNOPSYS_UNCONNECTED_194 ;
wire SYNOPSYS_UNCONNECTED_195 ;
wire SYNOPSYS_UNCONNECTED_196 ;
wire SYNOPSYS_UNCONNECTED_197 ;
wire SYNOPSYS_UNCONNECTED_198 ;
wire SYNOPSYS_UNCONNECTED_199 ;
wire SYNOPSYS_UNCONNECTED_200 ;
wire SYNOPSYS_UNCONNECTED_201 ;
wire SYNOPSYS_UNCONNECTED_202 ;
wire SYNOPSYS_UNCONNECTED_203 ;
wire SYNOPSYS_UNCONNECTED_204 ;
wire SYNOPSYS_UNCONNECTED_205 ;
wire SYNOPSYS_UNCONNECTED_206 ;
wire SYNOPSYS_UNCONNECTED_207 ;
wire SYNOPSYS_UNCONNECTED_208 ;
wire SYNOPSYS_UNCONNECTED_209 ;
wire SYNOPSYS_UNCONNECTED_210 ;
wire SYNOPSYS_UNCONNECTED_211 ;
wire SYNOPSYS_UNCONNECTED_212 ;
wire SYNOPSYS_UNCONNECTED_213 ;
wire SYNOPSYS_UNCONNECTED_214 ;
wire SYNOPSYS_UNCONNECTED_215 ;
wire SYNOPSYS_UNCONNECTED_216 ;
wire SYNOPSYS_UNCONNECTED_217 ;
wire SYNOPSYS_UNCONNECTED_218 ;
wire SYNOPSYS_UNCONNECTED_219 ;
wire SYNOPSYS_UNCONNECTED_220 ;
wire SYNOPSYS_UNCONNECTED_221 ;
wire SYNOPSYS_UNCONNECTED_222 ;
wire SYNOPSYS_UNCONNECTED_223 ;
wire SYNOPSYS_UNCONNECTED_224 ;
wire SYNOPSYS_UNCONNECTED_225 ;
wire SYNOPSYS_UNCONNECTED_226 ;
wire SYNOPSYS_UNCONNECTED_227 ;
wire SYNOPSYS_UNCONNECTED_228 ;
wire SYNOPSYS_UNCONNECTED_229 ;
wire SYNOPSYS_UNCONNECTED_230 ;
wire SYNOPSYS_UNCONNECTED_231 ;
wire SYNOPSYS_UNCONNECTED_232 ;
wire SYNOPSYS_UNCONNECTED_233 ;
wire SYNOPSYS_UNCONNECTED_234 ;
wire SYNOPSYS_UNCONNECTED_235 ;
wire SYNOPSYS_UNCONNECTED_236 ;
wire SYNOPSYS_UNCONNECTED_237 ;
wire SYNOPSYS_UNCONNECTED_238 ;
wire SYNOPSYS_UNCONNECTED_239 ;
wire SYNOPSYS_UNCONNECTED_240 ;
wire SYNOPSYS_UNCONNECTED_241 ;
wire SYNOPSYS_UNCONNECTED_242 ;
wire SYNOPSYS_UNCONNECTED_243 ;
wire SYNOPSYS_UNCONNECTED_244 ;
wire SYNOPSYS_UNCONNECTED_245 ;
wire SYNOPSYS_UNCONNECTED_246 ;
wire SYNOPSYS_UNCONNECTED_247 ;
wire SYNOPSYS_UNCONNECTED_248 ;
wire SYNOPSYS_UNCONNECTED_249 ;
wire SYNOPSYS_UNCONNECTED_250 ;
wire SYNOPSYS_UNCONNECTED_251 ;
wire SYNOPSYS_UNCONNECTED_252 ;
wire SYNOPSYS_UNCONNECTED_253 ;
wire SYNOPSYS_UNCONNECTED_254 ;
wire SYNOPSYS_UNCONNECTED_255 ;
wire SYNOPSYS_UNCONNECTED_256 ;
wire SYNOPSYS_UNCONNECTED_257 ;
wire SYNOPSYS_UNCONNECTED_258 ;
wire SYNOPSYS_UNCONNECTED_259 ;
wire SYNOPSYS_UNCONNECTED_260 ;
wire SYNOPSYS_UNCONNECTED_261 ;
wire SYNOPSYS_UNCONNECTED_262 ;
wire SYNOPSYS_UNCONNECTED_263 ;
wire SYNOPSYS_UNCONNECTED_264 ;
wire SYNOPSYS_UNCONNECTED_265 ;
wire SYNOPSYS_UNCONNECTED_266 ;
wire SYNOPSYS_UNCONNECTED_267 ;
wire SYNOPSYS_UNCONNECTED_268 ;
wire SYNOPSYS_UNCONNECTED_269 ;
wire SYNOPSYS_UNCONNECTED_270 ;
wire SYNOPSYS_UNCONNECTED_271 ;
wire SYNOPSYS_UNCONNECTED_272 ;
wire SYNOPSYS_UNCONNECTED_273 ;
wire SYNOPSYS_UNCONNECTED_274 ;
wire SYNOPSYS_UNCONNECTED_275 ;
wire SYNOPSYS_UNCONNECTED_276 ;
wire SYNOPSYS_UNCONNECTED_277 ;
wire SYNOPSYS_UNCONNECTED_278 ;
wire SYNOPSYS_UNCONNECTED_279 ;
wire SYNOPSYS_UNCONNECTED_280 ;
wire SYNOPSYS_UNCONNECTED_281 ;
wire SYNOPSYS_UNCONNECTED_282 ;
wire SYNOPSYS_UNCONNECTED_283 ;
wire SYNOPSYS_UNCONNECTED_284 ;
wire SYNOPSYS_UNCONNECTED_285 ;
wire SYNOPSYS_UNCONNECTED_286 ;
wire SYNOPSYS_UNCONNECTED_287 ;
wire SYNOPSYS_UNCONNECTED_288 ;
wire SYNOPSYS_UNCONNECTED_289 ;
wire SYNOPSYS_UNCONNECTED_290 ;
wire SYNOPSYS_UNCONNECTED_291 ;
wire SYNOPSYS_UNCONNECTED_292 ;
wire SYNOPSYS_UNCONNECTED_293 ;
wire SYNOPSYS_UNCONNECTED_294 ;
wire SYNOPSYS_UNCONNECTED_295 ;
wire SYNOPSYS_UNCONNECTED_296 ;
wire SYNOPSYS_UNCONNECTED_297 ;
wire SYNOPSYS_UNCONNECTED_298 ;
wire SYNOPSYS_UNCONNECTED_299 ;
wire SYNOPSYS_UNCONNECTED_300 ;
wire SYNOPSYS_UNCONNECTED_301 ;
wire SYNOPSYS_UNCONNECTED_302 ;
wire SYNOPSYS_UNCONNECTED_303 ;
wire SYNOPSYS_UNCONNECTED_304 ;
wire SYNOPSYS_UNCONNECTED_305 ;
wire SYNOPSYS_UNCONNECTED_306 ;
wire SYNOPSYS_UNCONNECTED_307 ;
wire SYNOPSYS_UNCONNECTED_308 ;
wire SYNOPSYS_UNCONNECTED_309 ;
wire SYNOPSYS_UNCONNECTED_310 ;
wire SYNOPSYS_UNCONNECTED_311 ;
wire SYNOPSYS_UNCONNECTED_312 ;
wire SYNOPSYS_UNCONNECTED_313 ;
wire SYNOPSYS_UNCONNECTED_314 ;
wire SYNOPSYS_UNCONNECTED_315 ;
wire SYNOPSYS_UNCONNECTED_316 ;
wire SYNOPSYS_UNCONNECTED_317 ;
wire SYNOPSYS_UNCONNECTED_318 ;
wire SYNOPSYS_UNCONNECTED_319 ;
wire SYNOPSYS_UNCONNECTED_320 ;
wire SYNOPSYS_UNCONNECTED_321 ;
wire SYNOPSYS_UNCONNECTED_322 ;
wire SYNOPSYS_UNCONNECTED_323 ;
wire SYNOPSYS_UNCONNECTED_324 ;
wire SYNOPSYS_UNCONNECTED_325 ;
wire SYNOPSYS_UNCONNECTED_326 ;
wire SYNOPSYS_UNCONNECTED_327 ;
wire SYNOPSYS_UNCONNECTED_328 ;
wire SYNOPSYS_UNCONNECTED_329 ;
wire SYNOPSYS_UNCONNECTED_330 ;
wire SYNOPSYS_UNCONNECTED_331 ;
wire SYNOPSYS_UNCONNECTED_332 ;
wire SYNOPSYS_UNCONNECTED_333 ;
wire SYNOPSYS_UNCONNECTED_334 ;
wire SYNOPSYS_UNCONNECTED_335 ;
wire SYNOPSYS_UNCONNECTED_336 ;
wire SYNOPSYS_UNCONNECTED_337 ;
wire SYNOPSYS_UNCONNECTED_338 ;
wire SYNOPSYS_UNCONNECTED_339 ;
wire SYNOPSYS_UNCONNECTED_340 ;
wire SYNOPSYS_UNCONNECTED_341 ;
wire SYNOPSYS_UNCONNECTED_342 ;
wire SYNOPSYS_UNCONNECTED_343 ;
wire SYNOPSYS_UNCONNECTED_344 ;
wire SYNOPSYS_UNCONNECTED_345 ;
wire SYNOPSYS_UNCONNECTED_346 ;
wire SYNOPSYS_UNCONNECTED_347 ;
wire SYNOPSYS_UNCONNECTED_348 ;
wire SYNOPSYS_UNCONNECTED_349 ;
wire SYNOPSYS_UNCONNECTED_350 ;
wire SYNOPSYS_UNCONNECTED_351 ;
wire SYNOPSYS_UNCONNECTED_352 ;
wire SYNOPSYS_UNCONNECTED_353 ;
wire SYNOPSYS_UNCONNECTED_354 ;
wire SYNOPSYS_UNCONNECTED_355 ;
wire SYNOPSYS_UNCONNECTED_356 ;
wire SYNOPSYS_UNCONNECTED_357 ;
wire SYNOPSYS_UNCONNECTED_358 ;
wire SYNOPSYS_UNCONNECTED_359 ;
wire SYNOPSYS_UNCONNECTED_360 ;
wire SYNOPSYS_UNCONNECTED_361 ;
wire SYNOPSYS_UNCONNECTED_362 ;
wire SYNOPSYS_UNCONNECTED_363 ;
wire SYNOPSYS_UNCONNECTED_364 ;
wire SYNOPSYS_UNCONNECTED_365 ;
wire SYNOPSYS_UNCONNECTED_366 ;
wire SYNOPSYS_UNCONNECTED_367 ;
wire SYNOPSYS_UNCONNECTED_368 ;
wire SYNOPSYS_UNCONNECTED_369 ;
wire SYNOPSYS_UNCONNECTED_370 ;
wire SYNOPSYS_UNCONNECTED_371 ;
wire SYNOPSYS_UNCONNECTED_372 ;
wire SYNOPSYS_UNCONNECTED_373 ;
wire SYNOPSYS_UNCONNECTED_374 ;
wire SYNOPSYS_UNCONNECTED_375 ;
wire SYNOPSYS_UNCONNECTED_376 ;
wire SYNOPSYS_UNCONNECTED_377 ;
wire SYNOPSYS_UNCONNECTED_378 ;
wire SYNOPSYS_UNCONNECTED_379 ;
wire SYNOPSYS_UNCONNECTED_380 ;
wire SYNOPSYS_UNCONNECTED_381 ;
wire SYNOPSYS_UNCONNECTED_382 ;
wire SYNOPSYS_UNCONNECTED_383 ;
wire SYNOPSYS_UNCONNECTED_384 ;
wire SYNOPSYS_UNCONNECTED_385 ;
wire SYNOPSYS_UNCONNECTED_386 ;
wire SYNOPSYS_UNCONNECTED_387 ;
wire SYNOPSYS_UNCONNECTED_388 ;
wire SYNOPSYS_UNCONNECTED_389 ;
wire SYNOPSYS_UNCONNECTED_390 ;
wire SYNOPSYS_UNCONNECTED_391 ;
wire SYNOPSYS_UNCONNECTED_392 ;
wire SYNOPSYS_UNCONNECTED_393 ;
wire SYNOPSYS_UNCONNECTED_394 ;
wire SYNOPSYS_UNCONNECTED_395 ;
wire SYNOPSYS_UNCONNECTED_396 ;
wire SYNOPSYS_UNCONNECTED_397 ;
wire SYNOPSYS_UNCONNECTED_398 ;
wire SYNOPSYS_UNCONNECTED_399 ;
wire SYNOPSYS_UNCONNECTED_400 ;
wire SYNOPSYS_UNCONNECTED_401 ;
wire SYNOPSYS_UNCONNECTED_402 ;
wire SYNOPSYS_UNCONNECTED_403 ;
wire SYNOPSYS_UNCONNECTED_404 ;
wire SYNOPSYS_UNCONNECTED_405 ;
wire SYNOPSYS_UNCONNECTED_406 ;
wire SYNOPSYS_UNCONNECTED_407 ;
wire SYNOPSYS_UNCONNECTED_408 ;
wire SYNOPSYS_UNCONNECTED_409 ;
wire SYNOPSYS_UNCONNECTED_410 ;
wire SYNOPSYS_UNCONNECTED_411 ;
wire SYNOPSYS_UNCONNECTED_412 ;
wire SYNOPSYS_UNCONNECTED_413 ;
wire SYNOPSYS_UNCONNECTED_414 ;
wire SYNOPSYS_UNCONNECTED_415 ;
wire SYNOPSYS_UNCONNECTED_416 ;
wire SYNOPSYS_UNCONNECTED_417 ;
wire SYNOPSYS_UNCONNECTED_418 ;
wire SYNOPSYS_UNCONNECTED_419 ;
wire SYNOPSYS_UNCONNECTED_420 ;
wire SYNOPSYS_UNCONNECTED_421 ;
wire SYNOPSYS_UNCONNECTED_422 ;
wire SYNOPSYS_UNCONNECTED_423 ;
wire SYNOPSYS_UNCONNECTED_424 ;
wire SYNOPSYS_UNCONNECTED_425 ;
wire SYNOPSYS_UNCONNECTED_426 ;
wire SYNOPSYS_UNCONNECTED_427 ;
wire SYNOPSYS_UNCONNECTED_428 ;
wire SYNOPSYS_UNCONNECTED_429 ;
wire SYNOPSYS_UNCONNECTED_430 ;
wire SYNOPSYS_UNCONNECTED_431 ;
wire SYNOPSYS_UNCONNECTED_432 ;
wire SYNOPSYS_UNCONNECTED_433 ;
wire SYNOPSYS_UNCONNECTED_434 ;
wire SYNOPSYS_UNCONNECTED_435 ;
wire SYNOPSYS_UNCONNECTED_436 ;
wire SYNOPSYS_UNCONNECTED_437 ;
wire SYNOPSYS_UNCONNECTED_438 ;
wire SYNOPSYS_UNCONNECTED_439 ;
wire SYNOPSYS_UNCONNECTED_440 ;
wire SYNOPSYS_UNCONNECTED_441 ;
wire SYNOPSYS_UNCONNECTED_442 ;
wire SYNOPSYS_UNCONNECTED_443 ;
wire SYNOPSYS_UNCONNECTED_444 ;
wire SYNOPSYS_UNCONNECTED_445 ;
wire SYNOPSYS_UNCONNECTED_446 ;
wire SYNOPSYS_UNCONNECTED_447 ;
wire SYNOPSYS_UNCONNECTED_448 ;
wire SYNOPSYS_UNCONNECTED_449 ;
wire SYNOPSYS_UNCONNECTED_450 ;
wire SYNOPSYS_UNCONNECTED_451 ;
wire SYNOPSYS_UNCONNECTED_452 ;
wire SYNOPSYS_UNCONNECTED_453 ;
wire SYNOPSYS_UNCONNECTED_454 ;
wire SYNOPSYS_UNCONNECTED_455 ;
wire SYNOPSYS_UNCONNECTED_456 ;
wire SYNOPSYS_UNCONNECTED_457 ;
wire SYNOPSYS_UNCONNECTED_458 ;
wire SYNOPSYS_UNCONNECTED_459 ;
wire SYNOPSYS_UNCONNECTED_460 ;
wire SYNOPSYS_UNCONNECTED_461 ;
wire SYNOPSYS_UNCONNECTED_462 ;
wire SYNOPSYS_UNCONNECTED_463 ;
wire SYNOPSYS_UNCONNECTED_464 ;
wire SYNOPSYS_UNCONNECTED_465 ;
wire SYNOPSYS_UNCONNECTED_466 ;
wire SYNOPSYS_UNCONNECTED_467 ;
wire SYNOPSYS_UNCONNECTED_468 ;
wire SYNOPSYS_UNCONNECTED_469 ;
wire SYNOPSYS_UNCONNECTED_470 ;
wire SYNOPSYS_UNCONNECTED_471 ;
wire SYNOPSYS_UNCONNECTED_472 ;
wire SYNOPSYS_UNCONNECTED_473 ;
wire SYNOPSYS_UNCONNECTED_474 ;
wire SYNOPSYS_UNCONNECTED_475 ;
wire SYNOPSYS_UNCONNECTED_476 ;
wire SYNOPSYS_UNCONNECTED_477 ;
wire SYNOPSYS_UNCONNECTED_478 ;
wire SYNOPSYS_UNCONNECTED_479 ;
wire SYNOPSYS_UNCONNECTED_480 ;
wire SYNOPSYS_UNCONNECTED_481 ;
wire SYNOPSYS_UNCONNECTED_482 ;
wire SYNOPSYS_UNCONNECTED_483 ;
wire SYNOPSYS_UNCONNECTED_484 ;
wire SYNOPSYS_UNCONNECTED_485 ;
wire SYNOPSYS_UNCONNECTED_486 ;
wire SYNOPSYS_UNCONNECTED_487 ;
wire SYNOPSYS_UNCONNECTED_488 ;
wire SYNOPSYS_UNCONNECTED_489 ;
wire SYNOPSYS_UNCONNECTED_490 ;
wire SYNOPSYS_UNCONNECTED_491 ;
wire SYNOPSYS_UNCONNECTED_492 ;
wire SYNOPSYS_UNCONNECTED_493 ;
wire SYNOPSYS_UNCONNECTED_494 ;
wire SYNOPSYS_UNCONNECTED_495 ;
wire SYNOPSYS_UNCONNECTED_496 ;
wire SYNOPSYS_UNCONNECTED_497 ;
wire SYNOPSYS_UNCONNECTED_498 ;
wire SYNOPSYS_UNCONNECTED_499 ;
wire SYNOPSYS_UNCONNECTED_500 ;
wire SYNOPSYS_UNCONNECTED_501 ;
wire SYNOPSYS_UNCONNECTED_502 ;
wire SYNOPSYS_UNCONNECTED_503 ;
wire SYNOPSYS_UNCONNECTED_504 ;
wire SYNOPSYS_UNCONNECTED_505 ;
wire SYNOPSYS_UNCONNECTED_506 ;
wire SYNOPSYS_UNCONNECTED_507 ;
wire SYNOPSYS_UNCONNECTED_508 ;
wire SYNOPSYS_UNCONNECTED_509 ;
wire SYNOPSYS_UNCONNECTED_510 ;
wire SYNOPSYS_UNCONNECTED_511 ;
wire SYNOPSYS_UNCONNECTED_512 ;
wire SYNOPSYS_UNCONNECTED_513 ;
wire SYNOPSYS_UNCONNECTED_514 ;
wire SYNOPSYS_UNCONNECTED_515 ;
wire SYNOPSYS_UNCONNECTED_516 ;
wire SYNOPSYS_UNCONNECTED_517 ;
wire SYNOPSYS_UNCONNECTED_518 ;
wire SYNOPSYS_UNCONNECTED_519 ;
wire SYNOPSYS_UNCONNECTED_520 ;
wire SYNOPSYS_UNCONNECTED_521 ;
wire SYNOPSYS_UNCONNECTED_522 ;
wire SYNOPSYS_UNCONNECTED_523 ;
wire SYNOPSYS_UNCONNECTED_524 ;
wire SYNOPSYS_UNCONNECTED_525 ;
wire SYNOPSYS_UNCONNECTED_526 ;
wire SYNOPSYS_UNCONNECTED_527 ;
wire SYNOPSYS_UNCONNECTED_528 ;
wire SYNOPSYS_UNCONNECTED_529 ;
wire SYNOPSYS_UNCONNECTED_530 ;
wire SYNOPSYS_UNCONNECTED_531 ;
wire SYNOPSYS_UNCONNECTED_532 ;
wire SYNOPSYS_UNCONNECTED_533 ;
wire SYNOPSYS_UNCONNECTED_534 ;
wire SYNOPSYS_UNCONNECTED_535 ;
wire SYNOPSYS_UNCONNECTED_536 ;
wire SYNOPSYS_UNCONNECTED_537 ;
wire SYNOPSYS_UNCONNECTED_538 ;
wire SYNOPSYS_UNCONNECTED_539 ;
wire SYNOPSYS_UNCONNECTED_540 ;
wire SYNOPSYS_UNCONNECTED_541 ;
wire SYNOPSYS_UNCONNECTED_542 ;
wire SYNOPSYS_UNCONNECTED_543 ;
wire SYNOPSYS_UNCONNECTED_544 ;
wire SYNOPSYS_UNCONNECTED_545 ;
wire SYNOPSYS_UNCONNECTED_546 ;
wire SYNOPSYS_UNCONNECTED_547 ;
wire SYNOPSYS_UNCONNECTED_548 ;
wire SYNOPSYS_UNCONNECTED_549 ;
wire SYNOPSYS_UNCONNECTED_550 ;
wire SYNOPSYS_UNCONNECTED_551 ;
wire SYNOPSYS_UNCONNECTED_552 ;
wire SYNOPSYS_UNCONNECTED_553 ;
wire SYNOPSYS_UNCONNECTED_554 ;
wire SYNOPSYS_UNCONNECTED_555 ;
wire SYNOPSYS_UNCONNECTED_556 ;
wire SYNOPSYS_UNCONNECTED_557 ;
wire SYNOPSYS_UNCONNECTED_558 ;
wire SYNOPSYS_UNCONNECTED_559 ;
wire SYNOPSYS_UNCONNECTED_560 ;
wire SYNOPSYS_UNCONNECTED_561 ;
wire SYNOPSYS_UNCONNECTED_562 ;
wire SYNOPSYS_UNCONNECTED_563 ;
wire SYNOPSYS_UNCONNECTED_564 ;
wire SYNOPSYS_UNCONNECTED_565 ;
wire SYNOPSYS_UNCONNECTED_566 ;
wire SYNOPSYS_UNCONNECTED_567 ;
wire SYNOPSYS_UNCONNECTED_568 ;
wire SYNOPSYS_UNCONNECTED_569 ;
wire SYNOPSYS_UNCONNECTED_570 ;
wire SYNOPSYS_UNCONNECTED_571 ;
wire SYNOPSYS_UNCONNECTED_572 ;
wire SYNOPSYS_UNCONNECTED_573 ;
wire SYNOPSYS_UNCONNECTED_574 ;
wire SYNOPSYS_UNCONNECTED_575 ;
wire SYNOPSYS_UNCONNECTED_576 ;
wire SYNOPSYS_UNCONNECTED_577 ;
wire SYNOPSYS_UNCONNECTED_578 ;
wire SYNOPSYS_UNCONNECTED_579 ;
wire SYNOPSYS_UNCONNECTED_580 ;
wire SYNOPSYS_UNCONNECTED_581 ;
wire SYNOPSYS_UNCONNECTED_582 ;
wire SYNOPSYS_UNCONNECTED_583 ;
wire SYNOPSYS_UNCONNECTED_584 ;
wire SYNOPSYS_UNCONNECTED_585 ;
wire SYNOPSYS_UNCONNECTED_586 ;
wire SYNOPSYS_UNCONNECTED_587 ;
wire SYNOPSYS_UNCONNECTED_588 ;
wire SYNOPSYS_UNCONNECTED_589 ;
wire SYNOPSYS_UNCONNECTED_590 ;
wire SYNOPSYS_UNCONNECTED_591 ;
wire SYNOPSYS_UNCONNECTED_592 ;
wire SYNOPSYS_UNCONNECTED_593 ;
wire SYNOPSYS_UNCONNECTED_594 ;
wire SYNOPSYS_UNCONNECTED_595 ;
wire SYNOPSYS_UNCONNECTED_596 ;
wire SYNOPSYS_UNCONNECTED_597 ;
wire SYNOPSYS_UNCONNECTED_598 ;
wire SYNOPSYS_UNCONNECTED_599 ;
wire SYNOPSYS_UNCONNECTED_600 ;
wire SYNOPSYS_UNCONNECTED_601 ;
wire SYNOPSYS_UNCONNECTED_602 ;
wire SYNOPSYS_UNCONNECTED_603 ;
wire SYNOPSYS_UNCONNECTED_604 ;
wire SYNOPSYS_UNCONNECTED_605 ;
wire SYNOPSYS_UNCONNECTED_606 ;
wire SYNOPSYS_UNCONNECTED_607 ;
wire SYNOPSYS_UNCONNECTED_608 ;
wire SYNOPSYS_UNCONNECTED_609 ;
wire SYNOPSYS_UNCONNECTED_610 ;
wire SYNOPSYS_UNCONNECTED_611 ;
wire SYNOPSYS_UNCONNECTED_612 ;
wire SYNOPSYS_UNCONNECTED_613 ;
wire SYNOPSYS_UNCONNECTED_614 ;
wire SYNOPSYS_UNCONNECTED_615 ;
wire SYNOPSYS_UNCONNECTED_616 ;
wire SYNOPSYS_UNCONNECTED_617 ;
wire SYNOPSYS_UNCONNECTED_618 ;
wire SYNOPSYS_UNCONNECTED_619 ;
wire SYNOPSYS_UNCONNECTED_620 ;
wire SYNOPSYS_UNCONNECTED_621 ;
wire SYNOPSYS_UNCONNECTED_622 ;
wire SYNOPSYS_UNCONNECTED_623 ;
wire SYNOPSYS_UNCONNECTED_624 ;
wire SYNOPSYS_UNCONNECTED_625 ;
wire SYNOPSYS_UNCONNECTED_626 ;
wire SYNOPSYS_UNCONNECTED_627 ;
wire SYNOPSYS_UNCONNECTED_628 ;
wire SYNOPSYS_UNCONNECTED_629 ;
wire SYNOPSYS_UNCONNECTED_630 ;
wire SYNOPSYS_UNCONNECTED_631 ;
wire SYNOPSYS_UNCONNECTED_632 ;
wire SYNOPSYS_UNCONNECTED_633 ;
wire SYNOPSYS_UNCONNECTED_634 ;
wire SYNOPSYS_UNCONNECTED_635 ;
wire SYNOPSYS_UNCONNECTED_636 ;
wire SYNOPSYS_UNCONNECTED_637 ;
wire SYNOPSYS_UNCONNECTED_638 ;
wire SYNOPSYS_UNCONNECTED_639 ;
wire SYNOPSYS_UNCONNECTED_640 ;
wire SYNOPSYS_UNCONNECTED_641 ;
wire SYNOPSYS_UNCONNECTED_642 ;
wire SYNOPSYS_UNCONNECTED_643 ;
wire SYNOPSYS_UNCONNECTED_644 ;
wire SYNOPSYS_UNCONNECTED_645 ;
wire SYNOPSYS_UNCONNECTED_646 ;
wire SYNOPSYS_UNCONNECTED_647 ;
wire SYNOPSYS_UNCONNECTED_648 ;
wire SYNOPSYS_UNCONNECTED_649 ;
wire SYNOPSYS_UNCONNECTED_650 ;
wire SYNOPSYS_UNCONNECTED_651 ;
wire SYNOPSYS_UNCONNECTED_652 ;
wire SYNOPSYS_UNCONNECTED_653 ;
wire SYNOPSYS_UNCONNECTED_654 ;
wire SYNOPSYS_UNCONNECTED_655 ;
wire SYNOPSYS_UNCONNECTED_656 ;
wire SYNOPSYS_UNCONNECTED_657 ;
wire SYNOPSYS_UNCONNECTED_658 ;
wire SYNOPSYS_UNCONNECTED_659 ;
wire SYNOPSYS_UNCONNECTED_660 ;
wire SYNOPSYS_UNCONNECTED_661 ;
wire SYNOPSYS_UNCONNECTED_662 ;
wire SYNOPSYS_UNCONNECTED_663 ;
wire SYNOPSYS_UNCONNECTED_664 ;
wire SYNOPSYS_UNCONNECTED_665 ;
wire SYNOPSYS_UNCONNECTED_666 ;
wire SYNOPSYS_UNCONNECTED_667 ;
wire SYNOPSYS_UNCONNECTED_668 ;
wire SYNOPSYS_UNCONNECTED_669 ;
wire SYNOPSYS_UNCONNECTED_670 ;
wire SYNOPSYS_UNCONNECTED_671 ;
wire SYNOPSYS_UNCONNECTED_672 ;
wire SYNOPSYS_UNCONNECTED_673 ;
wire SYNOPSYS_UNCONNECTED_674 ;
wire SYNOPSYS_UNCONNECTED_675 ;
wire SYNOPSYS_UNCONNECTED_676 ;
wire SYNOPSYS_UNCONNECTED_677 ;
wire SYNOPSYS_UNCONNECTED_678 ;
wire SYNOPSYS_UNCONNECTED_679 ;
wire SYNOPSYS_UNCONNECTED_680 ;
wire SYNOPSYS_UNCONNECTED_681 ;
wire SYNOPSYS_UNCONNECTED_682 ;
wire SYNOPSYS_UNCONNECTED_683 ;
wire SYNOPSYS_UNCONNECTED_684 ;
wire SYNOPSYS_UNCONNECTED_685 ;
wire SYNOPSYS_UNCONNECTED_686 ;
wire SYNOPSYS_UNCONNECTED_687 ;
wire SYNOPSYS_UNCONNECTED_688 ;
wire SYNOPSYS_UNCONNECTED_689 ;
wire SYNOPSYS_UNCONNECTED_690 ;
wire SYNOPSYS_UNCONNECTED_691 ;
wire SYNOPSYS_UNCONNECTED_692 ;
wire SYNOPSYS_UNCONNECTED_693 ;
wire SYNOPSYS_UNCONNECTED_694 ;
wire SYNOPSYS_UNCONNECTED_695 ;
wire SYNOPSYS_UNCONNECTED_696 ;
wire SYNOPSYS_UNCONNECTED_697 ;
wire SYNOPSYS_UNCONNECTED_698 ;
wire SYNOPSYS_UNCONNECTED_699 ;
wire SYNOPSYS_UNCONNECTED_700 ;
wire SYNOPSYS_UNCONNECTED_701 ;
wire SYNOPSYS_UNCONNECTED_702 ;
wire SYNOPSYS_UNCONNECTED_703 ;
wire SYNOPSYS_UNCONNECTED_704 ;
wire SYNOPSYS_UNCONNECTED_705 ;
wire SYNOPSYS_UNCONNECTED_706 ;
wire SYNOPSYS_UNCONNECTED_707 ;
wire SYNOPSYS_UNCONNECTED_708 ;
wire SYNOPSYS_UNCONNECTED_709 ;
wire SYNOPSYS_UNCONNECTED_710 ;
wire SYNOPSYS_UNCONNECTED_711 ;
wire SYNOPSYS_UNCONNECTED_712 ;
wire SYNOPSYS_UNCONNECTED_713 ;
wire SYNOPSYS_UNCONNECTED_714 ;
wire SYNOPSYS_UNCONNECTED_715 ;
wire SYNOPSYS_UNCONNECTED_716 ;
wire SYNOPSYS_UNCONNECTED_717 ;
wire SYNOPSYS_UNCONNECTED_718 ;
wire SYNOPSYS_UNCONNECTED_719 ;
wire SYNOPSYS_UNCONNECTED_720 ;
wire SYNOPSYS_UNCONNECTED_721 ;
wire SYNOPSYS_UNCONNECTED_722 ;
wire SYNOPSYS_UNCONNECTED_723 ;
wire SYNOPSYS_UNCONNECTED_724 ;
wire SYNOPSYS_UNCONNECTED_725 ;
wire SYNOPSYS_UNCONNECTED_726 ;
wire SYNOPSYS_UNCONNECTED_727 ;
wire SYNOPSYS_UNCONNECTED_728 ;
wire SYNOPSYS_UNCONNECTED_729 ;
wire SYNOPSYS_UNCONNECTED_730 ;
wire SYNOPSYS_UNCONNECTED_731 ;
wire SYNOPSYS_UNCONNECTED_732 ;
wire SYNOPSYS_UNCONNECTED_733 ;
wire SYNOPSYS_UNCONNECTED_734 ;
wire SYNOPSYS_UNCONNECTED_735 ;
wire SYNOPSYS_UNCONNECTED_736 ;
wire SYNOPSYS_UNCONNECTED_737 ;
wire SYNOPSYS_UNCONNECTED_738 ;
wire SYNOPSYS_UNCONNECTED_739 ;
wire SYNOPSYS_UNCONNECTED_740 ;
wire SYNOPSYS_UNCONNECTED_741 ;
wire SYNOPSYS_UNCONNECTED_742 ;
wire SYNOPSYS_UNCONNECTED_743 ;
wire SYNOPSYS_UNCONNECTED_744 ;
wire SYNOPSYS_UNCONNECTED_745 ;
wire SYNOPSYS_UNCONNECTED_746 ;
wire SYNOPSYS_UNCONNECTED_747 ;
wire SYNOPSYS_UNCONNECTED_748 ;
wire SYNOPSYS_UNCONNECTED_749 ;
wire SYNOPSYS_UNCONNECTED_750 ;
wire SYNOPSYS_UNCONNECTED_751 ;
wire SYNOPSYS_UNCONNECTED_752 ;
wire SYNOPSYS_UNCONNECTED_753 ;
wire SYNOPSYS_UNCONNECTED_754 ;
wire SYNOPSYS_UNCONNECTED_755 ;
wire SYNOPSYS_UNCONNECTED_756 ;
wire SYNOPSYS_UNCONNECTED_757 ;
wire SYNOPSYS_UNCONNECTED_758 ;
wire SYNOPSYS_UNCONNECTED_759 ;
wire SYNOPSYS_UNCONNECTED_760 ;
wire SYNOPSYS_UNCONNECTED_761 ;
wire SYNOPSYS_UNCONNECTED_762 ;
wire SYNOPSYS_UNCONNECTED_763 ;
wire SYNOPSYS_UNCONNECTED_764 ;
wire SYNOPSYS_UNCONNECTED_765 ;
wire SYNOPSYS_UNCONNECTED_766 ;
wire SYNOPSYS_UNCONNECTED_767 ;
wire SYNOPSYS_UNCONNECTED_768 ;
wire SYNOPSYS_UNCONNECTED_769 ;
wire SYNOPSYS_UNCONNECTED_770 ;
wire SYNOPSYS_UNCONNECTED_771 ;
wire SYNOPSYS_UNCONNECTED_772 ;
wire SYNOPSYS_UNCONNECTED_773 ;
wire SYNOPSYS_UNCONNECTED_774 ;
wire SYNOPSYS_UNCONNECTED_775 ;
wire SYNOPSYS_UNCONNECTED_776 ;
wire SYNOPSYS_UNCONNECTED_777 ;
wire SYNOPSYS_UNCONNECTED_778 ;
wire SYNOPSYS_UNCONNECTED_779 ;
wire SYNOPSYS_UNCONNECTED_780 ;
wire SYNOPSYS_UNCONNECTED_781 ;
wire SYNOPSYS_UNCONNECTED_782 ;
wire SYNOPSYS_UNCONNECTED_783 ;
wire SYNOPSYS_UNCONNECTED_784 ;
wire SYNOPSYS_UNCONNECTED_785 ;
wire SYNOPSYS_UNCONNECTED_786 ;
wire SYNOPSYS_UNCONNECTED_787 ;
wire SYNOPSYS_UNCONNECTED_788 ;
wire SYNOPSYS_UNCONNECTED_789 ;
wire SYNOPSYS_UNCONNECTED_790 ;
wire SYNOPSYS_UNCONNECTED_791 ;
wire SYNOPSYS_UNCONNECTED_792 ;
wire SYNOPSYS_UNCONNECTED_793 ;
wire SYNOPSYS_UNCONNECTED_794 ;
wire SYNOPSYS_UNCONNECTED_795 ;
wire SYNOPSYS_UNCONNECTED_796 ;
wire SYNOPSYS_UNCONNECTED_797 ;
wire SYNOPSYS_UNCONNECTED_798 ;
wire SYNOPSYS_UNCONNECTED_799 ;
wire SYNOPSYS_UNCONNECTED_800 ;
wire SYNOPSYS_UNCONNECTED_801 ;
wire SYNOPSYS_UNCONNECTED_802 ;
wire SYNOPSYS_UNCONNECTED_803 ;
wire SYNOPSYS_UNCONNECTED_804 ;
wire SYNOPSYS_UNCONNECTED_805 ;
wire SYNOPSYS_UNCONNECTED_806 ;
wire SYNOPSYS_UNCONNECTED_807 ;
wire SYNOPSYS_UNCONNECTED_808 ;
wire SYNOPSYS_UNCONNECTED_809 ;
wire SYNOPSYS_UNCONNECTED_810 ;
wire SYNOPSYS_UNCONNECTED_811 ;
wire SYNOPSYS_UNCONNECTED_812 ;
wire SYNOPSYS_UNCONNECTED_813 ;
wire SYNOPSYS_UNCONNECTED_814 ;
wire SYNOPSYS_UNCONNECTED_815 ;
wire SYNOPSYS_UNCONNECTED_816 ;
wire SYNOPSYS_UNCONNECTED_817 ;
wire SYNOPSYS_UNCONNECTED_818 ;
wire SYNOPSYS_UNCONNECTED_819 ;
wire SYNOPSYS_UNCONNECTED_820 ;
wire SYNOPSYS_UNCONNECTED_821 ;
wire SYNOPSYS_UNCONNECTED_822 ;
wire SYNOPSYS_UNCONNECTED_823 ;
wire SYNOPSYS_UNCONNECTED_824 ;
wire SYNOPSYS_UNCONNECTED_825 ;
wire SYNOPSYS_UNCONNECTED_826 ;
wire SYNOPSYS_UNCONNECTED_827 ;
wire SYNOPSYS_UNCONNECTED_828 ;
wire SYNOPSYS_UNCONNECTED_829 ;
wire SYNOPSYS_UNCONNECTED_830 ;
wire SYNOPSYS_UNCONNECTED_831 ;
wire SYNOPSYS_UNCONNECTED_832 ;
wire SYNOPSYS_UNCONNECTED_833 ;
wire SYNOPSYS_UNCONNECTED_834 ;
wire SYNOPSYS_UNCONNECTED_835 ;
wire SYNOPSYS_UNCONNECTED_836 ;
wire SYNOPSYS_UNCONNECTED_837 ;
wire SYNOPSYS_UNCONNECTED_838 ;
wire SYNOPSYS_UNCONNECTED_839 ;
wire SYNOPSYS_UNCONNECTED_840 ;
wire SYNOPSYS_UNCONNECTED_841 ;
wire SYNOPSYS_UNCONNECTED_842 ;
wire SYNOPSYS_UNCONNECTED_843 ;
wire SYNOPSYS_UNCONNECTED_844 ;
wire SYNOPSYS_UNCONNECTED_845 ;
wire SYNOPSYS_UNCONNECTED_846 ;
wire SYNOPSYS_UNCONNECTED_847 ;
wire SYNOPSYS_UNCONNECTED_848 ;
wire SYNOPSYS_UNCONNECTED_849 ;
wire SYNOPSYS_UNCONNECTED_850 ;
wire SYNOPSYS_UNCONNECTED_851 ;
wire SYNOPSYS_UNCONNECTED_852 ;
wire SYNOPSYS_UNCONNECTED_853 ;
wire SYNOPSYS_UNCONNECTED_854 ;
wire SYNOPSYS_UNCONNECTED_855 ;
wire SYNOPSYS_UNCONNECTED_856 ;
wire SYNOPSYS_UNCONNECTED_857 ;
wire SYNOPSYS_UNCONNECTED_858 ;
wire SYNOPSYS_UNCONNECTED_859 ;
wire SYNOPSYS_UNCONNECTED_860 ;
wire SYNOPSYS_UNCONNECTED_861 ;
wire SYNOPSYS_UNCONNECTED_862 ;
wire SYNOPSYS_UNCONNECTED_863 ;
wire SYNOPSYS_UNCONNECTED_864 ;
wire SYNOPSYS_UNCONNECTED_865 ;
wire SYNOPSYS_UNCONNECTED_866 ;
wire SYNOPSYS_UNCONNECTED_867 ;
wire SYNOPSYS_UNCONNECTED_868 ;
wire SYNOPSYS_UNCONNECTED_869 ;
wire SYNOPSYS_UNCONNECTED_870 ;
wire SYNOPSYS_UNCONNECTED_871 ;
wire SYNOPSYS_UNCONNECTED_872 ;
wire SYNOPSYS_UNCONNECTED_873 ;
wire SYNOPSYS_UNCONNECTED_874 ;
wire SYNOPSYS_UNCONNECTED_875 ;
wire SYNOPSYS_UNCONNECTED_876 ;
wire SYNOPSYS_UNCONNECTED_877 ;
wire SYNOPSYS_UNCONNECTED_878 ;
wire SYNOPSYS_UNCONNECTED_879 ;
wire SYNOPSYS_UNCONNECTED_880 ;
wire SYNOPSYS_UNCONNECTED_881 ;
wire SYNOPSYS_UNCONNECTED_882 ;
wire SYNOPSYS_UNCONNECTED_883 ;
wire SYNOPSYS_UNCONNECTED_884 ;
wire SYNOPSYS_UNCONNECTED_885 ;
wire SYNOPSYS_UNCONNECTED_886 ;
wire SYNOPSYS_UNCONNECTED_887 ;
wire SYNOPSYS_UNCONNECTED_888 ;
wire SYNOPSYS_UNCONNECTED_889 ;
wire SYNOPSYS_UNCONNECTED_890 ;
wire SYNOPSYS_UNCONNECTED_891 ;
wire SYNOPSYS_UNCONNECTED_892 ;
wire SYNOPSYS_UNCONNECTED_893 ;
wire SYNOPSYS_UNCONNECTED_894 ;
wire SYNOPSYS_UNCONNECTED_895 ;
wire SYNOPSYS_UNCONNECTED_896 ;
wire SYNOPSYS_UNCONNECTED_897 ;
wire SYNOPSYS_UNCONNECTED_898 ;
wire SYNOPSYS_UNCONNECTED_899 ;
wire SYNOPSYS_UNCONNECTED_900 ;
wire SYNOPSYS_UNCONNECTED_901 ;
wire SYNOPSYS_UNCONNECTED_902 ;
wire SYNOPSYS_UNCONNECTED_903 ;
wire SYNOPSYS_UNCONNECTED_904 ;
wire SYNOPSYS_UNCONNECTED_905 ;
wire SYNOPSYS_UNCONNECTED_906 ;

DFFR_X1 \rst_sync_q_reg[0] ( .D ( 1'b1 ) , .CK ( ZCTSNET_33 ) , 
    .RN ( rst_n ) , .Q ( rst_sync_q[0] ) , .QN ( SYNOPSYS_UNCONNECTED_1 ) ) ;
DFFR_X1 \u_fsm/idx_q_reg[k][1] ( .D ( \u_fsm/idx_d[k][1] ) , 
    .CK ( \clk_clock_gate_u_fsm/idx_q_reg_42 ) , .RN ( HFSNET_115 ) , 
    .Q ( \cnt_idx[k][1] ) , .QN ( SYNOPSYS_UNCONNECTED_2 ) ) ;
DFFR_X1 \u_shift_reg/deser_q_reg[6] ( .D ( deser_q[5] ) , 
    .CK ( \clk_clock_gate_u_shift_reg/deser_q_reg ) , .RN ( HFSNET_132 ) , 
    .Q ( deser_q[6] ) , .QN ( SYNOPSYS_UNCONNECTED_3 ) ) ;
OAI22_X1 ctmi_18515 ( .A1 ( ctmn_14814 ) , .A2 ( ctmn_15313 ) , 
    .B1 ( ctmn_15308 ) , .B2 ( ctmn_15312 ) , .ZN ( \u_fsm/phase_d[0] [0] ) ) ;
DFFS_X1 \u_fsm/state_q_reg[1] ( .D ( phfnn_1814 ) , .CK ( ZCTSNET_33 ) , 
    .SN ( HFSNET_131 ) , .Q ( ctmn_14760 ) , .QN ( state[1] ) ) ;
DFFR_X1 \u_fsm/bit_cnt_q_reg[2] ( .D ( \u_fsm/bit_cnt_d [2] ) , 
    .CK ( \clk_clock_gate_u_shift_reg/deser_q_reg ) , .RN ( HFSNET_132 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_4 ) , .QN ( ctmn_14768 ) ) ;
NAND2_X1 ctmi_20303 ( .A1 ( \u_folded_mac/N108 ) , .A2 ( HFSNET_52 ) , 
    .ZN ( N7344 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[4][7] ( .D ( copt_net_1895 ) , 
    .CK ( ZCTSNET_0 ) , .RN ( HFSNET_132 ) , 
    .Q ( \u_shift_reg/lb1_q[4] [7] ) , .QN ( SYNOPSYS_UNCONNECTED_5 ) ) ;
DFFR_X1 \u_out_reg/pred_q_reg ( .D ( \u_out_reg/N1 ) , .CK ( ZCTSNET_33 ) , 
    .RN ( HFSNET_115 ) , .Q ( pred_out ) , .QN ( SYNOPSYS_UNCONNECTED_6 ) ) ;
CLKGATETST_X1 \u_dp_cg/u_icg ( .CK ( clk ) , .E ( _0_net_ ) , .SE ( 1'b0 ) , 
    .GCK ( clk_dp ) ) ;
INV_X1 ctmTdsLR_1_2088 ( .A ( ctmn_14827 ) , .ZN ( tmp_net1850 ) ) ;
DFFR_X1 \u_fsm/fl_cnt_q_reg[0] ( .D ( \u_fsm/fl_cnt_d [0] ) , 
    .CK ( \clk_clock_gate_u_fsm/fl_layer_q_reg ) , .RN ( HFSNET_129 ) , 
    .Q ( \u_fsm/fl_cnt_q [0] ) , .QN ( SYNOPSYS_UNCONNECTED_7 ) ) ;
INV_X1 phfnr_buf_1460 ( .A ( ctmn_14807 ) , .ZN ( phfnn_1575 ) ) ;
NAND2_X1 ctmi_17736 ( .A1 ( \cnt_idx[layer][0] ) , 
    .A2 ( \cnt_idx[layer][1] ) , .ZN ( ctmn_14761 ) ) ;
OAI22_X1 ctmi_20320 ( .A1 ( \cnt_idx[k][2] ) , .A2 ( ctmn_16699 ) , 
    .B1 ( ctmn_16700 ) , .B2 ( clkgt_enable_net_652 ) , 
    .ZN ( \u_fsm/idx_d[k][2] ) ) ;
NAND2_X1 ctmi_20304 ( .A1 ( \u_folded_mac/N107 ) , .A2 ( HFSNET_52 ) , 
    .ZN ( N7345 ) ) ;
MUX2_X1 ctmi_20329 ( .A ( ctmn_16706 ) , .B ( acc_q[7] ) , .S ( HFSNET_19 ) , 
    .Z ( \u_folded_mac/acc_base [7] ) ) ;
DFFR_X1 \u_fsm/idx_q_reg[oc][2] ( .D ( \u_fsm/idx_d[oc][2] ) , 
    .CK ( \clk_clock_gate_u_fsm/idx_q_reg_41 ) , .RN ( HFSNET_115 ) , 
    .Q ( \cnt_idx[oc][2] ) , .QN ( ctmn_14804 ) ) ;
DFFR_X1 \u_out_reg/valid_q_reg ( .D ( valid_d ) , .CK ( ZCTSNET_33 ) , 
    .RN ( HFSNET_115 ) , .Q ( valid_out ) , .QN ( SYNOPSYS_UNCONNECTED_8 ) ) ;
DFFR_X1 \u_fsm/idx_q_reg[layer][1] ( .D ( copt_net_1942 ) , 
    .CK ( \clk_clock_gate_u_fsm/idx_q_reg_41 ) , .RN ( HFSNET_115 ) , 
    .Q ( \cnt_idx[layer][1] ) , .QN ( ctmn_14795 ) ) ;
DFFR_X1 \u_fsm/idx_q_reg[layer][0] ( .D ( copt_net_1915 ) , 
    .CK ( \clk_clock_gate_u_fsm/idx_q_reg_41 ) , .RN ( HFSNET_130 ) , 
    .Q ( \cnt_idx[layer][0] ) , .QN ( ctmn_14785 ) ) ;
DFFR_X1 \u_fsm/bit_cnt_q_reg[0] ( .D ( \u_fsm/bit_cnt_d [0] ) , 
    .CK ( \clk_clock_gate_u_shift_reg/deser_q_reg ) , .RN ( HFSNET_132 ) , 
    .Q ( \u_fsm/bit_cnt_q [0] ) , .QN ( SYNOPSYS_UNCONNECTED_9 ) ) ;
DFFR_X1 \u_fsm/idx_q_reg[oc][3] ( .D ( \u_fsm/idx_d[oc][3] ) , 
    .CK ( \clk_clock_gate_u_fsm/idx_q_reg_41 ) , .RN ( HFSNET_115 ) , 
    .Q ( \cnt_idx[oc][3] ) , .QN ( ctmn_14807 ) ) ;
DFFR_X1 \u_fsm/phase_q_reg[2][1] ( .D ( \u_fsm/phase_d[2] [1] ) , 
    .CK ( \clk_clock_gate_u_fsm/phase_q_reg ) , .RN ( HFSNET_115 ) , 
    .Q ( \u_fsm/phase_q[2] [1] ) , .QN ( ctmn_15305 ) ) ;
DFFR_X1 \u_fsm/idx_q_reg[oc][1] ( .D ( \u_fsm/idx_d[oc][1] ) , 
    .CK ( \clk_clock_gate_u_fsm/idx_q_reg_41 ) , .RN ( copt_net_1880 ) , 
    .Q ( \cnt_idx[oc][1] ) , .QN ( ctmn_14893 ) ) ;
INV_X1 phfnr_buf_1461 ( .A ( ctmn_14761 ) , .ZN ( phfnn_1576 ) ) ;
DFFR_X1 \u_fsm/idx_q_reg[ic][3] ( .D ( \u_fsm/idx_d[ic][3] ) , 
    .CK ( \clk_clock_gate_u_fsm/idx_q_reg ) , .RN ( HFSNET_115 ) , 
    .Q ( \cnt_idx[ic][3] ) , .QN ( ctmn_14845 ) ) ;
DFFR_X1 \u_fsm/idx_q_reg[ic][2] ( .D ( \u_fsm/idx_d[ic][2] ) , 
    .CK ( \clk_clock_gate_u_fsm/idx_q_reg ) , .RN ( HFSNET_128 ) , 
    .Q ( \cnt_idx[ic][2] ) , .QN ( ctmn_14842 ) ) ;
DFFR_X1 \u_fsm/idx_q_reg[ic][1] ( .D ( \u_fsm/idx_d[ic][1] ) , 
    .CK ( \clk_clock_gate_u_fsm/idx_q_reg ) , .RN ( HFSNET_128 ) , 
    .Q ( \cnt_idx[ic][1] ) , .QN ( ctmn_14837 ) ) ;
DFFR_X1 \u_fsm/idx_q_reg[ic][0] ( .D ( \u_fsm/idx_d[ic][0] ) , 
    .CK ( \clk_clock_gate_u_fsm/idx_q_reg ) , .RN ( HFSNET_128 ) , 
    .Q ( \cnt_idx[ic][0] ) , .QN ( ctmn_14836 ) ) ;
AOI22_X1 ctmi_19824 ( .A1 ( HFSNET_21 ) , .A2 ( \gap_sum[1] [9] ) , 
    .B1 ( ctmn_14966 ) , .B2 ( \gap_sum[2] [9] ) , .ZN ( ctmn_16600_CDR1 ) ) ;
NAND2_X1 ctmi_17899 ( .A1 ( phfnn_1587 ) , .A2 ( ctmn_14834 ) , 
    .ZN ( ctmn_14907 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[3][2] ( .D ( \u_shift_reg/N15 ) , 
    .CK ( ZCTSNET_1 ) , .RN ( HFSNET_113 ) , 
    .Q ( \u_shift_reg/lb1_q[3] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_10 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][4][3] ( .D ( \u_shift_reg/N116 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_74 ) , 
    .Q ( \u_shift_reg/lb2_q[1][4] [3] ) , .QN ( ctmn_16357 ) ) ;
DFFR_X1 \u_fsm/phase_q_reg[2][0] ( .D ( \u_fsm/phase_d[2] [0] ) , 
    .CK ( \clk_clock_gate_u_fsm/phase_q_reg ) , .RN ( HFSNET_115 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_11 ) , .QN ( ctmn_14813 ) ) ;
DFFR_X1 \u_fsm/phase_q_reg[1][1] ( .D ( \u_fsm/phase_d[1] [1] ) , 
    .CK ( \clk_clock_gate_u_fsm/phase_q_reg ) , .RN ( HFSNET_115 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_12 ) , .QN ( ctmn_14817 ) ) ;
DFFR_X1 \u_fsm/phase_q_reg[1][0] ( .D ( \u_fsm/phase_d[1] [0] ) , 
    .CK ( \clk_clock_gate_u_fsm/phase_q_reg ) , .RN ( HFSNET_115 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_13 ) , .QN ( ctmn_14812 ) ) ;
DFFR_X1 \u_fsm/phase_q_reg[0][1] ( .D ( \u_fsm/phase_d[0] [1] ) , 
    .CK ( \clk_clock_gate_u_fsm/phase_q_reg ) , .RN ( HFSNET_115 ) , 
    .Q ( \u_fsm/phase_q[0] [1] ) , .QN ( ctmn_15311 ) ) ;
DFFR_X1 \u_fsm/phase_q_reg[0][0] ( .D ( \u_fsm/phase_d[0] [0] ) , 
    .CK ( \clk_clock_gate_u_fsm/phase_q_reg ) , .RN ( HFSNET_115 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_14 ) , .QN ( ctmn_14814 ) ) ;
DFFR_X1 \u_fsm/warm_q_reg[2][1] ( .D ( \u_fsm/warm_d[2] [1] ) , 
    .CK ( \clk_clock_gate_u_fsm/warm_q_reg ) , .RN ( HFSNET_129 ) , 
    .Q ( \u_fsm/warm_q[2] [1] ) , .QN ( ctmn_14823 ) ) ;
DFFR_X1 \u_fsm/warm_q_reg[2][0] ( .D ( \u_fsm/warm_d[2] [0] ) , 
    .CK ( \clk_clock_gate_u_fsm/warm_q_reg ) , .RN ( HFSNET_129 ) , 
    .Q ( \u_fsm/warm_q[2] [0] ) , .QN ( ctmn_15299 ) ) ;
DFFR_X1 \u_fsm/warm_q_reg[1][1] ( .D ( \u_fsm/warm_d[1] [1] ) , 
    .CK ( \clk_clock_gate_u_fsm/warm_q_reg ) , .RN ( HFSNET_130 ) , 
    .Q ( \u_fsm/warm_q[1] [1] ) , .QN ( ctmn_14824 ) ) ;
DFFR_X1 \u_fsm/warm_q_reg[1][0] ( .D ( \u_fsm/warm_d[1] [0] ) , 
    .CK ( \clk_clock_gate_u_fsm/warm_q_reg ) , .RN ( HFSNET_129 ) , 
    .Q ( \u_fsm/warm_q[1] [0] ) , .QN ( ctmn_15298 ) ) ;
DFFR_X1 \u_fsm/warm_q_reg[0][0] ( .D ( SEQMAP_NET_7456 ) , 
    .CK ( ZCTSNET_33 ) , .RN ( HFSNET_131 ) , .Q ( \u_fsm/warm_q[0] [0] ) , 
    .QN ( ctmn_16696 ) ) ;
DFFR_X1 \u_fsm/smp_cnt_q_reg[10] ( .D ( clkgt_nextstate_net_733 ) , 
    .CK ( \clk_clock_gate_u_fsm/smp_cnt_q_reg ) , .RN ( HFSNET_129 ) , 
    .Q ( sample_cnt[10] ) , .QN ( ctmn_16701 ) ) ;
DFFR_X1 \u_fsm/warm_q_reg[0][1] ( .D ( SEQMAP_NET_7452 ) , 
    .CK ( ZCTSNET_33 ) , .RN ( HFSNET_131 ) , .Q ( \u_fsm/warm_q[0] [1] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_15 ) ) ;
DFFR_X1 \u_fsm/smp_cnt_q_reg[9] ( .D ( clkgt_nextstate_net_778 ) , 
    .CK ( \clk_clock_gate_u_fsm/smp_cnt_q_reg ) , .RN ( HFSNET_129 ) , 
    .Q ( sample_cnt[9] ) , .QN ( ctmn_15224 ) ) ;
DFFS_X1 \u_fsm/smp_cnt_q_reg[8] ( .D ( ctmn_15223 ) , 
    .CK ( \clk_clock_gate_u_fsm/smp_cnt_q_reg ) , .SN ( HFSNET_127 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_16 ) , .QN ( sample_cnt[8] ) ) ;
DFFR_X1 \u_fsm/smp_cnt_q_reg[7] ( .D ( clkgt_nextstate_net_768 ) , 
    .CK ( \clk_clock_gate_u_fsm/smp_cnt_q_reg ) , .RN ( HFSNET_129 ) , 
    .Q ( sample_cnt[7] ) , .QN ( ctmn_15220 ) ) ;
DFFR_X1 \u_fsm/smp_cnt_q_reg[6] ( .D ( clkgt_nextstate_net_763 ) , 
    .CK ( \clk_clock_gate_u_fsm/smp_cnt_q_reg ) , .RN ( HFSNET_130 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_17 ) , .QN ( ctmn_14857 ) ) ;
DFFS_X1 \u_fsm/smp_cnt_q_reg[5] ( .D ( ctmn_15216 ) , 
    .CK ( \clk_clock_gate_u_fsm/smp_cnt_q_reg ) , .SN ( HFSNET_130 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_18 ) , .QN ( sample_cnt[5] ) ) ;
DFFR_X1 \u_fsm/smp_cnt_q_reg[4] ( .D ( clkgt_nextstate_net_753 ) , 
    .CK ( \clk_clock_gate_u_fsm/smp_cnt_q_reg ) , .RN ( HFSNET_130 ) , 
    .Q ( sample_cnt[4] ) , .QN ( ctmn_15212 ) ) ;
DFFR_X1 \u_fsm/smp_cnt_q_reg[3] ( .D ( clkgt_nextstate_net_748 ) , 
    .CK ( \clk_clock_gate_u_fsm/smp_cnt_q_reg ) , .RN ( HFSNET_130 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_19 ) , .QN ( ctmn_14856 ) ) ;
DFFR_X1 \u_fsm/smp_cnt_q_reg[2] ( .D ( clkgt_nextstate_net_743 ) , 
    .CK ( \clk_clock_gate_u_fsm/smp_cnt_q_reg ) , .RN ( HFSNET_130 ) , 
    .Q ( sample_cnt[2] ) , .QN ( ctmn_16702 ) ) ;
DFFR_X1 \u_fsm/smp_cnt_q_reg[1] ( .D ( clkgt_nextstate_net_738 ) , 
    .CK ( \clk_clock_gate_u_fsm/smp_cnt_q_reg ) , .RN ( HFSNET_130 ) , 
    .Q ( sample_cnt[1] ) , .QN ( ctmn_14860 ) ) ;
DFFR_X1 \u_fsm/fl_layer_q_reg[1] ( .D ( \u_fsm/fl_layer_d [1] ) , 
    .CK ( \clk_clock_gate_u_fsm/fl_layer_q_reg ) , .RN ( HFSNET_130 ) , 
    .Q ( \u_fsm/fl_layer_q [1] ) , .QN ( ctmn_14850 ) ) ;
DFFR_X1 \u_fsm/fl_layer_q_reg[0] ( .D ( \u_fsm/fl_layer_d [0] ) , 
    .CK ( \clk_clock_gate_u_fsm/fl_layer_q_reg ) , .RN ( HFSNET_129 ) , 
    .Q ( \u_fsm/fl_layer_q [0] ) , .QN ( ctmn_14776 ) ) ;
DFFR_X1 \u_fsm/smp_cnt_q_reg[0] ( .D ( clkgt_nextstate_net_728 ) , 
    .CK ( \clk_clock_gate_u_fsm/smp_cnt_q_reg ) , .RN ( HFSNET_130 ) , 
    .Q ( sample_cnt[0] ) , .QN ( SYNOPSYS_UNCONNECTED_20 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[20] ( .D ( \u_folded_mac/N8 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_131 ) , 
    .Q ( acc_q[20] ) , .QN ( ctmn_15002 ) ) ;
NOR2_X1 ctmi_17741 ( .A1 ( phfnn_1609 ) , .A2 ( acc_q[20] ) , 
    .ZN ( \u_out_reg/N1 ) ) ;
OAI21_X1 ctmi_17742 ( .B1 ( phfnn_1636 ) , .B2 ( phfnn_1585 ) , 
    .A ( ctmn_14760 ) , .ZN ( ctmn_14773 ) ) ;
DFFS_X1 \u_fsm/bit_cnt_q_reg[1] ( .D ( ctmn_15288 ) , 
    .CK ( \clk_clock_gate_u_shift_reg/deser_q_reg ) , .SN ( HFSNET_132 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_21 ) , .QN ( \u_fsm/bit_cnt_q [1] ) ) ;
AND3_X1 \DP_OP_397_376_58205_J1/ctmi_20335 ( .A1 ( \u_folded_mac/op_w [0] ) , 
    .A2 ( \u_folded_mac/op_a [0] ) , .A3 ( phfnn_1815 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_166 ) ) ;
DFFR_X1 \u_shift_reg/deser_q_reg[5] ( .D ( deser_q[4] ) , 
    .CK ( \clk_clock_gate_u_shift_reg/deser_q_reg ) , .RN ( HFSNET_132 ) , 
    .Q ( deser_q[5] ) , .QN ( SYNOPSYS_UNCONNECTED_22 ) ) ;
DFFR_X1 \u_shift_reg/deser_q_reg[4] ( .D ( deser_q[3] ) , 
    .CK ( \clk_clock_gate_u_shift_reg/deser_q_reg ) , .RN ( HFSNET_132 ) , 
    .Q ( deser_q[4] ) , .QN ( SYNOPSYS_UNCONNECTED_23 ) ) ;
DFFR_X1 \u_shift_reg/deser_q_reg[3] ( .D ( deser_q[2] ) , 
    .CK ( \clk_clock_gate_u_shift_reg/deser_q_reg ) , .RN ( HFSNET_132 ) , 
    .Q ( deser_q[3] ) , .QN ( SYNOPSYS_UNCONNECTED_24 ) ) ;
DFFR_X1 \u_shift_reg/deser_q_reg[2] ( .D ( deser_q[1] ) , 
    .CK ( \clk_clock_gate_u_shift_reg/deser_q_reg ) , .RN ( HFSNET_132 ) , 
    .Q ( deser_q[2] ) , .QN ( SYNOPSYS_UNCONNECTED_25 ) ) ;
DFFR_X1 \u_shift_reg/deser_q_reg[1] ( .D ( deser_q[0] ) , 
    .CK ( \clk_clock_gate_u_shift_reg/deser_q_reg ) , .RN ( HFSNET_132 ) , 
    .Q ( deser_q[1] ) , .QN ( SYNOPSYS_UNCONNECTED_26 ) ) ;
DFFR_X1 \u_shift_reg/deser_q_reg[0] ( .D ( data_in ) , 
    .CK ( \clk_clock_gate_u_shift_reg/deser_q_reg ) , .RN ( HFSNET_132 ) , 
    .Q ( deser_q[0] ) , .QN ( SYNOPSYS_UNCONNECTED_27 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[4][6] ( .D ( \u_shift_reg/N3 ) , 
    .CK ( ZCTSNET_0 ) , .RN ( HFSNET_131 ) , 
    .Q ( \u_shift_reg/lb1_q[4] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_28 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[4][5] ( .D ( \u_shift_reg/N4 ) , 
    .CK ( ZCTSNET_0 ) , .RN ( HFSNET_131 ) , 
    .Q ( \u_shift_reg/lb1_q[4] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_29 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[4][4] ( .D ( \u_shift_reg/N5 ) , 
    .CK ( ZCTSNET_0 ) , .RN ( HFSNET_132 ) , 
    .Q ( \u_shift_reg/lb1_q[4] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_30 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[4][3] ( .D ( \u_shift_reg/N6 ) , 
    .CK ( ZCTSNET_0 ) , .RN ( HFSNET_132 ) , 
    .Q ( \u_shift_reg/lb1_q[4] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_31 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[4][2] ( .D ( \u_shift_reg/N7 ) , 
    .CK ( ZCTSNET_0 ) , .RN ( HFSNET_105 ) , 
    .Q ( \u_shift_reg/lb1_q[4] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_32 ) ) ;
NAND4_X1 ctmi_19792 ( .A1 ( ctmn_16573_CDR1 ) , .A2 ( ctmn_16574_CDR1 ) , 
    .A3 ( ctmn_16577_CDR1 ) , .A4 ( ctmn_16582_CDR1 ) , 
    .ZN ( \u_folded_mac/N96 ) ) ;
NOR2_X1 ctmTdsLR_2_2089 ( .A1 ( ctmn_14784 ) , .A2 ( tmp_net1850 ) , 
    .ZN ( ctmn_14829 ) ) ;
OAI21_X1 ctmi_20291 ( .B1 ( ctmn_14820 ) , .B2 ( ctmn_15206 ) , 
    .A ( HFSNET_73 ) , .ZN ( \u_folded_mac/N78 ) ) ;
OAI21_X1 ctmi_20292 ( .B1 ( HFSNET_14 ) , .B2 ( ctmn_16695 ) , 
    .A ( HFSNET_73 ) , .ZN ( \u_folded_mac/N77 ) ) ;
INV_X1 HFSINV_445_1741 ( .A ( ctmn_14802 ) , .ZN ( HFSNET_4 ) ) ;
DFFS_X1 \u_fsm/state_q_reg[2] ( .D ( N4922 ) , .CK ( ZCTSNET_33 ) , 
    .SN ( HFSNET_130 ) , .Q ( ctmn_14759 ) , .QN ( state[2] ) ) ;
NAND2_X1 ctmi_20305 ( .A1 ( \u_folded_mac/N106 ) , .A2 ( HFSNET_52 ) , 
    .ZN ( N7346 ) ) ;
INV_X1 phfnr_buf_1463 ( .A ( ctmn_14900 ) , .ZN ( phfnn_1578 ) ) ;
INV_X1 phfnr_buf_1464 ( .A ( ctmn_15349 ) , .ZN ( phfnn_1579 ) ) ;
NOR2_X1 ctmi_19988 ( .A1 ( ctmn_14763 ) , .A2 ( N2257 ) , 
    .ZN ( \u_shift_reg/N190 ) ) ;
NAND2_X1 ctmi_20306 ( .A1 ( \u_folded_mac/N105 ) , .A2 ( HFSNET_52 ) , 
    .ZN ( N7347 ) ) ;
NAND2_X1 ctmi_20307 ( .A1 ( \u_folded_mac/N104 ) , .A2 ( HFSNET_52 ) , 
    .ZN ( N7348 ) ) ;
NAND2_X1 ctmi_20308 ( .A1 ( \u_folded_mac/N103 ) , .A2 ( HFSNET_52 ) , 
    .ZN ( N7349 ) ) ;
NAND2_X1 ctmi_20309 ( .A1 ( \u_folded_mac/N102 ) , .A2 ( HFSNET_52 ) , 
    .ZN ( N7350 ) ) ;
NAND2_X1 ctmi_20310 ( .A1 ( \u_folded_mac/N101 ) , .A2 ( HFSNET_52 ) , 
    .ZN ( N7351 ) ) ;
NAND2_X1 ctmi_20311 ( .A1 ( \u_folded_mac/N100 ) , .A2 ( HFSNET_52 ) , 
    .ZN ( N7352 ) ) ;
NAND2_X1 ctmi_20312 ( .A1 ( \u_folded_mac/N99 ) , .A2 ( HFSNET_52 ) , 
    .ZN ( N7353 ) ) ;
NAND2_X1 ctmi_20313 ( .A1 ( \u_folded_mac/N98 ) , .A2 ( HFSNET_52 ) , 
    .ZN ( N7354 ) ) ;
NAND2_X1 ctmi_20314 ( .A1 ( ctmn_16694 ) , .A2 ( ctmn_14831 ) , 
    .ZN ( \u_folded_mac/N7 ) ) ;
NOR2_X1 ctmi_19989 ( .A1 ( ctmn_14763 ) , .A2 ( N2265 ) , 
    .ZN ( \u_shift_reg/N191 ) ) ;
AOI22_X1 ctmi_19793 ( .A1 ( HFSNET_9 ) , .A2 ( \gap_sum[9] [11] ) , 
    .B1 ( ctmn_14964 ) , .B2 ( \gap_sum[13] [11] ) , .ZN ( ctmn_16573_CDR1 ) ) ;
AOI22_X1 ctmi_19794 ( .A1 ( HFSNET_13 ) , .A2 ( \gap_sum[10] [11] ) , 
    .B1 ( HFSNET_23 ) , .B2 ( \gap_sum[15] [11] ) , .ZN ( ctmn_16574_CDR1 ) ) ;
AOI221_X1 ctmi_19795 ( .B1 ( HFSNET_29 ) , .B2 ( \gap_sum[7] [11] ) , 
    .C1 ( ctmn_14923 ) , .C2 ( \gap_sum[6] [11] ) , .A ( phfnn_1766_CDR1 ) , 
    .ZN ( ctmn_16577_CDR1 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[19] ( .D ( \u_folded_mac/N9 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_105 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_33 ) , .QN ( ctmn_14990 ) ) ;
OAI21_X1 ctmi_20315 ( .B1 ( ctmn_16696 ) , .B2 ( ctmn_16697 ) , 
    .A ( ctmn_16698 ) , .ZN ( SEQMAP_NET_7452 ) ) ;
AOI22_X1 ctmi_19796 ( .A1 ( HFSNET_8 ) , .A2 ( \gap_sum[8] [11] ) , 
    .B1 ( ctmn_14941 ) , .B2 ( \gap_sum[12] [11] ) , .ZN ( ctmn_16575_CDR1 ) ) ;
INV_X1 phfnr_buf_1651 ( .A ( ctmn_16575_CDR1 ) , .ZN ( phfnn_1766_CDR1 ) ) ;
AOI221_X1 ctmi_19798 ( .B1 ( ctmn_14939 ) , .B2 ( \gap_sum[3] [11] ) , 
    .C1 ( ctmn_14966 ) , .C2 ( \gap_sum[2] [11] ) , .A ( ctmn_16581_CDR1 ) , 
    .ZN ( ctmn_16582_CDR1 ) ) ;
OAI221_X1 ctmi_20330 ( .B1 ( ctmn_16705 ) , .B2 ( ctmn_15526 ) , 
    .C1 ( ctmn_16705 ) , .C2 ( \cnt_idx[oc][1] ) , .A ( ctmn_15238 ) , 
    .ZN ( ctmn_16706 ) ) ;
AOI21_X1 ctmi_20331 ( .B1 ( ctmn_14946 ) , .B2 ( ctmn_15273 ) , 
    .A ( ctmn_14797 ) , .ZN ( ctmn_16705 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[18] ( .D ( \u_folded_mac/N10 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_105 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_34 ) , .QN ( ctmn_14991 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[17] ( .D ( \u_folded_mac/N11 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_132 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_35 ) , .QN ( ctmn_14992 ) ) ;
OAI22_X1 ctmi_20325 ( .A1 ( ctmn_14758 ) , .A2 ( ctmn_16703 ) , 
    .B1 ( ctmn_16702 ) , .B2 ( ctmn_16704 ) , 
    .ZN ( clkgt_nextstate_net_743 ) ) ;
NAND2_X1 ctmi_17751 ( .A1 ( state[2] ) , .A2 ( ctmn_14760 ) , 
    .ZN ( ctmn_14774 ) ) ;
INV_X1 HFSINV_1272_1788 ( .A ( ctmn_14774 ) , .ZN ( HFSNET_47 ) ) ;
NOR2_X1 ctmi_17753 ( .A1 ( ctmn_14775 ) , .A2 ( \u_fsm/fl_cnt_q [0] ) , 
    .ZN ( \u_fsm/fl_cnt_d [0] ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[16] ( .D ( \u_folded_mac/N12 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_105 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_36 ) , .QN ( ctmn_14993 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[15] ( .D ( \u_folded_mac/N13 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_105 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_37 ) , .QN ( ctmn_14996 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[14] ( .D ( \u_folded_mac/N14 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_105 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_38 ) , .QN ( ctmn_14997 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[13] ( .D ( \u_folded_mac/N15 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_105 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_39 ) , .QN ( ctmn_14995 ) ) ;
NAND3_X1 ctmi_19799 ( .A1 ( ctmn_16578_CDR1 ) , .A2 ( ctmn_16579_CDR1 ) , 
    .A3 ( ctmn_16580_CDR1 ) , .ZN ( ctmn_16581_CDR1 ) ) ;
AND2_X1 ctmi_19990 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][4] [6] ) , .ZN ( \u_shift_reg/N192 ) ) ;
AOI22_X1 ctmi_19800 ( .A1 ( HFSNET_21 ) , .A2 ( \gap_sum[1] [11] ) , 
    .B1 ( HFSNET_25 ) , .B2 ( \gap_sum[0] [11] ) , .ZN ( ctmn_16578_CDR1 ) ) ;
AOI22_X1 ctmi_19801 ( .A1 ( ctmn_14929 ) , .A2 ( \gap_sum[5] [11] ) , 
    .B1 ( HFSNET_28 ) , .B2 ( \gap_sum[4] [11] ) , .ZN ( ctmn_16579_CDR1 ) ) ;
AOI22_X1 ctmi_19802 ( .A1 ( ctmn_14936 ) , .A2 ( \gap_sum[11] [11] ) , 
    .B1 ( ctmn_14961 ) , .B2 ( \gap_sum[14] [11] ) , .ZN ( ctmn_16580_CDR1 ) ) ;
NAND4_X1 ctmi_19803 ( .A1 ( ctmn_16583_CDR1 ) , .A2 ( ctmn_16584_CDR1 ) , 
    .A3 ( ctmn_16587_CDR1 ) , .A4 ( ctmn_16592_CDR1 ) , 
    .ZN ( \u_folded_mac/N95 ) ) ;
AOI22_X1 ctmi_19804 ( .A1 ( HFSNET_8 ) , .A2 ( \gap_sum[8] [10] ) , 
    .B1 ( ctmn_14941 ) , .B2 ( \gap_sum[12] [10] ) , .ZN ( ctmn_16583_CDR1 ) ) ;
AOI22_X1 ctmi_19805 ( .A1 ( HFSNET_13 ) , .A2 ( \gap_sum[10] [10] ) , 
    .B1 ( HFSNET_23 ) , .B2 ( \gap_sum[15] [10] ) , .ZN ( ctmn_16584_CDR1 ) ) ;
AOI221_X1 ctmi_19806 ( .B1 ( ctmn_14961 ) , .B2 ( \gap_sum[14] [10] ) , 
    .C1 ( ctmn_14936 ) , .C2 ( \gap_sum[11] [10] ) , .A ( phfnn_1767_CDR1 ) , 
    .ZN ( ctmn_16587_CDR1 ) ) ;
AOI22_X1 ctmi_19807 ( .A1 ( ctmn_14964 ) , .A2 ( \gap_sum[13] [10] ) , 
    .B1 ( HFSNET_9 ) , .B2 ( \gap_sum[9] [10] ) , .ZN ( ctmn_16585_CDR1 ) ) ;
INV_X1 phfnr_buf_1652 ( .A ( ctmn_16585_CDR1 ) , .ZN ( phfnn_1767_CDR1 ) ) ;
NAND3_X1 ctmi_20326 ( .A1 ( ctmn_16702 ) , .A2 ( phfnn_1580 ) , 
    .A3 ( ctmn_15210 ) , .ZN ( ctmn_16703 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[12] ( .D ( \u_folded_mac/N16 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_105 ) , 
    .Q ( acc_q[12] ) , .QN ( ctmn_15124 ) ) ;
AOI221_X1 ctmi_19809 ( .B1 ( ctmn_14923 ) , .B2 ( \gap_sum[6] [10] ) , 
    .C1 ( HFSNET_21 ) , .C2 ( \gap_sum[1] [10] ) , .A ( ctmn_16591_CDR1 ) , 
    .ZN ( ctmn_16592_CDR1 ) ) ;
AND2_X1 \DP_OP_397_376_58205_J1/ctmi_20450 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16778 ) , 
    .A2 ( \u_folded_mac/acc_base [1] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_93 ) ) ;
NAND3_X1 ctmi_19810 ( .A1 ( ctmn_16588_CDR1 ) , .A2 ( ctmn_16589_CDR1 ) , 
    .A3 ( ctmn_16590_CDR1 ) , .ZN ( ctmn_16591_CDR1 ) ) ;
AOI22_X1 ctmi_19811 ( .A1 ( ctmn_14929 ) , .A2 ( \gap_sum[5] [10] ) , 
    .B1 ( HFSNET_25 ) , .B2 ( \gap_sum[0] [10] ) , .ZN ( ctmn_16588_CDR1 ) ) ;
AOI22_X1 ctmi_19812 ( .A1 ( HFSNET_28 ) , .A2 ( \gap_sum[4] [10] ) , 
    .B1 ( ctmn_14966 ) , .B2 ( \gap_sum[2] [10] ) , .ZN ( ctmn_16589_CDR1 ) ) ;
AOI21_X1 ctmi_17755 ( .B1 ( ctmn_14776 ) , .B2 ( ctmn_14777 ) , 
    .A ( ctmn_14781 ) , .ZN ( \u_fsm/fl_layer_d [0] ) ) ;
AOI22_X1 ctmi_19813 ( .A1 ( ctmn_14939 ) , .A2 ( \gap_sum[3] [10] ) , 
    .B1 ( HFSNET_29 ) , .B2 ( \gap_sum[7] [10] ) , .ZN ( ctmn_16590_CDR1 ) ) ;
AOI21_X1 ctmi_17762 ( .B1 ( ctmn_14782 ) , .B2 ( ctmn_14829 ) , 
    .A ( ctmn_14875 ) , .ZN ( N4944 ) ) ;
NAND4_X1 ctmi_19814 ( .A1 ( ctmn_16593_CDR1 ) , .A2 ( ctmn_16594_CDR1 ) , 
    .A3 ( ctmn_16597_CDR1 ) , .A4 ( ctmn_16602_CDR1 ) , 
    .ZN ( \u_folded_mac/N94 ) ) ;
NOR2_X1 ctmi_17763 ( .A1 ( ctmn_14758 ) , .A2 ( state[1] ) , 
    .ZN ( ctmn_14782 ) ) ;
AOI22_X1 ctmi_19815 ( .A1 ( HFSNET_23 ) , .A2 ( \gap_sum[15] [9] ) , 
    .B1 ( ctmn_14936 ) , .B2 ( \gap_sum[11] [9] ) , .ZN ( ctmn_16593_CDR1 ) ) ;
AOI22_X1 ctmi_19816 ( .A1 ( HFSNET_9 ) , .A2 ( \gap_sum[9] [9] ) , 
    .B1 ( HFSNET_8 ) , .B2 ( \gap_sum[8] [9] ) , .ZN ( ctmn_16594_CDR1 ) ) ;
AOI221_X1 ctmi_19817 ( .B1 ( ctmn_14961 ) , .B2 ( \gap_sum[14] [9] ) , 
    .C1 ( ctmn_14941 ) , .C2 ( \gap_sum[12] [9] ) , .A ( phfnn_1768_CDR1 ) , 
    .ZN ( ctmn_16597_CDR1 ) ) ;
AOI22_X1 ctmi_19818 ( .A1 ( ctmn_14964 ) , .A2 ( \gap_sum[13] [9] ) , 
    .B1 ( HFSNET_13 ) , .B2 ( \gap_sum[10] [9] ) , .ZN ( ctmn_16595_CDR1 ) ) ;
INV_X1 phfnr_buf_1653 ( .A ( ctmn_16595_CDR1 ) , .ZN ( phfnn_1768_CDR1 ) ) ;
AOI221_X1 ctmi_19820 ( .B1 ( HFSNET_29 ) , .B2 ( \gap_sum[7] [9] ) , 
    .C1 ( ctmn_14939 ) , .C2 ( \gap_sum[3] [9] ) , .A ( ctmn_16601_CDR1 ) , 
    .ZN ( ctmn_16602_CDR1 ) ) ;
NOR2_X1 ctmi_18327 ( .A1 ( state[2] ) , .A2 ( sample_cnt[0] ) , 
    .ZN ( clkgt_nextstate_net_728 ) ) ;
NAND3_X1 ctmi_17857 ( .A1 ( N4944 ) , .A2 ( phfnn_1609 ) , 
    .A3 ( phfnn_1814 ) , .ZN ( busy_d ) ) ;
DFFS_X1 \u_folded_mac/trk1_q_reg[2][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_17 ) , 
    .SN ( HFSNET_115 ) , .Q ( ctmn_15037 ) , .QN ( SYNOPSYS_UNCONNECTED_40 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[2][2] ( .D ( clkgt_nextstate_net_60 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_17 ) , 
    .RN ( HFSNET_114 ) , .Q ( SYNOPSYS_UNCONNECTED_41 ) , .QN ( ctmn_15110 ) ) ;
NAND2_X1 ctmi_20321 ( .A1 ( phfnn_1587 ) , .A2 ( phfnn_1579 ) , 
    .ZN ( ctmn_16699 ) ) ;
INV_X1 ctmi_1735 ( .A ( ctmn_15211 ) , .ZN ( ctmn_15213 ) ) ;
OAI22_X1 ctmi_20323 ( .A1 ( ctmn_16701 ) , .A2 ( ctmn_15226 ) , 
    .B1 ( sample_cnt[10] ) , .B2 ( ctmn_15225 ) , 
    .ZN ( clkgt_nextstate_net_733 ) ) ;
AOI21_X1 \DP_OP_397_376_58205_J1/ctmi_20336 ( 
    .B1 ( \DP_OP_397_376_58205_J1/ctmn_16708 ) , .B2 ( ctmn_15277 ) , 
    .A ( \DP_OP_397_376_58205_J1/N_166 ) , .ZN ( N817 ) ) ;
AND2_X1 ctmi_20328 ( .A1 ( phfnn_1580 ) , .A2 ( ctmn_15210 ) , 
    .ZN ( ctmn_16704 ) ) ;
DFFS_X1 \u_folded_mac/trk1_q_reg[2][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_17 ) , 
    .SN ( HFSNET_114 ) , .Q ( ctmn_15064 ) , .QN ( SYNOPSYS_UNCONNECTED_42 ) ) ;
DFFS_X1 \u_folded_mac/trk1_q_reg[0][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg ) , .SN ( HFSNET_115 ) , 
    .Q ( ctmn_15038 ) , .QN ( SYNOPSYS_UNCONNECTED_43 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[0][2] ( .D ( clkgt_nextstate_net_60 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg ) , .RN ( HFSNET_114 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_44 ) , .QN ( ctmn_15111 ) ) ;
DFFS_X1 \u_folded_mac/trk1_q_reg[0][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg ) , .SN ( HFSNET_114 ) , 
    .Q ( ctmn_15065 ) , .QN ( SYNOPSYS_UNCONNECTED_45 ) ) ;
DFFS_X1 \u_fsm/state_q_reg[0] ( .D ( N4944 ) , .CK ( ZCTSNET_33 ) , 
    .SN ( HFSNET_131 ) , .Q ( ctmn_14758 ) , .QN ( state[0] ) ) ;
AND2_X1 ctmi_18183 ( .A1 ( deser_q[6] ) , .A2 ( shift_en ) , 
    .ZN ( \u_shift_reg/N2 ) ) ;
OAI21_X1 ctmi_18184 ( .B1 ( ctmn_15160 ) , .B2 ( ctmn_14997 ) , 
    .A ( ctmn_15172 ) , .ZN ( \u_folded_mac/acc_base [14] ) ) ;
NAND2_X1 ctmTdsLR_1_2108 ( .A1 ( ctmn_14887 ) , .A2 ( ctmn_14871 ) , 
    .ZN ( tmp_net1858 ) ) ;
INV_X1 phfnr_buf_1465 ( .A ( clkgt_nextstate_net_728 ) , .ZN ( phfnn_1580 ) ) ;
INV_X1 phfnr_buf_1466 ( .A ( ctmn_14894 ) , .ZN ( phfnn_1581 ) ) ;
NOR2_X1 ctmi_19791 ( .A1 ( valid_d ) , .A2 ( ctmn_14873 ) , .ZN ( N4922 ) ) ;
NAND3_X1 ctmi_19821 ( .A1 ( ctmn_16598_CDR1 ) , .A2 ( ctmn_16599_CDR1 ) , 
    .A3 ( ctmn_16600_CDR1 ) , .ZN ( ctmn_16601_CDR1 ) ) ;
AOI22_X1 ctmi_19822 ( .A1 ( HFSNET_25 ) , .A2 ( \gap_sum[0] [9] ) , 
    .B1 ( ctmn_14929 ) , .B2 ( \gap_sum[5] [9] ) , .ZN ( ctmn_16598_CDR1 ) ) ;
AOI22_X1 ctmi_19823 ( .A1 ( HFSNET_28 ) , .A2 ( \gap_sum[4] [9] ) , 
    .B1 ( ctmn_14923 ) , .B2 ( \gap_sum[6] [9] ) , .ZN ( ctmn_16599_CDR1 ) ) ;
NAND2_X1 ctmi_17863 ( .A1 ( phfnn_1586 ) , .A2 ( phfnn_1626 ) , 
    .ZN ( ctmn_14881 ) ) ;
INV_X1 ctmi_17864 ( .A ( ctmn_14881 ) , .ZN ( clkgt_enable_net_584 ) ) ;
OAI211_X1 ctmi_17865 ( .C1 ( ctmn_14826 ) , .C2 ( ctmn_14881 ) , 
    .A ( ctmn_14886 ) , .B ( ctmn_14867 ) , .ZN ( \u_fsm/idx_d[layer][1] ) ) ;
NAND4_X1 ctmi_17871 ( .A1 ( ctmn_14868 ) , .A2 ( ctmn_14887 ) , 
    .A3 ( ctmn_14888 ) , .A4 ( ctmn_14890 ) , .ZN ( \u_fsm/idx_d[layer][0] ) ) ;
OAI21_X1 ctmi_18328 ( .B1 ( ctmn_14860 ) , .B2 ( phfnn_1580 ) , 
    .A ( ctmn_15210 ) , .ZN ( clkgt_nextstate_net_738 ) ) ;
INV_X1 phfnr_buf_1467 ( .A ( ctmn_15169 ) , .ZN ( phfnn_1582 ) ) ;
NAND3_X1 ctmi_18330 ( .A1 ( phfnn_1636 ) , .A2 ( ctmn_14860 ) , 
    .A3 ( sample_cnt[0] ) , .ZN ( ctmn_15210 ) ) ;
AOI211_X1 ctmi_18331 ( .C1 ( ctmn_14856 ) , .C2 ( ctmn_14862 ) , 
    .A ( ctmn_14771 ) , .B ( ctmn_15211 ) , .ZN ( clkgt_nextstate_net_748 ) ) ;
INV_X1 phfnr_buf_1468 ( .A ( ctmn_14909 ) , .ZN ( phfnn_1583 ) ) ;
NAND2_X1 ctmi_17873 ( .A1 ( \cnt_idx[layer][0] ) , .A2 ( phfnn_1818 ) , 
    .ZN ( ctmn_14888 ) ) ;
OAI211_X1 ctmi_17874 ( .C1 ( ctmn_14873 ) , .C2 ( ctmn_14829 ) , 
    .A ( ctmn_14889 ) , .B ( ctmn_14785 ) , .ZN ( ctmn_14890 ) ) ;
AOI221_X1 ctmi_17876 ( .B1 ( ctmn_14924 ) , .B2 ( ctmn_14807 ) , 
    .C1 ( ctmn_14924 ) , .C2 ( ctmn_14790 ) , .A ( ctmn_14892 ) , 
    .ZN ( \u_fsm/idx_d[oc][3] ) ) ;
INV_X1 phfnr_buf_1469 ( .A ( ctmn_14910 ) , .ZN ( phfnn_1584 ) ) ;
OAI22_X1 ctmi_17887 ( .A1 ( ctmn_14842 ) , .A2 ( ctmn_14903 ) , 
    .B1 ( phfnn_1617 ) , .B2 ( phfnn_1761 ) , .ZN ( \u_fsm/idx_d[ic][2] ) ) ;
OAI21_X1 ctmi_20295 ( .B1 ( ctmn_14820 ) , .B2 ( ctmn_15205 ) , 
    .A ( HFSNET_73 ) , .ZN ( \u_folded_mac/N74 ) ) ;
AOI211_X1 ctmi_17879 ( .C1 ( ctmn_14804 ) , .C2 ( ctmn_14802 ) , 
    .A ( ctmn_14892 ) , .B ( ctmn_14790 ) , .ZN ( \u_fsm/idx_d[oc][2] ) ) ;
NOR2_X1 ctmi_17880 ( .A1 ( ctmn_14892 ) , .A2 ( phfnn_1610 ) , 
    .ZN ( \u_fsm/idx_d[oc][1] ) ) ;
NAND2_X1 ctmi_17881 ( .A1 ( ctmn_14894 ) , .A2 ( ctmn_14895 ) , 
    .ZN ( ctmn_14896 ) ) ;
NAND2_X1 ctmi_17882 ( .A1 ( \cnt_idx[oc][0] ) , .A2 ( ctmn_14893 ) , 
    .ZN ( ctmn_14894 ) ) ;
OAI21_X1 \DP_OP_397_376_58205_J1/ctmi_20340 ( .B1 ( \u_folded_mac/op_a [1] ) , 
    .B2 ( \u_folded_mac/op_a [2] ) , 
    .A ( \DP_OP_397_376_58205_J1/ctmn_16710 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16711 ) ) ;
NAND4_X1 ctmi_18836 ( .A1 ( ctmn_15636 ) , .A2 ( ctmn_15657 ) , 
    .A3 ( ctmn_15735 ) , .A4 ( ctmn_15740 ) , .ZN ( \u_folded_mac/op_w [5] ) ) ;
NAND2_X1 ctmi_17884 ( .A1 ( \cnt_idx[oc][1] ) , .A2 ( ctmn_14788 ) , 
    .ZN ( ctmn_14895 ) ) ;
FA_X1 \u_folded_mac/add_232/U_3 ( .A ( \u_folded_mac/N86 ) , 
    .B ( HFSNET_32 ) , .CI ( \u_folded_mac/add_232/N_27 ) , 
    .CO ( \u_folded_mac/add_232/N_31 ) , .S ( \u_folded_mac/N99 ) ) ;
OAI21_X1 ctmi_20293 ( .B1 ( HFSNET_10 ) , .B2 ( ctmn_16695 ) , 
    .A ( HFSNET_73 ) , .ZN ( \u_folded_mac/N76 ) ) ;
AND2_X1 ctmi_19924 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][4] [3] ) , .ZN ( \u_shift_reg/N123 ) ) ;
NAND3_X1 ctmi_19403 ( .A1 ( ctmn_16193 ) , .A2 ( ctmn_16194 ) , 
    .A3 ( ctmn_16195 ) , .ZN ( \u_folded_mac/op_a [7] ) ) ;
NOR2_X1 ctmi_17886 ( .A1 ( ctmn_14892 ) , .A2 ( \cnt_idx[oc][0] ) , 
    .ZN ( \u_fsm/idx_d[oc][0] ) ) ;
NAND2_X1 ctmi_17888 ( .A1 ( ctmn_14899 ) , .A2 ( HFSNET_11 ) , 
    .ZN ( ctmn_14903 ) ) ;
DFFR_X1 \u_fsm/idx_q_reg[oc][0] ( .D ( \u_fsm/idx_d[oc][0] ) , 
    .CK ( \clk_clock_gate_u_fsm/idx_q_reg_41 ) , .RN ( HFSNET_115 ) , 
    .Q ( \cnt_idx[oc][0] ) , .QN ( ctmn_14788 ) ) ;
AND3_X1 ctmi_17895 ( .A1 ( ctmn_14900 ) , .A2 ( ctmn_14905 ) , 
    .A3 ( ctmn_14899 ) , .ZN ( \u_fsm/idx_d[ic][1] ) ) ;
NAND2_X1 ctmi_17896 ( .A1 ( ctmn_14837 ) , .A2 ( ctmn_14836 ) , 
    .ZN ( ctmn_14905 ) ) ;
NOR2_X1 ctmi_17897 ( .A1 ( phfnn_1761 ) , .A2 ( \cnt_idx[ic][0] ) , 
    .ZN ( \u_fsm/idx_d[ic][0] ) ) ;
AND2_X1 ctmi_17898 ( .A1 ( ctmn_14907 ) , .A2 ( clkgt_enable_net_702 ) , 
    .ZN ( clkgt_enable_net_652 ) ) ;
DFFR_X1 \u_fsm/idx_q_reg[k][2] ( .D ( \u_fsm/idx_d[k][2] ) , 
    .CK ( \clk_clock_gate_u_fsm/idx_q_reg_42 ) , .RN ( HFSNET_115 ) , 
    .Q ( \cnt_idx[k][2] ) , .QN ( ctmn_14832 ) ) ;
INV_X1 phfnr_buf_1472 ( .A ( ctmn_14831 ) , .ZN ( phfnn_1587 ) ) ;
DFFR_X1 \u_fsm/idx_q_reg[k][0] ( .D ( \u_fsm/idx_d[k][0] ) , 
    .CK ( \clk_clock_gate_u_fsm/idx_q_reg_42 ) , .RN ( HFSNET_115 ) , 
    .Q ( \cnt_idx[k][0] ) , .QN ( ctmn_14908 ) ) ;
NOR2_X1 ctmi_17909 ( .A1 ( ctmn_14802 ) , .A2 ( ctmn_14914 ) , 
    .ZN ( clkgt_enable_net_89 ) ) ;
INV_X1 phfnr_buf_1470 ( .A ( ctmn_14766 ) , .ZN ( phfnn_1585 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][4][2] ( .D ( \u_shift_reg/N117 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_106 ) , 
    .Q ( \u_shift_reg/lb2_q[1][4] [2] ) , .QN ( ctmn_16411 ) ) ;
NAND4_X1 ctmi_19825 ( .A1 ( ctmn_16603_CDR1 ) , .A2 ( ctmn_16604_CDR1 ) , 
    .A3 ( ctmn_16607_CDR1 ) , .A4 ( ctmn_16612_CDR1 ) , 
    .ZN ( \u_folded_mac/N93 ) ) ;
AOI22_X1 ctmi_19826 ( .A1 ( HFSNET_8 ) , .A2 ( \gap_sum[8] [8] ) , 
    .B1 ( ctmn_14964 ) , .B2 ( \gap_sum[13] [8] ) , .ZN ( ctmn_16603_CDR1 ) ) ;
NAND4_X1 ctmi_19332 ( .A1 ( ctmn_16174 ) , .A2 ( ctmn_16176 ) , 
    .A3 ( ctmn_16181_CDR1 ) , .A4 ( ctmn_16192_CDR1 ) , 
    .ZN ( \u_folded_mac/op_w [0] ) ) ;
NOR2_X1 ctmi_17908 ( .A1 ( ctmn_14907 ) , .A2 ( \cnt_idx[k][0] ) , 
    .ZN ( \u_fsm/idx_d[k][0] ) ) ;
NAND2_X1 ctmi_17910 ( .A1 ( phfnn_1586 ) , .A2 ( phfnn_1594 ) , 
    .ZN ( ctmn_14914 ) ) ;
NOR2_X1 ctmi_18319 ( .A1 ( ctmn_14763 ) , .A2 ( ctmn_14969 ) , 
    .ZN ( clkgt_enable_net_108 ) ) ;
OAI21_X2 ctmi_17911 ( .B1 ( HFSNET_0 ) , .B2 ( phfnn_1805 ) , 
    .A ( ctmn_15126 ) , .ZN ( clkgt_nextstate_net_68 ) ) ;
NOR2_X1 ctmi_18267 ( .A1 ( ctmn_15154 ) , .A2 ( N2265 ) , 
    .ZN ( \u_shift_reg/N49 ) ) ;
AND2_X1 ctmi_18268 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][4] [6] ) , .ZN ( \u_shift_reg/N50 ) ) ;
AND2_X1 ctmi_18269 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][4] [5] ) , .ZN ( \u_shift_reg/N51 ) ) ;
AND2_X1 ctmi_18270 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][4] [4] ) , .ZN ( \u_shift_reg/N52 ) ) ;
AND2_X1 ctmi_18271 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][4] [3] ) , .ZN ( \u_shift_reg/N53 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][4][1] ( .D ( \u_shift_reg/N118 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_74 ) , 
    .Q ( \u_shift_reg/lb2_q[1][4] [1] ) , .QN ( ctmn_16465 ) ) ;
OAI21_X1 ctmi_20289 ( .B1 ( ctmn_14820 ) , .B2 ( ctmn_15207 ) , 
    .A ( HFSNET_73 ) , .ZN ( \u_folded_mac/N80 ) ) ;
NOR2_X1 ctmi_18321 ( .A1 ( ctmn_14763 ) , .A2 ( ctmn_14984 ) , 
    .ZN ( clkgt_enable_net_244 ) ) ;
AND2_X1 ctmi_18272 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][4] [2] ) , .ZN ( \u_shift_reg/N54 ) ) ;
AND2_X1 ctmi_18273 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][4] [1] ) , .ZN ( \u_shift_reg/N55 ) ) ;
OAI21_X1 ctmi_20294 ( .B1 ( ctmn_14924 ) , .B2 ( ctmn_16695 ) , 
    .A ( HFSNET_73 ) , .ZN ( \u_folded_mac/N75 ) ) ;
NOR2_X1 ctmi_18325 ( .A1 ( ctmn_14763 ) , .A2 ( ctmn_14976 ) , 
    .ZN ( clkgt_enable_net_516 ) ) ;
AND2_X1 ctmi_18274 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][4] [0] ) , .ZN ( \u_shift_reg/N56 ) ) ;
AOI22_X1 ctmi_19404 ( .A1 ( \u_shift_reg/lb1_q[4] [7] ) , .A2 ( phfnn_1644 ) , 
    .B1 ( \u_shift_reg/lb1_q[3] [7] ) , .B2 ( phfnn_1645 ) , 
    .ZN ( ctmn_16193 ) ) ;
AND2_X1 ctmi_18275 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][3] [6] ) , .ZN ( \u_shift_reg/N57 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][4][0] ( .D ( \u_shift_reg/N119 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_74 ) , 
    .Q ( \u_shift_reg/lb2_q[1][4] [0] ) , .QN ( ctmn_16519 ) ) ;
AND2_X1 ctmi_19925 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][4] [2] ) , .ZN ( \u_shift_reg/N124 ) ) ;
NOR2_X1 ctmi_18324 ( .A1 ( ctmn_14763 ) , .A2 ( ctmn_14971 ) , 
    .ZN ( clkgt_enable_net_448 ) ) ;
AND2_X1 ctmi_18276 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][3] [5] ) , .ZN ( \u_shift_reg/N58 ) ) ;
AND2_X1 ctmi_19926 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][4] [1] ) , .ZN ( \u_shift_reg/N125 ) ) ;
NAND4_X1 ctmi_18441 ( .A1 ( ctmn_15164 ) , .A2 ( ctmn_15252 ) , 
    .A3 ( ctmn_15260 ) , .A4 ( ctmn_15263 ) , 
    .ZN ( \u_folded_mac/acc_base [3] ) ) ;
AND2_X1 ctmi_18277 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][3] [4] ) , .ZN ( \u_shift_reg/N59 ) ) ;
AND2_X1 ctmi_19927 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][4] [0] ) , .ZN ( \u_shift_reg/N126 ) ) ;
AND2_X1 ctmi_19928 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][3] [6] ) , .ZN ( \u_shift_reg/N127 ) ) ;
AND2_X1 ctmi_18278 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][3] [3] ) , .ZN ( \u_shift_reg/N60 ) ) ;
OAI21_X1 ctmi_20290 ( .B1 ( HFSNET_30 ) , .B2 ( ctmn_16695 ) , 
    .A ( HFSNET_73 ) , .ZN ( \u_folded_mac/N79 ) ) ;
AND2_X1 ctmi_18279 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][3] [2] ) , .ZN ( \u_shift_reg/N61 ) ) ;
AND2_X1 ctmi_18280 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][3] [1] ) , .ZN ( \u_shift_reg/N62 ) ) ;
OAI21_X1 ctmi_20296 ( .B1 ( ctmn_14820 ) , .B2 ( ctmn_15204 ) , 
    .A ( HFSNET_73 ) , .ZN ( \u_folded_mac/N73 ) ) ;
OAI21_X1 ctmi_20297 ( .B1 ( ctmn_14820 ) , .B2 ( ctmn_15203 ) , 
    .A ( HFSNET_73 ) , .ZN ( \u_folded_mac/N72 ) ) ;
AND2_X1 ctmi_18281 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][3] [0] ) , .ZN ( \u_shift_reg/N63 ) ) ;
AND2_X1 ctmi_19929 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][3] [5] ) , .ZN ( \u_shift_reg/N128 ) ) ;
AND2_X1 ctmi_18282 ( .A1 ( HFSNET_58 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][2] [6] ) , .ZN ( \u_shift_reg/N64 ) ) ;
AND2_X1 ctmi_18283 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][2] [5] ) , .ZN ( \u_shift_reg/N65 ) ) ;
OAI21_X1 ctmi_20298 ( .B1 ( ctmn_14820 ) , .B2 ( ctmn_15202 ) , 
    .A ( HFSNET_73 ) , .ZN ( \u_folded_mac/N71 ) ) ;
AND2_X1 ctmi_18284 ( .A1 ( HFSNET_58 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][2] [4] ) , .ZN ( \u_shift_reg/N66 ) ) ;
AND2_X1 ctmi_19930 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][3] [4] ) , .ZN ( \u_shift_reg/N129 ) ) ;
AND2_X1 ctmi_18285 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][2] [3] ) , .ZN ( \u_shift_reg/N67 ) ) ;
AND2_X1 ctmi_19931 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][3] [3] ) , .ZN ( \u_shift_reg/N130 ) ) ;
AND2_X1 ctmi_18286 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][2] [2] ) , .ZN ( \u_shift_reg/N68 ) ) ;
OAI21_X1 ctmi_20299 ( .B1 ( ctmn_14820 ) , .B2 ( ctmn_15201 ) , 
    .A ( HFSNET_73 ) , .ZN ( \u_folded_mac/N70 ) ) ;
AND2_X1 ctmi_18287 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][2] [1] ) , .ZN ( \u_shift_reg/N69 ) ) ;
AND2_X1 ctmi_19932 ( .A1 ( HFSNET_52 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][3] [2] ) , .ZN ( \u_shift_reg/N131 ) ) ;
AND2_X1 ctmi_945 ( .A1 ( \cnt_idx[layer][0] ) , .A2 ( ctmn_14795 ) , 
    .ZN ( ctmn_14797 ) ) ;
AND2_X1 ctmi_18288 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][2] [0] ) , .ZN ( \u_shift_reg/N70 ) ) ;
AND2_X1 ctmi_19933 ( .A1 ( HFSNET_55 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][3] [1] ) , .ZN ( \u_shift_reg/N132 ) ) ;
INV_X1 phfnr_buf_1471 ( .A ( ctmn_14763 ) , .ZN ( phfnn_1586 ) ) ;
AND2_X1 ctmi_19934 ( .A1 ( HFSNET_55 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][3] [0] ) , .ZN ( \u_shift_reg/N133 ) ) ;
NAND2_X1 ctmi_18290 ( .A1 ( ctmn_14961 ) , .A2 ( ctmn_15198 ) , 
    .ZN ( ctmn_15199 ) ) ;
AND2_X1 ctmi_19935 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][2] [6] ) , .ZN ( \u_shift_reg/N134 ) ) ;
INV_X1 phfnr_buf_1473 ( .A ( ctmn_15290 ) , .ZN ( phfnn_1588 ) ) ;
AND2_X1 ctmi_19936 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][2] [5] ) , .ZN ( \u_shift_reg/N135 ) ) ;
INV_X1 phfnr_buf_1474 ( .A ( ctmn_14787 ) , .ZN ( phfnn_1589 ) ) ;
AND2_X1 ctmi_19937 ( .A1 ( HFSNET_58 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][2] [4] ) , .ZN ( \u_shift_reg/N136 ) ) ;
INV_X1 ctmi_18293 ( .A ( ctmn_15199 ) , .ZN ( \u_folded_mac/N33 ) ) ;
NAND2_X1 ctmi_18294 ( .A1 ( ctmn_14964 ) , .A2 ( ctmn_15198 ) , 
    .ZN ( ctmn_15200 ) ) ;
INV_X1 ctmi_18295 ( .A ( ctmn_15200 ) , .ZN ( \u_folded_mac/N34 ) ) ;
NAND2_X1 ctmi_18296 ( .A1 ( ctmn_14941 ) , .A2 ( ctmn_15198 ) , 
    .ZN ( ctmn_15201 ) ) ;
INV_X1 ctmi_18297 ( .A ( ctmn_15201 ) , .ZN ( \u_folded_mac/N35 ) ) ;
NAND2_X1 ctmi_18298 ( .A1 ( ctmn_14936 ) , .A2 ( ctmn_15198 ) , 
    .ZN ( ctmn_15202 ) ) ;
INV_X1 ctmi_18299 ( .A ( ctmn_15202 ) , .ZN ( \u_folded_mac/N36 ) ) ;
NAND2_X1 ctmi_18300 ( .A1 ( ctmn_14933 ) , .A2 ( ctmn_15198 ) , 
    .ZN ( ctmn_15203 ) ) ;
INV_X1 ctmi_18301 ( .A ( ctmn_15203 ) , .ZN ( \u_folded_mac/N39 ) ) ;
NOR2_X1 ctmi_18322 ( .A1 ( ctmn_14763 ) , .A2 ( ctmn_14974 ) , 
    .ZN ( clkgt_enable_net_312 ) ) ;
NAND2_X1 ctmi_18302 ( .A1 ( ctmn_14952 ) , .A2 ( ctmn_15198 ) , 
    .ZN ( ctmn_15204 ) ) ;
NAND4_X1 ctmi_19256 ( .A1 ( ctmn_16122 ) , .A2 ( ctmn_16064_CDR1 ) , 
    .A3 ( ctmn_15618 ) , .A4 ( ctmn_15762 ) , .ZN ( \u_folded_mac/op_w [1] ) ) ;
INV_X1 ctmi_18303 ( .A ( ctmn_15204 ) , .ZN ( \u_folded_mac/N40 ) ) ;
NOR2_X1 ctmi_18304 ( .A1 ( ctmn_14894 ) , .A2 ( ctmn_14914 ) , 
    .ZN ( clkgt_enable_net_51 ) ) ;
NAND2_X1 ctmi_18305 ( .A1 ( ctmn_14959 ) , .A2 ( ctmn_15198 ) , 
    .ZN ( ctmn_15205 ) ) ;
INV_X1 ctmi_18306 ( .A ( ctmn_15205 ) , .ZN ( \u_folded_mac/N41 ) ) ;
INV_X1 phfnr_buf_1475 ( .A ( ctmn_14895 ) , .ZN ( phfnn_1590 ) ) ;
INV_X1 phfnr_buf_1476 ( .A ( ctmn_14918 ) , .ZN ( phfnn_1591 ) ) ;
INV_X1 phfnr_buf_1477 ( .A ( ctmn_15266 ) , .ZN ( phfnn_1592 ) ) ;
NAND2_X1 ctmi_18310 ( .A1 ( ctmn_14945 ) , .A2 ( ctmn_15198 ) , 
    .ZN ( ctmn_15206 ) ) ;
INV_X1 ctmi_18311 ( .A ( ctmn_15206 ) , .ZN ( \u_folded_mac/N46 ) ) ;
INV_X1 phfnr_buf_1478 ( .A ( ctmn_14797 ) , .ZN ( phfnn_1593 ) ) ;
NAND2_X1 ctmi_18313 ( .A1 ( ctmn_14966 ) , .A2 ( ctmn_15198 ) , 
    .ZN ( ctmn_15207 ) ) ;
INV_X1 ctmi_18314 ( .A ( ctmn_15207 ) , .ZN ( \u_folded_mac/N50 ) ) ;
INV_X1 phfnr_buf_1479 ( .A ( ctmn_14800 ) , .ZN ( phfnn_1594 ) ) ;
NAND2_X1 ctmi_18316 ( .A1 ( ctmn_14956 ) , .A2 ( ctmn_15198 ) , 
    .ZN ( ctmn_15208 ) ) ;
INV_X1 ctmi_18317 ( .A ( ctmn_15208 ) , .ZN ( \u_folded_mac/N53 ) ) ;
NOR2_X1 ctmi_18318 ( .A1 ( ctmn_14895 ) , .A2 ( ctmn_14914 ) , 
    .ZN ( clkgt_enable_net_70 ) ) ;
NOR2_X1 ctmi_18320 ( .A1 ( ctmn_14763 ) , .A2 ( ctmn_14979 ) , 
    .ZN ( clkgt_enable_net_176 ) ) ;
NOR2_X1 ctmi_18323 ( .A1 ( ctmn_14763 ) , .A2 ( ctmn_14982 ) , 
    .ZN ( clkgt_enable_net_380 ) ) ;
NAND2_X1 ctmi_18326 ( .A1 ( phfnn_1818 ) , .A2 ( ctmn_14810 ) , 
    .ZN ( clkgt_enable_net_683 ) ) ;
NOR2_X1 ctmi_18332 ( .A1 ( ctmn_14856 ) , .A2 ( ctmn_14862 ) , 
    .ZN ( ctmn_15211 ) ) ;
AOI211_X1 ctmi_18333 ( .C1 ( ctmn_15212 ) , .C2 ( ctmn_15213 ) , 
    .A ( phfnn_1585 ) , .B ( ctmn_15214 ) , .ZN ( clkgt_nextstate_net_753 ) ) ;
INV_X1 phfnr_buf_1710 ( .A ( \u_folded_mac/acc_base [11] ) , 
    .ZN ( phfnn_1825 ) ) ;
NOR2_X1 ctmi_1736 ( .A1 ( ctmn_14848 ) , .A2 ( ctmn_14831 ) , 
    .ZN ( ctmn_14899 ) ) ;
AND3_X1 ctmi_18336 ( .A1 ( sample_cnt[4] ) , .A2 ( phfnn_1636 ) , 
    .A3 ( ctmn_15211 ) , .ZN ( ctmn_15214 ) ) ;
OAI211_X1 ctmi_18337 ( .C1 ( sample_cnt[5] ) , .C2 ( ctmn_15214 ) , 
    .A ( ctmn_14766 ) , .B ( ctmn_15215 ) , .ZN ( ctmn_15216 ) ) ;
NAND2_X1 ctmi_18338 ( .A1 ( sample_cnt[5] ) , .A2 ( ctmn_15214 ) , 
    .ZN ( ctmn_15215 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20438 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16773 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16731 ) , 
    .B1 ( \DP_OP_397_376_58205_J1/ctmn_16738 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16770 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_70 ) ) ;
AOI21_X1 ctmi_18340 ( .B1 ( ctmn_14857 ) , .B2 ( ctmn_15215 ) , 
    .A ( ctmn_15219 ) , .ZN ( clkgt_nextstate_net_763 ) ) ;
NAND2_X1 ctmi_18341 ( .A1 ( ctmn_14766 ) , .A2 ( phfnn_1783 ) , 
    .ZN ( ctmn_15219 ) ) ;
NOR2_X1 ctmi_18342 ( .A1 ( ctmn_14857 ) , .A2 ( ctmn_15215 ) , 
    .ZN ( ctmn_15217 ) ) ;
INV_X1 phfnr_buf_1668 ( .A ( ctmn_15217 ) , .ZN ( phfnn_1783 ) ) ;
AOI21_X1 ctmi_18344 ( .B1 ( ctmn_15220 ) , .B2 ( phfnn_1783 ) , 
    .A ( ctmn_15221 ) , .ZN ( clkgt_nextstate_net_768 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20439 ( .A ( \u_folded_mac/op_a [5] ) , 
    .B ( \u_folded_mac/op_w [7] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16773 ) ) ;
AND2_X1 ctmi_18346 ( .A1 ( ctmn_15219 ) , .A2 ( sample_cnt[7] ) , 
    .ZN ( ctmn_15221 ) ) ;
OAI211_X1 ctmi_18347 ( .C1 ( sample_cnt[8] ) , .C2 ( ctmn_15221 ) , 
    .A ( ctmn_14766 ) , .B ( ctmn_15222 ) , .ZN ( ctmn_15223 ) ) ;
NAND3_X1 ctmi_18348 ( .A1 ( sample_cnt[8] ) , .A2 ( sample_cnt[7] ) , 
    .A3 ( ctmn_15217 ) , .ZN ( ctmn_15222 ) ) ;
OAI221_X1 \DP_OP_397_376_58205_J1/ctmi_20344 ( 
    .B1 ( \u_folded_mac/op_w [1] ) , .B2 ( phfnn_1827 ) , 
    .C1 ( \DP_OP_397_376_58205_J1/ctmn_16717 ) , 
    .C2 ( \u_folded_mac/op_w [2] ) , 
    .A ( \DP_OP_397_376_58205_J1/ctmn_16719 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_27 ) ) ;
AOI21_X1 ctmi_18350 ( .B1 ( ctmn_15224 ) , .B2 ( ctmn_15222 ) , 
    .A ( ctmn_15226 ) , .ZN ( clkgt_nextstate_net_778 ) ) ;
INV_X1 phfnr_buf_1708 ( .A ( \u_folded_mac/acc_base [15] ) , 
    .ZN ( phfnn_1823 ) ) ;
NAND2_X1 ctmi_18352 ( .A1 ( ctmn_14766 ) , .A2 ( ctmn_15225 ) , 
    .ZN ( ctmn_15226 ) ) ;
OR2_X1 ctmi_18353 ( .A1 ( ctmn_15224 ) , .A2 ( ctmn_15222 ) , 
    .ZN ( ctmn_15225 ) ) ;
AND2_X1 ctmi_18354 ( .A1 ( HFSNET_58 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][1] [6] ) , .ZN ( \u_shift_reg/N71 ) ) ;
AND2_X1 ctmi_18355 ( .A1 ( HFSNET_57 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][1] [5] ) , .ZN ( \u_shift_reg/N72 ) ) ;
AND2_X1 ctmi_18356 ( .A1 ( HFSNET_58 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][1] [4] ) , .ZN ( \u_shift_reg/N73 ) ) ;
AND2_X1 ctmi_18357 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][1] [3] ) , .ZN ( \u_shift_reg/N74 ) ) ;
AND2_X1 ctmi_18358 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][1] [2] ) , .ZN ( \u_shift_reg/N75 ) ) ;
AND2_X1 ctmi_18359 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][1] [1] ) , .ZN ( \u_shift_reg/N76 ) ) ;
AND2_X1 ctmi_18360 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[3][1] [0] ) , .ZN ( \u_shift_reg/N77 ) ) ;
AND2_X1 ctmi_18361 ( .A1 ( HFSNET_50 ) , .A2 ( \u_folded_mac/trk1_q[2] [6] ) , 
    .ZN ( \u_shift_reg/N78 ) ) ;
AND2_X1 ctmi_18362 ( .A1 ( HFSNET_50 ) , .A2 ( \u_folded_mac/trk1_q[2] [5] ) , 
    .ZN ( \u_shift_reg/N79 ) ) ;
AND2_X1 ctmi_18363 ( .A1 ( HFSNET_50 ) , .A2 ( \u_folded_mac/trk1_q[2] [4] ) , 
    .ZN ( \u_shift_reg/N80 ) ) ;
NOR2_X1 ctmi_18364 ( .A1 ( ctmn_15037 ) , .A2 ( HFSNET_47 ) , 
    .ZN ( \u_shift_reg/N81 ) ) ;
NOR2_X1 ctmi_18365 ( .A1 ( ctmn_15110 ) , .A2 ( HFSNET_47 ) , 
    .ZN ( \u_shift_reg/N82 ) ) ;
AND2_X1 ctmi_18366 ( .A1 ( HFSNET_50 ) , .A2 ( \u_folded_mac/trk1_q[2] [1] ) , 
    .ZN ( \u_shift_reg/N83 ) ) ;
NOR2_X1 ctmi_18367 ( .A1 ( ctmn_15064 ) , .A2 ( HFSNET_47 ) , 
    .ZN ( \u_shift_reg/N84 ) ) ;
AND2_X1 ctmi_18368 ( .A1 ( HFSNET_58 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][4] [6] ) , .ZN ( \u_shift_reg/N85 ) ) ;
AND2_X1 ctmi_18369 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][4] [5] ) , .ZN ( \u_shift_reg/N86 ) ) ;
AND2_X1 ctmi_18370 ( .A1 ( HFSNET_58 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][4] [4] ) , .ZN ( \u_shift_reg/N87 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/gap_q_reg ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N82 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg ) ) ;
OAI211_X1 ctmi_18371 ( .C1 ( ctmn_15167 ) , .C2 ( \cnt_idx[oc][0] ) , 
    .A ( ctmn_15230 ) , .B ( ctmn_15165 ) , 
    .ZN ( \u_folded_mac/acc_base [9] ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/gap_q_reg_1 ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N72 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_1 ) ) ;
AOI221_X1 ctmi_18372 ( .B1 ( acc_q[9] ) , .B2 ( HFSNET_19 ) , 
    .C1 ( phfnn_1793 ) , .C2 ( phfnn_1605 ) , .A ( ctmn_15229 ) , 
    .ZN ( ctmn_15230 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/gap_q_reg_2 ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N71 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_2 ) ) ;
NAND2_X1 ctmi_18373 ( .A1 ( ctmn_14788 ) , .A2 ( ctmn_14789 ) , 
    .ZN ( ctmn_15227 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/gap_q_reg_3 ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N70 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_3 ) ) ;
INV_X1 phfnr_buf_1490 ( .A ( ctmn_15227 ) , .ZN ( phfnn_1605 ) ) ;
OAI22_X1 ctmi_18375 ( .A1 ( ctmn_14946 ) , .A2 ( ctmn_15167 ) , 
    .B1 ( ctmn_15181 ) , .B2 ( phfnn_1591 ) , .ZN ( ctmn_15229 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/gap_q_reg_4 ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N69 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_4 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/gap_q_reg_5 ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N68 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_5 ) ) ;
AND2_X1 ctmi_18376 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][4] [3] ) , .ZN ( \u_shift_reg/N88 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/gap_q_reg_6 ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N54 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_6 ) ) ;
AND2_X1 ctmi_18377 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][4] [2] ) , .ZN ( \u_shift_reg/N89 ) ) ;
AND2_X1 ctmi_18378 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][4] [1] ) , .ZN ( \u_shift_reg/N90 ) ) ;
AND2_X1 ctmi_18379 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][4] [0] ) , .ZN ( \u_shift_reg/N91 ) ) ;
AND2_X1 ctmi_18380 ( .A1 ( HFSNET_58 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][3] [6] ) , .ZN ( \u_shift_reg/N92 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/gap_q_reg_7 ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N81 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_7 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/gap_q_reg_8 ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N80 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_8 ) ) ;
AND2_X1 ctmi_18381 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][3] [5] ) , .ZN ( \u_shift_reg/N93 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/gap_q_reg_9 ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N79 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_9 ) ) ;
AND2_X1 ctmi_18382 ( .A1 ( HFSNET_58 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][3] [4] ) , .ZN ( \u_shift_reg/N94 ) ) ;
AND2_X1 ctmi_18383 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][3] [3] ) , .ZN ( \u_shift_reg/N95 ) ) ;
AND2_X1 ctmi_18384 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][3] [2] ) , .ZN ( \u_shift_reg/N96 ) ) ;
AND2_X1 ctmi_18385 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][3] [1] ) , .ZN ( \u_shift_reg/N97 ) ) ;
AND2_X1 ctmi_18386 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][3] [0] ) , .ZN ( \u_shift_reg/N98 ) ) ;
AND2_X1 ctmi_18387 ( .A1 ( HFSNET_58 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][2] [6] ) , .ZN ( \u_shift_reg/N99 ) ) ;
AND2_X1 ctmi_18388 ( .A1 ( HFSNET_57 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][2] [5] ) , .ZN ( \u_shift_reg/N100 ) ) ;
AND2_X1 ctmi_18389 ( .A1 ( HFSNET_58 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][2] [4] ) , .ZN ( \u_shift_reg/N101 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/gap_q_reg_10 ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N78 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_10 ) ) ;
AND2_X1 ctmi_18390 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][2] [3] ) , .ZN ( \u_shift_reg/N102 ) ) ;
AND2_X1 ctmi_18391 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][2] [2] ) , .ZN ( \u_shift_reg/N103 ) ) ;
AND2_X1 ctmi_18392 ( .A1 ( HFSNET_56 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][2] [1] ) , .ZN ( \u_shift_reg/N104 ) ) ;
AND2_X1 ctmi_18393 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][2] [0] ) , .ZN ( \u_shift_reg/N105 ) ) ;
AND2_X1 ctmi_18394 ( .A1 ( HFSNET_56 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][1] [6] ) , .ZN ( \u_shift_reg/N106 ) ) ;
AND2_X1 ctmi_18395 ( .A1 ( HFSNET_57 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][1] [5] ) , .ZN ( \u_shift_reg/N107 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/gap_q_reg_11 ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N77 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_11 ) ) ;
AND2_X1 ctmi_18396 ( .A1 ( HFSNET_58 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][1] [4] ) , .ZN ( \u_shift_reg/N108 ) ) ;
AND2_X1 ctmi_18397 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][1] [3] ) , .ZN ( \u_shift_reg/N109 ) ) ;
AND2_X1 ctmi_18398 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][1] [2] ) , .ZN ( \u_shift_reg/N110 ) ) ;
AND2_X1 ctmi_18399 ( .A1 ( HFSNET_57 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][1] [1] ) , .ZN ( \u_shift_reg/N111 ) ) ;
AND2_X1 ctmi_18400 ( .A1 ( HFSNET_57 ) , 
    .A2 ( \u_shift_reg/lb2_q[2][1] [0] ) , .ZN ( \u_shift_reg/N112 ) ) ;
AND2_X1 ctmi_18401 ( .A1 ( HFSNET_50 ) , .A2 ( \u_folded_mac/trk1_q[1] [6] ) , 
    .ZN ( \u_shift_reg/N113 ) ) ;
AND2_X1 ctmi_18402 ( .A1 ( HFSNET_50 ) , .A2 ( \u_folded_mac/trk1_q[1] [5] ) , 
    .ZN ( \u_shift_reg/N114 ) ) ;
AND2_X1 ctmi_18403 ( .A1 ( HFSNET_50 ) , .A2 ( \u_folded_mac/trk1_q[1] [4] ) , 
    .ZN ( \u_shift_reg/N115 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/gap_q_reg_12 ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N76 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_12 ) ) ;
AND2_X1 ctmi_18404 ( .A1 ( HFSNET_50 ) , .A2 ( \u_folded_mac/trk1_q[1] [3] ) , 
    .ZN ( \u_shift_reg/N116 ) ) ;
AND2_X1 ctmi_18405 ( .A1 ( HFSNET_50 ) , .A2 ( \u_folded_mac/trk1_q[1] [2] ) , 
    .ZN ( \u_shift_reg/N117 ) ) ;
AND2_X1 ctmi_18406 ( .A1 ( HFSNET_50 ) , .A2 ( \u_folded_mac/trk1_q[1] [1] ) , 
    .ZN ( \u_shift_reg/N118 ) ) ;
AND2_X1 ctmi_18407 ( .A1 ( HFSNET_50 ) , .A2 ( \u_folded_mac/trk1_q[1] [0] ) , 
    .ZN ( \u_shift_reg/N119 ) ) ;
AND2_X1 ctmi_18408 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][4] [6] ) , .ZN ( \u_shift_reg/N120 ) ) ;
AND2_X1 ctmi_18409 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][4] [5] ) , .ZN ( \u_shift_reg/N121 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/gap_q_reg_13 ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N75 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_13 ) ) ;
AND2_X1 ctmi_18410 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][4] [4] ) , .ZN ( \u_shift_reg/N122 ) ) ;
NAND4_X1 ctmi_18411 ( .A1 ( ctmn_15232 ) , .A2 ( ctmn_15233 ) , 
    .A3 ( ctmn_15236 ) , .A4 ( ctmn_15238 ) , 
    .ZN ( \u_folded_mac/acc_base [8] ) ) ;
AOI22_X1 ctmi_18412 ( .A1 ( ctmn_15231 ) , .A2 ( phfnn_1794 ) , 
    .B1 ( \cnt_idx[oc][0] ) , .B2 ( phfnn_1807 ) , .ZN ( ctmn_15232 ) ) ;
NAND2_X1 ctmi_18413 ( .A1 ( ctmn_14804 ) , .A2 ( ctmn_14802 ) , 
    .ZN ( ctmn_15231 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/gap_q_reg_14 ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N74 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_14 ) ) ;
NAND2_X1 ctmi_18414 ( .A1 ( acc_q[8] ) , .A2 ( HFSNET_19 ) , 
    .ZN ( ctmn_15233 ) ) ;
NOR3_X1 ctmTdsLR_1_2123 ( .A1 ( ctmn_14830 ) , .A2 ( state[1] ) , 
    .A3 ( state[2] ) , .ZN ( shift_en ) ) ;
AND2_X1 ctmTdsLR_1_2124 ( .A1 ( ctmn_15343 ) , .A2 ( ctmn_15344 ) , 
    .ZN ( phfnn_1725 ) ) ;
NOR3_X1 ctmTdsLR_1_2125 ( .A1 ( ctmn_14843 ) , .A2 ( \cnt_idx[ic][0] ) , 
    .A3 ( ctmn_14785 ) , .ZN ( tmp_net1866 ) ) ;
NAND2_X1 ctmi_18418 ( .A1 ( phfnn_1591 ) , .A2 ( ctmn_15237 ) , 
    .ZN ( ctmn_15238 ) ) ;
INV_X1 phfnr_buf_1480 ( .A ( ctmn_14946 ) , .ZN ( phfnn_1595 ) ) ;
OAI221_X1 ctmi_18420 ( .B1 ( ctmn_15162 ) , .B2 ( ctmn_15239 ) , 
    .C1 ( ctmn_15162 ) , .C2 ( ctmn_15240 ) , .A ( ctmn_15246 ) , 
    .ZN ( \u_folded_mac/acc_base [6] ) ) ;
NAND2_X1 ctmi_18421 ( .A1 ( \cnt_idx[oc][0] ) , .A2 ( ctmn_14807 ) , 
    .ZN ( ctmn_15239 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/gap_q_reg_15 ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N73 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_15 ) ) ;
NOR2_X1 ctmi_18422 ( .A1 ( ctmn_14933 ) , .A2 ( ctmn_14952 ) , 
    .ZN ( ctmn_15240 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk1_q_reg ( .CK ( ZCTSNET_30 ) , 
    .E ( clkgt_enable_net_32 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg ) ) ;
AOI22_X1 ctmi_18423 ( .A1 ( ctmn_15245 ) , .A2 ( ctmn_15229 ) , 
    .B1 ( HFSNET_19 ) , .B2 ( acc_q[6] ) , .ZN ( ctmn_15246 ) ) ;
NAND2_X1 ctmi_18424 ( .A1 ( ctmn_15243 ) , .A2 ( phfnn_1603 ) , 
    .ZN ( ctmn_15245 ) ) ;
NOR2_X1 ctmi_18425 ( .A1 ( ctmn_14893 ) , .A2 ( phfnn_1597 ) , 
    .ZN ( ctmn_15243 ) ) ;
NAND2_X1 ctmi_18426 ( .A1 ( ctmn_14788 ) , .A2 ( ctmn_14804 ) , 
    .ZN ( ctmn_15241 ) ) ;
INV_X1 phfnr_buf_1482 ( .A ( ctmn_15241 ) , .ZN ( phfnn_1597 ) ) ;
INV_X1 phfnr_buf_1488 ( .A ( ctmn_14790 ) , .ZN ( phfnn_1603 ) ) ;
OAI221_X1 ctmi_18429 ( .B1 ( ctmn_15247 ) , .B2 ( ctmn_15162 ) , 
    .C1 ( ctmn_15181 ) , .C2 ( ctmn_15249 ) , .A ( ctmn_15251 ) , 
    .ZN ( \u_folded_mac/acc_base [5] ) ) ;
AND4_X1 ctmi_18430 ( .A1 ( ctmn_14789 ) , .A2 ( HFSNET_24 ) , 
    .A3 ( HFSNET_30 ) , .A4 ( ctmn_15240 ) , .ZN ( ctmn_15247 ) ) ;
NOR2_X1 ctmi_18431 ( .A1 ( ctmn_14788 ) , .A2 ( phfnn_1596 ) , 
    .ZN ( ctmn_15249 ) ) ;
INV_X1 phfnr_buf_1481 ( .A ( ctmn_15187 ) , .ZN ( phfnn_1596 ) ) ;
AOI221_X1 ctmi_18433 ( .B1 ( ctmn_15237 ) , .B2 ( ctmn_14893 ) , 
    .C1 ( HFSNET_19 ) , .C2 ( acc_q[5] ) , .A ( ctmn_15250 ) , 
    .ZN ( ctmn_15251 ) ) ;
INV_X1 ctmTdsLR_1_2098 ( .A ( ctmn_14872 ) , .ZN ( tmp_net1853 ) ) ;
CLKGATETST_X1 \clock_gate_u_fsm/fl_layer_q_reg ( .CK ( ZCTSNET_33 ) , 
    .E ( HFSNET_47 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_clock_gate_u_fsm/fl_layer_q_reg ) ) ;
OAI211_X1 ctmi_18435 ( .C1 ( ctmn_15169 ) , .C2 ( ctmn_15185 ) , 
    .A ( ctmn_15232 ) , .B ( ctmn_15256 ) , 
    .ZN ( \u_folded_mac/acc_base [4] ) ) ;
CLKGATETST_X1 \clock_gate_u_fsm/phase_q_reg ( .CK ( ZCTSNET_33 ) , 
    .E ( \u_fsm/N7 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_clock_gate_u_fsm/phase_q_reg ) ) ;
CLKGATETST_X1 \clock_gate_u_fsm/warm_q_reg ( .CK ( clk ) , .E ( \u_fsm/N8 ) , 
    .SE ( 1'b0 ) , .GCK ( \clk_clock_gate_u_fsm/warm_q_reg ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/acc_q_reg ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_folded_mac/N7 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) ) ;
CLKGATETST_X4 \clock_gate_u_shift_reg/lb1_q_reg ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_shift_reg/N1 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) ) ;
CLKGATETST_X2 \clock_gate_u_shift_reg/lb3_q_reg ( .CK ( ZCTSNET_32 ) , 
    .E ( \u_shift_reg/N284 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_shift_reg/lb3_q_reg ) ) ;
CLKGATETST_X8 \clock_gate_u_shift_reg/lb2_q_reg ( .CK ( ZCTSNET_30 ) , 
    .E ( \u_shift_reg/N42 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) ) ;
AND4_X1 ctmi_18436 ( .A1 ( phfnn_1786 ) , .A2 ( ctmn_15252 ) , 
    .A3 ( ctmn_15253 ) , .A4 ( ctmn_15255 ) , .ZN ( ctmn_15256 ) ) ;
NAND2_X1 ctmi_18437 ( .A1 ( \cnt_idx[oc][0] ) , .A2 ( ctmn_15237 ) , 
    .ZN ( ctmn_15252 ) ) ;
NAND2_X1 ctmi_18438 ( .A1 ( acc_q[4] ) , .A2 ( HFSNET_19 ) , 
    .ZN ( ctmn_15253 ) ) ;
OR2_X1 ctmi_18439 ( .A1 ( ctmn_15254 ) , .A2 ( ctmn_15236 ) , 
    .ZN ( ctmn_15255 ) ) ;
INV_X1 phfnr_buf_1484 ( .A ( ctmn_14841 ) , .ZN ( phfnn_1599 ) ) ;
OAI22_X1 ctmi_18442 ( .A1 ( ctmn_15259 ) , .A2 ( ctmn_15179 ) , 
    .B1 ( acc_q[3] ) , .B2 ( ctmn_15160 ) , .ZN ( ctmn_15260 ) ) ;
AND3_X1 ctmi_18443 ( .A1 ( ctmn_15258 ) , .A2 ( HFSNET_24 ) , 
    .A3 ( ctmn_14787 ) , .ZN ( ctmn_15259 ) ) ;
NAND2_X1 ctmi_18444 ( .A1 ( ctmn_14926 ) , .A2 ( phfnn_1607 ) , 
    .ZN ( ctmn_15258 ) ) ;
INV_X1 phfnr_buf_1485 ( .A ( ctmn_14905 ) , .ZN ( phfnn_1600 ) ) ;
NAND2_X1 ctmi_18446 ( .A1 ( phfnn_1794 ) , .A2 ( phfnn_1612 ) , 
    .ZN ( ctmn_15263 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[4][1] ( .D ( \u_shift_reg/N8 ) , 
    .CK ( ZCTSNET_0 ) , .RN ( HFSNET_132 ) , 
    .Q ( \u_shift_reg/lb1_q[4] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_46 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[4][0] ( .D ( \u_shift_reg/N9 ) , 
    .CK ( ZCTSNET_0 ) , .RN ( HFSNET_132 ) , 
    .Q ( \u_shift_reg/lb1_q[4] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_47 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[3][7] ( .D ( \u_shift_reg/N10 ) , 
    .CK ( ZCTSNET_1 ) , .RN ( HFSNET_113 ) , 
    .Q ( \u_shift_reg/lb1_q[3] [7] ) , .QN ( SYNOPSYS_UNCONNECTED_48 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[3][6] ( .D ( \u_shift_reg/N11 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_109 ) , 
    .Q ( \u_shift_reg/lb1_q[3] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_49 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[3][5] ( .D ( \u_shift_reg/N12 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_109 ) , 
    .Q ( \u_shift_reg/lb1_q[3] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_50 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[3][4] ( .D ( \u_shift_reg/N13 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_109 ) , 
    .Q ( \u_shift_reg/lb1_q[3] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_51 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[3][3] ( .D ( \u_shift_reg/N14 ) , 
    .CK ( ZCTSNET_1 ) , .RN ( HFSNET_113 ) , 
    .Q ( \u_shift_reg/lb1_q[3] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_52 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][4][6] ( .D ( \u_shift_reg/N43 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb2_q[3][4] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_53 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][4][5] ( .D ( \u_shift_reg/N44 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_shift_reg/lb2_q[3][4] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_54 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][4][4] ( .D ( \u_shift_reg/N45 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb2_q[3][4] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_55 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][4][3] ( .D ( \u_shift_reg/N46 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_shift_reg/lb2_q[3][4] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_56 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][4][2] ( .D ( \u_shift_reg/N47 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_shift_reg/lb2_q[3][4] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_57 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][4][1] ( .D ( \u_shift_reg/N48 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb2_q[3][4] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_58 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][4][0] ( .D ( \u_shift_reg/N49 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb2_q[3][4] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_59 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][3][6] ( .D ( \u_shift_reg/N50 ) , 
    .CK ( ZCTSNET_11 ) , .RN ( HFSNET_112 ) , 
    .Q ( \u_shift_reg/lb2_q[3][3] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_60 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][3][5] ( .D ( \u_shift_reg/N51 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_110 ) , 
    .Q ( \u_shift_reg/lb2_q[3][3] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_61 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[3][1] ( .D ( \u_shift_reg/N16 ) , 
    .CK ( ZCTSNET_1 ) , .RN ( HFSNET_113 ) , 
    .Q ( \u_shift_reg/lb1_q[3] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_62 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[3][0] ( .D ( \u_shift_reg/N17 ) , 
    .CK ( ZCTSNET_1 ) , .RN ( HFSNET_113 ) , 
    .Q ( \u_shift_reg/lb1_q[3] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_63 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[2][7] ( .D ( \u_shift_reg/N18 ) , 
    .CK ( ZCTSNET_1 ) , .RN ( HFSNET_113 ) , 
    .Q ( \u_shift_reg/lb1_q[2] [7] ) , .QN ( SYNOPSYS_UNCONNECTED_64 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[2][6] ( .D ( \u_shift_reg/N19 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_109 ) , 
    .Q ( \u_shift_reg/lb1_q[2] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_65 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[2][5] ( .D ( \u_shift_reg/N20 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_109 ) , 
    .Q ( \u_shift_reg/lb1_q[2] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_66 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[2][4] ( .D ( \u_shift_reg/N21 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_109 ) , 
    .Q ( \u_shift_reg/lb1_q[2] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_67 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[2][3] ( .D ( \u_shift_reg/N22 ) , 
    .CK ( ZCTSNET_1 ) , .RN ( HFSNET_113 ) , 
    .Q ( \u_shift_reg/lb1_q[2] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_68 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[2][2] ( .D ( \u_shift_reg/N23 ) , 
    .CK ( ZCTSNET_1 ) , .RN ( HFSNET_113 ) , 
    .Q ( \u_shift_reg/lb1_q[2] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_69 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[2][1] ( .D ( \u_shift_reg/N24 ) , 
    .CK ( ZCTSNET_1 ) , .RN ( HFSNET_113 ) , 
    .Q ( \u_shift_reg/lb1_q[2] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_70 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[2][0] ( .D ( \u_shift_reg/N25 ) , 
    .CK ( ZCTSNET_1 ) , .RN ( HFSNET_113 ) , 
    .Q ( \u_shift_reg/lb1_q[2] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_71 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[1][7] ( .D ( \u_shift_reg/N26 ) , 
    .CK ( ZCTSNET_1 ) , .RN ( HFSNET_113 ) , 
    .Q ( \u_shift_reg/lb1_q[1] [7] ) , .QN ( SYNOPSYS_UNCONNECTED_72 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[1][6] ( .D ( \u_shift_reg/N27 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_109 ) , 
    .Q ( \u_shift_reg/lb1_q[1] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_73 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[1][5] ( .D ( \u_shift_reg/N28 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb1_q[1] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_74 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[1][4] ( .D ( \u_shift_reg/N29 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_109 ) , 
    .Q ( \u_shift_reg/lb1_q[1] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_75 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[1][3] ( .D ( \u_shift_reg/N30 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_109 ) , 
    .Q ( \u_shift_reg/lb1_q[1] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_76 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[1][2] ( .D ( \u_shift_reg/N31 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_109 ) , 
    .Q ( \u_shift_reg/lb1_q[1] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_77 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[1][1] ( .D ( \u_shift_reg/N32 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_109 ) , 
    .Q ( \u_shift_reg/lb1_q[1] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_78 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[1][0] ( .D ( \u_shift_reg/N33 ) , 
    .CK ( ZCTSNET_1 ) , .RN ( HFSNET_113 ) , 
    .Q ( \u_shift_reg/lb1_q[1] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_79 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[0][7] ( .D ( \u_shift_reg/N34 ) , 
    .CK ( ZCTSNET_1 ) , .RN ( HFSNET_113 ) , 
    .Q ( \u_shift_reg/lb1_q[0] [7] ) , .QN ( SYNOPSYS_UNCONNECTED_80 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[0][6] ( .D ( \u_shift_reg/N35 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb1_q[0] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_81 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[0][5] ( .D ( \u_shift_reg/N36 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb1_q[0] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_82 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[0][4] ( .D ( \u_shift_reg/N37 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb1_q[0] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_83 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[0][3] ( .D ( \u_shift_reg/N38 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb1_q[0] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_84 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[0][2] ( .D ( \u_shift_reg/N39 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_109 ) , 
    .Q ( \u_shift_reg/lb1_q[0] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_85 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[0][1] ( .D ( \u_shift_reg/N40 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_109 ) , 
    .Q ( \u_shift_reg/lb1_q[0] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_86 ) ) ;
DFFR_X1 \u_shift_reg/lb1_q_reg[0][0] ( .D ( \u_shift_reg/N41 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , .RN ( HFSNET_109 ) , 
    .Q ( \u_shift_reg/lb1_q[0] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_87 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][4][1] ( .D ( \u_shift_reg/N83 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_shift_reg/lb2_q[2][4] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_88 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][3][4] ( .D ( \u_shift_reg/N52 ) , 
    .CK ( ZCTSNET_11 ) , .RN ( HFSNET_112 ) , 
    .Q ( \u_shift_reg/lb2_q[3][3] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_89 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][3][3] ( .D ( \u_shift_reg/N53 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_106 ) , 
    .Q ( \u_shift_reg/lb2_q[3][3] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_90 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][3][2] ( .D ( \u_shift_reg/N54 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_shift_reg/lb2_q[3][3] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_91 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][3][1] ( .D ( \u_shift_reg/N55 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb2_q[3][3] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_92 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][3][0] ( .D ( \u_shift_reg/N56 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb2_q[3][3] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_93 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][2][6] ( .D ( \u_shift_reg/N57 ) , 
    .CK ( ZCTSNET_11 ) , .RN ( HFSNET_112 ) , 
    .Q ( \u_shift_reg/lb2_q[3][2] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_94 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][2][5] ( .D ( \u_shift_reg/N58 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_110 ) , 
    .Q ( \u_shift_reg/lb2_q[3][2] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_95 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][2][4] ( .D ( \u_shift_reg/N59 ) , 
    .CK ( ZCTSNET_11 ) , .RN ( HFSNET_112 ) , 
    .Q ( \u_shift_reg/lb2_q[3][2] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_96 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][2][3] ( .D ( \u_shift_reg/N60 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_106 ) , 
    .Q ( \u_shift_reg/lb2_q[3][2] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_97 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][2][2] ( .D ( \u_shift_reg/N61 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_110 ) , 
    .Q ( \u_shift_reg/lb2_q[3][2] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_98 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][2][1] ( .D ( \u_shift_reg/N62 ) , 
    .CK ( ZCTSNET_11 ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb2_q[3][2] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_99 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][2][0] ( .D ( \u_shift_reg/N63 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb2_q[3][2] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_100 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][1][6] ( .D ( \u_shift_reg/N64 ) , 
    .CK ( ZCTSNET_10 ) , .RN ( HFSNET_111 ) , 
    .Q ( \u_shift_reg/lb2_q[3][1] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_101 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][1][5] ( .D ( \u_shift_reg/N65 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_110 ) , 
    .Q ( \u_shift_reg/lb2_q[3][1] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_102 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][1][4] ( .D ( \u_shift_reg/N66 ) , 
    .CK ( ZCTSNET_10 ) , .RN ( HFSNET_111 ) , 
    .Q ( \u_shift_reg/lb2_q[3][1] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_103 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][1][3] ( .D ( \u_shift_reg/N67 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_106 ) , 
    .Q ( \u_shift_reg/lb2_q[3][1] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_104 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][1][2] ( .D ( \u_shift_reg/N68 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_110 ) , 
    .Q ( \u_shift_reg/lb2_q[3][1] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_105 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][1][1] ( .D ( \u_shift_reg/N69 ) , 
    .CK ( ZCTSNET_11 ) , .RN ( HFSNET_112 ) , 
    .Q ( \u_shift_reg/lb2_q[3][1] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_106 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][1][0] ( .D ( \u_shift_reg/N70 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb2_q[3][1] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_107 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][0][6] ( .D ( \u_shift_reg/N71 ) , 
    .CK ( ZCTSNET_10 ) , .RN ( HFSNET_111 ) , 
    .Q ( \u_shift_reg/lb2_q[3][0] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_108 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][0][5] ( .D ( \u_shift_reg/N72 ) , 
    .CK ( ZCTSNET_7 ) , .RN ( HFSNET_110 ) , 
    .Q ( \u_shift_reg/lb2_q[3][0] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_109 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][0][4] ( .D ( \u_shift_reg/N73 ) , 
    .CK ( ZCTSNET_10 ) , .RN ( HFSNET_111 ) , 
    .Q ( \u_shift_reg/lb2_q[3][0] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_110 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][0][3] ( .D ( \u_shift_reg/N74 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb2_q[3][0] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_111 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][0][2] ( .D ( \u_shift_reg/N75 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb2_q[3][0] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_112 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][0][1] ( .D ( \u_shift_reg/N76 ) , 
    .CK ( ZCTSNET_11 ) , .RN ( HFSNET_109 ) , 
    .Q ( \u_shift_reg/lb2_q[3][0] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_113 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[3][0][0] ( .D ( \u_shift_reg/N77 ) , 
    .CK ( ZCTSNET_11 ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb2_q[3][0] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_114 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][4][6] ( .D ( \u_shift_reg/N78 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_shift_reg/lb2_q[2][4] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_115 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][4][5] ( .D ( \u_shift_reg/N79 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_shift_reg/lb2_q[2][4] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_116 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][4][4] ( .D ( \u_shift_reg/N80 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_114 ) , 
    .Q ( \u_shift_reg/lb2_q[2][4] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_117 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][4][3] ( .D ( \u_shift_reg/N81 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_shift_reg/lb2_q[2][4] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_118 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][4][2] ( .D ( copt_net_1930 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_shift_reg/lb2_q[2][4] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_119 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][4][6] ( .D ( \u_shift_reg/N185 ) , 
    .CK ( ZCTSNET_21 ) , .RN ( HFSNET_101 ) , 
    .Q ( \u_shift_reg/lb3_q[7][4] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_120 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][4][5] ( .D ( \u_shift_reg/N186 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_90 ) , 
    .Q ( \u_shift_reg/lb3_q[7][4] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_121 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][4][4] ( .D ( \u_shift_reg/N187 ) , 
    .CK ( ZCTSNET_26 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[7][4] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_122 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][4][3] ( .D ( \u_shift_reg/N188 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[7][4] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_123 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][4][2] ( .D ( \u_shift_reg/N189 ) , 
    .CK ( ZCTSNET_26 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[7][4] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_124 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][4][1] ( .D ( \u_shift_reg/N190 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_123 ) , 
    .Q ( \u_shift_reg/lb3_q[7][4] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_125 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][4][0] ( .D ( \u_shift_reg/N191 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_103 ) , 
    .Q ( \u_shift_reg/lb3_q[7][4] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_126 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][3][6] ( .D ( \u_shift_reg/N192 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_96 ) , 
    .Q ( \u_shift_reg/lb3_q[7][3] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_127 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][3][5] ( .D ( \u_shift_reg/N193 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_90 ) , 
    .Q ( \u_shift_reg/lb3_q[7][3] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_128 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][4][0] ( .D ( \u_shift_reg/N84 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_shift_reg/lb2_q[2][4] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_129 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][3][6] ( .D ( \u_shift_reg/N85 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_shift_reg/lb2_q[2][3] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_130 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][3][5] ( .D ( \u_shift_reg/N86 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_shift_reg/lb2_q[2][3] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_131 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][3][4] ( .D ( \u_shift_reg/N87 ) , 
    .CK ( ZCTSNET_11 ) , .RN ( HFSNET_112 ) , 
    .Q ( \u_shift_reg/lb2_q[2][3] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_132 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][3][3] ( .D ( \u_shift_reg/N88 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_106 ) , 
    .Q ( \u_shift_reg/lb2_q[2][3] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_133 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][3][2] ( .D ( \u_shift_reg/N89 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_106 ) , 
    .Q ( \u_shift_reg/lb2_q[2][3] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_134 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][3][1] ( .D ( \u_shift_reg/N90 ) , 
    .CK ( ZCTSNET_10 ) , .RN ( HFSNET_111 ) , 
    .Q ( \u_shift_reg/lb2_q[2][3] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_135 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][3][0] ( .D ( \u_shift_reg/N91 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_shift_reg/lb2_q[2][3] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_136 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][2][6] ( .D ( \u_shift_reg/N92 ) , 
    .CK ( ZCTSNET_10 ) , .RN ( HFSNET_111 ) , 
    .Q ( \u_shift_reg/lb2_q[2][2] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_137 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][2][5] ( .D ( \u_shift_reg/N93 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_110 ) , 
    .Q ( \u_shift_reg/lb2_q[2][2] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_138 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][2][4] ( .D ( \u_shift_reg/N94 ) , 
    .CK ( ZCTSNET_10 ) , .RN ( HFSNET_111 ) , 
    .Q ( \u_shift_reg/lb2_q[2][2] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_139 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][2][3] ( .D ( \u_shift_reg/N95 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_106 ) , 
    .Q ( \u_shift_reg/lb2_q[2][2] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_140 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][2][2] ( .D ( \u_shift_reg/N96 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_106 ) , 
    .Q ( \u_shift_reg/lb2_q[2][2] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_141 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][2][1] ( .D ( \u_shift_reg/N97 ) , 
    .CK ( ZCTSNET_10 ) , .RN ( HFSNET_111 ) , 
    .Q ( \u_shift_reg/lb2_q[2][2] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_142 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][2][0] ( .D ( \u_shift_reg/N98 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_shift_reg/lb2_q[2][2] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_143 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][1][6] ( .D ( \u_shift_reg/N99 ) , 
    .CK ( ZCTSNET_10 ) , .RN ( HFSNET_111 ) , 
    .Q ( \u_shift_reg/lb2_q[2][1] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_144 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][1][5] ( .D ( \u_shift_reg/N100 ) , 
    .CK ( ZCTSNET_7 ) , .RN ( HFSNET_110 ) , 
    .Q ( \u_shift_reg/lb2_q[2][1] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_145 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][1][4] ( .D ( \u_shift_reg/N101 ) , 
    .CK ( ZCTSNET_10 ) , .RN ( HFSNET_111 ) , 
    .Q ( \u_shift_reg/lb2_q[2][1] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_146 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][1][3] ( .D ( \u_shift_reg/N102 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_106 ) , 
    .Q ( \u_shift_reg/lb2_q[2][1] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_147 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][1][2] ( .D ( \u_shift_reg/N103 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_76 ) , 
    .Q ( \u_shift_reg/lb2_q[2][1] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_148 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][1][1] ( .D ( \u_shift_reg/N104 ) , 
    .CK ( ZCTSNET_7 ) , .RN ( HFSNET_110 ) , 
    .Q ( \u_shift_reg/lb2_q[2][1] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_149 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][1][0] ( .D ( \u_shift_reg/N105 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .RN ( HFSNET_76 ) , 
    .Q ( \u_shift_reg/lb2_q[2][1] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_150 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][0][6] ( .D ( \u_shift_reg/N106 ) , 
    .CK ( ZCTSNET_7 ) , .RN ( HFSNET_111 ) , 
    .Q ( \u_shift_reg/lb2_q[2][0] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_151 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][0][5] ( .D ( \u_shift_reg/N107 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .RN ( HFSNET_110 ) , 
    .Q ( \u_shift_reg/lb2_q[2][0] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_152 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][0][4] ( .D ( \u_shift_reg/N108 ) , 
    .CK ( ZCTSNET_10 ) , .RN ( HFSNET_111 ) , 
    .Q ( \u_shift_reg/lb2_q[2][0] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_153 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][0][3] ( .D ( \u_shift_reg/N109 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_76 ) , 
    .Q ( \u_shift_reg/lb2_q[2][0] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_154 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][0][2] ( .D ( \u_shift_reg/N110 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_76 ) , 
    .Q ( \u_shift_reg/lb2_q[2][0] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_155 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][0][1] ( .D ( \u_shift_reg/N111 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .RN ( HFSNET_78 ) , 
    .Q ( \u_shift_reg/lb2_q[2][0] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_156 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[2][0][0] ( .D ( \u_shift_reg/N112 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .RN ( HFSNET_78 ) , 
    .Q ( \u_shift_reg/lb2_q[2][0] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_157 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][4][6] ( .D ( \u_shift_reg/N113 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_108 ) , 
    .Q ( \u_shift_reg/lb2_q[1][4] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_158 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][4][5] ( .D ( \u_shift_reg/N114 ) , 
    .CK ( ZCTSNET_9 ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_shift_reg/lb2_q[1][4] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_159 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][4][4] ( .D ( \u_shift_reg/N115 ) , 
    .CK ( ZCTSNET_11 ) , .RN ( HFSNET_112 ) , 
    .Q ( \u_shift_reg/lb2_q[1][4] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_160 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][3][6] ( .D ( \u_shift_reg/N120 ) , 
    .CK ( ZCTSNET_11 ) , .RN ( HFSNET_109 ) , 
    .Q ( \u_shift_reg/lb2_q[1][3] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_161 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][3][4] ( .D ( \u_shift_reg/N194 ) , 
    .CK ( ZCTSNET_24 ) , .RN ( HFSNET_97 ) , 
    .Q ( \u_shift_reg/lb3_q[7][3] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_162 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][3][3] ( .D ( \u_shift_reg/N195 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_96 ) , 
    .Q ( \u_shift_reg/lb3_q[7][3] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_163 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][3][2] ( .D ( \u_shift_reg/N196 ) , 
    .CK ( ZCTSNET_24 ) , .RN ( HFSNET_97 ) , 
    .Q ( \u_shift_reg/lb3_q[7][3] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_164 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][3][1] ( .D ( \u_shift_reg/N197 ) , 
    .CK ( ZCTSNET_21 ) , .RN ( HFSNET_103 ) , 
    .Q ( \u_shift_reg/lb3_q[7][3] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_165 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][3][5] ( .D ( \u_shift_reg/N121 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_shift_reg/lb2_q[1][3] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_166 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][3][4] ( .D ( \u_shift_reg/N122 ) , 
    .CK ( ZCTSNET_11 ) , .RN ( HFSNET_112 ) , 
    .Q ( \u_shift_reg/lb2_q[1][3] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_167 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][3][3] ( .D ( \u_shift_reg/N123 ) , 
    .CK ( ZCTSNET_5 ) , .RN ( HFSNET_77 ) , 
    .Q ( \u_shift_reg/lb2_q[1][3] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_168 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][3][2] ( .D ( \u_shift_reg/N124 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_106 ) , 
    .Q ( \u_shift_reg/lb2_q[1][3] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_169 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][3][1] ( .D ( \u_shift_reg/N125 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_106 ) , 
    .Q ( \u_shift_reg/lb2_q[1][3] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_170 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][3][0] ( .D ( \u_shift_reg/N126 ) , 
    .CK ( ZCTSNET_5 ) , .RN ( HFSNET_74 ) , 
    .Q ( \u_shift_reg/lb2_q[1][3] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_171 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][2][6] ( .D ( \u_shift_reg/N127 ) , 
    .CK ( ZCTSNET_11 ) , .RN ( HFSNET_112 ) , 
    .Q ( \u_shift_reg/lb2_q[1][2] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_172 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][2][5] ( .D ( \u_shift_reg/N128 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_76 ) , 
    .Q ( \u_shift_reg/lb2_q[1][2] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_173 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][2][4] ( .D ( \u_shift_reg/N129 ) , 
    .CK ( ZCTSNET_11 ) , .RN ( HFSNET_112 ) , 
    .Q ( \u_shift_reg/lb2_q[1][2] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_174 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][2][3] ( .D ( \u_shift_reg/N130 ) , 
    .CK ( ZCTSNET_5 ) , .RN ( HFSNET_77 ) , 
    .Q ( \u_shift_reg/lb2_q[1][2] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_175 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][2][2] ( .D ( \u_shift_reg/N131 ) , 
    .CK ( ZCTSNET_5 ) , .RN ( HFSNET_76 ) , 
    .Q ( \u_shift_reg/lb2_q[1][2] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_176 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][2][1] ( .D ( \u_shift_reg/N132 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .RN ( HFSNET_78 ) , 
    .Q ( \u_shift_reg/lb2_q[1][2] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_177 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][2][0] ( .D ( \u_shift_reg/N133 ) , 
    .CK ( ZCTSNET_3 ) , .RN ( HFSNET_75 ) , 
    .Q ( \u_shift_reg/lb2_q[1][2] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_178 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][1][6] ( .D ( \u_shift_reg/N134 ) , 
    .CK ( ZCTSNET_11 ) , .RN ( HFSNET_112 ) , 
    .Q ( \u_shift_reg/lb2_q[1][1] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_179 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][1][5] ( .D ( \u_shift_reg/N135 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_76 ) , 
    .Q ( \u_shift_reg/lb2_q[1][1] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_180 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][1][4] ( .D ( \u_shift_reg/N136 ) , 
    .CK ( ZCTSNET_10 ) , .RN ( HFSNET_112 ) , 
    .Q ( \u_shift_reg/lb2_q[1][1] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_181 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][1][3] ( .D ( \u_shift_reg/N137 ) , 
    .CK ( ZCTSNET_5 ) , .RN ( HFSNET_77 ) , 
    .Q ( \u_shift_reg/lb2_q[1][1] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_182 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][1][2] ( .D ( \u_shift_reg/N138 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .RN ( HFSNET_75 ) , 
    .Q ( \u_shift_reg/lb2_q[1][1] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_183 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][1][1] ( .D ( ropt_net_1943 ) , 
    .CK ( ZCTSNET_3 ) , .RN ( HFSNET_75 ) , 
    .Q ( \u_shift_reg/lb2_q[1][1] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_184 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][1][0] ( .D ( \u_shift_reg/N140 ) , 
    .CK ( ZCTSNET_3 ) , .RN ( HFSNET_75 ) , 
    .Q ( \u_shift_reg/lb2_q[1][1] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_185 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][0][6] ( .D ( \u_shift_reg/N141 ) , 
    .CK ( ZCTSNET_10 ) , .RN ( HFSNET_112 ) , 
    .Q ( \u_shift_reg/lb2_q[1][0] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_186 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][0][5] ( .D ( \u_shift_reg/N143 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_106 ) , 
    .Q ( \u_shift_reg/lb2_q[1][0] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_187 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][0][4] ( .D ( \u_shift_reg/N144 ) , 
    .CK ( ZCTSNET_11 ) , .RN ( HFSNET_112 ) , 
    .Q ( \u_shift_reg/lb2_q[1][0] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_188 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][0][3] ( .D ( \u_shift_reg/N145 ) , 
    .CK ( ZCTSNET_5 ) , .RN ( HFSNET_75 ) , 
    .Q ( \u_shift_reg/lb2_q[1][0] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_189 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][0][2] ( .D ( \u_shift_reg/N146 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .RN ( HFSNET_75 ) , 
    .Q ( \u_shift_reg/lb2_q[1][0] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_190 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][0][1] ( .D ( \u_shift_reg/N147 ) , 
    .CK ( ZCTSNET_3 ) , .RN ( HFSNET_75 ) , 
    .Q ( \u_shift_reg/lb2_q[1][0] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_191 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[1][0][0] ( .D ( \u_shift_reg/N148 ) , 
    .CK ( ZCTSNET_3 ) , .RN ( HFSNET_75 ) , 
    .Q ( \u_shift_reg/lb2_q[1][0] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_192 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][4][6] ( .D ( \u_shift_reg/N149 ) , 
    .CK ( ZCTSNET_10 ) , .RN ( HFSNET_111 ) , 
    .Q ( \u_shift_reg/lb2_q[0][4] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_193 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][4][5] ( .D ( \u_shift_reg/N150 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_106 ) , 
    .Q ( \u_shift_reg/lb2_q[0][4] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_194 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][4][4] ( .D ( \u_shift_reg/N151 ) , 
    .CK ( ZCTSNET_10 ) , .RN ( HFSNET_111 ) , 
    .Q ( \u_shift_reg/lb2_q[0][4] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_195 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][4][3] ( .D ( \u_shift_reg/N152 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_106 ) , 
    .Q ( \u_shift_reg/lb2_q[0][4] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_196 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][4][2] ( .D ( \u_shift_reg/N153 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_106 ) , 
    .Q ( \u_shift_reg/lb2_q[0][4] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_197 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][4][1] ( .D ( \u_shift_reg/N154 ) , 
    .CK ( ZCTSNET_8 ) , .RN ( HFSNET_76 ) , 
    .Q ( \u_shift_reg/lb2_q[0][4] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_198 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][4][0] ( .D ( \u_shift_reg/N155 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_106 ) , 
    .Q ( \u_shift_reg/lb2_q[0][4] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_199 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][3][6] ( .D ( \u_shift_reg/N156 ) , 
    .CK ( ZCTSNET_7 ) , .RN ( HFSNET_110 ) , 
    .Q ( \u_shift_reg/lb2_q[0][3] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_200 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][3][5] ( .D ( \u_shift_reg/N157 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .RN ( HFSNET_78 ) , 
    .Q ( \u_shift_reg/lb2_q[0][3] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_201 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][3][4] ( .D ( \u_shift_reg/N158 ) , 
    .CK ( ZCTSNET_10 ) , .RN ( HFSNET_111 ) , 
    .Q ( \u_shift_reg/lb2_q[0][3] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_202 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][3][3] ( .D ( \u_shift_reg/N159 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_77 ) , 
    .Q ( \u_shift_reg/lb2_q[0][3] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_203 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][3][2] ( .D ( \u_shift_reg/N160 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_76 ) , 
    .Q ( \u_shift_reg/lb2_q[0][3] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_204 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][3][1] ( .D ( \u_shift_reg/N161 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .RN ( HFSNET_78 ) , 
    .Q ( \u_shift_reg/lb2_q[0][3] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_205 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][3][0] ( .D ( \u_shift_reg/N162 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .RN ( HFSNET_76 ) , 
    .Q ( \u_shift_reg/lb2_q[0][3] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_206 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][2][6] ( .D ( \u_shift_reg/N163 ) , 
    .CK ( ZCTSNET_7 ) , .RN ( HFSNET_110 ) , 
    .Q ( \u_shift_reg/lb2_q[0][2] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_207 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][2][5] ( .D ( \u_shift_reg/N164 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .RN ( HFSNET_78 ) , 
    .Q ( \u_shift_reg/lb2_q[0][2] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_208 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][2][4] ( .D ( \u_shift_reg/N165 ) , 
    .CK ( ZCTSNET_7 ) , .RN ( HFSNET_110 ) , 
    .Q ( \u_shift_reg/lb2_q[0][2] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_209 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][2][3] ( .D ( \u_shift_reg/N166 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_77 ) , 
    .Q ( \u_shift_reg/lb2_q[0][2] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_210 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][2][2] ( .D ( \u_shift_reg/N167 ) , 
    .CK ( ZCTSNET_6 ) , .RN ( HFSNET_76 ) , 
    .Q ( \u_shift_reg/lb2_q[0][2] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_211 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][2][1] ( .D ( \u_shift_reg/N168 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .RN ( HFSNET_78 ) , 
    .Q ( \u_shift_reg/lb2_q[0][2] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_212 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][2][0] ( .D ( \u_shift_reg/N169 ) , 
    .CK ( ZCTSNET_3 ) , .RN ( HFSNET_78 ) , 
    .Q ( \u_shift_reg/lb2_q[0][2] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_213 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][1][6] ( .D ( \u_shift_reg/N170 ) , 
    .CK ( ZCTSNET_7 ) , .RN ( HFSNET_78 ) , 
    .Q ( \u_shift_reg/lb2_q[0][1] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_214 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][1][5] ( .D ( \u_shift_reg/N171 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .RN ( HFSNET_78 ) , 
    .Q ( \u_shift_reg/lb2_q[0][1] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_215 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][1][4] ( .D ( \u_shift_reg/N172 ) , 
    .CK ( ZCTSNET_7 ) , .RN ( HFSNET_110 ) , 
    .Q ( \u_shift_reg/lb2_q[0][1] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_216 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][1][3] ( .D ( \u_shift_reg/N173 ) , 
    .CK ( ZCTSNET_5 ) , .RN ( HFSNET_77 ) , 
    .Q ( \u_shift_reg/lb2_q[0][1] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_217 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][1][2] ( .D ( \u_shift_reg/N174 ) , 
    .CK ( ZCTSNET_3 ) , .RN ( HFSNET_76 ) , 
    .Q ( \u_shift_reg/lb2_q[0][1] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_218 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][1][1] ( .D ( \u_shift_reg/N175 ) , 
    .CK ( ZCTSNET_3 ) , .RN ( HFSNET_78 ) , 
    .Q ( \u_shift_reg/lb2_q[0][1] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_219 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][1][0] ( .D ( \u_shift_reg/N176 ) , 
    .CK ( ZCTSNET_3 ) , .RN ( HFSNET_76 ) , 
    .Q ( \u_shift_reg/lb2_q[0][1] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_220 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][0][6] ( .D ( \u_shift_reg/N177 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .RN ( HFSNET_78 ) , 
    .Q ( \u_shift_reg/lb2_q[0][0] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_221 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][0][5] ( .D ( \u_shift_reg/N178 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .RN ( HFSNET_78 ) , 
    .Q ( \u_shift_reg/lb2_q[0][0] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_222 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][0][4] ( .D ( \u_shift_reg/N179 ) , 
    .CK ( ZCTSNET_7 ) , .RN ( HFSNET_110 ) , 
    .Q ( \u_shift_reg/lb2_q[0][0] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_223 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][0][3] ( .D ( \u_shift_reg/N180 ) , 
    .CK ( ZCTSNET_5 ) , .RN ( HFSNET_76 ) , 
    .Q ( \u_shift_reg/lb2_q[0][0] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_224 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][0][2] ( .D ( \u_shift_reg/N181 ) , 
    .CK ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .RN ( HFSNET_75 ) , 
    .Q ( \u_shift_reg/lb2_q[0][0] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_225 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][0][1] ( .D ( \u_shift_reg/N182 ) , 
    .CK ( ZCTSNET_3 ) , .RN ( HFSNET_78 ) , 
    .Q ( \u_shift_reg/lb2_q[0][0] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_226 ) ) ;
DFFR_X1 \u_shift_reg/lb2_q_reg[0][0][0] ( .D ( \u_shift_reg/N183 ) , 
    .CK ( ZCTSNET_3 ) , .RN ( HFSNET_75 ) , 
    .Q ( \u_shift_reg/lb2_q[0][0] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_227 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][4][6] ( .D ( \u_shift_reg/N326 ) , 
    .CK ( ZCTSNET_14 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[3][4] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_228 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][3][0] ( .D ( \u_shift_reg/N198 ) , 
    .CK ( ZCTSNET_21 ) , .RN ( HFSNET_103 ) , 
    .Q ( \u_shift_reg/lb3_q[7][3] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_229 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][2][6] ( .D ( \u_shift_reg/N199 ) , 
    .CK ( ZCTSNET_19 ) , .RN ( HFSNET_96 ) , 
    .Q ( \u_shift_reg/lb3_q[7][2] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_230 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][2][5] ( .D ( \u_shift_reg/N200 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_95 ) , 
    .Q ( \u_shift_reg/lb3_q[7][2] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_231 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][2][4] ( .D ( \u_shift_reg/N201 ) , 
    .CK ( ZCTSNET_24 ) , .RN ( HFSNET_97 ) , 
    .Q ( \u_shift_reg/lb3_q[7][2] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_232 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][2][3] ( .D ( \u_shift_reg/N202 ) , 
    .CK ( ZCTSNET_19 ) , .RN ( HFSNET_95 ) , 
    .Q ( \u_shift_reg/lb3_q[7][2] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_233 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][2][2] ( .D ( \u_shift_reg/N203 ) , 
    .CK ( ZCTSNET_24 ) , .RN ( HFSNET_97 ) , 
    .Q ( \u_shift_reg/lb3_q[7][2] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_234 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][2][1] ( .D ( \u_shift_reg/N204 ) , 
    .CK ( ZCTSNET_21 ) , .RN ( HFSNET_101 ) , 
    .Q ( \u_shift_reg/lb3_q[7][2] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_235 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][2][0] ( .D ( \u_shift_reg/N205 ) , 
    .CK ( ZCTSNET_21 ) , .RN ( HFSNET_101 ) , 
    .Q ( \u_shift_reg/lb3_q[7][2] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_236 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][1][6] ( .D ( \u_shift_reg/N206 ) , 
    .CK ( ZCTSNET_19 ) , .RN ( HFSNET_96 ) , 
    .Q ( \u_shift_reg/lb3_q[7][1] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_237 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][1][5] ( .D ( \u_shift_reg/N207 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_91 ) , 
    .Q ( \u_shift_reg/lb3_q[7][1] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_238 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][1][4] ( .D ( \u_shift_reg/N208 ) , 
    .CK ( ZCTSNET_24 ) , .RN ( HFSNET_94 ) , 
    .Q ( \u_shift_reg/lb3_q[7][1] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_239 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][1][3] ( .D ( \u_shift_reg/N209 ) , 
    .CK ( ZCTSNET_19 ) , .RN ( HFSNET_95 ) , 
    .Q ( \u_shift_reg/lb3_q[7][1] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_240 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][1][2] ( .D ( \u_shift_reg/N210 ) , 
    .CK ( ZCTSNET_24 ) , .RN ( HFSNET_97 ) , 
    .Q ( \u_shift_reg/lb3_q[7][1] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_241 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][1][1] ( .D ( \u_shift_reg/N211 ) , 
    .CK ( ZCTSNET_21 ) , .RN ( HFSNET_101 ) , 
    .Q ( \u_shift_reg/lb3_q[7][1] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_242 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][1][0] ( .D ( \u_shift_reg/N212 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_100 ) , 
    .Q ( \u_shift_reg/lb3_q[7][1] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_243 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][0][6] ( .D ( \u_shift_reg/N213 ) , 
    .CK ( ZCTSNET_19 ) , .RN ( HFSNET_96 ) , 
    .Q ( \u_shift_reg/lb3_q[7][0] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_244 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][0][5] ( .D ( \u_shift_reg/N214 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_90 ) , 
    .Q ( \u_shift_reg/lb3_q[7][0] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_245 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][0][4] ( .D ( \u_shift_reg/N215 ) , 
    .CK ( ZCTSNET_25 ) , .RN ( HFSNET_94 ) , 
    .Q ( \u_shift_reg/lb3_q[7][0] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_246 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][0][3] ( .D ( \u_shift_reg/N216 ) , 
    .CK ( ZCTSNET_19 ) , .RN ( HFSNET_95 ) , 
    .Q ( \u_shift_reg/lb3_q[7][0] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_247 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][0][2] ( .D ( \u_shift_reg/N217 ) , 
    .CK ( ZCTSNET_24 ) , .RN ( HFSNET_97 ) , 
    .Q ( \u_shift_reg/lb3_q[7][0] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_248 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][0][1] ( .D ( \u_shift_reg/N218 ) , 
    .CK ( ZCTSNET_22 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[7][0] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_249 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[7][0][0] ( .D ( \u_shift_reg/N219 ) , 
    .CK ( ZCTSNET_22 ) , .RN ( HFSNET_100 ) , 
    .Q ( \u_shift_reg/lb3_q[7][0] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_250 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][4][6] ( .D ( \u_shift_reg/N220 ) , 
    .CK ( ZCTSNET_14 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[6][4] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_251 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][4][5] ( .D ( \u_shift_reg/N221 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_128 ) , 
    .Q ( \u_shift_reg/lb3_q[6][4] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_252 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][4][4] ( .D ( \u_shift_reg/N222 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_122 ) , 
    .Q ( \u_shift_reg/lb3_q[6][4] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_253 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][4][3] ( .D ( \u_shift_reg/N223 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[6][4] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_254 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][4][2] ( .D ( \u_shift_reg/N224 ) , 
    .CK ( ZCTSNET_14 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[6][4] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_255 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][4][1] ( .D ( \u_shift_reg/N225 ) , 
    .CK ( ZCTSNET_14 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[6][4] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_256 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][4][0] ( .D ( \u_shift_reg/N226 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_122 ) , 
    .Q ( \u_shift_reg/lb3_q[6][4] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_257 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][3][6] ( .D ( \u_shift_reg/N227 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_96 ) , 
    .Q ( \u_shift_reg/lb3_q[6][3] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_258 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][3][5] ( .D ( \u_shift_reg/N228 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_90 ) , 
    .Q ( \u_shift_reg/lb3_q[6][3] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_259 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][3][4] ( .D ( \u_shift_reg/N229 ) , 
    .CK ( ZCTSNET_26 ) , .RN ( HFSNET_102 ) , 
    .Q ( \u_shift_reg/lb3_q[6][3] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_260 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][3][3] ( .D ( \u_shift_reg/N230 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[6][3] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_261 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][3][2] ( .D ( \u_shift_reg/N231 ) , 
    .CK ( ZCTSNET_26 ) , .RN ( HFSNET_102 ) , 
    .Q ( \u_shift_reg/lb3_q[6][3] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_262 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][3][1] ( .D ( \u_shift_reg/N232 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_103 ) , 
    .Q ( \u_shift_reg/lb3_q[6][3] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_263 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][3][0] ( .D ( \u_shift_reg/N233 ) , 
    .CK ( ZCTSNET_14 ) , .RN ( HFSNET_103 ) , 
    .Q ( \u_shift_reg/lb3_q[6][3] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_264 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][2][6] ( .D ( \u_shift_reg/N234 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_96 ) , 
    .Q ( \u_shift_reg/lb3_q[6][2] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_265 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][2][5] ( .D ( \u_shift_reg/N235 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_90 ) , 
    .Q ( \u_shift_reg/lb3_q[6][2] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_266 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][2][4] ( .D ( \u_shift_reg/N236 ) , 
    .CK ( ZCTSNET_25 ) , .RN ( HFSNET_94 ) , 
    .Q ( \u_shift_reg/lb3_q[6][2] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_267 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][2][3] ( .D ( \u_shift_reg/N237 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_95 ) , 
    .Q ( \u_shift_reg/lb3_q[6][2] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_268 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][2][2] ( .D ( \u_shift_reg/N238 ) , 
    .CK ( ZCTSNET_24 ) , .RN ( HFSNET_97 ) , 
    .Q ( \u_shift_reg/lb3_q[6][2] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_269 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][2][1] ( .D ( \u_shift_reg/N239 ) , 
    .CK ( ZCTSNET_21 ) , .RN ( HFSNET_101 ) , 
    .Q ( \u_shift_reg/lb3_q[6][2] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_270 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][2][0] ( .D ( \u_shift_reg/N240 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_103 ) , 
    .Q ( \u_shift_reg/lb3_q[6][2] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_271 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][1][6] ( .D ( \u_shift_reg/N241 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_96 ) , 
    .Q ( \u_shift_reg/lb3_q[6][1] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_272 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][1][5] ( .D ( \u_shift_reg/N242 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_91 ) , 
    .Q ( \u_shift_reg/lb3_q[6][1] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_273 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][1][4] ( .D ( \u_shift_reg/N243 ) , 
    .CK ( ZCTSNET_25 ) , .RN ( HFSNET_94 ) , 
    .Q ( \u_shift_reg/lb3_q[6][1] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_274 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][1][3] ( .D ( \u_shift_reg/N244 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_95 ) , 
    .Q ( \u_shift_reg/lb3_q[6][1] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_275 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][1][2] ( .D ( \u_shift_reg/N245 ) , 
    .CK ( ZCTSNET_24 ) , .RN ( HFSNET_97 ) , 
    .Q ( \u_shift_reg/lb3_q[6][1] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_276 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][1][1] ( .D ( \u_shift_reg/N246 ) , 
    .CK ( ZCTSNET_21 ) , .RN ( HFSNET_101 ) , 
    .Q ( \u_shift_reg/lb3_q[6][1] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_277 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][1][0] ( .D ( \u_shift_reg/N247 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[6][1] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_278 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][0][6] ( .D ( \u_shift_reg/N248 ) , 
    .CK ( ZCTSNET_19 ) , .RN ( HFSNET_96 ) , 
    .Q ( \u_shift_reg/lb3_q[6][0] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_279 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][0][5] ( .D ( \u_shift_reg/N249 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_90 ) , 
    .Q ( \u_shift_reg/lb3_q[6][0] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_280 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][0][4] ( .D ( \u_shift_reg/N250 ) , 
    .CK ( ZCTSNET_25 ) , .RN ( HFSNET_94 ) , 
    .Q ( \u_shift_reg/lb3_q[6][0] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_281 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][0][3] ( .D ( \u_shift_reg/N251 ) , 
    .CK ( ZCTSNET_19 ) , .RN ( HFSNET_95 ) , 
    .Q ( \u_shift_reg/lb3_q[6][0] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_282 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][0][2] ( .D ( \u_shift_reg/N252 ) , 
    .CK ( ZCTSNET_24 ) , .RN ( HFSNET_97 ) , 
    .Q ( \u_shift_reg/lb3_q[6][0] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_283 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][0][1] ( .D ( \u_shift_reg/N253 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_100 ) , 
    .Q ( \u_shift_reg/lb3_q[6][0] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_284 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[6][0][0] ( .D ( \u_shift_reg/N254 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_100 ) , 
    .Q ( \u_shift_reg/lb3_q[6][0] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_285 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][4][6] ( .D ( \u_shift_reg/N255 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[5][4] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_286 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][4][5] ( .D ( \u_shift_reg/N256 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_123 ) , 
    .Q ( \u_shift_reg/lb3_q[5][4] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_287 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][4][4] ( .D ( \u_shift_reg/N257 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_120 ) , 
    .Q ( \u_shift_reg/lb3_q[5][4] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_288 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][4][3] ( .D ( \u_shift_reg/N258 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[5][4] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_289 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][4][2] ( .D ( \u_shift_reg/N259 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_122 ) , 
    .Q ( \u_shift_reg/lb3_q[5][4] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_290 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][4][1] ( .D ( \u_shift_reg/N260 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_120 ) , 
    .Q ( \u_shift_reg/lb3_q[5][4] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_291 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][4][0] ( .D ( \u_shift_reg/N261 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_120 ) , 
    .Q ( \u_shift_reg/lb3_q[5][4] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_292 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][3][6] ( .D ( \u_shift_reg/N262 ) , 
    .CK ( ZCTSNET_21 ) , .RN ( HFSNET_101 ) , 
    .Q ( \u_shift_reg/lb3_q[5][3] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_293 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][3][5] ( .D ( \u_shift_reg/N263 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_93 ) , 
    .Q ( \u_shift_reg/lb3_q[5][3] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_294 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][3][4] ( .D ( \u_shift_reg/N264 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_100 ) , 
    .Q ( \u_shift_reg/lb3_q[5][3] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_295 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][3][3] ( .D ( \u_shift_reg/N265 ) , 
    .CK ( ZCTSNET_21 ) , .RN ( HFSNET_101 ) , 
    .Q ( \u_shift_reg/lb3_q[5][3] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_296 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][3][2] ( .D ( \u_shift_reg/N266 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_100 ) , 
    .Q ( \u_shift_reg/lb3_q[5][3] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_297 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][3][1] ( .D ( \u_shift_reg/N267 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_120 ) , 
    .Q ( \u_shift_reg/lb3_q[5][3] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_298 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][3][0] ( .D ( \u_shift_reg/N268 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_120 ) , 
    .Q ( \u_shift_reg/lb3_q[5][3] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_299 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][2][6] ( .D ( \u_shift_reg/N269 ) , 
    .CK ( ZCTSNET_21 ) , .RN ( HFSNET_101 ) , 
    .Q ( \u_shift_reg/lb3_q[5][2] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_300 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][2][5] ( .D ( \u_shift_reg/N270 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_93 ) , 
    .Q ( \u_shift_reg/lb3_q[5][2] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_301 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][2][4] ( .D ( \u_shift_reg/N271 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[5][2] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_302 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][2][3] ( .D ( \u_shift_reg/N272 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[5][2] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_303 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][2][2] ( .D ( \u_shift_reg/N273 ) , 
    .CK ( ZCTSNET_22 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[5][2] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_304 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][2][1] ( .D ( \u_shift_reg/N274 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[5][2] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_305 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][2][0] ( .D ( \u_shift_reg/N275 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[5][2] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_306 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][1][6] ( .D ( \u_shift_reg/N276 ) , 
    .CK ( ZCTSNET_21 ) , .RN ( HFSNET_101 ) , 
    .Q ( \u_shift_reg/lb3_q[5][1] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_307 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][1][5] ( .D ( \u_shift_reg/N277 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_93 ) , 
    .Q ( \u_shift_reg/lb3_q[5][1] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_308 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][1][4] ( .D ( \u_shift_reg/N278 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_100 ) , 
    .Q ( \u_shift_reg/lb3_q[5][1] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_309 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][1][3] ( .D ( \u_shift_reg/N279 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[5][1] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_310 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][1][2] ( .D ( \u_shift_reg/N280 ) , 
    .CK ( ZCTSNET_22 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[5][1] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_311 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][1][1] ( .D ( \u_shift_reg/N281 ) , 
    .CK ( ZCTSNET_14 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[5][1] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_312 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][1][0] ( .D ( \u_shift_reg/N282 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[5][1] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_313 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][0][6] ( .D ( \u_shift_reg/N283 ) , 
    .CK ( ZCTSNET_22 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[5][0] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_314 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][0][5] ( .D ( \u_shift_reg/N285 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_93 ) , 
    .Q ( \u_shift_reg/lb3_q[5][0] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_315 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][0][4] ( .D ( \u_shift_reg/N286 ) , 
    .CK ( ZCTSNET_22 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[5][0] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_316 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][0][3] ( .D ( \u_shift_reg/N287 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[5][0] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_317 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][0][2] ( .D ( \u_shift_reg/N288 ) , 
    .CK ( ZCTSNET_22 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[5][0] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_318 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][0][1] ( .D ( \u_shift_reg/N289 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[5][0] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_319 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[5][0][0] ( .D ( \u_shift_reg/N290 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[5][0] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_320 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][4][6] ( .D ( \u_shift_reg/N291 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[4][4] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_321 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][4][5] ( .D ( \u_shift_reg/N292 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_128 ) , 
    .Q ( \u_shift_reg/lb3_q[4][4] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_322 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][4][4] ( .D ( \u_shift_reg/N293 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_120 ) , 
    .Q ( \u_shift_reg/lb3_q[4][4] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_323 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][4][3] ( .D ( \u_shift_reg/N294 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_123 ) , 
    .Q ( \u_shift_reg/lb3_q[4][4] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_324 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][4][2] ( .D ( \u_shift_reg/N295 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_122 ) , 
    .Q ( \u_shift_reg/lb3_q[4][4] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_325 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][4][1] ( .D ( \u_shift_reg/N296 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_120 ) , 
    .Q ( \u_shift_reg/lb3_q[4][4] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_326 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][4][0] ( .D ( \u_shift_reg/N297 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_120 ) , 
    .Q ( \u_shift_reg/lb3_q[4][4] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_327 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][3][6] ( .D ( \u_shift_reg/N298 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[4][3] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_328 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][3][5] ( .D ( \u_shift_reg/N299 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[4][3] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_329 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][3][4] ( .D ( \u_shift_reg/N300 ) , 
    .CK ( ZCTSNET_23 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[4][3] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_330 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][3][3] ( .D ( \u_shift_reg/N301 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[4][3] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_331 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][3][2] ( .D ( \u_shift_reg/N302 ) , 
    .CK ( ZCTSNET_23 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[4][3] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_332 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][3][1] ( .D ( \u_shift_reg/N303 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[4][3] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_333 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][3][0] ( .D ( \u_shift_reg/N304 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[4][3] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_334 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][2][6] ( .D ( \u_shift_reg/N305 ) , 
    .CK ( ZCTSNET_26 ) , .RN ( HFSNET_102 ) , 
    .Q ( \u_shift_reg/lb3_q[4][2] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_335 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][2][5] ( .D ( \u_shift_reg/N306 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_90 ) , 
    .Q ( \u_shift_reg/lb3_q[4][2] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_336 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][2][4] ( .D ( \u_shift_reg/N307 ) , 
    .CK ( ZCTSNET_23 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[4][2] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_337 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][2][3] ( .D ( \u_shift_reg/N308 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[4][2] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_338 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][2][2] ( .D ( \u_shift_reg/N309 ) , 
    .CK ( ZCTSNET_23 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[4][2] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_339 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][2][1] ( .D ( \u_shift_reg/N310 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[4][2] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_340 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][2][0] ( .D ( \u_shift_reg/N311 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[4][2] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_341 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][1][6] ( .D ( \u_shift_reg/N312 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_102 ) , 
    .Q ( \u_shift_reg/lb3_q[4][1] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_342 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][1][5] ( .D ( \u_shift_reg/N313 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_91 ) , 
    .Q ( \u_shift_reg/lb3_q[4][1] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_343 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][1][4] ( .D ( \u_shift_reg/N314 ) , 
    .CK ( ZCTSNET_25 ) , .RN ( HFSNET_94 ) , 
    .Q ( \u_shift_reg/lb3_q[4][1] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_344 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][1][3] ( .D ( \u_shift_reg/N315 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_95 ) , 
    .Q ( \u_shift_reg/lb3_q[4][1] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_345 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][1][2] ( .D ( \u_shift_reg/N316 ) , 
    .CK ( ZCTSNET_25 ) , .RN ( HFSNET_94 ) , 
    .Q ( \u_shift_reg/lb3_q[4][1] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_346 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][1][1] ( .D ( \u_shift_reg/N317 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[4][1] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_347 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][1][0] ( .D ( \u_shift_reg/N318 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_100 ) , 
    .Q ( \u_shift_reg/lb3_q[4][1] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_348 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][0][6] ( .D ( \u_shift_reg/N319 ) , 
    .CK ( ZCTSNET_19 ) , .RN ( HFSNET_97 ) , 
    .Q ( \u_shift_reg/lb3_q[4][0] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_349 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][0][5] ( .D ( \u_shift_reg/N320 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_91 ) , 
    .Q ( \u_shift_reg/lb3_q[4][0] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_350 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][0][4] ( .D ( \u_shift_reg/N321 ) , 
    .CK ( ZCTSNET_25 ) , .RN ( HFSNET_94 ) , 
    .Q ( \u_shift_reg/lb3_q[4][0] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_351 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][0][3] ( .D ( \u_shift_reg/N322 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_95 ) , 
    .Q ( \u_shift_reg/lb3_q[4][0] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_352 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][0][2] ( .D ( \u_shift_reg/N323 ) , 
    .CK ( ZCTSNET_25 ) , .RN ( HFSNET_94 ) , 
    .Q ( \u_shift_reg/lb3_q[4][0] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_353 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][0][1] ( .D ( \u_shift_reg/N324 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_100 ) , 
    .Q ( \u_shift_reg/lb3_q[4][0] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_354 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[4][0][0] ( .D ( \u_shift_reg/N325 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_100 ) , 
    .Q ( \u_shift_reg/lb3_q[4][0] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_355 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[11] ( .D ( \u_folded_mac/N17 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_105 ) , 
    .Q ( acc_q[11] ) , .QN ( SYNOPSYS_UNCONNECTED_356 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[10] ( .D ( \u_folded_mac/N18 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_105 ) , 
    .Q ( acc_q[10] ) , .QN ( SYNOPSYS_UNCONNECTED_357 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[9] ( .D ( \u_folded_mac/N19 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_105 ) , 
    .Q ( acc_q[9] ) , .QN ( SYNOPSYS_UNCONNECTED_358 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[8] ( .D ( \u_folded_mac/N20 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_105 ) , 
    .Q ( acc_q[8] ) , .QN ( SYNOPSYS_UNCONNECTED_359 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[7] ( .D ( \u_folded_mac/N21 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_105 ) , 
    .Q ( acc_q[7] ) , .QN ( SYNOPSYS_UNCONNECTED_360 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[6] ( .D ( \u_folded_mac/N22 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_105 ) , 
    .Q ( acc_q[6] ) , .QN ( SYNOPSYS_UNCONNECTED_361 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[5] ( .D ( \u_folded_mac/N23 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , 
    .RN ( copt_net_1880 ) , .Q ( acc_q[5] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_362 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[4] ( .D ( \u_folded_mac/N24 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_105 ) , 
    .Q ( acc_q[4] ) , .QN ( SYNOPSYS_UNCONNECTED_363 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[3] ( .D ( \u_folded_mac/N25 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , 
    .RN ( copt_net_1880 ) , .Q ( acc_q[3] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_364 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[2] ( .D ( \u_folded_mac/N26 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , 
    .RN ( copt_net_1880 ) , .Q ( acc_q[2] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_365 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[1] ( .D ( \u_folded_mac/N27 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , 
    .RN ( copt_net_1880 ) , .Q ( acc_q[1] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_366 ) ) ;
DFFR_X1 \u_folded_mac/acc_q_reg[0] ( .D ( \u_folded_mac/N28 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/acc_q_reg ) , .RN ( HFSNET_105 ) , 
    .Q ( acc_q[0] ) , .QN ( SYNOPSYS_UNCONNECTED_367 ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[15][6] ( .D ( HFSNET_35 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_31 ) , 
    .SN ( HFSNET_124 ) , .Q ( SYNOPSYS_UNCONNECTED_368 ) , 
    .QN ( \u_folded_mac/trk3_q[15] [6] ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][4][5] ( .D ( \u_shift_reg/N327 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_128 ) , 
    .Q ( \u_shift_reg/lb3_q[3][4] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_369 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][4][4] ( .D ( \u_shift_reg/N328 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_120 ) , 
    .Q ( \u_shift_reg/lb3_q[3][4] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_370 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][4][3] ( .D ( \u_shift_reg/N329 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_123 ) , 
    .Q ( \u_shift_reg/lb3_q[3][4] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_371 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][4][2] ( .D ( \u_shift_reg/N330 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_122 ) , 
    .Q ( \u_shift_reg/lb3_q[3][4] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_372 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][4][1] ( .D ( \u_shift_reg/N331 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_120 ) , 
    .Q ( \u_shift_reg/lb3_q[3][4] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_373 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][4][0] ( .D ( copt_net_1916 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_122 ) , 
    .Q ( \u_shift_reg/lb3_q[3][4] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_374 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][3][6] ( .D ( \u_shift_reg/N333 ) , 
    .CK ( ZCTSNET_22 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[3][3] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_375 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][3][5] ( .D ( \u_shift_reg/N334 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_93 ) , 
    .Q ( \u_shift_reg/lb3_q[3][3] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_376 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][3][4] ( .D ( \u_shift_reg/N335 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_100 ) , 
    .Q ( \u_shift_reg/lb3_q[3][3] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_377 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][3][3] ( .D ( \u_shift_reg/N336 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_101 ) , 
    .Q ( \u_shift_reg/lb3_q[3][3] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_378 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][3][2] ( .D ( \u_shift_reg/N337 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_100 ) , 
    .Q ( \u_shift_reg/lb3_q[3][3] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_379 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][3][1] ( .D ( \u_shift_reg/N338 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[3][3] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_380 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][3][0] ( .D ( \u_shift_reg/N339 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[3][3] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_381 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][2][6] ( .D ( \u_shift_reg/N340 ) , 
    .CK ( ZCTSNET_22 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[3][2] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_382 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][2][5] ( .D ( \u_shift_reg/N341 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_93 ) , 
    .Q ( \u_shift_reg/lb3_q[3][2] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_383 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][2][4] ( .D ( \u_shift_reg/N342 ) , 
    .CK ( ZCTSNET_23 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[3][2] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_384 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][2][3] ( .D ( \u_shift_reg/N343 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_101 ) , 
    .Q ( \u_shift_reg/lb3_q[3][2] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_385 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][2][2] ( .D ( \u_shift_reg/N344 ) , 
    .CK ( ZCTSNET_23 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[3][2] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_386 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][2][1] ( .D ( \u_shift_reg/N345 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[3][2] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_387 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][2][0] ( .D ( \u_shift_reg/N346 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[3][2] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_388 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][1][6] ( .D ( \u_shift_reg/N347 ) , 
    .CK ( ZCTSNET_26 ) , .RN ( HFSNET_102 ) , 
    .Q ( \u_shift_reg/lb3_q[3][1] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_389 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][1][5] ( .D ( \u_shift_reg/N348 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_90 ) , 
    .Q ( \u_shift_reg/lb3_q[3][1] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_390 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][1][4] ( .D ( \u_shift_reg/N349 ) , 
    .CK ( ZCTSNET_23 ) , .RN ( HFSNET_94 ) , 
    .Q ( \u_shift_reg/lb3_q[3][1] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_391 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][1][3] ( .D ( \u_shift_reg/N350 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_96 ) , 
    .Q ( \u_shift_reg/lb3_q[3][1] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_392 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][1][2] ( .D ( \u_shift_reg/N351 ) , 
    .CK ( ZCTSNET_23 ) , .RN ( HFSNET_94 ) , 
    .Q ( \u_shift_reg/lb3_q[3][1] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_393 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][1][1] ( .D ( \u_shift_reg/N352 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[3][1] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_394 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][1][0] ( .D ( \u_shift_reg/N353 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[3][1] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_395 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][0][6] ( .D ( \u_shift_reg/N354 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_102 ) , 
    .Q ( \u_shift_reg/lb3_q[3][0] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_396 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][0][5] ( .D ( \u_shift_reg/N355 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_90 ) , 
    .Q ( \u_shift_reg/lb3_q[3][0] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_397 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][0][4] ( .D ( \u_shift_reg/N356 ) , 
    .CK ( ZCTSNET_25 ) , .RN ( HFSNET_94 ) , 
    .Q ( \u_shift_reg/lb3_q[3][0] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_398 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][0][3] ( .D ( \u_shift_reg/N357 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_95 ) , 
    .Q ( \u_shift_reg/lb3_q[3][0] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_399 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][0][2] ( .D ( \u_shift_reg/N358 ) , 
    .CK ( ZCTSNET_25 ) , .RN ( HFSNET_94 ) , 
    .Q ( \u_shift_reg/lb3_q[3][0] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_400 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][0][1] ( .D ( \u_shift_reg/N359 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[3][0] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_401 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[3][0][0] ( .D ( \u_shift_reg/N360 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[3][0] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_402 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][4][6] ( .D ( \u_shift_reg/N361 ) , 
    .CK ( ZCTSNET_14 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[2][4] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_403 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][4][5] ( .D ( \u_shift_reg/N362 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_128 ) , 
    .Q ( \u_shift_reg/lb3_q[2][4] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_404 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][4][4] ( .D ( \u_shift_reg/N363 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_122 ) , 
    .Q ( \u_shift_reg/lb3_q[2][4] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_405 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][4][3] ( .D ( \u_shift_reg/N364 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[2][4] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_406 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][4][2] ( .D ( copt_net_1919 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[2][4] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_407 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][4][1] ( .D ( \u_shift_reg/N366 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_122 ) , 
    .Q ( \u_shift_reg/lb3_q[2][4] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_408 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][4][0] ( .D ( \u_shift_reg/N367 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_122 ) , 
    .Q ( \u_shift_reg/lb3_q[2][4] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_409 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][3][6] ( .D ( \u_shift_reg/N368 ) , 
    .CK ( ZCTSNET_26 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[2][3] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_410 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][3][5] ( .D ( \u_shift_reg/N369 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[2][3] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_411 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][3][4] ( .D ( \u_shift_reg/N370 ) , 
    .CK ( ZCTSNET_22 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[2][3] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_412 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][3][3] ( .D ( \u_shift_reg/N371 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[2][3] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_413 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][3][2] ( .D ( \u_shift_reg/N372 ) , 
    .CK ( ZCTSNET_22 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[2][3] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_414 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][3][1] ( .D ( \u_shift_reg/N373 ) , 
    .CK ( ZCTSNET_14 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[2][3] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_415 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][3][0] ( .D ( \u_shift_reg/N374 ) , 
    .CK ( ZCTSNET_14 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[2][3] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_416 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][2][6] ( .D ( \u_shift_reg/N375 ) , 
    .CK ( ZCTSNET_26 ) , .RN ( HFSNET_102 ) , 
    .Q ( \u_shift_reg/lb3_q[2][2] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_417 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][2][5] ( .D ( \u_shift_reg/N376 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_92 ) , 
    .Q ( \u_shift_reg/lb3_q[2][2] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_418 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][2][4] ( .D ( \u_shift_reg/N377 ) , 
    .CK ( ZCTSNET_26 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[2][2] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_419 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][2][3] ( .D ( \u_shift_reg/N378 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[2][2] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_420 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][2][2] ( .D ( \u_shift_reg/N379 ) , 
    .CK ( ZCTSNET_26 ) , .RN ( HFSNET_102 ) , 
    .Q ( \u_shift_reg/lb3_q[2][2] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_421 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][2][1] ( .D ( \u_shift_reg/N380 ) , 
    .CK ( ZCTSNET_14 ) , .RN ( HFSNET_103 ) , 
    .Q ( \u_shift_reg/lb3_q[2][2] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_422 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][2][0] ( .D ( \u_shift_reg/N381 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_103 ) , 
    .Q ( \u_shift_reg/lb3_q[2][2] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_423 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][1][6] ( .D ( \u_shift_reg/N382 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_102 ) , 
    .Q ( \u_shift_reg/lb3_q[2][1] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_424 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][1][5] ( .D ( \u_shift_reg/N383 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_90 ) , 
    .Q ( \u_shift_reg/lb3_q[2][1] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_425 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][1][4] ( .D ( \u_shift_reg/N385 ) , 
    .CK ( ZCTSNET_23 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[2][1] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_426 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][1][3] ( .D ( \u_shift_reg/N386 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[2][1] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_427 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][1][2] ( .D ( \u_shift_reg/N387 ) , 
    .CK ( ZCTSNET_26 ) , .RN ( HFSNET_102 ) , 
    .Q ( \u_shift_reg/lb3_q[2][1] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_428 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][1][1] ( .D ( \u_shift_reg/N388 ) , 
    .CK ( ZCTSNET_21 ) , .RN ( HFSNET_103 ) , 
    .Q ( \u_shift_reg/lb3_q[2][1] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_429 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][1][0] ( .D ( \u_shift_reg/N389 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[2][1] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_430 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][0][6] ( .D ( \u_shift_reg/N390 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_96 ) , 
    .Q ( \u_shift_reg/lb3_q[2][0] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_431 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][0][5] ( .D ( \u_shift_reg/N391 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_90 ) , 
    .Q ( \u_shift_reg/lb3_q[2][0] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_432 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][0][4] ( .D ( \u_shift_reg/N392 ) , 
    .CK ( ZCTSNET_25 ) , .RN ( HFSNET_94 ) , 
    .Q ( \u_shift_reg/lb3_q[2][0] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_433 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][0][3] ( .D ( \u_shift_reg/N393 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_95 ) , 
    .Q ( \u_shift_reg/lb3_q[2][0] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_434 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][0][2] ( .D ( \u_shift_reg/N394 ) , 
    .CK ( ZCTSNET_24 ) , .RN ( HFSNET_97 ) , 
    .Q ( \u_shift_reg/lb3_q[2][0] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_435 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][0][1] ( .D ( \u_shift_reg/N395 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[2][0] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_436 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[2][0][0] ( .D ( \u_shift_reg/N396 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[2][0] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_437 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][4][6] ( .D ( \u_shift_reg/N397 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[1][4] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_438 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][4][5] ( .D ( \u_shift_reg/N398 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_123 ) , 
    .Q ( \u_shift_reg/lb3_q[1][4] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_439 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][4][4] ( .D ( \u_shift_reg/N399 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_120 ) , 
    .Q ( \u_shift_reg/lb3_q[1][4] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_440 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][4][3] ( .D ( \u_shift_reg/N400 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[1][4] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_441 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][4][2] ( .D ( \u_shift_reg/N401 ) , 
    .CK ( ZCTSNET_14 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[1][4] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_442 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][4][1] ( .D ( \u_shift_reg/N402 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_118 ) , 
    .Q ( \u_shift_reg/lb3_q[1][4] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_443 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][4][0] ( .D ( \u_shift_reg/N403 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_120 ) , 
    .Q ( \u_shift_reg/lb3_q[1][4] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_444 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][3][6] ( .D ( \u_shift_reg/N404 ) , 
    .CK ( ZCTSNET_21 ) , .RN ( HFSNET_101 ) , 
    .Q ( \u_shift_reg/lb3_q[1][3] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_445 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][3][5] ( .D ( \u_shift_reg/N405 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[1][3] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_446 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][3][4] ( .D ( \u_shift_reg/N406 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_100 ) , 
    .Q ( \u_shift_reg/lb3_q[1][3] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_447 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][3][3] ( .D ( \u_shift_reg/N407 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_101 ) , 
    .Q ( \u_shift_reg/lb3_q[1][3] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_448 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][3][2] ( .D ( \u_shift_reg/N408 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_100 ) , 
    .Q ( \u_shift_reg/lb3_q[1][3] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_449 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][3][1] ( .D ( \u_shift_reg/N409 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_120 ) , 
    .Q ( \u_shift_reg/lb3_q[1][3] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_450 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][3][0] ( .D ( \u_shift_reg/N410 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[1][3] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_451 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][2][6] ( .D ( \u_shift_reg/N411 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[1][2] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_452 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][2][5] ( .D ( \u_shift_reg/N412 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_93 ) , 
    .Q ( \u_shift_reg/lb3_q[1][2] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_453 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][2][4] ( .D ( \u_shift_reg/N413 ) , 
    .CK ( ZCTSNET_23 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[1][2] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_454 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][2][3] ( .D ( \u_shift_reg/N414 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[1][2] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_455 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][2][2] ( .D ( \u_shift_reg/N415 ) , 
    .CK ( ZCTSNET_23 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[1][2] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_456 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][2][1] ( .D ( \u_shift_reg/N416 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[1][2] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_457 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][2][0] ( .D ( \u_shift_reg/N417 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[1][2] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_458 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][1][6] ( .D ( \u_shift_reg/N418 ) , 
    .CK ( ZCTSNET_26 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[1][1] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_459 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][1][5] ( .D ( \u_shift_reg/N419 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_93 ) , 
    .Q ( \u_shift_reg/lb3_q[1][1] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_460 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][1][4] ( .D ( \u_shift_reg/N420 ) , 
    .CK ( ZCTSNET_23 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[1][1] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_461 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][1][3] ( .D ( \u_shift_reg/N421 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[1][1] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_462 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][1][2] ( .D ( \u_shift_reg/N422 ) , 
    .CK ( ZCTSNET_23 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[1][1] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_463 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][1][1] ( .D ( \u_shift_reg/N423 ) , 
    .CK ( ZCTSNET_28 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[1][1] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_464 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][1][0] ( .D ( \u_shift_reg/N424 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[1][1] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_465 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][0][6] ( .D ( \u_shift_reg/N425 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[1][0] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_466 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][0][5] ( .D ( \u_shift_reg/N426 ) , 
    .CK ( ZCTSNET_16 ) , .RN ( HFSNET_93 ) , 
    .Q ( \u_shift_reg/lb3_q[1][0] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_467 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][0][4] ( .D ( \u_shift_reg/N427 ) , 
    .CK ( ZCTSNET_23 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[1][0] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_468 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][0][3] ( .D ( \u_shift_reg/N428 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[1][0] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_469 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][0][2] ( .D ( \u_shift_reg/N429 ) , 
    .CK ( ZCTSNET_22 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[1][0] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_470 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][0][1] ( .D ( \u_shift_reg/N430 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[1][0] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_471 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[1][0][0] ( .D ( \u_shift_reg/N431 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[1][0] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_472 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][4][6] ( .D ( \u_shift_reg/N432 ) , 
    .CK ( ZCTSNET_14 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[0][4] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_473 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][4][5] ( .D ( \u_shift_reg/N433 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_128 ) , 
    .Q ( \u_shift_reg/lb3_q[0][4] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_474 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][4][4] ( .D ( \u_shift_reg/N434 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_120 ) , 
    .Q ( \u_shift_reg/lb3_q[0][4] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_475 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][4][3] ( .D ( \u_shift_reg/N435 ) , 
    .CK ( ZCTSNET_15 ) , .RN ( HFSNET_121 ) , 
    .Q ( \u_shift_reg/lb3_q[0][4] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_476 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][4][2] ( .D ( \u_shift_reg/N436 ) , 
    .CK ( ZCTSNET_12 ) , .RN ( HFSNET_122 ) , 
    .Q ( \u_shift_reg/lb3_q[0][4] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_477 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][4][1] ( .D ( \u_shift_reg/N437 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_120 ) , 
    .Q ( \u_shift_reg/lb3_q[0][4] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_478 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][4][0] ( .D ( \u_shift_reg/N438 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_120 ) , 
    .Q ( \u_shift_reg/lb3_q[0][4] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_479 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][3][6] ( .D ( \u_shift_reg/N439 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[0][3] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_480 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][3][5] ( .D ( \u_shift_reg/N440 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[0][3] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_481 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][3][4] ( .D ( \u_shift_reg/N441 ) , 
    .CK ( ZCTSNET_23 ) , .RN ( HFSNET_99 ) , 
    .Q ( \u_shift_reg/lb3_q[0][3] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_482 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][3][3] ( .D ( \u_shift_reg/N442 ) , 
    .CK ( ZCTSNET_18 ) , .RN ( HFSNET_89 ) , 
    .Q ( \u_shift_reg/lb3_q[0][3] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_483 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][3][2] ( .D ( \u_shift_reg/N443 ) , 
    .CK ( ZCTSNET_22 ) , .RN ( HFSNET_88 ) , 
    .Q ( \u_shift_reg/lb3_q[0][3] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_484 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][3][1] ( .D ( \u_shift_reg/N444 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[0][3] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_485 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][3][0] ( .D ( \u_shift_reg/N445 ) , 
    .CK ( ZCTSNET_13 ) , .RN ( HFSNET_119 ) , 
    .Q ( \u_shift_reg/lb3_q[0][3] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_486 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][2][6] ( .D ( \u_shift_reg/N446 ) , 
    .CK ( ZCTSNET_26 ) , .RN ( HFSNET_102 ) , 
    .Q ( \u_shift_reg/lb3_q[0][2] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_487 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][2][5] ( .D ( \u_shift_reg/N447 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_90 ) , 
    .Q ( \u_shift_reg/lb3_q[0][2] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_488 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][2][4] ( .D ( \u_shift_reg/N448 ) , 
    .CK ( ZCTSNET_25 ) , .RN ( HFSNET_94 ) , 
    .Q ( \u_shift_reg/lb3_q[0][2] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_489 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][2][3] ( .D ( \u_shift_reg/N449 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_96 ) , 
    .Q ( \u_shift_reg/lb3_q[0][2] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_490 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][2][2] ( .D ( \u_shift_reg/N450 ) , 
    .CK ( ZCTSNET_26 ) , .RN ( HFSNET_102 ) , 
    .Q ( \u_shift_reg/lb3_q[0][2] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_491 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][2][1] ( .D ( \u_shift_reg/N451 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[0][2] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_492 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][2][0] ( .D ( \u_shift_reg/N452 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[0][2] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_493 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][1][6] ( .D ( \u_shift_reg/N453 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_96 ) , 
    .Q ( \u_shift_reg/lb3_q[0][1] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_494 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][1][5] ( .D ( \u_shift_reg/N454 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_90 ) , 
    .Q ( \u_shift_reg/lb3_q[0][1] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_495 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][1][4] ( .D ( \u_shift_reg/N455 ) , 
    .CK ( ZCTSNET_24 ) , .RN ( HFSNET_97 ) , 
    .Q ( \u_shift_reg/lb3_q[0][1] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_496 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][1][3] ( .D ( \u_shift_reg/N456 ) , 
    .CK ( ZCTSNET_20 ) , .RN ( HFSNET_95 ) , 
    .Q ( \u_shift_reg/lb3_q[0][1] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_497 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][1][2] ( .D ( \u_shift_reg/N457 ) , 
    .CK ( ZCTSNET_26 ) , .RN ( HFSNET_102 ) , 
    .Q ( \u_shift_reg/lb3_q[0][1] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_498 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][1][1] ( .D ( \u_shift_reg/N458 ) , 
    .CK ( ZCTSNET_14 ) , .RN ( HFSNET_103 ) , 
    .Q ( \u_shift_reg/lb3_q[0][1] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_499 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][1][0] ( .D ( \u_shift_reg/N459 ) , 
    .CK ( ZCTSNET_27 ) , .RN ( HFSNET_98 ) , 
    .Q ( \u_shift_reg/lb3_q[0][1] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_500 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][0][6] ( .D ( \u_shift_reg/N460 ) , 
    .CK ( ZCTSNET_19 ) , .RN ( HFSNET_96 ) , 
    .Q ( \u_shift_reg/lb3_q[0][0] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_501 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][0][5] ( .D ( \u_shift_reg/N461 ) , 
    .CK ( ZCTSNET_17 ) , .RN ( HFSNET_95 ) , 
    .Q ( \u_shift_reg/lb3_q[0][0] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_502 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][0][4] ( .D ( \u_shift_reg/N462 ) , 
    .CK ( ZCTSNET_24 ) , .RN ( HFSNET_97 ) , 
    .Q ( \u_shift_reg/lb3_q[0][0] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_503 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][0][3] ( .D ( \u_shift_reg/N463 ) , 
    .CK ( ZCTSNET_19 ) , .RN ( HFSNET_95 ) , 
    .Q ( \u_shift_reg/lb3_q[0][0] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_504 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][0][2] ( .D ( \u_shift_reg/N464 ) , 
    .CK ( ZCTSNET_24 ) , .RN ( HFSNET_97 ) , 
    .Q ( \u_shift_reg/lb3_q[0][0] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_505 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][0][1] ( .D ( \u_shift_reg/N465 ) , 
    .CK ( ZCTSNET_14 ) , .RN ( HFSNET_103 ) , 
    .Q ( \u_shift_reg/lb3_q[0][0] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_506 ) ) ;
DFFR_X1 \u_shift_reg/lb3_q_reg[0][0][0] ( .D ( \u_shift_reg/N466 ) , 
    .CK ( ZCTSNET_21 ) , .RN ( HFSNET_103 ) , 
    .Q ( \u_shift_reg/lb3_q[0][0] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_507 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20351 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16720 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16711 ) , .B1 ( phfnn_1828 ) , 
    .B2 ( phfnn_1837 ) , .ZN ( \DP_OP_397_376_58205_J1/N_45 ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[15][5] ( .D ( HFSNET_36 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_31 ) , 
    .SN ( HFSNET_124 ) , .Q ( SYNOPSYS_UNCONNECTED_508 ) , 
    .QN ( \u_folded_mac/trk3_q[15] [5] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[15][4] ( .D ( HFSNET_38 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_31 ) , 
    .SN ( HFSNET_124 ) , .Q ( SYNOPSYS_UNCONNECTED_509 ) , 
    .QN ( \u_folded_mac/trk3_q[15] [4] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[15][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_31 ) , 
    .SN ( HFSNET_129 ) , .Q ( SYNOPSYS_UNCONNECTED_510 ) , 
    .QN ( \u_folded_mac/trk3_q[15] [3] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[15][2] ( .D ( HFSNET_40 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_31 ) , 
    .SN ( HFSNET_124 ) , .Q ( SYNOPSYS_UNCONNECTED_511 ) , 
    .QN ( \u_folded_mac/trk3_q[15] [2] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[15][1] ( .D ( N2257 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_31 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_512 ) , 
    .QN ( \u_folded_mac/trk3_q[15] [1] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[15][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_31 ) , 
    .SN ( HFSNET_129 ) , .Q ( SYNOPSYS_UNCONNECTED_513 ) , 
    .QN ( \u_folded_mac/trk3_q[15] [0] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[14][6] ( .D ( HFSNET_35 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_30 ) , 
    .SN ( HFSNET_124 ) , .Q ( SYNOPSYS_UNCONNECTED_514 ) , 
    .QN ( \u_folded_mac/trk3_q[14] [6] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[14][5] ( .D ( HFSNET_36 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_30 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_515 ) , 
    .QN ( \u_folded_mac/trk3_q[14] [5] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[14][4] ( .D ( HFSNET_38 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_30 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_516 ) , 
    .QN ( \u_folded_mac/trk3_q[14] [4] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[14][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_30 ) , 
    .SN ( HFSNET_129 ) , .Q ( SYNOPSYS_UNCONNECTED_517 ) , 
    .QN ( \u_folded_mac/trk3_q[14] [3] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[14][2] ( .D ( HFSNET_40 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_30 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_518 ) , 
    .QN ( \u_folded_mac/trk3_q[14] [2] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[14][1] ( .D ( N2257 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_30 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_519 ) , 
    .QN ( \u_folded_mac/trk3_q[14] [1] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[14][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_30 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_520 ) , 
    .QN ( \u_folded_mac/trk3_q[14] [0] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[13][6] ( .D ( HFSNET_35 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_29 ) , 
    .SN ( HFSNET_128 ) , .Q ( SYNOPSYS_UNCONNECTED_521 ) , 
    .QN ( \u_folded_mac/trk3_q[13] [6] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[13][5] ( .D ( HFSNET_36 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_29 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_522 ) , 
    .QN ( \u_folded_mac/trk3_q[13] [5] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[13][4] ( .D ( HFSNET_38 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_29 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_523 ) , 
    .QN ( \u_folded_mac/trk3_q[13] [4] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[13][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_29 ) , 
    .SN ( HFSNET_127 ) , .Q ( SYNOPSYS_UNCONNECTED_524 ) , 
    .QN ( \u_folded_mac/trk3_q[13] [3] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[13][2] ( .D ( HFSNET_40 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_29 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_525 ) , 
    .QN ( \u_folded_mac/trk3_q[13] [2] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[13][1] ( .D ( N2257 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_29 ) , 
    .SN ( HFSNET_117 ) , .Q ( SYNOPSYS_UNCONNECTED_526 ) , 
    .QN ( \u_folded_mac/trk3_q[13] [1] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[13][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_29 ) , 
    .SN ( HFSNET_117 ) , .Q ( SYNOPSYS_UNCONNECTED_527 ) , 
    .QN ( \u_folded_mac/trk3_q[13] [0] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[12][6] ( .D ( HFSNET_35 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_28 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_528 ) , 
    .QN ( \u_folded_mac/trk3_q[12] [6] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[12][5] ( .D ( HFSNET_36 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_28 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_529 ) , 
    .QN ( \u_folded_mac/trk3_q[12] [5] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[12][4] ( .D ( HFSNET_38 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_28 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_530 ) , 
    .QN ( \u_folded_mac/trk3_q[12] [4] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[12][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_28 ) , 
    .SN ( HFSNET_129 ) , .Q ( SYNOPSYS_UNCONNECTED_531 ) , 
    .QN ( \u_folded_mac/trk3_q[12] [3] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[12][2] ( .D ( HFSNET_40 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_28 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_532 ) , 
    .QN ( \u_folded_mac/trk3_q[12] [2] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[12][1] ( .D ( N2257 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_28 ) , 
    .SN ( HFSNET_117 ) , .Q ( SYNOPSYS_UNCONNECTED_533 ) , 
    .QN ( \u_folded_mac/trk3_q[12] [1] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[12][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_28 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_534 ) , 
    .QN ( \u_folded_mac/trk3_q[12] [0] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[11][6] ( .D ( HFSNET_35 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_27 ) , 
    .SN ( HFSNET_127 ) , .Q ( SYNOPSYS_UNCONNECTED_535 ) , 
    .QN ( \u_folded_mac/trk3_q[11] [6] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[11][5] ( .D ( HFSNET_36 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_27 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_536 ) , 
    .QN ( \u_folded_mac/trk3_q[11] [5] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[11][4] ( .D ( HFSNET_38 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_27 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_537 ) , 
    .QN ( \u_folded_mac/trk3_q[11] [4] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[11][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_27 ) , 
    .SN ( HFSNET_127 ) , .Q ( SYNOPSYS_UNCONNECTED_538 ) , 
    .QN ( \u_folded_mac/trk3_q[11] [3] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[11][2] ( .D ( HFSNET_40 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_27 ) , 
    .SN ( HFSNET_127 ) , .Q ( SYNOPSYS_UNCONNECTED_539 ) , 
    .QN ( \u_folded_mac/trk3_q[11] [2] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[11][1] ( .D ( N2257 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_27 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_540 ) , 
    .QN ( \u_folded_mac/trk3_q[11] [1] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[11][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_27 ) , 
    .SN ( HFSNET_123 ) , .Q ( SYNOPSYS_UNCONNECTED_541 ) , 
    .QN ( \u_folded_mac/trk3_q[11] [0] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[10][6] ( .D ( HFSNET_35 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_26 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_542 ) , 
    .QN ( \u_folded_mac/trk3_q[10] [6] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[10][5] ( .D ( HFSNET_36 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_26 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_543 ) , 
    .QN ( \u_folded_mac/trk3_q[10] [5] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[10][4] ( .D ( HFSNET_38 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_26 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_544 ) , 
    .QN ( \u_folded_mac/trk3_q[10] [4] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[10][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_26 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_545 ) , 
    .QN ( \u_folded_mac/trk3_q[10] [3] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[10][2] ( .D ( HFSNET_40 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_26 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_546 ) , 
    .QN ( \u_folded_mac/trk3_q[10] [2] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[10][1] ( .D ( N2257 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_26 ) , 
    .SN ( HFSNET_117 ) , .Q ( SYNOPSYS_UNCONNECTED_547 ) , 
    .QN ( \u_folded_mac/trk3_q[10] [1] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[10][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_26 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_548 ) , 
    .QN ( \u_folded_mac/trk3_q[10] [0] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[9][6] ( .D ( HFSNET_35 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_40 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_549 ) , 
    .QN ( \u_folded_mac/trk3_q[9] [6] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[9][5] ( .D ( HFSNET_36 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_40 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_550 ) , 
    .QN ( \u_folded_mac/trk3_q[9] [5] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[9][4] ( .D ( HFSNET_38 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_40 ) , 
    .SN ( HFSNET_124 ) , .Q ( SYNOPSYS_UNCONNECTED_551 ) , 
    .QN ( \u_folded_mac/trk3_q[9] [4] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[9][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_40 ) , 
    .SN ( HFSNET_129 ) , .Q ( SYNOPSYS_UNCONNECTED_552 ) , 
    .QN ( \u_folded_mac/trk3_q[9] [3] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[9][2] ( .D ( HFSNET_40 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_40 ) , 
    .SN ( HFSNET_124 ) , .Q ( SYNOPSYS_UNCONNECTED_553 ) , 
    .QN ( \u_folded_mac/trk3_q[9] [2] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[9][1] ( .D ( N2257 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_40 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_554 ) , 
    .QN ( \u_folded_mac/trk3_q[9] [1] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[9][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_40 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_555 ) , 
    .QN ( \u_folded_mac/trk3_q[9] [0] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[8][6] ( .D ( HFSNET_35 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_39 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_556 ) , 
    .QN ( \u_folded_mac/trk3_q[8] [6] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[8][5] ( .D ( HFSNET_36 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_39 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_557 ) , 
    .QN ( \u_folded_mac/trk3_q[8] [5] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[8][4] ( .D ( HFSNET_38 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_39 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_558 ) , 
    .QN ( \u_folded_mac/trk3_q[8] [4] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[8][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_39 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_559 ) , 
    .QN ( \u_folded_mac/trk3_q[8] [3] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[8][2] ( .D ( HFSNET_40 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_39 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_560 ) , 
    .QN ( \u_folded_mac/trk3_q[8] [2] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[8][1] ( .D ( N2257 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_39 ) , 
    .SN ( HFSNET_117 ) , .Q ( SYNOPSYS_UNCONNECTED_561 ) , 
    .QN ( \u_folded_mac/trk3_q[8] [1] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[8][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_39 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_562 ) , 
    .QN ( \u_folded_mac/trk3_q[8] [0] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[7][6] ( .D ( HFSNET_35 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_38 ) , 
    .SN ( HFSNET_124 ) , .Q ( SYNOPSYS_UNCONNECTED_563 ) , 
    .QN ( \u_folded_mac/trk3_q[7] [6] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[7][5] ( .D ( HFSNET_36 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_38 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_564 ) , 
    .QN ( \u_folded_mac/trk3_q[7] [5] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[7][4] ( .D ( HFSNET_38 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_38 ) , 
    .SN ( HFSNET_124 ) , .Q ( SYNOPSYS_UNCONNECTED_565 ) , 
    .QN ( \u_folded_mac/trk3_q[7] [4] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[7][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_38 ) , 
    .SN ( HFSNET_128 ) , .Q ( SYNOPSYS_UNCONNECTED_566 ) , 
    .QN ( \u_folded_mac/trk3_q[7] [3] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[7][2] ( .D ( HFSNET_40 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_38 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_567 ) , 
    .QN ( \u_folded_mac/trk3_q[7] [2] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[7][1] ( .D ( N2257 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_38 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_568 ) , 
    .QN ( \u_folded_mac/trk3_q[7] [1] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[7][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_38 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_569 ) , 
    .QN ( \u_folded_mac/trk3_q[7] [0] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[6][6] ( .D ( HFSNET_35 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_37 ) , 
    .SN ( HFSNET_124 ) , .Q ( SYNOPSYS_UNCONNECTED_570 ) , 
    .QN ( \u_folded_mac/trk3_q[6] [6] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[6][5] ( .D ( HFSNET_36 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_37 ) , 
    .SN ( HFSNET_124 ) , .Q ( SYNOPSYS_UNCONNECTED_571 ) , 
    .QN ( \u_folded_mac/trk3_q[6] [5] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[6][4] ( .D ( HFSNET_38 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_37 ) , 
    .SN ( HFSNET_124 ) , .Q ( SYNOPSYS_UNCONNECTED_572 ) , 
    .QN ( \u_folded_mac/trk3_q[6] [4] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[6][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_37 ) , 
    .SN ( HFSNET_129 ) , .Q ( SYNOPSYS_UNCONNECTED_573 ) , 
    .QN ( \u_folded_mac/trk3_q[6] [3] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[6][2] ( .D ( HFSNET_40 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_37 ) , 
    .SN ( HFSNET_124 ) , .Q ( SYNOPSYS_UNCONNECTED_574 ) , 
    .QN ( \u_folded_mac/trk3_q[6] [2] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[6][1] ( .D ( N2257 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_37 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_575 ) , 
    .QN ( \u_folded_mac/trk3_q[6] [1] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[6][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_37 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_576 ) , 
    .QN ( \u_folded_mac/trk3_q[6] [0] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[5][6] ( .D ( HFSNET_35 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_36 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_577 ) , 
    .QN ( \u_folded_mac/trk3_q[5] [6] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[5][5] ( .D ( HFSNET_36 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_36 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_578 ) , 
    .QN ( \u_folded_mac/trk3_q[5] [5] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[5][4] ( .D ( HFSNET_38 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_36 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_579 ) , 
    .QN ( \u_folded_mac/trk3_q[5] [4] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[5][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_36 ) , 
    .SN ( HFSNET_129 ) , .Q ( SYNOPSYS_UNCONNECTED_580 ) , 
    .QN ( \u_folded_mac/trk3_q[5] [3] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[5][2] ( .D ( HFSNET_40 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_36 ) , 
    .SN ( HFSNET_128 ) , .Q ( SYNOPSYS_UNCONNECTED_581 ) , 
    .QN ( \u_folded_mac/trk3_q[5] [2] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[5][1] ( .D ( N2257 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_36 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_582 ) , 
    .QN ( \u_folded_mac/trk3_q[5] [1] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[5][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_36 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_583 ) , 
    .QN ( \u_folded_mac/trk3_q[5] [0] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[4][6] ( .D ( HFSNET_35 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_35 ) , 
    .SN ( HFSNET_129 ) , .Q ( SYNOPSYS_UNCONNECTED_584 ) , 
    .QN ( \u_folded_mac/trk3_q[4] [6] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[4][5] ( .D ( HFSNET_36 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_35 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_585 ) , 
    .QN ( \u_folded_mac/trk3_q[4] [5] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[4][4] ( .D ( HFSNET_38 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_35 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_586 ) , 
    .QN ( \u_folded_mac/trk3_q[4] [4] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[4][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_35 ) , 
    .SN ( HFSNET_129 ) , .Q ( SYNOPSYS_UNCONNECTED_587 ) , 
    .QN ( \u_folded_mac/trk3_q[4] [3] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[4][2] ( .D ( HFSNET_40 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_35 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_588 ) , 
    .QN ( \u_folded_mac/trk3_q[4] [2] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[4][1] ( .D ( N2257 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_35 ) , 
    .SN ( HFSNET_117 ) , .Q ( SYNOPSYS_UNCONNECTED_589 ) , 
    .QN ( \u_folded_mac/trk3_q[4] [1] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[4][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_35 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_590 ) , 
    .QN ( \u_folded_mac/trk3_q[4] [0] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[3][6] ( .D ( HFSNET_35 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_34 ) , 
    .SN ( HFSNET_127 ) , .Q ( SYNOPSYS_UNCONNECTED_591 ) , 
    .QN ( \u_folded_mac/trk3_q[3] [6] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[3][5] ( .D ( HFSNET_36 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_34 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_592 ) , 
    .QN ( \u_folded_mac/trk3_q[3] [5] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[3][4] ( .D ( HFSNET_38 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_34 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_593 ) , 
    .QN ( \u_folded_mac/trk3_q[3] [4] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[3][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_34 ) , 
    .SN ( HFSNET_128 ) , .Q ( SYNOPSYS_UNCONNECTED_594 ) , 
    .QN ( \u_folded_mac/trk3_q[3] [3] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[3][2] ( .D ( HFSNET_40 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_34 ) , 
    .SN ( HFSNET_128 ) , .Q ( SYNOPSYS_UNCONNECTED_595 ) , 
    .QN ( \u_folded_mac/trk3_q[3] [2] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[3][1] ( .D ( N2257 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_34 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_596 ) , 
    .QN ( \u_folded_mac/trk3_q[3] [1] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[3][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_34 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_597 ) , 
    .QN ( \u_folded_mac/trk3_q[3] [0] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[2][6] ( .D ( HFSNET_35 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_33 ) , 
    .SN ( HFSNET_128 ) , .Q ( SYNOPSYS_UNCONNECTED_598 ) , 
    .QN ( \u_folded_mac/trk3_q[2] [6] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[2][5] ( .D ( HFSNET_36 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_33 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_599 ) , 
    .QN ( \u_folded_mac/trk3_q[2] [5] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[2][4] ( .D ( HFSNET_38 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_33 ) , 
    .SN ( HFSNET_126 ) , .Q ( SYNOPSYS_UNCONNECTED_600 ) , 
    .QN ( \u_folded_mac/trk3_q[2] [4] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[2][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_33 ) , 
    .SN ( HFSNET_128 ) , .Q ( SYNOPSYS_UNCONNECTED_601 ) , 
    .QN ( \u_folded_mac/trk3_q[2] [3] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[2][2] ( .D ( HFSNET_40 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_33 ) , 
    .SN ( HFSNET_128 ) , .Q ( SYNOPSYS_UNCONNECTED_602 ) , 
    .QN ( \u_folded_mac/trk3_q[2] [2] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[2][1] ( .D ( N2257 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_33 ) , 
    .SN ( HFSNET_117 ) , .Q ( SYNOPSYS_UNCONNECTED_603 ) , 
    .QN ( \u_folded_mac/trk3_q[2] [1] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[2][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_33 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_604 ) , 
    .QN ( \u_folded_mac/trk3_q[2] [0] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[1][6] ( .D ( HFSNET_35 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_32 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_605 ) , 
    .QN ( \u_folded_mac/trk3_q[1] [6] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[1][5] ( .D ( HFSNET_36 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_32 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_606 ) , 
    .QN ( \u_folded_mac/trk3_q[1] [5] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[1][4] ( .D ( HFSNET_38 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_32 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_607 ) , 
    .QN ( \u_folded_mac/trk3_q[1] [4] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[1][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_32 ) , 
    .SN ( HFSNET_129 ) , .Q ( SYNOPSYS_UNCONNECTED_608 ) , 
    .QN ( \u_folded_mac/trk3_q[1] [3] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[1][2] ( .D ( HFSNET_40 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_32 ) , 
    .SN ( HFSNET_125 ) , .Q ( SYNOPSYS_UNCONNECTED_609 ) , 
    .QN ( \u_folded_mac/trk3_q[1] [2] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[1][1] ( .D ( N2257 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_32 ) , 
    .SN ( HFSNET_117 ) , .Q ( SYNOPSYS_UNCONNECTED_610 ) , 
    .QN ( \u_folded_mac/trk3_q[1] [1] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[1][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_32 ) , 
    .SN ( HFSNET_116 ) , .Q ( SYNOPSYS_UNCONNECTED_611 ) , 
    .QN ( \u_folded_mac/trk3_q[1] [0] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[0][6] ( .D ( HFSNET_35 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg ) , .SN ( HFSNET_124 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_612 ) , .QN ( \u_folded_mac/trk3_q[0] [6] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[0][5] ( .D ( HFSNET_36 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg ) , .SN ( HFSNET_124 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_613 ) , .QN ( \u_folded_mac/trk3_q[0] [5] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[0][4] ( .D ( HFSNET_38 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg ) , .SN ( HFSNET_124 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_614 ) , .QN ( \u_folded_mac/trk3_q[0] [4] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[0][3] ( .D ( HFSNET_43 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg ) , .SN ( HFSNET_117 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_615 ) , .QN ( \u_folded_mac/trk3_q[0] [3] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[0][2] ( .D ( HFSNET_40 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg ) , .SN ( HFSNET_126 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_616 ) , .QN ( \u_folded_mac/trk3_q[0] [2] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[0][1] ( .D ( N2257 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg ) , .SN ( HFSNET_116 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_617 ) , .QN ( \u_folded_mac/trk3_q[0] [1] ) ) ;
DFFS_X1 \u_folded_mac/trk3_q_reg[0][0] ( .D ( N2265 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg ) , .SN ( HFSNET_116 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_618 ) , .QN ( \u_folded_mac/trk3_q[0] [0] ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[3][6] ( .D ( clkgt_nextstate_net_68 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_18 ) , 
    .RN ( copt_net_1880 ) , .Q ( \u_folded_mac/trk1_q[3] [6] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_619 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[3][5] ( .D ( clkgt_nextstate_net_66 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_18 ) , 
    .RN ( copt_net_1880 ) , .Q ( \u_folded_mac/trk1_q[3] [5] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_620 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[3][4] ( .D ( clkgt_nextstate_net_64 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_18 ) , 
    .RN ( copt_net_1880 ) , .Q ( \u_folded_mac/trk1_q[3] [4] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_621 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[3][3] ( .D ( clkgt_nextstate_net_62 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_18 ) , 
    .RN ( HFSNET_115 ) , .Q ( \u_folded_mac/trk1_q[3] [3] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_622 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[3][2] ( .D ( clkgt_nextstate_net_60 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_18 ) , 
    .RN ( copt_net_1880 ) , .Q ( \u_folded_mac/trk1_q[3] [2] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_623 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[3][1] ( .D ( HFSNET_32 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_18 ) , 
    .RN ( HFSNET_115 ) , .Q ( \u_folded_mac/trk1_q[3] [1] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_624 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[3][0] ( .D ( HFSNET_45 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_18 ) , 
    .RN ( HFSNET_115 ) , .Q ( \u_folded_mac/trk1_q[3] [0] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_625 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[2][6] ( .D ( clkgt_nextstate_net_68 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_17 ) , 
    .RN ( HFSNET_114 ) , .Q ( \u_folded_mac/trk1_q[2] [6] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_626 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[2][5] ( .D ( clkgt_nextstate_net_66 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_17 ) , 
    .RN ( HFSNET_114 ) , .Q ( \u_folded_mac/trk1_q[2] [5] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_627 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[2][4] ( .D ( clkgt_nextstate_net_64 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_17 ) , 
    .RN ( HFSNET_114 ) , .Q ( \u_folded_mac/trk1_q[2] [4] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_628 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[2][1] ( .D ( HFSNET_32 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_17 ) , 
    .RN ( HFSNET_114 ) , .Q ( \u_folded_mac/trk1_q[2] [1] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_629 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[1][6] ( .D ( clkgt_nextstate_net_68 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_16 ) , 
    .RN ( HFSNET_114 ) , .Q ( \u_folded_mac/trk1_q[1] [6] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_630 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[1][5] ( .D ( clkgt_nextstate_net_66 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_16 ) , 
    .RN ( HFSNET_114 ) , .Q ( \u_folded_mac/trk1_q[1] [5] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_631 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[1][4] ( .D ( clkgt_nextstate_net_64 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_16 ) , 
    .RN ( HFSNET_114 ) , .Q ( \u_folded_mac/trk1_q[1] [4] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_632 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[1][3] ( .D ( clkgt_nextstate_net_62 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_16 ) , 
    .RN ( HFSNET_114 ) , .Q ( \u_folded_mac/trk1_q[1] [3] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_633 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[1][2] ( .D ( clkgt_nextstate_net_60 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_16 ) , 
    .RN ( HFSNET_114 ) , .Q ( \u_folded_mac/trk1_q[1] [2] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_634 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[1][1] ( .D ( HFSNET_32 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_16 ) , 
    .RN ( HFSNET_115 ) , .Q ( \u_folded_mac/trk1_q[1] [1] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_635 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[1][0] ( .D ( HFSNET_45 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_16 ) , 
    .RN ( HFSNET_115 ) , .Q ( \u_folded_mac/trk1_q[1] [0] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_636 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[0][6] ( .D ( clkgt_nextstate_net_68 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg ) , .RN ( HFSNET_114 ) , 
    .Q ( \u_folded_mac/trk1_q[0] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_637 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[0][5] ( .D ( clkgt_nextstate_net_66 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg ) , .RN ( HFSNET_107 ) , 
    .Q ( \u_folded_mac/trk1_q[0] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_638 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[0][4] ( .D ( clkgt_nextstate_net_64 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg ) , .RN ( HFSNET_114 ) , 
    .Q ( \u_folded_mac/trk1_q[0] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_639 ) ) ;
DFFR_X1 \u_folded_mac/trk1_q_reg[0][1] ( .D ( HFSNET_32 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg ) , .RN ( HFSNET_114 ) , 
    .Q ( \u_folded_mac/trk1_q[0] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_640 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[7][6] ( .D ( clkgt_nextstate_net_68 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_25 ) , 
    .RN ( HFSNET_117 ) , .Q ( \u_folded_mac/trk2_q[7] [6] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_641 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[7][5] ( .D ( clkgt_nextstate_net_66 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_25 ) , 
    .RN ( HFSNET_117 ) , .Q ( \u_folded_mac/trk2_q[7] [5] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_642 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[7][4] ( .D ( clkgt_nextstate_net_64 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_25 ) , 
    .RN ( HFSNET_118 ) , .Q ( \u_folded_mac/trk2_q[7] [4] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_643 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[7][3] ( .D ( clkgt_nextstate_net_62 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_25 ) , 
    .RN ( HFSNET_123 ) , .Q ( \u_folded_mac/trk2_q[7] [3] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_644 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[7][2] ( .D ( clkgt_nextstate_net_60 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_25 ) , 
    .RN ( HFSNET_117 ) , .Q ( \u_folded_mac/trk2_q[7] [2] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_645 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[7][1] ( .D ( HFSNET_32 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_25 ) , 
    .RN ( HFSNET_117 ) , .Q ( \u_folded_mac/trk2_q[7] [1] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_646 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[7][0] ( .D ( HFSNET_45 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_25 ) , 
    .RN ( HFSNET_117 ) , .Q ( \u_folded_mac/trk2_q[7] [0] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_647 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[6][6] ( .D ( clkgt_nextstate_net_68 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_24 ) , 
    .RN ( HFSNET_121 ) , .Q ( \u_folded_mac/trk2_q[6] [6] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_648 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[6][5] ( .D ( clkgt_nextstate_net_66 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_24 ) , 
    .RN ( HFSNET_123 ) , .Q ( \u_folded_mac/trk2_q[6] [5] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_649 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[6][4] ( .D ( clkgt_nextstate_net_64 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_24 ) , 
    .RN ( HFSNET_122 ) , .Q ( \u_folded_mac/trk2_q[6] [4] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_650 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[6][3] ( .D ( clkgt_nextstate_net_62 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_24 ) , 
    .RN ( HFSNET_123 ) , .Q ( \u_folded_mac/trk2_q[6] [3] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_651 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[6][2] ( .D ( clkgt_nextstate_net_60 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_24 ) , 
    .RN ( HFSNET_122 ) , .Q ( \u_folded_mac/trk2_q[6] [2] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_652 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[6][1] ( .D ( HFSNET_32 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_24 ) , 
    .RN ( HFSNET_122 ) , .Q ( \u_folded_mac/trk2_q[6] [1] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_653 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[6][0] ( .D ( HFSNET_45 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_24 ) , 
    .RN ( HFSNET_117 ) , .Q ( \u_folded_mac/trk2_q[6] [0] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_654 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[5][6] ( .D ( clkgt_nextstate_net_68 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_23 ) , 
    .RN ( HFSNET_117 ) , .Q ( \u_folded_mac/trk2_q[5] [6] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_655 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[5][5] ( .D ( clkgt_nextstate_net_66 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_23 ) , 
    .RN ( HFSNET_123 ) , .Q ( \u_folded_mac/trk2_q[5] [5] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_656 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[5][4] ( .D ( clkgt_nextstate_net_64 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_23 ) , 
    .RN ( HFSNET_118 ) , .Q ( \u_folded_mac/trk2_q[5] [4] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_657 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[5][3] ( .D ( clkgt_nextstate_net_62 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_23 ) , 
    .RN ( HFSNET_117 ) , .Q ( \u_folded_mac/trk2_q[5] [3] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_658 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[5][2] ( .D ( clkgt_nextstate_net_60 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_23 ) , 
    .RN ( HFSNET_117 ) , .Q ( \u_folded_mac/trk2_q[5] [2] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_659 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[5][1] ( .D ( HFSNET_32 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_23 ) , 
    .RN ( HFSNET_118 ) , .Q ( \u_folded_mac/trk2_q[5] [1] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_660 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[5][0] ( .D ( HFSNET_45 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_23 ) , 
    .RN ( HFSNET_118 ) , .Q ( \u_folded_mac/trk2_q[5] [0] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_661 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[4][6] ( .D ( clkgt_nextstate_net_68 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_22 ) , 
    .RN ( HFSNET_123 ) , .Q ( \u_folded_mac/trk2_q[4] [6] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_662 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[4][5] ( .D ( clkgt_nextstate_net_66 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_22 ) , 
    .RN ( HFSNET_123 ) , .Q ( \u_folded_mac/trk2_q[4] [5] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_663 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[4][4] ( .D ( clkgt_nextstate_net_64 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_22 ) , 
    .RN ( HFSNET_118 ) , .Q ( \u_folded_mac/trk2_q[4] [4] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_664 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[4][3] ( .D ( clkgt_nextstate_net_62 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_22 ) , 
    .RN ( HFSNET_123 ) , .Q ( \u_folded_mac/trk2_q[4] [3] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_665 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[4][2] ( .D ( clkgt_nextstate_net_60 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_22 ) , 
    .RN ( HFSNET_122 ) , .Q ( \u_folded_mac/trk2_q[4] [2] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_666 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[4][1] ( .D ( HFSNET_32 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_22 ) , 
    .RN ( HFSNET_118 ) , .Q ( \u_folded_mac/trk2_q[4] [1] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_667 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[4][0] ( .D ( HFSNET_45 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_22 ) , 
    .RN ( HFSNET_118 ) , .Q ( \u_folded_mac/trk2_q[4] [0] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_668 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[3][6] ( .D ( clkgt_nextstate_net_68 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_21 ) , 
    .RN ( HFSNET_122 ) , .Q ( \u_folded_mac/trk2_q[3] [6] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_669 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[3][5] ( .D ( clkgt_nextstate_net_66 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_21 ) , 
    .RN ( HFSNET_123 ) , .Q ( \u_folded_mac/trk2_q[3] [5] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_670 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[3][4] ( .D ( clkgt_nextstate_net_64 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_21 ) , 
    .RN ( HFSNET_122 ) , .Q ( \u_folded_mac/trk2_q[3] [4] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_671 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[3][3] ( .D ( clkgt_nextstate_net_62 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_21 ) , 
    .RN ( HFSNET_123 ) , .Q ( \u_folded_mac/trk2_q[3] [3] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_672 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[3][2] ( .D ( clkgt_nextstate_net_60 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_21 ) , 
    .RN ( HFSNET_122 ) , .Q ( \u_folded_mac/trk2_q[3] [2] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_673 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[3][1] ( .D ( HFSNET_32 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_21 ) , 
    .RN ( HFSNET_118 ) , .Q ( \u_folded_mac/trk2_q[3] [1] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_674 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[3][0] ( .D ( HFSNET_45 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_21 ) , 
    .RN ( HFSNET_118 ) , .Q ( \u_folded_mac/trk2_q[3] [0] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_675 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[2][6] ( .D ( clkgt_nextstate_net_68 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_20 ) , 
    .RN ( HFSNET_122 ) , .Q ( \u_folded_mac/trk2_q[2] [6] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_676 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[2][5] ( .D ( clkgt_nextstate_net_66 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_20 ) , 
    .RN ( HFSNET_123 ) , .Q ( \u_folded_mac/trk2_q[2] [5] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_677 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[2][4] ( .D ( clkgt_nextstate_net_64 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_20 ) , 
    .RN ( HFSNET_122 ) , .Q ( \u_folded_mac/trk2_q[2] [4] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_678 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[2][3] ( .D ( clkgt_nextstate_net_62 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_20 ) , 
    .RN ( HFSNET_123 ) , .Q ( \u_folded_mac/trk2_q[2] [3] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_679 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[2][2] ( .D ( clkgt_nextstate_net_60 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_20 ) , 
    .RN ( HFSNET_122 ) , .Q ( \u_folded_mac/trk2_q[2] [2] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_680 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[2][1] ( .D ( HFSNET_32 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_20 ) , 
    .RN ( HFSNET_118 ) , .Q ( \u_folded_mac/trk2_q[2] [1] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_681 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[2][0] ( .D ( HFSNET_45 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_20 ) , 
    .RN ( HFSNET_117 ) , .Q ( \u_folded_mac/trk2_q[2] [0] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_682 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[1][6] ( .D ( clkgt_nextstate_net_68 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_19 ) , 
    .RN ( HFSNET_117 ) , .Q ( \u_folded_mac/trk2_q[1] [6] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_683 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[1][5] ( .D ( clkgt_nextstate_net_66 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_19 ) , 
    .RN ( HFSNET_123 ) , .Q ( \u_folded_mac/trk2_q[1] [5] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_684 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[1][4] ( .D ( clkgt_nextstate_net_64 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_19 ) , 
    .RN ( HFSNET_118 ) , .Q ( \u_folded_mac/trk2_q[1] [4] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_685 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[1][3] ( .D ( clkgt_nextstate_net_62 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_19 ) , 
    .RN ( HFSNET_123 ) , .Q ( \u_folded_mac/trk2_q[1] [3] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_686 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[1][2] ( .D ( clkgt_nextstate_net_60 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_19 ) , 
    .RN ( HFSNET_117 ) , .Q ( \u_folded_mac/trk2_q[1] [2] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_687 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[1][1] ( .D ( HFSNET_32 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_19 ) , 
    .RN ( HFSNET_118 ) , .Q ( \u_folded_mac/trk2_q[1] [1] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_688 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[1][0] ( .D ( HFSNET_45 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_19 ) , 
    .RN ( HFSNET_118 ) , .Q ( \u_folded_mac/trk2_q[1] [0] ) , 
    .QN ( SYNOPSYS_UNCONNECTED_689 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[0][6] ( .D ( clkgt_nextstate_net_68 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg ) , .RN ( HFSNET_117 ) , 
    .Q ( \u_folded_mac/trk2_q[0] [6] ) , .QN ( SYNOPSYS_UNCONNECTED_690 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[0][5] ( .D ( clkgt_nextstate_net_66 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg ) , .RN ( HFSNET_123 ) , 
    .Q ( \u_folded_mac/trk2_q[0] [5] ) , .QN ( SYNOPSYS_UNCONNECTED_691 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[0][4] ( .D ( clkgt_nextstate_net_64 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg ) , .RN ( HFSNET_118 ) , 
    .Q ( \u_folded_mac/trk2_q[0] [4] ) , .QN ( SYNOPSYS_UNCONNECTED_692 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[0][3] ( .D ( clkgt_nextstate_net_62 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg ) , .RN ( HFSNET_123 ) , 
    .Q ( \u_folded_mac/trk2_q[0] [3] ) , .QN ( SYNOPSYS_UNCONNECTED_693 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[0][2] ( .D ( clkgt_nextstate_net_60 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg ) , .RN ( HFSNET_117 ) , 
    .Q ( \u_folded_mac/trk2_q[0] [2] ) , .QN ( SYNOPSYS_UNCONNECTED_694 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[0][1] ( .D ( HFSNET_32 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg ) , .RN ( HFSNET_118 ) , 
    .Q ( \u_folded_mac/trk2_q[0] [1] ) , .QN ( SYNOPSYS_UNCONNECTED_695 ) ) ;
DFFR_X1 \u_folded_mac/trk2_q_reg[0][0] ( .D ( HFSNET_45 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg ) , .RN ( HFSNET_118 ) , 
    .Q ( \u_folded_mac/trk2_q[0] [0] ) , .QN ( SYNOPSYS_UNCONNECTED_696 ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[15][12] ( .D ( N7342 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_6 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_697 ) , .QN ( \gap_sum[15] [12] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[15][11] ( .D ( N7343 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_6 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_698 ) , .QN ( \gap_sum[15] [11] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[15][10] ( .D ( N7344 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_6 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_699 ) , .QN ( \gap_sum[15] [10] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[15][9] ( .D ( N7345 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_6 ) , .SN ( HFSNET_80 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_700 ) , .QN ( \gap_sum[15] [9] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[15][8] ( .D ( N7346 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_6 ) , .SN ( HFSNET_91 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_701 ) , .QN ( \gap_sum[15] [8] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[15][7] ( .D ( N7347 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_6 ) , .SN ( HFSNET_91 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_702 ) , .QN ( \gap_sum[15] [7] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[15][6] ( .D ( N7348 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_6 ) , .SN ( HFSNET_93 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_703 ) , .QN ( \gap_sum[15] [6] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[15][5] ( .D ( N7349 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_6 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_704 ) , .QN ( \gap_sum[15] [5] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[15][4] ( .D ( N7350 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_6 ) , .SN ( HFSNET_80 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_705 ) , .QN ( \gap_sum[15] [4] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[15][3] ( .D ( N7351 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_6 ) , .SN ( HFSNET_79 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_706 ) , .QN ( \gap_sum[15] [3] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[15][2] ( .D ( N7352 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_6 ) , .SN ( HFSNET_79 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_707 ) , .QN ( \gap_sum[15] [2] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[15][1] ( .D ( N7353 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_6 ) , .SN ( HFSNET_82 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_708 ) , .QN ( \gap_sum[15] [1] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[15][0] ( .D ( N7354 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_6 ) , .SN ( HFSNET_82 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_709 ) , .QN ( \gap_sum[15] [0] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[14][12] ( .D ( N7342 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_5 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_710 ) , .QN ( \gap_sum[14] [12] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[14][11] ( .D ( N7343 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_5 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_711 ) , .QN ( \gap_sum[14] [11] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[14][10] ( .D ( N7344 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_5 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_712 ) , .QN ( \gap_sum[14] [10] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[14][9] ( .D ( N7345 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_5 ) , .SN ( HFSNET_80 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_713 ) , .QN ( \gap_sum[14] [9] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[14][8] ( .D ( N7346 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_5 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_714 ) , .QN ( \gap_sum[14] [8] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[14][7] ( .D ( N7347 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_5 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_715 ) , .QN ( \gap_sum[14] [7] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[14][6] ( .D ( N7348 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_5 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_716 ) , .QN ( \gap_sum[14] [6] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[14][5] ( .D ( N7349 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_5 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_717 ) , .QN ( \gap_sum[14] [5] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[14][4] ( .D ( N7350 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_5 ) , .SN ( HFSNET_80 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_718 ) , .QN ( \gap_sum[14] [4] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[14][3] ( .D ( N7351 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_5 ) , .SN ( HFSNET_79 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_719 ) , .QN ( \gap_sum[14] [3] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[14][2] ( .D ( N7352 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_5 ) , .SN ( HFSNET_82 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_720 ) , .QN ( \gap_sum[14] [2] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[14][1] ( .D ( N7353 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_5 ) , .SN ( HFSNET_82 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_721 ) , .QN ( \gap_sum[14] [1] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[14][0] ( .D ( N7354 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_5 ) , .SN ( HFSNET_82 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_722 ) , .QN ( \gap_sum[14] [0] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[13][12] ( .D ( N7342 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_4 ) , .SN ( HFSNET_77 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_723 ) , .QN ( \gap_sum[13] [12] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[13][11] ( .D ( N7343 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_4 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_724 ) , .QN ( \gap_sum[13] [11] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[13][10] ( .D ( N7344 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_4 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_725 ) , .QN ( \gap_sum[13] [10] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[13][9] ( .D ( N7345 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_4 ) , .SN ( HFSNET_80 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_726 ) , .QN ( \gap_sum[13] [9] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[13][8] ( .D ( N7346 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_4 ) , .SN ( HFSNET_91 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_727 ) , .QN ( \gap_sum[13] [8] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[13][7] ( .D ( N7347 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_4 ) , .SN ( HFSNET_91 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_728 ) , .QN ( \gap_sum[13] [7] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[13][6] ( .D ( N7348 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_4 ) , .SN ( HFSNET_93 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_729 ) , .QN ( \gap_sum[13] [6] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[13][5] ( .D ( N7349 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_4 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_730 ) , .QN ( \gap_sum[13] [5] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[13][4] ( .D ( N7350 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_4 ) , .SN ( HFSNET_80 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_731 ) , .QN ( \gap_sum[13] [4] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[13][3] ( .D ( N7351 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_4 ) , .SN ( HFSNET_79 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_732 ) , .QN ( \gap_sum[13] [3] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[13][2] ( .D ( N7352 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_4 ) , .SN ( HFSNET_82 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_733 ) , .QN ( \gap_sum[13] [2] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[13][1] ( .D ( N7353 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_4 ) , .SN ( HFSNET_79 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_734 ) , .QN ( \gap_sum[13] [1] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[13][0] ( .D ( N7354 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_4 ) , .SN ( HFSNET_82 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_735 ) , .QN ( \gap_sum[13] [0] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[12][12] ( .D ( N7342 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_3 ) , .SN ( HFSNET_77 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_736 ) , .QN ( \gap_sum[12] [12] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[12][11] ( .D ( N7343 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_3 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_737 ) , .QN ( \gap_sum[12] [11] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[12][10] ( .D ( N7344 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_3 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_738 ) , .QN ( \gap_sum[12] [10] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[12][9] ( .D ( N7345 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_3 ) , .SN ( HFSNET_80 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_739 ) , .QN ( \gap_sum[12] [9] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[12][8] ( .D ( N7346 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_3 ) , .SN ( HFSNET_91 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_740 ) , .QN ( \gap_sum[12] [8] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[12][7] ( .D ( N7347 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_3 ) , .SN ( HFSNET_91 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_741 ) , .QN ( \gap_sum[12] [7] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[12][6] ( .D ( N7348 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_3 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_742 ) , .QN ( \gap_sum[12] [6] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[12][5] ( .D ( N7349 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_3 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_743 ) , .QN ( \gap_sum[12] [5] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[12][4] ( .D ( N7350 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_3 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_744 ) , .QN ( \gap_sum[12] [4] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[12][3] ( .D ( N7351 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_3 ) , .SN ( HFSNET_79 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_745 ) , .QN ( \gap_sum[12] [3] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[12][2] ( .D ( N7352 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_3 ) , .SN ( HFSNET_79 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_746 ) , .QN ( \gap_sum[12] [2] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[12][1] ( .D ( N7353 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_3 ) , .SN ( HFSNET_87 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_747 ) , .QN ( \gap_sum[12] [1] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[12][0] ( .D ( N7354 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_3 ) , .SN ( HFSNET_82 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_748 ) , .QN ( \gap_sum[12] [0] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[11][12] ( .D ( N7342 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_2 ) , .SN ( HFSNET_77 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_749 ) , .QN ( \gap_sum[11] [12] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[11][11] ( .D ( N7343 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_2 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_750 ) , .QN ( \gap_sum[11] [11] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[11][10] ( .D ( N7344 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_2 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_751 ) , .QN ( \gap_sum[11] [10] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[11][9] ( .D ( N7345 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_2 ) , .SN ( HFSNET_82 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_752 ) , .QN ( \gap_sum[11] [9] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[11][8] ( .D ( N7346 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_2 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_753 ) , .QN ( \gap_sum[11] [8] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[11][7] ( .D ( N7347 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_2 ) , .SN ( HFSNET_91 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_754 ) , .QN ( \gap_sum[11] [7] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[11][6] ( .D ( N7348 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_2 ) , .SN ( HFSNET_93 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_755 ) , .QN ( \gap_sum[11] [6] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[11][5] ( .D ( N7349 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_2 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_756 ) , .QN ( \gap_sum[11] [5] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[11][4] ( .D ( N7350 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_2 ) , .SN ( HFSNET_80 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_757 ) , .QN ( \gap_sum[11] [4] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[11][3] ( .D ( N7351 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_2 ) , .SN ( HFSNET_83 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_758 ) , .QN ( \gap_sum[11] [3] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[11][2] ( .D ( N7352 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_2 ) , .SN ( HFSNET_79 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_759 ) , .QN ( \gap_sum[11] [2] ) ) ;
NAND2_X1 ctmi_18447 ( .A1 ( ctmn_14804 ) , .A2 ( ctmn_14918 ) , 
    .ZN ( ctmn_15261 ) ) ;
INV_X1 phfnr_buf_1497 ( .A ( ctmn_15261 ) , .ZN ( phfnn_1612 ) ) ;
OAI21_X1 ctmi_18449 ( .B1 ( \cnt_idx[oc][3] ) , .B2 ( ctmn_15255 ) , 
    .A ( ctmn_15265 ) , .ZN ( \u_folded_mac/acc_base [2] ) ) ;
AOI221_X1 ctmi_18450 ( .B1 ( phfnn_1794 ) , .B2 ( ctmn_14802 ) , 
    .C1 ( HFSNET_19 ) , .C2 ( acc_q[2] ) , .A ( ctmn_15264 ) , 
    .ZN ( ctmn_15265 ) ) ;
OAI22_X1 ctmi_18451 ( .A1 ( ctmn_14893 ) , .A2 ( ctmn_15252 ) , 
    .B1 ( ctmn_15164 ) , .B2 ( phfnn_1610 ) , .ZN ( ctmn_15264 ) ) ;
OAI211_X1 ctmi_18452 ( .C1 ( ctmn_15162 ) , .C2 ( ctmn_15269 ) , 
    .A ( ctmn_15271 ) , .B ( ctmn_15272 ) , 
    .ZN ( \u_folded_mac/acc_base [1] ) ) ;
AOI21_X1 ctmi_18453 ( .B1 ( ctmn_14807 ) , .B2 ( ctmn_15266 ) , 
    .A ( ctmn_15268 ) , .ZN ( ctmn_15269 ) ) ;
NAND2_X1 ctmi_18454 ( .A1 ( \cnt_idx[oc][2] ) , .A2 ( ctmn_14788 ) , 
    .ZN ( ctmn_15266 ) ) ;
NAND2_X1 ctmi_18455 ( .A1 ( ctmn_14930 ) , .A2 ( ctmn_15267 ) , 
    .ZN ( ctmn_15268 ) ) ;
NAND2_X1 ctmi_18456 ( .A1 ( \cnt_idx[oc][2] ) , .A2 ( phfnn_1610 ) , 
    .ZN ( ctmn_15267 ) ) ;
AOI22_X1 ctmi_18457 ( .A1 ( HFSNET_19 ) , .A2 ( acc_q[1] ) , 
    .B1 ( phfnn_1794 ) , .B2 ( ctmn_15270 ) , .ZN ( ctmn_15271 ) ) ;
NOR2_X1 ctmi_18458 ( .A1 ( ctmn_14940 ) , .A2 ( phfnn_1612 ) , 
    .ZN ( ctmn_15270 ) ) ;
NAND2_X1 ctmi_18459 ( .A1 ( ctmn_15237 ) , .A2 ( ctmn_14918 ) , 
    .ZN ( ctmn_15272 ) ) ;
OAI22_X1 ctmi_18460 ( .A1 ( ctmn_15179 ) , .A2 ( ctmn_15276 ) , 
    .B1 ( acc_q[0] ) , .B2 ( ctmn_15160 ) , .ZN ( ctmn_15277 ) ) ;
INV_X1 ctmTdsLR_1_2127 ( .A ( ctmn_14779 ) , .ZN ( tmp_net1867 ) ) ;
INV_X1 phfnr_buf_1487 ( .A ( ctmn_14851 ) , .ZN ( phfnn_1602 ) ) ;
AOI21_X1 ctmi_18463 ( .B1 ( \cnt_idx[oc][0] ) , .B2 ( ctmn_14807 ) , 
    .A ( phfnn_1589 ) , .ZN ( ctmn_15273 ) ) ;
INV_X1 phfnr_buf_1489 ( .A ( ctmn_14921 ) , .ZN ( phfnn_1604 ) ) ;
INV_X1 phfnr_buf_1700 ( .A ( ctmn_15277 ) , .ZN ( phfnn_1815 ) ) ;
OR2_X1 ctmi_18466 ( .A1 ( ctmn_15282_CDR1 ) , .A2 ( ctmn_15287_CDR1 ) , 
    .ZN ( \u_folded_mac/N97 ) ) ;
NAND4_X1 ctmi_18467 ( .A1 ( ctmn_15278_CDR1 ) , .A2 ( ctmn_15279_CDR1 ) , 
    .A3 ( ctmn_15280_CDR1 ) , .A4 ( ctmn_15281_CDR1 ) , 
    .ZN ( ctmn_15282_CDR1 ) ) ;
AOI22_X1 ctmi_18468 ( .A1 ( ctmn_14964 ) , .A2 ( \gap_sum[13] [12] ) , 
    .B1 ( ctmn_14936 ) , .B2 ( \gap_sum[11] [12] ) , .ZN ( ctmn_15278_CDR1 ) ) ;
AOI22_X1 ctmi_18469 ( .A1 ( ctmn_14941 ) , .A2 ( \gap_sum[12] [12] ) , 
    .B1 ( HFSNET_9 ) , .B2 ( \gap_sum[9] [12] ) , .ZN ( ctmn_15279_CDR1 ) ) ;
AOI22_X1 ctmi_18470 ( .A1 ( HFSNET_8 ) , .A2 ( \gap_sum[8] [12] ) , 
    .B1 ( HFSNET_13 ) , .B2 ( \gap_sum[10] [12] ) , .ZN ( ctmn_15280_CDR1 ) ) ;
AOI22_X1 ctmi_18471 ( .A1 ( ctmn_14961 ) , .A2 ( \gap_sum[14] [12] ) , 
    .B1 ( HFSNET_23 ) , .B2 ( \gap_sum[15] [12] ) , .ZN ( ctmn_15281_CDR1 ) ) ;
NAND4_X1 ctmi_18472 ( .A1 ( ctmn_15283_CDR1 ) , .A2 ( ctmn_15284_CDR1 ) , 
    .A3 ( ctmn_15285_CDR1 ) , .A4 ( ctmn_15286_CDR1 ) , 
    .ZN ( ctmn_15287_CDR1 ) ) ;
AOI22_X1 ctmi_18473 ( .A1 ( HFSNET_29 ) , .A2 ( \gap_sum[7] [12] ) , 
    .B1 ( HFSNET_28 ) , .B2 ( \gap_sum[4] [12] ) , .ZN ( ctmn_15283_CDR1 ) ) ;
AOI22_X1 ctmi_18474 ( .A1 ( ctmn_14923 ) , .A2 ( \gap_sum[6] [12] ) , 
    .B1 ( HFSNET_25 ) , .B2 ( \gap_sum[0] [12] ) , .ZN ( ctmn_15284_CDR1 ) ) ;
AOI22_X1 ctmi_18475 ( .A1 ( HFSNET_21 ) , .A2 ( \gap_sum[1] [12] ) , 
    .B1 ( ctmn_14929 ) , .B2 ( \gap_sum[5] [12] ) , .ZN ( ctmn_15285_CDR1 ) ) ;
AOI22_X1 ctmi_18476 ( .A1 ( ctmn_14966 ) , .A2 ( \gap_sum[2] [12] ) , 
    .B1 ( ctmn_14939 ) , .B2 ( \gap_sum[3] [12] ) , .ZN ( ctmn_15286_CDR1 ) ) ;
AOI211_X1 ctmi_18477 ( .C1 ( ctmn_14769 ) , .C2 ( ctmn_14768 ) , 
    .A ( ctmn_14770 ) , .B ( ctmn_14758 ) , .ZN ( \u_fsm/bit_cnt_d [2] ) ) ;
OAI211_X1 ctmi_18478 ( .C1 ( \u_fsm/bit_cnt_q [0] ) , 
    .C2 ( \u_fsm/bit_cnt_q [1] ) , .A ( ctmn_14769 ) , .B ( state[0] ) , 
    .ZN ( ctmn_15288 ) ) ;
INV_X1 phfnr_buf_1707 ( .A ( \u_folded_mac/acc_base [16] ) , 
    .ZN ( phfnn_1822 ) ) ;
NAND2_X1 ctmi_18480 ( .A1 ( state[0] ) , .A2 ( \u_fsm/bit_cnt_q [0] ) , 
    .ZN ( \u_fsm/bit_cnt_d [0] ) ) ;
OAI222_X1 ctmi_18481 ( .A1 ( ctmn_14823 ) , .A2 ( ctmn_15291 ) , 
    .B1 ( ctmn_15294 ) , .B2 ( ctmn_15289 ) , .C1 ( ctmn_15296 ) , 
    .C2 ( ctmn_15301 ) , .ZN ( \u_fsm/warm_d[2] [1] ) ) ;
AOI22_X1 ctmi_18482 ( .A1 ( state[1] ) , .A2 ( ctmn_15289 ) , 
    .B1 ( ctmn_15290 ) , .B2 ( ctmn_14782 ) , .ZN ( ctmn_15291 ) ) ;
NAND2_X1 ctmi_18483 ( .A1 ( \cnt_idx[layer][0] ) , .A2 ( ctmn_14822 ) , 
    .ZN ( ctmn_15289 ) ) ;
NAND2_X1 ctmi_18484 ( .A1 ( \u_fsm/fl_layer_q [1] ) , .A2 ( ctmn_14776 ) , 
    .ZN ( ctmn_15290 ) ) ;
INV_X1 phfnr_buf_1491 ( .A ( ctmn_15156 ) , .ZN ( phfnn_1606 ) ) ;
OAI22_X1 ctmi_18486 ( .A1 ( ctmn_14785 ) , .A2 ( \u_fsm/warm_q[2] [0] ) , 
    .B1 ( \cnt_idx[layer][0] ) , .B2 ( \u_fsm/warm_q[1] [0] ) , 
    .ZN ( ctmn_15292 ) ) ;
INV_X1 phfnr_buf_1492 ( .A ( ctmn_15947 ) , .ZN ( phfnn_1607 ) ) ;
NAND2_X1 ctmi_18488 ( .A1 ( ctmn_14782 ) , .A2 ( phfnn_1588 ) , 
    .ZN ( ctmn_15296 ) ) ;
AOI21_X1 ctmTdsLR_2_2126 ( .B1 ( ctmn_15551 ) , .B2 ( ctmn_14790 ) , 
    .A ( tmp_net1866 ) , .ZN ( ctmn_15979 ) ) ;
NOR2_X1 ctmi_18490 ( .A1 ( ctmn_15297 ) , .A2 ( ctmn_15300 ) , 
    .ZN ( ctmn_15301 ) ) ;
OAI21_X1 ctmi_18491 ( .B1 ( ctmn_14824 ) , .B2 ( ctmn_14776 ) , 
    .A ( ctmn_14866 ) , .ZN ( ctmn_15297 ) ) ;
OAI22_X1 ctmi_18492 ( .A1 ( ctmn_14776 ) , .A2 ( ctmn_15298 ) , 
    .B1 ( \u_fsm/fl_layer_q [0] ) , .B2 ( ctmn_15299 ) , .ZN ( ctmn_15300 ) ) ;
INV_X1 phfnr_buf_1706 ( .A ( \u_folded_mac/acc_base [17] ) , 
    .ZN ( phfnn_1821 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20352 ( .A ( \u_folded_mac/op_w [1] ) , 
    .B ( \u_folded_mac/op_a [3] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16720 ) ) ;
OAI222_X1 ctmi_18495 ( .A1 ( ctmn_15299 ) , .A2 ( ctmn_15291 ) , 
    .B1 ( ctmn_15302 ) , .B2 ( ctmn_15289 ) , .C1 ( ctmn_15296 ) , 
    .C2 ( ctmn_15304 ) , .ZN ( \u_fsm/warm_d[2] [0] ) ) ;
NOR2_X1 ctmi_18496 ( .A1 ( ctmn_14825 ) , .A2 ( ctmn_15292 ) , 
    .ZN ( ctmn_15302 ) ) ;
INV_X1 phfnr_buf_1494 ( .A ( valid_d ) , .ZN ( phfnn_1609 ) ) ;
INV_X1 phfnr_buf_1495 ( .A ( ctmn_14896 ) , .ZN ( phfnn_1610 ) ) ;
OAI222_X1 ctmi_18499 ( .A1 ( ctmn_14824 ) , .A2 ( ctmn_15190 ) , 
    .B1 ( ctmn_15301 ) , .B2 ( ctmn_14853 ) , .C1 ( ctmn_15189 ) , 
    .C2 ( ctmn_15294 ) , .ZN ( \u_fsm/warm_d[1] [1] ) ) ;
OAI222_X1 ctmi_18500 ( .A1 ( ctmn_14853 ) , .A2 ( ctmn_15304 ) , 
    .B1 ( ctmn_15190 ) , .B2 ( ctmn_15298 ) , .C1 ( ctmn_15189 ) , 
    .C2 ( ctmn_15302 ) , .ZN ( \u_fsm/warm_d[1] [0] ) ) ;
OAI22_X1 ctmi_18501 ( .A1 ( ctmn_15305 ) , .A2 ( ctmn_15306 ) , 
    .B1 ( phfnn_1672 ) , .B2 ( ctmn_15307 ) , .ZN ( \u_fsm/phase_d[2] [1] ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20353 ( .A1 ( phfnn_1812 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16722 ) , 
    .B1 ( \u_folded_mac/op_a [3] ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16710 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16723 ) ) ;
NAND2_X1 ctmi_18503 ( .A1 ( state[0] ) , .A2 ( phfnn_1672 ) , 
    .ZN ( ctmn_15306 ) ) ;
NAND3_X1 ctmi_18504 ( .A1 ( state[0] ) , .A2 ( phfnn_1691 ) , 
    .A3 ( ctmn_14815 ) , .ZN ( ctmn_15307 ) ) ;
OAI22_X1 ctmi_18505 ( .A1 ( ctmn_14813 ) , .A2 ( ctmn_15306 ) , 
    .B1 ( phfnn_1672 ) , .B2 ( ctmn_15308 ) , .ZN ( \u_fsm/phase_d[2] [0] ) ) ;
NAND3_X1 ctmi_18506 ( .A1 ( state[0] ) , .A2 ( phfnn_1614 ) , 
    .A3 ( phfnn_1691 ) , .ZN ( ctmn_15308 ) ) ;
OAI22_X1 ctmi_18507 ( .A1 ( ctmn_14817 ) , .A2 ( ctmn_15310 ) , 
    .B1 ( ctmn_15307 ) , .B2 ( ctmn_15309 ) , .ZN ( \u_fsm/phase_d[1] [1] ) ) ;
NAND2_X1 ctmi_18508 ( .A1 ( state[0] ) , .A2 ( ctmn_15309 ) , 
    .ZN ( ctmn_15310 ) ) ;
NAND2_X1 ctmi_18509 ( .A1 ( ctmn_14797 ) , .A2 ( phfnn_1722 ) , 
    .ZN ( ctmn_15309 ) ) ;
OAI22_X1 ctmi_18510 ( .A1 ( ctmn_14812 ) , .A2 ( ctmn_15310 ) , 
    .B1 ( ctmn_15308 ) , .B2 ( ctmn_15309 ) , .ZN ( \u_fsm/phase_d[1] [0] ) ) ;
OAI22_X1 ctmi_18511 ( .A1 ( ctmn_15311 ) , .A2 ( ctmn_15313 ) , 
    .B1 ( ctmn_15307 ) , .B2 ( ctmn_15312 ) , .ZN ( \u_fsm/phase_d[0] [1] ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20431 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16770 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16731 ) , 
    .B1 ( \DP_OP_397_376_58205_J1/ctmn_16738 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16768 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_69 ) ) ;
NAND2_X1 ctmi_18513 ( .A1 ( state[0] ) , .A2 ( ctmn_15312 ) , 
    .ZN ( ctmn_15313 ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[11][1] ( .D ( N7353 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_2 ) , .SN ( HFSNET_79 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_760 ) , .QN ( \gap_sum[11] [1] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[11][0] ( .D ( N7354 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_2 ) , .SN ( HFSNET_82 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_761 ) , .QN ( \gap_sum[11] [0] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[10][12] ( .D ( N7342 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_1 ) , .SN ( HFSNET_77 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_762 ) , .QN ( \gap_sum[10] [12] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[10][11] ( .D ( N7343 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_1 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_763 ) , .QN ( \gap_sum[10] [11] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[10][10] ( .D ( N7344 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_1 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_764 ) , .QN ( \gap_sum[10] [10] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[10][9] ( .D ( N7345 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_1 ) , .SN ( HFSNET_80 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_765 ) , .QN ( \gap_sum[10] [9] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[10][8] ( .D ( N7346 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_1 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_766 ) , .QN ( \gap_sum[10] [8] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[10][7] ( .D ( N7347 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_1 ) , .SN ( HFSNET_91 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_767 ) , .QN ( \gap_sum[10] [7] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[10][6] ( .D ( N7348 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_1 ) , .SN ( HFSNET_93 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_768 ) , .QN ( \gap_sum[10] [6] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[10][5] ( .D ( N7349 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_1 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_769 ) , .QN ( \gap_sum[10] [5] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[10][4] ( .D ( N7350 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_1 ) , .SN ( HFSNET_80 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_770 ) , .QN ( \gap_sum[10] [4] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[10][3] ( .D ( N7351 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_1 ) , .SN ( HFSNET_83 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_771 ) , .QN ( \gap_sum[10] [3] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[10][2] ( .D ( N7352 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_1 ) , .SN ( HFSNET_79 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_772 ) , .QN ( \gap_sum[10] [2] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[10][1] ( .D ( N7353 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_1 ) , .SN ( HFSNET_79 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_773 ) , .QN ( \gap_sum[10] [1] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[10][0] ( .D ( N7354 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_1 ) , .SN ( HFSNET_82 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_774 ) , .QN ( \gap_sum[10] [0] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[9][12] ( .D ( N7342 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_15 ) , .SN ( HFSNET_77 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_775 ) , .QN ( \gap_sum[9] [12] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[9][11] ( .D ( N7343 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_15 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_776 ) , .QN ( \gap_sum[9] [11] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[9][10] ( .D ( N7344 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_15 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_777 ) , .QN ( \gap_sum[9] [10] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[9][9] ( .D ( N7345 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_15 ) , .SN ( HFSNET_80 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_778 ) , .QN ( \gap_sum[9] [9] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[9][8] ( .D ( N7346 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_15 ) , .SN ( HFSNET_91 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_779 ) , .QN ( \gap_sum[9] [8] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[9][7] ( .D ( N7347 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_15 ) , .SN ( HFSNET_91 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_780 ) , .QN ( \gap_sum[9] [7] ) ) ;
NAND2_X1 ctmi_18514 ( .A1 ( phfnn_1594 ) , .A2 ( phfnn_1722 ) , 
    .ZN ( ctmn_15312 ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[9][6] ( .D ( N7348 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_15 ) , .SN ( HFSNET_93 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_781 ) , .QN ( \gap_sum[9] [6] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[9][5] ( .D ( N7349 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_15 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_782 ) , .QN ( \gap_sum[9] [5] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[9][4] ( .D ( N7350 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_15 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_783 ) , .QN ( \gap_sum[9] [4] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[9][3] ( .D ( N7351 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_15 ) , .SN ( HFSNET_83 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_784 ) , .QN ( \gap_sum[9] [3] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[9][2] ( .D ( N7352 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_15 ) , .SN ( HFSNET_83 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_785 ) , .QN ( \gap_sum[9] [2] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[9][1] ( .D ( N7353 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_15 ) , .SN ( HFSNET_79 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_786 ) , .QN ( \gap_sum[9] [1] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[9][0] ( .D ( N7354 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_15 ) , .SN ( HFSNET_82 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_787 ) , .QN ( \gap_sum[9] [0] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[8][12] ( .D ( N7342 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_14 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_788 ) , .QN ( \gap_sum[8] [12] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[8][11] ( .D ( N7343 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_14 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_789 ) , .QN ( \gap_sum[8] [11] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[8][10] ( .D ( N7344 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_14 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_790 ) , .QN ( \gap_sum[8] [10] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[8][9] ( .D ( N7345 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_14 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_791 ) , .QN ( \gap_sum[8] [9] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[8][8] ( .D ( N7346 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_14 ) , .SN ( HFSNET_91 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_792 ) , .QN ( \gap_sum[8] [8] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[8][7] ( .D ( N7347 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_14 ) , .SN ( HFSNET_91 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_793 ) , .QN ( \gap_sum[8] [7] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[8][6] ( .D ( N7348 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_14 ) , .SN ( HFSNET_93 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_794 ) , .QN ( \gap_sum[8] [6] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[8][5] ( .D ( N7349 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_14 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_795 ) , .QN ( \gap_sum[8] [5] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[8][4] ( .D ( N7350 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_14 ) , .SN ( HFSNET_80 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_796 ) , .QN ( \gap_sum[8] [4] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[8][3] ( .D ( N7351 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_14 ) , .SN ( HFSNET_83 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_797 ) , .QN ( \gap_sum[8] [3] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[8][2] ( .D ( N7352 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_14 ) , .SN ( HFSNET_83 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_798 ) , .QN ( \gap_sum[8] [2] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[8][1] ( .D ( N7353 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_14 ) , .SN ( HFSNET_79 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_799 ) , .QN ( \gap_sum[8] [1] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[8][0] ( .D ( N7354 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_14 ) , .SN ( HFSNET_82 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_800 ) , .QN ( \gap_sum[8] [0] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[7][12] ( .D ( N7342 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_13 ) , .SN ( HFSNET_74 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_801 ) , .QN ( \gap_sum[7] [12] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[7][11] ( .D ( N7343 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_13 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_802 ) , .QN ( \gap_sum[7] [11] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[7][10] ( .D ( N7344 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_13 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_803 ) , .QN ( \gap_sum[7] [10] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[7][9] ( .D ( N7345 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_13 ) , .SN ( HFSNET_80 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_804 ) , .QN ( \gap_sum[7] [9] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[7][8] ( .D ( N7346 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_13 ) , .SN ( HFSNET_92 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_805 ) , .QN ( \gap_sum[7] [8] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[7][7] ( .D ( N7347 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_13 ) , .SN ( HFSNET_92 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_806 ) , .QN ( \gap_sum[7] [7] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[7][6] ( .D ( N7348 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_13 ) , .SN ( HFSNET_74 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_807 ) , .QN ( \gap_sum[7] [6] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[7][5] ( .D ( N7349 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_13 ) , .SN ( HFSNET_87 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_808 ) , .QN ( \gap_sum[7] [5] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[7][4] ( .D ( N7350 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_13 ) , .SN ( HFSNET_75 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_809 ) , .QN ( \gap_sum[7] [4] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[7][3] ( .D ( N7351 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_13 ) , .SN ( HFSNET_75 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_810 ) , .QN ( \gap_sum[7] [3] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[7][2] ( .D ( N7352 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_13 ) , .SN ( HFSNET_75 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_811 ) , .QN ( \gap_sum[7] [2] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[7][1] ( .D ( N7353 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_13 ) , .SN ( HFSNET_87 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_812 ) , .QN ( \gap_sum[7] [1] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[7][0] ( .D ( N7354 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_13 ) , .SN ( HFSNET_87 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_813 ) , .QN ( \gap_sum[7] [0] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[6][12] ( .D ( N7342 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_12 ) , .SN ( HFSNET_77 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_814 ) , .QN ( \gap_sum[6] [12] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[6][11] ( .D ( N7343 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_12 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_815 ) , .QN ( \gap_sum[6] [11] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[6][10] ( .D ( N7344 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_12 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_816 ) , .QN ( \gap_sum[6] [10] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[6][9] ( .D ( N7345 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_12 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_817 ) , .QN ( \gap_sum[6] [9] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[6][8] ( .D ( N7346 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_12 ) , .SN ( HFSNET_92 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_818 ) , .QN ( \gap_sum[6] [8] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[6][7] ( .D ( N7347 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_12 ) , .SN ( HFSNET_92 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_819 ) , .QN ( \gap_sum[6] [7] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[6][6] ( .D ( N7348 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_12 ) , .SN ( HFSNET_77 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_820 ) , .QN ( \gap_sum[6] [6] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[6][5] ( .D ( N7349 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_12 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_821 ) , .QN ( \gap_sum[6] [5] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[6][4] ( .D ( N7350 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_12 ) , .SN ( HFSNET_75 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_822 ) , .QN ( \gap_sum[6] [4] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[6][3] ( .D ( N7351 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_12 ) , .SN ( HFSNET_75 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_823 ) , .QN ( \gap_sum[6] [3] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[6][2] ( .D ( N7352 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_12 ) , .SN ( HFSNET_75 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_824 ) , .QN ( \gap_sum[6] [2] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[6][1] ( .D ( N7353 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_12 ) , .SN ( HFSNET_75 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_825 ) , .QN ( \gap_sum[6] [1] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[6][0] ( .D ( N7354 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_12 ) , .SN ( HFSNET_75 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_826 ) , .QN ( \gap_sum[6] [0] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[5][12] ( .D ( N7342 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_11 ) , .SN ( HFSNET_74 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_827 ) , .QN ( \gap_sum[5] [12] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[5][11] ( .D ( N7343 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_11 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_828 ) , .QN ( \gap_sum[5] [11] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[5][10] ( .D ( N7344 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_11 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_829 ) , .QN ( \gap_sum[5] [10] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[5][9] ( .D ( N7345 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_11 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_830 ) , .QN ( \gap_sum[5] [9] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[5][8] ( .D ( N7346 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_11 ) , .SN ( HFSNET_91 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_831 ) , .QN ( \gap_sum[5] [8] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[5][7] ( .D ( N7347 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_11 ) , .SN ( HFSNET_92 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_832 ) , .QN ( \gap_sum[5] [7] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[5][6] ( .D ( N7348 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_11 ) , .SN ( HFSNET_74 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_833 ) , .QN ( \gap_sum[5] [6] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[5][5] ( .D ( N7349 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_11 ) , .SN ( HFSNET_87 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_834 ) , .QN ( \gap_sum[5] [5] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[5][4] ( .D ( N7350 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_11 ) , .SN ( HFSNET_84 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_835 ) , .QN ( \gap_sum[5] [4] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[5][3] ( .D ( N7351 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_11 ) , .SN ( HFSNET_84 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_836 ) , .QN ( \gap_sum[5] [3] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[5][2] ( .D ( N7352 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_11 ) , .SN ( HFSNET_84 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_837 ) , .QN ( \gap_sum[5] [2] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[5][1] ( .D ( N7353 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_11 ) , .SN ( HFSNET_84 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_838 ) , .QN ( \gap_sum[5] [1] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[5][0] ( .D ( N7354 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_11 ) , .SN ( HFSNET_87 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_839 ) , .QN ( \gap_sum[5] [0] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[4][12] ( .D ( N7342 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_10 ) , .SN ( HFSNET_77 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_840 ) , .QN ( \gap_sum[4] [12] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[4][11] ( .D ( N7343 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_10 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_841 ) , .QN ( \gap_sum[4] [11] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[4][10] ( .D ( N7344 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_10 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_842 ) , .QN ( \gap_sum[4] [10] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[4][9] ( .D ( N7345 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_10 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_843 ) , .QN ( \gap_sum[4] [9] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[4][8] ( .D ( N7346 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_10 ) , .SN ( HFSNET_92 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_844 ) , .QN ( \gap_sum[4] [8] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[4][7] ( .D ( N7347 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_10 ) , .SN ( HFSNET_92 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_845 ) , .QN ( \gap_sum[4] [7] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[4][6] ( .D ( N7348 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_10 ) , .SN ( HFSNET_77 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_846 ) , .QN ( \gap_sum[4] [6] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[4][5] ( .D ( N7349 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_10 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_847 ) , .QN ( \gap_sum[4] [5] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[4][4] ( .D ( N7350 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_10 ) , .SN ( HFSNET_84 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_848 ) , .QN ( \gap_sum[4] [4] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[4][3] ( .D ( N7351 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_10 ) , .SN ( HFSNET_84 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_849 ) , .QN ( \gap_sum[4] [3] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[4][2] ( .D ( N7352 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_10 ) , .SN ( HFSNET_75 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_850 ) , .QN ( \gap_sum[4] [2] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[4][1] ( .D ( N7353 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_10 ) , .SN ( HFSNET_87 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_851 ) , .QN ( \gap_sum[4] [1] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[4][0] ( .D ( N7354 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_10 ) , .SN ( HFSNET_87 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_852 ) , .QN ( \gap_sum[4] [0] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[3][12] ( .D ( N7342 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_9 ) , .SN ( HFSNET_77 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_853 ) , .QN ( \gap_sum[3] [12] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[3][11] ( .D ( N7343 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_9 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_854 ) , .QN ( \gap_sum[3] [11] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[3][10] ( .D ( N7344 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_9 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_855 ) , .QN ( \gap_sum[3] [10] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[3][9] ( .D ( N7345 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_9 ) , .SN ( HFSNET_80 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_856 ) , .QN ( \gap_sum[3] [9] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[3][8] ( .D ( N7346 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_9 ) , .SN ( HFSNET_92 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_857 ) , .QN ( \gap_sum[3] [8] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[3][7] ( .D ( N7347 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_9 ) , .SN ( HFSNET_92 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_858 ) , .QN ( \gap_sum[3] [7] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[3][6] ( .D ( N7348 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_9 ) , .SN ( HFSNET_74 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_859 ) , .QN ( \gap_sum[3] [6] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[3][5] ( .D ( N7349 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_9 ) , .SN ( HFSNET_87 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_860 ) , .QN ( \gap_sum[3] [5] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[3][4] ( .D ( N7350 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_9 ) , .SN ( HFSNET_83 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_861 ) , .QN ( \gap_sum[3] [4] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[3][3] ( .D ( N7351 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_9 ) , .SN ( HFSNET_83 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_862 ) , .QN ( \gap_sum[3] [3] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[3][2] ( .D ( N7352 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_9 ) , .SN ( HFSNET_83 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_863 ) , .QN ( \gap_sum[3] [2] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[3][1] ( .D ( N7353 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_9 ) , .SN ( HFSNET_83 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_864 ) , .QN ( \gap_sum[3] [1] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[3][0] ( .D ( N7354 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_9 ) , .SN ( HFSNET_87 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_865 ) , .QN ( \gap_sum[3] [0] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[2][12] ( .D ( N7342 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_8 ) , .SN ( HFSNET_77 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_866 ) , .QN ( \gap_sum[2] [12] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[2][11] ( .D ( N7343 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_8 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_867 ) , .QN ( \gap_sum[2] [11] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[2][10] ( .D ( N7344 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_8 ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_868 ) , .QN ( \gap_sum[2] [10] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[2][9] ( .D ( N7345 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_8 ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_869 ) , .QN ( \gap_sum[2] [9] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[2][8] ( .D ( N7346 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_8 ) , .SN ( HFSNET_90 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_870 ) , .QN ( \gap_sum[2] [8] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[2][7] ( .D ( N7347 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_8 ) , .SN ( HFSNET_92 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_871 ) , .QN ( \gap_sum[2] [7] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[2][6] ( .D ( N7348 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_8 ) , .SN ( HFSNET_74 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_872 ) , .QN ( \gap_sum[2] [6] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[2][5] ( .D ( N7349 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_8 ) , .SN ( HFSNET_87 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_873 ) , .QN ( \gap_sum[2] [5] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[2][4] ( .D ( N7350 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_8 ) , .SN ( HFSNET_83 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_874 ) , .QN ( \gap_sum[2] [4] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[2][3] ( .D ( N7351 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_8 ) , .SN ( HFSNET_83 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_875 ) , .QN ( \gap_sum[2] [3] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[2][2] ( .D ( N7352 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_8 ) , .SN ( HFSNET_83 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_876 ) , .QN ( \gap_sum[2] [2] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[2][1] ( .D ( N7353 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_8 ) , .SN ( HFSNET_79 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_877 ) , .QN ( \gap_sum[2] [1] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[2][0] ( .D ( N7354 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_8 ) , .SN ( HFSNET_87 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_878 ) , .QN ( \gap_sum[2] [0] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[1][12] ( .D ( N7342 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_7 ) , .SN ( HFSNET_74 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_879 ) , .QN ( \gap_sum[1] [12] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[1][11] ( .D ( N7343 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_7 ) , .SN ( HFSNET_82 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_880 ) , .QN ( \gap_sum[1] [11] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[1][10] ( .D ( N7344 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_7 ) , .SN ( HFSNET_81 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_881 ) , .QN ( \gap_sum[1] [10] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[1][9] ( .D ( N7345 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_7 ) , .SN ( HFSNET_82 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_882 ) , .QN ( \gap_sum[1] [9] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[1][8] ( .D ( N7346 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_7 ) , .SN ( HFSNET_90 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_883 ) , .QN ( \gap_sum[1] [8] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[1][7] ( .D ( N7347 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_7 ) , .SN ( HFSNET_92 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_884 ) , .QN ( \gap_sum[1] [7] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[1][6] ( .D ( N7348 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_7 ) , .SN ( HFSNET_74 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_885 ) , .QN ( \gap_sum[1] [6] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[1][5] ( .D ( N7349 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_7 ) , .SN ( HFSNET_82 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_886 ) , .QN ( \gap_sum[1] [5] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[1][4] ( .D ( N7350 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_7 ) , .SN ( HFSNET_84 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_887 ) , .QN ( \gap_sum[1] [4] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[1][3] ( .D ( N7351 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_7 ) , .SN ( HFSNET_84 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_888 ) , .QN ( \gap_sum[1] [3] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[1][2] ( .D ( N7352 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_7 ) , .SN ( HFSNET_83 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_889 ) , .QN ( \gap_sum[1] [2] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[1][1] ( .D ( N7353 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_7 ) , .SN ( HFSNET_84 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_890 ) , .QN ( \gap_sum[1] [1] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[1][0] ( .D ( N7354 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg_7 ) , .SN ( HFSNET_87 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_891 ) , .QN ( \gap_sum[1] [0] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[0][12] ( .D ( N7342 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg ) , .SN ( HFSNET_77 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_892 ) , .QN ( \gap_sum[0] [12] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[0][11] ( .D ( N7343 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg ) , .SN ( HFSNET_86 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_893 ) , .QN ( \gap_sum[0] [11] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[0][10] ( .D ( N7344 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg ) , .SN ( HFSNET_85 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_894 ) , .QN ( \gap_sum[0] [10] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[0][9] ( .D ( N7345 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg ) , .SN ( HFSNET_80 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_895 ) , .QN ( \gap_sum[0] [9] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[0][8] ( .D ( N7346 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg ) , .SN ( HFSNET_92 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_896 ) , .QN ( \gap_sum[0] [8] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[0][7] ( .D ( N7347 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg ) , .SN ( HFSNET_92 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_897 ) , .QN ( \gap_sum[0] [7] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[0][6] ( .D ( N7348 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg ) , .SN ( HFSNET_74 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_898 ) , .QN ( \gap_sum[0] [6] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[0][5] ( .D ( N7349 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg ) , .SN ( HFSNET_87 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_899 ) , .QN ( \gap_sum[0] [5] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[0][4] ( .D ( N7350 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg ) , .SN ( HFSNET_84 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_900 ) , .QN ( \gap_sum[0] [4] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[0][3] ( .D ( N7351 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg ) , .SN ( HFSNET_84 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_901 ) , .QN ( \gap_sum[0] [3] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[0][2] ( .D ( N7352 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg ) , .SN ( HFSNET_84 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_902 ) , .QN ( \gap_sum[0] [2] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[0][1] ( .D ( N7353 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg ) , .SN ( HFSNET_84 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_903 ) , .QN ( \gap_sum[0] [1] ) ) ;
DFFS_X1 \u_folded_mac/gap_q_reg[0][0] ( .D ( N7354 ) , 
    .CK ( \clk_dp_clock_gate_u_folded_mac/gap_q_reg ) , .SN ( HFSNET_87 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_904 ) , .QN ( \gap_sum[0] [0] ) ) ;
DFFR_X1 \u_out_reg/busy_q_reg ( .D ( busy_d ) , .CK ( ZCTSNET_33 ) , 
    .RN ( HFSNET_131 ) , .Q ( busy ) , .QN ( SYNOPSYS_UNCONNECTED_905 ) ) ;
OR4_X1 ctmi_18516 ( .A1 ( ctmn_15510 ) , .A2 ( ctmn_15522 ) , 
    .A3 ( ctmn_15561 ) , .A4 ( ctmn_15582 ) , .ZN ( \u_folded_mac/op_w [7] ) ) ;
AOI221_X1 ctmi_18517 ( .B1 ( ctmn_15360 ) , .B2 ( ctmn_15361 ) , 
    .C1 ( ctmn_15362 ) , .C2 ( phfnn_1808 ) , .A ( ctmn_15509 ) , 
    .ZN ( ctmn_15510 ) ) ;
AOI21_X1 ctmi_18518 ( .B1 ( ctmn_15317 ) , .B2 ( ctmn_15321 ) , 
    .A ( ctmn_15359 ) , .ZN ( ctmn_15360 ) ) ;
NAND3_X1 ctmi_18519 ( .A1 ( ctmn_14964 ) , .A2 ( ctmn_15314 ) , 
    .A3 ( ctmn_15316 ) , .ZN ( ctmn_15317 ) ) ;
NAND2_X1 ctmi_18520 ( .A1 ( ctmn_14910 ) , .A2 ( phfnn_1619 ) , 
    .ZN ( ctmn_15314 ) ) ;
NAND2_X1 ctmi_18521 ( .A1 ( \cnt_idx[k][2] ) , .A2 ( ctmn_15315 ) , 
    .ZN ( ctmn_15316 ) ) ;
INV_X1 phfnr_buf_1496 ( .A ( ctmn_15608 ) , .ZN ( phfnn_1611 ) ) ;
NAND2_X1 ctmi_18523 ( .A1 ( ctmn_14939 ) , .A2 ( ctmn_15320 ) , 
    .ZN ( ctmn_15321 ) ) ;
NAND2_X1 ctmi_18524 ( .A1 ( ctmn_14910 ) , .A2 ( ctmn_15319 ) , 
    .ZN ( ctmn_15320 ) ) ;
AND2_X1 ctmi_18525 ( .A1 ( \cnt_idx[ic][2] ) , .A2 ( ctmn_15318 ) , 
    .ZN ( ctmn_15319 ) ) ;
NOR2_X1 ctmi_18526 ( .A1 ( ctmn_14837 ) , .A2 ( \cnt_idx[ic][0] ) , 
    .ZN ( ctmn_15318 ) ) ;
NAND4_X1 ctmi_18527 ( .A1 ( ctmn_15355 ) , .A2 ( ctmn_15356 ) , 
    .A3 ( HFSNET_7 ) , .A4 ( ctmn_15358 ) , .ZN ( ctmn_15359 ) ) ;
NOR2_X1 ctmi_18528 ( .A1 ( ctmn_15338 ) , .A2 ( ctmn_15354 ) , 
    .ZN ( ctmn_15355 ) ) ;
NAND3_X1 ctmi_18529 ( .A1 ( phfnn_1724 ) , .A2 ( ctmn_15333 ) , 
    .A3 ( ctmn_15337 ) , .ZN ( ctmn_15338 ) ) ;
NAND2_X1 ctmi_18530 ( .A1 ( ctmn_15323 ) , .A2 ( ctmn_15324 ) , 
    .ZN ( ctmn_15325 ) ) ;
NAND2_X1 ctmi_18531 ( .A1 ( ctmn_15322 ) , .A2 ( ctmn_14910 ) , 
    .ZN ( ctmn_15323 ) ) ;
INV_X1 phfnr_buf_1498 ( .A ( ctmn_15606 ) , .ZN ( phfnn_1613 ) ) ;
NAND2_X1 ctmi_18533 ( .A1 ( ctmn_15315 ) , .A2 ( ctmn_15156 ) , 
    .ZN ( ctmn_15324 ) ) ;
INV_X1 phfnr_buf_1609 ( .A ( ctmn_15325 ) , .ZN ( phfnn_1724 ) ) ;
OAI21_X1 ctmi_18535 ( .B1 ( ctmn_15329 ) , .B2 ( ctmn_15332 ) , 
    .A ( \cnt_idx[k][2] ) , .ZN ( ctmn_15333 ) ) ;
INV_X1 phfnr_buf_1499 ( .A ( ctmn_14815 ) , .ZN ( phfnn_1614 ) ) ;
INV_X1 phfnr_buf_1500 ( .A ( ctmn_15626 ) , .ZN ( phfnn_1615 ) ) ;
INV_X1 phfnr_buf_1501 ( .A ( ctmn_15747 ) , .ZN ( phfnn_1616 ) ) ;
INV_X1 phfnr_buf_1502 ( .A ( ctmn_15315 ) , .ZN ( phfnn_1617 ) ) ;
INV_X1 phfnr_buf_1503 ( .A ( ctmn_1285 ) , .ZN ( phfnn_1618 ) ) ;
INV_X1 phfnr_buf_1504 ( .A ( ctmn_1286 ) , .ZN ( phfnn_1619 ) ) ;
NAND2_X1 ctmi_18542 ( .A1 ( ctmn_14838 ) , .A2 ( phfnn_1634 ) , 
    .ZN ( ctmn_15337 ) ) ;
NAND2_X1 ctmi_18543 ( .A1 ( \cnt_idx[ic][0] ) , .A2 ( phfnn_1583 ) , 
    .ZN ( ctmn_15335 ) ) ;
INV_X1 phfnr_buf_1505 ( .A ( ctmn_15464 ) , .ZN ( phfnn_1620 ) ) ;
INV_X1 phfnr_buf_1519 ( .A ( ctmn_15335 ) , .ZN ( phfnn_1634 ) ) ;
NAND4_X1 ctmi_18546 ( .A1 ( ctmn_15342 ) , .A2 ( phfnn_1725 ) , 
    .A3 ( ctmn_15352 ) , .A4 ( ctmn_15353 ) , .ZN ( ctmn_15354 ) ) ;
INV_X1 phfnr_buf_1506 ( .A ( ctmn_15566 ) , .ZN ( phfnn_1621 ) ) ;
INV_X1 phfnr_buf_1507 ( .A ( ctmn_14846 ) , .ZN ( phfnn_1622 ) ) ;
AND2_X1 ctmi_18549 ( .A1 ( ctmn_14842 ) , .A2 ( ctmn_15318 ) , 
    .ZN ( ctmn_15339 ) ) ;
INV_X1 phfnr_buf_1508 ( .A ( ctmn_15565 ) , .ZN ( phfnn_1623 ) ) ;
NOR2_X1 ctmTdsLR_2_2128 ( .A1 ( ctmn_14777 ) , .A2 ( tmp_net1867 ) , 
    .ZN ( ctmn_14781 ) ) ;
NAND2_X1 ctmi_18552 ( .A1 ( ctmn_15322 ) , .A2 ( phfnn_1583 ) , 
    .ZN ( ctmn_15343 ) ) ;
NAND2_X1 ctmi_18553 ( .A1 ( ctmn_15315 ) , .A2 ( ctmn_14910 ) , 
    .ZN ( ctmn_15344 ) ) ;
INV_X2 HFSINV_237_1769 ( .A ( ctmn_14924 ) , .ZN ( HFSNET_29 ) ) ;
INV_X1 ctmi_18152 ( .A ( clkgt_enable_net_89 ) , .ZN ( ctmn_15154 ) ) ;
INV_X1 HFSINV_400_1762 ( .A ( ctmn_14792 ) , .ZN ( HFSNET_22 ) ) ;
OAI21_X1 ctmi_18154 ( .B1 ( ctmn_15160 ) , .B2 ( ctmn_15002 ) , 
    .A ( ctmn_15172 ) , .ZN ( \u_folded_mac/acc_base [20] ) ) ;
BUF_X4 ZCTSBUF_1375_2769 ( .A ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , 
    .Z ( ZCTSNET_0 ) ) ;
AND3_X1 ctmi_18555 ( .A1 ( ctmn_15347 ) , .A2 ( phfnn_1664 ) , 
    .A3 ( ctmn_15351 ) , .ZN ( ctmn_15352 ) ) ;
NAND2_X1 ctmi_18556 ( .A1 ( \cnt_idx[k][2] ) , .A2 ( ctmn_15322 ) , 
    .ZN ( ctmn_15347 ) ) ;
INV_X1 phfnr_buf_1511 ( .A ( ctmn_14798 ) , .ZN ( phfnn_1626 ) ) ;
NAND3_X1 ctmi_18558 ( .A1 ( \cnt_idx[ic][0] ) , .A2 ( ctmn_14838 ) , 
    .A3 ( phfnn_1579 ) , .ZN ( ctmn_15351 ) ) ;
NAND2_X1 ctmi_18559 ( .A1 ( \cnt_idx[k][0] ) , .A2 ( \cnt_idx[k][1] ) , 
    .ZN ( ctmn_15349 ) ) ;
INV_X1 HFSINV_299_1748 ( .A ( ctmn_14923 ) , .ZN ( HFSNET_10 ) ) ;
AOI22_X1 ctmi_19405 ( .A1 ( \u_shift_reg/lb1_q[2] [7] ) , .A2 ( ctmn_15606 ) , 
    .B1 ( \u_shift_reg/lb1_q[1] [7] ) , .B2 ( phfnn_1646 ) , 
    .ZN ( ctmn_16194 ) ) ;
OAI211_X1 ctmi_18786 ( .C1 ( ctmn_15586 ) , .C2 ( ctmn_15603 ) , 
    .A ( ctmn_15607 ) , .B ( ctmn_15631 ) , .ZN ( \u_folded_mac/op_w [6] ) ) ;
AND2_X1 ctmi_18209 ( .A1 ( copt_net_1913 ) , .A2 ( shift_en ) , 
    .ZN ( \u_shift_reg/N3 ) ) ;
NAND2_X1 ctmi_18192 ( .A1 ( \u_folded_mac/N110 ) , .A2 ( HFSNET_52 ) , 
    .ZN ( N7342 ) ) ;
OAI21_X1 ctmi_18173 ( .B1 ( ctmn_15160 ) , .B2 ( ctmn_14990 ) , 
    .A ( ctmn_15172 ) , .ZN ( \u_folded_mac/acc_base [19] ) ) ;
OAI21_X1 ctmi_18174 ( .B1 ( ctmn_15160 ) , .B2 ( ctmn_14991 ) , 
    .A ( ctmn_15172 ) , .ZN ( \u_folded_mac/acc_base [18] ) ) ;
OAI21_X1 ctmi_18175 ( .B1 ( ctmn_15160 ) , .B2 ( ctmn_14992 ) , 
    .A ( ctmn_15172 ) , .ZN ( \u_folded_mac/acc_base [17] ) ) ;
OAI21_X1 ctmi_18176 ( .B1 ( ctmn_15160 ) , .B2 ( ctmn_14993 ) , 
    .A ( ctmn_15172 ) , .ZN ( \u_folded_mac/acc_base [16] ) ) ;
OAI21_X1 ctmi_18177 ( .B1 ( ctmn_15160 ) , .B2 ( ctmn_14996 ) , 
    .A ( ctmn_15172 ) , .ZN ( \u_folded_mac/acc_base [15] ) ) ;
NOR2_X1 ctmi_18178 ( .A1 ( ctmn_14914 ) , .A2 ( ctmn_14918 ) , 
    .ZN ( clkgt_enable_net_32 ) ) ;
NAND2_X1 ctmi_18179 ( .A1 ( ctmn_14763 ) , .A2 ( HFSNET_73 ) , 
    .ZN ( \u_fsm/N7 ) ) ;
NAND2_X1 ctmi_18180 ( .A1 ( HFSNET_47 ) , .A2 ( ctmn_14758 ) , 
    .ZN ( ctmn_15173 ) ) ;
NAND2_X1 ctmi_18181 ( .A1 ( ctmn_14763 ) , .A2 ( ctmn_14774 ) , 
    .ZN ( \u_fsm/N8 ) ) ;
INV_X1 phfnr_buf_1513 ( .A ( ctmn_14976 ) , .ZN ( phfnn_1628 ) ) ;
NOR4_X1 ctmTdsLR_1_2869 ( .A1 ( ctmn_14864 ) , .A2 ( ctmn_14863 ) , 
    .A3 ( ctmn_14858 ) , .A4 ( ctmn_14855 ) , .ZN ( phfnn_1733 ) ) ;
CLKBUF_X1 ropt_h_inst_2934 ( .A ( \u_shift_reg/N139 ) , .Z ( ropt_net_1943 ) ) ;
INV_X1 HFSINV_1100_1777 ( .A ( clkgt_nextstate_net_66 ) , .ZN ( HFSNET_36 ) ) ;
INV_X1 phfnr_buf_1514 ( .A ( ctmn_14805 ) , .ZN ( phfnn_1629 ) ) ;
INV_X1 HFSINV_278_1749 ( .A ( ctmn_15322 ) , .ZN ( HFSNET_11 ) ) ;
OAI21_X1 ctmi_18190 ( .B1 ( ctmn_15160 ) , .B2 ( ctmn_14995 ) , 
    .A ( ctmn_15172 ) , .ZN ( \u_folded_mac/acc_base [13] ) ) ;
OAI21_X1 ctmi_18191 ( .B1 ( ctmn_15160 ) , .B2 ( ctmn_15124 ) , 
    .A ( ctmn_15172 ) , .ZN ( \u_folded_mac/acc_base [12] ) ) ;
NAND2_X1 ctmi_18193 ( .A1 ( \u_folded_mac/N109 ) , .A2 ( HFSNET_52 ) , 
    .ZN ( N7343 ) ) ;
CLKBUF_X1 ZCTSBUF_326_2770 ( .A ( \clk_dp_clock_gate_u_shift_reg/lb1_q_reg ) , 
    .Z ( ZCTSNET_1 ) ) ;
INV_X1 ctmTdsLR_1_2118 ( .A ( ctmn_15300 ) , .ZN ( tmp_net1864 ) ) ;
BUF_X4 sbcto_ht1_inst_2849 ( .A ( ctsctobgt_ht1_0 ) , .Z ( sbcto_ht1_0 ) ) ;
AND2_X1 ctmi_19991 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][4] [5] ) , .ZN ( \u_shift_reg/N193 ) ) ;
NAND2_X1 ctmi_18197 ( .A1 ( phfnn_1806 ) , .A2 ( ctmn_14788 ) , 
    .ZN ( ctmn_15177 ) ) ;
OAI22_X1 ctmi_18198 ( .A1 ( ctmn_15179 ) , .A2 ( phfnn_1643 ) , 
    .B1 ( ctmn_15160 ) , .B2 ( acc_q[11] ) , .ZN ( ctmn_15180 ) ) ;
NAND2_X1 ctmi_18199 ( .A1 ( ctmn_15160 ) , .A2 ( ctmn_14761 ) , 
    .ZN ( ctmn_15179 ) ) ;
NAND3_X1 ctmi_18200 ( .A1 ( ctmn_15184 ) , .A2 ( ctmn_15171 ) , 
    .A3 ( ctmn_15188 ) , .ZN ( \u_folded_mac/acc_base [10] ) ) ;
AOI22_X1 ctmi_18201 ( .A1 ( HFSNET_19 ) , .A2 ( acc_q[10] ) , 
    .B1 ( phfnn_1794 ) , .B2 ( ctmn_15183 ) , .ZN ( ctmn_15184 ) ) ;
NAND2_X1 ctmi_18202 ( .A1 ( ctmn_14797 ) , .A2 ( ctmn_15160 ) , 
    .ZN ( ctmn_15181 ) ) ;
INV_X1 phfnr_buf_1679 ( .A ( ctmn_15181 ) , .ZN ( phfnn_1794 ) ) ;
INV_X1 phfnr_buf_1517 ( .A ( ctmn_15351 ) , .ZN ( phfnn_1632 ) ) ;
NAND3_X1 ctmi_18205 ( .A1 ( phfnn_1807 ) , .A2 ( ctmn_14918 ) , 
    .A3 ( ctmn_15187 ) , .ZN ( ctmn_15188 ) ) ;
NAND2_X1 ctmi_18206 ( .A1 ( \cnt_idx[oc][3] ) , .A2 ( phfnn_1793 ) , 
    .ZN ( ctmn_15185 ) ) ;
INV_X1 phfnr_buf_1692 ( .A ( ctmn_15185 ) , .ZN ( phfnn_1807 ) ) ;
NAND2_X1 ctmi_18208 ( .A1 ( \cnt_idx[oc][1] ) , .A2 ( ctmn_14804 ) , 
    .ZN ( ctmn_15187 ) ) ;
AND2_X1 ctmi_18210 ( .A1 ( copt_net_1901 ) , .A2 ( shift_en ) , 
    .ZN ( \u_shift_reg/N4 ) ) ;
AND2_X1 ctmi_18211 ( .A1 ( copt_net_1910 ) , .A2 ( shift_en ) , 
    .ZN ( \u_shift_reg/N5 ) ) ;
AND2_X1 ctmi_18212 ( .A1 ( copt_net_1907 ) , .A2 ( shift_en ) , 
    .ZN ( \u_shift_reg/N6 ) ) ;
AND2_X1 ctmi_18213 ( .A1 ( copt_net_1904 ) , .A2 ( shift_en ) , 
    .ZN ( \u_shift_reg/N7 ) ) ;
AND2_X1 ctmi_18214 ( .A1 ( copt_net_1898 ) , .A2 ( shift_en ) , 
    .ZN ( \u_shift_reg/N8 ) ) ;
AND2_X1 ctmi_18215 ( .A1 ( data_in ) , .A2 ( shift_en ) , 
    .ZN ( \u_shift_reg/N9 ) ) ;
AND2_X1 ctmi_18216 ( .A1 ( HFSNET_51 ) , .A2 ( \u_shift_reg/lb1_q[4] [7] ) , 
    .ZN ( \u_shift_reg/N10 ) ) ;
AND2_X1 ctmi_18217 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[4] [6] ) , 
    .ZN ( \u_shift_reg/N11 ) ) ;
NAND2_X1 ctmi_18561 ( .A1 ( ctmn_15322 ) , .A2 ( ctmn_15156 ) , 
    .ZN ( ctmn_15353 ) ) ;
AND2_X1 ctmi_18218 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[4] [5] ) , 
    .ZN ( \u_shift_reg/N12 ) ) ;
AND2_X1 ctmi_18219 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[4] [4] ) , 
    .ZN ( \u_shift_reg/N13 ) ) ;
AND2_X1 ctmi_18220 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[4] [3] ) , 
    .ZN ( \u_shift_reg/N14 ) ) ;
NAND2_X1 ctmi_18562 ( .A1 ( ctmn_15322 ) , .A2 ( phfnn_1579 ) , 
    .ZN ( ctmn_15356 ) ) ;
CLKBUF_X1 HFSBUF_206_1746 ( .A ( ctmn_14959 ) , .Z ( HFSNET_8 ) ) ;
AND2_X1 ctmi_18221 ( .A1 ( HFSNET_51 ) , .A2 ( \u_shift_reg/lb1_q[4] [2] ) , 
    .ZN ( \u_shift_reg/N15 ) ) ;
AND2_X1 ctmi_18222 ( .A1 ( HFSNET_51 ) , .A2 ( \u_shift_reg/lb1_q[4] [1] ) , 
    .ZN ( \u_shift_reg/N16 ) ) ;
AND2_X1 ctmi_18223 ( .A1 ( HFSNET_51 ) , .A2 ( \u_shift_reg/lb1_q[4] [0] ) , 
    .ZN ( \u_shift_reg/N17 ) ) ;
AND2_X1 ctmi_18224 ( .A1 ( HFSNET_51 ) , .A2 ( \u_shift_reg/lb1_q[3] [7] ) , 
    .ZN ( \u_shift_reg/N18 ) ) ;
NAND2_X1 ctmi_18564 ( .A1 ( \cnt_idx[k][1] ) , .A2 ( ctmn_15319 ) , 
    .ZN ( ctmn_15358 ) ) ;
NAND2_X1 ctmi_19406 ( .A1 ( \u_shift_reg/lb1_q[0] [7] ) , .A2 ( ctmn_15539 ) , 
    .ZN ( ctmn_16195 ) ) ;
AND2_X1 ctmi_18225 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[3] [6] ) , 
    .ZN ( \u_shift_reg/N19 ) ) ;
NAND2_X1 ctmi_18565 ( .A1 ( phfnn_1579 ) , .A2 ( ctmn_15332 ) , 
    .ZN ( ctmn_15361 ) ) ;
AOI221_X1 ctmi_19333 ( .B1 ( ctmn_16172 ) , .B2 ( ctmn_14787 ) , 
    .C1 ( phfnn_1581 ) , .C2 ( phfnn_1644 ) , .A ( ctmn_16173 ) , 
    .ZN ( ctmn_16174 ) ) ;
AND2_X1 ctmi_18226 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[3] [5] ) , 
    .ZN ( \u_shift_reg/N20 ) ) ;
AND2_X1 ctmi_18227 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[3] [4] ) , 
    .ZN ( \u_shift_reg/N21 ) ) ;
AND2_X1 ctmi_18228 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[3] [3] ) , 
    .ZN ( \u_shift_reg/N22 ) ) ;
AND2_X1 ctmi_18229 ( .A1 ( HFSNET_51 ) , .A2 ( \u_shift_reg/lb1_q[3] [2] ) , 
    .ZN ( \u_shift_reg/N23 ) ) ;
AND2_X1 ctmi_18230 ( .A1 ( HFSNET_51 ) , .A2 ( \u_shift_reg/lb1_q[3] [1] ) , 
    .ZN ( \u_shift_reg/N24 ) ) ;
AND2_X1 ctmi_18231 ( .A1 ( HFSNET_51 ) , .A2 ( \u_shift_reg/lb1_q[3] [0] ) , 
    .ZN ( \u_shift_reg/N25 ) ) ;
AND2_X1 ctmi_18232 ( .A1 ( HFSNET_51 ) , .A2 ( \u_shift_reg/lb1_q[2] [7] ) , 
    .ZN ( \u_shift_reg/N26 ) ) ;
AND2_X1 ctmi_18233 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[2] [6] ) , 
    .ZN ( \u_shift_reg/N27 ) ) ;
AND2_X1 ctmi_18234 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[2] [5] ) , 
    .ZN ( \u_shift_reg/N28 ) ) ;
AND2_X1 ctmi_18235 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[2] [4] ) , 
    .ZN ( \u_shift_reg/N29 ) ) ;
AND2_X1 ctmi_18236 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[2] [3] ) , 
    .ZN ( \u_shift_reg/N30 ) ) ;
AND2_X1 ctmi_18237 ( .A1 ( HFSNET_51 ) , .A2 ( \u_shift_reg/lb1_q[2] [2] ) , 
    .ZN ( \u_shift_reg/N31 ) ) ;
AND2_X1 ctmi_18238 ( .A1 ( HFSNET_51 ) , .A2 ( \u_shift_reg/lb1_q[2] [1] ) , 
    .ZN ( \u_shift_reg/N32 ) ) ;
AND2_X1 ctmi_18239 ( .A1 ( HFSNET_51 ) , .A2 ( \u_shift_reg/lb1_q[2] [0] ) , 
    .ZN ( \u_shift_reg/N33 ) ) ;
AND2_X1 ctmi_18240 ( .A1 ( HFSNET_51 ) , .A2 ( \u_shift_reg/lb1_q[1] [7] ) , 
    .ZN ( \u_shift_reg/N34 ) ) ;
AND2_X1 ctmi_18241 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[1] [6] ) , 
    .ZN ( \u_shift_reg/N35 ) ) ;
AND2_X1 ctmi_18242 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[1] [5] ) , 
    .ZN ( \u_shift_reg/N36 ) ) ;
AND2_X1 ctmi_18243 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[1] [4] ) , 
    .ZN ( \u_shift_reg/N37 ) ) ;
AND2_X1 ctmi_18244 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[1] [3] ) , 
    .ZN ( \u_shift_reg/N38 ) ) ;
AND2_X1 ctmi_18245 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[1] [2] ) , 
    .ZN ( \u_shift_reg/N39 ) ) ;
AND2_X1 ctmi_18246 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[1] [1] ) , 
    .ZN ( \u_shift_reg/N40 ) ) ;
AND2_X1 ctmi_18247 ( .A1 ( ctmn_15173 ) , .A2 ( \u_shift_reg/lb1_q[1] [0] ) , 
    .ZN ( \u_shift_reg/N41 ) ) ;
AND2_X1 ctmi_18248 ( .A1 ( \u_fsm/N8 ) , .A2 ( ctmn_15190 ) , 
    .ZN ( \u_shift_reg/N42 ) ) ;
AOI22_X1 ctmi_18249 ( .A1 ( state[1] ) , .A2 ( ctmn_15189 ) , 
    .B1 ( ctmn_14851 ) , .B2 ( ctmn_14782 ) , .ZN ( ctmn_15190 ) ) ;
NAND2_X1 ctmi_18250 ( .A1 ( ctmn_14822 ) , .A2 ( ctmn_14785 ) , 
    .ZN ( ctmn_15189 ) ) ;
OAI22_X2 ctmi_18251 ( .A1 ( HFSNET_0 ) , .A2 ( phfnn_1803 ) , 
    .B1 ( HFSNET_1 ) , .B2 ( ctmn_15003 ) , .ZN ( clkgt_nextstate_net_64 ) ) ;
INV_X1 HFSINV_1150_1779 ( .A ( clkgt_nextstate_net_64 ) , .ZN ( HFSNET_38 ) ) ;
INV_X1 phfnr_buf_1518 ( .A ( ctmn_14926 ) , .ZN ( phfnn_1633 ) ) ;
INV_X1 phfnr_buf_1520 ( .A ( ctmn_15647 ) , .ZN ( phfnn_1635 ) ) ;
INV_X1 phfnr_buf_1521 ( .A ( ctmn_14771 ) , .ZN ( phfnn_1636 ) ) ;
INV_X1 phfnr_buf_1522 ( .A ( ctmn_14810 ) , .ZN ( phfnn_1637 ) ) ;
OAI22_X2 ctmi_18257 ( .A1 ( HFSNET_0 ) , .A2 ( ctmn_15119 ) , 
    .B1 ( HFSNET_1 ) , .B2 ( ctmn_15096 ) , .ZN ( clkgt_nextstate_net_60 ) ) ;
INV_X1 HFSINV_1003_1781 ( .A ( clkgt_nextstate_net_60 ) , .ZN ( HFSNET_40 ) ) ;
INV_X1 phfnr_buf_1523 ( .A ( ctmn_14775 ) , .ZN ( phfnn_1638 ) ) ;
OAI22_X2 ctmi_18260 ( .A1 ( HFSNET_0 ) , .A2 ( ctmn_15093 ) , 
    .B1 ( HFSNET_1 ) , .B2 ( phfnn_1718 ) , .ZN ( N2257 ) ) ;
INV_X1 HFSINV_1725_1773 ( .A ( N2257 ) , .ZN ( HFSNET_32 ) ) ;
NOR2_X1 ctmi_18262 ( .A1 ( ctmn_15154 ) , .A2 ( N2257 ) , 
    .ZN ( \u_shift_reg/N48 ) ) ;
AOI22_X2 ctmi_18263 ( .A1 ( ctmn_15195 ) , .A2 ( ctmn_15002 ) , 
    .B1 ( phfnn_1802 ) , .B2 ( HFSNET_1 ) , .ZN ( N2265 ) ) ;
AOI21_X1 ctmi_18264 ( .B1 ( ctmn_14999 ) , .B2 ( ctmn_15194 ) , 
    .A ( HFSNET_1 ) , .ZN ( ctmn_15195 ) ) ;
OAI22_X1 ctmi_18265 ( .A1 ( ctmn_14795 ) , .A2 ( acc_q[6] ) , 
    .B1 ( \cnt_idx[layer][1] ) , .B2 ( acc_q[7] ) , .ZN ( ctmn_15194 ) ) ;
NAND2_X1 ctmTdsLR_1_2084 ( .A1 ( ctmn_15095 ) , .A2 ( ctmn_15096 ) , 
    .ZN ( tmp_net1849 ) ) ;
NAND2_X1 ctmi_18566 ( .A1 ( phfnn_1583 ) , .A2 ( ctmn_15332 ) , 
    .ZN ( ctmn_15362 ) ) ;
NAND4_X1 ctmi_18567 ( .A1 ( ctmn_15377 ) , .A2 ( phfnn_1782 ) , 
    .A3 ( ctmn_15390 ) , .A4 ( ctmn_15391 ) , .ZN ( ctmn_15392 ) ) ;
AND3_X1 ctmi_18568 ( .A1 ( ctmn_15363 ) , .A2 ( HFSNET_23 ) , 
    .A3 ( phfnn_1792 ) , .ZN ( ctmn_15377 ) ) ;
NAND2_X1 ctmi_18569 ( .A1 ( ctmn_15156 ) , .A2 ( ctmn_15319 ) , 
    .ZN ( ctmn_15363 ) ) ;
NAND4_X1 ctmi_18570 ( .A1 ( ctmn_15366 ) , .A2 ( ctmn_15370 ) , 
    .A3 ( ctmn_15373 ) , .A4 ( phfnn_1657 ) , .ZN ( ctmn_15375 ) ) ;
INV_X1 phfnr_buf_1524 ( .A ( ctmn_15273 ) , .ZN ( phfnn_1639 ) ) ;
NAND2_X1 ctmi_18572 ( .A1 ( ctmn_15320 ) , .A2 ( ctmn_15361 ) , 
    .ZN ( ctmn_15364 ) ) ;
INV_X1 phfnr_buf_1562 ( .A ( ctmn_15353 ) , .ZN ( phfnn_1677 ) ) ;
NOR2_X1 ctmi_18574 ( .A1 ( ctmn_15325 ) , .A2 ( ctmn_15369 ) , 
    .ZN ( ctmn_15370 ) ) ;
INV_X1 phfnr_buf_1525 ( .A ( ctmn_14930 ) , .ZN ( phfnn_1640 ) ) ;
INV_X1 phfnr_buf_1526 ( .A ( ctmn_14953 ) , .ZN ( phfnn_1641 ) ) ;
NAND2_X1 ctmTdsLR_2_2085 ( .A1 ( tmp_net1849 ) , .A2 ( ctmn_15119 ) , 
    .ZN ( phfnn_1817 ) ) ;
INV_X1 phfnr_buf_1528 ( .A ( ctmn_14982 ) , .ZN ( phfnn_1643 ) ) ;
NAND2_X1 ctmi_18579 ( .A1 ( \cnt_idx[k][2] ) , .A2 ( phfnn_1619 ) , 
    .ZN ( ctmn_15371 ) ) ;
INV_X1 phfnr_buf_1587 ( .A ( ctmn_15371 ) , .ZN ( phfnn_1702 ) ) ;
INV_X1 phfnr_buf_1529 ( .A ( ctmn_15511 ) , .ZN ( phfnn_1644 ) ) ;
INV_X1 phfnr_buf_1677 ( .A ( ctmn_15375 ) , .ZN ( phfnn_1792 ) ) ;
NAND2_X1 ctmi_18583 ( .A1 ( phfnn_1725 ) , .A2 ( ctmn_15337 ) , 
    .ZN ( ctmn_15378 ) ) ;
INV_X1 phfnr_buf_1667 ( .A ( ctmn_15378 ) , .ZN ( phfnn_1782 ) ) ;
INV_X1 phfnr_buf_1530 ( .A ( ctmn_15512 ) , .ZN ( phfnn_1645 ) ) ;
INV_X1 phfnr_buf_1531 ( .A ( ctmn_15555 ) , .ZN ( phfnn_1646 ) ) ;
NAND2_X1 ctmi_18587 ( .A1 ( phfnn_1684 ) , .A2 ( ctmn_15384 ) , 
    .ZN ( ctmn_15385 ) ) ;
NOR2_X2 ctmi_18588 ( .A1 ( ctmn_14836 ) , .A2 ( ctmn_15381 ) , 
    .ZN ( ctmn_15382 ) ) ;
NAND2_X1 ctmi_18589 ( .A1 ( ctmn_15156 ) , .A2 ( ctmn_15380 ) , 
    .ZN ( ctmn_15381 ) ) ;
NOR2_X1 ctmi_18590 ( .A1 ( ctmn_14842 ) , .A2 ( \cnt_idx[ic][1] ) , 
    .ZN ( ctmn_15380 ) ) ;
INV_X1 phfnr_buf_1569 ( .A ( ctmn_15382 ) , .ZN ( phfnn_1684 ) ) ;
NAND2_X1 ctmi_18592 ( .A1 ( phfnn_1579 ) , .A2 ( ctmn_15329 ) , 
    .ZN ( ctmn_15384 ) ) ;
INV_X1 phfnr_buf_1648 ( .A ( ctmn_15385 ) , .ZN ( phfnn_1763 ) ) ;
NOR2_X2 ctmi_18594 ( .A1 ( ctmn_14842 ) , .A2 ( ctmn_15388 ) , 
    .ZN ( ctmn_15389 ) ) ;
NAND2_X1 ctmi_18595 ( .A1 ( \cnt_idx[k][2] ) , .A2 ( phfnn_1600 ) , 
    .ZN ( ctmn_15388 ) ) ;
NAND2_X1 ctmi_18596 ( .A1 ( phfnn_1583 ) , .A2 ( ctmn_15319 ) , 
    .ZN ( ctmn_15391 ) ) ;
INV_X1 phfnr_buf_1693 ( .A ( ctmn_15392 ) , .ZN ( phfnn_1808 ) ) ;
OAI221_X1 ctmi_18598 ( .B1 ( ctmn_15479 ) , .B2 ( ctmn_15487 ) , 
    .C1 ( ctmn_15507 ) , .C2 ( phfnn_1745 ) , .A ( ctmn_14787 ) , 
    .ZN ( ctmn_15509 ) ) ;
AOI22_X1 ctmi_18599 ( .A1 ( ctmn_15408 ) , .A2 ( ctmn_15439 ) , 
    .B1 ( ctmn_15474 ) , .B2 ( ctmn_15478 ) , .ZN ( ctmn_15479 ) ) ;
INV_X1 HFSINV_342_1760 ( .A ( ctmn_14949 ) , .ZN ( HFSNET_20 ) ) ;
NAND2_X1 ctmi_18601 ( .A1 ( ctmn_15394 ) , .A2 ( ctmn_15395 ) , 
    .ZN ( ctmn_15396 ) ) ;
NAND2_X1 ctmi_18602 ( .A1 ( \cnt_idx[k][2] ) , .A2 ( ctmn_15332 ) , 
    .ZN ( ctmn_15394 ) ) ;
NAND2_X1 ctmi_18603 ( .A1 ( \cnt_idx[k][2] ) , .A2 ( ctmn_15319 ) , 
    .ZN ( ctmn_15395 ) ) ;
INV_X1 phfnr_buf_1628 ( .A ( ctmn_15396 ) , .ZN ( phfnn_1743 ) ) ;
NAND2_X1 ctmi_18605 ( .A1 ( phfnn_1711 ) , .A2 ( phfnn_1671 ) , 
    .ZN ( ctmn_15402 ) ) ;
NAND2_X1 ctmi_20317 ( .A1 ( \u_shift_reg/N1 ) , .A2 ( state[0] ) , 
    .ZN ( ctmn_16697 ) ) ;
INV_X1 phfnr_buf_1596 ( .A ( ctmn_15389 ) , .ZN ( phfnn_1711 ) ) ;
NOR2_X2 ctmi_18607 ( .A1 ( ctmn_14836 ) , .A2 ( ctmn_15399 ) , 
    .ZN ( ctmn_15400 ) ) ;
NAND2_X1 ctmi_18608 ( .A1 ( ctmn_14910 ) , .A2 ( ctmn_15380 ) , 
    .ZN ( ctmn_15399 ) ) ;
INV_X1 phfnr_buf_1556 ( .A ( ctmn_15400 ) , .ZN ( phfnn_1671 ) ) ;
INV_X1 phfnr_buf_1666 ( .A ( ctmn_15402 ) , .ZN ( phfnn_1781 ) ) ;
NAND2_X1 ctmi_18611 ( .A1 ( phfnn_1749 ) , .A2 ( ctmn_15371 ) , 
    .ZN ( ctmn_15406 ) ) ;
NAND2_X1 ctmi_18612 ( .A1 ( ctmn_15314 ) , .A2 ( phfnn_1653 ) , 
    .ZN ( ctmn_15404 ) ) ;
INV_X1 phfnr_buf_1634 ( .A ( ctmn_15404 ) , .ZN ( phfnn_1749 ) ) ;
INV_X1 phfnr_buf_1672 ( .A ( ctmn_15406 ) , .ZN ( phfnn_1787 ) ) ;
OAI22_X1 ctmi_18615 ( .A1 ( ctmn_15409 ) , .A2 ( ctmn_15422 ) , 
    .B1 ( ctmn_15436 ) , .B2 ( phfnn_1655 ) , .ZN ( ctmn_15439 ) ) ;
INV_X1 HFSINV_1270_1758 ( .A ( ctmn_15160 ) , .ZN ( HFSNET_19 ) ) ;
OAI222_X1 ctmTdsLR_1_2086 ( .A1 ( ctmn_16696 ) , .A2 ( \u_shift_reg/N1 ) , 
    .B1 ( ctmn_16696 ) , .B2 ( ctmn_16698 ) , .C1 ( \u_fsm/warm_q[0] [0] ) , 
    .C2 ( ctmn_16697 ) , .ZN ( SEQMAP_NET_7456 ) ) ;
NAND4_X1 ctmi_18618 ( .A1 ( phfnn_1740 ) , .A2 ( HFSNET_7 ) , 
    .A3 ( ctmn_15421 ) , .A4 ( ctmn_15363 ) , .ZN ( ctmn_15422 ) ) ;
NAND2_X1 ctmi_18619 ( .A1 ( ctmn_15411 ) , .A2 ( ctmn_15412 ) , 
    .ZN ( ctmn_15413 ) ) ;
NAND2_X1 ctmi_18620 ( .A1 ( \cnt_idx[k][2] ) , .A2 ( ctmn_15339 ) , 
    .ZN ( ctmn_15411 ) ) ;
NAND2_X1 ctmi_18621 ( .A1 ( \cnt_idx[k][2] ) , .A2 ( phfnn_1618 ) , 
    .ZN ( ctmn_15412 ) ) ;
INV_X1 phfnr_buf_1625 ( .A ( ctmn_15413 ) , .ZN ( phfnn_1740 ) ) ;
OAI22_X1 ctmi_18623 ( .A1 ( ctmn_15416 ) , .A2 ( ctmn_15417 ) , 
    .B1 ( ctmn_15419 ) , .B2 ( HFSNET_16 ) , .ZN ( ctmn_15421 ) ) ;
NAND2_X1 ctmi_18624 ( .A1 ( ctmn_14941 ) , .A2 ( ctmn_15415 ) , 
    .ZN ( ctmn_15416 ) ) ;
NAND2_X1 ctmi_18625 ( .A1 ( phfnn_1579 ) , .A2 ( ctmn_15339 ) , 
    .ZN ( ctmn_15415 ) ) ;
NAND2_X1 ctmi_18626 ( .A1 ( ctmn_15320 ) , .A2 ( phfnn_1657 ) , 
    .ZN ( ctmn_15417 ) ) ;
NAND2_X1 ctmi_18627 ( .A1 ( HFSNET_29 ) , .A2 ( ctmn_15418 ) , 
    .ZN ( ctmn_15419 ) ) ;
NAND2_X1 ctmi_18628 ( .A1 ( \cnt_idx[ic][2] ) , .A2 ( phfnn_1634 ) , 
    .ZN ( ctmn_15418 ) ) ;
AND2_X1 ctmTdsLR_1_2087 ( .A1 ( ctmn_15412 ) , .A2 ( ctmn_15583 ) , 
    .ZN ( phfnn_1758 ) ) ;
OAI221_X1 ctmi_18630 ( .B1 ( phfnn_1777 ) , .B2 ( phfnn_1740 ) , 
    .C1 ( phfnn_1777 ) , .C2 ( ctmn_15430 ) , .A ( N1847 ) , 
    .ZN ( ctmn_15436 ) ) ;
NAND2_X1 ctmi_1734 ( .A1 ( ctmn_15349 ) , .A2 ( \cnt_idx[k][2] ) , 
    .ZN ( ctmn_16700 ) ) ;
AND3_X1 ctmi_18632 ( .A1 ( ctmn_15347 ) , .A2 ( ctmn_15361 ) , 
    .A3 ( ctmn_15423 ) , .ZN ( ctmn_15424 ) ) ;
NAND2_X1 ctmi_18633 ( .A1 ( phfnn_1579 ) , .A2 ( ctmn_15319 ) , 
    .ZN ( ctmn_15423 ) ) ;
INV_X1 phfnr_buf_1662 ( .A ( N1846 ) , .ZN ( phfnn_1777 ) ) ;
INV_X1 phfnr_buf_1533 ( .A ( ctmn_14979 ) , .ZN ( phfnn_1648 ) ) ;
NAND2_X1 ctmi_18636 ( .A1 ( ctmn_14961 ) , .A2 ( ctmn_15358 ) , 
    .ZN ( ctmn_15427 ) ) ;
INV_X1 phfnr_buf_1534 ( .A ( ctmn_15557 ) , .ZN ( phfnn_1649 ) ) ;
INV_X1 phfnr_buf_1535 ( .A ( ctmn_15316 ) , .ZN ( phfnn_1650 ) ) ;
INV_X1 HFSINV_390_1737 ( .A ( ctmn_15151 ) , .ZN ( HFSNET_0 ) ) ;
INV_X1 phfnr_buf_1536 ( .A ( ctmn_15324 ) , .ZN ( phfnn_1651 ) ) ;
INV_X1 HFSINV_878_1740 ( .A ( ctmn_15415 ) , .ZN ( HFSNET_3 ) ) ;
NAND2_X1 ctmi_18642 ( .A1 ( phfnn_1634 ) , .A2 ( ctmn_15380 ) , 
    .ZN ( ctmn_15432 ) ) ;
INV_X1 phfnr_buf_1617 ( .A ( ctmn_15432 ) , .ZN ( phfnn_1732 ) ) ;
NAND2_X1 ctmi_18644 ( .A1 ( phfnn_1599 ) , .A2 ( ctmn_15156 ) , 
    .ZN ( ctmn_15437 ) ) ;
INV_X1 phfnr_buf_1540 ( .A ( ctmn_15437 ) , .ZN ( phfnn_1655 ) ) ;
OAI221_X1 ctmi_18646 ( .B1 ( ctmn_15440 ) , .B2 ( ctmn_15446 ) , 
    .C1 ( ctmn_15449 ) , .C2 ( ctmn_15458 ) , .A ( ctmn_15473 ) , 
    .ZN ( ctmn_15474 ) ) ;
NAND2_X1 ctmi_18647 ( .A1 ( ctmn_15158 ) , .A2 ( HFSNET_18 ) , 
    .ZN ( ctmn_15440 ) ) ;
NAND4_X1 ctmi_18648 ( .A1 ( ctmn_15442 ) , .A2 ( ctmn_15443 ) , 
    .A3 ( ctmn_15445 ) , .A4 ( ctmn_15437 ) , .ZN ( ctmn_15446 ) ) ;
INV_X1 phfnr_buf_1537 ( .A ( ctmn_15344 ) , .ZN ( phfnn_1652 ) ) ;
INV_X1 phfnr_buf_1581 ( .A ( ctmn_15394 ) , .ZN ( phfnn_1696 ) ) ;
NOR2_X1 ctmi_18651 ( .A1 ( ctmn_15406 ) , .A2 ( ctmn_15413 ) , 
    .ZN ( ctmn_15443 ) ) ;
INV_X1 phfnr_buf_1538 ( .A ( ctmn_15369 ) , .ZN ( phfnn_1653 ) ) ;
INV_X1 phfnr_buf_1547 ( .A ( ctmn_15395 ) , .ZN ( phfnn_1662 ) ) ;
NAND2_X1 ctmi_18654 ( .A1 ( ctmn_15448 ) , .A2 ( phfnn_1664 ) , 
    .ZN ( ctmn_15449 ) ) ;
INV_X1 phfnr_buf_1539 ( .A ( ctmn_15332 ) , .ZN ( phfnn_1654 ) ) ;
INV_X1 phfnr_buf_1579 ( .A ( ctmn_15361 ) , .ZN ( phfnn_1694 ) ) ;
AOI22_X1 ctmi_18657 ( .A1 ( ctmn_15454 ) , .A2 ( ctmn_15362 ) , 
    .B1 ( ctmn_15455 ) , .B2 ( ctmn_15457 ) , .ZN ( ctmn_15458 ) ) ;
AOI21_X1 ctmi_18658 ( .B1 ( HFSNET_14 ) , .B2 ( ctmn_15452 ) , 
    .A ( ctmn_15453 ) , .ZN ( ctmn_15454 ) ) ;
NAND3_X1 ctmi_18659 ( .A1 ( ctmn_14956 ) , .A2 ( ctmn_15451 ) , 
    .A3 ( ctmn_15415 ) , .ZN ( ctmn_15452 ) ) ;
INV_X1 phfnr_buf_1541 ( .A ( ctmn_15517 ) , .ZN ( phfnn_1656 ) ) ;
INV_X1 phfnr_buf_1546 ( .A ( ctmn_15391 ) , .ZN ( phfnn_1661 ) ) ;
NAND2_X1 ctmi_18662 ( .A1 ( HFSNET_7 ) , .A2 ( ctmn_15412 ) , 
    .ZN ( ctmn_15453 ) ) ;
NAND2_X1 ctmi_18663 ( .A1 ( phfnn_1655 ) , .A2 ( ctmn_14842 ) , 
    .ZN ( ctmn_15455 ) ) ;
AND3_X1 ctmi_18664 ( .A1 ( ctmn_15415 ) , .A2 ( ctmn_14959 ) , 
    .A3 ( ctmn_15456 ) , .ZN ( ctmn_15457 ) ) ;
INV_X1 phfnr_buf_1542 ( .A ( ctmn_15475 ) , .ZN ( phfnn_1657 ) ) ;
NAND2_X1 ctmi_18666 ( .A1 ( ctmn_15465 ) , .A2 ( ctmn_15472 ) , 
    .ZN ( ctmn_15473 ) ) ;
NOR2_X1 ctmi_18667 ( .A1 ( ctmn_15462 ) , .A2 ( ctmn_15464 ) , 
    .ZN ( ctmn_15465 ) ) ;
NAND3_X1 ctmi_18668 ( .A1 ( phfnn_1787 ) , .A2 ( phfnn_1740 ) , 
    .A3 ( ctmn_15461 ) , .ZN ( ctmn_15462 ) ) ;
INV_X1 phfnr_buf_1543 ( .A ( ctmn_15481 ) , .ZN ( phfnn_1658 ) ) ;
INV_X1 phfnr_buf_1544 ( .A ( ctmn_15320 ) , .ZN ( phfnn_1659 ) ) ;
OAI22_X1 ctmi_19334 ( .A1 ( ctmn_16144 ) , .A2 ( ctmn_16169 ) , 
    .B1 ( ctmn_16171 ) , .B2 ( ctmn_14945 ) , .ZN ( ctmn_16172 ) ) ;
INV_X1 phfnr_buf_1545 ( .A ( ctmn_15363 ) , .ZN ( phfnn_1660 ) ) ;
INV_X1 phfnr_buf_1548 ( .A ( ctmn_15423 ) , .ZN ( phfnn_1663 ) ) ;
INV_X1 phfnr_buf_1549 ( .A ( ctmn_15459 ) , .ZN ( phfnn_1664 ) ) ;
OAI222_X1 ctmi_18674 ( .A1 ( HFSNET_16 ) , .A2 ( ctmn_15467 ) , 
    .B1 ( HFSNET_16 ) , .B2 ( ctmn_15470 ) , .C1 ( ctmn_15440 ) , 
    .C2 ( ctmn_15471 ) , .ZN ( ctmn_15472 ) ) ;
NAND3_X1 ctmi_18675 ( .A1 ( ctmn_15466 ) , .A2 ( ctmn_15324 ) , 
    .A3 ( ctmn_15316 ) , .ZN ( ctmn_15467 ) ) ;
AND3_X1 ctmi_18676 ( .A1 ( phfnn_1684 ) , .A2 ( ctmn_15415 ) , 
    .A3 ( ctmn_14966 ) , .ZN ( ctmn_15466 ) ) ;
AOI21_X1 ctmi_18677 ( .B1 ( ctmn_15437 ) , .B2 ( ctmn_15466 ) , 
    .A ( ctmn_15469 ) , .ZN ( ctmn_15470 ) ) ;
NOR2_X1 ctmi_18678 ( .A1 ( ctmn_15468 ) , .A2 ( ctmn_15409 ) , 
    .ZN ( ctmn_15469 ) ) ;
NAND3_X1 ctmi_18679 ( .A1 ( ctmn_14936 ) , .A2 ( ctmn_15343 ) , 
    .A3 ( ctmn_15394 ) , .ZN ( ctmn_15468 ) ) ;
NAND3_X1 ctmi_18680 ( .A1 ( ctmn_14949 ) , .A2 ( phfnn_1743 ) , 
    .A3 ( ctmn_15415 ) , .ZN ( ctmn_15471 ) ) ;
NOR2_X1 ctmi_18681 ( .A1 ( ctmn_15477 ) , .A2 ( phfnn_1732 ) , 
    .ZN ( ctmn_15478 ) ) ;
NAND2_X1 ctmi_18682 ( .A1 ( ctmn_15476 ) , .A2 ( phfnn_1665 ) , 
    .ZN ( ctmn_15477 ) ) ;
INV_X1 phfnr_buf_1550 ( .A ( ctmn_15341 ) , .ZN ( phfnn_1665 ) ) ;
NOR4_X1 ctmTdsLR_1_2090 ( .A1 ( ctmn_15817 ) , .A2 ( ctmn_15690 ) , 
    .A3 ( ctmn_15489 ) , .A4 ( ctmn_15475 ) , .ZN ( phfnn_1778 ) ) ;
NAND2_X1 ctmi_18685 ( .A1 ( N1845 ) , .A2 ( ctmn_15384 ) , 
    .ZN ( ctmn_15487 ) ) ;
INV_X1 HFSINV_906_1742 ( .A ( ctmn_15411 ) , .ZN ( HFSNET_5 ) ) ;
INV_X1 phfnr_buf_1554 ( .A ( ctmn_15642 ) , .ZN ( phfnn_1669 ) ) ;
INV_X1 phfnr_buf_1555 ( .A ( ctmn_15753 ) , .ZN ( phfnn_1670 ) ) ;
INV_X1 phfnr_buf_1557 ( .A ( ctmn_14794 ) , .ZN ( phfnn_1672 ) ) ;
NAND2_X1 ctmi_18690 ( .A1 ( ctmn_15156 ) , .A2 ( ctmn_15329 ) , 
    .ZN ( ctmn_15482 ) ) ;
INV_X1 phfnr_buf_1594 ( .A ( ctmn_15482 ) , .ZN ( phfnn_1709 ) ) ;
NAND3_X1 ctmTdsLR_2_2099 ( .A1 ( \u_fsm/fl_layer_d [1] ) , 
    .A2 ( \u_fsm/fl_layer_d [0] ) , .A3 ( tmp_net1853 ) , .ZN ( ctmn_14887 ) ) ;
NAND4_X1 ctmi_18693 ( .A1 ( phfnn_1796 ) , .A2 ( ctmn_15506 ) , 
    .A3 ( ctmn_15395 ) , .A4 ( HFSNET_18 ) , .ZN ( ctmn_15507 ) ) ;
OR3_X1 ctmi_18694 ( .A1 ( ctmn_15488 ) , .A2 ( ctmn_15492 ) , 
    .A3 ( ctmn_15501 ) , .ZN ( ctmn_15502 ) ) ;
NAND2_X1 ctmi_18695 ( .A1 ( ctmn_15442 ) , .A2 ( ctmn_15316 ) , 
    .ZN ( ctmn_15488 ) ) ;
NAND2_X1 ctmi_18696 ( .A1 ( ctmn_15491 ) , .A2 ( ctmn_15344 ) , 
    .ZN ( ctmn_15492 ) ) ;
NOR2_X1 ctmi_18697 ( .A1 ( ctmn_15489 ) , .A2 ( HFSNET_12 ) , 
    .ZN ( ctmn_15491 ) ) ;
NAND2_X1 ctmi_18698 ( .A1 ( ctmn_15343 ) , .A2 ( ctmn_15423 ) , 
    .ZN ( ctmn_15489 ) ) ;
INV_X1 HFSINV_248_1750 ( .A ( ctmn_15337 ) , .ZN ( HFSNET_12 ) ) ;
NAND4_X1 ctmi_18700 ( .A1 ( phfnn_1724 ) , .A2 ( ctmn_15495 ) , 
    .A3 ( ctmn_15497 ) , .A4 ( ctmn_15500 ) , .ZN ( ctmn_15501 ) ) ;
INV_X1 phfnr_buf_1559 ( .A ( ctmn_15323 ) , .ZN ( phfnn_1674 ) ) ;
INV_X1 phfnr_buf_1563 ( .A ( ctmn_15356 ) , .ZN ( phfnn_1678 ) ) ;
INV_X1 phfnr_buf_1561 ( .A ( ctmn_15347 ) , .ZN ( phfnn_1676 ) ) ;
INV_X1 phfnr_buf_1560 ( .A ( ctmn_15343 ) , .ZN ( phfnn_1675 ) ) ;
INV_X1 phfnr_buf_1564 ( .A ( ctmn_15553 ) , .ZN ( phfnn_1679 ) ) ;
INV_X1 phfnr_buf_1565 ( .A ( ctmn_15573 ) , .ZN ( phfnn_1680 ) ) ;
INV_X1 phfnr_buf_1566 ( .A ( ctmn_1287 ) , .ZN ( phfnn_1681 ) ) ;
INV_X1 phfnr_buf_1567 ( .A ( ctmn_15628 ) , .ZN ( phfnn_1682 ) ) ;
INV_X1 phfnr_buf_1681 ( .A ( ctmn_15502 ) , .ZN ( phfnn_1796 ) ) ;
AOI21_X1 ctmi_18710 ( .B1 ( ctmn_15382 ) , .B2 ( phfnn_1604 ) , 
    .A ( ctmn_15505 ) , .ZN ( ctmn_15506 ) ) ;
NAND3_X1 ctmi_18711 ( .A1 ( phfnn_1592 ) , .A2 ( ctmn_14807 ) , 
    .A3 ( ctmn_15353 ) , .ZN ( ctmn_15505 ) ) ;
INV_X1 phfnr_buf_1568 ( .A ( ctmn_15571 ) , .ZN ( phfnn_1683 ) ) ;
INV_X1 phfnr_buf_1630 ( .A ( ctmn_15455 ) , .ZN ( phfnn_1745 ) ) ;
OAI221_X1 ctmi_18714 ( .B1 ( phfnn_1590 ) , .B2 ( ctmn_15511 ) , 
    .C1 ( phfnn_1590 ) , .C2 ( ctmn_15514 ) , .A ( ctmn_15521 ) , 
    .ZN ( ctmn_15522 ) ) ;
NAND2_X1 ctmi_18715 ( .A1 ( phfnn_1594 ) , .A2 ( \cnt_idx[k][2] ) , 
    .ZN ( ctmn_15511 ) ) ;
NAND2_X1 ctmi_18716 ( .A1 ( \cnt_idx[oc][1] ) , .A2 ( phfnn_1645 ) , 
    .ZN ( ctmn_15514 ) ) ;
NAND2_X1 ctmi_18717 ( .A1 ( phfnn_1594 ) , .A2 ( phfnn_1579 ) , 
    .ZN ( ctmn_15512 ) ) ;
INV_X1 phfnr_buf_1570 ( .A ( ctmn_15637 ) , .ZN ( phfnn_1685 ) ) ;
OAI21_X1 ctmi_18719 ( .B1 ( phfnn_1681 ) , .B2 ( ctmn_15520 ) , 
    .A ( ctmn_15254 ) , .ZN ( ctmn_15521 ) ) ;
INV_X1 phfnr_buf_1571 ( .A ( ctmn_15644 ) , .ZN ( phfnn_1686 ) ) ;
NAND2_X1 ctmi_18721 ( .A1 ( ctmn_14797 ) , .A2 ( phfnn_1578 ) , 
    .ZN ( ctmn_15515 ) ) ;
OR4_X1 ctmi_19407 ( .A1 ( ctmn_16235_CDR1 ) , .A2 ( ctmn_16240_CDR1 ) , 
    .A3 ( ctmn_16245_CDR1 ) , .A4 ( ctmn_16250_CDR1 ) , 
    .ZN ( \u_folded_mac/op_a [6] ) ) ;
OAI22_X1 ctmi_19335 ( .A1 ( phfnn_1709 ) , .A2 ( ctmn_16131 ) , 
    .B1 ( ctmn_16132 ) , .B2 ( ctmn_16143 ) , .ZN ( ctmn_16144 ) ) ;
AOI211_X1 ctmi_19257 ( .C1 ( phfnn_1599 ) , .C2 ( phfnn_1623 ) , 
    .A ( ctmn_16061_CDR1 ) , .B ( ctmn_16063_CDR1 ) , 
    .ZN ( ctmn_16064_CDR1 ) ) ;
AND2_X1 ctmTdsLR_1_2093 ( .A1 ( ctmn_14805 ) , .A2 ( ctmn_14918 ) , 
    .ZN ( phfnn_1673 ) ) ;
NAND2_X1 ctmi_18723 ( .A1 ( ctmn_14797 ) , .A2 ( phfnn_1599 ) , 
    .ZN ( ctmn_15517 ) ) ;
NAND4_X1 ctmTdsLR_2_2109 ( .A1 ( ctmn_14783 ) , .A2 ( ctmn_14810 ) , 
    .A3 ( ctmn_14775 ) , .A4 ( ctmn_14831 ) , .ZN ( tmp_net1859 ) ) ;
INV_X1 phfnr_buf_1574 ( .A ( ctmn_15971 ) , .ZN ( phfnn_1689 ) ) ;
NAND4_X1 ctmi_18726 ( .A1 ( ctmn_15542 ) , .A2 ( ctmn_15549 ) , 
    .A3 ( ctmn_15554 ) , .A4 ( ctmn_15560 ) , .ZN ( ctmn_15561 ) ) ;
AOI22_X1 ctmi_18727 ( .A1 ( ctmn_15528 ) , .A2 ( ctmn_15538 ) , 
    .B1 ( \cnt_idx[oc][0] ) , .B2 ( phfnn_1690 ) , .ZN ( ctmn_15542 ) ) ;
NAND4_X1 ctmi_18728 ( .A1 ( ctmn_15318 ) , .A2 ( ctmn_15524 ) , 
    .A3 ( ctmn_15525 ) , .A4 ( ctmn_15527 ) , .ZN ( ctmn_15528 ) ) ;
OAI221_X1 ctmi_19408 ( .B1 ( ctmn_16200 ) , .B2 ( ctmn_14846 ) , 
    .C1 ( ctmn_15565 ) , .C2 ( ctmn_16205 ) , .A ( ctmn_16234_CDR1 ) , 
    .ZN ( ctmn_16235_CDR1 ) ) ;
AOI22_X1 ctmi_18729 ( .A1 ( phfnn_1579 ) , .A2 ( ctmn_15523 ) , 
    .B1 ( ctmn_14910 ) , .B2 ( ctmn_15243 ) , .ZN ( ctmn_15524 ) ) ;
AND2_X1 ctmi_18730 ( .A1 ( ctmn_14789 ) , .A2 ( \cnt_idx[oc][0] ) , 
    .ZN ( ctmn_15523 ) ) ;
NAND2_X1 ctmi_18731 ( .A1 ( \cnt_idx[k][2] ) , .A2 ( phfnn_1592 ) , 
    .ZN ( ctmn_15525 ) ) ;
NAND4_X1 ctmi_18732 ( .A1 ( ctmn_14912 ) , .A2 ( ctmn_14918 ) , 
    .A3 ( phfnn_1604 ) , .A4 ( ctmn_15526 ) , .ZN ( ctmn_15527 ) ) ;
NAND2_X1 ctmi_18733 ( .A1 ( \cnt_idx[oc][0] ) , .A2 ( ctmn_14804 ) , 
    .ZN ( ctmn_15526 ) ) ;
AOI211_X1 ctmi_18734 ( .C1 ( \cnt_idx[ic][0] ) , .C2 ( ctmn_15529 ) , 
    .A ( phfnn_1593 ) , .B ( ctmn_15537 ) , .ZN ( ctmn_15538 ) ) ;
NAND4_X1 ctmi_18735 ( .A1 ( phfnn_1579 ) , .A2 ( \cnt_idx[ic][1] ) , 
    .A3 ( ctmn_14802 ) , .A4 ( ctmn_15241 ) , .ZN ( ctmn_15529 ) ) ;
AOI21_X1 ctmi_18736 ( .B1 ( phfnn_1692 ) , .B2 ( ctmn_14912 ) , 
    .A ( ctmn_15536 ) , .ZN ( ctmn_15537 ) ) ;
NAND2_X1 ctmi_18737 ( .A1 ( ctmn_15249 ) , .A2 ( ctmn_15169 ) , 
    .ZN ( ctmn_15530 ) ) ;
AOI221_X1 ctmi_19409 ( .B1 ( ctmn_15322 ) , .B2 ( \gap_sum[7] [12] ) , 
    .C1 ( ctmn_15315 ) , .C2 ( \gap_sum[3] [12] ) , .A ( ctmn_16199_CDR1 ) , 
    .ZN ( ctmn_16200 ) ) ;
INV_X1 phfnr_buf_1577 ( .A ( ctmn_15530 ) , .ZN ( phfnn_1692 ) ) ;
NAND4_X1 ctmi_18739 ( .A1 ( ctmn_15532 ) , .A2 ( ctmn_14837 ) , 
    .A3 ( ctmn_15534 ) , .A4 ( ctmn_15535 ) , .ZN ( ctmn_15536 ) ) ;
AOI22_X1 ctmi_18740 ( .A1 ( ctmn_14930 ) , .A2 ( ctmn_14910 ) , 
    .B1 ( \cnt_idx[k][2] ) , .B2 ( phfnn_1612 ) , .ZN ( ctmn_15532 ) ) ;
NAND3_X1 ctmi_19410 ( .A1 ( ctmn_16196_CDR1 ) , .A2 ( ctmn_16197_CDR1 ) , 
    .A3 ( ctmn_16198 ) , .ZN ( ctmn_16199_CDR1 ) ) ;
OR4_X1 ctmi_19074 ( .A1 ( ctmn_15869 ) , .A2 ( ctmn_15944 ) , 
    .A3 ( ctmn_15958 ) , .A4 ( ctmn_15961 ) , .ZN ( \u_folded_mac/op_w [3] ) ) ;
NAND2_X1 ctmi_18741 ( .A1 ( phfnn_1583 ) , .A2 ( phfnn_1582 ) , 
    .ZN ( ctmn_15534 ) ) ;
INV_X1 phfnr_buf_1575 ( .A ( ctmn_15540 ) , .ZN ( phfnn_1690 ) ) ;
NAND2_X1 ctmi_18743 ( .A1 ( phfnn_1579 ) , .A2 ( ctmn_14804 ) , 
    .ZN ( ctmn_15535 ) ) ;
NAND2_X1 ctmi_18744 ( .A1 ( \cnt_idx[oc][1] ) , .A2 ( ctmn_15539 ) , 
    .ZN ( ctmn_15540 ) ) ;
NAND4_X1 ctmi_19336 ( .A1 ( phfnn_1764 ) , .A2 ( ctmn_15673 ) , 
    .A3 ( ctmn_15411 ) , .A4 ( ctmn_16130 ) , .ZN ( ctmn_16131 ) ) ;
INV_X1 phfnr_buf_1576 ( .A ( ctmn_14819 ) , .ZN ( phfnn_1691 ) ) ;
INV_X1 phfnr_buf_1578 ( .A ( ctmn_15412 ) , .ZN ( phfnn_1693 ) ) ;
NOR2_X1 ctmTdsLR_2_2119 ( .A1 ( tmp_net1864 ) , .A2 ( ctmn_15297 ) , 
    .ZN ( ctmn_15304 ) ) ;
OAI21_X1 ctmTdsLR_1_2120 ( .B1 ( ctmn_15162 ) , .B2 ( ctmn_14804 ) , 
    .A ( ctmn_15177 ) , .ZN ( tmp_net1865 ) ) ;
INV_X1 phfnr_buf_1583 ( .A ( ctmn_15551 ) , .ZN ( phfnn_1698 ) ) ;
NOR2_X1 ctmi_18750 ( .A1 ( ctmn_15545 ) , .A2 ( ctmn_15547 ) , 
    .ZN ( ctmn_15548 ) ) ;
NAND2_X1 ctmi_18751 ( .A1 ( ctmn_15270 ) , .A2 ( ctmn_14802 ) , 
    .ZN ( ctmn_15545 ) ) ;
NAND2_X1 ctmi_18752 ( .A1 ( ctmn_15156 ) , .A2 ( ctmn_15546 ) , 
    .ZN ( ctmn_15547 ) ) ;
INV_X1 phfnr_buf_1584 ( .A ( ctmn_15640 ) , .ZN ( phfnn_1699 ) ) ;
OAI21_X1 ctmi_18754 ( .B1 ( ctmn_15551 ) , .B2 ( ctmn_15553 ) , 
    .A ( ctmn_15545 ) , .ZN ( ctmn_15554 ) ) ;
MUX2_X1 ctmi_19075 ( .A ( phfnn_1727 ) , .B ( ctmn_15551 ) , 
    .S ( ctmn_15868 ) , .Z ( ctmn_15869 ) ) ;
INV_X1 phfnr_buf_1585 ( .A ( ctmn_15158 ) , .ZN ( phfnn_1700 ) ) ;
AOI22_X1 ctmi_19411 ( .A1 ( \gap_sum[6] [12] ) , .A2 ( ctmn_15319 ) , 
    .B1 ( \gap_sum[0] [12] ) , .B2 ( phfnn_1619 ) , .ZN ( ctmn_16196_CDR1 ) ) ;
NAND4_X1 ctmi_19258 ( .A1 ( ctmn_15654 ) , .A2 ( ctmn_16050_CDR1 ) , 
    .A3 ( ctmn_16057_CDR1 ) , .A4 ( ctmn_16060_CDR1 ) , 
    .ZN ( ctmn_16061_CDR1 ) ) ;
INV_X1 phfnr_buf_1649 ( .A ( ctmn_15810 ) , .ZN ( phfnn_1764 ) ) ;
INV_X1 phfnr_buf_1586 ( .A ( ctmn_15314 ) , .ZN ( phfnn_1701 ) ) ;
INV_X1 phfnr_buf_1588 ( .A ( ctmn_15547 ) , .ZN ( phfnn_1703 ) ) ;
INV_X1 phfnr_buf_1589 ( .A ( ctmn_15632 ) , .ZN ( phfnn_1704 ) ) ;
OAI21_X1 ctmi_18759 ( .B1 ( ctmn_15556 ) , .B2 ( ctmn_15559 ) , 
    .A ( ctmn_14802 ) , .ZN ( ctmn_15560 ) ) ;
NOR2_X1 ctmi_18760 ( .A1 ( ctmn_14788 ) , .A2 ( ctmn_15555 ) , 
    .ZN ( ctmn_15556 ) ) ;
NAND2_X1 ctmi_18761 ( .A1 ( phfnn_1594 ) , .A2 ( ctmn_14910 ) , 
    .ZN ( ctmn_15555 ) ) ;
AOI21_X1 ctmi_18762 ( .B1 ( ctmn_15557 ) , .B2 ( ctmn_14802 ) , 
    .A ( ctmn_15558 ) , .ZN ( ctmn_15559 ) ) ;
NOR2_X1 ctmi_18763 ( .A1 ( ctmn_14940 ) , .A2 ( phfnn_1596 ) , 
    .ZN ( ctmn_15557 ) ) ;
NAND2_X1 ctmi_18764 ( .A1 ( \cnt_idx[k][2] ) , .A2 ( phfnn_1656 ) , 
    .ZN ( ctmn_15558 ) ) ;
OAI211_X1 ctmi_18765 ( .C1 ( ctmn_15170 ) , .C2 ( phfnn_1699 ) , 
    .A ( ctmn_15579 ) , .B ( ctmn_15581 ) , .ZN ( ctmn_15582 ) ) ;
INV_X1 phfnr_buf_1590 ( .A ( ctmn_15634 ) , .ZN ( phfnn_1705 ) ) ;
AOI211_X1 ctmi_18767 ( .C1 ( phfnn_1622 ) , .C2 ( ctmn_15563 ) , 
    .A ( ctmn_15575 ) , .B ( ctmn_15578 ) , .ZN ( ctmn_15579 ) ) ;
OAI21_X1 ctmi_18768 ( .B1 ( ctmn_14842 ) , .B2 ( \cnt_idx[ic][0] ) , 
    .A ( phfnn_1617 ) , .ZN ( ctmn_15563 ) ) ;
OAI221_X1 ctmi_18769 ( .B1 ( ctmn_15564 ) , .B2 ( ctmn_15565 ) , 
    .C1 ( phfnn_1682 ) , .C2 ( ctmn_15569 ) , .A ( ctmn_15574 ) , 
    .ZN ( ctmn_15575 ) ) ;
NAND2_X1 ctmi_18770 ( .A1 ( \cnt_idx[ic][2] ) , .A2 ( \cnt_idx[ic][0] ) , 
    .ZN ( ctmn_15564 ) ) ;
NAND2_X1 ctmi_18771 ( .A1 ( phfnn_1576 ) , .A2 ( \cnt_idx[ic][3] ) , 
    .ZN ( ctmn_15565 ) ) ;
INV_X1 phfnr_buf_1591 ( .A ( ctmn_15736 ) , .ZN ( phfnn_1706 ) ) ;
NAND2_X1 ctmi_18773 ( .A1 ( ctmn_14797 ) , .A2 ( ctmn_15318 ) , 
    .ZN ( ctmn_15566 ) ) ;
INV_X1 phfnr_buf_1592 ( .A ( ctmn_15672 ) , .ZN ( phfnn_1707 ) ) ;
INV_X1 phfnr_buf_1593 ( .A ( ctmn_15384 ) , .ZN ( phfnn_1708 ) ) ;
AOI22_X1 ctmi_18776 ( .A1 ( ctmn_15241 ) , .A2 ( ctmn_15571 ) , 
    .B1 ( phfnn_1612 ) , .B2 ( ctmn_15573 ) , .ZN ( ctmn_15574 ) ) ;
INV_X1 phfnr_buf_1595 ( .A ( ctmn_15583 ) , .ZN ( phfnn_1710 ) ) ;
INV_X1 phfnr_buf_1597 ( .A ( ctmn_15737 ) , .ZN ( phfnn_1712 ) ) ;
INV_X1 phfnr_buf_1598 ( .A ( ctmn_16004 ) , .ZN ( phfnn_1713 ) ) ;
INV_X1 phfnr_buf_1599 ( .A ( ctmn_15416 ) , .ZN ( phfnn_1714 ) ) ;
NOR2_X1 ctmi_18781 ( .A1 ( ctmn_15576 ) , .A2 ( ctmn_15577 ) , 
    .ZN ( ctmn_15578 ) ) ;
NAND2_X1 ctmi_18782 ( .A1 ( \cnt_idx[oc][2] ) , .A2 ( ctmn_14802 ) , 
    .ZN ( ctmn_15576 ) ) ;
NAND3_X1 ctmi_18783 ( .A1 ( ctmn_14797 ) , .A2 ( \cnt_idx[ic][0] ) , 
    .A3 ( phfnn_1579 ) , .ZN ( ctmn_15577 ) ) ;
NAND2_X1 ctmi_18784 ( .A1 ( ctmn_14921 ) , .A2 ( phfnn_1746 ) , 
    .ZN ( ctmn_15581 ) ) ;
INV_X1 phfnr_buf_1631 ( .A ( ctmn_15558 ) , .ZN ( phfnn_1746 ) ) ;
OAI21_X1 ctmi_18787 ( .B1 ( ctmn_15507 ) , .B2 ( phfnn_1694 ) , 
    .A ( ctmn_15585 ) , .ZN ( ctmn_15586 ) ) ;
OAI211_X1 ctmi_18788 ( .C1 ( ctmn_15583 ) , .C2 ( phfnn_1765 ) , 
    .A ( ctmn_15360 ) , .B ( HFSNET_18 ) , .ZN ( ctmn_15585 ) ) ;
NAND2_X1 ctmi_18789 ( .A1 ( phfnn_1583 ) , .A2 ( ctmn_15329 ) , 
    .ZN ( ctmn_15583 ) ) ;
INV_X1 phfnr_buf_1650 ( .A ( ctmn_15317 ) , .ZN ( phfnn_1765 ) ) ;
OAI221_X1 ctmi_18791 ( .B1 ( ctmn_15602 ) , .B2 ( N1848 ) , 
    .C1 ( ctmn_15392 ) , .C2 ( phfnn_1745 ) , .A ( ctmn_14787 ) , 
    .ZN ( ctmn_15603 ) ) ;
AOI22_X1 ctmi_18792 ( .A1 ( ctmn_15408 ) , .A2 ( ctmn_15591 ) , 
    .B1 ( ctmn_15601 ) , .B2 ( ctmn_15478 ) , .ZN ( ctmn_15602 ) ) ;
AND2_X1 ctmi_19992 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][4] [4] ) , .ZN ( \u_shift_reg/N194 ) ) ;
AND2_X1 ctmi_19993 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][4] [3] ) , .ZN ( \u_shift_reg/N195 ) ) ;
AND2_X1 ctmi_19994 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][4] [2] ) , .ZN ( \u_shift_reg/N196 ) ) ;
AND2_X1 ctmi_19995 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][4] [1] ) , .ZN ( \u_shift_reg/N197 ) ) ;
AND2_X1 ctmi_19996 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][4] [0] ) , .ZN ( \u_shift_reg/N198 ) ) ;
OAI221_X1 ctmi_18793 ( .B1 ( ctmn_15422 ) , .B2 ( ctmn_15416 ) , 
    .C1 ( ctmn_15422 ) , .C2 ( ctmn_15587 ) , .A ( ctmn_15590 ) , 
    .ZN ( ctmn_15591 ) ) ;
NAND3_X1 ctmi_18794 ( .A1 ( ctmn_15361 ) , .A2 ( ctmn_15412 ) , 
    .A3 ( ctmn_15384 ) , .ZN ( ctmn_15587 ) ) ;
NAND3_X1 ctmi_18795 ( .A1 ( N1847 ) , .A2 ( phfnn_1763 ) , 
    .A3 ( ctmn_15589 ) , .ZN ( ctmn_15590 ) ) ;
OAI22_X1 ctmi_18796 ( .A1 ( ctmn_15588 ) , .A2 ( ctmn_15427 ) , 
    .B1 ( N1846 ) , .B2 ( ctmn_15409 ) , .ZN ( ctmn_15589 ) ) ;
NAND3_X1 ctmi_18797 ( .A1 ( phfnn_1740 ) , .A2 ( ctmn_15362 ) , 
    .A3 ( ctmn_15455 ) , .ZN ( ctmn_15588 ) ) ;
OAI221_X1 ctmi_18798 ( .B1 ( ctmn_15446 ) , .B2 ( ctmn_15592 ) , 
    .C1 ( ctmn_15449 ) , .C2 ( ctmn_15598 ) , .A ( ctmn_15600 ) , 
    .ZN ( ctmn_15601 ) ) ;
NAND2_X1 ctmi_18799 ( .A1 ( ctmn_15158 ) , .A2 ( ctmn_15362 ) , 
    .ZN ( ctmn_15592 ) ) ;
AOI22_X1 ctmi_18800 ( .A1 ( ctmn_15457 ) , .A2 ( HFSNET_18 ) , 
    .B1 ( ctmn_15594 ) , .B2 ( ctmn_15597 ) , .ZN ( ctmn_15598 ) ) ;
OAI21_X1 ctmi_18801 ( .B1 ( ctmn_15593 ) , .B2 ( HFSNET_16 ) , 
    .A ( ctmn_15452 ) , .ZN ( ctmn_15594 ) ) ;
NAND2_X1 ctmi_18802 ( .A1 ( ctmn_14929 ) , .A2 ( ctmn_15394 ) , 
    .ZN ( ctmn_15593 ) ) ;
NOR2_X1 ctmi_18803 ( .A1 ( ctmn_15595 ) , .A2 ( phfnn_1693 ) , 
    .ZN ( ctmn_15597 ) ) ;
NAND2_X1 ctmi_18804 ( .A1 ( HFSNET_7 ) , .A2 ( HFSNET_18 ) , 
    .ZN ( ctmn_15595 ) ) ;
INV_X1 phfnr_buf_1600 ( .A ( ctmn_15730 ) , .ZN ( phfnn_1715 ) ) ;
NAND3_X1 ctmi_18806 ( .A1 ( ctmn_15465 ) , .A2 ( ctmn_15384 ) , 
    .A3 ( ctmn_15599 ) , .ZN ( ctmn_15600 ) ) ;
OAI21_X1 ctmi_18807 ( .B1 ( phfnn_1700 ) , .B2 ( ctmn_15471 ) , 
    .A ( ctmn_15470 ) , .ZN ( ctmn_15599 ) ) ;
AOI22_X1 ctmi_18808 ( .A1 ( ctmn_15564 ) , .A2 ( phfnn_1623 ) , 
    .B1 ( phfnn_1581 ) , .B2 ( ctmn_15606 ) , .ZN ( ctmn_15607 ) ) ;
INV_X1 phfnr_buf_1601 ( .A ( ctmn_15003 ) , .ZN ( phfnn_1716 ) ) ;
INV_X1 phfnr_buf_1602 ( .A ( ctmn_15024 ) , .ZN ( phfnn_1717 ) ) ;
INV_X1 phfnr_buf_1603 ( .A ( ctmn_15050 ) , .ZN ( phfnn_1718 ) ) ;
AOI211_X1 ctmi_18812 ( .C1 ( phfnn_1640 ) , .C2 ( ctmn_15551 ) , 
    .A ( ctmn_15625 ) , .B ( ctmn_15630 ) , .ZN ( ctmn_15631 ) ) ;
OAI211_X1 ctmi_18813 ( .C1 ( ctmn_15611 ) , .C2 ( ctmn_15517 ) , 
    .A ( ctmn_15542 ) , .B ( ctmn_15624 ) , .ZN ( ctmn_15625 ) ) ;
AOI22_X1 ctmi_18814 ( .A1 ( ctmn_15610 ) , .A2 ( \cnt_idx[k][1] ) , 
    .B1 ( ctmn_14910 ) , .B2 ( ctmn_15243 ) , .ZN ( ctmn_15611 ) ) ;
OAI21_X1 ctmi_18815 ( .B1 ( \cnt_idx[k][0] ) , .B2 ( phfnn_1611 ) , 
    .A ( ctmn_15266 ) , .ZN ( ctmn_15610 ) ) ;
NAND2_X1 ctmi_18816 ( .A1 ( ctmn_14895 ) , .A2 ( ctmn_15169 ) , 
    .ZN ( ctmn_15608 ) ) ;
INV_X1 phfnr_buf_1604 ( .A ( ctmn_15126 ) , .ZN ( phfnn_1719 ) ) ;
AOI221_X1 ctmi_18818 ( .B1 ( ctmn_14802 ) , .B2 ( ctmn_15614 ) , 
    .C1 ( ctmn_15616 ) , .C2 ( ctmn_15548 ) , .A ( ctmn_15623 ) , 
    .ZN ( ctmn_15624 ) ) ;
NAND2_X1 ctmi_18819 ( .A1 ( ctmn_15612 ) , .A2 ( phfnn_1728 ) , 
    .ZN ( ctmn_15614 ) ) ;
NAND2_X1 ctmi_18820 ( .A1 ( ctmn_14947 ) , .A2 ( phfnn_1681 ) , 
    .ZN ( ctmn_15612 ) ) ;
AOI221_X1 ctmTdsLR_1_2116 ( .B1 ( ctmn_15534 ) , .B2 ( ctmn_14805 ) , 
    .C1 ( ctmn_15534 ) , .C2 ( ctmn_14832 ) , .A ( ctmn_15515 ) , 
    .ZN ( tmp_net1863 ) ) ;
INV_X1 HFSINV_347_1771 ( .A ( ctmn_14939 ) , .ZN ( HFSNET_30 ) ) ;
INV_X1 phfnr_buf_1607 ( .A ( ctmn_14808 ) , .ZN ( phfnn_1722 ) ) ;
OAI221_X1 ctmi_18824 ( .B1 ( ctmn_14846 ) , .B2 ( ctmn_15563 ) , 
    .C1 ( phfnn_1622 ) , .C2 ( ctmn_15618 ) , .A ( ctmn_15622 ) , 
    .ZN ( ctmn_15623 ) ) ;
NAND2_X1 ctmi_18825 ( .A1 ( phfnn_1610 ) , .A2 ( phfnn_1644 ) , 
    .ZN ( ctmn_15618 ) ) ;
INV_X1 phfnr_buf_1608 ( .A ( ctmn_14974 ) , .ZN ( phfnn_1723 ) ) ;
AOI221_X1 ctmi_18827 ( .B1 ( phfnn_1727 ) , .B2 ( ctmn_15231 ) , 
    .C1 ( ctmn_15621 ) , .C2 ( ctmn_15553 ) , .A ( ctmn_15556 ) , 
    .ZN ( ctmn_15622 ) ) ;
INV_X1 phfnr_buf_1611 ( .A ( ctmn_16067 ) , .ZN ( phfnn_1726 ) ) ;
INV_X1 phfnr_buf_1612 ( .A ( ctmn_15619 ) , .ZN ( phfnn_1727 ) ) ;
NAND2_X1 ctmi_18830 ( .A1 ( ctmn_14802 ) , .A2 ( ctmn_15261 ) , 
    .ZN ( ctmn_15621 ) ) ;
OAI221_X1 ctmi_18831 ( .B1 ( ctmn_15576 ) , .B2 ( ctmn_15558 ) , 
    .C1 ( phfnn_1680 ) , .C2 ( phfnn_1615 ) , .A ( ctmn_15629 ) , 
    .ZN ( ctmn_15630 ) ) ;
NAND2_X1 ctmi_18832 ( .A1 ( ctmn_15169 ) , .A2 ( ctmn_15187 ) , 
    .ZN ( ctmn_15626 ) ) ;
INV_X1 phfnr_buf_1613 ( .A ( ctmn_15649 ) , .ZN ( phfnn_1728 ) ) ;
NAND2_X1 ctmi_18834 ( .A1 ( phfnn_1597 ) , .A2 ( ctmn_15628 ) , 
    .ZN ( ctmn_15629 ) ) ;
INV_X1 HFSINV_262_1752 ( .A ( ctmn_14929 ) , .ZN ( HFSNET_14 ) ) ;
AOI21_X1 ctmi_18837 ( .B1 ( ctmn_14895 ) , .B2 ( ctmn_15633 ) , 
    .A ( ctmn_15635 ) , .ZN ( ctmn_15636 ) ) ;
OAI221_X1 ctmi_18838 ( .B1 ( ctmn_14908 ) , .B2 ( ctmn_14800 ) , 
    .C1 ( ctmn_15632 ) , .C2 ( \cnt_idx[oc][2] ) , .A ( phfnn_1698 ) , 
    .ZN ( ctmn_15633 ) ) ;
NAND2_X1 ctmi_18839 ( .A1 ( ctmn_14910 ) , .A2 ( ctmn_15546 ) , 
    .ZN ( ctmn_15632 ) ) ;
OAI221_X1 ctmi_18840 ( .B1 ( ctmn_15569 ) , .B2 ( phfnn_1699 ) , 
    .C1 ( ctmn_15569 ) , .C2 ( ctmn_15634 ) , .A ( ctmn_15549 ) , 
    .ZN ( ctmn_15635 ) ) ;
NAND2_X1 ctmi_18841 ( .A1 ( phfnn_1579 ) , .A2 ( ctmn_15546 ) , 
    .ZN ( ctmn_15634 ) ) ;
AOI211_X1 ctmi_18842 ( .C1 ( ctmn_14788 ) , .C2 ( ctmn_15539 ) , 
    .A ( ctmn_15653 ) , .B ( ctmn_15656 ) , .ZN ( ctmn_15657 ) ) ;
OAI221_X1 ctmi_18843 ( .B1 ( ctmn_15576 ) , .B2 ( phfnn_1685 ) , 
    .C1 ( ctmn_15576 ) , .C2 ( ctmn_15639 ) , .A ( ctmn_15652 ) , 
    .ZN ( ctmn_15653 ) ) ;
NOR2_X2 ctmi_18844 ( .A1 ( ctmn_14837 ) , .A2 ( ctmn_15577 ) , 
    .ZN ( ctmn_15637 ) ) ;
INV_X1 phfnr_buf_1615 ( .A ( ctmn_14971 ) , .ZN ( phfnn_1730 ) ) ;
NAND3_X1 ctmi_18846 ( .A1 ( ctmn_15553 ) , .A2 ( ctmn_14788 ) , 
    .A3 ( ctmn_15626 ) , .ZN ( ctmn_15639 ) ) ;
AOI221_X1 ctmi_18847 ( .B1 ( ctmn_14790 ) , .B2 ( ctmn_15640 ) , 
    .C1 ( ctmn_14921 ) , .C2 ( ctmn_15642 ) , .A ( ctmn_15651 ) , 
    .ZN ( ctmn_15652 ) ) ;
CLKBUF_X1 copt_h_inst_2871 ( .A ( copt_net_1881 ) , .Z ( copt_net_1880 ) ) ;
CLKBUF_X1 ZCTSBUF_1399_2772 ( 
    .A ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .Z ( ZCTSNET_3 ) ) ;
INV_X1 phfnr_buf_1620 ( .A ( ctmn_14984 ) , .ZN ( phfnn_1735 ) ) ;
NAND4_X1 ctmi_18851 ( .A1 ( ctmn_15645 ) , .A2 ( ctmn_15648 ) , 
    .A3 ( ctmn_15612 ) , .A4 ( ctmn_15650 ) , .ZN ( ctmn_15651 ) ) ;
AOI22_X1 ctmi_18852 ( .A1 ( ctmn_15643 ) , .A2 ( phfnn_1641 ) , 
    .B1 ( phfnn_1633 ) , .B2 ( ctmn_15644 ) , .ZN ( ctmn_15645 ) ) ;
NAND2_X1 ctmi_18853 ( .A1 ( phfnn_1679 ) , .A2 ( ctmn_15558 ) , 
    .ZN ( ctmn_15643 ) ) ;
NOR2_X2 ctmi_18854 ( .A1 ( ctmn_15577 ) , .A2 ( \cnt_idx[ic][1] ) , 
    .ZN ( ctmn_15644 ) ) ;
AOI22_X1 ctmi_19827 ( .A1 ( ctmn_14941 ) , .A2 ( \gap_sum[12] [8] ) , 
    .B1 ( HFSNET_13 ) , .B2 ( \gap_sum[10] [8] ) , .ZN ( ctmn_16604_CDR1 ) ) ;
AOI221_X1 ctmi_19828 ( .B1 ( ctmn_14961 ) , .B2 ( \gap_sum[14] [8] ) , 
    .C1 ( ctmn_14936 ) , .C2 ( \gap_sum[11] [8] ) , .A ( phfnn_1769_CDR1 ) , 
    .ZN ( ctmn_16607_CDR1 ) ) ;
AOI22_X1 ctmi_19829 ( .A1 ( HFSNET_23 ) , .A2 ( \gap_sum[15] [8] ) , 
    .B1 ( HFSNET_9 ) , .B2 ( \gap_sum[9] [8] ) , .ZN ( ctmn_16605_CDR1 ) ) ;
INV_X1 phfnr_buf_1654 ( .A ( ctmn_16605_CDR1 ) , .ZN ( phfnn_1769_CDR1 ) ) ;
AOI221_X1 ctmi_19259 ( .B1 ( phfnn_1582 ) , .B2 ( ctmn_15637 ) , 
    .C1 ( ctmn_15243 ) , .C2 ( ctmn_15644 ) , .A ( ctmn_16049_CDR1 ) , 
    .ZN ( ctmn_16050_CDR1 ) ) ;
AOI221_X1 ctmi_19831 ( .B1 ( ctmn_14939 ) , .B2 ( \gap_sum[3] [8] ) , 
    .C1 ( ctmn_14966 ) , .C2 ( \gap_sum[2] [8] ) , .A ( ctmn_16611_CDR1 ) , 
    .ZN ( ctmn_16612_CDR1 ) ) ;
AOI22_X1 ctmi_19412 ( .A1 ( \gap_sum[4] [12] ) , .A2 ( ctmn_15329 ) , 
    .B1 ( \gap_sum[2] [12] ) , .B2 ( ctmn_15339 ) , .ZN ( ctmn_16197_CDR1 ) ) ;
NAND3_X1 ctmi_19832 ( .A1 ( ctmn_16608_CDR1 ) , .A2 ( ctmn_16609_CDR1 ) , 
    .A3 ( ctmn_16610 ) , .ZN ( ctmn_16611_CDR1 ) ) ;
AOI22_X1 ctmi_19833 ( .A1 ( ctmn_14929 ) , .A2 ( \gap_sum[5] [8] ) , 
    .B1 ( HFSNET_21 ) , .B2 ( \gap_sum[1] [8] ) , .ZN ( ctmn_16608_CDR1 ) ) ;
AOI22_X1 ctmi_19413 ( .A1 ( \gap_sum[1] [12] ) , .A2 ( ctmn_15332 ) , 
    .B1 ( \gap_sum[5] [12] ) , .B2 ( phfnn_1618 ) , .ZN ( ctmn_16198 ) ) ;
AOI22_X1 ctmi_19834 ( .A1 ( HFSNET_25 ) , .A2 ( \gap_sum[0] [8] ) , 
    .B1 ( HFSNET_28 ) , .B2 ( \gap_sum[4] [8] ) , .ZN ( ctmn_16609_CDR1 ) ) ;
AOI22_X1 ctmi_19835 ( .A1 ( HFSNET_29 ) , .A2 ( \gap_sum[7] [8] ) , 
    .B1 ( ctmn_14923 ) , .B2 ( \gap_sum[6] [8] ) , .ZN ( ctmn_16610 ) ) ;
AOI221_X1 ctmi_19414 ( .B1 ( \gap_sum[12] [12] ) , .B2 ( ctmn_15329 ) , 
    .C1 ( \gap_sum[13] [12] ) , .C2 ( phfnn_1618 ) , .A ( ctmn_16204_CDR1 ) , 
    .ZN ( ctmn_16205 ) ) ;
NAND3_X1 ctmi_19415 ( .A1 ( ctmn_16201_CDR1 ) , .A2 ( ctmn_16202_CDR1 ) , 
    .A3 ( ctmn_16203_CDR1 ) , .ZN ( ctmn_16204_CDR1 ) ) ;
OR2_X1 ctmi_19836 ( .A1 ( ctmn_16617_CDR1 ) , .A2 ( ctmn_16622_CDR1 ) , 
    .ZN ( \u_folded_mac/N92 ) ) ;
NAND4_X1 ctmi_19837 ( .A1 ( ctmn_16613_CDR1 ) , .A2 ( ctmn_16614_CDR1 ) , 
    .A3 ( ctmn_16615_CDR1 ) , .A4 ( ctmn_16616_CDR1 ) , 
    .ZN ( ctmn_16617_CDR1 ) ) ;
AOI22_X1 ctmi_19416 ( .A1 ( \gap_sum[8] [12] ) , .A2 ( phfnn_1619 ) , 
    .B1 ( \gap_sum[10] [12] ) , .B2 ( ctmn_15339 ) , .ZN ( ctmn_16201_CDR1 ) ) ;
AOI22_X1 ctmi_19838 ( .A1 ( ctmn_14936 ) , .A2 ( \gap_sum[11] [7] ) , 
    .B1 ( HFSNET_9 ) , .B2 ( \gap_sum[9] [7] ) , .ZN ( ctmn_16613_CDR1 ) ) ;
AOI22_X1 ctmi_19839 ( .A1 ( ctmn_14941 ) , .A2 ( \gap_sum[12] [7] ) , 
    .B1 ( HFSNET_23 ) , .B2 ( \gap_sum[15] [7] ) , .ZN ( ctmn_16614_CDR1 ) ) ;
AOI22_X1 ctmi_19417 ( .A1 ( ctmn_15322 ) , .A2 ( \gap_sum[15] [12] ) , 
    .B1 ( \gap_sum[9] [12] ) , .B2 ( ctmn_15332 ) , .ZN ( ctmn_16202_CDR1 ) ) ;
AOI22_X1 ctmi_19840 ( .A1 ( ctmn_14964 ) , .A2 ( \gap_sum[13] [7] ) , 
    .B1 ( HFSNET_8 ) , .B2 ( \gap_sum[8] [7] ) , .ZN ( ctmn_16615_CDR1 ) ) ;
AOI22_X1 ctmi_19841 ( .A1 ( HFSNET_13 ) , .A2 ( \gap_sum[10] [7] ) , 
    .B1 ( ctmn_14961 ) , .B2 ( \gap_sum[14] [7] ) , .ZN ( ctmn_16616_CDR1 ) ) ;
AOI22_X1 ctmi_19418 ( .A1 ( ctmn_15315 ) , .A2 ( \gap_sum[11] [12] ) , 
    .B1 ( \gap_sum[14] [12] ) , .B2 ( ctmn_15319 ) , .ZN ( ctmn_16203_CDR1 ) ) ;
NAND4_X1 ctmi_19842 ( .A1 ( ctmn_16618_CDR1 ) , .A2 ( ctmn_16619_CDR1 ) , 
    .A3 ( ctmn_16620_CDR1 ) , .A4 ( ctmn_16621_CDR1 ) , 
    .ZN ( ctmn_16622_CDR1 ) ) ;
AOI22_X1 ctmi_19843 ( .A1 ( HFSNET_21 ) , .A2 ( \gap_sum[1] [7] ) , 
    .B1 ( ctmn_14929 ) , .B2 ( \gap_sum[5] [7] ) , .ZN ( ctmn_16618_CDR1 ) ) ;
AOI22_X1 ctmi_19419 ( .A1 ( ctmn_16233 ) , .A2 ( ctmn_14787 ) , 
    .B1 ( \u_shift_reg/lb2_q[0][0] [6] ) , .B2 ( phfnn_1703 ) , 
    .ZN ( ctmn_16234_CDR1 ) ) ;
AOI22_X1 ctmi_19844 ( .A1 ( HFSNET_29 ) , .A2 ( \gap_sum[7] [7] ) , 
    .B1 ( ctmn_14923 ) , .B2 ( \gap_sum[6] [7] ) , .ZN ( ctmn_16619_CDR1 ) ) ;
NAND4_X1 ctmi_18946 ( .A1 ( ctmn_15782 ) , .A2 ( phfnn_1775 ) , 
    .A3 ( ctmn_15786 ) , .A4 ( ctmn_15867 ) , .ZN ( \u_folded_mac/op_w [4] ) ) ;
AOI22_X1 ctmi_19845 ( .A1 ( HFSNET_25 ) , .A2 ( \gap_sum[0] [7] ) , 
    .B1 ( HFSNET_28 ) , .B2 ( \gap_sum[4] [7] ) , .ZN ( ctmn_16620_CDR1 ) ) ;
NAND2_X1 ctmi_19076 ( .A1 ( phfnn_1604 ) , .A2 ( ctmn_15526 ) , 
    .ZN ( ctmn_15868 ) ) ;
AOI22_X1 ctmi_19846 ( .A1 ( ctmn_14966 ) , .A2 ( \gap_sum[2] [7] ) , 
    .B1 ( ctmn_14939 ) , .B2 ( \gap_sum[3] [7] ) , .ZN ( ctmn_16621_CDR1 ) ) ;
AOI211_X1 ctmi_18947 ( .C1 ( ctmn_15743 ) , .C2 ( ctmn_14790 ) , 
    .A ( ctmn_15773 ) , .B ( ctmn_15781 ) , .ZN ( ctmn_15782 ) ) ;
OR2_X1 ctmi_19847 ( .A1 ( ctmn_16627_CDR1 ) , .A2 ( ctmn_16632_CDR1 ) , 
    .ZN ( \u_folded_mac/N91 ) ) ;
NAND4_X1 ctmi_19848 ( .A1 ( ctmn_16623_CDR1 ) , .A2 ( ctmn_16624_CDR1 ) , 
    .A3 ( ctmn_16625_CDR1 ) , .A4 ( ctmn_16626_CDR1 ) , 
    .ZN ( ctmn_16627_CDR1 ) ) ;
NAND2_X1 ctmi_18948 ( .A1 ( phfnn_1682 ) , .A2 ( ctmn_15742 ) , 
    .ZN ( ctmn_15743 ) ) ;
AOI22_X1 ctmi_18855 ( .A1 ( phfnn_1628 ) , .A2 ( ctmn_15647 ) , 
    .B1 ( ctmn_15318 ) , .B2 ( phfnn_1623 ) , .ZN ( ctmn_15648 ) ) ;
OAI221_X1 ctmi_19260 ( .B1 ( ctmn_15576 ) , .B2 ( phfnn_1680 ) , 
    .C1 ( ctmn_15576 ) , .C2 ( phfnn_1699 ) , .A ( ctmn_16053 ) , 
    .ZN ( ctmn_16049_CDR1 ) ) ;
INV_X1 HFSINV_208_1764 ( .A ( ctmn_14956 ) , .ZN ( HFSNET_24 ) ) ;
AOI22_X1 ctmi_19849 ( .A1 ( HFSNET_9 ) , .A2 ( \gap_sum[9] [6] ) , 
    .B1 ( ctmn_14964 ) , .B2 ( \gap_sum[13] [6] ) , .ZN ( ctmn_16623_CDR1 ) ) ;
INV_X1 phfnr_buf_1622 ( .A ( ctmn_14969 ) , .ZN ( phfnn_1737 ) ) ;
AOI22_X1 ctmi_19850 ( .A1 ( ctmn_14936 ) , .A2 ( \gap_sum[11] [6] ) , 
    .B1 ( HFSNET_23 ) , .B2 ( \gap_sum[15] [6] ) , .ZN ( ctmn_16624_CDR1 ) ) ;
AOI22_X1 ctmi_19851 ( .A1 ( ctmn_14961 ) , .A2 ( \gap_sum[14] [6] ) , 
    .B1 ( ctmn_14941 ) , .B2 ( \gap_sum[12] [6] ) , .ZN ( ctmn_16625_CDR1 ) ) ;
NAND4_X1 ctmi_19169 ( .A1 ( ctmn_15963_CDR1 ) , .A2 ( ctmn_15968_CDR1 ) , 
    .A3 ( ctmn_15981_CDR1 ) , .A4 ( ctmn_15752 ) , 
    .ZN ( \u_folded_mac/op_w [2] ) ) ;
AOI22_X1 ctmi_19852 ( .A1 ( HFSNET_13 ) , .A2 ( \gap_sum[10] [6] ) , 
    .B1 ( HFSNET_8 ) , .B2 ( \gap_sum[8] [6] ) , .ZN ( ctmn_16626_CDR1 ) ) ;
NAND4_X1 ctmi_19853 ( .A1 ( ctmn_16628_CDR1 ) , .A2 ( ctmn_16629_CDR1 ) , 
    .A3 ( ctmn_16630_CDR1 ) , .A4 ( ctmn_16631_CDR1 ) , 
    .ZN ( ctmn_16632_CDR1 ) ) ;
AOI22_X1 ctmi_19854 ( .A1 ( HFSNET_25 ) , .A2 ( \gap_sum[0] [6] ) , 
    .B1 ( HFSNET_21 ) , .B2 ( \gap_sum[1] [6] ) , .ZN ( ctmn_16628_CDR1 ) ) ;
AOI22_X1 ctmi_19855 ( .A1 ( ctmn_14966 ) , .A2 ( \gap_sum[2] [6] ) , 
    .B1 ( ctmn_14939 ) , .B2 ( \gap_sum[3] [6] ) , .ZN ( ctmn_16629_CDR1 ) ) ;
AOI22_X1 ctmi_19856 ( .A1 ( HFSNET_28 ) , .A2 ( \gap_sum[4] [6] ) , 
    .B1 ( ctmn_14923 ) , .B2 ( \gap_sum[6] [6] ) , .ZN ( ctmn_16630_CDR1 ) ) ;
OR3_X1 ctmi_19420 ( .A1 ( ctmn_16211_CDR1 ) , .A2 ( ctmn_16216_CDR1 ) , 
    .A3 ( ctmn_16232_CDR1 ) , .ZN ( ctmn_16233 ) ) ;
AOI22_X1 ctmi_19857 ( .A1 ( HFSNET_29 ) , .A2 ( \gap_sum[7] [6] ) , 
    .B1 ( ctmn_14929 ) , .B2 ( \gap_sum[5] [6] ) , .ZN ( ctmn_16631_CDR1 ) ) ;
OR2_X1 ctmi_19858 ( .A1 ( ctmn_16637_CDR1 ) , .A2 ( ctmn_16642_CDR1 ) , 
    .ZN ( \u_folded_mac/N90 ) ) ;
NAND4_X1 ctmi_19421 ( .A1 ( ctmn_16207_CDR1 ) , .A2 ( ctmn_16208_CDR1 ) , 
    .A3 ( ctmn_16209_CDR1 ) , .A4 ( ctmn_16210 ) , .ZN ( ctmn_16211_CDR1 ) ) ;
NAND4_X1 ctmi_19859 ( .A1 ( ctmn_16633 ) , .A2 ( ctmn_16634_CDR1 ) , 
    .A3 ( ctmn_16635_CDR1 ) , .A4 ( ctmn_16636_CDR1 ) , 
    .ZN ( ctmn_16637_CDR1 ) ) ;
AOI22_X1 ctmi_19422 ( .A1 ( \u_shift_reg/lb3_q[2][0] [6] ) , 
    .A2 ( ctmn_15341 ) , .B1 ( \u_shift_reg/lb3_q[2][1] [6] ) , 
    .B2 ( ctmn_15357 ) , .ZN ( ctmn_16207_CDR1 ) ) ;
OAI21_X1 ctmi_18858 ( .B1 ( ctmn_15649 ) , .B2 ( phfnn_1644 ) , 
    .A ( ctmn_14894 ) , .ZN ( ctmn_15650 ) ) ;
OAI211_X1 ctmi_19077 ( .C1 ( ctmn_15891 ) , .C2 ( ctmn_15942 ) , 
    .A ( ctmn_15652 ) , .B ( ctmn_15943 ) , .ZN ( ctmn_15944 ) ) ;
OAI221_X1 ctmi_19338 ( .B1 ( ctmn_15998 ) , .B2 ( ctmn_16125 ) , 
    .C1 ( ctmn_15998 ) , .C2 ( ctmn_16127 ) , .A ( ctmn_16129 ) , 
    .ZN ( ctmn_16130 ) ) ;
AOI22_X1 ctmi_19860 ( .A1 ( HFSNET_8 ) , .A2 ( \gap_sum[8] [5] ) , 
    .B1 ( HFSNET_9 ) , .B2 ( \gap_sum[9] [5] ) , .ZN ( ctmn_16633 ) ) ;
NAND4_X1 ctmi_19339 ( .A1 ( ctmn_14923 ) , .A2 ( ctmn_15456 ) , 
    .A3 ( ctmn_15791 ) , .A4 ( ctmn_16124 ) , .ZN ( ctmn_16125 ) ) ;
AOI211_X1 ctmi_19078 ( .C1 ( ctmn_15887 ) , .C2 ( ctmn_15890 ) , 
    .A ( ctmn_15694 ) , .B ( ctmn_15341 ) , .ZN ( ctmn_15891 ) ) ;
AOI22_X1 ctmi_19861 ( .A1 ( HFSNET_23 ) , .A2 ( \gap_sum[15] [5] ) , 
    .B1 ( ctmn_14964 ) , .B2 ( \gap_sum[13] [5] ) , .ZN ( ctmn_16634_CDR1 ) ) ;
AOI22_X1 ctmi_19862 ( .A1 ( HFSNET_13 ) , .A2 ( \gap_sum[10] [5] ) , 
    .B1 ( ctmn_14941 ) , .B2 ( \gap_sum[12] [5] ) , .ZN ( ctmn_16635_CDR1 ) ) ;
AND4_X1 ctmi_19340 ( .A1 ( HFSNET_7 ) , .A2 ( ctmn_15343 ) , 
    .A3 ( ctmn_15323 ) , .A4 ( HFSNET_18 ) , .ZN ( ctmn_16124 ) ) ;
NAND4_X1 ctmi_19079 ( .A1 ( ctmn_15337 ) , .A2 ( ctmn_15320 ) , 
    .A3 ( ctmn_15391 ) , .A4 ( ctmn_15886 ) , .ZN ( ctmn_15887 ) ) ;
AOI22_X1 ctmi_19863 ( .A1 ( ctmn_14936 ) , .A2 ( \gap_sum[11] [5] ) , 
    .B1 ( ctmn_14961 ) , .B2 ( \gap_sum[14] [5] ) , .ZN ( ctmn_16636_CDR1 ) ) ;
OAI211_X1 ctmi_19080 ( .C1 ( ctmn_15858 ) , .C2 ( ctmn_15872 ) , 
    .A ( ctmn_15883 ) , .B ( ctmn_15885 ) , .ZN ( ctmn_15886 ) ) ;
INV_X1 phfnr_buf_1623 ( .A ( ctmn_14820 ) , .ZN ( phfnn_1738 ) ) ;
OAI221_X1 ctmi_18860 ( .B1 ( ctmn_14841 ) , .B2 ( ctmn_15654 ) , 
    .C1 ( ctmn_14930 ) , .C2 ( ctmn_15558 ) , .A ( ctmn_15655 ) , 
    .ZN ( ctmn_15656 ) ) ;
NAND4_X1 ctmi_19864 ( .A1 ( ctmn_16638 ) , .A2 ( ctmn_16639_CDR1 ) , 
    .A3 ( ctmn_16640_CDR1 ) , .A4 ( ctmn_16641_CDR1 ) , 
    .ZN ( ctmn_16642_CDR1 ) ) ;
AOI22_X1 ctmi_19865 ( .A1 ( HFSNET_21 ) , .A2 ( \gap_sum[1] [5] ) , 
    .B1 ( HFSNET_25 ) , .B2 ( \gap_sum[0] [5] ) , .ZN ( ctmn_16638 ) ) ;
NAND4_X1 ctmi_19081 ( .A1 ( ctmn_15870 ) , .A2 ( ctmn_15673 ) , 
    .A3 ( ctmn_15871 ) , .A4 ( ctmn_15423 ) , .ZN ( ctmn_15872 ) ) ;
AOI22_X1 ctmi_19866 ( .A1 ( HFSNET_28 ) , .A2 ( \gap_sum[4] [5] ) , 
    .B1 ( ctmn_14939 ) , .B2 ( \gap_sum[3] [5] ) , .ZN ( ctmn_16639_CDR1 ) ) ;
NAND2_X1 ctmTdsLR_3_2110 ( .A1 ( tmp_net1858 ) , .A2 ( tmp_net1859 ) , 
    .ZN ( phfnn_1814 ) ) ;
NAND2_X1 ctmi_18861 ( .A1 ( phfnn_1622 ) , .A2 ( ctmn_14842 ) , 
    .ZN ( ctmn_15654 ) ) ;
AOI22_X1 ctmi_19867 ( .A1 ( ctmn_14929 ) , .A2 ( \gap_sum[5] [5] ) , 
    .B1 ( ctmn_14966 ) , .B2 ( \gap_sum[2] [5] ) , .ZN ( ctmn_16640_CDR1 ) ) ;
NAND2_X1 ctmi_18862 ( .A1 ( ctmn_15573 ) , .A2 ( ctmn_14804 ) , 
    .ZN ( ctmn_15655 ) ) ;
NOR2_X1 ctmTdsLR_1_2111 ( .A1 ( ctmn_14834 ) , .A2 ( ctmn_14831 ) , 
    .ZN ( tmp_net1860 ) ) ;
AND4_X1 ctmi_18863 ( .A1 ( ctmn_15658 ) , .A2 ( ctmn_15727 ) , 
    .A3 ( ctmn_15729 ) , .A4 ( ctmn_15734 ) , .ZN ( ctmn_15735 ) ) ;
AOI211_X1 ctmi_19262 ( .C1 ( ctmn_15621 ) , .C2 ( ctmn_15640 ) , 
    .A ( ctmn_16054_CDR1 ) , .B ( ctmn_16056 ) , .ZN ( ctmn_16057_CDR1 ) ) ;
OAI211_X1 ctmi_19263 ( .C1 ( ctmn_14798 ) , .C2 ( ctmn_15335 ) , 
    .A ( ctmn_16052 ) , .B ( ctmn_15979 ) , .ZN ( ctmn_16054_CDR1 ) ) ;
AOI22_X1 ctmi_19868 ( .A1 ( HFSNET_29 ) , .A2 ( \gap_sum[7] [5] ) , 
    .B1 ( ctmn_14923 ) , .B2 ( \gap_sum[6] [5] ) , .ZN ( ctmn_16641_CDR1 ) ) ;
OAI21_X1 ctmi_18864 ( .B1 ( ctmn_15642 ) , .B2 ( ctmn_15571 ) , 
    .A ( ctmn_14947 ) , .ZN ( ctmn_15658 ) ) ;
OAI211_X1 ctmi_18865 ( .C1 ( ctmn_15502 ) , .C2 ( ctmn_15664 ) , 
    .A ( ctmn_15704 ) , .B ( ctmn_15726 ) , .ZN ( ctmn_15727 ) ) ;
OR2_X1 ctmi_19869 ( .A1 ( ctmn_16647 ) , .A2 ( ctmn_16652 ) , 
    .ZN ( \u_folded_mac/N89 ) ) ;
AOI22_X1 ctmi_19264 ( .A1 ( \cnt_idx[oc][1] ) , .A2 ( phfnn_1703 ) , 
    .B1 ( phfnn_1605 ) , .B2 ( ctmn_15728 ) , .ZN ( ctmn_16052 ) ) ;
NAND4_X1 ctmi_18866 ( .A1 ( ctmn_15659 ) , .A2 ( ctmn_15362 ) , 
    .A3 ( ctmn_15455 ) , .A4 ( ctmn_15663 ) , .ZN ( ctmn_15664 ) ) ;
INV_X1 phfnr_buf_1626 ( .A ( ctmn_15364 ) , .ZN ( phfnn_1741 ) ) ;
OAI22_X1 ctmi_18868 ( .A1 ( ctmn_15660 ) , .A2 ( ctmn_15661 ) , 
    .B1 ( HFSNET_10 ) , .B2 ( phfnn_1708 ) , .ZN ( ctmn_15663 ) ) ;
NAND2_X1 ctmi_18869 ( .A1 ( ctmn_15353 ) , .A2 ( ctmn_15482 ) , 
    .ZN ( ctmn_15660 ) ) ;
NAND3_X1 ctmi_19341 ( .A1 ( phfnn_1742 ) , .A2 ( phfnn_1754 ) , 
    .A3 ( ctmn_16126 ) , .ZN ( ctmn_16127 ) ) ;
AND4_X1 ctmi_19342 ( .A1 ( HFSNET_7 ) , .A2 ( ctmn_15394 ) , 
    .A3 ( ctmn_16029 ) , .A4 ( phfnn_1771 ) , .ZN ( ctmn_16126 ) ) ;
NAND3_X1 ctmi_18870 ( .A1 ( ctmn_14945 ) , .A2 ( HFSNET_18 ) , 
    .A3 ( phfnn_1684 ) , .ZN ( ctmn_15661 ) ) ;
NAND4_X1 ctmi_19870 ( .A1 ( ctmn_16643 ) , .A2 ( ctmn_16644_CDR1 ) , 
    .A3 ( ctmn_16645 ) , .A4 ( ctmn_16646_CDR1 ) , .ZN ( ctmn_16647 ) ) ;
AOI22_X1 ctmi_19871 ( .A1 ( HFSNET_9 ) , .A2 ( \gap_sum[9] [4] ) , 
    .B1 ( HFSNET_8 ) , .B2 ( \gap_sum[8] [4] ) , .ZN ( ctmn_16643 ) ) ;
AOI22_X1 ctmi_19872 ( .A1 ( HFSNET_23 ) , .A2 ( \gap_sum[15] [4] ) , 
    .B1 ( HFSNET_13 ) , .B2 ( \gap_sum[10] [4] ) , .ZN ( ctmn_16644_CDR1 ) ) ;
INV_X1 phfnr_buf_1627 ( .A ( ctmn_15690 ) , .ZN ( phfnn_1742 ) ) ;
AOI22_X1 ctmi_19424 ( .A1 ( \u_shift_reg/lb3_q[6][0] [6] ) , 
    .A2 ( phfnn_1660 ) , .B1 ( \u_shift_reg/lb3_q[7][3] [6] ) , 
    .B2 ( phfnn_1678 ) , .ZN ( ctmn_16208_CDR1 ) ) ;
NAND4_X1 ctmi_19343 ( .A1 ( HFSNET_13 ) , .A2 ( ctmn_16128 ) , 
    .A3 ( ctmn_15461 ) , .A4 ( ctmn_15314 ) , .ZN ( ctmn_16129 ) ) ;
AOI22_X1 ctmi_19873 ( .A1 ( ctmn_14964 ) , .A2 ( \gap_sum[13] [4] ) , 
    .B1 ( ctmn_14941 ) , .B2 ( \gap_sum[12] [4] ) , .ZN ( ctmn_16645 ) ) ;
AOI221_X1 ctmi_19170 ( .B1 ( ctmn_15245 ) , .B2 ( ctmn_15520 ) , 
    .C1 ( ctmn_15573 ) , .C2 ( \cnt_idx[oc][1] ) , .A ( ctmn_15962_CDR1 ) , 
    .ZN ( ctmn_15963_CDR1 ) ) ;
OAI221_X1 ctmi_19171 ( .B1 ( ctmn_14946 ) , .B2 ( ctmn_15619 ) , 
    .C1 ( ctmn_14946 ) , .C2 ( ctmn_15954 ) , .A ( ctmn_15766 ) , 
    .ZN ( ctmn_15962_CDR1 ) ) ;
INV_X1 phfnr_buf_1629 ( .A ( ctmn_15595 ) , .ZN ( phfnn_1744 ) ) ;
AOI22_X1 ctmi_18872 ( .A1 ( ctmn_15686 ) , .A2 ( ctmn_15687 ) , 
    .B1 ( ctmn_15689 ) , .B2 ( ctmn_15703 ) , .ZN ( ctmn_15704 ) ) ;
AOI22_X1 ctmi_19425 ( .A1 ( \u_shift_reg/lb3_q[4][2] [6] ) , 
    .A2 ( phfnn_1710 ) , .B1 ( \u_shift_reg/lb3_q[2][2] [6] ) , 
    .B2 ( ctmn_15459 ) , .ZN ( ctmn_16209_CDR1 ) ) ;
OAI221_X1 ctmi_18873 ( .B1 ( ctmn_15396 ) , .B2 ( ctmn_15669 ) , 
    .C1 ( ctmn_15396 ) , .C2 ( ctmn_15683 ) , .A ( ctmn_15685 ) , 
    .ZN ( ctmn_15686 ) ) ;
AOI22_X1 ctmi_19426 ( .A1 ( \u_shift_reg/lb3_q[1][4] [6] ) , 
    .A2 ( phfnn_1696 ) , .B1 ( \u_shift_reg/lb3_q[5][4] [6] ) , 
    .B2 ( phfnn_1693 ) , .ZN ( ctmn_16210 ) ) ;
AOI221_X1 ctmi_19172 ( .B1 ( ctmn_15973 ) , .B2 ( phfnn_1706 ) , 
    .C1 ( ctmn_15970 ) , .C2 ( ctmn_15971 ) , .A ( ctmn_15967_CDR1 ) , 
    .ZN ( ctmn_15968_CDR1 ) ) ;
NAND4_X1 ctmi_18874 ( .A1 ( ctmn_15665 ) , .A2 ( ctmn_15491 ) , 
    .A3 ( phfnn_1753 ) , .A4 ( ctmn_15668 ) , .ZN ( ctmn_15669 ) ) ;
AOI22_X1 ctmi_19874 ( .A1 ( ctmn_14936 ) , .A2 ( \gap_sum[11] [4] ) , 
    .B1 ( ctmn_14961 ) , .B2 ( \gap_sum[14] [4] ) , .ZN ( ctmn_16646_CDR1 ) ) ;
INV_X1 phfnr_buf_1632 ( .A ( ctmn_15440 ) , .ZN ( phfnn_1747 ) ) ;
NAND2_X1 ctmi_18876 ( .A1 ( ctmn_15362 ) , .A2 ( ctmn_15384 ) , 
    .ZN ( ctmn_15666 ) ) ;
INV_X1 phfnr_buf_1638 ( .A ( ctmn_15666 ) , .ZN ( phfnn_1753 ) ) ;
AND4_X1 ctmi_19344 ( .A1 ( ctmn_15363 ) , .A2 ( ctmn_15701 ) , 
    .A3 ( phfnn_1725 ) , .A4 ( phfnn_1724 ) , .ZN ( ctmn_16128 ) ) ;
NAND4_X1 ctmi_19427 ( .A1 ( ctmn_16212_CDR1 ) , .A2 ( ctmn_16213_CDR1 ) , 
    .A3 ( ctmn_16214_CDR1 ) , .A4 ( ctmn_16215_CDR1 ) , 
    .ZN ( ctmn_16216_CDR1 ) ) ;
NAND4_X1 ctmi_19345 ( .A1 ( ctmn_15342 ) , .A2 ( phfnn_1784 ) , 
    .A3 ( ctmn_15411 ) , .A4 ( ctmn_15363 ) , .ZN ( ctmn_16132 ) ) ;
NAND4_X1 ctmi_19875 ( .A1 ( ctmn_16648 ) , .A2 ( ctmn_16649 ) , 
    .A3 ( ctmn_16650 ) , .A4 ( ctmn_16651 ) , .ZN ( ctmn_16652 ) ) ;
INV_X1 phfnr_buf_1633 ( .A ( ctmn_15592 ) , .ZN ( phfnn_1748 ) ) ;
INV_X1 phfnr_buf_1635 ( .A ( ctmn_15897 ) , .ZN ( phfnn_1750 ) ) ;
NOR2_X1 ctmi_19083 ( .A1 ( ctmn_15453 ) , .A2 ( ctmn_15475 ) , 
    .ZN ( ctmn_15871 ) ) ;
NAND4_X1 ctmi_18879 ( .A1 ( ctmn_15670 ) , .A2 ( ctmn_15673 ) , 
    .A3 ( ctmn_15351 ) , .A4 ( ctmn_15682 ) , .ZN ( ctmn_15683 ) ) ;
INV_X1 phfnr_buf_1636 ( .A ( ctmn_15984 ) , .ZN ( phfnn_1751 ) ) ;
OAI221_X1 ctmi_19173 ( .B1 ( ctmn_15964 ) , .B2 ( ctmn_15566 ) , 
    .C1 ( phfnn_1699 ) , .C2 ( ctmn_15523 ) , .A ( ctmn_15966_CDR1 ) , 
    .ZN ( ctmn_15967_CDR1 ) ) ;
NAND3_X1 ctmi_19084 ( .A1 ( ctmn_15158 ) , .A2 ( ctmn_15361 ) , 
    .A3 ( ctmn_15882 ) , .ZN ( ctmn_15883 ) ) ;
OAI22_X1 ctmi_19085 ( .A1 ( ctmn_15873 ) , .A2 ( ctmn_15876 ) , 
    .B1 ( ctmn_15878 ) , .B2 ( ctmn_15881 ) , .ZN ( ctmn_15882 ) ) ;
AND2_X1 ctmi_19174 ( .A1 ( ctmn_14953 ) , .A2 ( ctmn_15535 ) , 
    .ZN ( ctmn_15964 ) ) ;
NAND2_X1 ctmi_18949 ( .A1 ( phfnn_1611 ) , .A2 ( phfnn_1705 ) , 
    .ZN ( ctmn_15742 ) ) ;
INV_X1 phfnr_buf_1637 ( .A ( ctmn_15702 ) , .ZN ( phfnn_1752 ) ) ;
INV_X1 phfnr_buf_1639 ( .A ( ctmn_15711 ) , .ZN ( phfnn_1754 ) ) ;
CLKBUF_X1 HFSBUF_174_1738 ( .A ( ctmn_15151 ) , .Z ( HFSNET_1 ) ) ;
INV_X1 phfnr_buf_1641 ( .A ( ctmn_15660 ) , .ZN ( phfnn_1756 ) ) ;
OAI221_X1 ctmi_18884 ( .B1 ( HFSNET_5 ) , .B2 ( ctmn_15674 ) , 
    .C1 ( HFSNET_5 ) , .C2 ( ctmn_15680 ) , .A ( ctmn_15681 ) , 
    .ZN ( ctmn_15682 ) ) ;
INV_X1 phfnr_buf_1642 ( .A ( ctmn_15713 ) , .ZN ( phfnn_1757 ) ) ;
NAND4_X1 ctmi_18886 ( .A1 ( HFSNET_21 ) , .A2 ( phfnn_1741 ) , 
    .A3 ( ctmn_15678 ) , .A4 ( ctmn_15679 ) , .ZN ( ctmn_15680 ) ) ;
AOI22_X1 ctmi_19428 ( .A1 ( \u_shift_reg/lb3_q[0][3] [6] ) , 
    .A2 ( ctmn_15475 ) , .B1 ( \u_shift_reg/lb3_q[1][2] [6] ) , 
    .B2 ( HFSNET_16 ) , .ZN ( ctmn_16212_CDR1 ) ) ;
AOI22_X1 ctmi_19429 ( .A1 ( \u_shift_reg/lb3_q[7][4] [6] ) , 
    .A2 ( phfnn_1676 ) , .B1 ( \u_shift_reg/lb3_q[4][3] [6] ) , 
    .B2 ( phfnn_1708 ) , .ZN ( ctmn_16213_CDR1 ) ) ;
NAND3_X1 ctmTdsLR_1_2091 ( .A1 ( ctmn_15347 ) , .A2 ( ctmn_15415 ) , 
    .A3 ( ctmn_14949 ) , .ZN ( tmp_net1851 ) ) ;
INV_X1 phfnr_buf_1644 ( .A ( ctmn_15873 ) , .ZN ( phfnn_1759 ) ) ;
INV_X1 phfnr_buf_1645 ( .A ( ctmn_15907 ) , .ZN ( phfnn_1760 ) ) ;
INV_X1 phfnr_buf_1646 ( .A ( ctmn_14899 ) , .ZN ( phfnn_1761 ) ) ;
NOR2_X1 ctmi_18891 ( .A1 ( ctmn_15341 ) , .A2 ( ctmn_15459 ) , 
    .ZN ( ctmn_15679 ) ) ;
AOI22_X1 ctmi_19876 ( .A1 ( HFSNET_21 ) , .A2 ( \gap_sum[1] [4] ) , 
    .B1 ( HFSNET_25 ) , .B2 ( \gap_sum[0] [4] ) , .ZN ( ctmn_16648 ) ) ;
AOI22_X1 ctmi_19877 ( .A1 ( ctmn_14939 ) , .A2 ( \gap_sum[3] [4] ) , 
    .B1 ( ctmn_14966 ) , .B2 ( \gap_sum[2] [4] ) , .ZN ( ctmn_16649 ) ) ;
NAND3_X1 ctmi_19266 ( .A1 ( phfnn_1704 ) , .A2 ( ctmn_15187 ) , 
    .A3 ( ctmn_15576 ) , .ZN ( ctmn_16053 ) ) ;
AOI221_X1 ctmi_19175 ( .B1 ( phfnn_1622 ) , .B2 ( ctmn_15322 ) , 
    .C1 ( ctmn_15573 ) , .C2 ( phfnn_1592 ) , .A ( ctmn_15965_CDR1 ) , 
    .ZN ( ctmn_15966_CDR1 ) ) ;
OAI211_X1 ctmi_19176 ( .C1 ( phfnn_1698 ) , .C2 ( ctmn_15576 ) , 
    .A ( ctmn_15979 ) , .B ( ctmn_16047 ) , .ZN ( ctmn_15965_CDR1 ) ) ;
NAND3_X1 ctmi_18892 ( .A1 ( ctmn_14952 ) , .A2 ( ctmn_15448 ) , 
    .A3 ( phfnn_1665 ) , .ZN ( ctmn_15681 ) ) ;
AOI221_X1 ctmi_19177 ( .B1 ( phfnn_1705 ) , .B2 ( ctmn_15227 ) , 
    .C1 ( ctmn_15969 ) , .C2 ( ctmn_15616 ) , .A ( ctmn_15980_CDR1 ) , 
    .ZN ( ctmn_15981_CDR1 ) ) ;
OAI221_X1 ctmi_19267 ( .B1 ( phfnn_1683 ) , .B2 ( phfnn_1649 ) , 
    .C1 ( phfnn_1669 ) , .C2 ( ctmn_15946 ) , .A ( ctmn_15742 ) , 
    .ZN ( ctmn_16056 ) ) ;
NAND2_X1 ctmi_19086 ( .A1 ( ctmn_15500 ) , .A2 ( ctmn_15701 ) , 
    .ZN ( ctmn_15873 ) ) ;
AOI22_X1 ctmi_19346 ( .A1 ( ctmn_15597 ) , .A2 ( ctmn_16138 ) , 
    .B1 ( ctmn_16141 ) , .B2 ( phfnn_1791 ) , .ZN ( ctmn_16143 ) ) ;
AOI22_X1 ctmi_19430 ( .A1 ( \u_shift_reg/lb3_q[7][1] [6] ) , 
    .A2 ( phfnn_1674 ) , .B1 ( \u_shift_reg/lb3_q[7][0] [6] ) , 
    .B2 ( phfnn_1677 ) , .ZN ( ctmn_16214_CDR1 ) ) ;
AOI22_X1 ctmi_19431 ( .A1 ( \u_shift_reg/lb3_q[6][3] [6] ) , 
    .A2 ( phfnn_1663 ) , .B1 ( \u_shift_reg/lb3_q[6][2] [6] ) , 
    .B2 ( phfnn_1661 ) , .ZN ( ctmn_16215_CDR1 ) ) ;
NAND4_X1 ctmi_19432 ( .A1 ( ctmn_16217_CDR1 ) , .A2 ( ctmn_16218_CDR1 ) , 
    .A3 ( ctmn_16225_CDR1 ) , .A4 ( ctmn_16231_CDR1 ) , 
    .ZN ( ctmn_16232_CDR1 ) ) ;
OAI221_X1 ctmi_19347 ( .B1 ( ctmn_15660 ) , .B2 ( ctmn_16133 ) , 
    .C1 ( ctmn_15660 ) , .C2 ( ctmn_16136 ) , .A ( ctmn_16137 ) , 
    .ZN ( ctmn_16138 ) ) ;
OR3_X1 ctmi_19087 ( .A1 ( ctmn_15505 ) , .A2 ( ctmn_15874 ) , 
    .A3 ( ctmn_15875 ) , .ZN ( ctmn_15876 ) ) ;
NAND4_X1 ctmi_18893 ( .A1 ( ctmn_14959 ) , .A2 ( phfnn_1795 ) , 
    .A3 ( phfnn_1665 ) , .A4 ( ctmn_15343 ) , .ZN ( ctmn_15685 ) ) ;
INV_X1 phfnr_buf_1680 ( .A ( ctmn_15449 ) , .ZN ( phfnn_1795 ) ) ;
AND4_X1 ctmi_18895 ( .A1 ( ctmn_15434 ) , .A2 ( ctmn_15476 ) , 
    .A3 ( ctmn_15456 ) , .A4 ( ctmn_15484 ) , .ZN ( ctmn_15687 ) ) ;
INV_X1 phfnr_buf_1647 ( .A ( ctmn_15819 ) , .ZN ( phfnn_1762 ) ) ;
INV_X1 phfnr_buf_1655 ( .A ( ctmn_15844 ) , .ZN ( phfnn_1770 ) ) ;
NAND2_X1 ctmTdsLR_2_2112 ( .A1 ( ctmn_14848 ) , .A2 ( tmp_net1860 ) , 
    .ZN ( tmp_net1861 ) ) ;
AOI22_X1 ctmi_19433 ( .A1 ( \u_shift_reg/lb3_q[3][2] [6] ) , 
    .A2 ( HFSNET_12 ) , .B1 ( \u_shift_reg/lb3_q[5][0] [6] ) , 
    .B2 ( ctmn_15382 ) , .ZN ( ctmn_16217_CDR1 ) ) ;
AOI22_X1 ctmi_19434 ( .A1 ( \u_shift_reg/lb3_q[2][4] [6] ) , 
    .A2 ( HFSNET_5 ) , .B1 ( \u_shift_reg/lb3_q[6][4] [6] ) , 
    .B2 ( phfnn_1662 ) , .ZN ( ctmn_16218_CDR1 ) ) ;
NAND4_X1 ctmi_19348 ( .A1 ( ctmn_15445 ) , .A2 ( phfnn_1749 ) , 
    .A3 ( ctmn_15344 ) , .A4 ( phfnn_1657 ) , .ZN ( ctmn_16133 ) ) ;
NAND4_X1 ctmi_19349 ( .A1 ( HFSNET_25 ) , .A2 ( ctmn_16134 ) , 
    .A3 ( ctmn_16135 ) , .A4 ( ctmn_15347 ) , .ZN ( ctmn_16136 ) ) ;
AOI221_X1 ctmi_19435 ( .B1 ( \u_shift_reg/lb3_q[2][3] [6] ) , 
    .B2 ( HFSNET_3 ) , .C1 ( \u_shift_reg/lb3_q[3][1] [6] ) , 
    .C2 ( phfnn_1652 ) , .A ( ctmn_16224_CDR1 ) , .ZN ( ctmn_16225_CDR1 ) ) ;
OAI211_X1 ctmi_18951 ( .C1 ( phfnn_1680 ) , .C2 ( ctmn_15744 ) , 
    .A ( ctmn_15752 ) , .B ( ctmn_15772 ) , .ZN ( ctmn_15773 ) ) ;
AOI211_X1 ctmi_18896 ( .C1 ( phfnn_1583 ) , .C2 ( ctmn_15380 ) , 
    .A ( phfnn_1776 ) , .B ( ctmn_15400 ) , .ZN ( ctmn_15689 ) ) ;
INV_X1 phfnr_buf_1656 ( .A ( ctmn_15988 ) , .ZN ( phfnn_1771 ) ) ;
AOI211_X1 ctmi_18898 ( .C1 ( ctmn_15696 ) , .C2 ( ctmn_15700 ) , 
    .A ( ctmn_15702 ) , .B ( ctmn_15357 ) , .ZN ( ctmn_15703 ) ) ;
AOI22_X1 ctmi_19878 ( .A1 ( ctmn_14929 ) , .A2 ( \gap_sum[5] [4] ) , 
    .B1 ( HFSNET_28 ) , .B2 ( \gap_sum[4] [4] ) , .ZN ( ctmn_16650 ) ) ;
AOI22_X1 ctmi_19879 ( .A1 ( HFSNET_29 ) , .A2 ( \gap_sum[7] [4] ) , 
    .B1 ( ctmn_14923 ) , .B2 ( \gap_sum[6] [4] ) , .ZN ( ctmn_16651 ) ) ;
OR2_X1 ctmi_19880 ( .A1 ( ctmn_16657_CDR1 ) , .A2 ( ctmn_16662_CDR1 ) , 
    .ZN ( \u_folded_mac/N88 ) ) ;
NAND4_X1 ctmi_19881 ( .A1 ( ctmn_16653_CDR1 ) , .A2 ( ctmn_16654 ) , 
    .A3 ( ctmn_16655 ) , .A4 ( ctmn_16656 ) , .ZN ( ctmn_16657_CDR1 ) ) ;
AOI21_X1 ctmi_19350 ( .B1 ( \cnt_idx[k][0] ) , .B2 ( ctmn_15329 ) , 
    .A ( ctmn_16020 ) , .ZN ( ctmn_16134 ) ) ;
NAND2_X1 ctmi_19088 ( .A1 ( phfnn_1762 ) , .A2 ( phfnn_1711 ) , 
    .ZN ( ctmn_15874 ) ) ;
NAND3_X1 ctmi_18899 ( .A1 ( phfnn_1763 ) , .A2 ( HFSNET_18 ) , 
    .A3 ( ctmn_15695 ) , .ZN ( ctmn_15696 ) ) ;
AOI22_X1 ctmi_19882 ( .A1 ( HFSNET_8 ) , .A2 ( \gap_sum[8] [3] ) , 
    .B1 ( HFSNET_9 ) , .B2 ( \gap_sum[9] [3] ) , .ZN ( ctmn_16653_CDR1 ) ) ;
AOI22_X1 ctmi_19883 ( .A1 ( HFSNET_13 ) , .A2 ( \gap_sum[10] [3] ) , 
    .B1 ( ctmn_14936 ) , .B2 ( \gap_sum[11] [3] ) , .ZN ( ctmn_16654 ) ) ;
NAND4_X1 ctmi_19436 ( .A1 ( ctmn_16219_CDR1 ) , .A2 ( ctmn_16220_CDR1 ) , 
    .A3 ( ctmn_16222_CDR1 ) , .A4 ( ctmn_16223_CDR1 ) , 
    .ZN ( ctmn_16224_CDR1 ) ) ;
OAI22_X1 ctmi_18900 ( .A1 ( ctmn_15488 ) , .A2 ( ctmn_15693 ) , 
    .B1 ( ctmn_15593 ) , .B2 ( ctmn_15694 ) , .ZN ( ctmn_15695 ) ) ;
AOI22_X1 ctmi_19437 ( .A1 ( \u_shift_reg/lb3_q[4][0] [6] ) , 
    .A2 ( phfnn_1709 ) , .B1 ( \u_shift_reg/lb3_q[0][0] [6] ) , 
    .B2 ( phfnn_1700 ) , .ZN ( ctmn_16219_CDR1 ) ) ;
AOI22_X1 ctmi_19884 ( .A1 ( ctmn_14964 ) , .A2 ( \gap_sum[13] [3] ) , 
    .B1 ( ctmn_14941 ) , .B2 ( \gap_sum[12] [3] ) , .ZN ( ctmn_16655 ) ) ;
NAND3_X1 ctmi_18901 ( .A1 ( phfnn_1725 ) , .A2 ( phfnn_1742 ) , 
    .A3 ( ctmn_15692 ) , .ZN ( ctmn_15693 ) ) ;
AOI22_X1 ctmi_19885 ( .A1 ( HFSNET_23 ) , .A2 ( \gap_sum[15] [3] ) , 
    .B1 ( ctmn_14961 ) , .B2 ( \gap_sum[14] [3] ) , .ZN ( ctmn_16656 ) ) ;
NAND2_X1 ctmi_18902 ( .A1 ( phfnn_1653 ) , .A2 ( ctmn_15362 ) , 
    .ZN ( ctmn_15690 ) ) ;
NAND4_X1 ctmi_19886 ( .A1 ( ctmn_16658 ) , .A2 ( ctmn_16659 ) , 
    .A3 ( ctmn_16660 ) , .A4 ( ctmn_16661_CDR1 ) , .ZN ( ctmn_16662_CDR1 ) ) ;
AOI22_X1 ctmi_19887 ( .A1 ( HFSNET_21 ) , .A2 ( \gap_sum[1] [3] ) , 
    .B1 ( HFSNET_25 ) , .B2 ( \gap_sum[0] [3] ) , .ZN ( ctmn_16658 ) ) ;
INV_X1 phfnr_buf_1657 ( .A ( ctmn_15952 ) , .ZN ( phfnn_1772 ) ) ;
AND3_X1 ctmi_18904 ( .A1 ( ctmn_15455 ) , .A2 ( ctmn_15358 ) , 
    .A3 ( ctmn_14956 ) , .ZN ( ctmn_15692 ) ) ;
AOI22_X1 ctmi_19888 ( .A1 ( ctmn_14939 ) , .A2 ( \gap_sum[3] [3] ) , 
    .B1 ( ctmn_14966 ) , .B2 ( \gap_sum[2] [3] ) , .ZN ( ctmn_16659 ) ) ;
NAND2_X1 ctmi_18905 ( .A1 ( ctmn_15344 ) , .A2 ( ctmn_15482 ) , 
    .ZN ( ctmn_15694 ) ) ;
AOI22_X1 ctmi_19889 ( .A1 ( ctmn_14929 ) , .A2 ( \gap_sum[5] [3] ) , 
    .B1 ( HFSNET_28 ) , .B2 ( \gap_sum[4] [3] ) , .ZN ( ctmn_16660 ) ) ;
NAND4_X1 ctmi_18906 ( .A1 ( ctmn_15352 ) , .A2 ( phfnn_1787 ) , 
    .A3 ( ctmn_15697 ) , .A4 ( ctmn_15699 ) , .ZN ( ctmn_15700 ) ) ;
AOI22_X1 ctmi_19890 ( .A1 ( ctmn_14923 ) , .A2 ( \gap_sum[6] [3] ) , 
    .B1 ( HFSNET_29 ) , .B2 ( \gap_sum[7] [3] ) , .ZN ( ctmn_16661_CDR1 ) ) ;
INV_X1 phfnr_buf_1658 ( .A ( ctmn_15974 ) , .ZN ( phfnn_1773 ) ) ;
OR2_X1 ctmi_19891 ( .A1 ( ctmn_16667 ) , .A2 ( ctmn_16672 ) , 
    .ZN ( \u_folded_mac/N87 ) ) ;
INV_X1 phfnr_buf_1659 ( .A ( ctmn_15999 ) , .ZN ( phfnn_1774 ) ) ;
OAI21_X1 ctmi_18908 ( .B1 ( ctmn_15468 ) , .B2 ( ctmn_15698 ) , 
    .A ( ctmn_15467 ) , .ZN ( ctmn_15699 ) ) ;
NAND4_X1 ctmi_19892 ( .A1 ( ctmn_16663 ) , .A2 ( ctmn_16664 ) , 
    .A3 ( ctmn_16665 ) , .A4 ( ctmn_16666 ) , .ZN ( ctmn_16667 ) ) ;
NAND2_X1 ctmi_19270 ( .A1 ( ctmn_15183 ) , .A2 ( phfnn_1607 ) , 
    .ZN ( ctmn_16058 ) ) ;
NAND2_X1 ctmi_18952 ( .A1 ( \cnt_idx[oc][2] ) , .A2 ( ctmn_14896 ) , 
    .ZN ( ctmn_15744 ) ) ;
AOI211_X1 ctmi_18953 ( .C1 ( ctmn_14790 ) , .C2 ( ctmn_15642 ) , 
    .A ( ctmn_15751 ) , .B ( ctmn_15578 ) , .ZN ( ctmn_15752 ) ) ;
OAI211_X1 ctmi_18954 ( .C1 ( phfnn_1654 ) , .C2 ( ctmn_15565 ) , 
    .A ( ctmn_15749 ) , .B ( ctmn_15750 ) , .ZN ( ctmn_15751 ) ) ;
AOI22_X1 ctmi_18955 ( .A1 ( ctmn_15608 ) , .A2 ( ctmn_15745 ) , 
    .B1 ( ctmn_15746 ) , .B2 ( phfnn_1616 ) , .ZN ( ctmn_15749 ) ) ;
AOI22_X1 ctmi_19893 ( .A1 ( HFSNET_8 ) , .A2 ( \gap_sum[8] [2] ) , 
    .B1 ( HFSNET_9 ) , .B2 ( \gap_sum[9] [2] ) , .ZN ( ctmn_16663 ) ) ;
AOI22_X1 ctmi_19894 ( .A1 ( HFSNET_13 ) , .A2 ( \gap_sum[10] [2] ) , 
    .B1 ( ctmn_14936 ) , .B2 ( \gap_sum[11] [2] ) , .ZN ( ctmn_16664 ) ) ;
NAND2_X1 ctmi_18956 ( .A1 ( ctmn_15581 ) , .A2 ( ctmn_15547 ) , 
    .ZN ( ctmn_15745 ) ) ;
NAND2_X1 ctmi_18957 ( .A1 ( phfnn_1728 ) , .A2 ( ctmn_15629 ) , 
    .ZN ( ctmn_15746 ) ) ;
AOI22_X1 ctmi_19438 ( .A1 ( \u_shift_reg/lb3_q[0][1] [6] ) , 
    .A2 ( phfnn_1701 ) , .B1 ( \u_shift_reg/lb3_q[4][1] [6] ) , 
    .B2 ( ctmn_15672 ) , .ZN ( ctmn_16220_CDR1 ) ) ;
AOI22_X1 ctmi_19439 ( .A1 ( \u_shift_reg/lb3_q[7][2] [6] ) , 
    .A2 ( phfnn_1675 ) , .B1 ( \u_shift_reg/lb3_q[6][1] [6] ) , 
    .B2 ( phfnn_1659 ) , .ZN ( ctmn_16222_CDR1 ) ) ;
INV_X1 phfnr_buf_1660 ( .A ( ctmn_1302 ) , .ZN ( phfnn_1775 ) ) ;
AOI22_X1 ctmi_19895 ( .A1 ( ctmn_14964 ) , .A2 ( \gap_sum[13] [2] ) , 
    .B1 ( ctmn_14941 ) , .B2 ( \gap_sum[12] [2] ) , .ZN ( ctmn_16665 ) ) ;
AOI22_X1 ctmi_19441 ( .A1 ( \u_shift_reg/lb3_q[3][0] [6] ) , 
    .A2 ( phfnn_1651 ) , .B1 ( \u_shift_reg/lb3_q[0][2] [6] ) , 
    .B2 ( ctmn_15481 ) , .ZN ( ctmn_16223_CDR1 ) ) ;
AOI221_X1 ctmi_19442 ( .B1 ( \u_shift_reg/lb3_q[1][1] [6] ) , 
    .B2 ( ctmn_15409 ) , .C1 ( \u_shift_reg/lb3_q[1][0] [6] ) , 
    .C2 ( phfnn_1745 ) , .A ( ctmn_16230_CDR1 ) , .ZN ( ctmn_16231_CDR1 ) ) ;
NAND4_X1 ctmi_19443 ( .A1 ( ctmn_16226_CDR1 ) , .A2 ( ctmn_16227_CDR1 ) , 
    .A3 ( ctmn_16228_CDR1 ) , .A4 ( ctmn_16229_CDR1 ) , 
    .ZN ( ctmn_16230_CDR1 ) ) ;
AOI22_X1 ctmi_19444 ( .A1 ( \u_shift_reg/lb3_q[1][3] [6] ) , 
    .A2 ( phfnn_1694 ) , .B1 ( \u_shift_reg/lb3_q[4][4] [6] ) , 
    .B2 ( ctmn_15389 ) , .ZN ( ctmn_16226_CDR1 ) ) ;
AOI22_X1 ctmi_19445 ( .A1 ( \u_shift_reg/lb3_q[5][1] [6] ) , 
    .A2 ( ctmn_15400 ) , .B1 ( \u_shift_reg/lb3_q[3][3] [6] ) , 
    .B2 ( phfnn_1632 ) , .ZN ( ctmn_16227_CDR1 ) ) ;
NAND3_X1 ctmi_18909 ( .A1 ( ctmn_15455 ) , .A2 ( ctmn_15482 ) , 
    .A3 ( phfnn_1707 ) , .ZN ( ctmn_15698 ) ) ;
INV_X1 phfnr_buf_1661 ( .A ( ctmn_16009 ) , .ZN ( phfnn_1776 ) ) ;
INV_X1 ctmTdsLR_1_2094 ( .A ( ctmn_15292 ) , .ZN ( tmp_net1852 ) ) ;
NAND2_X1 ctmi_18910 ( .A1 ( ctmn_15361 ) , .A2 ( ctmn_15701 ) , 
    .ZN ( ctmn_15702 ) ) ;
NAND2_X1 ctmi_18911 ( .A1 ( \cnt_idx[k][1] ) , .A2 ( phfnn_1619 ) , 
    .ZN ( ctmn_15701 ) ) ;
INV_X1 phfnr_buf_1664 ( .A ( ctmn_15430 ) , .ZN ( phfnn_1779 ) ) ;
AOI221_X1 ctmi_18912 ( .B1 ( ctmn_15355 ) , .B2 ( ctmn_15707 ) , 
    .C1 ( ctmn_15723 ) , .C2 ( ctmn_15725 ) , .A ( phfnn_1589 ) , 
    .ZN ( ctmn_15726 ) ) ;
OAI33_X1 ctmi_18913 ( .A1 ( ctmn_15317 ) , .A2 ( ctmn_15666 ) , 
    .A3 ( ctmn_15705 ) , .B1 ( ctmn_15321 ) , .B2 ( ctmn_15595 ) , 
    .B3 ( ctmn_15706 ) , .ZN ( ctmn_15707 ) ) ;
AOI22_X1 ctmi_19446 ( .A1 ( \u_shift_reg/lb3_q[3][4] [6] ) , 
    .A2 ( phfnn_1650 ) , .B1 ( \u_shift_reg/lb3_q[5][3] [6] ) , 
    .B2 ( ctmn_15369 ) , .ZN ( ctmn_16228_CDR1 ) ) ;
NAND3_X1 ctmi_18914 ( .A1 ( HFSNET_7 ) , .A2 ( HFSNET_18 ) , 
    .A3 ( ctmn_15583 ) , .ZN ( ctmn_15705 ) ) ;
NAND2_X1 ctmi_18915 ( .A1 ( ctmn_15670 ) , .A2 ( ctmn_15423 ) , 
    .ZN ( ctmn_15706 ) ) ;
OAI22_X1 ctmi_18916 ( .A1 ( ctmn_15710 ) , .A2 ( ctmn_15711 ) , 
    .B1 ( ctmn_15722 ) , .B2 ( ctmn_15400 ) , .ZN ( ctmn_15723 ) ) ;
AOI22_X1 ctmi_19447 ( .A1 ( \u_shift_reg/lb3_q[0][4] [6] ) , 
    .A2 ( phfnn_1702 ) , .B1 ( \u_shift_reg/lb3_q[5][2] [6] ) , 
    .B2 ( phfnn_1732 ) , .ZN ( ctmn_16229_CDR1 ) ) ;
OAI211_X1 ctmi_18917 ( .C1 ( ctmn_14836 ) , .C2 ( phfnn_1606 ) , 
    .A ( ctmn_15708 ) , .B ( ctmn_15709 ) , .ZN ( ctmn_15710 ) ) ;
NAND4_X1 ctmi_19448 ( .A1 ( ctmn_16236_CDR1 ) , .A2 ( ctmn_16237_CDR1 ) , 
    .A3 ( ctmn_16238 ) , .A4 ( ctmn_16239_CDR1 ) , .ZN ( ctmn_16240_CDR1 ) ) ;
AND3_X1 ctmi_18155 ( .A1 ( phfnn_1700 ) , .A2 ( phfnn_1587 ) , 
    .A3 ( ctmn_14845 ) , .ZN ( ctmn_15160 ) ) ;
INV_X1 phfnr_buf_1669 ( .A ( ctmn_15995 ) , .ZN ( phfnn_1784 ) ) ;
NAND2_X1 ctmi_18920 ( .A1 ( ctmn_15344 ) , .A2 ( ctmn_15384 ) , 
    .ZN ( ctmn_15711 ) ) ;
AOI22_X1 ctmi_19896 ( .A1 ( HFSNET_23 ) , .A2 ( \gap_sum[15] [2] ) , 
    .B1 ( ctmn_14961 ) , .B2 ( \gap_sum[14] [2] ) , .ZN ( ctmn_16666 ) ) ;
AOI22_X1 ctmi_19449 ( .A1 ( \u_shift_reg/lb2_q[3][4] [6] ) , 
    .A2 ( phfnn_1681 ) , .B1 ( \u_shift_reg/lb1_q[0] [6] ) , 
    .B2 ( ctmn_15539 ) , .ZN ( ctmn_16236_CDR1 ) ) ;
NAND2_X1 ctmi_18921 ( .A1 ( ctmn_15712 ) , .A2 ( ctmn_15721 ) , 
    .ZN ( ctmn_15722 ) ) ;
INV_X1 phfnr_buf_1670 ( .A ( ctmn_16111 ) , .ZN ( phfnn_1785 ) ) ;
AOI22_X1 ctmi_19450 ( .A1 ( \u_shift_reg/lb2_q[2][3] [6] ) , 
    .A2 ( ctmn_15642 ) , .B1 ( \u_shift_reg/lb2_q[2][4] [6] ) , 
    .B2 ( phfnn_1715 ) , .ZN ( ctmn_16237_CDR1 ) ) ;
NAND4_X1 ctmi_19897 ( .A1 ( ctmn_16668 ) , .A2 ( ctmn_16669 ) , 
    .A3 ( ctmn_16670 ) , .A4 ( ctmn_16671 ) , .ZN ( ctmn_16672 ) ) ;
OAI211_X1 ctmi_19272 ( .C1 ( ctmn_15515 ) , .C2 ( ctmn_15525 ) , 
    .A ( ctmn_16062 ) , .B ( ctmn_16118 ) , .ZN ( ctmn_16063_CDR1 ) ) ;
OAI22_X1 ctmi_18923 ( .A1 ( ctmn_15419 ) , .A2 ( ctmn_15716 ) , 
    .B1 ( ctmn_15717 ) , .B2 ( ctmn_15720 ) , .ZN ( ctmn_15721 ) ) ;
NAND4_X1 ctmi_18924 ( .A1 ( phfnn_1757 ) , .A2 ( ctmn_15497 ) , 
    .A3 ( phfnn_1744 ) , .A4 ( ctmn_15337 ) , .ZN ( ctmn_15716 ) ) ;
NAND4_X1 ctmi_19181 ( .A1 ( ctmn_15976_CDR1 ) , .A2 ( ctmn_15648 ) , 
    .A3 ( ctmn_15540 ) , .A4 ( ctmn_15757 ) , .ZN ( ctmn_15980_CDR1 ) ) ;
NAND2_X1 ctmi_18925 ( .A1 ( ctmn_15314 ) , .A2 ( ctmn_15583 ) , 
    .ZN ( ctmn_15713 ) ) ;
INV_X1 phfnr_buf_1671 ( .A ( ctmn_15250 ) , .ZN ( phfnn_1786 ) ) ;
NOR2_X1 ctmTdsLR_2_2092 ( .A1 ( ctmn_15837 ) , .A2 ( tmp_net1851 ) , 
    .ZN ( ctmn_15846 ) ) ;
NAND2_X1 ctmi_18928 ( .A1 ( phfnn_1740 ) , .A2 ( ctmn_15314 ) , 
    .ZN ( ctmn_15717 ) ) ;
NAND4_X1 ctmi_19089 ( .A1 ( \cnt_idx[oc][1] ) , .A2 ( ctmn_15394 ) , 
    .A3 ( ctmn_15411 ) , .A4 ( ctmn_15437 ) , .ZN ( ctmn_15875 ) ) ;
NAND4_X1 ctmi_18929 ( .A1 ( ctmn_14941 ) , .A2 ( ctmn_15718 ) , 
    .A3 ( phfnn_1752 ) , .A4 ( phfnn_1620 ) , .ZN ( ctmn_15720 ) ) ;
AND2_X1 ctmi_18930 ( .A1 ( ctmn_15384 ) , .A2 ( ctmn_15442 ) , 
    .ZN ( ctmn_15718 ) ) ;
NOR2_X1 ctmTdsLR_2_2095 ( .A1 ( tmp_net1852 ) , .A2 ( ctmn_14825 ) , 
    .ZN ( ctmn_15294 ) ) ;
AND4_X1 ctmi_18932 ( .A1 ( ctmn_15388 ) , .A2 ( ctmn_15500 ) , 
    .A3 ( ctmn_15724 ) , .A4 ( phfnn_1742 ) , .ZN ( ctmn_15725 ) ) ;
AOI22_X1 ctmi_19451 ( .A1 ( \u_shift_reg/lb2_q[3][1] [6] ) , 
    .A2 ( ctmn_15553 ) , .B1 ( \u_shift_reg/lb2_q[2][2] [6] ) , 
    .B2 ( ctmn_15753 ) , .ZN ( ctmn_16238 ) ) ;
OR2_X1 ctmTdsLR_1_2100 ( .A1 ( ctmn_15539 ) , .A2 ( ctmn_15606 ) , 
    .ZN ( tmp_net1854 ) ) ;
AOI22_X1 ctmi_18934 ( .A1 ( ctmn_15621 ) , .A2 ( ctmn_15728 ) , 
    .B1 ( ctmn_14838 ) , .B2 ( phfnn_1623 ) , .ZN ( ctmn_15729 ) ) ;
INV_X1 phfnr_buf_1676 ( .A ( ctmn_15921 ) , .ZN ( phfnn_1791 ) ) ;
AOI221_X1 ctmi_18936 ( .B1 ( ctmn_15268 ) , .B2 ( phfnn_1715 ) , 
    .C1 ( phfnn_1641 ) , .C2 ( ctmn_15644 ) , .A ( ctmn_15733 ) , 
    .ZN ( ctmn_15734 ) ) ;
NAND2_X1 ctmi_18937 ( .A1 ( \cnt_idx[k][2] ) , .A2 ( phfnn_1621 ) , 
    .ZN ( ctmn_15730 ) ) ;
AOI22_X1 ctmi_19452 ( .A1 ( \u_shift_reg/lb2_q[1][4] [6] ) , 
    .A2 ( phfnn_1746 ) , .B1 ( \u_shift_reg/lb2_q[1][0] [6] ) , 
    .B2 ( ctmn_15551 ) , .ZN ( ctmn_16239_CDR1 ) ) ;
NAND4_X1 ctmi_19453 ( .A1 ( ctmn_16241_CDR1 ) , .A2 ( ctmn_16242_CDR1 ) , 
    .A3 ( ctmn_16243_CDR1 ) , .A4 ( ctmn_16244_CDR1 ) , 
    .ZN ( ctmn_16245_CDR1 ) ) ;
NAND2_X1 ctmi_18958 ( .A1 ( ctmn_14893 ) , .A2 ( ctmn_15526 ) , 
    .ZN ( ctmn_15747 ) ) ;
INV_X1 phfnr_buf_1678 ( .A ( ctmn_15162 ) , .ZN ( phfnn_1793 ) ) ;
AOI21_X1 ctmi_18939 ( .B1 ( phfnn_1670 ) , .B2 ( phfnn_1613 ) , 
    .A ( ctmn_14893 ) , .ZN ( ctmn_15733 ) ) ;
NOR2_X1 ctmTdsLR_2_2117 ( .A1 ( ctmn_15548 ) , .A2 ( tmp_net1863 ) , 
    .ZN ( ctmn_15549 ) ) ;
OAI211_X1 ctmi_18941 ( .C1 ( \cnt_idx[oc][0] ) , .C2 ( phfnn_1596 ) , 
    .A ( ctmn_14802 ) , .B ( ctmn_15739 ) , .ZN ( ctmn_15740 ) ) ;
OAI211_X1 ctmTdsLR_3_2113 ( .C1 ( ctmn_14830 ) , .C2 ( _0_net_ ) , 
    .A ( phfnn_1810 ) , .B ( tmp_net1861 ) , .ZN ( ctmn_14875 ) ) ;
NAND2_X1 ctmi_18943 ( .A1 ( phfnn_1583 ) , .A2 ( ctmn_15546 ) , 
    .ZN ( ctmn_15736 ) ) ;
NOR2_X2 ctmi_18944 ( .A1 ( phfnn_1593 ) , .A2 ( ctmn_15388 ) , 
    .ZN ( ctmn_15737 ) ) ;
INV_X1 phfnr_buf_1684 ( .A ( ctmn_15046 ) , .ZN ( phfnn_1799 ) ) ;
AND4_X1 ctmTdsLR_1_2096 ( .A1 ( ctmn_15445 ) , .A2 ( ctmn_15836 ) , 
    .A3 ( phfnn_1757 ) , .A4 ( ctmn_15418 ) , .ZN ( phfnn_1790 ) ) ;
AOI22_X1 ctmi_19898 ( .A1 ( HFSNET_21 ) , .A2 ( \gap_sum[1] [2] ) , 
    .B1 ( HFSNET_25 ) , .B2 ( \gap_sum[0] [2] ) , .ZN ( ctmn_16668 ) ) ;
OAI21_X1 ctmi_18960 ( .B1 ( ctmn_15637 ) , .B2 ( ctmn_15737 ) , 
    .A ( ctmn_14947 ) , .ZN ( ctmn_15750 ) ) ;
AOI211_X1 ctmi_18961 ( .C1 ( ctmn_14940 ) , .C2 ( ctmn_15753 ) , 
    .A ( ctmn_15769 ) , .B ( ctmn_15771 ) , .ZN ( ctmn_15772 ) ) ;
INV_X1 phfnr_buf_1686 ( .A ( ctmn_15272 ) , .ZN ( phfnn_1801 ) ) ;
OAI211_X1 ctmi_18963 ( .C1 ( \cnt_idx[oc][2] ) , .C2 ( ctmn_15756 ) , 
    .A ( ctmn_15762 ) , .B ( ctmn_15768 ) , .ZN ( ctmn_15769 ) ) ;
OAI221_X1 ctmi_18964 ( .B1 ( ctmn_15728 ) , .B2 ( ctmn_14893 ) , 
    .C1 ( ctmn_15728 ) , .C2 ( ctmn_15754 ) , .A ( ctmn_15755 ) , 
    .ZN ( ctmn_15756 ) ) ;
OR3_X1 ctmi_19352 ( .A1 ( ctmn_15831 ) , .A2 ( ctmn_15912 ) , 
    .A3 ( ctmn_15338 ) , .ZN ( ctmn_16137 ) ) ;
NAND3_X1 ctmi_18965 ( .A1 ( ctmn_14788 ) , .A2 ( phfnn_1685 ) , 
    .A3 ( ctmn_15634 ) , .ZN ( ctmn_15754 ) ) ;
AOI221_X1 ctmi_19182 ( .B1 ( ctmn_14895 ) , .B2 ( ctmn_15972 ) , 
    .C1 ( phfnn_1646 ) , .C2 ( ctmn_14788 ) , .A ( phfnn_1773 ) , 
    .ZN ( ctmn_15976_CDR1 ) ) ;
NAND3_X1 ctmi_18966 ( .A1 ( phfnn_1581 ) , .A2 ( phfnn_1699 ) , 
    .A3 ( ctmn_15632 ) , .ZN ( ctmn_15755 ) ) ;
AOI22_X1 ctmi_19454 ( .A1 ( \u_shift_reg/lb2_q[2][0] [6] ) , 
    .A2 ( ctmn_15628 ) , .B1 ( \u_shift_reg/lb2_q[0][3] [6] ) , 
    .B2 ( phfnn_1705 ) , .ZN ( ctmn_16241_CDR1 ) ) ;
AOI22_X1 ctmi_19455 ( .A1 ( \u_shift_reg/lb2_q[0][1] [6] ) , 
    .A2 ( phfnn_1704 ) , .B1 ( \u_shift_reg/lb2_q[0][2] [6] ) , 
    .B2 ( phfnn_1706 ) , .ZN ( ctmn_16242_CDR1 ) ) ;
AOI221_X1 ctmi_18967 ( .B1 ( HFSNET_4 ) , .B2 ( ctmn_15758 ) , 
    .C1 ( ctmn_15759 ) , .C2 ( ctmn_14921 ) , .A ( ctmn_15761 ) , 
    .ZN ( ctmn_15762 ) ) ;
NAND2_X1 ctmi_18968 ( .A1 ( ctmn_15655 ) , .A2 ( ctmn_15757 ) , 
    .ZN ( ctmn_15758 ) ) ;
OAI22_X1 ctmi_19353 ( .A1 ( ctmn_15713 ) , .A2 ( ctmn_16139 ) , 
    .B1 ( ctmn_15705 ) , .B2 ( ctmn_16140 ) , .ZN ( ctmn_16141 ) ) ;
NAND2_X1 ctmi_18969 ( .A1 ( ctmn_15728 ) , .A2 ( ctmn_15187 ) , 
    .ZN ( ctmn_15757 ) ) ;
INV_X1 phfnr_buf_1687 ( .A ( ctmn_15073 ) , .ZN ( phfnn_1802 ) ) ;
AOI22_X1 ctmi_19456 ( .A1 ( \u_shift_reg/lb2_q[0][4] [6] ) , 
    .A2 ( ctmn_15737 ) , .B1 ( \u_shift_reg/lb2_q[1][2] [6] ) , 
    .B2 ( ctmn_15520 ) , .ZN ( ctmn_16243_CDR1 ) ) ;
OAI211_X1 ctmi_18971 ( .C1 ( ctmn_14953 ) , .C2 ( ctmn_15547 ) , 
    .A ( ctmn_15760 ) , .B ( ctmn_15612 ) , .ZN ( ctmn_15761 ) ) ;
AOI22_X1 ctmi_18972 ( .A1 ( ctmn_14918 ) , .A2 ( phfnn_1645 ) , 
    .B1 ( phfnn_1622 ) , .B2 ( ctmn_15318 ) , .ZN ( ctmn_15760 ) ) ;
AOI221_X1 ctmi_18973 ( .B1 ( phfnn_1629 ) , .B2 ( ctmn_15764 ) , 
    .C1 ( ctmn_14894 ) , .C2 ( phfnn_1646 ) , .A ( ctmn_15767 ) , 
    .ZN ( ctmn_15768 ) ) ;
INV_X1 phfnr_buf_1688 ( .A ( ctmn_14989 ) , .ZN ( phfnn_1803 ) ) ;
INV_X1 phfnr_buf_1690 ( .A ( ctmn_15145 ) , .ZN ( phfnn_1805 ) ) ;
INV_X1 phfnr_buf_1691 ( .A ( ctmn_15167 ) , .ZN ( phfnn_1806 ) ) ;
AOI21_X1 ctmi_18977 ( .B1 ( ctmn_15766 ) , .B2 ( ctmn_15736 ) , 
    .A ( ctmn_14894 ) , .ZN ( ctmn_15767 ) ) ;
AOI22_X1 ctmi_19899 ( .A1 ( ctmn_14939 ) , .A2 ( \gap_sum[3] [2] ) , 
    .B1 ( ctmn_14966 ) , .B2 ( \gap_sum[2] [2] ) , .ZN ( ctmn_16669 ) ) ;
NAND2_X1 ctmi_18978 ( .A1 ( phfnn_1582 ) , .A2 ( ctmn_15628 ) , 
    .ZN ( ctmn_15766 ) ) ;
NAND2_X1 ctmi_19273 ( .A1 ( phfnn_1646 ) , .A2 ( ctmn_14802 ) , 
    .ZN ( ctmn_16062 ) ) ;
OAI221_X1 ctmi_18979 ( .B1 ( ctmn_15261 ) , .B2 ( phfnn_1698 ) , 
    .C1 ( ctmn_15558 ) , .C2 ( ctmn_15270 ) , .A ( ctmn_15770 ) , 
    .ZN ( ctmn_15771 ) ) ;
NAND2_X1 ctmi_19354 ( .A1 ( ctmn_15847 ) , .A2 ( ctmn_15898 ) , 
    .ZN ( ctmn_16139 ) ) ;
NAND4_X1 ctmi_19274 ( .A1 ( ctmn_14787 ) , .A2 ( ctmn_16097 ) , 
    .A3 ( ctmn_16110 ) , .A4 ( ctmn_16117 ) , .ZN ( ctmn_16118 ) ) ;
OAI221_X1 ctmi_18980 ( .B1 ( ctmn_15322 ) , .B2 ( phfnn_1600 ) , 
    .C1 ( ctmn_15322 ) , .C2 ( \cnt_idx[ic][3] ) , .A ( phfnn_1576 ) , 
    .ZN ( ctmn_15770 ) ) ;
OAI221_X1 ctmi_18981 ( .B1 ( phfnn_1611 ) , .B2 ( ctmn_15774 ) , 
    .C1 ( phfnn_1673 ) , .C2 ( ctmn_15777 ) , .A ( ctmn_15780 ) , 
    .ZN ( ctmn_15781 ) ) ;
AOI22_X1 ctmi_19275 ( .A1 ( ctmn_15391 ) , .A2 ( ctmn_16088 ) , 
    .B1 ( ctmn_16095 ) , .B2 ( ctmn_16096 ) , .ZN ( ctmn_16097 ) ) ;
AOI211_X1 ctmi_18982 ( .C1 ( ctmn_14788 ) , .C2 ( ctmn_15553 ) , 
    .A ( phfnn_1681 ) , .B ( ctmn_15737 ) , .ZN ( ctmn_15774 ) ) ;
AOI221_X1 ctmTdsLR_2_2101 ( .B1 ( ctmn_16058 ) , .B2 ( phfnn_1706 ) , 
    .C1 ( tmp_net1854 ) , .C2 ( \cnt_idx[oc][0] ) , .A ( ctmn_15559 ) , 
    .ZN ( ctmn_16060_CDR1 ) ) ;
AOI22_X1 ctmi_19900 ( .A1 ( ctmn_14929 ) , .A2 ( \gap_sum[5] [2] ) , 
    .B1 ( HFSNET_28 ) , .B2 ( \gap_sum[4] [2] ) , .ZN ( ctmn_16670 ) ) ;
INV_X1 phfnr_buf_1694 ( .A ( ctmn_14887 ) , .ZN ( phfnn_1809 ) ) ;
AOI22_X1 ctmi_19901 ( .A1 ( HFSNET_29 ) , .A2 ( \gap_sum[7] [2] ) , 
    .B1 ( ctmn_14923 ) , .B2 ( \gap_sum[6] [2] ) , .ZN ( ctmn_16671 ) ) ;
NAND4_X1 ctmi_19090 ( .A1 ( ctmn_15877 ) , .A2 ( phfnn_1763 ) , 
    .A3 ( ctmn_15314 ) , .A4 ( phfnn_1658 ) , .ZN ( ctmn_15878 ) ) ;
AOI22_X1 ctmi_19457 ( .A1 ( \u_shift_reg/lb2_q[2][1] [6] ) , 
    .A2 ( ctmn_15728 ) , .B1 ( \u_shift_reg/lb2_q[3][0] [6] ) , 
    .B2 ( ctmn_15571 ) , .ZN ( ctmn_16244_CDR1 ) ) ;
NAND4_X1 ctmi_19458 ( .A1 ( ctmn_16246_CDR1 ) , .A2 ( ctmn_16247_CDR1 ) , 
    .A3 ( ctmn_16248_CDR1 ) , .A4 ( ctmn_16249_CDR1 ) , 
    .ZN ( ctmn_16250_CDR1 ) ) ;
OAI21_X1 ctmi_19183 ( .B1 ( ctmn_15512 ) , .B2 ( phfnn_1581 ) , 
    .A ( phfnn_1613 ) , .ZN ( ctmn_15972 ) ) ;
AOI22_X1 ctmi_19459 ( .A1 ( \u_shift_reg/lb2_q[3][2] [6] ) , 
    .A2 ( ctmn_15573 ) , .B1 ( \u_shift_reg/lb2_q[1][1] [6] ) , 
    .B2 ( ctmn_15640 ) , .ZN ( ctmn_16246_CDR1 ) ) ;
AOI21_X1 ctmi_18985 ( .B1 ( ctmn_14788 ) , .B2 ( ctmn_15539 ) , 
    .A ( ctmn_15640 ) , .ZN ( ctmn_15777 ) ) ;
OAI21_X1 ctmi_18986 ( .B1 ( phfnn_1706 ) , .B2 ( ctmn_15779 ) , 
    .A ( phfnn_1640 ) , .ZN ( ctmn_15780 ) ) ;
AOI22_X1 ctmi_19460 ( .A1 ( \u_shift_reg/lb1_q[2] [6] ) , .A2 ( ctmn_15606 ) , 
    .B1 ( \u_shift_reg/lb1_q[3] [6] ) , .B2 ( phfnn_1645 ) , 
    .ZN ( ctmn_16247_CDR1 ) ) ;
OAI221_X1 ctmi_19276 ( .B1 ( ctmn_16066 ) , .B2 ( ctmn_16069 ) , 
    .C1 ( ctmn_16066 ) , .C2 ( ctmn_16073 ) , .A ( ctmn_16087 ) , 
    .ZN ( ctmn_16088 ) ) ;
NAND4_X1 ctmi_19355 ( .A1 ( ctmn_15352 ) , .A2 ( phfnn_1781 ) , 
    .A3 ( ctmn_15708 ) , .A4 ( ctmn_15937 ) , .ZN ( ctmn_16140 ) ) ;
NAND2_X1 ctmi_19184 ( .A1 ( ctmn_15254 ) , .A2 ( ctmn_14789 ) , 
    .ZN ( ctmn_15973 ) ) ;
INV_X1 phfnr_buf_1695 ( .A ( ctmn_14873 ) , .ZN ( phfnn_1810 ) ) ;
AOI22_X1 ctmi_19461 ( .A1 ( \u_shift_reg/lb1_q[1] [6] ) , .A2 ( phfnn_1646 ) , 
    .B1 ( \u_shift_reg/lb1_q[4] [6] ) , .B2 ( phfnn_1644 ) , 
    .ZN ( ctmn_16248_CDR1 ) ) ;
AOI22_X1 ctmi_19462 ( .A1 ( \u_shift_reg/lb2_q[1][3] [6] ) , 
    .A2 ( ctmn_15644 ) , .B1 ( \u_shift_reg/lb2_q[3][3] [6] ) , 
    .B2 ( ctmn_15637 ) , .ZN ( ctmn_16249_CDR1 ) ) ;
INV_X1 phfnr_buf_1697 ( .A ( \u_folded_mac/op_a [3] ) , .ZN ( phfnn_1812 ) ) ;
INV_X1 phfnr_buf_1698 ( .A ( \u_folded_mac/op_a [1] ) , .ZN ( phfnn_1813 ) ) ;
NAND4_X1 ctmi_19277 ( .A1 ( phfnn_1748 ) , .A2 ( ctmn_15659 ) , 
    .A3 ( ctmn_15343 ) , .A4 ( phfnn_1658 ) , .ZN ( ctmn_16066 ) ) ;
NAND2_X1 ctmTdsLR_2_2121 ( .A1 ( tmp_net1865 ) , .A2 ( HFSNET_27 ) , 
    .ZN ( ctmn_15236 ) ) ;
INV_X1 phfnr_buf_1701 ( .A ( \u_folded_mac/acc_base [9] ) , 
    .ZN ( phfnn_1816 ) ) ;
OAI21_X1 ctmi_18992 ( .B1 ( ctmn_15642 ) , .B2 ( phfnn_1681 ) , 
    .A ( ctmn_15258 ) , .ZN ( ctmn_15786 ) ) ;
NAND3_X1 ctmi_18993 ( .A1 ( ctmn_14787 ) , .A2 ( ctmn_15857 ) , 
    .A3 ( ctmn_15866 ) , .ZN ( ctmn_15867 ) ) ;
OR4_X1 ctmi_19463 ( .A1 ( ctmn_16288_CDR1 ) , .A2 ( ctmn_16293_CDR1 ) , 
    .A3 ( ctmn_16298_CDR1 ) , .A4 ( ctmn_16303_CDR1 ) , 
    .ZN ( \u_folded_mac/op_a [5] ) ) ;
OAI221_X1 ctmi_19464 ( .B1 ( ctmn_16255 ) , .B2 ( ctmn_14846 ) , 
    .C1 ( ctmn_15565 ) , .C2 ( ctmn_16260 ) , .A ( ctmn_16287_CDR1 ) , 
    .ZN ( ctmn_16288_CDR1 ) ) ;
AOI221_X1 ctmi_18994 ( .B1 ( ctmn_15362 ) , .B2 ( ctmn_15825 ) , 
    .C1 ( ctmn_15834 ) , .C2 ( ctmn_15835 ) , .A ( ctmn_15856 ) , 
    .ZN ( ctmn_15857 ) ) ;
AOI221_X1 ctmi_19465 ( .B1 ( \gap_sum[6] [11] ) , .B2 ( ctmn_15319 ) , 
    .C1 ( ctmn_15322 ) , .C2 ( \gap_sum[7] [11] ) , .A ( ctmn_16254_CDR1 ) , 
    .ZN ( ctmn_16255 ) ) ;
AOI221_X1 ctmTdsLR_1_2097 ( .B1 ( ctmn_14912 ) , .B2 ( ctmn_15332 ) , 
    .C1 ( ctmn_14912 ) , .C2 ( ctmn_15329 ) , .A ( phfnn_1776 ) , 
    .ZN ( ctmn_16075 ) ) ;
OAI33_X1 ctmi_18995 ( .A1 ( ctmn_15481 ) , .A2 ( ctmn_15809 ) , 
    .A3 ( ctmn_15810 ) , .B1 ( phfnn_1693 ) , .B2 ( phfnn_1661 ) , 
    .B3 ( ctmn_15824 ) , .ZN ( ctmn_15825 ) ) ;
OAI22_X1 ctmi_19357 ( .A1 ( ctmn_15488 ) , .A2 ( ctmn_16157 ) , 
    .B1 ( ctmn_15711 ) , .B2 ( ctmn_16168 ) , .ZN ( ctmn_16169 ) ) ;
AOI22_X1 ctmi_18996 ( .A1 ( ctmn_15798 ) , .A2 ( phfnn_1707 ) , 
    .B1 ( ctmn_15384 ) , .B2 ( ctmn_15808 ) , .ZN ( ctmn_15809 ) ) ;
OAI22_X1 ctmi_18997 ( .A1 ( ctmn_15789 ) , .A2 ( phfnn_1779 ) , 
    .B1 ( ctmn_15797 ) , .B2 ( ctmn_15389 ) , .ZN ( ctmn_15798 ) ) ;
NAND4_X1 ctmi_18998 ( .A1 ( phfnn_1725 ) , .A2 ( ctmn_15434 ) , 
    .A3 ( ctmn_15476 ) , .A4 ( ctmn_15788 ) , .ZN ( ctmn_15789 ) ) ;
INV_X1 phfnr_buf_1703 ( .A ( ctmn_14889 ) , .ZN ( phfnn_1818 ) ) ;
OAI221_X1 ctmTdsLR_1_2122 ( .B1 ( phfnn_1595 ) , .B2 ( ctmn_15165 ) , 
    .C1 ( phfnn_1595 ) , .C2 ( ctmn_15177 ) , .A ( ctmn_15180 ) , 
    .ZN ( \u_folded_mac/acc_base [11] ) ) ;
NAND4_X1 ctmi_19358 ( .A1 ( ctmn_15347 ) , .A2 ( phfnn_1664 ) , 
    .A3 ( ctmn_15320 ) , .A4 ( ctmn_16156 ) , .ZN ( ctmn_16157 ) ) ;
NAND3_X1 ctmi_19466 ( .A1 ( ctmn_16251_CDR1 ) , .A2 ( ctmn_16252_CDR1 ) , 
    .A3 ( ctmn_16253_CDR1 ) , .ZN ( ctmn_16254_CDR1 ) ) ;
NAND2_X1 ctmi_19001 ( .A1 ( ctmn_15352 ) , .A2 ( ctmn_15796 ) , 
    .ZN ( ctmn_15797 ) ) ;
OAI22_X1 ctmi_19002 ( .A1 ( ctmn_15794 ) , .A2 ( ctmn_15587 ) , 
    .B1 ( ctmn_15795 ) , .B2 ( phfnn_1745 ) , .ZN ( ctmn_15796 ) ) ;
NAND4_X1 ctmi_19003 ( .A1 ( ctmn_15451 ) , .A2 ( phfnn_1756 ) , 
    .A3 ( ctmn_15791 ) , .A4 ( ctmn_15793 ) , .ZN ( ctmn_15794 ) ) ;
INV_X1 phfnr_buf_1704 ( .A ( \u_folded_mac/acc_base [19] ) , 
    .ZN ( phfnn_1819 ) ) ;
INV_X1 phfnr_buf_1705 ( .A ( \u_folded_mac/acc_base [18] ) , 
    .ZN ( phfnn_1820 ) ) ;
AOI22_X1 ctmi_19467 ( .A1 ( \gap_sum[1] [11] ) , .A2 ( ctmn_15332 ) , 
    .B1 ( \gap_sum[0] [11] ) , .B2 ( phfnn_1619 ) , .ZN ( ctmn_16251_CDR1 ) ) ;
AND4_X1 ctmi_19006 ( .A1 ( ctmn_15792 ) , .A2 ( ctmn_15394 ) , 
    .A3 ( ctmn_15415 ) , .A4 ( HFSNET_25 ) , .ZN ( ctmn_15793 ) ) ;
AOI22_X1 ctmi_19468 ( .A1 ( \gap_sum[2] [11] ) , .A2 ( ctmn_15339 ) , 
    .B1 ( ctmn_15315 ) , .B2 ( \gap_sum[3] [11] ) , .ZN ( ctmn_16252_CDR1 ) ) ;
OR2_X1 ctmi_19007 ( .A1 ( phfnn_1584 ) , .A2 ( ctmn_15564 ) , 
    .ZN ( ctmn_15792 ) ) ;
NAND2_X1 ctmi_19008 ( .A1 ( ctmn_15491 ) , .A2 ( ctmn_15377 ) , 
    .ZN ( ctmn_15795 ) ) ;
AOI21_X1 ctmi_19009 ( .B1 ( ctmn_15802 ) , .B2 ( ctmn_15806 ) , 
    .A ( ctmn_15807 ) , .ZN ( ctmn_15808 ) ) ;
AOI22_X1 ctmi_19469 ( .A1 ( \gap_sum[5] [11] ) , .A2 ( phfnn_1618 ) , 
    .B1 ( \gap_sum[4] [11] ) , .B2 ( ctmn_15329 ) , .ZN ( ctmn_16253_CDR1 ) ) ;
AOI221_X1 ctmi_19470 ( .B1 ( \gap_sum[12] [11] ) , .B2 ( ctmn_15329 ) , 
    .C1 ( \gap_sum[8] [11] ) , .C2 ( phfnn_1619 ) , .A ( ctmn_16259 ) , 
    .ZN ( ctmn_16260 ) ) ;
NAND4_X1 ctmi_19010 ( .A1 ( ctmn_15799 ) , .A2 ( ctmn_15800 ) , 
    .A3 ( ctmn_15801 ) , .A4 ( ctmn_15363 ) , .ZN ( ctmn_15802 ) ) ;
INV_X1 phfnr_buf_1709 ( .A ( \u_folded_mac/acc_base [13] ) , 
    .ZN ( phfnn_1824 ) ) ;
NOR2_X1 ctmi_19012 ( .A1 ( ctmn_15364 ) , .A2 ( ctmn_15595 ) , 
    .ZN ( ctmn_15800 ) ) ;
INV_X1 phfnr_buf_1711 ( .A ( \DP_OP_397_376_58205_J1/ctmn_16742 ) , 
    .ZN ( phfnn_1826 ) ) ;
OAI221_X1 ctmi_19359 ( .B1 ( ctmn_16145 ) , .B2 ( ctmn_16146 ) , 
    .C1 ( ctmn_16145 ) , .C2 ( ctmn_16151 ) , .A ( ctmn_16155 ) , 
    .ZN ( ctmn_16156 ) ) ;
NAND2_X1 ctmi_19360 ( .A1 ( ctmn_15801 ) , .A2 ( ctmn_15337 ) , 
    .ZN ( ctmn_16145 ) ) ;
NAND4_X1 ctmi_19361 ( .A1 ( ctmn_15659 ) , .A2 ( ctmn_15788 ) , 
    .A3 ( ctmn_16100 ) , .A4 ( ctmn_16113 ) , .ZN ( ctmn_16146 ) ) ;
NAND3_X1 ctmi_19362 ( .A1 ( ctmn_15356 ) , .A2 ( ctmn_15792 ) , 
    .A3 ( ctmn_16150 ) , .ZN ( ctmn_16151 ) ) ;
NAND4_X1 ctmi_19014 ( .A1 ( ctmn_15442 ) , .A2 ( phfnn_1782 ) , 
    .A3 ( ctmn_15804 ) , .A4 ( ctmn_15805 ) , .ZN ( ctmn_15806 ) ) ;
NOR2_X1 ctmi_19015 ( .A1 ( ctmn_15402 ) , .A2 ( ctmn_15803 ) , 
    .ZN ( ctmn_15804 ) ) ;
NAND2_X1 ctmi_19016 ( .A1 ( ctmn_15371 ) , .A2 ( HFSNET_18 ) , 
    .ZN ( ctmn_15803 ) ) ;
INV_X1 phfnr_buf_1712 ( .A ( \DP_OP_397_376_58205_J1/ctmn_16715 ) , 
    .ZN ( phfnn_1827 ) ) ;
AND4_X1 ctmi_19017 ( .A1 ( phfnn_1657 ) , .A2 ( ctmn_15356 ) , 
    .A3 ( ctmn_15361 ) , .A4 ( ctmn_14952 ) , .ZN ( ctmn_15805 ) ) ;
OAI21_X1 ctmi_19185 ( .B1 ( phfnn_1681 ) , .B2 ( ctmn_15553 ) , 
    .A ( ctmn_15268 ) , .ZN ( ctmn_15974 ) ) ;
NAND3_X1 ctmi_19018 ( .A1 ( ctmn_15342 ) , .A2 ( ctmn_15347 ) , 
    .A3 ( ctmn_15411 ) , .ZN ( ctmn_15807 ) ) ;
NAND2_X1 ctmi_19019 ( .A1 ( ctmn_15395 ) , .A2 ( phfnn_1684 ) , 
    .ZN ( ctmn_15810 ) ) ;
AOI22_X1 ctmi_19020 ( .A1 ( ctmn_15820 ) , .A2 ( ctmn_15821 ) , 
    .B1 ( ctmn_15390 ) , .B2 ( ctmn_15823 ) , .ZN ( ctmn_15824 ) ) ;
OAI33_X1 ctmi_19021 ( .A1 ( phfnn_1785 ) , .A2 ( ctmn_15812 ) , 
    .A3 ( ctmn_15815 ) , .B1 ( ctmn_15816 ) , .B2 ( ctmn_15817 ) , 
    .B3 ( ctmn_15819 ) , .ZN ( ctmn_15820 ) ) ;
INV_X1 phfnr_buf_1713 ( .A ( \DP_OP_397_376_58205_J1/ctmn_16723 ) , 
    .ZN ( phfnn_1828 ) ) ;
NAND2_X1 ctmi_19023 ( .A1 ( HFSNET_29 ) , .A2 ( ctmn_15500 ) , 
    .ZN ( ctmn_15812 ) ) ;
NAND3_X1 ctmi_19471 ( .A1 ( ctmn_16256_CDR1 ) , .A2 ( ctmn_16257_CDR1 ) , 
    .A3 ( ctmn_16258_CDR1 ) , .ZN ( ctmn_16259 ) ) ;
OR2_X1 ctmi_19902 ( .A1 ( ctmn_16677 ) , .A2 ( ctmn_16682 ) , 
    .ZN ( \u_folded_mac/N86 ) ) ;
NAND4_X1 ctmi_19903 ( .A1 ( ctmn_16673 ) , .A2 ( ctmn_16674 ) , 
    .A3 ( ctmn_16675 ) , .A4 ( ctmn_16676 ) , .ZN ( ctmn_16677 ) ) ;
NAND4_X1 ctmi_19024 ( .A1 ( ctmn_15814 ) , .A2 ( ctmn_15344 ) , 
    .A3 ( ctmn_15394 ) , .A4 ( ctmn_15418 ) , .ZN ( ctmn_15815 ) ) ;
INV_X1 phfnr_buf_1714 ( .A ( \DP_OP_397_376_58205_J1/ctmn_16754 ) , 
    .ZN ( phfnn_1829 ) ) ;
AOI22_X1 ctmi_19904 ( .A1 ( HFSNET_8 ) , .A2 ( \gap_sum[8] [1] ) , 
    .B1 ( HFSNET_9 ) , .B2 ( \gap_sum[9] [1] ) , .ZN ( ctmn_16673 ) ) ;
INV_X1 phfnr_buf_1715 ( .A ( \u_folded_mac/op_w [7] ) , .ZN ( phfnn_1830 ) ) ;
BUF_X4 ctsctobgt_ht1_inst_2859 ( .A ( ZCTSNET_33 ) , .Z ( ctsctobgt_ht1_0 ) ) ;
INV_X1 phfnr_buf_1716 ( .A ( \DP_OP_397_376_58205_J1/ctmn_16773 ) , 
    .ZN ( phfnn_1831 ) ) ;
NAND4_X1 ctmi_19027 ( .A1 ( phfnn_1756 ) , .A2 ( ctmn_15442 ) , 
    .A3 ( phfnn_1744 ) , .A4 ( ctmn_15314 ) , .ZN ( ctmn_15816 ) ) ;
AOI22_X1 ctmi_19905 ( .A1 ( HFSNET_13 ) , .A2 ( \gap_sum[10] [1] ) , 
    .B1 ( ctmn_14936 ) , .B2 ( \gap_sum[11] [1] ) , .ZN ( ctmn_16674 ) ) ;
NAND2_X1 ctmi_19028 ( .A1 ( ctmn_14923 ) , .A2 ( ctmn_15356 ) , 
    .ZN ( ctmn_15817 ) ) ;
OR4_X1 ctmi_19029 ( .A1 ( phfnn_1674 ) , .A2 ( phfnn_1651 ) , 
    .A3 ( phfnn_1662 ) , .A4 ( ctmn_15489 ) , .ZN ( ctmn_15819 ) ) ;
AOI22_X1 ctmi_19906 ( .A1 ( ctmn_14964 ) , .A2 ( \gap_sum[13] [1] ) , 
    .B1 ( ctmn_14941 ) , .B2 ( \gap_sum[12] [1] ) , .ZN ( ctmn_16675 ) ) ;
INV_X1 phfnr_buf_1717 ( .A ( \DP_OP_397_376_58205_J1/ctmn_16756 ) , 
    .ZN ( phfnn_1832 ) ) ;
AOI22_X1 ctmi_19907 ( .A1 ( HFSNET_23 ) , .A2 ( \gap_sum[15] [1] ) , 
    .B1 ( ctmn_14961 ) , .B2 ( \gap_sum[14] [1] ) , .ZN ( ctmn_16676 ) ) ;
INV_X1 phfnr_buf_1718 ( .A ( \u_folded_mac/op_w [0] ) , .ZN ( phfnn_1833 ) ) ;
NOR2_X1 ctmi_19032 ( .A1 ( ctmn_15819 ) , .A2 ( ctmn_15822 ) , 
    .ZN ( ctmn_15823 ) ) ;
NAND4_X1 ctmi_19908 ( .A1 ( ctmn_16678 ) , .A2 ( ctmn_16679 ) , 
    .A3 ( ctmn_16680 ) , .A4 ( ctmn_16681 ) , .ZN ( ctmn_16682 ) ) ;
NAND4_X1 ctmi_19033 ( .A1 ( ctmn_14945 ) , .A2 ( ctmn_15356 ) , 
    .A3 ( ctmn_15371 ) , .A4 ( phfnn_1620 ) , .ZN ( ctmn_15822 ) ) ;
OAI22_X1 ctmi_19034 ( .A1 ( ctmn_15807 ) , .A2 ( ctmn_15829 ) , 
    .B1 ( ctmn_15831 ) , .B2 ( ctmn_15833 ) , .ZN ( ctmn_15834 ) ) ;
AOI22_X1 ctmi_19909 ( .A1 ( HFSNET_21 ) , .A2 ( \gap_sum[1] [1] ) , 
    .B1 ( HFSNET_25 ) , .B2 ( \gap_sum[0] [1] ) , .ZN ( ctmn_16678 ) ) ;
NAND4_X1 ctmi_19035 ( .A1 ( ctmn_15826_CDR1 ) , .A2 ( ctmn_15828_CDR1 ) , 
    .A3 ( ctmn_15314 ) , .A4 ( ctmn_15356 ) , .ZN ( ctmn_15829 ) ) ;
AND4_X1 ctmi_19036 ( .A1 ( N1845 ) , .A2 ( ctmn_15358 ) , .A3 ( ctmn_15361 ) , 
    .A4 ( ctmn_14964 ) , .ZN ( ctmn_15826_CDR1 ) ) ;
INV_X1 HFSINV_1104_1744 ( .A ( ctmn_15357 ) , .ZN ( HFSNET_7 ) ) ;
INV_X1 phfnr_buf_1720 ( .A ( ctmn_1304 ) , .ZN ( phfnn_1835 ) ) ;
OR3_X1 ctmi_19039 ( .A1 ( HFSNET_14 ) , .A2 ( ctmn_15385 ) , 
    .A3 ( ctmn_15830 ) , .ZN ( ctmn_15831 ) ) ;
OAI22_X1 ctmi_19363 ( .A1 ( ctmn_15844 ) , .A2 ( ctmn_16147 ) , 
    .B1 ( ctmn_16148 ) , .B2 ( ctmn_16149 ) , .ZN ( ctmn_16150 ) ) ;
NAND2_X1 ctmi_19040 ( .A1 ( ctmn_15352 ) , .A2 ( ctmn_15701 ) , 
    .ZN ( ctmn_15830 ) ) ;
AOI22_X1 ctmi_19910 ( .A1 ( ctmn_14966 ) , .A2 ( \gap_sum[2] [1] ) , 
    .B1 ( ctmn_14939 ) , .B2 ( \gap_sum[3] [1] ) , .ZN ( ctmn_16679 ) ) ;
NAND3_X1 ctmi_19041 ( .A1 ( phfnn_1762 ) , .A2 ( ctmn_15399 ) , 
    .A3 ( ctmn_15412 ) , .ZN ( ctmn_15833 ) ) ;
AOI21_X1 ctmTdsLR_1_2114 ( .B1 ( \u_folded_mac/add_232/ctmn_16780 ) , 
    .B2 ( \u_folded_mac/N94 ) , .A ( \u_folded_mac/N95 ) , 
    .ZN ( tmp_net1862 ) ) ;
AOI22_X1 ctmi_19472 ( .A1 ( ctmn_15315 ) , .A2 ( \gap_sum[11] [11] ) , 
    .B1 ( \gap_sum[14] [11] ) , .B2 ( ctmn_15319 ) , .ZN ( ctmn_16256_CDR1 ) ) ;
NAND4_X1 ctmi_19279 ( .A1 ( phfnn_1754 ) , .A2 ( ctmn_15791 ) , 
    .A3 ( ctmn_15880 ) , .A4 ( ctmn_16068 ) , .ZN ( ctmn_16069 ) ) ;
NOR3_X1 ctmi_19280 ( .A1 ( ctmn_15717 ) , .A2 ( ctmn_15895 ) , 
    .A3 ( ctmn_16067 ) , .ZN ( ctmn_16068 ) ) ;
NAND2_X1 ctmi_19281 ( .A1 ( ctmn_15347 ) , .A2 ( ctmn_15423 ) , 
    .ZN ( ctmn_16067 ) ) ;
CLKBUF_X1 ZCTSBUF_1876_2774 ( 
    .A ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .Z ( ZCTSNET_5 ) ) ;
INV_X1 phfnr_buf_1722 ( .A ( \DP_OP_397_376_58205_J1/ctmn_16726 ) , 
    .ZN ( phfnn_1837 ) ) ;
OAI211_X1 ctmi_19190 ( .C1 ( ctmn_16016 ) , .C2 ( phfnn_1660 ) , 
    .A ( ctmn_14787 ) , .B ( ctmn_16046 ) , .ZN ( ctmn_16047 ) ) ;
AOI22_X1 ctmi_19191 ( .A1 ( ctmn_15347 ) , .A2 ( ctmn_16003 ) , 
    .B1 ( ctmn_16013 ) , .B2 ( ctmn_16015 ) , .ZN ( ctmn_16016 ) ) ;
OAI221_X1 ctmi_19192 ( .B1 ( ctmn_15982 ) , .B2 ( ctmn_15985 ) , 
    .C1 ( ctmn_15982 ) , .C2 ( ctmn_15993 ) , .A ( ctmn_16002 ) , 
    .ZN ( ctmn_16003 ) ) ;
NAND4_X1 ctmi_19193 ( .A1 ( ctmn_15370 ) , .A2 ( ctmn_15922 ) , 
    .A3 ( ctmn_15394 ) , .A4 ( ctmn_15362 ) , .ZN ( ctmn_15982 ) ) ;
OR4_X1 ctmi_19194 ( .A1 ( phfnn_1693 ) , .A2 ( ctmn_15419 ) , 
    .A3 ( ctmn_15983 ) , .A4 ( ctmn_15984 ) , .ZN ( ctmn_15985 ) ) ;
NAND2_X1 ctmi_19195 ( .A1 ( ctmn_15366 ) , .A2 ( phfnn_1711 ) , 
    .ZN ( ctmn_15983 ) ) ;
NAND4_X1 ctmi_19364 ( .A1 ( ctmn_14939 ) , .A2 ( ctmn_15938 ) , 
    .A3 ( ctmn_15381 ) , .A4 ( ctmn_15701 ) , .ZN ( ctmn_16147 ) ) ;
NOR2_X1 ctmi_19091 ( .A1 ( phfnn_1650 ) , .A2 ( ctmn_15400 ) , 
    .ZN ( ctmn_15877 ) ) ;
AND3_X1 ctmi_19043 ( .A1 ( ctmn_15353 ) , .A2 ( ctmn_15316 ) , 
    .A3 ( ctmn_15455 ) , .ZN ( ctmn_15835 ) ) ;
AND4_X1 ctmi_19044 ( .A1 ( ctmn_15337 ) , .A2 ( ctmn_15855 ) , 
    .A3 ( phfnn_1742 ) , .A4 ( ctmn_15679 ) , .ZN ( ctmn_15856 ) ) ;
AOI22_X1 ctmi_19473 ( .A1 ( \gap_sum[10] [11] ) , .A2 ( ctmn_15339 ) , 
    .B1 ( ctmn_15322 ) , .B2 ( \gap_sum[15] [11] ) , .ZN ( ctmn_16257_CDR1 ) ) ;
NAND4_X1 ctmi_19092 ( .A1 ( ctmn_15879 ) , .A2 ( ctmn_15880 ) , 
    .A3 ( ctmn_15412 ) , .A4 ( ctmn_15418 ) , .ZN ( ctmn_15881 ) ) ;
CLKBUF_X2 ZCTSBUF_2993_2775 ( 
    .A ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .Z ( ZCTSNET_6 ) ) ;
AOI22_X1 ctmi_19474 ( .A1 ( \gap_sum[9] [11] ) , .A2 ( ctmn_15332 ) , 
    .B1 ( \gap_sum[13] [11] ) , .B2 ( phfnn_1618 ) , .ZN ( ctmn_16258_CDR1 ) ) ;
NOR2_X1 ctmi_19094 ( .A1 ( ctmn_15325 ) , .A2 ( ctmn_15409 ) , 
    .ZN ( ctmn_15880 ) ) ;
NAND2_X1 ctmi_19365 ( .A1 ( ctmn_15448 ) , .A2 ( phfnn_1750 ) , 
    .ZN ( ctmn_16148 ) ) ;
AOI22_X1 ctmi_19475 ( .A1 ( ctmn_16286 ) , .A2 ( ctmn_14787 ) , 
    .B1 ( \u_shift_reg/lb2_q[1][0] [5] ) , .B2 ( ctmn_15551 ) , 
    .ZN ( ctmn_16287_CDR1 ) ) ;
OR3_X1 ctmi_19476 ( .A1 ( ctmn_16265_CDR1 ) , .A2 ( ctmn_16270_CDR1 ) , 
    .A3 ( ctmn_16285_CDR1 ) , .ZN ( ctmn_16286 ) ) ;
NAND4_X1 ctmi_19477 ( .A1 ( ctmn_16261_CDR1 ) , .A2 ( ctmn_16262_CDR1 ) , 
    .A3 ( ctmn_16263_CDR1 ) , .A4 ( ctmn_16264_CDR1 ) , 
    .ZN ( ctmn_16265_CDR1 ) ) ;
NAND2_X1 ctmTdsLR_1_2104 ( .A1 ( \DP_OP_397_376_58205_J1/ctmn_16710 ) , 
    .A2 ( \u_folded_mac/op_a [3] ) , .ZN ( tmp_net1856 ) ) ;
NOR2_X1 ctmTdsLR_2_2105 ( .A1 ( \DP_OP_397_376_58205_J1/N_44 ) , 
    .A2 ( tmp_net1856 ) , .ZN ( \DP_OP_397_376_58205_J1/N_53 ) ) ;
NAND4_X1 ctmi_19097 ( .A1 ( ctmn_15800 ) , .A2 ( ctmn_15788 ) , 
    .A3 ( phfnn_1762 ) , .A4 ( ctmn_15889 ) , .ZN ( ctmn_15890 ) ) ;
AOI22_X1 ctmi_19478 ( .A1 ( \u_shift_reg/lb3_q[0][1] [5] ) , 
    .A2 ( phfnn_1701 ) , .B1 ( \u_shift_reg/lb3_q[2][0] [5] ) , 
    .B2 ( ctmn_15341 ) , .ZN ( ctmn_16261_CDR1 ) ) ;
AOI22_X1 ctmi_19479 ( .A1 ( \u_shift_reg/lb3_q[6][0] [5] ) , 
    .A2 ( phfnn_1660 ) , .B1 ( \u_shift_reg/lb3_q[4][0] [5] ) , 
    .B2 ( phfnn_1709 ) , .ZN ( ctmn_16262_CDR1 ) ) ;
NAND2_X1 ctmi_19196 ( .A1 ( ctmn_15395 ) , .A2 ( ctmn_15371 ) , 
    .ZN ( ctmn_15984 ) ) ;
AND4_X1 ctmi_19098 ( .A1 ( ctmn_15394 ) , .A2 ( ctmn_14936 ) , 
    .A3 ( ctmn_15791 ) , .A4 ( ctmn_15888 ) , .ZN ( ctmn_15889 ) ) ;
NAND3_X1 ctmi_19282 ( .A1 ( ctmn_15337 ) , .A2 ( ctmn_15394 ) , 
    .A3 ( ctmn_16072 ) , .ZN ( ctmn_16073 ) ) ;
NAND2_X1 A1730 ( .A1 ( ctmn_15424 ) , .A2 ( ctmn_15665 ) , .ZN ( N1846 ) ) ;
NAND4_X1 ctmi_19100 ( .A1 ( ctmn_14787 ) , .A2 ( ctmn_15919 ) , 
    .A3 ( ctmn_15927 ) , .A4 ( ctmn_15941 ) , .ZN ( ctmn_15942 ) ) ;
OAI33_X1 ctmi_19283 ( .A1 ( ctmn_16070 ) , .A2 ( ctmn_15999 ) , 
    .A3 ( ctmn_16004 ) , .B1 ( ctmn_15817 ) , .B2 ( ctmn_16071 ) , 
    .B3 ( ctmn_15459 ) , .ZN ( ctmn_16072 ) ) ;
AOI22_X1 ctmi_19101 ( .A1 ( ctmn_15904 ) , .A2 ( ctmn_15905 ) , 
    .B1 ( ctmn_15917 ) , .B2 ( ctmn_15918 ) , .ZN ( ctmn_15919 ) ) ;
AOI22_X1 ctmi_19480 ( .A1 ( \u_shift_reg/lb3_q[2][1] [5] ) , 
    .A2 ( ctmn_15357 ) , .B1 ( \u_shift_reg/lb3_q[4][2] [5] ) , 
    .B2 ( phfnn_1710 ) , .ZN ( ctmn_16263_CDR1 ) ) ;
AOI22_X1 ctmi_19481 ( .A1 ( \u_shift_reg/lb3_q[1][4] [5] ) , 
    .A2 ( phfnn_1696 ) , .B1 ( \u_shift_reg/lb3_q[5][4] [5] ) , 
    .B2 ( phfnn_1693 ) , .ZN ( ctmn_16264_CDR1 ) ) ;
NAND4_X1 ctmi_19482 ( .A1 ( ctmn_16266_CDR1 ) , .A2 ( ctmn_16267_CDR1 ) , 
    .A3 ( ctmn_16268_CDR1 ) , .A4 ( ctmn_16269_CDR1 ) , 
    .ZN ( ctmn_16270_CDR1 ) ) ;
OAI22_X1 ctmi_19102 ( .A1 ( ctmn_15892 ) , .A2 ( ctmn_15894 ) , 
    .B1 ( ctmn_15901 ) , .B2 ( ctmn_15903 ) , .ZN ( ctmn_15904 ) ) ;
NAND3_X1 ctmi_19103 ( .A1 ( phfnn_1787 ) , .A2 ( phfnn_1684 ) , 
    .A3 ( ctmn_15391 ) , .ZN ( ctmn_15892 ) ) ;
NAND2_X1 ctmi_19284 ( .A1 ( ctmn_15801 ) , .A2 ( ctmn_15937 ) , 
    .ZN ( ctmn_16070 ) ) ;
NAND4_X1 ctmi_19104 ( .A1 ( N1845 ) , .A2 ( ctmn_15791 ) , 
    .A3 ( ctmn_15893 ) , .A4 ( phfnn_1762 ) , .ZN ( ctmn_15894 ) ) ;
AND4_X1 ctmi_19105 ( .A1 ( ctmn_15362 ) , .A2 ( HFSNET_29 ) , 
    .A3 ( ctmn_15500 ) , .A4 ( phfnn_1744 ) , .ZN ( ctmn_15893 ) ) ;
NAND2_X1 ctmi_19106 ( .A1 ( ctmn_15448 ) , .A2 ( ctmn_15900 ) , 
    .ZN ( ctmn_15901 ) ) ;
OAI22_X1 ctmi_19107 ( .A1 ( ctmn_15895 ) , .A2 ( ctmn_15896 ) , 
    .B1 ( ctmn_15897 ) , .B2 ( ctmn_15899 ) , .ZN ( ctmn_15900 ) ) ;
NAND2_X1 ctmi_19108 ( .A1 ( ctmn_14929 ) , .A2 ( ctmn_15363 ) , 
    .ZN ( ctmn_15895 ) ) ;
AOI22_X1 ctmi_19483 ( .A1 ( \u_shift_reg/lb3_q[3][1] [5] ) , 
    .A2 ( phfnn_1652 ) , .B1 ( \u_shift_reg/lb3_q[2][3] [5] ) , 
    .B2 ( HFSNET_3 ) , .ZN ( ctmn_16266_CDR1 ) ) ;
AOI22_X1 ctmi_19484 ( .A1 ( \u_shift_reg/lb3_q[6][3] [5] ) , 
    .A2 ( phfnn_1663 ) , .B1 ( \u_shift_reg/lb3_q[4][3] [5] ) , 
    .B2 ( phfnn_1708 ) , .ZN ( ctmn_16267_CDR1 ) ) ;
NAND4_X1 ctmi_19109 ( .A1 ( phfnn_1665 ) , .A2 ( ctmn_15320 ) , 
    .A3 ( ctmn_15418 ) , .A4 ( ctmn_15701 ) , .ZN ( ctmn_15896 ) ) ;
NAND4_X1 ctmi_19366 ( .A1 ( ctmn_16113 ) , .A2 ( ctmn_15678 ) , 
    .A3 ( ctmn_16106 ) , .A4 ( phfnn_1657 ) , .ZN ( ctmn_16149 ) ) ;
NAND4_X1 ctmi_19367 ( .A1 ( ctmn_15814 ) , .A2 ( ctmn_16152 ) , 
    .A3 ( ctmn_16153 ) , .A4 ( ctmn_16154 ) , .ZN ( ctmn_16155 ) ) ;
NAND3_X1 ctmi_19110 ( .A1 ( ctmn_15371 ) , .A2 ( ctmn_15423 ) , 
    .A3 ( HFSNET_18 ) , .ZN ( ctmn_15897 ) ) ;
AOI22_X1 ctmi_19485 ( .A1 ( \u_shift_reg/lb3_q[0][0] [5] ) , 
    .A2 ( phfnn_1700 ) , .B1 ( \u_shift_reg/lb3_q[4][1] [5] ) , 
    .B2 ( ctmn_15672 ) , .ZN ( ctmn_16268_CDR1 ) ) ;
NOR2_X1 ctmi_19368 ( .A1 ( ctmn_15595 ) , .A2 ( HFSNET_16 ) , 
    .ZN ( ctmn_16152 ) ) ;
NAND3_X1 ctmi_19111 ( .A1 ( HFSNET_13 ) , .A2 ( ctmn_15314 ) , 
    .A3 ( ctmn_15898 ) , .ZN ( ctmn_15899 ) ) ;
OAI21_X1 ctmi_19112 ( .B1 ( ctmn_15400 ) , .B2 ( ctmn_15315 ) , 
    .A ( \cnt_idx[k][0] ) , .ZN ( ctmn_15898 ) ) ;
NAND4_X1 ctmi_19113 ( .A1 ( phfnn_1743 ) , .A2 ( ctmn_15836 ) , 
    .A3 ( ctmn_15670 ) , .A4 ( ctmn_15902 ) , .ZN ( ctmn_15903 ) ) ;
NAND2_X1 ctmi_19114 ( .A1 ( ctmn_15329 ) , .A2 ( ctmn_14912 ) , 
    .ZN ( ctmn_15902 ) ) ;
OAI21_X1 ctmi_19115 ( .B1 ( phfnn_1618 ) , .B2 ( phfnn_1578 ) , 
    .A ( \cnt_idx[k][2] ) , .ZN ( ctmn_15905 ) ) ;
NAND3_X1 ctmi_19285 ( .A1 ( ctmn_15689 ) , .A2 ( ctmn_15316 ) , 
    .A3 ( phfnn_1707 ) , .ZN ( ctmn_16071 ) ) ;
OAI33_X1 ctmi_19116 ( .A1 ( ctmn_15906 ) , .A2 ( ctmn_15909 ) , 
    .A3 ( phfnn_1776 ) , .B1 ( ctmn_15916 ) , .B2 ( ctmn_15357 ) , 
    .B3 ( ctmn_15481 ) , .ZN ( ctmn_15917 ) ) ;
AOI22_X1 ctmi_19486 ( .A1 ( \u_shift_reg/lb3_q[6][2] [5] ) , 
    .A2 ( phfnn_1661 ) , .B1 ( \u_shift_reg/lb3_q[2][2] [5] ) , 
    .B2 ( ctmn_15459 ) , .ZN ( ctmn_16269_CDR1 ) ) ;
NOR2_X1 ctmi_19369 ( .A1 ( ctmn_15385 ) , .A2 ( ctmn_15481 ) , 
    .ZN ( ctmn_16153 ) ) ;
NAND3_X1 ctmi_19117 ( .A1 ( phfnn_1757 ) , .A2 ( ctmn_15347 ) , 
    .A3 ( phfnn_1684 ) , .ZN ( ctmn_15906 ) ) ;
NAND4_X1 ctmi_19118 ( .A1 ( ctmn_15793 ) , .A2 ( phfnn_1760 ) , 
    .A3 ( ctmn_15411 ) , .A4 ( ctmn_15362 ) , .ZN ( ctmn_15909 ) ) ;
NAND4_X1 ctmi_19487 ( .A1 ( ctmn_16271_CDR1 ) , .A2 ( ctmn_16272_CDR1 ) , 
    .A3 ( ctmn_16278_CDR1 ) , .A4 ( ctmn_16284_CDR1 ) , 
    .ZN ( ctmn_16285_CDR1 ) ) ;
NAND2_X1 ctmi_19119 ( .A1 ( ctmn_15500 ) , .A2 ( phfnn_1657 ) , 
    .ZN ( ctmn_15907 ) ) ;
AND2_X1 A1731 ( .A1 ( ctmn_15434 ) , .A2 ( ctmn_15838 ) , .ZN ( N1847 ) ) ;
AOI22_X1 ctmi_19488 ( .A1 ( \u_shift_reg/lb3_q[3][2] [5] ) , 
    .A2 ( HFSNET_12 ) , .B1 ( \u_shift_reg/lb3_q[1][0] [5] ) , 
    .B2 ( phfnn_1745 ) , .ZN ( ctmn_16271_CDR1 ) ) ;
AOI22_X1 ctmi_19489 ( .A1 ( \u_shift_reg/lb3_q[4][4] [5] ) , 
    .A2 ( ctmn_15389 ) , .B1 ( \u_shift_reg/lb3_q[3][4] [5] ) , 
    .B2 ( phfnn_1650 ) , .ZN ( ctmn_16272_CDR1 ) ) ;
NAND2_X1 ctmi_19121 ( .A1 ( ctmn_15455 ) , .A2 ( ctmn_15915 ) , 
    .ZN ( ctmn_15916 ) ) ;
AOI221_X1 ctmi_19490 ( .B1 ( \u_shift_reg/lb3_q[1][2] [5] ) , 
    .B2 ( HFSNET_16 ) , .C1 ( \u_shift_reg/lb3_q[0][3] [5] ) , 
    .C2 ( ctmn_15475 ) , .A ( ctmn_16277_CDR1 ) , .ZN ( ctmn_16278_CDR1 ) ) ;
NAND4_X1 ctmi_19491 ( .A1 ( ctmn_16273_CDR1 ) , .A2 ( ctmn_16274_CDR1 ) , 
    .A3 ( ctmn_16275_CDR1 ) , .A4 ( ctmn_16276_CDR1 ) , 
    .ZN ( ctmn_16277_CDR1 ) ) ;
NAND3_X1 ctmi_19197 ( .A1 ( ctmn_15986 ) , .A2 ( phfnn_1665 ) , 
    .A3 ( ctmn_15992 ) , .ZN ( ctmn_15993 ) ) ;
OAI33_X1 ctmi_19122 ( .A1 ( ctmn_15907 ) , .A2 ( ctmn_15910 ) , 
    .A3 ( ctmn_15911 ) , .B1 ( ctmn_15912 ) , .B2 ( ctmn_15913 ) , 
    .B3 ( ctmn_15914 ) , .ZN ( ctmn_15915 ) ) ;
NAND3_X1 ctmi_19123 ( .A1 ( ctmn_14941 ) , .A2 ( ctmn_15343 ) , 
    .A3 ( ctmn_15347 ) , .ZN ( ctmn_15910 ) ) ;
OAI211_X1 ctmi_19124 ( .C1 ( \cnt_idx[ic][1] ) , .C2 ( ctmn_14832 ) , 
    .A ( phfnn_1781 ) , .B ( phfnn_1741 ) , .ZN ( ctmn_15911 ) ) ;
NAND2_X1 ctmi_19125 ( .A1 ( ctmn_15314 ) , .A2 ( ctmn_15423 ) , 
    .ZN ( ctmn_15912 ) ) ;
NAND2_X1 ctmi_19126 ( .A1 ( ctmn_14961 ) , .A2 ( ctmn_15158 ) , 
    .ZN ( ctmn_15913 ) ) ;
NAND3_X1 ctmi_19127 ( .A1 ( ctmn_15461 ) , .A2 ( phfnn_1711 ) , 
    .A3 ( ctmn_15381 ) , .ZN ( ctmn_15914 ) ) ;
AND4_X1 ctmi_19128 ( .A1 ( ctmn_15324 ) , .A2 ( ctmn_15451 ) , 
    .A3 ( phfnn_1754 ) , .A4 ( ctmn_15712 ) , .ZN ( ctmn_15918 ) ) ;
AOI22_X1 ctmi_19492 ( .A1 ( \u_shift_reg/lb3_q[7][3] [5] ) , 
    .A2 ( phfnn_1678 ) , .B1 ( \u_shift_reg/lb3_q[7][2] [5] ) , 
    .B2 ( phfnn_1675 ) , .ZN ( ctmn_16273_CDR1 ) ) ;
NAND4_X1 ctmi_19129 ( .A1 ( ctmn_15709 ) , .A2 ( ctmn_15366 ) , 
    .A3 ( phfnn_1671 ) , .A4 ( ctmn_15926 ) , .ZN ( ctmn_15927 ) ) ;
OAI33_X1 ctmi_19130 ( .A1 ( ctmn_15378 ) , .A2 ( ctmn_15830 ) , 
    .A3 ( ctmn_15920 ) , .B1 ( ctmn_15921 ) , .B2 ( ctmn_15923 ) , 
    .B3 ( ctmn_15925 ) , .ZN ( ctmn_15926 ) ) ;
NAND4_X1 ctmi_19131 ( .A1 ( HFSNET_31 ) , .A2 ( ctmn_15791 ) , 
    .A3 ( ctmn_15718 ) , .A4 ( ctmn_15371 ) , .ZN ( ctmn_15920 ) ) ;
AND4_X1 ctmi_19370 ( .A1 ( ctmn_15423 ) , .A2 ( phfnn_1653 ) , 
    .A3 ( ctmn_15371 ) , .A4 ( HFSNET_21 ) , .ZN ( ctmn_16154 ) ) ;
OAI221_X1 ctmi_19371 ( .B1 ( ctmn_16159 ) , .B2 ( ctmn_16167 ) , 
    .C1 ( ctmn_16159 ) , .C2 ( ctmn_15996 ) , .A ( ctmn_15877 ) , 
    .ZN ( ctmn_16168 ) ) ;
OAI221_X1 ctmi_19286 ( .B1 ( ctmn_14908 ) , .B2 ( phfnn_1617 ) , 
    .C1 ( ctmn_14908 ) , .C2 ( ctmn_15415 ) , .A ( ctmn_16086 ) , 
    .ZN ( ctmn_16087 ) ) ;
AOI22_X1 ctmi_19493 ( .A1 ( \u_shift_reg/lb3_q[7][1] [5] ) , 
    .A2 ( phfnn_1674 ) , .B1 ( \u_shift_reg/lb3_q[6][1] [5] ) , 
    .B2 ( phfnn_1659 ) , .ZN ( ctmn_16274_CDR1 ) ) ;
NAND2_X1 ctmi_19132 ( .A1 ( ctmn_15840 ) , .A2 ( phfnn_1762 ) , 
    .ZN ( ctmn_15921 ) ) ;
AOI22_X1 ctmi_19494 ( .A1 ( \u_shift_reg/lb3_q[7][0] [5] ) , 
    .A2 ( phfnn_1677 ) , .B1 ( \u_shift_reg/lb3_q[3][0] [5] ) , 
    .B2 ( phfnn_1651 ) , .ZN ( ctmn_16275_CDR1 ) ) ;
AOI22_X1 ctmi_19495 ( .A1 ( \u_shift_reg/lb3_q[0][2] [5] ) , 
    .A2 ( ctmn_15481 ) , .B1 ( \u_shift_reg/lb3_q[7][4] [5] ) , 
    .B2 ( phfnn_1676 ) , .ZN ( ctmn_16276_CDR1 ) ) ;
NAND3_X1 ctmi_19133 ( .A1 ( ctmn_15491 ) , .A2 ( phfnn_1770 ) , 
    .A3 ( ctmn_15922 ) , .ZN ( ctmn_15923 ) ) ;
NAND2_X1 A1732 ( .A1 ( ctmn_15484 ) , .A2 ( ctmn_15902 ) , .ZN ( N1848 ) ) ;
NAND4_X1 ctmi_19135 ( .A1 ( ctmn_14792 ) , .A2 ( ctmn_15497 ) , 
    .A3 ( ctmn_15924 ) , .A4 ( phfnn_1653 ) , .ZN ( ctmn_15925 ) ) ;
INV_X1 A1733 ( .A ( N1848 ) , .ZN ( N1845 ) ) ;
NAND3_X1 ctmi_19137 ( .A1 ( phfnn_1763 ) , .A2 ( ctmn_15415 ) , 
    .A3 ( ctmn_15940 ) , .ZN ( ctmn_15941 ) ) ;
OAI22_X1 ctmi_19138 ( .A1 ( phfnn_1785 ) , .A2 ( ctmn_15935 ) , 
    .B1 ( ctmn_15874 ) , .B2 ( ctmn_15939 ) , .ZN ( ctmn_15940 ) ) ;
NAND3_X1 ctmi_19139 ( .A1 ( ctmn_15497 ) , .A2 ( ctmn_15928 ) , 
    .A3 ( ctmn_15934 ) , .ZN ( ctmn_15935 ) ) ;
AND4_X1 ctmi_19140 ( .A1 ( ctmn_15337 ) , .A2 ( ctmn_15358 ) , 
    .A3 ( ctmn_15432 ) , .A4 ( ctmn_15363 ) , .ZN ( ctmn_15928 ) ) ;
OAI22_X1 ctmi_19141 ( .A1 ( HFSNET_27 ) , .A2 ( ctmn_15930 ) , 
    .B1 ( ctmn_15933 ) , .B2 ( ctmn_15375 ) , .ZN ( ctmn_15934 ) ) ;
NAND4_X1 ctmi_19142 ( .A1 ( phfnn_1747 ) , .A2 ( phfnn_1741 ) , 
    .A3 ( ctmn_15343 ) , .A4 ( ctmn_15316 ) , .ZN ( ctmn_15930 ) ) ;
AND2_X1 ctmi_18563 ( .A1 ( ctmn_14910 ) , .A2 ( ctmn_15339 ) , 
    .ZN ( ctmn_15357 ) ) ;
NOR3_X1 ctmi_19372 ( .A1 ( ctmn_15816 ) , .A2 ( ctmn_15983 ) , 
    .A3 ( ctmn_16158 ) , .ZN ( ctmn_16159 ) ) ;
NAND4_X1 ctmi_19144 ( .A1 ( ctmn_15931 ) , .A2 ( ctmn_15495 ) , 
    .A3 ( phfnn_1758 ) , .A4 ( ctmn_15395 ) , .ZN ( ctmn_15933 ) ) ;
CLKBUF_X1 HFSBUF_202_1747 ( .A ( ctmn_14952 ) , .Z ( HFSNET_9 ) ) ;
CLKBUF_X1 HFSBUF_209_1751 ( .A ( ctmn_14933 ) , .Z ( HFSNET_13 ) ) ;
NAND4_X1 ctmi_19147 ( .A1 ( N1845 ) , .A2 ( ctmn_15936 ) , 
    .A3 ( ctmn_15937 ) , .A4 ( ctmn_15938 ) , .ZN ( ctmn_15939 ) ) ;
INV_X1 HFSINV_241_1754 ( .A ( ctmn_15362 ) , .ZN ( HFSNET_16 ) ) ;
INV_X1 HFSINV_1732_1756 ( .A ( ctmn_15409 ) , .ZN ( HFSNET_18 ) ) ;
AND2_X1 ctmi_18616 ( .A1 ( ctmn_14910 ) , .A2 ( ctmn_15332 ) , 
    .ZN ( ctmn_15409 ) ) ;
OAI22_X1 ctmi_19287 ( .A1 ( HFSNET_22 ) , .A2 ( ctmn_16076 ) , 
    .B1 ( ctmn_16085 ) , .B2 ( phfnn_1709 ) , .ZN ( ctmn_16086 ) ) ;
OAI211_X1 ctmi_19151 ( .C1 ( ctmn_15746 ) , .C2 ( ctmn_15737 ) , 
    .A ( ctmn_14893 ) , .B ( ctmn_15526 ) , .ZN ( ctmn_15943 ) ) ;
NAND4_X1 ctmi_19152 ( .A1 ( ctmn_15945 ) , .A2 ( ctmn_15956 ) , 
    .A3 ( ctmn_15514 ) , .A4 ( ctmn_15957 ) , .ZN ( ctmn_15958 ) ) ;
CLKBUF_X1 HFSBUF_73_1761 ( .A ( ctmn_14949 ) , .Z ( HFSNET_21 ) ) ;
AOI22_X1 ctmi_19153 ( .A1 ( phfnn_1576 ) , .A2 ( ctmn_15315 ) , 
    .B1 ( ctmn_14802 ) , .B2 ( phfnn_1646 ) , .ZN ( ctmn_15945 ) ) ;
AOI211_X1 ctmi_19154 ( .C1 ( ctmn_15779 ) , .C2 ( phfnn_1612 ) , 
    .A ( ctmn_15951 ) , .B ( ctmn_15955 ) , .ZN ( ctmn_15956 ) ) ;
OAI221_X1 ctmi_19155 ( .B1 ( ctmn_14976 ) , .B2 ( phfnn_1620 ) , 
    .C1 ( ctmn_15245 ) , .C2 ( ctmn_15730 ) , .A ( ctmn_15950 ) , 
    .ZN ( ctmn_15951 ) ) ;
AOI221_X1 ctmi_19156 ( .B1 ( ctmn_15753 ) , .B2 ( ctmn_14789 ) , 
    .C1 ( ctmn_14896 ) , .C2 ( ctmn_15520 ) , .A ( ctmn_15949 ) , 
    .ZN ( ctmn_15950 ) ) ;
NAND4_X1 ctmi_19373 ( .A1 ( ctmn_15342 ) , .A2 ( ctmn_16114 ) , 
    .A3 ( ctmn_15351 ) , .A4 ( phfnn_1658 ) , .ZN ( ctmn_16158 ) ) ;
OAI22_X1 ctmi_19199 ( .A1 ( ctmn_15987 ) , .A2 ( ctmn_15990 ) , 
    .B1 ( ctmn_15991 ) , .B2 ( phfnn_1702 ) , .ZN ( ctmn_15992 ) ) ;
OAI221_X1 ctmi_19157 ( .B1 ( ctmn_15946 ) , .B2 ( ctmn_15634 ) , 
    .C1 ( ctmn_15547 ) , .C2 ( phfnn_1673 ) , .A ( ctmn_15948 ) , 
    .ZN ( ctmn_15949 ) ) ;
NAND2_X1 ctmi_19158 ( .A1 ( ctmn_14894 ) , .A2 ( ctmn_15241 ) , 
    .ZN ( ctmn_15946 ) ) ;
AOI22_X1 ctmi_19159 ( .A1 ( ctmn_15249 ) , .A2 ( ctmn_15642 ) , 
    .B1 ( ctmn_15947 ) , .B2 ( ctmn_15640 ) , .ZN ( ctmn_15948 ) ) ;
CLKBUF_X1 HFSBUF_314_1763 ( .A ( ctmn_14792 ) , .Z ( HFSNET_23 ) ) ;
NAND4_X1 ctmi_19288 ( .A1 ( phfnn_1770 ) , .A2 ( ctmn_16075 ) , 
    .A3 ( ctmn_15337 ) , .A4 ( ctmn_15437 ) , .ZN ( ctmn_16076 ) ) ;
AOI21_X1 ctmTdsLR_1_2106 ( .B1 ( \u_folded_mac/add_232/N_48 ) , 
    .B2 ( \u_folded_mac/N92 ) , .A ( \u_folded_mac/N93 ) , 
    .ZN ( tmp_net1857 ) ) ;
CLKBUF_X1 HFSBUF_71_1765 ( .A ( ctmn_14956 ) , .Z ( HFSNET_25 ) ) ;
NAND4_X1 ctmi_19291 ( .A1 ( phfnn_1751 ) , .A2 ( HFSNET_7 ) , 
    .A3 ( ctmn_15323 ) , .A4 ( ctmn_16084 ) , .ZN ( ctmn_16085 ) ) ;
AOI221_X1 ctmi_19496 ( .B1 ( \u_shift_reg/lb3_q[5][0] [5] ) , 
    .B2 ( ctmn_15382 ) , .C1 ( \u_shift_reg/lb3_q[5][2] [5] ) , 
    .C2 ( phfnn_1732 ) , .A ( ctmn_16283_CDR1 ) , .ZN ( ctmn_16284_CDR1 ) ) ;
INV_X1 HFSINV_404_1767 ( .A ( ctmn_14945 ) , .ZN ( HFSNET_27 ) ) ;
OAI22_X1 ctmi_19293 ( .A1 ( ctmn_15983 ) , .A2 ( ctmn_16078 ) , 
    .B1 ( ctmn_16067 ) , .B2 ( ctmn_16083 ) , .ZN ( ctmn_16084 ) ) ;
NAND4_X1 ctmi_19294 ( .A1 ( ctmn_16017 ) , .A2 ( ctmn_15922 ) , 
    .A3 ( ctmn_15888 ) , .A4 ( ctmn_15337 ) , .ZN ( ctmn_16078 ) ) ;
NAND2_X1 ctmi_19295 ( .A1 ( phfnn_1742 ) , .A2 ( ctmn_16082 ) , 
    .ZN ( ctmn_16083 ) ) ;
OAI22_X1 ctmi_19296 ( .A1 ( ctmn_15477 ) , .A2 ( ctmn_16080 ) , 
    .B1 ( ctmn_15988 ) , .B2 ( ctmn_16081 ) , .ZN ( ctmn_16082 ) ) ;
AOI21_X1 ctmi_19374 ( .B1 ( ctmn_16164 ) , .B2 ( ctmn_16166 ) , 
    .A ( ctmn_15706 ) , .ZN ( ctmn_16167 ) ) ;
NAND4_X1 ctmi_19375 ( .A1 ( ctmn_15323 ) , .A2 ( ctmn_15337 ) , 
    .A3 ( ctmn_15371 ) , .A4 ( ctmn_16163 ) , .ZN ( ctmn_16164 ) ) ;
OAI22_X1 ctmi_19376 ( .A1 ( ctmn_15910 ) , .A2 ( ctmn_16160 ) , 
    .B1 ( ctmn_16161 ) , .B2 ( ctmn_16162 ) , .ZN ( ctmn_16163 ) ) ;
NAND4_X1 ctmi_19377 ( .A1 ( ctmn_15871 ) , .A2 ( phfnn_1748 ) , 
    .A3 ( ctmn_15411 ) , .A4 ( phfnn_1635 ) , .ZN ( ctmn_16160 ) ) ;
NAND2_X1 ctmi_19378 ( .A1 ( ctmn_15500 ) , .A2 ( ctmn_15800 ) , 
    .ZN ( ctmn_16161 ) ) ;
NAND3_X1 ctmi_19379 ( .A1 ( ctmn_14961 ) , .A2 ( ctmn_16107 ) , 
    .A3 ( phfnn_1653 ) , .ZN ( ctmn_16162 ) ) ;
NAND4_X1 ctmi_19380 ( .A1 ( HFSNET_29 ) , .A2 ( ctmn_16165 ) , 
    .A3 ( ctmn_15333 ) , .A4 ( ctmn_15412 ) , .ZN ( ctmn_16166 ) ) ;
AOI211_X1 ctmi_19381 ( .C1 ( ctmn_15563 ) , .C2 ( ctmn_15156 ) , 
    .A ( ctmn_15690 ) , .B ( ctmn_15830 ) , .ZN ( ctmn_16165 ) ) ;
OAI211_X1 ctmi_19382 ( .C1 ( ctmn_14807 ) , .C2 ( ctmn_16170 ) , 
    .A ( phfnn_1661 ) , .B ( ctmn_14805 ) , .ZN ( ctmn_16171 ) ) ;
OAI221_X1 ctmi_19161 ( .B1 ( ctmn_15736 ) , .B2 ( ctmn_15953 ) , 
    .C1 ( phfnn_1680 ) , .C2 ( ctmn_15952 ) , .A ( ctmn_15954 ) , 
    .ZN ( ctmn_15955 ) ) ;
NAND2_X1 ctmi_19162 ( .A1 ( ctmn_15576 ) , .A2 ( phfnn_1689 ) , 
    .ZN ( ctmn_15952 ) ) ;
NOR2_X1 ctmi_19383 ( .A1 ( \cnt_idx[oc][0] ) , .A2 ( phfnn_1596 ) , 
    .ZN ( ctmn_16170 ) ) ;
AOI21_X1 ctmi_19384 ( .B1 ( ctmn_15380 ) , .B2 ( \cnt_idx[ic][3] ) , 
    .A ( ctmn_14761 ) , .ZN ( ctmn_16173 ) ) ;
NAND4_X1 ctmi_19200 ( .A1 ( phfnn_1752 ) , .A2 ( ctmn_15840 ) , 
    .A3 ( ctmn_15423 ) , .A4 ( ctmn_15412 ) , .ZN ( ctmn_15987 ) ) ;
NAND4_X1 ctmi_19497 ( .A1 ( ctmn_16279_CDR1 ) , .A2 ( ctmn_16280_CDR1 ) , 
    .A3 ( ctmn_16281_CDR1 ) , .A4 ( ctmn_16282_CDR1 ) , 
    .ZN ( ctmn_16283_CDR1 ) ) ;
NAND3_X1 ctmi_19201 ( .A1 ( phfnn_1771 ) , .A2 ( ctmn_15158 ) , 
    .A3 ( ctmn_15353 ) , .ZN ( ctmn_15990 ) ) ;
NAND2_X1 ctmi_19202 ( .A1 ( ctmn_14945 ) , .A2 ( ctmn_15432 ) , 
    .ZN ( ctmn_15988 ) ) ;
AOI22_X1 ctmi_19498 ( .A1 ( \u_shift_reg/lb3_q[6][4] [5] ) , 
    .A2 ( phfnn_1662 ) , .B1 ( \u_shift_reg/lb3_q[1][3] [5] ) , 
    .B2 ( phfnn_1694 ) , .ZN ( ctmn_16279_CDR1 ) ) ;
AOI221_X1 ctmi_19385 ( .B1 ( ctmn_15640 ) , .B2 ( ctmn_15608 ) , 
    .C1 ( ctmn_15254 ) , .C2 ( ctmn_15737 ) , .A ( ctmn_16175 ) , 
    .ZN ( ctmn_16176 ) ) ;
CLKBUF_X1 HFSBUF_340_1768 ( .A ( ctmn_14945 ) , .Z ( HFSNET_28 ) ) ;
NAND4_X1 ctmi_19204 ( .A1 ( phfnn_1714 ) , .A2 ( ctmn_15461 ) , 
    .A3 ( ctmn_15497 ) , .A4 ( ctmn_15712 ) , .ZN ( ctmn_15991 ) ) ;
NAND4_X1 ctmi_19205 ( .A1 ( ctmn_15697 ) , .A2 ( ctmn_15840 ) , 
    .A3 ( ctmn_15994 ) , .A4 ( ctmn_16001 ) , .ZN ( ctmn_16002 ) ) ;
NOR2_X1 ctmi_19206 ( .A1 ( ctmn_15453 ) , .A2 ( ctmn_15492 ) , 
    .ZN ( ctmn_15994 ) ) ;
OAI22_X1 ctmi_19207 ( .A1 ( ctmn_15995 ) , .A2 ( ctmn_15997 ) , 
    .B1 ( ctmn_15998 ) , .B2 ( ctmn_16000 ) , .ZN ( ctmn_16001 ) ) ;
OAI22_X1 ctmi_19386 ( .A1 ( ctmn_15267 ) , .A2 ( ctmn_15736 ) , 
    .B1 ( ctmn_15577 ) , .B2 ( phfnn_1689 ) , .ZN ( ctmn_16175 ) ) ;
NAND4_X1 ctmi_19297 ( .A1 ( ctmn_14941 ) , .A2 ( phfnn_1758 ) , 
    .A3 ( ctmn_16079 ) , .A4 ( ctmn_15353 ) , .ZN ( ctmn_16080 ) ) ;
AOI22_X1 ctmi_19499 ( .A1 ( \u_shift_reg/lb3_q[3][3] [5] ) , 
    .A2 ( phfnn_1632 ) , .B1 ( \u_shift_reg/lb3_q[5][3] [5] ) , 
    .B2 ( ctmn_15369 ) , .ZN ( ctmn_16280_CDR1 ) ) ;
NAND2_X1 ctmi_19208 ( .A1 ( ctmn_15791 ) , .A2 ( ctmn_15362 ) , 
    .ZN ( ctmn_15995 ) ) ;
NAND4_X1 ctmi_19209 ( .A1 ( ctmn_14929 ) , .A2 ( phfnn_1747 ) , 
    .A3 ( ctmn_15484 ) , .A4 ( ctmn_15996 ) , .ZN ( ctmn_15997 ) ) ;
NAND2_X1 ctmi_960 ( .A1 ( ctmn_14790 ) , .A2 ( ctmn_14807 ) , 
    .ZN ( ctmn_14924 ) ) ;
NAND2_X1 ctmi_19211 ( .A1 ( ctmn_15659 ) , .A2 ( ctmn_15316 ) , 
    .ZN ( ctmn_15998 ) ) ;
AOI22_X1 ctmi_19500 ( .A1 ( \u_shift_reg/lb3_q[2][4] [5] ) , 
    .A2 ( HFSNET_5 ) , .B1 ( \u_shift_reg/lb3_q[0][4] [5] ) , 
    .B2 ( phfnn_1702 ) , .ZN ( ctmn_16281_CDR1 ) ) ;
AOI21_X1 ctmi_19387 ( .B1 ( phfnn_1621 ) , .B2 ( ctmn_16178 ) , 
    .A ( ctmn_16180_CDR1 ) , .ZN ( ctmn_16181_CDR1 ) ) ;
CLKBUF_X1 HFSBUF_196_1772 ( .A ( ctmn_14939 ) , .Z ( HFSNET_31 ) ) ;
OAI221_X1 ctmi_19388 ( .B1 ( ctmn_15530 ) , .B2 ( phfnn_1606 ) , 
    .C1 ( ctmn_14832 ) , .C2 ( phfnn_1673 ) , .A ( ctmn_16177 ) , 
    .ZN ( ctmn_16178 ) ) ;
NAND2_X1 ctmi_19213 ( .A1 ( HFSNET_13 ) , .A2 ( phfnn_1657 ) , 
    .ZN ( ctmn_15999 ) ) ;
AOI22_X1 ctmi_19501 ( .A1 ( \u_shift_reg/lb3_q[1][1] [5] ) , 
    .A2 ( ctmn_15409 ) , .B1 ( \u_shift_reg/lb3_q[5][1] [5] ) , 
    .B2 ( ctmn_15400 ) , .ZN ( ctmn_16282_CDR1 ) ) ;
NAND4_X1 ctmi_19502 ( .A1 ( ctmn_16289_CDR1 ) , .A2 ( ctmn_16290_CDR1 ) , 
    .A3 ( ctmn_16291 ) , .A4 ( ctmn_16292_CDR1 ) , .ZN ( ctmn_16293_CDR1 ) ) ;
AOI22_X1 ctmi_19503 ( .A1 ( \u_shift_reg/lb2_q[3][2] [5] ) , 
    .A2 ( ctmn_15573 ) , .B1 ( \u_shift_reg/lb2_q[3][3] [5] ) , 
    .B2 ( ctmn_15637 ) , .ZN ( ctmn_16289_CDR1 ) ) ;
AOI22_X1 ctmi_19504 ( .A1 ( \u_shift_reg/lb2_q[2][3] [5] ) , 
    .A2 ( ctmn_15642 ) , .B1 ( \u_shift_reg/lb2_q[1][3] [5] ) , 
    .B2 ( ctmn_15644 ) , .ZN ( ctmn_16290_CDR1 ) ) ;
OAI22_X1 ctmi_19214 ( .A1 ( ctmn_16006 ) , .A2 ( ctmn_15923 ) , 
    .B1 ( ctmn_16012 ) , .B2 ( phfnn_1676 ) , .ZN ( ctmn_16013 ) ) ;
NAND3_X1 ctmi_19215 ( .A1 ( phfnn_1713 ) , .A2 ( ctmn_15931 ) , 
    .A3 ( ctmn_15399 ) , .ZN ( ctmn_16006 ) ) ;
NAND2_X1 ctmi_19216 ( .A1 ( HFSNET_7 ) , .A2 ( ctmn_15437 ) , 
    .ZN ( ctmn_16004 ) ) ;
NOR2_X1 ctmTdsLR_2_2107 ( .A1 ( \u_folded_mac/add_232/ctmn_16780 ) , 
    .A2 ( tmp_net1857 ) , .ZN ( \u_folded_mac/N106 ) ) ;
INV_X1 HFSINV_1021_1776 ( .A ( clkgt_nextstate_net_68 ) , .ZN ( HFSNET_35 ) ) ;
NAND3_X1 ctmi_19299 ( .A1 ( ctmn_15673 ) , .A2 ( ctmn_15448 ) , 
    .A3 ( ctmn_15411 ) , .ZN ( ctmn_16081 ) ) ;
NAND2_X1 ctmi_19218 ( .A1 ( phfnn_1653 ) , .A2 ( ctmn_16011 ) , 
    .ZN ( ctmn_16012 ) ) ;
NAND2_X1 ctmi_19389 ( .A1 ( phfnn_1579 ) , .A2 ( ctmn_15241 ) , 
    .ZN ( ctmn_16177 ) ) ;
OAI22_X1 ctmi_19219 ( .A1 ( ctmn_16007 ) , .A2 ( ctmn_16008 ) , 
    .B1 ( ctmn_16010 ) , .B2 ( phfnn_1632 ) , .ZN ( ctmn_16011 ) ) ;
OAI22_X1 ctmi_19300 ( .A1 ( ctmn_15404 ) , .A2 ( ctmn_16093 ) , 
    .B1 ( ctmn_16024 ) , .B2 ( ctmn_16094 ) , .ZN ( ctmn_16095 ) ) ;
NAND4_X1 ctmi_19220 ( .A1 ( ctmn_15461 ) , .A2 ( phfnn_1740 ) , 
    .A3 ( ctmn_15337 ) , .A4 ( ctmn_15384 ) , .ZN ( ctmn_16007 ) ) ;
NAND2_X1 ctmi_19301 ( .A1 ( phfnn_1770 ) , .A2 ( ctmn_16092 ) , 
    .ZN ( ctmn_16093 ) ) ;
NAND2_X1 ctmi_19221 ( .A1 ( ctmn_14792 ) , .A2 ( ctmn_15804 ) , 
    .ZN ( ctmn_16008 ) ) ;
AOI22_X1 ctmi_19505 ( .A1 ( \u_shift_reg/lb2_q[3][1] [5] ) , 
    .A2 ( ctmn_15553 ) , .B1 ( \u_shift_reg/lb2_q[2][2] [5] ) , 
    .B2 ( ctmn_15753 ) , .ZN ( ctmn_16291 ) ) ;
AOI22_X1 ctmi_19506 ( .A1 ( \u_shift_reg/lb2_q[1][4] [5] ) , 
    .A2 ( phfnn_1746 ) , .B1 ( \u_shift_reg/lb1_q[0] [5] ) , 
    .B2 ( ctmn_15539 ) , .ZN ( ctmn_16292_CDR1 ) ) ;
OAI22_X1 ctmi_19302 ( .A1 ( ctmn_15907 ) , .A2 ( ctmn_16089 ) , 
    .B1 ( ctmn_16090 ) , .B2 ( ctmn_16091 ) , .ZN ( ctmn_16092 ) ) ;
NAND3_X1 ctmi_19390 ( .A1 ( ctmn_15540 ) , .A2 ( ctmn_15560 ) , 
    .A3 ( ctmn_16179 ) , .ZN ( ctmn_16180_CDR1 ) ) ;
NAND3_X1 ctmi_19222 ( .A1 ( ctmn_15484 ) , .A2 ( ctmn_16009 ) , 
    .A3 ( ctmn_15692 ) , .ZN ( ctmn_16010 ) ) ;
NOR2_X1 ctmTdsLR_2_2115 ( .A1 ( \u_folded_mac/add_232/ctmn_16781 ) , 
    .A2 ( tmp_net1862 ) , .ZN ( \u_folded_mac/N108 ) ) ;
AND4_X1 ctmi_19224 ( .A1 ( ctmn_15323 ) , .A2 ( phfnn_1657 ) , 
    .A3 ( ctmn_15362 ) , .A4 ( ctmn_16014 ) , .ZN ( ctmn_16015 ) ) ;
CLKBUF_X1 ZCTSBUF_3391_2776 ( 
    .A ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .Z ( ZCTSNET_7 ) ) ;
NAND4_X1 ctmi_19507 ( .A1 ( ctmn_16294_CDR1 ) , .A2 ( ctmn_16295_CDR1 ) , 
    .A3 ( ctmn_16296_CDR1 ) , .A4 ( ctmn_16297_CDR1 ) , 
    .ZN ( ctmn_16298_CDR1 ) ) ;
NAND4_X1 ctmi_19303 ( .A1 ( HFSNET_21 ) , .A2 ( ctmn_15835 ) , 
    .A3 ( ctmn_15343 ) , .A4 ( ctmn_15482 ) , .ZN ( ctmn_16089 ) ) ;
AOI22_X1 ctmi_19226 ( .A1 ( ctmn_15395 ) , .A2 ( ctmn_16031 ) , 
    .B1 ( ctmn_15888 ) , .B2 ( ctmn_16045 ) , .ZN ( ctmn_16046 ) ) ;
OAI22_X1 ctmi_19227 ( .A1 ( ctmn_15852 ) , .A2 ( ctmn_16023 ) , 
    .B1 ( ctmn_16028_CDR1 ) , .B2 ( ctmn_16030_CDR1 ) , .ZN ( ctmn_16031 ) ) ;
NAND2_X1 ctmi_19228 ( .A1 ( ctmn_15482 ) , .A2 ( ctmn_16022 ) , 
    .ZN ( ctmn_16023 ) ) ;
OAI22_X1 ctmi_19229 ( .A1 ( ctmn_15878 ) , .A2 ( ctmn_16019 ) , 
    .B1 ( ctmn_16020 ) , .B2 ( ctmn_16021 ) , .ZN ( ctmn_16022 ) ) ;
NAND4_X1 ctmi_19230 ( .A1 ( ctmn_16017 ) , .A2 ( ctmn_16018 ) , 
    .A3 ( ctmn_15343 ) , .A4 ( ctmn_15391 ) , .ZN ( ctmn_16019 ) ) ;
NAND3_X1 ctmi_19391 ( .A1 ( ctmn_15753 ) , .A2 ( ctmn_14788 ) , 
    .A3 ( ctmn_15169 ) , .ZN ( ctmn_16179 ) ) ;
AOI22_X1 ctmi_19508 ( .A1 ( \u_shift_reg/lb2_q[0][2] [5] ) , 
    .A2 ( phfnn_1706 ) , .B1 ( \u_shift_reg/lb2_q[0][3] [5] ) , 
    .B2 ( phfnn_1705 ) , .ZN ( ctmn_16294_CDR1 ) ) ;
AOI22_X1 ctmi_19509 ( .A1 ( \u_shift_reg/lb2_q[0][1] [5] ) , 
    .A2 ( phfnn_1704 ) , .B1 ( \u_shift_reg/lb2_q[0][0] [5] ) , 
    .B2 ( phfnn_1703 ) , .ZN ( ctmn_16295_CDR1 ) ) ;
NOR2_X1 ctmi_19231 ( .A1 ( ctmn_15913 ) , .A2 ( ctmn_15409 ) , 
    .ZN ( ctmn_16017 ) ) ;
AOI211_X1 ctmi_19392 ( .C1 ( ctmn_15973 ) , .C2 ( ctmn_15520 ) , 
    .A ( ctmn_16188_CDR1 ) , .B ( ctmn_16191 ) , .ZN ( ctmn_16192_CDR1 ) ) ;
NAND2_X1 ctmi_19304 ( .A1 ( phfnn_1795 ) , .A2 ( ctmn_15840 ) , 
    .ZN ( ctmn_16090 ) ) ;
AND4_X1 ctmi_19232 ( .A1 ( HFSNET_7 ) , .A2 ( ctmn_15333 ) , 
    .A3 ( ctmn_15363 ) , .A4 ( ctmn_15495 ) , .ZN ( ctmn_16018 ) ) ;
NAND3_X1 ctmi_19233 ( .A1 ( phfnn_1757 ) , .A2 ( ctmn_15337 ) , 
    .A3 ( ctmn_15415 ) , .ZN ( ctmn_16020 ) ) ;
CLKBUF_X2 ZCTSBUF_4570_2777 ( 
    .A ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .Z ( ZCTSNET_8 ) ) ;
NAND4_X1 ctmi_19235 ( .A1 ( ctmn_15391 ) , .A2 ( phfnn_1707 ) , 
    .A3 ( ctmn_16027 ) , .A4 ( ctmn_15491 ) , .ZN ( ctmn_16028_CDR1 ) ) ;
OAI22_X1 ctmi_19236 ( .A1 ( ctmn_16024 ) , .A2 ( ctmn_16025 ) , 
    .B1 ( ctmn_16026 ) , .B2 ( phfnn_1709 ) , .ZN ( ctmn_16027 ) ) ;
NAND4_X1 ctmi_19237 ( .A1 ( phfnn_1753 ) , .A2 ( ctmn_15353 ) , 
    .A3 ( ctmn_15316 ) , .A4 ( ctmn_15415 ) , .ZN ( ctmn_16024 ) ) ;
NAND3_X1 ctmi_19238 ( .A1 ( ctmn_14936 ) , .A2 ( ctmn_15356 ) , 
    .A3 ( HFSNET_7 ) , .ZN ( ctmn_16025 ) ) ;
NAND4_X1 ctmi_19239 ( .A1 ( ctmn_15476 ) , .A2 ( ctmn_15841 ) , 
    .A3 ( ctmn_15394 ) , .A4 ( ctmn_15411 ) , .ZN ( ctmn_16026 ) ) ;
NAND4_X1 ctmi_19240 ( .A1 ( phfnn_1757 ) , .A2 ( ctmn_15361 ) , 
    .A3 ( ctmn_15352 ) , .A4 ( ctmn_16029 ) , .ZN ( ctmn_16030_CDR1 ) ) ;
AOI22_X1 ctmi_19510 ( .A1 ( \u_shift_reg/lb2_q[0][4] [5] ) , 
    .A2 ( ctmn_15737 ) , .B1 ( \u_shift_reg/lb2_q[2][1] [5] ) , 
    .B2 ( ctmn_15728 ) , .ZN ( ctmn_16296_CDR1 ) ) ;
AND2_X1 ctmi_19241 ( .A1 ( phfnn_1658 ) , .A2 ( ctmn_15373 ) , 
    .ZN ( ctmn_16029 ) ) ;
AOI22_X1 ctmi_19511 ( .A1 ( \u_shift_reg/lb2_q[2][0] [5] ) , 
    .A2 ( ctmn_15628 ) , .B1 ( \u_shift_reg/lb2_q[3][0] [5] ) , 
    .B2 ( ctmn_15571 ) , .ZN ( ctmn_16297_CDR1 ) ) ;
AOI21_X1 ctmi_19242 ( .B1 ( ctmn_16042 ) , .B2 ( ctmn_16044 ) , 
    .A ( HFSNET_3 ) , .ZN ( ctmn_16045 ) ) ;
NAND4_X1 ctmi_19393 ( .A1 ( ctmn_16187 ) , .A2 ( ctmn_16184 ) , 
    .A3 ( ctmn_16185 ) , .A4 ( ctmn_16182 ) , .ZN ( ctmn_16188_CDR1 ) ) ;
NAND3_X1 ctmi_19243 ( .A1 ( ctmn_15938 ) , .A2 ( ctmn_15455 ) , 
    .A3 ( ctmn_16041 ) , .ZN ( ctmn_16042 ) ) ;
OAI22_X1 ctmi_19244 ( .A1 ( ctmn_16033 ) , .A2 ( ctmn_15983 ) , 
    .B1 ( ctmn_16040 ) , .B2 ( ctmn_15357 ) , .ZN ( ctmn_16041 ) ) ;
NAND4_X1 ctmi_19245 ( .A1 ( phfnn_1770 ) , .A2 ( ctmn_15850 ) , 
    .A3 ( ctmn_15870 ) , .A4 ( ctmn_16032 ) , .ZN ( ctmn_16033 ) ) ;
NOR2_X1 ctmi_19246 ( .A1 ( phfnn_1661 ) , .A2 ( ctmn_15672 ) , 
    .ZN ( ctmn_16032 ) ) ;
NAND2_X1 ctmi_19247 ( .A1 ( ctmn_15482 ) , .A2 ( ctmn_16039 ) , 
    .ZN ( ctmn_16040 ) ) ;
OAI22_X1 ctmi_19248 ( .A1 ( ctmn_15912 ) , .A2 ( ctmn_16034 ) , 
    .B1 ( ctmn_16035 ) , .B2 ( ctmn_16038 ) , .ZN ( ctmn_16039 ) ) ;
NAND4_X1 ctmi_19249 ( .A1 ( HFSNET_31 ) , .A2 ( ctmn_15860 ) , 
    .A3 ( phfnn_1653 ) , .A4 ( ctmn_15905 ) , .ZN ( ctmn_16034 ) ) ;
NAND2_X1 ctmi_19250 ( .A1 ( ctmn_15370 ) , .A2 ( ctmn_15362 ) , 
    .ZN ( ctmn_16035 ) ) ;
NAND4_X1 ctmi_19251 ( .A1 ( ctmn_16036 ) , .A2 ( ctmn_15445 ) , 
    .A3 ( phfnn_1684 ) , .A4 ( ctmn_16037 ) , .ZN ( ctmn_16038 ) ) ;
AND2_X1 ctmi_19252 ( .A1 ( ctmn_15358 ) , .A2 ( ctmn_15361 ) , 
    .ZN ( ctmn_16036 ) ) ;
NAND2_X1 ctmi_19253 ( .A1 ( phfnn_1583 ) , .A2 ( ctmn_15380 ) , 
    .ZN ( ctmn_16037 ) ) ;
NAND4_X1 ctmi_19254 ( .A1 ( ctmn_15500 ) , .A2 ( ctmn_15800 ) , 
    .A3 ( phfnn_1770 ) , .A4 ( phfnn_1778 ) , .ZN ( ctmn_16044 ) ) ;
INV_X1 HFSINV_1125_1784 ( .A ( clkgt_nextstate_net_62 ) , .ZN ( HFSNET_43 ) ) ;
INV_X1 HFSINV_2084_1786 ( .A ( N2265 ) , .ZN ( HFSNET_45 ) ) ;
OAI211_X1 ctmi_19394 ( .C1 ( phfnn_1681 ) , .C2 ( ctmn_15728 ) , 
    .A ( ctmn_14895 ) , .B ( phfnn_1607 ) , .ZN ( ctmn_16182 ) ) ;
NAND4_X1 ctmi_19306 ( .A1 ( HFSNET_25 ) , .A2 ( ctmn_15814 ) , 
    .A3 ( ctmn_15347 ) , .A4 ( ctmn_15701 ) , .ZN ( ctmn_16094 ) ) ;
OAI21_X1 ctmi_19395 ( .B1 ( ctmn_15551 ) , .B2 ( ctmn_16183 ) , 
    .A ( ctmn_15616 ) , .ZN ( ctmn_16184 ) ) ;
AND4_X1 ctmi_19307 ( .A1 ( ctmn_15344 ) , .A2 ( ctmn_15373 ) , 
    .A3 ( phfnn_1744 ) , .A4 ( ctmn_15697 ) , .ZN ( ctmn_16096 ) ) ;
AOI22_X1 ctmi_19308 ( .A1 ( ctmn_15324 ) , .A2 ( ctmn_16102 ) , 
    .B1 ( ctmn_15476 ) , .B2 ( ctmn_16109 ) , .ZN ( ctmn_16110 ) ) ;
AOI21_X1 ctmi_19396 ( .B1 ( phfnn_1635 ) , .B2 ( ctmn_15388 ) , 
    .A ( ctmn_14974 ) , .ZN ( ctmn_16183 ) ) ;
AOI221_X1 ctmi_19309 ( .B1 ( ctmn_16098 ) , .B2 ( ctmn_16101 ) , 
    .C1 ( ctmn_16098 ) , .C2 ( ctmn_15462 ) , .A ( ctmn_15385 ) , 
    .ZN ( ctmn_16102 ) ) ;
NAND4_X1 ctmi_19512 ( .A1 ( ctmn_16299_CDR1 ) , .A2 ( ctmn_16300_CDR1 ) , 
    .A3 ( ctmn_16301_CDR1 ) , .A4 ( ctmn_16302_CDR1 ) , 
    .ZN ( ctmn_16303_CDR1 ) ) ;
NAND4_X1 ctmi_19310 ( .A1 ( ctmn_15442 ) , .A2 ( ctmn_15491 ) , 
    .A3 ( ctmn_15788 ) , .A4 ( ctmn_15893 ) , .ZN ( ctmn_16098 ) ) ;
AOI22_X1 ctmi_19513 ( .A1 ( \u_shift_reg/lb2_q[1][1] [5] ) , 
    .A2 ( ctmn_15640 ) , .B1 ( \u_shift_reg/lb2_q[1][2] [5] ) , 
    .B2 ( ctmn_15520 ) , .ZN ( ctmn_16299_CDR1 ) ) ;
NAND4_X1 ctmi_19311 ( .A1 ( ctmn_15424 ) , .A2 ( ctmn_15860 ) , 
    .A3 ( ctmn_16099 ) , .A4 ( ctmn_16100 ) , .ZN ( ctmn_16101 ) ) ;
CLKBUF_X2 ZCTSBUF_5389_2778 ( 
    .A ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , .Z ( ZCTSNET_9 ) ) ;
CLKBUF_X1 HFSBUF_861_1789 ( .A ( ctmn_14774 ) , .Z ( HFSNET_48 ) ) ;
AOI211_X1 ctmi_19314 ( .C1 ( ctmn_16105 ) , .C2 ( ctmn_16108 ) , 
    .A ( ctmn_15413 ) , .B ( phfnn_1650 ) , .ZN ( ctmn_16109 ) ) ;
NAND4_X1 ctmi_19315 ( .A1 ( ctmn_15679 ) , .A2 ( ctmn_15799 ) , 
    .A3 ( phfnn_1750 ) , .A4 ( phfnn_1784 ) , .ZN ( ctmn_16105 ) ) ;
CLKBUF_X1 HFSBUF_802_1790 ( .A ( ctmn_14774 ) , .Z ( HFSNET_49 ) ) ;
CLKBUF_X1 HFSBUF_232_1791 ( .A ( ctmn_14774 ) , .Z ( HFSNET_50 ) ) ;
NAND4_X1 ctmi_19318 ( .A1 ( phfnn_1795 ) , .A2 ( ctmn_15840 ) , 
    .A3 ( ctmn_16106 ) , .A4 ( ctmn_16107 ) , .ZN ( ctmn_16108 ) ) ;
CLKBUF_X1 HFSBUF_3435_1792 ( .A ( ctmn_15173 ) , .Z ( HFSNET_51 ) ) ;
NOR2_X1 ctmi_19320 ( .A1 ( ctmn_15858 ) , .A2 ( ctmn_15481 ) , 
    .ZN ( ctmn_16107 ) ) ;
NAND3_X1 ctmi_19321 ( .A1 ( phfnn_1792 ) , .A2 ( ctmn_15482 ) , 
    .A3 ( ctmn_16116 ) , .ZN ( ctmn_16117 ) ) ;
AOI22_X1 ctmi_19514 ( .A1 ( \u_shift_reg/lb1_q[4] [5] ) , .A2 ( phfnn_1644 ) , 
    .B1 ( \u_shift_reg/lb1_q[3] [5] ) , .B2 ( phfnn_1645 ) , 
    .ZN ( ctmn_16300_CDR1 ) ) ;
OAI21_X1 ctmi_19397 ( .B1 ( ctmn_14947 ) , .B2 ( ctmn_15616 ) , 
    .A ( ctmn_15573 ) , .ZN ( ctmn_16185 ) ) ;
OAI22_X1 ctmi_19322 ( .A1 ( ctmn_15492 ) , .A2 ( ctmn_16112 ) , 
    .B1 ( ctmn_15906 ) , .B2 ( ctmn_16115 ) , .ZN ( ctmn_16116 ) ) ;
NAND4_X1 ctmi_19323 ( .A1 ( ctmn_16111 ) , .A2 ( ctmn_15936 ) , 
    .A3 ( ctmn_15411 ) , .A4 ( phfnn_1635 ) , .ZN ( ctmn_16112 ) ) ;
CLKBUF_X1 HFSBUF_3670_1793 ( .A ( HFSNET_55 ) , .Z ( HFSNET_52 ) ) ;
NAND4_X1 ctmi_19325 ( .A1 ( ctmn_16113 ) , .A2 ( ctmn_16114 ) , 
    .A3 ( HFSNET_7 ) , .A4 ( ctmn_15333 ) , .ZN ( ctmn_16115 ) ) ;
NAND2_X1 ctmi_19398 ( .A1 ( ctmn_15546 ) , .A2 ( ctmn_16186 ) , 
    .ZN ( ctmn_16187 ) ) ;
CLKBUF_X1 HFSBUF_3793_1794 ( .A ( HFSNET_55 ) , .Z ( HFSNET_53 ) ) ;
AOI22_X1 ctmi_19515 ( .A1 ( \u_shift_reg/lb1_q[1] [5] ) , .A2 ( phfnn_1646 ) , 
    .B1 ( \u_shift_reg/lb1_q[2] [5] ) , .B2 ( ctmn_15606 ) , 
    .ZN ( ctmn_16301_CDR1 ) ) ;
CLKBUF_X1 HFSBUF_4125_1795 ( .A ( HFSNET_55 ) , .Z ( HFSNET_54 ) ) ;
OAI221_X1 ctmi_19328 ( .B1 ( ctmn_16120 ) , .B2 ( phfnn_1689 ) , 
    .C1 ( ctmn_16120 ) , .C2 ( ctmn_16121 ) , .A ( ctmn_15744 ) , 
    .ZN ( ctmn_16122 ) ) ;
OAI221_X1 ctmi_19329 ( .B1 ( phfnn_1712 ) , .B2 ( phfnn_1673 ) , 
    .C1 ( \cnt_idx[oc][2] ) , .C2 ( ctmn_16119 ) , .A ( phfnn_1679 ) , 
    .ZN ( ctmn_16120 ) ) ;
AOI21_X1 ctmi_19330 ( .B1 ( ctmn_14788 ) , .B2 ( ctmn_15970 ) , 
    .A ( ctmn_15520 ) , .ZN ( ctmn_16119 ) ) ;
NAND2_X1 ctmi_19331 ( .A1 ( phfnn_1682 ) , .A2 ( ctmn_15730 ) , 
    .ZN ( ctmn_16121 ) ) ;
OAI221_X1 ctmi_19399 ( .B1 ( ctmn_15747 ) , .B2 ( phfnn_1606 ) , 
    .C1 ( phfnn_1584 ) , .C2 ( ctmn_15569 ) , .A ( ctmn_15535 ) , 
    .ZN ( ctmn_16186 ) ) ;
OAI221_X1 ctmi_19400 ( .B1 ( ctmn_15953 ) , .B2 ( phfnn_1679 ) , 
    .C1 ( phfnn_1683 ) , .C2 ( phfnn_1772 ) , .A ( ctmn_16190 ) , 
    .ZN ( ctmn_16191 ) ) ;
CLKBUF_X1 HFSBUF_4226_1796 ( .A ( HFSNET_59 ) , .Z ( HFSNET_55 ) ) ;
NAND3_X1 ctmi_19402 ( .A1 ( ctmn_15637 ) , .A2 ( ctmn_14894 ) , 
    .A3 ( phfnn_1604 ) , .ZN ( ctmn_16190 ) ) ;
AOI22_X1 ctmi_19516 ( .A1 ( \u_shift_reg/lb2_q[3][4] [5] ) , 
    .A2 ( phfnn_1681 ) , .B1 ( \u_shift_reg/lb2_q[2][4] [5] ) , 
    .B2 ( phfnn_1715 ) , .ZN ( ctmn_16302_CDR1 ) ) ;
OR4_X1 ctmi_19517 ( .A1 ( ctmn_16341_CDR1 ) , .A2 ( ctmn_16346_CDR1 ) , 
    .A3 ( ctmn_16351_CDR1 ) , .A4 ( ctmn_16356_CDR1 ) , 
    .ZN ( \u_folded_mac/op_a [4] ) ) ;
OAI221_X1 ctmi_19518 ( .B1 ( ctmn_16308 ) , .B2 ( ctmn_14846 ) , 
    .C1 ( ctmn_15565 ) , .C2 ( ctmn_16313 ) , .A ( ctmn_16340_CDR1 ) , 
    .ZN ( ctmn_16341_CDR1 ) ) ;
AOI221_X1 ctmi_19519 ( .B1 ( ctmn_15322 ) , .B2 ( \gap_sum[7] [10] ) , 
    .C1 ( ctmn_15315 ) , .C2 ( \gap_sum[3] [10] ) , .A ( ctmn_16307_CDR1 ) , 
    .ZN ( ctmn_16308 ) ) ;
NAND3_X1 ctmi_19520 ( .A1 ( ctmn_16304_CDR1 ) , .A2 ( ctmn_16305_CDR1 ) , 
    .A3 ( ctmn_16306_CDR1 ) , .ZN ( ctmn_16307_CDR1 ) ) ;
AOI22_X1 ctmi_19521 ( .A1 ( \gap_sum[4] [10] ) , .A2 ( ctmn_15329 ) , 
    .B1 ( \gap_sum[5] [10] ) , .B2 ( phfnn_1618 ) , .ZN ( ctmn_16304_CDR1 ) ) ;
AOI22_X1 ctmi_19522 ( .A1 ( \gap_sum[2] [10] ) , .A2 ( ctmn_15339 ) , 
    .B1 ( \gap_sum[1] [10] ) , .B2 ( ctmn_15332 ) , .ZN ( ctmn_16305_CDR1 ) ) ;
AOI22_X1 ctmi_19523 ( .A1 ( \gap_sum[0] [10] ) , .A2 ( phfnn_1619 ) , 
    .B1 ( \gap_sum[6] [10] ) , .B2 ( ctmn_15319 ) , .ZN ( ctmn_16306_CDR1 ) ) ;
AOI221_X1 ctmi_19524 ( .B1 ( \gap_sum[12] [10] ) , .B2 ( ctmn_15329 ) , 
    .C1 ( \gap_sum[8] [10] ) , .C2 ( phfnn_1619 ) , .A ( ctmn_16312 ) , 
    .ZN ( ctmn_16313 ) ) ;
NAND3_X1 ctmi_19525 ( .A1 ( ctmn_16309_CDR1 ) , .A2 ( ctmn_16310_CDR1 ) , 
    .A3 ( ctmn_16311_CDR1 ) , .ZN ( ctmn_16312 ) ) ;
AOI22_X1 ctmi_19526 ( .A1 ( \gap_sum[10] [10] ) , .A2 ( ctmn_15339 ) , 
    .B1 ( ctmn_15322 ) , .B2 ( \gap_sum[15] [10] ) , .ZN ( ctmn_16309_CDR1 ) ) ;
AOI22_X1 ctmi_19527 ( .A1 ( ctmn_15315 ) , .A2 ( \gap_sum[11] [10] ) , 
    .B1 ( \gap_sum[14] [10] ) , .B2 ( ctmn_15319 ) , .ZN ( ctmn_16310_CDR1 ) ) ;
AOI22_X1 ctmi_19528 ( .A1 ( \gap_sum[13] [10] ) , .A2 ( phfnn_1618 ) , 
    .B1 ( \gap_sum[9] [10] ) , .B2 ( ctmn_15332 ) , .ZN ( ctmn_16311_CDR1 ) ) ;
AOI22_X1 ctmi_19529 ( .A1 ( ctmn_16339 ) , .A2 ( ctmn_14787 ) , 
    .B1 ( \u_shift_reg/lb2_q[0][0] [4] ) , .B2 ( phfnn_1703 ) , 
    .ZN ( ctmn_16340_CDR1 ) ) ;
OR3_X1 ctmi_19530 ( .A1 ( ctmn_16318_CDR1 ) , .A2 ( ctmn_16323_CDR1 ) , 
    .A3 ( ctmn_16338_CDR1 ) , .ZN ( ctmn_16339 ) ) ;
NAND4_X1 ctmi_19531 ( .A1 ( ctmn_16314_CDR1 ) , .A2 ( ctmn_16315_CDR1 ) , 
    .A3 ( ctmn_16316_CDR1 ) , .A4 ( ctmn_16317_CDR1 ) , 
    .ZN ( ctmn_16318_CDR1 ) ) ;
AOI22_X1 ctmi_19532 ( .A1 ( \u_shift_reg/lb3_q[7][0] [4] ) , 
    .A2 ( phfnn_1677 ) , .B1 ( \u_shift_reg/lb3_q[0][2] [4] ) , 
    .B2 ( ctmn_15481 ) , .ZN ( ctmn_16314_CDR1 ) ) ;
AOI22_X1 ctmi_19533 ( .A1 ( \u_shift_reg/lb3_q[6][0] [4] ) , 
    .A2 ( phfnn_1660 ) , .B1 ( \u_shift_reg/lb3_q[4][0] [4] ) , 
    .B2 ( phfnn_1709 ) , .ZN ( ctmn_16315_CDR1 ) ) ;
AOI22_X1 ctmi_19534 ( .A1 ( \u_shift_reg/lb3_q[4][3] [4] ) , 
    .A2 ( phfnn_1708 ) , .B1 ( \u_shift_reg/lb3_q[1][2] [4] ) , 
    .B2 ( HFSNET_16 ) , .ZN ( ctmn_16316_CDR1 ) ) ;
AOI22_X1 ctmi_19535 ( .A1 ( \u_shift_reg/lb3_q[5][4] [4] ) , 
    .A2 ( phfnn_1693 ) , .B1 ( \u_shift_reg/lb3_q[1][4] [4] ) , 
    .B2 ( phfnn_1696 ) , .ZN ( ctmn_16317_CDR1 ) ) ;
NAND4_X1 ctmi_19536 ( .A1 ( ctmn_16319_CDR1 ) , .A2 ( ctmn_16320_CDR1 ) , 
    .A3 ( ctmn_16321_CDR1 ) , .A4 ( ctmn_16322_CDR1 ) , 
    .ZN ( ctmn_16323_CDR1 ) ) ;
AOI22_X1 ctmi_19537 ( .A1 ( \u_shift_reg/lb3_q[4][2] [4] ) , 
    .A2 ( phfnn_1710 ) , .B1 ( \u_shift_reg/lb3_q[0][3] [4] ) , 
    .B2 ( ctmn_15475 ) , .ZN ( ctmn_16319_CDR1 ) ) ;
AOI22_X1 ctmi_19538 ( .A1 ( \u_shift_reg/lb3_q[3][1] [4] ) , 
    .A2 ( phfnn_1652 ) , .B1 ( \u_shift_reg/lb3_q[2][1] [4] ) , 
    .B2 ( ctmn_15357 ) , .ZN ( ctmn_16320_CDR1 ) ) ;
AOI22_X1 ctmi_19539 ( .A1 ( \u_shift_reg/lb3_q[6][1] [4] ) , 
    .A2 ( phfnn_1659 ) , .B1 ( \u_shift_reg/lb3_q[7][2] [4] ) , 
    .B2 ( phfnn_1675 ) , .ZN ( ctmn_16321_CDR1 ) ) ;
AOI22_X1 ctmi_19540 ( .A1 ( \u_shift_reg/lb3_q[2][0] [4] ) , 
    .A2 ( ctmn_15341 ) , .B1 ( \u_shift_reg/lb3_q[6][2] [4] ) , 
    .B2 ( phfnn_1661 ) , .ZN ( ctmn_16322_CDR1 ) ) ;
NAND4_X1 ctmi_19541 ( .A1 ( ctmn_16324_CDR1 ) , .A2 ( ctmn_16325_CDR1 ) , 
    .A3 ( ctmn_16331_CDR1 ) , .A4 ( ctmn_16337_CDR1 ) , 
    .ZN ( ctmn_16338_CDR1 ) ) ;
AOI22_X1 ctmi_19542 ( .A1 ( \u_shift_reg/lb3_q[6][4] [4] ) , 
    .A2 ( phfnn_1662 ) , .B1 ( \u_shift_reg/lb3_q[2][4] [4] ) , 
    .B2 ( HFSNET_5 ) , .ZN ( ctmn_16324_CDR1 ) ) ;
AOI22_X1 ctmi_19543 ( .A1 ( \u_shift_reg/lb3_q[5][1] [4] ) , 
    .A2 ( ctmn_15400 ) , .B1 ( \u_shift_reg/lb3_q[3][4] [4] ) , 
    .B2 ( phfnn_1650 ) , .ZN ( ctmn_16325_CDR1 ) ) ;
AOI221_X1 ctmi_19544 ( .B1 ( \u_shift_reg/lb3_q[2][3] [4] ) , 
    .B2 ( HFSNET_3 ) , .C1 ( \u_shift_reg/lb3_q[2][2] [4] ) , 
    .C2 ( ctmn_15459 ) , .A ( ctmn_16330_CDR1 ) , .ZN ( ctmn_16331_CDR1 ) ) ;
NAND4_X1 ctmi_19545 ( .A1 ( ctmn_16326_CDR1 ) , .A2 ( ctmn_16327_CDR1 ) , 
    .A3 ( ctmn_16328 ) , .A4 ( ctmn_16329_CDR1 ) , .ZN ( ctmn_16330_CDR1 ) ) ;
AOI22_X1 ctmi_19546 ( .A1 ( \u_shift_reg/lb3_q[0][0] [4] ) , 
    .A2 ( phfnn_1700 ) , .B1 ( \u_shift_reg/lb3_q[7][3] [4] ) , 
    .B2 ( phfnn_1678 ) , .ZN ( ctmn_16326_CDR1 ) ) ;
AOI22_X1 ctmi_19547 ( .A1 ( \u_shift_reg/lb3_q[7][1] [4] ) , 
    .A2 ( phfnn_1674 ) , .B1 ( \u_shift_reg/lb3_q[0][1] [4] ) , 
    .B2 ( phfnn_1701 ) , .ZN ( ctmn_16327_CDR1 ) ) ;
AOI22_X1 ctmi_19548 ( .A1 ( \u_shift_reg/lb3_q[7][4] [4] ) , 
    .A2 ( phfnn_1676 ) , .B1 ( \u_shift_reg/lb3_q[6][3] [4] ) , 
    .B2 ( phfnn_1663 ) , .ZN ( ctmn_16328 ) ) ;
AOI22_X1 ctmi_19549 ( .A1 ( \u_shift_reg/lb3_q[4][1] [4] ) , 
    .A2 ( ctmn_15672 ) , .B1 ( \u_shift_reg/lb3_q[3][0] [4] ) , 
    .B2 ( phfnn_1651 ) , .ZN ( ctmn_16329_CDR1 ) ) ;
AOI221_X1 ctmi_19550 ( .B1 ( \u_shift_reg/lb3_q[5][0] [4] ) , 
    .B2 ( ctmn_15382 ) , .C1 ( \u_shift_reg/lb3_q[1][0] [4] ) , 
    .C2 ( phfnn_1745 ) , .A ( ctmn_16336_CDR1 ) , .ZN ( ctmn_16337_CDR1 ) ) ;
NAND4_X1 ctmi_19551 ( .A1 ( ctmn_16332_CDR1 ) , .A2 ( ctmn_16333_CDR1 ) , 
    .A3 ( ctmn_16334 ) , .A4 ( ctmn_16335_CDR1 ) , .ZN ( ctmn_16336_CDR1 ) ) ;
AOI22_X1 ctmi_19552 ( .A1 ( \u_shift_reg/lb3_q[3][2] [4] ) , 
    .A2 ( HFSNET_12 ) , .B1 ( \u_shift_reg/lb3_q[5][2] [4] ) , 
    .B2 ( phfnn_1732 ) , .ZN ( ctmn_16332_CDR1 ) ) ;
AOI22_X1 ctmi_19553 ( .A1 ( \u_shift_reg/lb3_q[1][1] [4] ) , 
    .A2 ( ctmn_15409 ) , .B1 ( \u_shift_reg/lb3_q[1][3] [4] ) , 
    .B2 ( phfnn_1694 ) , .ZN ( ctmn_16333_CDR1 ) ) ;
AOI22_X1 ctmi_19554 ( .A1 ( \u_shift_reg/lb3_q[4][4] [4] ) , 
    .A2 ( ctmn_15389 ) , .B1 ( \u_shift_reg/lb3_q[0][4] [4] ) , 
    .B2 ( phfnn_1702 ) , .ZN ( ctmn_16334 ) ) ;
AOI22_X1 ctmi_19555 ( .A1 ( \u_shift_reg/lb3_q[3][3] [4] ) , 
    .A2 ( phfnn_1632 ) , .B1 ( \u_shift_reg/lb3_q[5][3] [4] ) , 
    .B2 ( ctmn_15369 ) , .ZN ( ctmn_16335_CDR1 ) ) ;
NAND4_X1 ctmi_19556 ( .A1 ( ctmn_16342_CDR1 ) , .A2 ( ctmn_16343_CDR1 ) , 
    .A3 ( ctmn_16344_CDR1 ) , .A4 ( ctmn_16345_CDR1 ) , 
    .ZN ( ctmn_16346_CDR1 ) ) ;
AOI22_X1 ctmi_19557 ( .A1 ( \u_shift_reg/lb1_q[0] [4] ) , .A2 ( ctmn_15539 ) , 
    .B1 ( \u_shift_reg/lb2_q[3][4] [4] ) , .B2 ( phfnn_1681 ) , 
    .ZN ( ctmn_16342_CDR1 ) ) ;
AOI22_X1 ctmi_19558 ( .A1 ( \u_shift_reg/lb2_q[2][4] [4] ) , 
    .A2 ( phfnn_1715 ) , .B1 ( \u_shift_reg/lb2_q[1][4] [4] ) , 
    .B2 ( phfnn_1746 ) , .ZN ( ctmn_16343_CDR1 ) ) ;
AOI22_X1 ctmi_19559 ( .A1 ( \u_shift_reg/lb2_q[3][1] [4] ) , 
    .A2 ( ctmn_15553 ) , .B1 ( \u_shift_reg/lb2_q[2][2] [4] ) , 
    .B2 ( ctmn_15753 ) , .ZN ( ctmn_16344_CDR1 ) ) ;
AOI22_X1 ctmi_19560 ( .A1 ( \u_shift_reg/lb2_q[2][3] [4] ) , 
    .A2 ( ctmn_15642 ) , .B1 ( \u_shift_reg/lb2_q[1][0] [4] ) , 
    .B2 ( ctmn_15551 ) , .ZN ( ctmn_16345_CDR1 ) ) ;
NAND4_X1 ctmi_19561 ( .A1 ( ctmn_16347_CDR1 ) , .A2 ( ctmn_16348_CDR1 ) , 
    .A3 ( ctmn_16349_CDR1 ) , .A4 ( ctmn_16350_CDR1 ) , 
    .ZN ( ctmn_16351_CDR1 ) ) ;
AOI22_X1 ctmi_19562 ( .A1 ( \u_shift_reg/lb2_q[0][3] [4] ) , 
    .A2 ( phfnn_1705 ) , .B1 ( \u_shift_reg/lb2_q[2][0] [4] ) , 
    .B2 ( ctmn_15628 ) , .ZN ( ctmn_16347_CDR1 ) ) ;
AOI22_X1 ctmi_19563 ( .A1 ( \u_shift_reg/lb2_q[0][1] [4] ) , 
    .A2 ( phfnn_1704 ) , .B1 ( \u_shift_reg/lb2_q[0][2] [4] ) , 
    .B2 ( phfnn_1706 ) , .ZN ( ctmn_16348_CDR1 ) ) ;
AOI22_X1 ctmi_19564 ( .A1 ( \u_shift_reg/lb2_q[0][4] [4] ) , 
    .A2 ( ctmn_15737 ) , .B1 ( \u_shift_reg/lb2_q[2][1] [4] ) , 
    .B2 ( ctmn_15728 ) , .ZN ( ctmn_16349_CDR1 ) ) ;
AOI22_X1 ctmi_19565 ( .A1 ( \u_shift_reg/lb2_q[3][0] [4] ) , 
    .A2 ( ctmn_15571 ) , .B1 ( \u_shift_reg/lb2_q[1][2] [4] ) , 
    .B2 ( ctmn_15520 ) , .ZN ( ctmn_16350_CDR1 ) ) ;
NAND4_X1 ctmi_19566 ( .A1 ( ctmn_16352_CDR1 ) , .A2 ( ctmn_16353_CDR1 ) , 
    .A3 ( ctmn_16354_CDR1 ) , .A4 ( ctmn_16355_CDR1 ) , 
    .ZN ( ctmn_16356_CDR1 ) ) ;
AOI22_X1 ctmi_19567 ( .A1 ( \u_shift_reg/lb2_q[1][1] [4] ) , 
    .A2 ( ctmn_15640 ) , .B1 ( \u_shift_reg/lb2_q[3][2] [4] ) , 
    .B2 ( ctmn_15573 ) , .ZN ( ctmn_16352_CDR1 ) ) ;
AOI22_X1 ctmi_19568 ( .A1 ( \u_shift_reg/lb1_q[2] [4] ) , .A2 ( ctmn_15606 ) , 
    .B1 ( \u_shift_reg/lb1_q[3] [4] ) , .B2 ( phfnn_1645 ) , 
    .ZN ( ctmn_16353_CDR1 ) ) ;
AOI22_X1 ctmi_19569 ( .A1 ( \u_shift_reg/lb1_q[1] [4] ) , .A2 ( phfnn_1646 ) , 
    .B1 ( \u_shift_reg/lb1_q[4] [4] ) , .B2 ( phfnn_1644 ) , 
    .ZN ( ctmn_16354_CDR1 ) ) ;
AOI22_X1 ctmi_19570 ( .A1 ( \u_shift_reg/lb2_q[1][3] [4] ) , 
    .A2 ( ctmn_15644 ) , .B1 ( \u_shift_reg/lb2_q[3][3] [4] ) , 
    .B2 ( ctmn_15637 ) , .ZN ( ctmn_16355_CDR1 ) ) ;
OR4_X1 ctmi_19571 ( .A1 ( ctmn_16395 ) , .A2 ( ctmn_16400_CDR1 ) , 
    .A3 ( ctmn_16405_CDR1 ) , .A4 ( ctmn_16410_CDR1 ) , 
    .ZN ( \u_folded_mac/op_a [3] ) ) ;
OAI221_X1 ctmi_19572 ( .B1 ( ctmn_15558 ) , .B2 ( ctmn_16357 ) , 
    .C1 ( phfnn_1589 ) , .C2 ( ctmn_16383 ) , .A ( ctmn_16394 ) , 
    .ZN ( ctmn_16395 ) ) ;
CLKBUF_X2 ZCTSBUF_495_2779 ( .A ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , 
    .Z ( ZCTSNET_10 ) ) ;
NOR3_X1 ctmi_19574 ( .A1 ( ctmn_16362_CDR1 ) , .A2 ( ctmn_16367_CDR1 ) , 
    .A3 ( ctmn_16382_CDR1 ) , .ZN ( ctmn_16383 ) ) ;
NAND4_X1 ctmi_19575 ( .A1 ( ctmn_16358_CDR1 ) , .A2 ( ctmn_16359_CDR1 ) , 
    .A3 ( ctmn_16360_CDR1 ) , .A4 ( ctmn_16361 ) , .ZN ( ctmn_16362_CDR1 ) ) ;
AOI22_X1 ctmi_19576 ( .A1 ( \u_shift_reg/lb3_q[6][3] [3] ) , 
    .A2 ( phfnn_1663 ) , .B1 ( \u_shift_reg/lb3_q[3][1] [3] ) , 
    .B2 ( phfnn_1652 ) , .ZN ( ctmn_16358_CDR1 ) ) ;
AOI22_X1 ctmi_19577 ( .A1 ( \u_shift_reg/lb3_q[6][0] [3] ) , 
    .A2 ( phfnn_1660 ) , .B1 ( \u_shift_reg/lb3_q[4][0] [3] ) , 
    .B2 ( phfnn_1709 ) , .ZN ( ctmn_16359_CDR1 ) ) ;
AOI22_X1 ctmi_19578 ( .A1 ( \u_shift_reg/lb3_q[2][1] [3] ) , 
    .A2 ( ctmn_15357 ) , .B1 ( \u_shift_reg/lb3_q[4][3] [3] ) , 
    .B2 ( phfnn_1708 ) , .ZN ( ctmn_16360_CDR1 ) ) ;
AOI22_X1 ctmi_19579 ( .A1 ( \u_shift_reg/lb3_q[1][4] [3] ) , 
    .A2 ( phfnn_1696 ) , .B1 ( \u_shift_reg/lb3_q[5][4] [3] ) , 
    .B2 ( phfnn_1693 ) , .ZN ( ctmn_16361 ) ) ;
NAND4_X1 ctmi_19580 ( .A1 ( ctmn_16363_CDR1 ) , .A2 ( ctmn_16364_CDR1 ) , 
    .A3 ( ctmn_16365_CDR1 ) , .A4 ( ctmn_16366_CDR1 ) , 
    .ZN ( ctmn_16367_CDR1 ) ) ;
AOI22_X1 ctmi_19581 ( .A1 ( \u_shift_reg/lb3_q[2][2] [3] ) , 
    .A2 ( ctmn_15459 ) , .B1 ( \u_shift_reg/lb3_q[1][2] [3] ) , 
    .B2 ( HFSNET_16 ) , .ZN ( ctmn_16363_CDR1 ) ) ;
AOI22_X1 ctmi_19582 ( .A1 ( \u_shift_reg/lb3_q[2][0] [3] ) , 
    .A2 ( ctmn_15341 ) , .B1 ( \u_shift_reg/lb3_q[4][1] [3] ) , 
    .B2 ( ctmn_15672 ) , .ZN ( ctmn_16364_CDR1 ) ) ;
AOI22_X1 ctmi_19583 ( .A1 ( \u_shift_reg/lb3_q[6][1] [3] ) , 
    .A2 ( phfnn_1659 ) , .B1 ( \u_shift_reg/lb3_q[7][2] [3] ) , 
    .B2 ( phfnn_1675 ) , .ZN ( ctmn_16365_CDR1 ) ) ;
AOI22_X1 ctmi_19584 ( .A1 ( \u_shift_reg/lb3_q[6][2] [3] ) , 
    .A2 ( phfnn_1661 ) , .B1 ( \u_shift_reg/lb3_q[4][2] [3] ) , 
    .B2 ( phfnn_1710 ) , .ZN ( ctmn_16366_CDR1 ) ) ;
NAND4_X1 ctmi_19585 ( .A1 ( ctmn_16368_CDR1 ) , .A2 ( ctmn_16369_CDR1 ) , 
    .A3 ( ctmn_16375_CDR1 ) , .A4 ( ctmn_16381_CDR1 ) , 
    .ZN ( ctmn_16382_CDR1 ) ) ;
AOI22_X1 ctmi_19586 ( .A1 ( \u_shift_reg/lb3_q[2][4] [3] ) , 
    .A2 ( HFSNET_5 ) , .B1 ( \u_shift_reg/lb3_q[5][2] [3] ) , 
    .B2 ( phfnn_1732 ) , .ZN ( ctmn_16368_CDR1 ) ) ;
AOI22_X1 ctmi_19587 ( .A1 ( \u_shift_reg/lb3_q[1][3] [3] ) , 
    .A2 ( phfnn_1694 ) , .B1 ( \u_shift_reg/lb3_q[4][4] [3] ) , 
    .B2 ( ctmn_15389 ) , .ZN ( ctmn_16369_CDR1 ) ) ;
AOI221_X1 ctmi_19588 ( .B1 ( \u_shift_reg/lb3_q[2][3] [3] ) , 
    .B2 ( HFSNET_3 ) , .C1 ( \u_shift_reg/lb3_q[0][3] [3] ) , 
    .C2 ( ctmn_15475 ) , .A ( ctmn_16374_CDR1 ) , .ZN ( ctmn_16375_CDR1 ) ) ;
NAND4_X1 ctmi_19589 ( .A1 ( ctmn_16370_CDR1 ) , .A2 ( ctmn_16371_CDR1 ) , 
    .A3 ( ctmn_16372_CDR1 ) , .A4 ( ctmn_16373_CDR1 ) , 
    .ZN ( ctmn_16374_CDR1 ) ) ;
AOI22_X1 ctmi_19590 ( .A1 ( \u_shift_reg/lb3_q[7][3] [3] ) , 
    .A2 ( phfnn_1678 ) , .B1 ( \u_shift_reg/lb3_q[0][0] [3] ) , 
    .B2 ( phfnn_1700 ) , .ZN ( ctmn_16370_CDR1 ) ) ;
AOI22_X1 ctmi_19591 ( .A1 ( \u_shift_reg/lb3_q[0][1] [3] ) , 
    .A2 ( phfnn_1701 ) , .B1 ( \u_shift_reg/lb3_q[0][2] [3] ) , 
    .B2 ( ctmn_15481 ) , .ZN ( ctmn_16371_CDR1 ) ) ;
AOI22_X1 ctmi_19592 ( .A1 ( \u_shift_reg/lb3_q[3][0] [3] ) , 
    .A2 ( phfnn_1651 ) , .B1 ( \u_shift_reg/lb3_q[7][4] [3] ) , 
    .B2 ( phfnn_1676 ) , .ZN ( ctmn_16372_CDR1 ) ) ;
AOI22_X1 ctmi_19593 ( .A1 ( \u_shift_reg/lb3_q[7][1] [3] ) , 
    .A2 ( phfnn_1674 ) , .B1 ( \u_shift_reg/lb3_q[7][0] [3] ) , 
    .B2 ( phfnn_1677 ) , .ZN ( ctmn_16373_CDR1 ) ) ;
AOI221_X1 ctmi_19594 ( .B1 ( \u_shift_reg/lb3_q[6][4] [3] ) , 
    .B2 ( phfnn_1662 ) , .C1 ( \u_shift_reg/lb3_q[1][1] [3] ) , 
    .C2 ( ctmn_15409 ) , .A ( ctmn_16380_CDR1 ) , .ZN ( ctmn_16381_CDR1 ) ) ;
NAND4_X1 ctmi_19595 ( .A1 ( ctmn_16376_CDR1 ) , .A2 ( ctmn_16377_CDR1 ) , 
    .A3 ( ctmn_16378_CDR1 ) , .A4 ( ctmn_16379_CDR1 ) , 
    .ZN ( ctmn_16380_CDR1 ) ) ;
AOI22_X1 ctmi_19596 ( .A1 ( \u_shift_reg/lb3_q[1][0] [3] ) , 
    .A2 ( phfnn_1745 ) , .B1 ( \u_shift_reg/lb3_q[5][1] [3] ) , 
    .B2 ( ctmn_15400 ) , .ZN ( ctmn_16376_CDR1 ) ) ;
AOI22_X1 ctmi_19597 ( .A1 ( \u_shift_reg/lb3_q[5][3] [3] ) , 
    .A2 ( ctmn_15369 ) , .B1 ( \u_shift_reg/lb3_q[0][4] [3] ) , 
    .B2 ( phfnn_1702 ) , .ZN ( ctmn_16377_CDR1 ) ) ;
AOI22_X1 ctmi_19598 ( .A1 ( \u_shift_reg/lb3_q[3][4] [3] ) , 
    .A2 ( phfnn_1650 ) , .B1 ( \u_shift_reg/lb3_q[3][3] [3] ) , 
    .B2 ( phfnn_1632 ) , .ZN ( ctmn_16378_CDR1 ) ) ;
AOI22_X1 ctmi_19599 ( .A1 ( \u_shift_reg/lb3_q[3][2] [3] ) , 
    .A2 ( HFSNET_12 ) , .B1 ( \u_shift_reg/lb3_q[5][0] [3] ) , 
    .B2 ( ctmn_15382 ) , .ZN ( ctmn_16379_CDR1 ) ) ;
AOI22_X1 ctmi_19600 ( .A1 ( phfnn_1622 ) , .A2 ( ctmn_16388 ) , 
    .B1 ( ctmn_16393 ) , .B2 ( phfnn_1623 ) , .ZN ( ctmn_16394 ) ) ;
NAND4_X1 ctmi_19601 ( .A1 ( ctmn_16384_CDR1 ) , .A2 ( ctmn_16385_CDR1 ) , 
    .A3 ( ctmn_16386 ) , .A4 ( ctmn_16387_CDR1 ) , .ZN ( ctmn_16388 ) ) ;
AOI22_X1 ctmi_19602 ( .A1 ( \gap_sum[0] [9] ) , .A2 ( phfnn_1619 ) , 
    .B1 ( \gap_sum[4] [9] ) , .B2 ( ctmn_15329 ) , .ZN ( ctmn_16384_CDR1 ) ) ;
AOI22_X1 ctmi_19603 ( .A1 ( ctmn_15315 ) , .A2 ( \gap_sum[3] [9] ) , 
    .B1 ( ctmn_15322 ) , .B2 ( \gap_sum[7] [9] ) , .ZN ( ctmn_16385_CDR1 ) ) ;
AOI22_X1 ctmi_19604 ( .A1 ( \gap_sum[2] [9] ) , .A2 ( ctmn_15339 ) , 
    .B1 ( \gap_sum[6] [9] ) , .B2 ( ctmn_15319 ) , .ZN ( ctmn_16386 ) ) ;
AOI22_X1 ctmi_19605 ( .A1 ( \gap_sum[1] [9] ) , .A2 ( ctmn_15332 ) , 
    .B1 ( \gap_sum[5] [9] ) , .B2 ( phfnn_1618 ) , .ZN ( ctmn_16387_CDR1 ) ) ;
NAND4_X1 ctmi_19606 ( .A1 ( ctmn_16389_CDR1 ) , .A2 ( ctmn_16390_CDR1 ) , 
    .A3 ( ctmn_16391_CDR1 ) , .A4 ( ctmn_16392_CDR1 ) , .ZN ( ctmn_16393 ) ) ;
AOI22_X1 ctmi_19607 ( .A1 ( \gap_sum[13] [9] ) , .A2 ( phfnn_1618 ) , 
    .B1 ( \gap_sum[12] [9] ) , .B2 ( ctmn_15329 ) , .ZN ( ctmn_16389_CDR1 ) ) ;
AOI22_X1 ctmi_19608 ( .A1 ( ctmn_15322 ) , .A2 ( \gap_sum[15] [9] ) , 
    .B1 ( \gap_sum[8] [9] ) , .B2 ( phfnn_1619 ) , .ZN ( ctmn_16390_CDR1 ) ) ;
AOI22_X1 ctmi_19609 ( .A1 ( ctmn_15315 ) , .A2 ( \gap_sum[11] [9] ) , 
    .B1 ( \gap_sum[14] [9] ) , .B2 ( ctmn_15319 ) , .ZN ( ctmn_16391_CDR1 ) ) ;
AOI22_X1 ctmi_19610 ( .A1 ( \gap_sum[10] [9] ) , .A2 ( ctmn_15339 ) , 
    .B1 ( \gap_sum[9] [9] ) , .B2 ( ctmn_15332 ) , .ZN ( ctmn_16392_CDR1 ) ) ;
NAND4_X1 ctmi_19611 ( .A1 ( ctmn_16396_CDR1 ) , .A2 ( ctmn_16397_CDR1 ) , 
    .A3 ( ctmn_16398_CDR1 ) , .A4 ( ctmn_16399_CDR1 ) , 
    .ZN ( ctmn_16400_CDR1 ) ) ;
AOI22_X1 ctmi_19612 ( .A1 ( \u_shift_reg/lb2_q[3][1] [3] ) , 
    .A2 ( ctmn_15553 ) , .B1 ( \u_shift_reg/lb2_q[3][3] [3] ) , 
    .B2 ( ctmn_15637 ) , .ZN ( ctmn_16396_CDR1 ) ) ;
AOI22_X1 ctmi_19613 ( .A1 ( \u_shift_reg/lb2_q[3][2] [3] ) , 
    .A2 ( ctmn_15573 ) , .B1 ( \u_shift_reg/lb2_q[1][3] [3] ) , 
    .B2 ( ctmn_15644 ) , .ZN ( ctmn_16397_CDR1 ) ) ;
AOI22_X1 ctmi_19614 ( .A1 ( \u_shift_reg/lb2_q[2][2] [3] ) , 
    .A2 ( ctmn_15753 ) , .B1 ( \u_shift_reg/lb2_q[2][3] [3] ) , 
    .B2 ( ctmn_15642 ) , .ZN ( ctmn_16398_CDR1 ) ) ;
AOI22_X1 ctmi_19615 ( .A1 ( \u_shift_reg/lb2_q[2][1] [3] ) , 
    .A2 ( ctmn_15728 ) , .B1 ( \u_shift_reg/lb2_q[0][4] [3] ) , 
    .B2 ( ctmn_15737 ) , .ZN ( ctmn_16399_CDR1 ) ) ;
NAND4_X1 ctmi_19616 ( .A1 ( ctmn_16401_CDR1 ) , .A2 ( ctmn_16402_CDR1 ) , 
    .A3 ( ctmn_16403_CDR1 ) , .A4 ( ctmn_16404_CDR1 ) , 
    .ZN ( ctmn_16405_CDR1 ) ) ;
AOI22_X1 ctmi_19617 ( .A1 ( \u_shift_reg/lb2_q[0][1] [3] ) , 
    .A2 ( phfnn_1704 ) , .B1 ( \u_shift_reg/lb2_q[0][2] [3] ) , 
    .B2 ( phfnn_1706 ) , .ZN ( ctmn_16401_CDR1 ) ) ;
AOI22_X1 ctmi_19618 ( .A1 ( \u_shift_reg/lb2_q[0][3] [3] ) , 
    .A2 ( phfnn_1705 ) , .B1 ( \u_shift_reg/lb2_q[2][0] [3] ) , 
    .B2 ( ctmn_15628 ) , .ZN ( ctmn_16402_CDR1 ) ) ;
AOI22_X1 ctmi_19619 ( .A1 ( \u_shift_reg/lb2_q[1][2] [3] ) , 
    .A2 ( ctmn_15520 ) , .B1 ( \u_shift_reg/lb2_q[0][0] [3] ) , 
    .B2 ( phfnn_1703 ) , .ZN ( ctmn_16403_CDR1 ) ) ;
AOI22_X1 ctmi_19620 ( .A1 ( \u_shift_reg/lb2_q[1][1] [3] ) , 
    .A2 ( ctmn_15640 ) , .B1 ( \u_shift_reg/lb2_q[1][0] [3] ) , 
    .B2 ( ctmn_15551 ) , .ZN ( ctmn_16404_CDR1 ) ) ;
NAND4_X1 ctmi_19621 ( .A1 ( ctmn_16406 ) , .A2 ( ctmn_16407_CDR1 ) , 
    .A3 ( ctmn_16408_CDR1 ) , .A4 ( ctmn_16409_CDR1 ) , 
    .ZN ( ctmn_16410_CDR1 ) ) ;
AOI22_X1 ctmi_19622 ( .A1 ( \u_shift_reg/lb2_q[3][0] [3] ) , 
    .A2 ( ctmn_15571 ) , .B1 ( \u_shift_reg/lb1_q[0] [3] ) , 
    .B2 ( ctmn_15539 ) , .ZN ( ctmn_16406 ) ) ;
AOI22_X1 ctmi_19623 ( .A1 ( \u_shift_reg/lb1_q[2] [3] ) , .A2 ( ctmn_15606 ) , 
    .B1 ( \u_shift_reg/lb1_q[3] [3] ) , .B2 ( phfnn_1645 ) , 
    .ZN ( ctmn_16407_CDR1 ) ) ;
AOI22_X1 ctmi_19624 ( .A1 ( \u_shift_reg/lb1_q[1] [3] ) , .A2 ( phfnn_1646 ) , 
    .B1 ( \u_shift_reg/lb1_q[4] [3] ) , .B2 ( phfnn_1644 ) , 
    .ZN ( ctmn_16408_CDR1 ) ) ;
AOI22_X1 ctmi_19625 ( .A1 ( \u_shift_reg/lb2_q[3][4] [3] ) , 
    .A2 ( phfnn_1681 ) , .B1 ( \u_shift_reg/lb2_q[2][4] [3] ) , 
    .B2 ( phfnn_1715 ) , .ZN ( ctmn_16409_CDR1 ) ) ;
OR4_X1 ctmi_19626 ( .A1 ( ctmn_16449 ) , .A2 ( ctmn_16454_CDR1 ) , 
    .A3 ( ctmn_16459_CDR1 ) , .A4 ( ctmn_16464_CDR1 ) , 
    .ZN ( \u_folded_mac/op_a [2] ) ) ;
OAI221_X1 ctmi_19627 ( .B1 ( ctmn_15558 ) , .B2 ( ctmn_16411 ) , 
    .C1 ( phfnn_1589 ) , .C2 ( ctmn_16437 ) , .A ( ctmn_16448 ) , 
    .ZN ( ctmn_16449 ) ) ;
AND2_X1 \DP_OP_397_376_58205_J1/ctmi_20361 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16729 ) , 
    .A2 ( \u_folded_mac/acc_base [3] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_97 ) ) ;
NOR3_X1 ctmi_19629 ( .A1 ( ctmn_16416_CDR1 ) , .A2 ( ctmn_16421_CDR1 ) , 
    .A3 ( ctmn_16436_CDR1 ) , .ZN ( ctmn_16437 ) ) ;
NAND4_X1 ctmi_19630 ( .A1 ( ctmn_16412_CDR1 ) , .A2 ( ctmn_16413_CDR1 ) , 
    .A3 ( ctmn_16414_CDR1 ) , .A4 ( ctmn_16415 ) , .ZN ( ctmn_16416_CDR1 ) ) ;
AOI22_X1 ctmi_19631 ( .A1 ( \u_shift_reg/lb3_q[3][1] [2] ) , 
    .A2 ( phfnn_1652 ) , .B1 ( \u_shift_reg/lb3_q[2][0] [2] ) , 
    .B2 ( ctmn_15341 ) , .ZN ( ctmn_16412_CDR1 ) ) ;
AOI22_X1 ctmi_19632 ( .A1 ( \u_shift_reg/lb3_q[6][0] [2] ) , 
    .A2 ( phfnn_1660 ) , .B1 ( \u_shift_reg/lb3_q[4][0] [2] ) , 
    .B2 ( phfnn_1709 ) , .ZN ( ctmn_16413_CDR1 ) ) ;
AOI22_X1 ctmi_19633 ( .A1 ( \u_shift_reg/lb3_q[4][3] [2] ) , 
    .A2 ( phfnn_1708 ) , .B1 ( \u_shift_reg/lb3_q[1][2] [2] ) , 
    .B2 ( HFSNET_16 ) , .ZN ( ctmn_16414_CDR1 ) ) ;
AOI22_X1 ctmi_19634 ( .A1 ( \u_shift_reg/lb3_q[1][4] [2] ) , 
    .A2 ( phfnn_1696 ) , .B1 ( \u_shift_reg/lb3_q[5][4] [2] ) , 
    .B2 ( phfnn_1693 ) , .ZN ( ctmn_16415 ) ) ;
NAND4_X1 ctmi_19635 ( .A1 ( ctmn_16417_CDR1 ) , .A2 ( ctmn_16418_CDR1 ) , 
    .A3 ( ctmn_16419_CDR1 ) , .A4 ( ctmn_16420_CDR1 ) , 
    .ZN ( ctmn_16421_CDR1 ) ) ;
AOI22_X1 ctmi_19636 ( .A1 ( \u_shift_reg/lb3_q[0][3] [2] ) , 
    .A2 ( ctmn_15475 ) , .B1 ( \u_shift_reg/lb3_q[2][3] [2] ) , 
    .B2 ( HFSNET_3 ) , .ZN ( ctmn_16417_CDR1 ) ) ;
AOI22_X1 ctmi_19637 ( .A1 ( \u_shift_reg/lb3_q[4][2] [2] ) , 
    .A2 ( phfnn_1710 ) , .B1 ( \u_shift_reg/lb3_q[2][2] [2] ) , 
    .B2 ( ctmn_15459 ) , .ZN ( ctmn_16418_CDR1 ) ) ;
AOI22_X1 ctmi_19638 ( .A1 ( \u_shift_reg/lb3_q[7][1] [2] ) , 
    .A2 ( phfnn_1674 ) , .B1 ( \u_shift_reg/lb3_q[6][1] [2] ) , 
    .B2 ( phfnn_1659 ) , .ZN ( ctmn_16419_CDR1 ) ) ;
AOI22_X1 ctmi_19639 ( .A1 ( \u_shift_reg/lb3_q[6][2] [2] ) , 
    .A2 ( phfnn_1661 ) , .B1 ( \u_shift_reg/lb3_q[2][1] [2] ) , 
    .B2 ( ctmn_15357 ) , .ZN ( ctmn_16420_CDR1 ) ) ;
NAND4_X1 ctmi_19640 ( .A1 ( ctmn_16422_CDR1 ) , .A2 ( ctmn_16423_CDR1 ) , 
    .A3 ( ctmn_16429_CDR1 ) , .A4 ( ctmn_16435_CDR1 ) , 
    .ZN ( ctmn_16436_CDR1 ) ) ;
AOI22_X1 ctmi_19641 ( .A1 ( \u_shift_reg/lb3_q[6][4] [2] ) , 
    .A2 ( phfnn_1662 ) , .B1 ( \u_shift_reg/lb3_q[2][4] [2] ) , 
    .B2 ( HFSNET_5 ) , .ZN ( ctmn_16422_CDR1 ) ) ;
AOI22_X1 ctmi_19642 ( .A1 ( \u_shift_reg/lb3_q[5][1] [2] ) , 
    .A2 ( ctmn_15400 ) , .B1 ( \u_shift_reg/lb3_q[0][4] [2] ) , 
    .B2 ( phfnn_1702 ) , .ZN ( ctmn_16423_CDR1 ) ) ;
AOI221_X1 ctmi_19643 ( .B1 ( \u_shift_reg/lb3_q[7][4] [2] ) , 
    .B2 ( phfnn_1676 ) , .C1 ( \u_shift_reg/lb3_q[6][3] [2] ) , 
    .C2 ( phfnn_1663 ) , .A ( ctmn_16428_CDR1 ) , .ZN ( ctmn_16429_CDR1 ) ) ;
NAND4_X1 ctmi_19644 ( .A1 ( ctmn_16424_CDR1 ) , .A2 ( ctmn_16425_CDR1 ) , 
    .A3 ( ctmn_16426_CDR1 ) , .A4 ( ctmn_16427_CDR1 ) , 
    .ZN ( ctmn_16428_CDR1 ) ) ;
AOI22_X1 ctmi_19645 ( .A1 ( \u_shift_reg/lb3_q[7][3] [2] ) , 
    .A2 ( phfnn_1678 ) , .B1 ( \u_shift_reg/lb3_q[0][0] [2] ) , 
    .B2 ( phfnn_1700 ) , .ZN ( ctmn_16424_CDR1 ) ) ;
AOI22_X1 ctmi_19646 ( .A1 ( \u_shift_reg/lb3_q[7][2] [2] ) , 
    .A2 ( phfnn_1675 ) , .B1 ( \u_shift_reg/lb3_q[0][1] [2] ) , 
    .B2 ( phfnn_1701 ) , .ZN ( ctmn_16425_CDR1 ) ) ;
AOI22_X1 ctmi_19647 ( .A1 ( \u_shift_reg/lb3_q[7][0] [2] ) , 
    .A2 ( phfnn_1677 ) , .B1 ( \u_shift_reg/lb3_q[0][2] [2] ) , 
    .B2 ( ctmn_15481 ) , .ZN ( ctmn_16426_CDR1 ) ) ;
AOI22_X1 ctmi_19648 ( .A1 ( \u_shift_reg/lb3_q[3][0] [2] ) , 
    .A2 ( phfnn_1651 ) , .B1 ( \u_shift_reg/lb3_q[4][1] [2] ) , 
    .B2 ( ctmn_15672 ) , .ZN ( ctmn_16427_CDR1 ) ) ;
AOI221_X1 ctmi_19649 ( .B1 ( \u_shift_reg/lb3_q[5][0] [2] ) , 
    .B2 ( ctmn_15382 ) , .C1 ( \u_shift_reg/lb3_q[5][2] [2] ) , 
    .C2 ( phfnn_1732 ) , .A ( ctmn_16434_CDR1 ) , .ZN ( ctmn_16435_CDR1 ) ) ;
NAND4_X1 ctmi_19650 ( .A1 ( ctmn_16430_CDR1 ) , .A2 ( ctmn_16431_CDR1 ) , 
    .A3 ( ctmn_16432_CDR1 ) , .A4 ( ctmn_16433_CDR1 ) , 
    .ZN ( ctmn_16434_CDR1 ) ) ;
AOI22_X1 ctmi_19651 ( .A1 ( \u_shift_reg/lb3_q[1][0] [2] ) , 
    .A2 ( phfnn_1745 ) , .B1 ( \u_shift_reg/lb3_q[1][1] [2] ) , 
    .B2 ( ctmn_15409 ) , .ZN ( ctmn_16430_CDR1 ) ) ;
AOI22_X1 ctmi_19652 ( .A1 ( \u_shift_reg/lb3_q[3][3] [2] ) , 
    .A2 ( phfnn_1632 ) , .B1 ( \u_shift_reg/lb3_q[5][3] [2] ) , 
    .B2 ( ctmn_15369 ) , .ZN ( ctmn_16431_CDR1 ) ) ;
AOI22_X1 ctmi_19653 ( .A1 ( \u_shift_reg/lb3_q[4][4] [2] ) , 
    .A2 ( ctmn_15389 ) , .B1 ( \u_shift_reg/lb3_q[3][4] [2] ) , 
    .B2 ( phfnn_1650 ) , .ZN ( ctmn_16432_CDR1 ) ) ;
AOI22_X1 ctmi_19654 ( .A1 ( \u_shift_reg/lb3_q[3][2] [2] ) , 
    .A2 ( HFSNET_12 ) , .B1 ( \u_shift_reg/lb3_q[1][3] [2] ) , 
    .B2 ( phfnn_1694 ) , .ZN ( ctmn_16433_CDR1 ) ) ;
AOI22_X1 ctmi_19655 ( .A1 ( phfnn_1622 ) , .A2 ( ctmn_16442 ) , 
    .B1 ( ctmn_16447 ) , .B2 ( phfnn_1623 ) , .ZN ( ctmn_16448 ) ) ;
NAND4_X1 ctmi_19656 ( .A1 ( ctmn_16438 ) , .A2 ( ctmn_16439_CDR1 ) , 
    .A3 ( ctmn_16440_CDR1 ) , .A4 ( ctmn_16441_CDR1 ) , .ZN ( ctmn_16442 ) ) ;
AOI22_X1 ctmi_19657 ( .A1 ( \gap_sum[0] [8] ) , .A2 ( phfnn_1619 ) , 
    .B1 ( \gap_sum[4] [8] ) , .B2 ( ctmn_15329 ) , .ZN ( ctmn_16438 ) ) ;
AOI22_X1 ctmi_19658 ( .A1 ( ctmn_15315 ) , .A2 ( \gap_sum[3] [8] ) , 
    .B1 ( ctmn_15322 ) , .B2 ( \gap_sum[7] [8] ) , .ZN ( ctmn_16439_CDR1 ) ) ;
AOI22_X1 ctmi_19659 ( .A1 ( \gap_sum[1] [8] ) , .A2 ( ctmn_15332 ) , 
    .B1 ( \gap_sum[6] [8] ) , .B2 ( ctmn_15319 ) , .ZN ( ctmn_16440_CDR1 ) ) ;
AOI22_X1 ctmi_19660 ( .A1 ( \gap_sum[2] [8] ) , .A2 ( ctmn_15339 ) , 
    .B1 ( \gap_sum[5] [8] ) , .B2 ( phfnn_1618 ) , .ZN ( ctmn_16441_CDR1 ) ) ;
NAND4_X1 ctmi_19661 ( .A1 ( ctmn_16443_CDR1 ) , .A2 ( ctmn_16444_CDR1 ) , 
    .A3 ( ctmn_16445_CDR1 ) , .A4 ( ctmn_16446_CDR1 ) , .ZN ( ctmn_16447 ) ) ;
AOI22_X1 ctmi_19662 ( .A1 ( \gap_sum[10] [8] ) , .A2 ( ctmn_15339 ) , 
    .B1 ( \gap_sum[14] [8] ) , .B2 ( ctmn_15319 ) , .ZN ( ctmn_16443_CDR1 ) ) ;
AOI22_X1 ctmi_19663 ( .A1 ( \gap_sum[8] [8] ) , .A2 ( phfnn_1619 ) , 
    .B1 ( \gap_sum[13] [8] ) , .B2 ( phfnn_1618 ) , .ZN ( ctmn_16444_CDR1 ) ) ;
AOI22_X1 ctmi_19664 ( .A1 ( ctmn_15322 ) , .A2 ( \gap_sum[15] [8] ) , 
    .B1 ( \gap_sum[12] [8] ) , .B2 ( ctmn_15329 ) , .ZN ( ctmn_16445_CDR1 ) ) ;
AOI22_X1 ctmi_19665 ( .A1 ( ctmn_15315 ) , .A2 ( \gap_sum[11] [8] ) , 
    .B1 ( \gap_sum[9] [8] ) , .B2 ( ctmn_15332 ) , .ZN ( ctmn_16446_CDR1 ) ) ;
NAND4_X1 ctmi_19666 ( .A1 ( ctmn_16450_CDR1 ) , .A2 ( ctmn_16451_CDR1 ) , 
    .A3 ( ctmn_16452_CDR1 ) , .A4 ( ctmn_16453_CDR1 ) , 
    .ZN ( ctmn_16454_CDR1 ) ) ;
AOI22_X1 ctmi_19667 ( .A1 ( \u_shift_reg/lb2_q[2][3] [2] ) , 
    .A2 ( ctmn_15642 ) , .B1 ( \u_shift_reg/lb2_q[3][3] [2] ) , 
    .B2 ( ctmn_15637 ) , .ZN ( ctmn_16450_CDR1 ) ) ;
AOI22_X1 ctmi_19668 ( .A1 ( \u_shift_reg/lb2_q[2][2] [2] ) , 
    .A2 ( ctmn_15753 ) , .B1 ( \u_shift_reg/lb2_q[1][3] [2] ) , 
    .B2 ( ctmn_15644 ) , .ZN ( ctmn_16451_CDR1 ) ) ;
AOI22_X1 ctmi_19669 ( .A1 ( \u_shift_reg/lb2_q[3][1] [2] ) , 
    .A2 ( ctmn_15553 ) , .B1 ( \u_shift_reg/lb2_q[3][2] [2] ) , 
    .B2 ( ctmn_15573 ) , .ZN ( ctmn_16452_CDR1 ) ) ;
AOI22_X1 ctmi_19670 ( .A1 ( \u_shift_reg/lb2_q[0][4] [2] ) , 
    .A2 ( ctmn_15737 ) , .B1 ( \u_shift_reg/lb2_q[2][1] [2] ) , 
    .B2 ( ctmn_15728 ) , .ZN ( ctmn_16453_CDR1 ) ) ;
NAND4_X1 ctmi_19671 ( .A1 ( ctmn_16455_CDR1 ) , .A2 ( ctmn_16456_CDR1 ) , 
    .A3 ( ctmn_16457_CDR1 ) , .A4 ( ctmn_16458 ) , .ZN ( ctmn_16459_CDR1 ) ) ;
AOI22_X1 ctmi_19672 ( .A1 ( \u_shift_reg/lb2_q[2][0] [2] ) , 
    .A2 ( ctmn_15628 ) , .B1 ( \u_shift_reg/lb2_q[0][3] [2] ) , 
    .B2 ( phfnn_1705 ) , .ZN ( ctmn_16455_CDR1 ) ) ;
AOI22_X1 ctmi_19673 ( .A1 ( \u_shift_reg/lb2_q[0][1] [2] ) , 
    .A2 ( phfnn_1704 ) , .B1 ( \u_shift_reg/lb2_q[0][2] [2] ) , 
    .B2 ( phfnn_1706 ) , .ZN ( ctmn_16456_CDR1 ) ) ;
AOI22_X1 ctmi_19674 ( .A1 ( \u_shift_reg/lb2_q[1][2] [2] ) , 
    .A2 ( ctmn_15520 ) , .B1 ( \u_shift_reg/lb2_q[0][0] [2] ) , 
    .B2 ( phfnn_1703 ) , .ZN ( ctmn_16457_CDR1 ) ) ;
AOI22_X1 ctmi_19675 ( .A1 ( \u_shift_reg/lb2_q[1][0] [2] ) , 
    .A2 ( ctmn_15551 ) , .B1 ( \u_shift_reg/lb2_q[1][1] [2] ) , 
    .B2 ( ctmn_15640 ) , .ZN ( ctmn_16458 ) ) ;
NAND4_X1 ctmi_19676 ( .A1 ( ctmn_16460 ) , .A2 ( ctmn_16461_CDR1 ) , 
    .A3 ( ctmn_16462_CDR1 ) , .A4 ( ctmn_16463_CDR1 ) , 
    .ZN ( ctmn_16464_CDR1 ) ) ;
AOI22_X1 ctmi_19677 ( .A1 ( \u_shift_reg/lb2_q[3][0] [2] ) , 
    .A2 ( ctmn_15571 ) , .B1 ( \u_shift_reg/lb1_q[0] [2] ) , 
    .B2 ( ctmn_15539 ) , .ZN ( ctmn_16460 ) ) ;
AOI22_X1 ctmi_19678 ( .A1 ( \u_shift_reg/lb1_q[3] [2] ) , .A2 ( phfnn_1645 ) , 
    .B1 ( \u_shift_reg/lb1_q[2] [2] ) , .B2 ( ctmn_15606 ) , 
    .ZN ( ctmn_16461_CDR1 ) ) ;
AOI22_X1 ctmi_19679 ( .A1 ( \u_shift_reg/lb1_q[4] [2] ) , .A2 ( phfnn_1644 ) , 
    .B1 ( \u_shift_reg/lb1_q[1] [2] ) , .B2 ( phfnn_1646 ) , 
    .ZN ( ctmn_16462_CDR1 ) ) ;
AOI22_X1 ctmi_19680 ( .A1 ( \u_shift_reg/lb2_q[2][4] [2] ) , 
    .A2 ( phfnn_1715 ) , .B1 ( \u_shift_reg/lb2_q[3][4] [2] ) , 
    .B2 ( phfnn_1681 ) , .ZN ( ctmn_16463_CDR1 ) ) ;
OR4_X1 ctmi_19681 ( .A1 ( ctmn_16503_CDR1 ) , .A2 ( ctmn_16508_CDR1 ) , 
    .A3 ( ctmn_16513_CDR1 ) , .A4 ( ctmn_16518_CDR1 ) , 
    .ZN ( \u_folded_mac/op_a [1] ) ) ;
OAI221_X1 ctmi_19682 ( .B1 ( ctmn_15558 ) , .B2 ( ctmn_16465 ) , 
    .C1 ( phfnn_1589 ) , .C2 ( ctmn_16491 ) , .A ( ctmn_16502_CDR1 ) , 
    .ZN ( ctmn_16503_CDR1 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20372 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16734 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16711 ) , .B1 ( phfnn_1828 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16733 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_47 ) ) ;
NOR3_X1 ctmi_19684 ( .A1 ( ctmn_16470_CDR1 ) , .A2 ( ctmn_16475_CDR1 ) , 
    .A3 ( ctmn_16490_CDR1 ) , .ZN ( ctmn_16491 ) ) ;
NAND4_X1 ctmi_19685 ( .A1 ( ctmn_16466_CDR1 ) , .A2 ( ctmn_16467_CDR1 ) , 
    .A3 ( ctmn_16468_CDR1 ) , .A4 ( ctmn_16469 ) , .ZN ( ctmn_16470_CDR1 ) ) ;
AOI22_X1 ctmi_19686 ( .A1 ( \u_shift_reg/lb3_q[3][0] [1] ) , 
    .A2 ( phfnn_1651 ) , .B1 ( \u_shift_reg/lb3_q[3][1] [1] ) , 
    .B2 ( phfnn_1652 ) , .ZN ( ctmn_16466_CDR1 ) ) ;
AOI22_X1 ctmi_19687 ( .A1 ( \u_shift_reg/lb3_q[4][0] [1] ) , 
    .A2 ( phfnn_1709 ) , .B1 ( \u_shift_reg/lb3_q[6][0] [1] ) , 
    .B2 ( phfnn_1660 ) , .ZN ( ctmn_16467_CDR1 ) ) ;
AOI22_X1 ctmi_19688 ( .A1 ( \u_shift_reg/lb3_q[4][1] [1] ) , 
    .A2 ( ctmn_15672 ) , .B1 ( \u_shift_reg/lb3_q[4][2] [1] ) , 
    .B2 ( phfnn_1710 ) , .ZN ( ctmn_16468_CDR1 ) ) ;
AOI22_X1 ctmi_19689 ( .A1 ( \u_shift_reg/lb3_q[1][4] [1] ) , 
    .A2 ( phfnn_1696 ) , .B1 ( \u_shift_reg/lb3_q[5][4] [1] ) , 
    .B2 ( phfnn_1693 ) , .ZN ( ctmn_16469 ) ) ;
NAND4_X1 ctmi_19690 ( .A1 ( ctmn_16471_CDR1 ) , .A2 ( ctmn_16472_CDR1 ) , 
    .A3 ( ctmn_16473_CDR1 ) , .A4 ( ctmn_16474_CDR1 ) , 
    .ZN ( ctmn_16475_CDR1 ) ) ;
AOI22_X1 ctmi_19691 ( .A1 ( \u_shift_reg/lb3_q[0][2] [1] ) , 
    .A2 ( ctmn_15481 ) , .B1 ( \u_shift_reg/lb3_q[3][4] [1] ) , 
    .B2 ( phfnn_1650 ) , .ZN ( ctmn_16471_CDR1 ) ) ;
AOI22_X1 ctmi_19692 ( .A1 ( \u_shift_reg/lb3_q[7][2] [1] ) , 
    .A2 ( phfnn_1675 ) , .B1 ( \u_shift_reg/lb3_q[6][1] [1] ) , 
    .B2 ( phfnn_1659 ) , .ZN ( ctmn_16472_CDR1 ) ) ;
AOI22_X1 ctmi_19693 ( .A1 ( \u_shift_reg/lb3_q[7][0] [1] ) , 
    .A2 ( phfnn_1677 ) , .B1 ( \u_shift_reg/lb3_q[7][1] [1] ) , 
    .B2 ( phfnn_1674 ) , .ZN ( ctmn_16473_CDR1 ) ) ;
AOI22_X1 ctmi_19694 ( .A1 ( \u_shift_reg/lb3_q[6][2] [1] ) , 
    .A2 ( phfnn_1661 ) , .B1 ( \u_shift_reg/lb3_q[2][0] [1] ) , 
    .B2 ( ctmn_15341 ) , .ZN ( ctmn_16474_CDR1 ) ) ;
NAND4_X1 ctmi_19695 ( .A1 ( ctmn_16476_CDR1 ) , .A2 ( ctmn_16477_CDR1 ) , 
    .A3 ( ctmn_16483_CDR1 ) , .A4 ( ctmn_16489_CDR1 ) , 
    .ZN ( ctmn_16490_CDR1 ) ) ;
AOI22_X1 ctmi_19696 ( .A1 ( \u_shift_reg/lb3_q[2][4] [1] ) , 
    .A2 ( HFSNET_5 ) , .B1 ( \u_shift_reg/lb3_q[5][0] [1] ) , 
    .B2 ( ctmn_15382 ) , .ZN ( ctmn_16476_CDR1 ) ) ;
AOI22_X1 ctmi_19697 ( .A1 ( \u_shift_reg/lb3_q[0][3] [1] ) , 
    .A2 ( ctmn_15475 ) , .B1 ( \u_shift_reg/lb3_q[1][0] [1] ) , 
    .B2 ( phfnn_1745 ) , .ZN ( ctmn_16477_CDR1 ) ) ;
AOI221_X1 ctmi_19698 ( .B1 ( \u_shift_reg/lb3_q[6][4] [1] ) , 
    .B2 ( phfnn_1662 ) , .C1 ( \u_shift_reg/lb3_q[2][3] [1] ) , 
    .C2 ( HFSNET_3 ) , .A ( ctmn_16482_CDR1 ) , .ZN ( ctmn_16483_CDR1 ) ) ;
NAND4_X1 ctmi_19699 ( .A1 ( ctmn_16478_CDR1 ) , .A2 ( ctmn_16479_CDR1 ) , 
    .A3 ( ctmn_16480_CDR1 ) , .A4 ( ctmn_16481_CDR1 ) , 
    .ZN ( ctmn_16482_CDR1 ) ) ;
AOI22_X1 ctmi_19700 ( .A1 ( \u_shift_reg/lb3_q[7][3] [1] ) , 
    .A2 ( phfnn_1678 ) , .B1 ( phfnn_1700 ) , 
    .B2 ( \u_shift_reg/lb3_q[0][0] [1] ) , .ZN ( ctmn_16478_CDR1 ) ) ;
AOI22_X1 ctmi_19701 ( .A1 ( \u_shift_reg/lb3_q[2][2] [1] ) , 
    .A2 ( ctmn_15459 ) , .B1 ( \u_shift_reg/lb3_q[0][1] [1] ) , 
    .B2 ( phfnn_1701 ) , .ZN ( ctmn_16479_CDR1 ) ) ;
AOI22_X1 ctmi_19702 ( .A1 ( \u_shift_reg/lb3_q[6][3] [1] ) , 
    .A2 ( phfnn_1663 ) , .B1 ( \u_shift_reg/lb3_q[7][4] [1] ) , 
    .B2 ( phfnn_1676 ) , .ZN ( ctmn_16480_CDR1 ) ) ;
AOI22_X1 ctmi_19703 ( .A1 ( \u_shift_reg/lb3_q[4][3] [1] ) , 
    .A2 ( phfnn_1708 ) , .B1 ( \u_shift_reg/lb3_q[2][1] [1] ) , 
    .B2 ( ctmn_15357 ) , .ZN ( ctmn_16481_CDR1 ) ) ;
AOI221_X1 ctmi_19704 ( .B1 ( \u_shift_reg/lb3_q[5][1] [1] ) , 
    .B2 ( ctmn_15400 ) , .C1 ( \u_shift_reg/lb3_q[5][2] [1] ) , 
    .C2 ( phfnn_1732 ) , .A ( ctmn_16488_CDR1 ) , .ZN ( ctmn_16489_CDR1 ) ) ;
NAND4_X1 ctmi_19705 ( .A1 ( ctmn_16484_CDR1 ) , .A2 ( ctmn_16485_CDR1 ) , 
    .A3 ( ctmn_16486_CDR1 ) , .A4 ( ctmn_16487_CDR1 ) , 
    .ZN ( ctmn_16488_CDR1 ) ) ;
AOI22_X1 ctmi_19706 ( .A1 ( \u_shift_reg/lb3_q[1][2] [1] ) , 
    .A2 ( HFSNET_16 ) , .B1 ( \u_shift_reg/lb3_q[1][1] [1] ) , 
    .B2 ( ctmn_15409 ) , .ZN ( ctmn_16484_CDR1 ) ) ;
AOI22_X1 ctmi_19707 ( .A1 ( \u_shift_reg/lb3_q[3][3] [1] ) , 
    .A2 ( phfnn_1632 ) , .B1 ( \u_shift_reg/lb3_q[5][3] [1] ) , 
    .B2 ( ctmn_15369 ) , .ZN ( ctmn_16485_CDR1 ) ) ;
AOI22_X1 ctmi_19708 ( .A1 ( \u_shift_reg/lb3_q[1][3] [1] ) , 
    .A2 ( phfnn_1694 ) , .B1 ( \u_shift_reg/lb3_q[4][4] [1] ) , 
    .B2 ( ctmn_15389 ) , .ZN ( ctmn_16486_CDR1 ) ) ;
AOI22_X1 ctmi_19709 ( .A1 ( \u_shift_reg/lb3_q[3][2] [1] ) , 
    .A2 ( HFSNET_12 ) , .B1 ( \u_shift_reg/lb3_q[0][4] [1] ) , 
    .B2 ( phfnn_1702 ) , .ZN ( ctmn_16487_CDR1 ) ) ;
AOI22_X1 ctmi_19710 ( .A1 ( phfnn_1622 ) , .A2 ( ctmn_16496 ) , 
    .B1 ( ctmn_16501 ) , .B2 ( phfnn_1623 ) , .ZN ( ctmn_16502_CDR1 ) ) ;
NAND4_X1 ctmi_19711 ( .A1 ( ctmn_16492 ) , .A2 ( ctmn_16493_CDR1 ) , 
    .A3 ( ctmn_16494_CDR1 ) , .A4 ( ctmn_16495 ) , .ZN ( ctmn_16496 ) ) ;
AOI22_X1 ctmi_19712 ( .A1 ( phfnn_1619 ) , .A2 ( \gap_sum[0] [7] ) , 
    .B1 ( \gap_sum[4] [7] ) , .B2 ( ctmn_15329 ) , .ZN ( ctmn_16492 ) ) ;
AOI22_X1 ctmi_19713 ( .A1 ( ctmn_15315 ) , .A2 ( \gap_sum[3] [7] ) , 
    .B1 ( \gap_sum[6] [7] ) , .B2 ( ctmn_15319 ) , .ZN ( ctmn_16493_CDR1 ) ) ;
AOI22_X1 ctmi_19714 ( .A1 ( ctmn_15322 ) , .A2 ( \gap_sum[7] [7] ) , 
    .B1 ( \gap_sum[2] [7] ) , .B2 ( ctmn_15339 ) , .ZN ( ctmn_16494_CDR1 ) ) ;
AOI22_X1 ctmi_19715 ( .A1 ( \gap_sum[1] [7] ) , .A2 ( ctmn_15332 ) , 
    .B1 ( \gap_sum[5] [7] ) , .B2 ( phfnn_1618 ) , .ZN ( ctmn_16495 ) ) ;
NAND4_X1 ctmi_19716 ( .A1 ( ctmn_16497 ) , .A2 ( ctmn_16498_CDR1 ) , 
    .A3 ( ctmn_16499_CDR1 ) , .A4 ( ctmn_16500 ) , .ZN ( ctmn_16501 ) ) ;
AOI22_X1 ctmi_19717 ( .A1 ( ctmn_15322 ) , .A2 ( \gap_sum[15] [7] ) , 
    .B1 ( \gap_sum[10] [7] ) , .B2 ( ctmn_15339 ) , .ZN ( ctmn_16497 ) ) ;
AOI22_X1 ctmi_19718 ( .A1 ( phfnn_1619 ) , .A2 ( \gap_sum[8] [7] ) , 
    .B1 ( \gap_sum[13] [7] ) , .B2 ( phfnn_1618 ) , .ZN ( ctmn_16498_CDR1 ) ) ;
AOI22_X1 ctmi_19719 ( .A1 ( ctmn_15315 ) , .A2 ( \gap_sum[11] [7] ) , 
    .B1 ( \gap_sum[12] [7] ) , .B2 ( ctmn_15329 ) , .ZN ( ctmn_16499_CDR1 ) ) ;
AOI22_X1 ctmi_19720 ( .A1 ( \gap_sum[14] [7] ) , .A2 ( ctmn_15319 ) , 
    .B1 ( \gap_sum[9] [7] ) , .B2 ( ctmn_15332 ) , .ZN ( ctmn_16500 ) ) ;
NAND4_X1 ctmi_19721 ( .A1 ( ctmn_16504_CDR1 ) , .A2 ( ctmn_16505_CDR1 ) , 
    .A3 ( ctmn_16506_CDR1 ) , .A4 ( ctmn_16507_CDR1 ) , 
    .ZN ( ctmn_16508_CDR1 ) ) ;
AOI22_X1 ctmi_19722 ( .A1 ( \u_shift_reg/lb2_q[3][1] [1] ) , 
    .A2 ( ctmn_15553 ) , .B1 ( \u_shift_reg/lb2_q[3][2] [1] ) , 
    .B2 ( ctmn_15573 ) , .ZN ( ctmn_16504_CDR1 ) ) ;
AOI22_X1 ctmi_19723 ( .A1 ( \u_shift_reg/lb2_q[2][3] [1] ) , 
    .A2 ( ctmn_15642 ) , .B1 ( \u_shift_reg/lb2_q[2][4] [1] ) , 
    .B2 ( phfnn_1715 ) , .ZN ( ctmn_16505_CDR1 ) ) ;
AOI22_X1 ctmi_19724 ( .A1 ( \u_shift_reg/lb2_q[1][3] [1] ) , 
    .A2 ( ctmn_15644 ) , .B1 ( \u_shift_reg/lb2_q[2][2] [1] ) , 
    .B2 ( ctmn_15753 ) , .ZN ( ctmn_16506_CDR1 ) ) ;
AOI22_X1 ctmi_19725 ( .A1 ( \u_shift_reg/lb2_q[0][4] [1] ) , 
    .A2 ( ctmn_15737 ) , .B1 ( \u_shift_reg/lb2_q[2][1] [1] ) , 
    .B2 ( ctmn_15728 ) , .ZN ( ctmn_16507_CDR1 ) ) ;
NAND4_X1 ctmi_19726 ( .A1 ( ctmn_16509_CDR1 ) , .A2 ( ctmn_16510_CDR1 ) , 
    .A3 ( ctmn_16511 ) , .A4 ( ctmn_16512 ) , .ZN ( ctmn_16513_CDR1 ) ) ;
AOI22_X1 ctmi_19727 ( .A1 ( \u_shift_reg/lb2_q[2][0] [1] ) , 
    .A2 ( ctmn_15628 ) , .B1 ( \u_shift_reg/lb2_q[0][3] [1] ) , 
    .B2 ( phfnn_1705 ) , .ZN ( ctmn_16509_CDR1 ) ) ;
AOI22_X1 ctmi_19728 ( .A1 ( \u_shift_reg/lb2_q[0][1] [1] ) , 
    .A2 ( phfnn_1704 ) , .B1 ( \u_shift_reg/lb2_q[0][2] [1] ) , 
    .B2 ( phfnn_1706 ) , .ZN ( ctmn_16510_CDR1 ) ) ;
AOI22_X1 ctmi_19729 ( .A1 ( \u_shift_reg/lb2_q[0][0] [1] ) , 
    .A2 ( phfnn_1703 ) , .B1 ( \u_shift_reg/lb2_q[1][2] [1] ) , 
    .B2 ( ctmn_15520 ) , .ZN ( ctmn_16511 ) ) ;
AOI22_X1 ctmi_19730 ( .A1 ( \u_shift_reg/lb2_q[1][0] [1] ) , 
    .A2 ( ctmn_15551 ) , .B1 ( \u_shift_reg/lb2_q[1][1] [1] ) , 
    .B2 ( ctmn_15640 ) , .ZN ( ctmn_16512 ) ) ;
NAND4_X1 ctmi_19731 ( .A1 ( ctmn_16514 ) , .A2 ( ctmn_16515_CDR1 ) , 
    .A3 ( ctmn_16516_CDR1 ) , .A4 ( ctmn_16517_CDR1 ) , 
    .ZN ( ctmn_16518_CDR1 ) ) ;
AOI22_X1 ctmi_19732 ( .A1 ( \u_shift_reg/lb2_q[3][0] [1] ) , 
    .A2 ( ctmn_15571 ) , .B1 ( \u_shift_reg/lb1_q[0] [1] ) , 
    .B2 ( ctmn_15539 ) , .ZN ( ctmn_16514 ) ) ;
AOI22_X1 ctmi_19733 ( .A1 ( \u_shift_reg/lb1_q[2] [1] ) , .A2 ( ctmn_15606 ) , 
    .B1 ( \u_shift_reg/lb1_q[3] [1] ) , .B2 ( phfnn_1645 ) , 
    .ZN ( ctmn_16515_CDR1 ) ) ;
AOI22_X1 ctmi_19734 ( .A1 ( \u_shift_reg/lb1_q[4] [1] ) , .A2 ( phfnn_1644 ) , 
    .B1 ( \u_shift_reg/lb1_q[1] [1] ) , .B2 ( phfnn_1646 ) , 
    .ZN ( ctmn_16516_CDR1 ) ) ;
AOI22_X1 ctmi_19735 ( .A1 ( \u_shift_reg/lb2_q[3][4] [1] ) , 
    .A2 ( phfnn_1681 ) , .B1 ( \u_shift_reg/lb2_q[3][3] [1] ) , 
    .B2 ( ctmn_15637 ) , .ZN ( ctmn_16517_CDR1 ) ) ;
OR4_X1 ctmi_19736 ( .A1 ( ctmn_16557_CDR1 ) , .A2 ( ctmn_16562_CDR1 ) , 
    .A3 ( ctmn_16567_CDR1 ) , .A4 ( ctmn_16572_CDR1 ) , 
    .ZN ( \u_folded_mac/op_a [0] ) ) ;
OAI221_X1 ctmi_19737 ( .B1 ( ctmn_15558 ) , .B2 ( ctmn_16519 ) , 
    .C1 ( phfnn_1589 ) , .C2 ( ctmn_16545 ) , .A ( ctmn_16556_CDR1 ) , 
    .ZN ( ctmn_16557_CDR1 ) ) ;
OAI221_X1 \DP_OP_397_376_58205_J1/ctmi_20362 ( 
    .B1 ( \u_folded_mac/op_w [2] ) , .B2 ( phfnn_1827 ) , 
    .C1 ( \DP_OP_397_376_58205_J1/ctmn_16717 ) , 
    .C2 ( \u_folded_mac/op_w [3] ) , 
    .A ( \DP_OP_397_376_58205_J1/ctmn_16728 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16729 ) ) ;
NOR3_X1 ctmi_19739 ( .A1 ( ctmn_16524_CDR1 ) , .A2 ( ctmn_16529_CDR1 ) , 
    .A3 ( ctmn_16544_CDR1 ) , .ZN ( ctmn_16545 ) ) ;
NAND4_X1 ctmi_19740 ( .A1 ( ctmn_16520_CDR1 ) , .A2 ( ctmn_16521_CDR1 ) , 
    .A3 ( ctmn_16522_CDR1 ) , .A4 ( ctmn_16523 ) , .ZN ( ctmn_16524_CDR1 ) ) ;
AOI22_X1 ctmi_19741 ( .A1 ( \u_shift_reg/lb3_q[4][1] [0] ) , 
    .A2 ( ctmn_15672 ) , .B1 ( \u_shift_reg/lb3_q[3][1] [0] ) , 
    .B2 ( phfnn_1652 ) , .ZN ( ctmn_16520_CDR1 ) ) ;
AOI22_X1 ctmi_19742 ( .A1 ( \u_shift_reg/lb3_q[6][0] [0] ) , 
    .A2 ( phfnn_1660 ) , .B1 ( \u_shift_reg/lb3_q[4][0] [0] ) , 
    .B2 ( phfnn_1709 ) , .ZN ( ctmn_16521_CDR1 ) ) ;
AOI22_X1 ctmi_19743 ( .A1 ( \u_shift_reg/lb3_q[4][2] [0] ) , 
    .A2 ( phfnn_1710 ) , .B1 ( \u_shift_reg/lb3_q[3][0] [0] ) , 
    .B2 ( phfnn_1651 ) , .ZN ( ctmn_16522_CDR1 ) ) ;
AOI22_X1 ctmi_19744 ( .A1 ( \u_shift_reg/lb3_q[1][4] [0] ) , 
    .A2 ( phfnn_1696 ) , .B1 ( \u_shift_reg/lb3_q[5][4] [0] ) , 
    .B2 ( phfnn_1693 ) , .ZN ( ctmn_16523 ) ) ;
NAND4_X1 ctmi_19745 ( .A1 ( ctmn_16525_CDR1 ) , .A2 ( ctmn_16526_CDR1 ) , 
    .A3 ( ctmn_16527_CDR1 ) , .A4 ( ctmn_16528_CDR1 ) , 
    .ZN ( ctmn_16529_CDR1 ) ) ;
AOI22_X1 ctmi_19746 ( .A1 ( \u_shift_reg/lb3_q[3][4] [0] ) , 
    .A2 ( phfnn_1650 ) , .B1 ( \u_shift_reg/lb3_q[5][1] [0] ) , 
    .B2 ( ctmn_15400 ) , .ZN ( ctmn_16525_CDR1 ) ) ;
AOI22_X1 ctmi_19747 ( .A1 ( \u_shift_reg/lb3_q[6][1] [0] ) , 
    .A2 ( phfnn_1659 ) , .B1 ( \u_shift_reg/lb3_q[2][0] [0] ) , 
    .B2 ( ctmn_15341 ) , .ZN ( ctmn_16526_CDR1 ) ) ;
AOI22_X1 ctmi_19748 ( .A1 ( \u_shift_reg/lb3_q[7][0] [0] ) , 
    .A2 ( phfnn_1677 ) , .B1 ( \u_shift_reg/lb3_q[7][1] [0] ) , 
    .B2 ( phfnn_1674 ) , .ZN ( ctmn_16527_CDR1 ) ) ;
AOI22_X1 ctmi_19749 ( .A1 ( \u_shift_reg/lb3_q[7][2] [0] ) , 
    .A2 ( phfnn_1675 ) , .B1 ( \u_shift_reg/lb3_q[6][2] [0] ) , 
    .B2 ( phfnn_1661 ) , .ZN ( ctmn_16528_CDR1 ) ) ;
NAND4_X1 ctmi_19750 ( .A1 ( ctmn_16530_CDR1 ) , .A2 ( ctmn_16531_CDR1 ) , 
    .A3 ( ctmn_16537_CDR1 ) , .A4 ( ctmn_16543_CDR1 ) , 
    .ZN ( ctmn_16544_CDR1 ) ) ;
AOI22_X1 ctmi_19751 ( .A1 ( \u_shift_reg/lb3_q[0][2] [0] ) , 
    .A2 ( ctmn_15481 ) , .B1 ( \u_shift_reg/lb3_q[2][4] [0] ) , 
    .B2 ( HFSNET_5 ) , .ZN ( ctmn_16530_CDR1 ) ) ;
AOI22_X1 ctmi_19752 ( .A1 ( \u_shift_reg/lb3_q[5][2] [0] ) , 
    .A2 ( phfnn_1732 ) , .B1 ( \u_shift_reg/lb3_q[5][0] [0] ) , 
    .B2 ( ctmn_15382 ) , .ZN ( ctmn_16531_CDR1 ) ) ;
AOI221_X1 ctmi_19753 ( .B1 ( \u_shift_reg/lb3_q[6][4] [0] ) , 
    .B2 ( phfnn_1662 ) , .C1 ( \u_shift_reg/lb3_q[2][3] [0] ) , 
    .C2 ( HFSNET_3 ) , .A ( ctmn_16536_CDR1 ) , .ZN ( ctmn_16537_CDR1 ) ) ;
NAND4_X1 ctmi_19754 ( .A1 ( ctmn_16532_CDR1 ) , .A2 ( ctmn_16533_CDR1 ) , 
    .A3 ( ctmn_16534_CDR1 ) , .A4 ( ctmn_16535_CDR1 ) , 
    .ZN ( ctmn_16536_CDR1 ) ) ;
AOI22_X1 ctmi_19755 ( .A1 ( \u_shift_reg/lb3_q[7][3] [0] ) , 
    .A2 ( phfnn_1678 ) , .B1 ( phfnn_1700 ) , 
    .B2 ( \u_shift_reg/lb3_q[0][0] [0] ) , .ZN ( ctmn_16532_CDR1 ) ) ;
AOI22_X1 ctmi_19756 ( .A1 ( \u_shift_reg/lb3_q[2][2] [0] ) , 
    .A2 ( ctmn_15459 ) , .B1 ( \u_shift_reg/lb3_q[0][1] [0] ) , 
    .B2 ( phfnn_1701 ) , .ZN ( ctmn_16533_CDR1 ) ) ;
AOI22_X1 ctmi_19757 ( .A1 ( \u_shift_reg/lb3_q[6][3] [0] ) , 
    .A2 ( phfnn_1663 ) , .B1 ( \u_shift_reg/lb3_q[7][4] [0] ) , 
    .B2 ( phfnn_1676 ) , .ZN ( ctmn_16534_CDR1 ) ) ;
AOI22_X1 ctmi_19758 ( .A1 ( \u_shift_reg/lb3_q[4][3] [0] ) , 
    .A2 ( phfnn_1708 ) , .B1 ( \u_shift_reg/lb3_q[2][1] [0] ) , 
    .B2 ( ctmn_15357 ) , .ZN ( ctmn_16535_CDR1 ) ) ;
AOI221_X1 ctmi_19759 ( .B1 ( \u_shift_reg/lb3_q[1][0] [0] ) , 
    .B2 ( phfnn_1745 ) , .C1 ( \u_shift_reg/lb3_q[1][1] [0] ) , 
    .C2 ( ctmn_15409 ) , .A ( ctmn_16542_CDR1 ) , .ZN ( ctmn_16543_CDR1 ) ) ;
NAND4_X1 ctmi_19760 ( .A1 ( ctmn_16538_CDR1 ) , .A2 ( ctmn_16539_CDR1 ) , 
    .A3 ( ctmn_16540_CDR1 ) , .A4 ( ctmn_16541_CDR1 ) , 
    .ZN ( ctmn_16542_CDR1 ) ) ;
AOI22_X1 ctmi_19761 ( .A1 ( \u_shift_reg/lb3_q[1][2] [0] ) , 
    .A2 ( HFSNET_16 ) , .B1 ( \u_shift_reg/lb3_q[4][4] [0] ) , 
    .B2 ( ctmn_15389 ) , .ZN ( ctmn_16538_CDR1 ) ) ;
AOI22_X1 ctmi_19762 ( .A1 ( \u_shift_reg/lb3_q[5][3] [0] ) , 
    .A2 ( ctmn_15369 ) , .B1 ( \u_shift_reg/lb3_q[3][3] [0] ) , 
    .B2 ( phfnn_1632 ) , .ZN ( ctmn_16539_CDR1 ) ) ;
AOI22_X1 ctmi_19763 ( .A1 ( \u_shift_reg/lb3_q[1][3] [0] ) , 
    .A2 ( phfnn_1694 ) , .B1 ( \u_shift_reg/lb3_q[0][4] [0] ) , 
    .B2 ( phfnn_1702 ) , .ZN ( ctmn_16540_CDR1 ) ) ;
AOI22_X1 ctmi_19764 ( .A1 ( \u_shift_reg/lb3_q[0][3] [0] ) , 
    .A2 ( ctmn_15475 ) , .B1 ( \u_shift_reg/lb3_q[3][2] [0] ) , 
    .B2 ( HFSNET_12 ) , .ZN ( ctmn_16541_CDR1 ) ) ;
AOI22_X1 ctmi_19765 ( .A1 ( phfnn_1622 ) , .A2 ( ctmn_16550 ) , 
    .B1 ( ctmn_16555 ) , .B2 ( phfnn_1623 ) , .ZN ( ctmn_16556_CDR1 ) ) ;
NAND4_X1 ctmi_19766 ( .A1 ( ctmn_16546_CDR1 ) , .A2 ( ctmn_16547_CDR1 ) , 
    .A3 ( ctmn_16548_CDR1 ) , .A4 ( ctmn_16549_CDR1 ) , .ZN ( ctmn_16550 ) ) ;
AOI22_X1 ctmi_19767 ( .A1 ( phfnn_1619 ) , .A2 ( \gap_sum[0] [6] ) , 
    .B1 ( \gap_sum[1] [6] ) , .B2 ( ctmn_15332 ) , .ZN ( ctmn_16546_CDR1 ) ) ;
AOI22_X1 ctmi_19768 ( .A1 ( \gap_sum[6] [6] ) , .A2 ( ctmn_15319 ) , 
    .B1 ( \gap_sum[5] [6] ) , .B2 ( phfnn_1618 ) , .ZN ( ctmn_16547_CDR1 ) ) ;
AOI22_X1 ctmi_19769 ( .A1 ( \gap_sum[2] [6] ) , .A2 ( ctmn_15339 ) , 
    .B1 ( ctmn_15315 ) , .B2 ( \gap_sum[3] [6] ) , .ZN ( ctmn_16548_CDR1 ) ) ;
AOI22_X1 ctmi_19770 ( .A1 ( \gap_sum[4] [6] ) , .A2 ( ctmn_15329 ) , 
    .B1 ( ctmn_15322 ) , .B2 ( \gap_sum[7] [6] ) , .ZN ( ctmn_16549_CDR1 ) ) ;
NAND4_X1 ctmi_19771 ( .A1 ( ctmn_16551_CDR1 ) , .A2 ( ctmn_16552_CDR1 ) , 
    .A3 ( ctmn_16553_CDR1 ) , .A4 ( ctmn_16554_CDR1 ) , .ZN ( ctmn_16555 ) ) ;
AOI22_X1 ctmi_19772 ( .A1 ( \gap_sum[9] [6] ) , .A2 ( ctmn_15332 ) , 
    .B1 ( \gap_sum[10] [6] ) , .B2 ( ctmn_15339 ) , .ZN ( ctmn_16551_CDR1 ) ) ;
AOI22_X1 ctmi_19773 ( .A1 ( \gap_sum[14] [6] ) , .A2 ( ctmn_15319 ) , 
    .B1 ( \gap_sum[12] [6] ) , .B2 ( ctmn_15329 ) , .ZN ( ctmn_16552_CDR1 ) ) ;
AOI22_X1 ctmi_19774 ( .A1 ( ctmn_15315 ) , .A2 ( \gap_sum[11] [6] ) , 
    .B1 ( ctmn_15322 ) , .B2 ( \gap_sum[15] [6] ) , .ZN ( ctmn_16553_CDR1 ) ) ;
AOI22_X1 ctmi_19775 ( .A1 ( \gap_sum[13] [6] ) , .A2 ( phfnn_1618 ) , 
    .B1 ( phfnn_1619 ) , .B2 ( \gap_sum[8] [6] ) , .ZN ( ctmn_16554_CDR1 ) ) ;
NAND4_X1 ctmi_19776 ( .A1 ( ctmn_16558_CDR1 ) , .A2 ( ctmn_16559_CDR1 ) , 
    .A3 ( ctmn_16560_CDR1 ) , .A4 ( ctmn_16561_CDR1 ) , 
    .ZN ( ctmn_16562_CDR1 ) ) ;
AOI22_X1 ctmi_19777 ( .A1 ( \u_shift_reg/lb2_q[3][1] [0] ) , 
    .A2 ( ctmn_15553 ) , .B1 ( \u_shift_reg/lb2_q[3][2] [0] ) , 
    .B2 ( ctmn_15573 ) , .ZN ( ctmn_16558_CDR1 ) ) ;
AOI22_X1 ctmi_19778 ( .A1 ( \u_shift_reg/lb2_q[2][3] [0] ) , 
    .A2 ( ctmn_15642 ) , .B1 ( \u_shift_reg/lb2_q[2][4] [0] ) , 
    .B2 ( phfnn_1715 ) , .ZN ( ctmn_16559_CDR1 ) ) ;
AOI22_X1 ctmi_19779 ( .A1 ( \u_shift_reg/lb2_q[2][2] [0] ) , 
    .A2 ( ctmn_15753 ) , .B1 ( \u_shift_reg/lb2_q[1][3] [0] ) , 
    .B2 ( ctmn_15644 ) , .ZN ( ctmn_16560_CDR1 ) ) ;
AOI22_X1 ctmi_19780 ( .A1 ( \u_shift_reg/lb2_q[0][4] [0] ) , 
    .A2 ( ctmn_15737 ) , .B1 ( \u_shift_reg/lb2_q[2][1] [0] ) , 
    .B2 ( ctmn_15728 ) , .ZN ( ctmn_16561_CDR1 ) ) ;
NAND4_X1 ctmi_19781 ( .A1 ( ctmn_16563_CDR1 ) , .A2 ( ctmn_16564_CDR1 ) , 
    .A3 ( ctmn_16565 ) , .A4 ( ctmn_16566 ) , .ZN ( ctmn_16567_CDR1 ) ) ;
AOI22_X1 ctmi_19782 ( .A1 ( \u_shift_reg/lb2_q[0][1] [0] ) , 
    .A2 ( phfnn_1704 ) , .B1 ( \u_shift_reg/lb2_q[0][3] [0] ) , 
    .B2 ( phfnn_1705 ) , .ZN ( ctmn_16563_CDR1 ) ) ;
AOI22_X1 ctmi_19783 ( .A1 ( \u_shift_reg/lb2_q[0][2] [0] ) , 
    .A2 ( phfnn_1706 ) , .B1 ( \u_shift_reg/lb2_q[2][0] [0] ) , 
    .B2 ( ctmn_15628 ) , .ZN ( ctmn_16564_CDR1 ) ) ;
AOI22_X1 ctmi_19784 ( .A1 ( \u_shift_reg/lb2_q[0][0] [0] ) , 
    .A2 ( phfnn_1703 ) , .B1 ( \u_shift_reg/lb2_q[1][2] [0] ) , 
    .B2 ( ctmn_15520 ) , .ZN ( ctmn_16565 ) ) ;
AOI22_X1 ctmi_19785 ( .A1 ( \u_shift_reg/lb2_q[1][0] [0] ) , 
    .A2 ( ctmn_15551 ) , .B1 ( \u_shift_reg/lb2_q[1][1] [0] ) , 
    .B2 ( ctmn_15640 ) , .ZN ( ctmn_16566 ) ) ;
NAND4_X1 ctmi_19786 ( .A1 ( ctmn_16568 ) , .A2 ( ctmn_16569_CDR1 ) , 
    .A3 ( ctmn_16570_CDR1 ) , .A4 ( ctmn_16571_CDR1 ) , 
    .ZN ( ctmn_16572_CDR1 ) ) ;
AOI22_X1 ctmi_19787 ( .A1 ( \u_shift_reg/lb2_q[3][0] [0] ) , 
    .A2 ( ctmn_15571 ) , .B1 ( \u_shift_reg/lb1_q[0] [0] ) , 
    .B2 ( ctmn_15539 ) , .ZN ( ctmn_16568 ) ) ;
AOI22_X1 ctmi_19788 ( .A1 ( \u_shift_reg/lb1_q[4] [0] ) , .A2 ( phfnn_1644 ) , 
    .B1 ( \u_shift_reg/lb1_q[3] [0] ) , .B2 ( phfnn_1645 ) , 
    .ZN ( ctmn_16569_CDR1 ) ) ;
AOI22_X1 ctmi_19789 ( .A1 ( \u_shift_reg/lb1_q[1] [0] ) , .A2 ( phfnn_1646 ) , 
    .B1 ( \u_shift_reg/lb1_q[2] [0] ) , .B2 ( ctmn_15606 ) , 
    .ZN ( ctmn_16570_CDR1 ) ) ;
AOI22_X1 ctmi_19790 ( .A1 ( \u_shift_reg/lb2_q[3][3] [0] ) , 
    .A2 ( ctmn_15637 ) , .B1 ( \u_shift_reg/lb2_q[3][4] [0] ) , 
    .B2 ( phfnn_1681 ) , .ZN ( ctmn_16571_CDR1 ) ) ;
AOI22_X1 ctmi_19911 ( .A1 ( ctmn_14929 ) , .A2 ( \gap_sum[5] [1] ) , 
    .B1 ( HFSNET_28 ) , .B2 ( \gap_sum[4] [1] ) , .ZN ( ctmn_16680 ) ) ;
AOI22_X1 ctmi_19912 ( .A1 ( HFSNET_29 ) , .A2 ( \gap_sum[7] [1] ) , 
    .B1 ( ctmn_14923 ) , .B2 ( \gap_sum[6] [1] ) , .ZN ( ctmn_16681 ) ) ;
OR2_X1 ctmi_19913 ( .A1 ( ctmn_16687_CDR1 ) , .A2 ( ctmn_16692_CDR1 ) , 
    .ZN ( \u_folded_mac/N85 ) ) ;
NAND4_X1 ctmi_19914 ( .A1 ( ctmn_16683 ) , .A2 ( ctmn_16684_CDR1 ) , 
    .A3 ( ctmn_16685_CDR1 ) , .A4 ( ctmn_16686_CDR1 ) , 
    .ZN ( ctmn_16687_CDR1 ) ) ;
AOI22_X1 ctmi_19915 ( .A1 ( HFSNET_8 ) , .A2 ( \gap_sum[8] [0] ) , 
    .B1 ( HFSNET_9 ) , .B2 ( \gap_sum[9] [0] ) , .ZN ( ctmn_16683 ) ) ;
AOI22_X1 ctmi_19916 ( .A1 ( HFSNET_23 ) , .A2 ( \gap_sum[15] [0] ) , 
    .B1 ( HFSNET_13 ) , .B2 ( \gap_sum[10] [0] ) , .ZN ( ctmn_16684_CDR1 ) ) ;
AOI22_X1 ctmi_19917 ( .A1 ( ctmn_14961 ) , .A2 ( \gap_sum[14] [0] ) , 
    .B1 ( ctmn_14941 ) , .B2 ( \gap_sum[12] [0] ) , .ZN ( ctmn_16685_CDR1 ) ) ;
AOI22_X1 ctmi_19918 ( .A1 ( ctmn_14936 ) , .A2 ( \gap_sum[11] [0] ) , 
    .B1 ( ctmn_14964 ) , .B2 ( \gap_sum[13] [0] ) , .ZN ( ctmn_16686_CDR1 ) ) ;
NAND4_X1 ctmi_19919 ( .A1 ( ctmn_16688 ) , .A2 ( ctmn_16689_CDR1 ) , 
    .A3 ( ctmn_16690_CDR1 ) , .A4 ( ctmn_16691 ) , .ZN ( ctmn_16692_CDR1 ) ) ;
AOI22_X1 ctmi_19920 ( .A1 ( HFSNET_21 ) , .A2 ( \gap_sum[1] [0] ) , 
    .B1 ( HFSNET_25 ) , .B2 ( \gap_sum[0] [0] ) , .ZN ( ctmn_16688 ) ) ;
AOI22_X1 ctmi_19921 ( .A1 ( ctmn_14929 ) , .A2 ( \gap_sum[5] [0] ) , 
    .B1 ( ctmn_14939 ) , .B2 ( \gap_sum[3] [0] ) , .ZN ( ctmn_16689_CDR1 ) ) ;
AOI22_X1 ctmi_19922 ( .A1 ( ctmn_14966 ) , .A2 ( \gap_sum[2] [0] ) , 
    .B1 ( HFSNET_28 ) , .B2 ( \gap_sum[4] [0] ) , .ZN ( ctmn_16690_CDR1 ) ) ;
AOI22_X1 ctmi_19923 ( .A1 ( HFSNET_29 ) , .A2 ( \gap_sum[7] [0] ) , 
    .B1 ( ctmn_14923 ) , .B2 ( \gap_sum[6] [0] ) , .ZN ( ctmn_16691 ) ) ;
AND2_X1 ctmi_19938 ( .A1 ( HFSNET_52 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][2] [3] ) , .ZN ( \u_shift_reg/N137 ) ) ;
AND2_X1 ctmi_19939 ( .A1 ( HFSNET_52 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][2] [2] ) , .ZN ( \u_shift_reg/N138 ) ) ;
AND2_X1 ctmi_19940 ( .A1 ( HFSNET_55 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][2] [1] ) , .ZN ( \u_shift_reg/N139 ) ) ;
AND2_X1 ctmi_19941 ( .A1 ( HFSNET_55 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][2] [0] ) , .ZN ( \u_shift_reg/N140 ) ) ;
AND2_X1 ctmi_19942 ( .A1 ( HFSNET_59 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][1] [6] ) , .ZN ( \u_shift_reg/N141 ) ) ;
AND2_X1 ctmi_19943 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][1] [5] ) , .ZN ( \u_shift_reg/N143 ) ) ;
AND2_X1 ctmi_19944 ( .A1 ( HFSNET_58 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][1] [4] ) , .ZN ( \u_shift_reg/N144 ) ) ;
AND2_X1 ctmi_19945 ( .A1 ( HFSNET_52 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][1] [3] ) , .ZN ( \u_shift_reg/N145 ) ) ;
AND2_X1 ctmi_19946 ( .A1 ( HFSNET_52 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][1] [2] ) , .ZN ( \u_shift_reg/N146 ) ) ;
AND2_X1 ctmi_19947 ( .A1 ( HFSNET_55 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][1] [1] ) , .ZN ( \u_shift_reg/N147 ) ) ;
AND2_X1 ctmi_19948 ( .A1 ( HFSNET_55 ) , 
    .A2 ( \u_shift_reg/lb2_q[1][1] [0] ) , .ZN ( \u_shift_reg/N148 ) ) ;
AND2_X1 ctmi_19949 ( .A1 ( HFSNET_50 ) , .A2 ( \u_folded_mac/trk1_q[0] [6] ) , 
    .ZN ( \u_shift_reg/N149 ) ) ;
AND2_X1 ctmi_19950 ( .A1 ( HFSNET_50 ) , .A2 ( \u_folded_mac/trk1_q[0] [5] ) , 
    .ZN ( \u_shift_reg/N150 ) ) ;
AND2_X1 ctmi_19951 ( .A1 ( HFSNET_50 ) , .A2 ( \u_folded_mac/trk1_q[0] [4] ) , 
    .ZN ( \u_shift_reg/N151 ) ) ;
NOR2_X1 ctmi_19952 ( .A1 ( ctmn_15038 ) , .A2 ( HFSNET_47 ) , 
    .ZN ( \u_shift_reg/N152 ) ) ;
NOR2_X1 ctmi_19953 ( .A1 ( copt_net_1931 ) , .A2 ( HFSNET_47 ) , 
    .ZN ( \u_shift_reg/N153 ) ) ;
AND2_X1 ctmi_19954 ( .A1 ( HFSNET_50 ) , .A2 ( \u_folded_mac/trk1_q[0] [1] ) , 
    .ZN ( \u_shift_reg/N154 ) ) ;
NOR2_X1 ctmi_19955 ( .A1 ( ctmn_15065 ) , .A2 ( HFSNET_47 ) , 
    .ZN ( \u_shift_reg/N155 ) ) ;
AND2_X1 ctmi_19956 ( .A1 ( HFSNET_54 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][4] [6] ) , .ZN ( \u_shift_reg/N156 ) ) ;
AND2_X1 ctmi_19957 ( .A1 ( HFSNET_57 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][4] [5] ) , .ZN ( \u_shift_reg/N157 ) ) ;
AND2_X1 ctmi_19958 ( .A1 ( HFSNET_58 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][4] [4] ) , .ZN ( \u_shift_reg/N158 ) ) ;
AND2_X1 ctmi_19959 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][4] [3] ) , .ZN ( \u_shift_reg/N159 ) ) ;
AND2_X1 ctmi_19960 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][4] [2] ) , .ZN ( \u_shift_reg/N160 ) ) ;
AND2_X1 ctmi_19961 ( .A1 ( HFSNET_55 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][4] [1] ) , .ZN ( \u_shift_reg/N161 ) ) ;
AND2_X1 ctmi_19962 ( .A1 ( HFSNET_57 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][4] [0] ) , .ZN ( \u_shift_reg/N162 ) ) ;
AND2_X1 ctmi_19963 ( .A1 ( HFSNET_56 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][3] [6] ) , .ZN ( \u_shift_reg/N163 ) ) ;
AND2_X1 ctmi_19964 ( .A1 ( HFSNET_57 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][3] [5] ) , .ZN ( \u_shift_reg/N164 ) ) ;
AND2_X1 ctmi_19965 ( .A1 ( HFSNET_56 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][3] [4] ) , .ZN ( \u_shift_reg/N165 ) ) ;
AND2_X1 ctmi_19966 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][3] [3] ) , .ZN ( \u_shift_reg/N166 ) ) ;
AND2_X1 ctmi_19967 ( .A1 ( HFSNET_53 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][3] [2] ) , .ZN ( \u_shift_reg/N167 ) ) ;
AND2_X1 ctmi_19968 ( .A1 ( HFSNET_55 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][3] [1] ) , .ZN ( \u_shift_reg/N168 ) ) ;
AND2_X1 ctmi_19969 ( .A1 ( HFSNET_55 ) , .A2 ( copt_net_1936 ) , 
    .ZN ( \u_shift_reg/N169 ) ) ;
AND2_X1 ctmi_19970 ( .A1 ( HFSNET_56 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][2] [6] ) , .ZN ( \u_shift_reg/N170 ) ) ;
AND2_X1 ctmi_19971 ( .A1 ( HFSNET_57 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][2] [5] ) , .ZN ( \u_shift_reg/N171 ) ) ;
AND2_X1 ctmi_19972 ( .A1 ( HFSNET_56 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][2] [4] ) , .ZN ( \u_shift_reg/N172 ) ) ;
AND2_X1 ctmi_19973 ( .A1 ( HFSNET_52 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][2] [3] ) , .ZN ( \u_shift_reg/N173 ) ) ;
AND2_X1 ctmi_19974 ( .A1 ( HFSNET_55 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][2] [2] ) , .ZN ( \u_shift_reg/N174 ) ) ;
AND2_X1 ctmi_19975 ( .A1 ( HFSNET_55 ) , .A2 ( ropt_net_1944 ) , 
    .ZN ( \u_shift_reg/N175 ) ) ;
AND2_X1 ctmi_19976 ( .A1 ( HFSNET_55 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][2] [0] ) , .ZN ( \u_shift_reg/N176 ) ) ;
AND2_X1 ctmi_19977 ( .A1 ( HFSNET_56 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][1] [6] ) , .ZN ( \u_shift_reg/N177 ) ) ;
AND2_X1 ctmi_19978 ( .A1 ( HFSNET_57 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][1] [5] ) , .ZN ( \u_shift_reg/N178 ) ) ;
AND2_X1 ctmi_19979 ( .A1 ( HFSNET_56 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][1] [4] ) , .ZN ( \u_shift_reg/N179 ) ) ;
AND2_X1 ctmi_19980 ( .A1 ( HFSNET_52 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][1] [3] ) , .ZN ( \u_shift_reg/N180 ) ) ;
AND2_X1 ctmi_19981 ( .A1 ( HFSNET_55 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][1] [2] ) , .ZN ( \u_shift_reg/N181 ) ) ;
AND2_X1 ctmi_19982 ( .A1 ( HFSNET_55 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][1] [1] ) , .ZN ( \u_shift_reg/N182 ) ) ;
AND2_X1 ctmi_19983 ( .A1 ( HFSNET_55 ) , 
    .A2 ( \u_shift_reg/lb2_q[0][1] [0] ) , .ZN ( \u_shift_reg/N183 ) ) ;
AND2_X1 ctmi_19984 ( .A1 ( \u_fsm/N8 ) , .A2 ( ctmn_15291 ) , 
    .ZN ( \u_shift_reg/N284 ) ) ;
AND2_X1 ctmi_19997 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][3] [6] ) , .ZN ( \u_shift_reg/N199 ) ) ;
AND2_X1 ctmi_19998 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][3] [5] ) , .ZN ( \u_shift_reg/N200 ) ) ;
AND2_X1 ctmi_19999 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][3] [4] ) , .ZN ( \u_shift_reg/N201 ) ) ;
AND2_X1 ctmi_20000 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][3] [3] ) , .ZN ( \u_shift_reg/N202 ) ) ;
AND2_X1 ctmi_20001 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][3] [2] ) , .ZN ( \u_shift_reg/N203 ) ) ;
AND2_X1 ctmi_20002 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][3] [1] ) , .ZN ( \u_shift_reg/N204 ) ) ;
AND2_X1 ctmi_20003 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][3] [0] ) , .ZN ( \u_shift_reg/N205 ) ) ;
AND2_X1 ctmi_20004 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][2] [6] ) , .ZN ( \u_shift_reg/N206 ) ) ;
AND2_X1 ctmi_20005 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][2] [5] ) , .ZN ( \u_shift_reg/N207 ) ) ;
AND2_X1 ctmi_20006 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][2] [4] ) , .ZN ( \u_shift_reg/N208 ) ) ;
AND2_X1 ctmi_20007 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][2] [3] ) , .ZN ( \u_shift_reg/N209 ) ) ;
AND2_X1 ctmi_20008 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][2] [2] ) , .ZN ( \u_shift_reg/N210 ) ) ;
AND2_X1 ctmi_20009 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][2] [1] ) , .ZN ( \u_shift_reg/N211 ) ) ;
AND2_X1 ctmi_20010 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][2] [0] ) , .ZN ( \u_shift_reg/N212 ) ) ;
AND2_X1 ctmi_20011 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][1] [6] ) , .ZN ( \u_shift_reg/N213 ) ) ;
AND2_X1 ctmi_20012 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][1] [5] ) , .ZN ( \u_shift_reg/N214 ) ) ;
AND2_X1 ctmi_20013 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][1] [4] ) , .ZN ( \u_shift_reg/N215 ) ) ;
AND2_X1 ctmi_20014 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][1] [3] ) , .ZN ( \u_shift_reg/N216 ) ) ;
AND2_X1 ctmi_20015 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][1] [2] ) , .ZN ( \u_shift_reg/N217 ) ) ;
AND2_X1 ctmi_20016 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][1] [1] ) , .ZN ( \u_shift_reg/N218 ) ) ;
AND2_X1 ctmi_20017 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[7][1] [0] ) , .ZN ( \u_shift_reg/N219 ) ) ;
AND2_X1 ctmi_20018 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[6] [6] ) , .ZN ( \u_shift_reg/N220 ) ) ;
AND2_X1 ctmi_20019 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[6] [5] ) , .ZN ( \u_shift_reg/N221 ) ) ;
AND2_X1 ctmi_20020 ( .A1 ( HFSNET_49 ) , .A2 ( copt_net_1925 ) , 
    .ZN ( \u_shift_reg/N222 ) ) ;
AND2_X1 ctmi_20021 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[6] [3] ) , .ZN ( \u_shift_reg/N223 ) ) ;
AND2_X1 ctmi_20022 ( .A1 ( HFSNET_48 ) , .A2 ( \u_folded_mac/trk2_q[6] [2] ) , 
    .ZN ( \u_shift_reg/N224 ) ) ;
AND2_X1 ctmi_20023 ( .A1 ( HFSNET_48 ) , .A2 ( \u_folded_mac/trk2_q[6] [1] ) , 
    .ZN ( \u_shift_reg/N225 ) ) ;
AND2_X1 ctmi_20024 ( .A1 ( HFSNET_49 ) , .A2 ( copt_net_1928 ) , 
    .ZN ( \u_shift_reg/N226 ) ) ;
AND2_X1 ctmi_20025 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][4] [6] ) , .ZN ( \u_shift_reg/N227 ) ) ;
AND2_X1 ctmi_20026 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][4] [5] ) , .ZN ( \u_shift_reg/N228 ) ) ;
AND2_X1 ctmi_20027 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][4] [4] ) , .ZN ( \u_shift_reg/N229 ) ) ;
AND2_X1 ctmi_20028 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][4] [3] ) , .ZN ( \u_shift_reg/N230 ) ) ;
AND2_X1 ctmi_20029 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][4] [2] ) , .ZN ( \u_shift_reg/N231 ) ) ;
AND2_X1 ctmi_20030 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][4] [1] ) , .ZN ( \u_shift_reg/N232 ) ) ;
AND2_X1 ctmi_20031 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][4] [0] ) , .ZN ( \u_shift_reg/N233 ) ) ;
AND2_X1 ctmi_20032 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][3] [6] ) , .ZN ( \u_shift_reg/N234 ) ) ;
AND2_X1 ctmi_20033 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][3] [5] ) , .ZN ( \u_shift_reg/N235 ) ) ;
AND2_X1 ctmi_20034 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][3] [4] ) , .ZN ( \u_shift_reg/N236 ) ) ;
AND2_X1 ctmi_20035 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][3] [3] ) , .ZN ( \u_shift_reg/N237 ) ) ;
AND2_X1 ctmi_20036 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][3] [2] ) , .ZN ( \u_shift_reg/N238 ) ) ;
AND2_X1 ctmi_20037 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][3] [1] ) , .ZN ( \u_shift_reg/N239 ) ) ;
AND2_X1 ctmi_20038 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][3] [0] ) , .ZN ( \u_shift_reg/N240 ) ) ;
AND2_X1 ctmi_20039 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][2] [6] ) , .ZN ( \u_shift_reg/N241 ) ) ;
AND2_X1 ctmi_20040 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][2] [5] ) , .ZN ( \u_shift_reg/N242 ) ) ;
AND2_X1 ctmi_20041 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][2] [4] ) , .ZN ( \u_shift_reg/N243 ) ) ;
AND2_X1 ctmi_20042 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][2] [3] ) , .ZN ( \u_shift_reg/N244 ) ) ;
AND2_X1 ctmi_20043 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][2] [2] ) , .ZN ( \u_shift_reg/N245 ) ) ;
AND2_X1 ctmi_20044 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][2] [1] ) , .ZN ( \u_shift_reg/N246 ) ) ;
AND2_X1 ctmi_20045 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][2] [0] ) , .ZN ( \u_shift_reg/N247 ) ) ;
AND2_X1 ctmi_20046 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][1] [6] ) , .ZN ( \u_shift_reg/N248 ) ) ;
AND2_X1 ctmi_20047 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][1] [5] ) , .ZN ( \u_shift_reg/N249 ) ) ;
AND2_X1 ctmi_20048 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][1] [4] ) , .ZN ( \u_shift_reg/N250 ) ) ;
AND2_X1 ctmi_20049 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][1] [3] ) , .ZN ( \u_shift_reg/N251 ) ) ;
AND2_X1 ctmi_20050 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][1] [2] ) , .ZN ( \u_shift_reg/N252 ) ) ;
AND2_X1 ctmi_20051 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][1] [1] ) , .ZN ( \u_shift_reg/N253 ) ) ;
AND2_X1 ctmi_20052 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[6][1] [0] ) , .ZN ( \u_shift_reg/N254 ) ) ;
AND2_X1 ctmi_20053 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[5] [6] ) , .ZN ( \u_shift_reg/N255 ) ) ;
AND2_X1 ctmi_20054 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[5] [5] ) , .ZN ( \u_shift_reg/N256 ) ) ;
AND2_X1 ctmi_20055 ( .A1 ( HFSNET_49 ) , .A2 ( \u_folded_mac/trk2_q[5] [4] ) , 
    .ZN ( \u_shift_reg/N257 ) ) ;
AND2_X1 ctmi_20056 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[5] [3] ) , .ZN ( \u_shift_reg/N258 ) ) ;
AND2_X1 ctmi_20057 ( .A1 ( HFSNET_48 ) , .A2 ( copt_net_1927 ) , 
    .ZN ( \u_shift_reg/N259 ) ) ;
AND2_X1 ctmi_20058 ( .A1 ( HFSNET_49 ) , .A2 ( \u_folded_mac/trk2_q[5] [1] ) , 
    .ZN ( \u_shift_reg/N260 ) ) ;
AND2_X1 ctmi_20059 ( .A1 ( HFSNET_49 ) , .A2 ( \u_folded_mac/trk2_q[5] [0] ) , 
    .ZN ( \u_shift_reg/N261 ) ) ;
AND2_X1 ctmi_20060 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][4] [6] ) , .ZN ( \u_shift_reg/N262 ) ) ;
AND2_X1 ctmi_20061 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][4] [5] ) , .ZN ( \u_shift_reg/N263 ) ) ;
AND2_X1 ctmi_20062 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][4] [4] ) , .ZN ( \u_shift_reg/N264 ) ) ;
AND2_X1 ctmi_20063 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][4] [3] ) , .ZN ( \u_shift_reg/N265 ) ) ;
AND2_X1 ctmi_20064 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][4] [2] ) , .ZN ( \u_shift_reg/N266 ) ) ;
AND2_X1 ctmi_20065 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][4] [1] ) , .ZN ( \u_shift_reg/N267 ) ) ;
AND2_X1 ctmi_20066 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][4] [0] ) , .ZN ( \u_shift_reg/N268 ) ) ;
AND2_X1 ctmi_20067 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][3] [6] ) , .ZN ( \u_shift_reg/N269 ) ) ;
AND2_X1 ctmi_20068 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][3] [5] ) , .ZN ( \u_shift_reg/N270 ) ) ;
AND2_X1 ctmi_20069 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][3] [4] ) , .ZN ( \u_shift_reg/N271 ) ) ;
AND2_X1 ctmi_20070 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][3] [3] ) , .ZN ( \u_shift_reg/N272 ) ) ;
AND2_X1 ctmi_20071 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][3] [2] ) , .ZN ( \u_shift_reg/N273 ) ) ;
AND2_X1 ctmi_20072 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][3] [1] ) , .ZN ( \u_shift_reg/N274 ) ) ;
AND2_X1 ctmi_20073 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][3] [0] ) , .ZN ( \u_shift_reg/N275 ) ) ;
AND2_X1 ctmi_20074 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][2] [6] ) , .ZN ( \u_shift_reg/N276 ) ) ;
AND2_X1 ctmi_20075 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][2] [5] ) , .ZN ( \u_shift_reg/N277 ) ) ;
AND2_X1 ctmi_20076 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][2] [4] ) , .ZN ( \u_shift_reg/N278 ) ) ;
AND2_X1 ctmi_20077 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][2] [3] ) , .ZN ( \u_shift_reg/N279 ) ) ;
AND2_X1 ctmi_20078 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][2] [2] ) , .ZN ( \u_shift_reg/N280 ) ) ;
AND2_X1 ctmi_20079 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][2] [1] ) , .ZN ( \u_shift_reg/N281 ) ) ;
AND2_X1 ctmi_20080 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][2] [0] ) , .ZN ( \u_shift_reg/N282 ) ) ;
AND2_X1 ctmi_20081 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][1] [6] ) , .ZN ( \u_shift_reg/N283 ) ) ;
AND2_X1 ctmi_20082 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][1] [5] ) , .ZN ( \u_shift_reg/N285 ) ) ;
AND2_X1 ctmi_20083 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][1] [4] ) , .ZN ( \u_shift_reg/N286 ) ) ;
AND2_X1 ctmi_20084 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][1] [3] ) , .ZN ( \u_shift_reg/N287 ) ) ;
AND2_X1 ctmi_20085 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][1] [2] ) , .ZN ( \u_shift_reg/N288 ) ) ;
AND2_X1 ctmi_20086 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][1] [1] ) , .ZN ( \u_shift_reg/N289 ) ) ;
AND2_X1 ctmi_20087 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[5][1] [0] ) , .ZN ( \u_shift_reg/N290 ) ) ;
AND2_X1 ctmi_20088 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[4] [6] ) , .ZN ( \u_shift_reg/N291 ) ) ;
AND2_X1 ctmi_20089 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[4] [5] ) , .ZN ( \u_shift_reg/N292 ) ) ;
AND2_X1 ctmi_20090 ( .A1 ( HFSNET_49 ) , .A2 ( \u_folded_mac/trk2_q[4] [4] ) , 
    .ZN ( \u_shift_reg/N293 ) ) ;
AND2_X1 ctmi_20091 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[4] [3] ) , .ZN ( \u_shift_reg/N294 ) ) ;
AND2_X1 ctmi_20092 ( .A1 ( HFSNET_49 ) , .A2 ( copt_net_1926 ) , 
    .ZN ( \u_shift_reg/N295 ) ) ;
AND2_X1 ctmi_20093 ( .A1 ( HFSNET_49 ) , .A2 ( \u_folded_mac/trk2_q[4] [1] ) , 
    .ZN ( \u_shift_reg/N296 ) ) ;
AND2_X1 ctmi_20094 ( .A1 ( HFSNET_49 ) , .A2 ( \u_folded_mac/trk2_q[4] [0] ) , 
    .ZN ( \u_shift_reg/N297 ) ) ;
AND2_X1 ctmi_20095 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][4] [6] ) , .ZN ( \u_shift_reg/N298 ) ) ;
AND2_X1 ctmi_20096 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][4] [5] ) , .ZN ( \u_shift_reg/N299 ) ) ;
AND2_X1 ctmi_20097 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][4] [4] ) , .ZN ( \u_shift_reg/N300 ) ) ;
AND2_X1 ctmi_20098 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][4] [3] ) , .ZN ( \u_shift_reg/N301 ) ) ;
AND2_X1 ctmi_20099 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][4] [2] ) , .ZN ( \u_shift_reg/N302 ) ) ;
AND2_X1 ctmi_20100 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][4] [1] ) , .ZN ( \u_shift_reg/N303 ) ) ;
AND2_X1 ctmi_20101 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][4] [0] ) , .ZN ( \u_shift_reg/N304 ) ) ;
AND2_X1 ctmi_20102 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][3] [6] ) , .ZN ( \u_shift_reg/N305 ) ) ;
AND2_X1 ctmi_20103 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][3] [5] ) , .ZN ( \u_shift_reg/N306 ) ) ;
AND2_X1 ctmi_20104 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][3] [4] ) , .ZN ( \u_shift_reg/N307 ) ) ;
AND2_X1 ctmi_20105 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][3] [3] ) , .ZN ( \u_shift_reg/N308 ) ) ;
AND2_X1 ctmi_20106 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][3] [2] ) , .ZN ( \u_shift_reg/N309 ) ) ;
AND2_X1 ctmi_20107 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][3] [1] ) , .ZN ( \u_shift_reg/N310 ) ) ;
AND2_X1 ctmi_20108 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][3] [0] ) , .ZN ( \u_shift_reg/N311 ) ) ;
AND2_X1 ctmi_20109 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][2] [6] ) , .ZN ( \u_shift_reg/N312 ) ) ;
AND2_X1 ctmi_20110 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][2] [5] ) , .ZN ( \u_shift_reg/N313 ) ) ;
AND2_X1 ctmi_20111 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][2] [4] ) , .ZN ( \u_shift_reg/N314 ) ) ;
AND2_X1 ctmi_20112 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][2] [3] ) , .ZN ( \u_shift_reg/N315 ) ) ;
AND2_X1 ctmi_20113 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][2] [2] ) , .ZN ( \u_shift_reg/N316 ) ) ;
AND2_X1 ctmi_20114 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][2] [1] ) , .ZN ( \u_shift_reg/N317 ) ) ;
AND2_X1 ctmi_20115 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][2] [0] ) , .ZN ( \u_shift_reg/N318 ) ) ;
AND2_X1 ctmi_20116 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][1] [6] ) , .ZN ( \u_shift_reg/N319 ) ) ;
AND2_X1 ctmi_20117 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][1] [5] ) , .ZN ( \u_shift_reg/N320 ) ) ;
AND2_X1 ctmi_20118 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][1] [4] ) , .ZN ( \u_shift_reg/N321 ) ) ;
AND2_X1 ctmi_20119 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][1] [3] ) , .ZN ( \u_shift_reg/N322 ) ) ;
AND2_X1 ctmi_20120 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][1] [2] ) , .ZN ( \u_shift_reg/N323 ) ) ;
AND2_X1 ctmi_20121 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][1] [1] ) , .ZN ( \u_shift_reg/N324 ) ) ;
AND2_X1 ctmi_20122 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[4][1] [0] ) , .ZN ( \u_shift_reg/N325 ) ) ;
AND2_X1 ctmi_20123 ( .A1 ( HFSNET_48 ) , .A2 ( \u_folded_mac/trk2_q[3] [6] ) , 
    .ZN ( \u_shift_reg/N326 ) ) ;
AND2_X1 ctmi_20124 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[3] [5] ) , .ZN ( \u_shift_reg/N327 ) ) ;
AND2_X1 ctmi_20125 ( .A1 ( HFSNET_49 ) , .A2 ( copt_net_1920 ) , 
    .ZN ( \u_shift_reg/N328 ) ) ;
AND2_X1 ctmi_20126 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[3] [3] ) , .ZN ( \u_shift_reg/N329 ) ) ;
AND2_X1 ctmi_20127 ( .A1 ( HFSNET_48 ) , .A2 ( copt_net_1924 ) , 
    .ZN ( \u_shift_reg/N330 ) ) ;
AND2_X1 ctmi_20128 ( .A1 ( HFSNET_49 ) , .A2 ( copt_net_1918 ) , 
    .ZN ( \u_shift_reg/N331 ) ) ;
AND2_X1 ctmi_20129 ( .A1 ( HFSNET_49 ) , .A2 ( \u_folded_mac/trk2_q[3] [0] ) , 
    .ZN ( \u_shift_reg/N332 ) ) ;
AND2_X1 ctmi_20130 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][4] [6] ) , .ZN ( \u_shift_reg/N333 ) ) ;
AND2_X1 ctmi_20131 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][4] [5] ) , .ZN ( \u_shift_reg/N334 ) ) ;
AND2_X1 ctmi_20132 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][4] [4] ) , .ZN ( \u_shift_reg/N335 ) ) ;
AND2_X1 ctmi_20133 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][4] [3] ) , .ZN ( \u_shift_reg/N336 ) ) ;
AND2_X1 ctmi_20134 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][4] [2] ) , .ZN ( \u_shift_reg/N337 ) ) ;
AND2_X1 ctmi_20135 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][4] [1] ) , .ZN ( \u_shift_reg/N338 ) ) ;
AND2_X1 ctmi_20136 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][4] [0] ) , .ZN ( \u_shift_reg/N339 ) ) ;
AND2_X1 ctmi_20137 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][3] [6] ) , .ZN ( \u_shift_reg/N340 ) ) ;
AND2_X1 ctmi_20138 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][3] [5] ) , .ZN ( \u_shift_reg/N341 ) ) ;
AND2_X1 ctmi_20139 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][3] [4] ) , .ZN ( \u_shift_reg/N342 ) ) ;
AND2_X1 ctmi_20140 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][3] [3] ) , .ZN ( \u_shift_reg/N343 ) ) ;
AND2_X1 ctmi_20141 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][3] [2] ) , .ZN ( \u_shift_reg/N344 ) ) ;
AND2_X1 ctmi_20142 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][3] [1] ) , .ZN ( \u_shift_reg/N345 ) ) ;
AND2_X1 ctmi_20143 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][3] [0] ) , .ZN ( \u_shift_reg/N346 ) ) ;
AND2_X1 ctmi_20144 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][2] [6] ) , .ZN ( \u_shift_reg/N347 ) ) ;
AND2_X1 ctmi_20145 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][2] [5] ) , .ZN ( \u_shift_reg/N348 ) ) ;
AND2_X1 ctmi_20146 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][2] [4] ) , .ZN ( \u_shift_reg/N349 ) ) ;
AND2_X1 ctmi_20147 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][2] [3] ) , .ZN ( \u_shift_reg/N350 ) ) ;
AND2_X1 ctmi_20148 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][2] [2] ) , .ZN ( \u_shift_reg/N351 ) ) ;
AND2_X1 ctmi_20149 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][2] [1] ) , .ZN ( \u_shift_reg/N352 ) ) ;
AND2_X1 ctmi_20150 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][2] [0] ) , .ZN ( \u_shift_reg/N353 ) ) ;
AND2_X1 ctmi_20151 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][1] [6] ) , .ZN ( \u_shift_reg/N354 ) ) ;
AND2_X1 ctmi_20152 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][1] [5] ) , .ZN ( \u_shift_reg/N355 ) ) ;
AND2_X1 ctmi_20153 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][1] [4] ) , .ZN ( \u_shift_reg/N356 ) ) ;
AND2_X1 ctmi_20154 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][1] [3] ) , .ZN ( \u_shift_reg/N357 ) ) ;
AND2_X1 ctmi_20155 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][1] [2] ) , .ZN ( \u_shift_reg/N358 ) ) ;
AND2_X1 ctmi_20156 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][1] [1] ) , .ZN ( \u_shift_reg/N359 ) ) ;
AND2_X1 ctmi_20157 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[3][1] [0] ) , .ZN ( \u_shift_reg/N360 ) ) ;
AND2_X1 ctmi_20158 ( .A1 ( HFSNET_48 ) , .A2 ( \u_folded_mac/trk2_q[2] [6] ) , 
    .ZN ( \u_shift_reg/N361 ) ) ;
AND2_X1 ctmi_20159 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[2] [5] ) , .ZN ( \u_shift_reg/N362 ) ) ;
AND2_X1 ctmi_20160 ( .A1 ( HFSNET_49 ) , .A2 ( copt_net_1917 ) , 
    .ZN ( \u_shift_reg/N363 ) ) ;
AND2_X1 ctmi_20161 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[2] [3] ) , .ZN ( \u_shift_reg/N364 ) ) ;
AND2_X1 ctmi_20162 ( .A1 ( HFSNET_48 ) , .A2 ( \u_folded_mac/trk2_q[2] [2] ) , 
    .ZN ( \u_shift_reg/N365 ) ) ;
AND2_X1 ctmi_20163 ( .A1 ( HFSNET_49 ) , .A2 ( copt_net_1921 ) , 
    .ZN ( \u_shift_reg/N366 ) ) ;
AND2_X1 ctmi_20164 ( .A1 ( HFSNET_49 ) , .A2 ( copt_net_1923 ) , 
    .ZN ( \u_shift_reg/N367 ) ) ;
AND2_X1 ctmi_20165 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][4] [6] ) , .ZN ( \u_shift_reg/N368 ) ) ;
AND2_X1 ctmi_20166 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][4] [5] ) , .ZN ( \u_shift_reg/N369 ) ) ;
AND2_X1 ctmi_20167 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][4] [4] ) , .ZN ( \u_shift_reg/N370 ) ) ;
AND2_X1 ctmi_20168 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][4] [3] ) , .ZN ( \u_shift_reg/N371 ) ) ;
AND2_X1 ctmi_20169 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][4] [2] ) , .ZN ( \u_shift_reg/N372 ) ) ;
AND2_X1 ctmi_20170 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][4] [1] ) , .ZN ( \u_shift_reg/N373 ) ) ;
AND2_X1 ctmi_20171 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][4] [0] ) , .ZN ( \u_shift_reg/N374 ) ) ;
AND2_X1 ctmi_20172 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][3] [6] ) , .ZN ( \u_shift_reg/N375 ) ) ;
AND2_X1 ctmi_20173 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][3] [5] ) , .ZN ( \u_shift_reg/N376 ) ) ;
AND2_X1 ctmi_20174 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][3] [4] ) , .ZN ( \u_shift_reg/N377 ) ) ;
AND2_X1 ctmi_20175 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][3] [3] ) , .ZN ( \u_shift_reg/N378 ) ) ;
AND2_X1 ctmi_20176 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][3] [2] ) , .ZN ( \u_shift_reg/N379 ) ) ;
AND2_X1 ctmi_20177 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][3] [1] ) , .ZN ( \u_shift_reg/N380 ) ) ;
AND2_X1 ctmi_20178 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][3] [0] ) , .ZN ( \u_shift_reg/N381 ) ) ;
AND2_X1 ctmi_20179 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][2] [6] ) , .ZN ( \u_shift_reg/N382 ) ) ;
AND2_X1 ctmi_20180 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][2] [5] ) , .ZN ( \u_shift_reg/N383 ) ) ;
AND2_X1 ctmi_20181 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][2] [4] ) , .ZN ( \u_shift_reg/N385 ) ) ;
AND2_X1 ctmi_20182 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][2] [3] ) , .ZN ( \u_shift_reg/N386 ) ) ;
AND2_X1 ctmi_20183 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][2] [2] ) , .ZN ( \u_shift_reg/N387 ) ) ;
AND2_X1 ctmi_20184 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][2] [1] ) , .ZN ( \u_shift_reg/N388 ) ) ;
AND2_X1 ctmi_20185 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][2] [0] ) , .ZN ( \u_shift_reg/N389 ) ) ;
AND2_X1 ctmi_20186 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][1] [6] ) , .ZN ( \u_shift_reg/N390 ) ) ;
AND2_X1 ctmi_20187 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][1] [5] ) , .ZN ( \u_shift_reg/N391 ) ) ;
AND2_X1 ctmi_20188 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][1] [4] ) , .ZN ( \u_shift_reg/N392 ) ) ;
AND2_X1 ctmi_20189 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][1] [3] ) , .ZN ( \u_shift_reg/N393 ) ) ;
AND2_X1 ctmi_20190 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][1] [2] ) , .ZN ( \u_shift_reg/N394 ) ) ;
AND2_X1 ctmi_20191 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][1] [1] ) , .ZN ( \u_shift_reg/N395 ) ) ;
AND2_X1 ctmi_20192 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[2][1] [0] ) , .ZN ( \u_shift_reg/N396 ) ) ;
AND2_X1 ctmi_20193 ( .A1 ( HFSNET_48 ) , .A2 ( \u_folded_mac/trk2_q[1] [6] ) , 
    .ZN ( \u_shift_reg/N397 ) ) ;
AND2_X1 ctmi_20194 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[1] [5] ) , .ZN ( \u_shift_reg/N398 ) ) ;
AND2_X1 ctmi_20195 ( .A1 ( HFSNET_49 ) , .A2 ( copt_net_1922 ) , 
    .ZN ( \u_shift_reg/N399 ) ) ;
AND2_X1 ctmi_20196 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[1] [3] ) , .ZN ( \u_shift_reg/N400 ) ) ;
AND2_X1 ctmi_20197 ( .A1 ( HFSNET_48 ) , .A2 ( \u_folded_mac/trk2_q[1] [2] ) , 
    .ZN ( \u_shift_reg/N401 ) ) ;
AND2_X1 ctmi_20198 ( .A1 ( HFSNET_49 ) , .A2 ( \u_folded_mac/trk2_q[1] [1] ) , 
    .ZN ( \u_shift_reg/N402 ) ) ;
AND2_X1 ctmi_20199 ( .A1 ( HFSNET_49 ) , .A2 ( \u_folded_mac/trk2_q[1] [0] ) , 
    .ZN ( \u_shift_reg/N403 ) ) ;
AND2_X1 ctmi_20200 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][4] [6] ) , .ZN ( \u_shift_reg/N404 ) ) ;
AND2_X1 ctmi_20201 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][4] [5] ) , .ZN ( \u_shift_reg/N405 ) ) ;
AND2_X1 ctmi_20202 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][4] [4] ) , .ZN ( \u_shift_reg/N406 ) ) ;
AND2_X1 ctmi_20203 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][4] [3] ) , .ZN ( \u_shift_reg/N407 ) ) ;
AND2_X1 ctmi_20204 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][4] [2] ) , .ZN ( \u_shift_reg/N408 ) ) ;
AND2_X1 ctmi_20205 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][4] [1] ) , .ZN ( \u_shift_reg/N409 ) ) ;
AND2_X1 ctmi_20206 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][4] [0] ) , .ZN ( \u_shift_reg/N410 ) ) ;
AND2_X1 ctmi_20207 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][3] [6] ) , .ZN ( \u_shift_reg/N411 ) ) ;
AND2_X1 ctmi_20208 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][3] [5] ) , .ZN ( \u_shift_reg/N412 ) ) ;
AND2_X1 ctmi_20209 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][3] [4] ) , .ZN ( \u_shift_reg/N413 ) ) ;
AND2_X1 ctmi_20210 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][3] [3] ) , .ZN ( \u_shift_reg/N414 ) ) ;
AND2_X1 ctmi_20211 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][3] [2] ) , .ZN ( \u_shift_reg/N415 ) ) ;
AND2_X1 ctmi_20212 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][3] [1] ) , .ZN ( \u_shift_reg/N416 ) ) ;
AND2_X1 ctmi_20213 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][3] [0] ) , .ZN ( \u_shift_reg/N417 ) ) ;
AND2_X1 ctmi_20214 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][2] [6] ) , .ZN ( \u_shift_reg/N418 ) ) ;
AND2_X1 ctmi_20215 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][2] [5] ) , .ZN ( \u_shift_reg/N419 ) ) ;
AND2_X1 ctmi_20216 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][2] [4] ) , .ZN ( \u_shift_reg/N420 ) ) ;
AND2_X1 ctmi_20217 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][2] [3] ) , .ZN ( \u_shift_reg/N421 ) ) ;
AND2_X1 ctmi_20218 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][2] [2] ) , .ZN ( \u_shift_reg/N422 ) ) ;
AND2_X1 ctmi_20219 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][2] [1] ) , .ZN ( \u_shift_reg/N423 ) ) ;
AND2_X1 ctmi_20220 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][2] [0] ) , .ZN ( \u_shift_reg/N424 ) ) ;
AND2_X1 ctmi_20221 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][1] [6] ) , .ZN ( \u_shift_reg/N425 ) ) ;
AND2_X1 ctmi_20222 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][1] [5] ) , .ZN ( \u_shift_reg/N426 ) ) ;
AND2_X1 ctmi_20223 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][1] [4] ) , .ZN ( \u_shift_reg/N427 ) ) ;
AND2_X1 ctmi_20224 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][1] [3] ) , .ZN ( \u_shift_reg/N428 ) ) ;
AND2_X1 ctmi_20225 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][1] [2] ) , .ZN ( \u_shift_reg/N429 ) ) ;
AND2_X1 ctmi_20226 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][1] [1] ) , .ZN ( \u_shift_reg/N430 ) ) ;
AND2_X1 ctmi_20227 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[1][1] [0] ) , .ZN ( \u_shift_reg/N431 ) ) ;
AND2_X1 ctmi_20228 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[0] [6] ) , .ZN ( \u_shift_reg/N432 ) ) ;
AND2_X1 ctmi_20229 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[0] [5] ) , .ZN ( \u_shift_reg/N433 ) ) ;
AND2_X1 ctmi_20230 ( .A1 ( HFSNET_49 ) , .A2 ( \u_folded_mac/trk2_q[0] [4] ) , 
    .ZN ( \u_shift_reg/N434 ) ) ;
AND2_X1 ctmi_20231 ( .A1 ( ctmn_14774 ) , 
    .A2 ( \u_folded_mac/trk2_q[0] [3] ) , .ZN ( \u_shift_reg/N435 ) ) ;
AND2_X1 ctmi_20232 ( .A1 ( HFSNET_48 ) , .A2 ( copt_net_1929 ) , 
    .ZN ( \u_shift_reg/N436 ) ) ;
AND2_X1 ctmi_20233 ( .A1 ( HFSNET_49 ) , .A2 ( \u_folded_mac/trk2_q[0] [1] ) , 
    .ZN ( \u_shift_reg/N437 ) ) ;
AND2_X1 ctmi_20234 ( .A1 ( HFSNET_49 ) , .A2 ( \u_folded_mac/trk2_q[0] [0] ) , 
    .ZN ( \u_shift_reg/N438 ) ) ;
AND2_X1 ctmi_20235 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][4] [6] ) , .ZN ( \u_shift_reg/N439 ) ) ;
AND2_X1 ctmi_20236 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][4] [5] ) , .ZN ( \u_shift_reg/N440 ) ) ;
AND2_X1 ctmi_20237 ( .A1 ( HFSNET_61 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][4] [4] ) , .ZN ( \u_shift_reg/N441 ) ) ;
AND2_X1 ctmi_20238 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][4] [3] ) , .ZN ( \u_shift_reg/N442 ) ) ;
AND2_X1 ctmi_20239 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][4] [2] ) , .ZN ( \u_shift_reg/N443 ) ) ;
AND2_X1 ctmi_20240 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][4] [1] ) , .ZN ( \u_shift_reg/N444 ) ) ;
AND2_X1 ctmi_20241 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][4] [0] ) , .ZN ( \u_shift_reg/N445 ) ) ;
AND2_X1 ctmi_20242 ( .A1 ( HFSNET_66 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][3] [6] ) , .ZN ( \u_shift_reg/N446 ) ) ;
AND2_X1 ctmi_20243 ( .A1 ( HFSNET_71 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][3] [5] ) , .ZN ( \u_shift_reg/N447 ) ) ;
AND2_X1 ctmi_20244 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][3] [4] ) , .ZN ( \u_shift_reg/N448 ) ) ;
AND2_X1 ctmi_20245 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][3] [3] ) , .ZN ( \u_shift_reg/N449 ) ) ;
AND2_X1 ctmi_20246 ( .A1 ( HFSNET_63 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][3] [2] ) , .ZN ( \u_shift_reg/N450 ) ) ;
AND2_X1 ctmi_20247 ( .A1 ( HFSNET_64 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][3] [1] ) , .ZN ( \u_shift_reg/N451 ) ) ;
AND2_X1 ctmi_20248 ( .A1 ( HFSNET_60 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][3] [0] ) , .ZN ( \u_shift_reg/N452 ) ) ;
AND2_X1 ctmi_20249 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][2] [6] ) , .ZN ( \u_shift_reg/N453 ) ) ;
AND2_X1 ctmi_20250 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][2] [5] ) , .ZN ( \u_shift_reg/N454 ) ) ;
AND2_X1 ctmi_20251 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][2] [4] ) , .ZN ( \u_shift_reg/N455 ) ) ;
AND2_X1 ctmi_20252 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][2] [3] ) , .ZN ( \u_shift_reg/N456 ) ) ;
AND2_X1 ctmi_20253 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][2] [2] ) , .ZN ( \u_shift_reg/N457 ) ) ;
AND2_X1 ctmi_20254 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][2] [1] ) , .ZN ( \u_shift_reg/N458 ) ) ;
AND2_X1 ctmi_20255 ( .A1 ( HFSNET_65 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][2] [0] ) , .ZN ( \u_shift_reg/N459 ) ) ;
AND2_X1 ctmi_20256 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][1] [6] ) , .ZN ( \u_shift_reg/N460 ) ) ;
AND2_X1 ctmi_20257 ( .A1 ( HFSNET_68 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][1] [5] ) , .ZN ( \u_shift_reg/N461 ) ) ;
AND2_X1 ctmi_20258 ( .A1 ( HFSNET_62 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][1] [4] ) , .ZN ( \u_shift_reg/N462 ) ) ;
AND2_X1 ctmi_20259 ( .A1 ( HFSNET_69 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][1] [3] ) , .ZN ( \u_shift_reg/N463 ) ) ;
AND2_X1 ctmi_20260 ( .A1 ( HFSNET_67 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][1] [2] ) , .ZN ( \u_shift_reg/N464 ) ) ;
AND2_X1 ctmi_20261 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][1] [1] ) , .ZN ( \u_shift_reg/N465 ) ) ;
AND2_X1 ctmi_20262 ( .A1 ( HFSNET_70 ) , 
    .A2 ( \u_shift_reg/lb3_q[0][1] [0] ) , .ZN ( \u_shift_reg/N466 ) ) ;
AND2_X1 ctmi_20263 ( .A1 ( ctmn_16694 ) , .A2 ( N797 ) , 
    .ZN ( \u_folded_mac/N8 ) ) ;
NAND3_X1 ctmi_20264 ( .A1 ( N4944 ) , .A2 ( ctmn_16693 ) , 
    .A3 ( phfnn_1609 ) , .ZN ( ctmn_16694 ) ) ;
NAND2_X1 ctmi_20265 ( .A1 ( ctmn_14758 ) , .A2 ( ctmn_14759 ) , 
    .ZN ( ctmn_16693 ) ) ;
AND2_X1 ctmi_20266 ( .A1 ( ctmn_16694 ) , .A2 ( N798 ) , 
    .ZN ( \u_folded_mac/N9 ) ) ;
AND2_X1 ctmi_20267 ( .A1 ( ctmn_16694 ) , .A2 ( N799 ) , 
    .ZN ( \u_folded_mac/N10 ) ) ;
AND2_X1 ctmi_20268 ( .A1 ( ctmn_16694 ) , .A2 ( N800 ) , 
    .ZN ( \u_folded_mac/N11 ) ) ;
AND2_X1 ctmi_20269 ( .A1 ( ctmn_16694 ) , .A2 ( N801 ) , 
    .ZN ( \u_folded_mac/N12 ) ) ;
AND2_X1 ctmi_20270 ( .A1 ( ctmn_16694 ) , .A2 ( N802 ) , 
    .ZN ( \u_folded_mac/N13 ) ) ;
AND2_X1 ctmi_20271 ( .A1 ( ctmn_16694 ) , .A2 ( N803 ) , 
    .ZN ( \u_folded_mac/N14 ) ) ;
AND2_X1 ctmi_20272 ( .A1 ( ctmn_16694 ) , .A2 ( N804 ) , 
    .ZN ( \u_folded_mac/N15 ) ) ;
AND2_X1 ctmi_20273 ( .A1 ( ctmn_16694 ) , .A2 ( N805 ) , 
    .ZN ( \u_folded_mac/N16 ) ) ;
AND2_X1 ctmi_20274 ( .A1 ( ctmn_16694 ) , .A2 ( N806 ) , 
    .ZN ( \u_folded_mac/N17 ) ) ;
AND2_X1 ctmi_20275 ( .A1 ( ctmn_16694 ) , .A2 ( N807 ) , 
    .ZN ( \u_folded_mac/N18 ) ) ;
AND2_X1 ctmi_20276 ( .A1 ( ctmn_16694 ) , .A2 ( N808 ) , 
    .ZN ( \u_folded_mac/N19 ) ) ;
AND2_X1 ctmi_20277 ( .A1 ( ctmn_16694 ) , .A2 ( N809 ) , 
    .ZN ( \u_folded_mac/N20 ) ) ;
AND2_X1 ctmi_20278 ( .A1 ( ctmn_16694 ) , .A2 ( N810 ) , 
    .ZN ( \u_folded_mac/N21 ) ) ;
AND2_X1 ctmi_20279 ( .A1 ( ctmn_16694 ) , .A2 ( N811 ) , 
    .ZN ( \u_folded_mac/N22 ) ) ;
AND2_X1 ctmi_20280 ( .A1 ( ctmn_16694 ) , .A2 ( N812 ) , 
    .ZN ( \u_folded_mac/N23 ) ) ;
AND2_X1 ctmi_20281 ( .A1 ( ctmn_16694 ) , .A2 ( N813 ) , 
    .ZN ( \u_folded_mac/N24 ) ) ;
AND2_X1 ctmi_20282 ( .A1 ( ctmn_16694 ) , .A2 ( N814 ) , 
    .ZN ( \u_folded_mac/N25 ) ) ;
AND2_X1 ctmi_20283 ( .A1 ( ctmn_16694 ) , .A2 ( N815 ) , 
    .ZN ( \u_folded_mac/N26 ) ) ;
AND2_X1 ctmi_20284 ( .A1 ( ctmn_16694 ) , .A2 ( N816 ) , 
    .ZN ( \u_folded_mac/N27 ) ) ;
AND2_X1 ctmi_20285 ( .A1 ( ctmn_16694 ) , .A2 ( N817 ) , 
    .ZN ( \u_folded_mac/N28 ) ) ;
OAI21_X1 ctmi_20286 ( .B1 ( ctmn_14820 ) , .B2 ( ctmn_15208 ) , 
    .A ( HFSNET_73 ) , .ZN ( \u_folded_mac/N82 ) ) ;
OAI21_X1 ctmi_20287 ( .B1 ( HFSNET_20 ) , .B2 ( ctmn_16695 ) , 
    .A ( HFSNET_73 ) , .ZN ( \u_folded_mac/N81 ) ) ;
NAND2_X1 ctmi_20288 ( .A1 ( phfnn_1738 ) , .A2 ( ctmn_15198 ) , 
    .ZN ( ctmn_16695 ) ) ;
OAI21_X1 ctmi_20300 ( .B1 ( ctmn_14820 ) , .B2 ( ctmn_15200 ) , 
    .A ( HFSNET_73 ) , .ZN ( \u_folded_mac/N69 ) ) ;
OAI21_X1 ctmi_20301 ( .B1 ( ctmn_14820 ) , .B2 ( ctmn_15199 ) , 
    .A ( HFSNET_73 ) , .ZN ( \u_folded_mac/N68 ) ) ;
OAI21_X1 ctmi_20302 ( .B1 ( HFSNET_22 ) , .B2 ( ctmn_16695 ) , 
    .A ( HFSNET_73 ) , .ZN ( \u_folded_mac/N54 ) ) ;
NAND2_X1 ctmi_20318 ( .A1 ( \u_fsm/warm_q[0] [1] ) , .A2 ( HFSNET_73 ) , 
    .ZN ( ctmn_16698 ) ) ;
AOI221_X1 ctmi_20319 ( .B1 ( ctmn_14845 ) , .B2 ( HFSNET_11 ) , 
    .C1 ( \cnt_idx[ic][3] ) , .C2 ( ctmn_15322 ) , .A ( phfnn_1761 ) , 
    .ZN ( \u_fsm/idx_d[ic][3] ) ) ;
NAND2_X1 ctmi_17743 ( .A1 ( state[2] ) , .A2 ( ctmn_14758 ) , 
    .ZN ( ctmn_14766 ) ) ;
OAI22_X1 ctmi_19045 ( .A1 ( ctmn_15837 ) , .A2 ( ctmn_15842 ) , 
    .B1 ( ctmn_15843 ) , .B2 ( ctmn_15854 ) , .ZN ( ctmn_15855 ) ) ;
CLKBUF_X1 HFSBUF_4295_1797 ( .A ( HFSNET_59 ) , .Z ( HFSNET_56 ) ) ;
CLKBUF_X2 ZCTSBUF_922_2780 ( .A ( \clk_dp_clock_gate_u_shift_reg/lb2_q_reg ) , 
    .Z ( ZCTSNET_11 ) ) ;
NAND3_X1 ctmi_19046 ( .A1 ( ctmn_15836 ) , .A2 ( ctmn_15371 ) , 
    .A3 ( HFSNET_18 ) , .ZN ( ctmn_15837 ) ) ;
CLKBUF_X1 HFSBUF_4343_1798 ( .A ( HFSNET_59 ) , .Z ( HFSNET_57 ) ) ;
NAND3_X1 ctmi_17878 ( .A1 ( phfnn_1637 ) , .A2 ( ctmn_14808 ) , 
    .A3 ( phfnn_1672 ) , .ZN ( ctmn_14892 ) ) ;
CLKBUF_X1 HFSBUF_4646_1799 ( .A ( HFSNET_59 ) , .Z ( HFSNET_58 ) ) ;
CLKBUF_X1 HFSBUF_5660_1800 ( .A ( ctmn_15173 ) , .Z ( HFSNET_59 ) ) ;
INV_X1 HFSINV_1228_1801 ( .A ( HFSNET_72 ) , .ZN ( HFSNET_60 ) ) ;
NAND2_X1 ctmi_17902 ( .A1 ( ctmn_14909 ) , .A2 ( phfnn_1584 ) , 
    .ZN ( ctmn_14912 ) ) ;
AOI221_X1 ctmi_17912 ( .B1 ( ctmn_15123 ) , .B2 ( ctmn_15146 ) , 
    .C1 ( phfnn_1719 ) , .C2 ( phfnn_1805 ) , .A ( ctmn_15150 ) , 
    .ZN ( ctmn_15151 ) ) ;
INV_X1 HFSINV_718_1802 ( .A ( HFSNET_72 ) , .ZN ( HFSNET_61 ) ) ;
NAND4_X1 ctmi_19048 ( .A1 ( ctmn_15838 ) , .A2 ( phfnn_1754 ) , 
    .A3 ( ctmn_15840 ) , .A4 ( ctmn_15841 ) , .ZN ( ctmn_15842 ) ) ;
INV_X1 HFSINV_432_1803 ( .A ( HFSNET_72 ) , .ZN ( HFSNET_62 ) ) ;
INV_X1 HFSINV_541_1804 ( .A ( HFSNET_72 ) , .ZN ( HFSNET_63 ) ) ;
INV_X1 HFSINV_323_1805 ( .A ( HFSNET_72 ) , .ZN ( HFSNET_64 ) ) ;
INV_X1 HFSINV_1485_1806 ( .A ( HFSNET_72 ) , .ZN ( HFSNET_65 ) ) ;
NAND4_X1 ctmi_19053 ( .A1 ( phfnn_1752 ) , .A2 ( phfnn_1757 ) , 
    .A3 ( ctmn_15320 ) , .A4 ( phfnn_1671 ) , .ZN ( ctmn_15843 ) ) ;
AOI22_X1 ctmi_19054 ( .A1 ( phfnn_1770 ) , .A2 ( ctmn_15846 ) , 
    .B1 ( ctmn_15840 ) , .B2 ( ctmn_15853 ) , .ZN ( ctmn_15854 ) ) ;
NAND3_X1 ctmi_19055 ( .A1 ( ctmn_15814 ) , .A2 ( ctmn_15158 ) , 
    .A3 ( ctmn_15432 ) , .ZN ( ctmn_15844 ) ) ;
INV_X1 HFSINV_2261_1807 ( .A ( HFSNET_72 ) , .ZN ( HFSNET_66 ) ) ;
INV_X1 HFSINV_1787_1808 ( .A ( HFSNET_72 ) , .ZN ( HFSNET_67 ) ) ;
AOI21_X1 ctmi_19058 ( .B1 ( ctmn_15848 ) , .B2 ( ctmn_15851 ) , 
    .A ( ctmn_15852 ) , .ZN ( ctmn_15853 ) ) ;
NAND4_X1 ctmi_19059 ( .A1 ( ctmn_15442 ) , .A2 ( ctmn_15847 ) , 
    .A3 ( ctmn_15323 ) , .A4 ( ctmn_15371 ) , .ZN ( ctmn_15848 ) ) ;
AND4_X1 ctmi_19060 ( .A1 ( ctmn_15353 ) , .A2 ( ctmn_15344 ) , 
    .A3 ( ctmn_14966 ) , .A4 ( ctmn_15668 ) , .ZN ( ctmn_15847 ) ) ;
NAND4_X1 ctmi_19061 ( .A1 ( ctmn_15469 ) , .A2 ( ctmn_15850 ) , 
    .A3 ( ctmn_15324 ) , .A4 ( phfnn_1711 ) , .ZN ( ctmn_15851 ) ) ;
INV_X1 HFSINV_1883_1809 ( .A ( HFSNET_72 ) , .ZN ( HFSNET_68 ) ) ;
INV_X1 HFSINV_2010_1810 ( .A ( HFSNET_72 ) , .ZN ( HFSNET_69 ) ) ;
NAND2_X1 ctmi_19064 ( .A1 ( ctmn_15411 ) , .A2 ( ctmn_15432 ) , 
    .ZN ( ctmn_15852 ) ) ;
NAND3_X1 ctmi_19065 ( .A1 ( ctmn_15476 ) , .A2 ( ctmn_15724 ) , 
    .A3 ( ctmn_15865 ) , .ZN ( ctmn_15866 ) ) ;
OAI22_X1 ctmi_19066 ( .A1 ( ctmn_15858 ) , .A2 ( ctmn_15861 ) , 
    .B1 ( ctmn_15862 ) , .B2 ( ctmn_15864 ) , .ZN ( ctmn_15865 ) ) ;
NAND2_X1 ctmi_19067 ( .A1 ( phfnn_1770 ) , .A2 ( ctmn_15394 ) , 
    .ZN ( ctmn_15858 ) ) ;
NAND4_X1 ctmi_19068 ( .A1 ( phfnn_1787 ) , .A2 ( phfnn_1777 ) , 
    .A3 ( phfnn_1763 ) , .A4 ( ctmn_15860 ) , .ZN ( ctmn_15861 ) ) ;
INV_X1 HFSINV_195_1811 ( .A ( HFSNET_72 ) , .ZN ( HFSNET_70 ) ) ;
INV_X1 HFSINV_3033_1812 ( .A ( HFSNET_72 ) , .ZN ( HFSNET_71 ) ) ;
NAND3_X1 ctmi_19071 ( .A1 ( ctmn_15800 ) , .A2 ( phfnn_1757 ) , 
    .A3 ( ctmn_15337 ) , .ZN ( ctmn_15862 ) ) ;
NAND4_X1 ctmi_19072 ( .A1 ( phfnn_1753 ) , .A2 ( phfnn_1714 ) , 
    .A3 ( ctmn_15395 ) , .A4 ( ctmn_15363 ) , .ZN ( ctmn_15864 ) ) ;
INV_X1 HFSINV_3177_1813 ( .A ( ctmn_15173 ) , .ZN ( HFSNET_72 ) ) ;
CLKBUF_X1 HFSBUF_79_1814 ( .A ( ctmn_15173 ) , .Z ( HFSNET_73 ) ) ;
NAND3_X1 ctmi_19164 ( .A1 ( ctmn_15183 ) , .A2 ( phfnn_1746 ) , 
    .A3 ( phfnn_1607 ) , .ZN ( ctmn_15954 ) ) ;
OAI211_X1 ctmi_19165 ( .C1 ( ctmn_14842 ) , .C2 ( \cnt_idx[ic][0] ) , 
    .A ( phfnn_1622 ) , .B ( ctmn_14837 ) , .ZN ( ctmn_15957 ) ) ;
OAI211_X1 ctmi_19166 ( .C1 ( ctmn_15626 ) , .C2 ( phfnn_1685 ) , 
    .A ( ctmn_15960 ) , .B ( ctmn_15639 ) , .ZN ( ctmn_15961 ) ) ;
AOI22_X1 ctmi_19167 ( .A1 ( ctmn_14790 ) , .A2 ( ctmn_15959 ) , 
    .B1 ( ctmn_15743 ) , .B2 ( ctmn_15254 ) , .ZN ( ctmn_15960 ) ) ;
NAND2_X1 ctmi_19168 ( .A1 ( ctmn_15547 ) , .A2 ( phfnn_1686 ) , 
    .ZN ( ctmn_15959 ) ) ;
CLKBUF_X1 HFSBUF_10409_1815 ( .A ( copt_net_1880 ) , .Z ( HFSNET_74 ) ) ;
CLKBUF_X1 HFSBUF_8914_1816 ( .A ( HFSNET_78 ) , .Z ( HFSNET_75 ) ) ;
NAND2_X1 ctmi_17892 ( .A1 ( \cnt_idx[ic][1] ) , .A2 ( \cnt_idx[ic][0] ) , 
    .ZN ( ctmn_14900 ) ) ;
AOI21_X1 ctmi_17866 ( .B1 ( phfnn_1818 ) , .B2 ( \cnt_idx[layer][1] ) , 
    .A ( phfnn_1809 ) , .ZN ( ctmn_14886 ) ) ;
CLKBUF_X1 HFSBUF_8993_1817 ( .A ( HFSNET_78 ) , .Z ( HFSNET_76 ) ) ;
OAI22_X1 ctmi_17868 ( .A1 ( ctmn_14760 ) , .A2 ( ctmn_14883 ) , 
    .B1 ( ctmn_14829 ) , .B2 ( ctmn_14873 ) , .ZN ( clkgt_enable_net_702 ) ) ;
NAND2_X1 ctmi_17869 ( .A1 ( phfnn_1609 ) , .A2 ( ctmn_14882 ) , 
    .ZN ( ctmn_14883 ) ) ;
CLKBUF_X1 HFSBUF_9196_1818 ( .A ( HFSNET_78 ) , .Z ( HFSNET_77 ) ) ;
CLKBUF_X1 HFSBUF_10667_1819 ( .A ( copt_net_1880 ) , .Z ( HFSNET_78 ) ) ;
NAND2_X1 ctmi_17903 ( .A1 ( \cnt_idx[k][1] ) , .A2 ( ctmn_14908 ) , 
    .ZN ( ctmn_14909 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20363 ( .A1 ( \u_folded_mac/op_w [3] ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16718 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16728 ) ) ;
NOR2_X2 ctmi_17905 ( .A1 ( ctmn_14908 ) , .A2 ( \cnt_idx[k][1] ) , 
    .ZN ( ctmn_14910 ) ) ;
CLKBUF_X1 HFSBUF_9875_1820 ( .A ( HFSNET_84 ) , .Z ( HFSNET_79 ) ) ;
CLKBUF_X1 HFSBUF_9561_1821 ( .A ( HFSNET_84 ) , .Z ( HFSNET_80 ) ) ;
OAI221_X1 ctmi_17913 ( .B1 ( ctmn_14989 ) , .B2 ( ctmn_15003 ) , 
    .C1 ( ctmn_15022 ) , .C2 ( ctmn_15023 ) , .A ( ctmn_15122 ) , 
    .ZN ( ctmn_15123 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk3_q_reg_32 ( .CK ( ZCTSNET_31 ) , 
    .E ( \u_folded_mac/N52 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_32 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk3_q_reg_33 ( .CK ( ZCTSNET_31 ) , 
    .E ( \u_folded_mac/N50 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_33 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk3_q_reg_34 ( .CK ( ZCTSNET_31 ) , 
    .E ( \u_folded_mac/N49 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_34 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk3_q_reg_35 ( .CK ( ZCTSNET_31 ) , 
    .E ( \u_folded_mac/N46 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_35 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk3_q_reg_36 ( .CK ( ZCTSNET_31 ) , 
    .E ( \u_folded_mac/N45 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_36 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk3_q_reg_37 ( .CK ( ZCTSNET_31 ) , 
    .E ( \u_folded_mac/N44 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_37 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk3_q_reg_31 ( .CK ( ZCTSNET_31 ) , 
    .E ( \u_folded_mac/N31 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_31 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk3_q_reg_38 ( .CK ( ZCTSNET_31 ) , 
    .E ( \u_folded_mac/N43 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_38 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk3_q_reg_39 ( .CK ( ZCTSNET_31 ) , 
    .E ( \u_folded_mac/N41 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_39 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk3_q_reg_40 ( .CK ( ZCTSNET_31 ) , 
    .E ( \u_folded_mac/N40 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_40 ) ) ;
CLKGATETST_X1 \clock_gate_u_fsm/idx_q_reg ( .CK ( ZCTSNET_33 ) , 
    .E ( clkgt_enable_net_652 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_clock_gate_u_fsm/idx_q_reg ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk3_q_reg_27 ( .CK ( ZCTSNET_31 ) , 
    .E ( \u_folded_mac/N36 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_27 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk3_q_reg_28 ( .CK ( ZCTSNET_31 ) , 
    .E ( \u_folded_mac/N35 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_28 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk3_q_reg_29 ( .CK ( ZCTSNET_31 ) , 
    .E ( \u_folded_mac/N34 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_29 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk3_q_reg_30 ( .CK ( ZCTSNET_31 ) , 
    .E ( \u_folded_mac/N33 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_30 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk1_q_reg_16 ( .CK ( ZCTSNET_30 ) , 
    .E ( clkgt_enable_net_51 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_16 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk1_q_reg_17 ( .CK ( ZCTSNET_30 ) , 
    .E ( clkgt_enable_net_70 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_17 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk1_q_reg_18 ( .CK ( ZCTSNET_30 ) , 
    .E ( clkgt_enable_net_89 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk1_q_reg_18 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk2_q_reg ( .CK ( ZCTSNET_32 ) , 
    .E ( clkgt_enable_net_108 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk2_q_reg_19 ( .CK ( ZCTSNET_32 ) , 
    .E ( clkgt_enable_net_176 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_19 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk2_q_reg_20 ( .CK ( ZCTSNET_32 ) , 
    .E ( clkgt_enable_net_244 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_20 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk2_q_reg_21 ( .CK ( ZCTSNET_32 ) , 
    .E ( clkgt_enable_net_312 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_21 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk2_q_reg_22 ( .CK ( ZCTSNET_32 ) , 
    .E ( clkgt_enable_net_380 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_22 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk2_q_reg_23 ( .CK ( ZCTSNET_32 ) , 
    .E ( clkgt_enable_net_448 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_23 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk2_q_reg_24 ( .CK ( ZCTSNET_32 ) , 
    .E ( clkgt_enable_net_516 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_24 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk2_q_reg_25 ( .CK ( ZCTSNET_32 ) , 
    .E ( clkgt_enable_net_584 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk2_q_reg_25 ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk3_q_reg ( .CK ( ZCTSNET_31 ) , 
    .E ( \u_folded_mac/N53 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg ) ) ;
CLKGATETST_X1 \clock_gate_u_folded_mac/trk3_q_reg_26 ( .CK ( ZCTSNET_31 ) , 
    .E ( \u_folded_mac/N39 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_dp_clock_gate_u_folded_mac/trk3_q_reg_26 ) ) ;
CLKGATETST_X1 \clock_gate_u_fsm/idx_q_reg_41 ( .CK ( ZCTSNET_33 ) , 
    .E ( clkgt_enable_net_683 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_clock_gate_u_fsm/idx_q_reg_41 ) ) ;
CLKGATETST_X1 \clock_gate_u_fsm/idx_q_reg_42 ( .CK ( ZCTSNET_33 ) , 
    .E ( clkgt_enable_net_702 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_clock_gate_u_fsm/idx_q_reg_42 ) ) ;
CLKGATETST_X1 \clock_gate_u_fsm/smp_cnt_q_reg ( .CK ( clk ) , 
    .E ( clkgt_enable_net_723 ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_clock_gate_u_fsm/smp_cnt_q_reg ) ) ;
CLKGATETST_X1 \clock_gate_u_shift_reg/deser_q_reg ( .CK ( clk ) , 
    .E ( shift_en ) , .SE ( 1'b0 ) , 
    .GCK ( \clk_clock_gate_u_shift_reg/deser_q_reg ) ) ;
NAND3_X1 ctmi_17731 ( .A1 ( ctmn_14758 ) , .A2 ( ctmn_14759 ) , 
    .A3 ( ctmn_14760 ) , .ZN ( _0_net_ ) ) ;
XOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20364 ( 
    .A ( \DP_OP_397_376_58205_J1/ctmn_16729 ) , 
    .B ( \u_folded_mac/acc_base [3] ) , .Z ( \DP_OP_397_376_58205_J1/N_96 ) ) ;
NOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20365 ( .A1 ( phfnn_1833 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16731 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_63 ) ) ;
OAI21_X1 \DP_OP_397_376_58205_J1/ctmi_20366 ( .B1 ( \u_folded_mac/op_a [3] ) , 
    .B2 ( \u_folded_mac/op_a [4] ) , 
    .A ( \DP_OP_397_376_58205_J1/ctmn_16730 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16731 ) ) ;
CLKBUF_X1 HFSBUF_9651_1822 ( .A ( HFSNET_84 ) , .Z ( HFSNET_81 ) ) ;
NAND3_X1 ctmi_17738 ( .A1 ( state[0] ) , .A2 ( state[1] ) , 
    .A3 ( ctmn_14759 ) , .ZN ( ctmn_14763 ) ) ;
CLKBUF_X1 HFSBUF_9481_1823 ( .A ( HFSNET_84 ) , .Z ( HFSNET_82 ) ) ;
CLKBUF_X1 HFSBUF_9768_1824 ( .A ( HFSNET_84 ) , .Z ( HFSNET_83 ) ) ;
CLKBUF_X1 HFSBUF_10059_1825 ( .A ( HFSNET_87 ) , .Z ( HFSNET_84 ) ) ;
NAND4_X1 ctmi_17745 ( .A1 ( ctmn_14770 ) , .A2 ( ctmn_14759 ) , 
    .A3 ( valid_in ) , .A4 ( state[0] ) , .ZN ( ctmn_14771 ) ) ;
NOR2_X1 ctmi_17746 ( .A1 ( ctmn_14769 ) , .A2 ( ctmn_14768 ) , 
    .ZN ( ctmn_14770 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20367 ( .A1 ( \u_folded_mac/op_a [3] ) , 
    .A2 ( \u_folded_mac/op_a [4] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16730 ) ) ;
NAND2_X1 ctmi_17748 ( .A1 ( \u_fsm/bit_cnt_q [0] ) , 
    .A2 ( \u_fsm/bit_cnt_q [1] ) , .ZN ( ctmn_14769 ) ) ;
CLKBUF_X1 HFSBUF_9316_1826 ( .A ( HFSNET_87 ) , .Z ( HFSNET_85 ) ) ;
INV_X1 ctmi_17750 ( .A ( ctmn_14773 ) , .ZN ( clkgt_enable_net_723 ) ) ;
NAND2_X1 ctmi_17754 ( .A1 ( state[0] ) , .A2 ( HFSNET_47 ) , 
    .ZN ( ctmn_14775 ) ) ;
OAI221_X1 \DP_OP_397_376_58205_J1/ctmi_20368 ( 
    .B1 ( \u_folded_mac/op_w [3] ) , .B2 ( phfnn_1827 ) , 
    .C1 ( \DP_OP_397_376_58205_J1/ctmn_16717 ) , 
    .C2 ( \u_folded_mac/op_w [4] ) , 
    .A ( \DP_OP_397_376_58205_J1/ctmn_16732 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_29 ) ) ;
OR2_X1 ctmi_17757 ( .A1 ( \u_fsm/fl_cnt_d [0] ) , .A2 ( ctmn_14774 ) , 
    .ZN ( ctmn_14777 ) ) ;
CLKBUF_X1 HFSBUF_10238_1827 ( .A ( HFSNET_87 ) , .Z ( HFSNET_86 ) ) ;
NAND2_X1 ctmi_17759 ( .A1 ( phfnn_1638 ) , .A2 ( ctmn_14776 ) , 
    .ZN ( ctmn_14779 ) ) ;
CLKBUF_X1 HFSBUF_10666_1828 ( .A ( copt_net_1880 ) , .Z ( HFSNET_87 ) ) ;
CLKBUF_X1 HFSBUF_6250_1829 ( .A ( HFSNET_102 ) , .Z ( HFSNET_88 ) ) ;
CLKBUF_X1 HFSBUF_7361_1830 ( .A ( HFSNET_102 ) , .Z ( HFSNET_89 ) ) ;
NAND2_X1 ctmi_17765 ( .A1 ( ctmn_14783 ) , .A2 ( ctmn_14759 ) , 
    .ZN ( ctmn_14784 ) ) ;
NAND4_X1 ctmi_17766 ( .A1 ( ctmn_14782 ) , .A2 ( valid_in ) , 
    .A3 ( ctmn_14770 ) , .A4 ( ctmn_14759 ) , .ZN ( ctmn_14783 ) ) ;
OAI211_X1 ctmi_17767 ( .C1 ( ctmn_14794 ) , .C2 ( phfnn_1722 ) , 
    .A ( phfnn_1637 ) , .B ( ctmn_14826 ) , .ZN ( ctmn_14827 ) ) ;
CLKBUF_X1 HFSBUF_6422_1831 ( .A ( HFSNET_93 ) , .Z ( HFSNET_90 ) ) ;
CLKBUF_X1 HFSBUF_6340_1832 ( .A ( HFSNET_93 ) , .Z ( HFSNET_91 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20369 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16718 ) , 
    .A2 ( \u_folded_mac/op_w [4] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16732 ) ) ;
CLKBUF_X1 HFSBUF_6520_1833 ( .A ( HFSNET_93 ) , .Z ( HFSNET_92 ) ) ;
CLKBUF_X1 HFSBUF_7205_1834 ( .A ( HFSNET_102 ) , .Z ( HFSNET_93 ) ) ;
NOR2_X2 ctmi_17773 ( .A1 ( ctmn_14788 ) , .A2 ( ctmn_14789 ) , 
    .ZN ( ctmn_14790 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20370 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16733 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16711 ) , .B1 ( phfnn_1828 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16720 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_46 ) ) ;
NAND2_X1 ctmi_17775 ( .A1 ( \cnt_idx[oc][1] ) , .A2 ( \cnt_idx[oc][2] ) , 
    .ZN ( ctmn_14789 ) ) ;
CLKBUF_X1 HFSBUF_6897_1835 ( .A ( HFSNET_97 ) , .Z ( HFSNET_94 ) ) ;
CLKBUF_X1 HFSBUF_6718_1836 ( .A ( HFSNET_97 ) , .Z ( HFSNET_95 ) ) ;
OAI221_X1 ctmi_17778 ( .B1 ( phfnn_1626 ) , .B2 ( phfnn_1594 ) , 
    .C1 ( phfnn_1626 ) , .C2 ( phfnn_1629 ) , .A ( ctmn_14807 ) , 
    .ZN ( ctmn_14808 ) ) ;
NAND2_X1 ctmi_17779 ( .A1 ( ctmn_14797 ) , .A2 ( ctmn_14790 ) , 
    .ZN ( ctmn_14798 ) ) ;
CLKBUF_X1 HFSBUF_6796_1837 ( .A ( HFSNET_97 ) , .Z ( HFSNET_96 ) ) ;
CLKBUF_X1 HFSBUF_7133_1838 ( .A ( HFSNET_102 ) , .Z ( HFSNET_97 ) ) ;
CLKBUF_X1 HFSBUF_6135_1839 ( .A ( HFSNET_102 ) , .Z ( HFSNET_98 ) ) ;
CLKBUF_X1 HFSBUF_6123_1840 ( .A ( HFSNET_102 ) , .Z ( HFSNET_99 ) ) ;
NAND2_X1 ctmi_17784 ( .A1 ( ctmn_14785 ) , .A2 ( ctmn_14795 ) , 
    .ZN ( ctmn_14800 ) ) ;
CLKBUF_X1 HFSBUF_5931_1841 ( .A ( HFSNET_102 ) , .Z ( HFSNET_100 ) ) ;
NAND2_X1 ctmi_17786 ( .A1 ( HFSNET_4 ) , .A2 ( ctmn_14804 ) , 
    .ZN ( ctmn_14805 ) ) ;
NAND2_X1 ctmi_17787 ( .A1 ( \cnt_idx[oc][1] ) , .A2 ( \cnt_idx[oc][0] ) , 
    .ZN ( ctmn_14802 ) ) ;
CLKBUF_X1 HFSBUF_7905_1842 ( .A ( HFSNET_102 ) , .Z ( HFSNET_101 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20447 ( .A1 ( phfnn_1830 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16753 ) , 
    .B1 ( \u_folded_mac/op_w [7] ) , .B2 ( phfnn_1829 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_90 ) ) ;
INV_X1 HFSINV_8197_1843 ( .A ( HFSNET_104 ) , .ZN ( HFSNET_102 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20440 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16774 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16745 ) , 
    .B1 ( \DP_OP_397_376_58205_J1/ctmn_16762 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16771 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_87 ) ) ;
INV_X1 HFSINV_8526_1844 ( .A ( HFSNET_104 ) , .ZN ( HFSNET_103 ) ) ;
NAND2_X1 ctmi_17793 ( .A1 ( phfnn_1586 ) , .A2 ( ctmn_14761 ) , 
    .ZN ( ctmn_14810 ) ) ;
INV_X1 HFSINV_8693_1845 ( .A ( copt_net_1880 ) , .ZN ( HFSNET_104 ) ) ;
NAND2_X1 ctmi_17795 ( .A1 ( ctmn_14822 ) , .A2 ( ctmn_14825 ) , 
    .ZN ( ctmn_14826 ) ) ;
AND3_X1 ctmi_17796 ( .A1 ( state[1] ) , .A2 ( phfnn_1722 ) , 
    .A3 ( phfnn_1738 ) , .ZN ( ctmn_14822 ) ) ;
NAND2_X1 ctmi_17797 ( .A1 ( phfnn_1614 ) , .A2 ( ctmn_14819 ) , 
    .ZN ( ctmn_14820 ) ) ;
OAI222_X1 ctmi_17798 ( .A1 ( ctmn_14785 ) , .A2 ( ctmn_14812 ) , 
    .B1 ( ctmn_14795 ) , .B2 ( ctmn_14813 ) , .C1 ( ctmn_14800 ) , 
    .C2 ( ctmn_14814 ) , .ZN ( ctmn_14815 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20371 ( .A ( \u_folded_mac/op_w [2] ) , 
    .B ( \u_folded_mac/op_a [3] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16733 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20373 ( .A ( \u_folded_mac/op_a [3] ) , 
    .B ( \u_folded_mac/op_w [3] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16734 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20374 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16726 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16738 ) , 
    .B1 ( \DP_OP_397_376_58205_J1/ctmn_16731 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16739 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_64 ) ) ;
CLKBUF_X1 HFSBUF_13896_1846 ( .A ( copt_net_1880 ) , .Z ( HFSNET_105 ) ) ;
OAI21_X1 ctmi_17803 ( .B1 ( ctmn_14785 ) , .B2 ( ctmn_14817 ) , 
    .A ( ctmn_14818 ) , .ZN ( ctmn_14819 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20375 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16731 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16737 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16738 ) ) ;
AOI22_X1 ctmi_17805 ( .A1 ( \cnt_idx[layer][1] ) , 
    .A2 ( \u_fsm/phase_q[2] [1] ) , .B1 ( phfnn_1594 ) , 
    .B2 ( \u_fsm/phase_q[0] [1] ) , .ZN ( ctmn_14818 ) ) ;
CLKBUF_X1 HFSBUF_12360_1847 ( .A ( copt_net_1880 ) , .Z ( HFSNET_106 ) ) ;
OAI22_X1 ctmi_17807 ( .A1 ( ctmn_14785 ) , .A2 ( ctmn_14823 ) , 
    .B1 ( \cnt_idx[layer][0] ) , .B2 ( ctmn_14824 ) , .ZN ( ctmn_14825 ) ) ;
OAI21_X1 \DP_OP_397_376_58205_J1/ctmi_20376 ( .B1 ( \u_folded_mac/op_a [5] ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16735 ) , 
    .A ( \DP_OP_397_376_58205_J1/ctmn_16736 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16737 ) ) ;
NOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20377 ( .A1 ( \u_folded_mac/op_a [3] ) , 
    .A2 ( \u_folded_mac/op_a [4] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16735 ) ) ;
CLKBUF_X1 HFSBUF_12348_1848 ( .A ( copt_net_1880 ) , .Z ( HFSNET_107 ) ) ;
CLKBUF_X3 ZCTSBUF_1091_2781 ( .A ( ZCTSNET_15 ) , .Z ( ZCTSNET_12 ) ) ;
OAI21_X1 ctmi_17812 ( .B1 ( state[0] ) , .B2 ( en ) , .A ( valid_in ) , 
    .ZN ( ctmn_14830 ) ) ;
BUF_X4 ZCTSBUF_1813_2782 ( .A ( ZCTSNET_15 ) , .Z ( ZCTSNET_13 ) ) ;
NAND3_X1 ctmi_17814 ( .A1 ( ctmn_14758 ) , .A2 ( state[1] ) , 
    .A3 ( ctmn_14759 ) , .ZN ( ctmn_14831 ) ) ;
OAI221_X1 ctmi_17815 ( .B1 ( ctmn_14761 ) , .B2 ( ctmn_14832 ) , 
    .C1 ( phfnn_1576 ) , .C2 ( \cnt_idx[k][2] ) , .A ( ctmn_14833 ) , 
    .ZN ( ctmn_14834 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20378 ( .A1 ( \u_folded_mac/op_a [5] ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16730 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16736 ) ) ;
NOR2_X1 ctmi_17817 ( .A1 ( \cnt_idx[k][0] ) , .A2 ( \cnt_idx[k][1] ) , 
    .ZN ( ctmn_14833 ) ) ;
AOI211_X1 ctmi_17818 ( .C1 ( \cnt_idx[k][2] ) , .C2 ( \cnt_idx[ic][3] ) , 
    .A ( ctmn_14844 ) , .B ( phfnn_1622 ) , .ZN ( ctmn_14848 ) ) ;
NAND4_X1 ctmi_17819 ( .A1 ( ctmn_14839 ) , .A2 ( ctmn_14840 ) , 
    .A3 ( ctmn_14841 ) , .A4 ( ctmn_14843 ) , .ZN ( ctmn_14844 ) ) ;
OAI22_X1 ctmi_17820 ( .A1 ( ctmn_14785 ) , .A2 ( ctmn_14836 ) , 
    .B1 ( \cnt_idx[layer][0] ) , .B2 ( ctmn_14838 ) , .ZN ( ctmn_14839 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20379 ( .A ( \u_folded_mac/op_w [1] ) , 
    .B ( \u_folded_mac/op_a [5] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16739 ) ) ;
NOR2_X1 ctmi_17822 ( .A1 ( ctmn_14837 ) , .A2 ( \cnt_idx[ic][2] ) , 
    .ZN ( ctmn_14838 ) ) ;
NOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20380 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16736 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/N_63 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_72 ) ) ;
OAI21_X1 ctmi_17824 ( .B1 ( ctmn_14795 ) , .B2 ( ctmn_14836 ) , 
    .A ( \cnt_idx[ic][2] ) , .ZN ( ctmn_14840 ) ) ;
NAND2_X1 ctmi_17825 ( .A1 ( \cnt_idx[ic][0] ) , .A2 ( ctmn_14837 ) , 
    .ZN ( ctmn_14841 ) ) ;
NAND2_X1 ctmi_17826 ( .A1 ( \cnt_idx[layer][1] ) , .A2 ( ctmn_14842 ) , 
    .ZN ( ctmn_14843 ) ) ;
AND2_X1 \DP_OP_397_376_58205_J1/ctmi_20381 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16741 ) , 
    .A2 ( \u_folded_mac/acc_base [5] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_105 ) ) ;
NAND2_X1 ctmi_17828 ( .A1 ( phfnn_1576 ) , .A2 ( ctmn_14845 ) , 
    .ZN ( ctmn_14846 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20394 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16748 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16731 ) , 
    .B1 ( \DP_OP_397_376_58205_J1/ctmn_16738 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16739 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_65 ) ) ;
CLKBUF_X1 HFSBUF_13297_1849 ( .A ( HFSNET_113 ) , .Z ( HFSNET_108 ) ) ;
CLKBUF_X1 HFSBUF_12526_1850 ( .A ( HFSNET_113 ) , .Z ( HFSNET_109 ) ) ;
AOI21_X1 ctmi_17832 ( .B1 ( \u_fsm/fl_layer_d [0] ) , 
    .B2 ( \u_fsm/fl_layer_d [1] ) , .A ( ctmn_14872 ) , .ZN ( ctmn_14873 ) ) ;
OAI22_X1 ctmi_17833 ( .A1 ( ctmn_14853 ) , .A2 ( ctmn_14777 ) , 
    .B1 ( ctmn_14850 ) , .B2 ( ctmn_14781 ) , .ZN ( \u_fsm/fl_layer_d [1] ) ) ;
NAND2_X1 ctmi_17834 ( .A1 ( ctmn_14782 ) , .A2 ( phfnn_1602 ) , 
    .ZN ( ctmn_14853 ) ) ;
NAND2_X1 ctmi_17835 ( .A1 ( \u_fsm/fl_layer_q [0] ) , .A2 ( ctmn_14850 ) , 
    .ZN ( ctmn_14851 ) ) ;
OAI221_X1 \DP_OP_397_376_58205_J1/ctmi_20382 ( 
    .B1 ( \u_folded_mac/op_w [4] ) , .B2 ( phfnn_1827 ) , 
    .C1 ( \DP_OP_397_376_58205_J1/ctmn_16717 ) , 
    .C2 ( \u_folded_mac/op_w [5] ) , 
    .A ( \DP_OP_397_376_58205_J1/ctmn_16740 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16741 ) ) ;
CLKBUF_X1 HFSBUF_12808_1851 ( .A ( HFSNET_112 ) , .Z ( HFSNET_110 ) ) ;
NAND4_X1 ctmi_17838 ( .A1 ( sample_cnt[10] ) , .A2 ( sample_cnt[4] ) , 
    .A3 ( phfnn_1733 ) , .A4 ( ctmn_14871 ) , .ZN ( ctmn_14872 ) ) ;
CLKBUF_X1 HFSBUF_12717_1852 ( .A ( HFSNET_112 ) , .Z ( HFSNET_111 ) ) ;
NAND2_X1 ctmi_17840 ( .A1 ( sample_cnt[8] ) , .A2 ( sample_cnt[7] ) , 
    .ZN ( ctmn_14855 ) ) ;
OR4_X1 ctmi_17841 ( .A1 ( sample_cnt[5] ) , .A2 ( sample_cnt[9] ) , 
    .A3 ( ctmn_14856 ) , .A4 ( ctmn_14857 ) , .ZN ( ctmn_14858 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20383 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16718 ) , 
    .A2 ( \u_folded_mac/op_w [5] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16740 ) ) ;
XOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20384 ( 
    .A ( \DP_OP_397_376_58205_J1/ctmn_16741 ) , 
    .B ( \u_folded_mac/acc_base [5] ) , .Z ( \DP_OP_397_376_58205_J1/N_104 ) ) ;
OAI211_X1 ctmi_17844 ( .C1 ( ctmn_14859 ) , .C2 ( ctmn_14860 ) , 
    .A ( ctmn_14861 ) , .B ( ctmn_14862 ) , .ZN ( ctmn_14863 ) ) ;
AND2_X1 ctmi_17845 ( .A1 ( ctmn_14759 ) , .A2 ( ctmn_14782 ) , 
    .ZN ( ctmn_14859 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20396 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16749 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16711 ) , .B1 ( phfnn_1828 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16747 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_49 ) ) ;
NAND2_X1 ctmi_17847 ( .A1 ( sample_cnt[0] ) , .A2 ( ctmn_14860 ) , 
    .ZN ( ctmn_14861 ) ) ;
NAND3_X1 ctmi_17848 ( .A1 ( sample_cnt[1] ) , .A2 ( sample_cnt[0] ) , 
    .A3 ( sample_cnt[2] ) , .ZN ( ctmn_14862 ) ) ;
AOI21_X1 ctmi_17849 ( .B1 ( ctmn_14783 ) , .B2 ( sample_cnt[2] ) , 
    .A ( sample_cnt[0] ) , .ZN ( ctmn_14864 ) ) ;
OAI221_X1 ctmi_17850 ( .B1 ( ctmn_14869 ) , .B2 ( \u_shift_reg/N1 ) , 
    .C1 ( ctmn_14869 ) , .C2 ( \u_fsm/warm_q[0] [1] ) , .A ( ctmn_14827 ) , 
    .ZN ( ctmn_14871 ) ) ;
NAND4_X1 ctmi_17851 ( .A1 ( ctmn_14782 ) , .A2 ( ctmn_14867 ) , 
    .A3 ( ctmn_14868 ) , .A4 ( ctmn_14784 ) , .ZN ( ctmn_14869 ) ) ;
OR2_X1 ctmi_17852 ( .A1 ( ctmn_14779 ) , .A2 ( ctmn_14866 ) , 
    .ZN ( ctmn_14867 ) ) ;
NAND2_X1 ctmi_17853 ( .A1 ( \u_fsm/warm_q[2] [1] ) , 
    .A2 ( \u_fsm/fl_layer_q [1] ) , .ZN ( ctmn_14866 ) ) ;
NAND3_X1 ctmi_17854 ( .A1 ( \u_fsm/warm_q[1] [1] ) , .A2 ( phfnn_1638 ) , 
    .A3 ( phfnn_1602 ) , .ZN ( ctmn_14868 ) ) ;
OAI21_X1 ctmi_17855 ( .B1 ( ctmn_14779 ) , .B2 ( \u_fsm/fl_layer_q [1] ) , 
    .A ( ctmn_14773 ) , .ZN ( \u_shift_reg/N1 ) ) ;
CLKBUF_X1 HFSBUF_13068_1853 ( .A ( HFSNET_113 ) , .Z ( HFSNET_112 ) ) ;
NAND2_X1 ctmi_17870 ( .A1 ( phfnn_1637 ) , .A2 ( ctmn_14826 ) , 
    .ZN ( ctmn_14882 ) ) ;
OAI221_X1 ctmi_17914 ( .B1 ( ctmn_14800 ) , .B2 ( ctmn_14916 ) , 
    .C1 ( ctmn_14800 ) , .C2 ( ctmn_14920 ) , .A ( ctmn_14988 ) , 
    .ZN ( ctmn_14989 ) ) ;
AOI22_X1 ctmi_17915 ( .A1 ( HFSNET_4 ) , .A2 ( \u_folded_mac/trk1_q[3] [4] ) , 
    .B1 ( \u_folded_mac/trk1_q[1] [4] ) , .B2 ( phfnn_1581 ) , 
    .ZN ( ctmn_14916 ) ) ;
CLKBUF_X1 HFSBUF_13427_1854 ( .A ( copt_net_1880 ) , .Z ( HFSNET_113 ) ) ;
AOI22_X1 ctmi_17917 ( .A1 ( \u_folded_mac/trk1_q[2] [4] ) , 
    .A2 ( phfnn_1590 ) , .B1 ( \u_folded_mac/trk1_q[0] [4] ) , 
    .B2 ( phfnn_1591 ) , .ZN ( ctmn_14920 ) ) ;
CLKBUF_X1 HFSBUF_12452_1855 ( .A ( copt_net_1880 ) , .Z ( HFSNET_114 ) ) ;
NAND2_X1 ctmi_17919 ( .A1 ( ctmn_14893 ) , .A2 ( ctmn_14788 ) , 
    .ZN ( ctmn_14918 ) ) ;
CLKBUF_X1 HFSBUF_3808_1856 ( .A ( HFSNET_130 ) , .Z ( HFSNET_115 ) ) ;
AOI221_X1 ctmi_17921 ( .B1 ( \cnt_idx[layer][1] ) , .B2 ( ctmn_14943 ) , 
    .C1 ( \cnt_idx[layer][1] ) , .C2 ( ctmn_14968 ) , .A ( ctmn_14987 ) , 
    .ZN ( ctmn_14988 ) ) ;
NAND4_X1 ctmi_17922 ( .A1 ( ctmn_14925 ) , .A2 ( ctmn_14934_CDR1 ) , 
    .A3 ( ctmn_14937 ) , .A4 ( ctmn_14942_CDR1 ) , .ZN ( ctmn_14943 ) ) ;
AOI22_X1 ctmi_17923 ( .A1 ( \u_folded_mac/trk3_q[6] [4] ) , 
    .A2 ( ctmn_14923 ) , .B1 ( \u_folded_mac/trk3_q[7] [4] ) , 
    .B2 ( HFSNET_29 ) , .ZN ( ctmn_14925 ) ) ;
CLKBUF_X1 HFSBUF_168_1857 ( .A ( HFSNET_128 ) , .Z ( HFSNET_116 ) ) ;
NOR2_X1 ctmi_17925 ( .A1 ( ctmn_14789 ) , .A2 ( \cnt_idx[oc][0] ) , 
    .ZN ( ctmn_14921 ) ) ;
CLKBUF_X1 HFSBUF_1250_1858 ( .A ( HFSNET_128 ) , .Z ( HFSNET_117 ) ) ;
CLKBUF_X1 HFSBUF_693_1859 ( .A ( HFSNET_120 ) , .Z ( HFSNET_118 ) ) ;
AOI22_X1 ctmi_17928 ( .A1 ( \u_folded_mac/trk3_q[10] [4] ) , 
    .A2 ( ctmn_14933 ) , .B1 ( \u_folded_mac/trk3_q[5] [4] ) , 
    .B2 ( ctmn_14929 ) , .ZN ( ctmn_14934_CDR1 ) ) ;
CLKBUF_X1 HFSBUF_946_1860 ( .A ( HFSNET_120 ) , .Z ( HFSNET_119 ) ) ;
NAND2_X1 ctmi_17930 ( .A1 ( \cnt_idx[oc][2] ) , .A2 ( phfnn_1581 ) , 
    .ZN ( ctmn_14926 ) ) ;
CLKBUF_X1 HFSBUF_1046_1861 ( .A ( HFSNET_128 ) , .Z ( HFSNET_120 ) ) ;
CLKBUF_X1 HFSBUF_461_1862 ( .A ( HFSNET_128 ) , .Z ( HFSNET_121 ) ) ;
CLKBUF_X1 HFSBUF_554_1863 ( .A ( HFSNET_128 ) , .Z ( HFSNET_122 ) ) ;
NAND2_X1 ctmi_17934 ( .A1 ( phfnn_1590 ) , .A2 ( ctmn_14804 ) , 
    .ZN ( ctmn_14930 ) ) ;
CLKBUF_X1 HFSBUF_278_1864 ( .A ( HFSNET_128 ) , .Z ( HFSNET_123 ) ) ;
CLKBUF_X1 HFSBUF_1788_1865 ( .A ( HFSNET_126 ) , .Z ( HFSNET_124 ) ) ;
AOI22_X1 ctmi_17937 ( .A1 ( ctmn_14792 ) , 
    .A2 ( \u_folded_mac/trk3_q[15] [4] ) , 
    .B1 ( \u_folded_mac/trk3_q[11] [4] ) , .B2 ( ctmn_14936 ) , 
    .ZN ( ctmn_14937 ) ) ;
CLKBUF_X1 HFSBUF_1704_1866 ( .A ( HFSNET_126 ) , .Z ( HFSNET_125 ) ) ;
CLKBUF_X1 HFSBUF_2015_1867 ( .A ( HFSNET_128 ) , .Z ( HFSNET_126 ) ) ;
AOI22_X1 ctmi_17940 ( .A1 ( \u_folded_mac/trk3_q[12] [4] ) , 
    .A2 ( ctmn_14941 ) , .B1 ( \u_folded_mac/trk3_q[3] [4] ) , 
    .B2 ( HFSNET_31 ) , .ZN ( ctmn_14942_CDR1 ) ) ;
CLKBUF_X1 HFSBUF_2213_1868 ( .A ( HFSNET_128 ) , .Z ( HFSNET_127 ) ) ;
CLKBUF_X1 HFSBUF_2748_1869 ( .A ( HFSNET_130 ) , .Z ( HFSNET_128 ) ) ;
OAI21_X2 ctmTdsLR_1_2866 ( .B1 ( ctmn_15151 ) , .B2 ( ctmn_15023 ) , 
    .A ( tmp_net1878 ) , .ZN ( clkgt_nextstate_net_66 ) ) ;
NOR2_X1 ctmi_17944 ( .A1 ( ctmn_14804 ) , .A2 ( ctmn_14918 ) , 
    .ZN ( ctmn_14940 ) ) ;
NAND4_X1 ctmi_17945 ( .A1 ( ctmn_14950_CDR1 ) , .A2 ( ctmn_14957_CDR1 ) , 
    .A3 ( ctmn_14962_CDR1 ) , .A4 ( ctmn_14967_CDR1 ) , .ZN ( ctmn_14968 ) ) ;
AOI22_X1 ctmi_17946 ( .A1 ( \u_folded_mac/trk3_q[4] [4] ) , 
    .A2 ( ctmn_14945 ) , .B1 ( \u_folded_mac/trk3_q[1] [4] ) , 
    .B2 ( ctmn_14949 ) , .ZN ( ctmn_14950_CDR1 ) ) ;
CLKBUF_X1 HFSBUF_2645_1870 ( .A ( HFSNET_130 ) , .Z ( HFSNET_129 ) ) ;
CLKBUF_X1 HFSBUF_3930_1871 ( .A ( copt_net_1892 ) , .Z ( HFSNET_130 ) ) ;
CLKBUF_X1 HFSBUF_4056_1872 ( .A ( HFSNET_132 ) , .Z ( HFSNET_131 ) ) ;
NOR2_X1 ctmi_17950 ( .A1 ( ctmn_14788 ) , .A2 ( ctmn_14946 ) , 
    .ZN ( ctmn_14947 ) ) ;
NAND2_X1 ctmi_17951 ( .A1 ( ctmn_14893 ) , .A2 ( ctmn_14804 ) , 
    .ZN ( ctmn_14946 ) ) ;
CLKBUF_X1 HFSBUF_4143_1873 ( .A ( copt_net_1880 ) , .Z ( HFSNET_132 ) ) ;
AOI22_X1 ctmi_17953 ( .A1 ( \u_folded_mac/trk3_q[0] [4] ) , 
    .A2 ( ctmn_14956 ) , .B1 ( \u_folded_mac/trk3_q[9] [4] ) , 
    .B2 ( ctmn_14952 ) , .ZN ( ctmn_14957_CDR1 ) ) ;
BUF_X4 ZCTSBUF_440_2783 ( .A ( ZCTSNET_15 ) , .Z ( ZCTSNET_14 ) ) ;
BUF_X4 ZCTSBUF_11757_2784 ( .A ( \clk_dp_clock_gate_u_shift_reg/lb3_q_reg ) , 
    .Z ( ZCTSNET_15 ) ) ;
INV_X1 ZCTSINV_4270_2785 ( .A ( ZCTSNET_29 ) , .ZN ( ZCTSNET_16 ) ) ;
NAND2_X1 ctmi_17957 ( .A1 ( phfnn_1591 ) , .A2 ( ctmn_14804 ) , 
    .ZN ( ctmn_14953 ) ) ;
INV_X1 ZCTSINV_4783_2786 ( .A ( ZCTSNET_29 ) , .ZN ( ZCTSNET_17 ) ) ;
INV_X2 ZCTSINV_3671_2787 ( .A ( ZCTSNET_29 ) , .ZN ( ZCTSNET_18 ) ) ;
AOI22_X1 ctmi_17960 ( .A1 ( \u_folded_mac/trk3_q[14] [4] ) , 
    .A2 ( ctmn_14961 ) , .B1 ( \u_folded_mac/trk3_q[8] [4] ) , 
    .B2 ( ctmn_14959 ) , .ZN ( ctmn_14962_CDR1 ) ) ;
INV_X1 ZCTSINV_5997_2788 ( .A ( ZCTSNET_29 ) , .ZN ( ZCTSNET_19 ) ) ;
INV_X2 ZCTSINV_5626_2789 ( .A ( ZCTSNET_29 ) , .ZN ( ZCTSNET_20 ) ) ;
INV_X1 ZCTSINV_6753_2790 ( .A ( ZCTSNET_29 ) , .ZN ( ZCTSNET_21 ) ) ;
INV_X1 ZCTSINV_9241_2791 ( .A ( ZCTSNET_29 ) , .ZN ( ZCTSNET_22 ) ) ;
AOI22_X1 ctmi_17965 ( .A1 ( \u_folded_mac/trk3_q[2] [4] ) , 
    .A2 ( ctmn_14966 ) , .B1 ( \u_folded_mac/trk3_q[13] [4] ) , 
    .B2 ( ctmn_14964 ) , .ZN ( ctmn_14967_CDR1 ) ) ;
INV_X1 ZCTSINV_8720_2792 ( .A ( ZCTSNET_29 ) , .ZN ( ZCTSNET_23 ) ) ;
INV_X1 ZCTSINV_9747_2793 ( .A ( ZCTSNET_29 ) , .ZN ( ZCTSNET_24 ) ) ;
INV_X1 ZCTSINV_10138_2794 ( .A ( ZCTSNET_29 ) , .ZN ( ZCTSNET_25 ) ) ;
INV_X1 ZCTSINV_10691_2795 ( .A ( ZCTSNET_29 ) , .ZN ( ZCTSNET_26 ) ) ;
NAND4_X1 ctmi_17970 ( .A1 ( ctmn_14973_CDR1 ) , .A2 ( ctmn_14978_CDR1 ) , 
    .A3 ( ctmn_14981_CDR1 ) , .A4 ( ctmn_14986_CDR1 ) , .ZN ( ctmn_14987 ) ) ;
AOI22_X1 ctmi_17971 ( .A1 ( \u_folded_mac/trk2_q[0] [4] ) , 
    .A2 ( phfnn_1737 ) , .B1 ( \u_folded_mac/trk2_q[4] [4] ) , 
    .B2 ( phfnn_1643 ) , .ZN ( ctmn_14973_CDR1 ) ) ;
NAND2_X1 ctmi_17972 ( .A1 ( ctmn_14797 ) , .A2 ( phfnn_1641 ) , 
    .ZN ( ctmn_14969 ) ) ;
INV_X2 ZCTSINV_7654_2796 ( .A ( ZCTSNET_29 ) , .ZN ( ZCTSNET_27 ) ) ;
NAND2_X1 ctmi_17974 ( .A1 ( ctmn_14797 ) , .A2 ( phfnn_1633 ) , 
    .ZN ( ctmn_14971 ) ) ;
INV_X1 ZCTSINV_8142_2797 ( .A ( ZCTSNET_29 ) , .ZN ( ZCTSNET_28 ) ) ;
AOI22_X1 ctmi_17976 ( .A1 ( \u_folded_mac/trk2_q[2] [4] ) , 
    .A2 ( phfnn_1735 ) , .B1 ( \u_folded_mac/trk2_q[6] [4] ) , 
    .B2 ( phfnn_1628 ) , .ZN ( ctmn_14978_CDR1 ) ) ;
NAND2_X1 ctmi_17977 ( .A1 ( phfnn_1629 ) , .A2 ( ctmn_14797 ) , 
    .ZN ( ctmn_14974 ) ) ;
INV_X2 ZCTSINV_11608_2798 ( .A ( \clk_dp_clock_gate_u_shift_reg/lb3_q_reg ) , 
    .ZN ( ZCTSNET_29 ) ) ;
NAND2_X1 ctmi_17979 ( .A1 ( ctmn_14797 ) , .A2 ( ctmn_14921 ) , 
    .ZN ( ctmn_14976 ) ) ;
BUF_X4 ZCTSBUF_857_2799 ( .A ( clk_dp ) , .Z ( ZCTSNET_30 ) ) ;
AOI22_X1 ctmi_17981 ( .A1 ( \u_folded_mac/trk2_q[5] [4] ) , 
    .A2 ( phfnn_1730 ) , .B1 ( phfnn_1626 ) , 
    .B2 ( \u_folded_mac/trk2_q[7] [4] ) , .ZN ( ctmn_14981_CDR1 ) ) ;
NAND2_X1 ctmi_17982 ( .A1 ( ctmn_14797 ) , .A2 ( ctmn_14947 ) , 
    .ZN ( ctmn_14979 ) ) ;
BUF_X4 ZCTSBUF_1761_2800 ( .A ( ZCTSNET_32 ) , .Z ( ZCTSNET_31 ) ) ;
AOI22_X1 ctmi_17984 ( .A1 ( \u_folded_mac/trk2_q[3] [4] ) , 
    .A2 ( phfnn_1723 ) , .B1 ( \u_folded_mac/trk2_q[1] [4] ) , 
    .B2 ( phfnn_1648 ) , .ZN ( ctmn_14986_CDR1 ) ) ;
NAND2_X1 ctmi_17985 ( .A1 ( ctmn_14797 ) , .A2 ( ctmn_14940 ) , 
    .ZN ( ctmn_14982 ) ) ;
CLKBUF_X3 ZCTSBUF_1838_2801 ( .A ( clk_dp ) , .Z ( ZCTSNET_32 ) ) ;
NAND2_X1 ctmi_17987 ( .A1 ( ctmn_14797 ) , .A2 ( phfnn_1640 ) , 
    .ZN ( ctmn_14984 ) ) ;
CLKBUF_X1 ZCTSBUF_703_2802 ( .A ( clk ) , .Z ( ZCTSNET_33 ) ) ;
OAI221_X1 ctmi_17989 ( .B1 ( acc_q[10] ) , .B2 ( ctmn_15000 ) , 
    .C1 ( ctmn_15001 ) , .C2 ( acc_q[11] ) , .A ( ctmn_15002 ) , 
    .ZN ( ctmn_15003 ) ) ;
NAND2_X1 ctmi_17990 ( .A1 ( \cnt_idx[layer][1] ) , .A2 ( ctmn_14999 ) , 
    .ZN ( ctmn_15000 ) ) ;
NOR2_X1 ctmi_17991 ( .A1 ( ctmn_14994 ) , .A2 ( ctmn_14998 ) , 
    .ZN ( ctmn_14999 ) ) ;
NAND4_X1 ctmi_17992 ( .A1 ( ctmn_14990 ) , .A2 ( ctmn_14991 ) , 
    .A3 ( ctmn_14992 ) , .A4 ( ctmn_14993 ) , .ZN ( ctmn_14994 ) ) ;
NOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20385 ( .A1 ( phfnn_1833 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16745 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_82 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20448 ( 
    .A1 ( \DP_OP_397_376_58205_J1/N_90 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16745 ) , 
    .B1 ( \DP_OP_397_376_58205_J1/ctmn_16762 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16775 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_89 ) ) ;
AOI21_X1 \DP_OP_397_376_58205_J1/ctmi_20449 ( .B1 ( \u_folded_mac/op_w [0] ) , 
    .B2 ( \u_folded_mac/op_a [0] ) , .A ( phfnn_1813 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_34 ) ) ;
OAI221_X1 \DP_OP_397_376_58205_J1/ctmi_20451 ( 
    .B1 ( \u_folded_mac/op_w [0] ) , .B2 ( phfnn_1827 ) , 
    .C1 ( \DP_OP_397_376_58205_J1/ctmn_16717 ) , 
    .C2 ( \u_folded_mac/op_w [1] ) , 
    .A ( \DP_OP_397_376_58205_J1/ctmn_16777 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16778 ) ) ;
OAI211_X1 ctmi_17997 ( .C1 ( ctmn_14795 ) , .C2 ( ctmn_14995 ) , 
    .A ( ctmn_14996 ) , .B ( ctmn_14997 ) , .ZN ( ctmn_14998 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20441 ( .A ( \u_folded_mac/op_w [5] ) , 
    .B ( \u_folded_mac/op_a [7] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16774 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20386 ( .A1 ( phfnn_1826 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16744 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16745 ) ) ;
NOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20387 ( .A1 ( \u_folded_mac/op_a [5] ) , 
    .A2 ( \u_folded_mac/op_a [6] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16742 ) ) ;
NAND2_X1 ctmi_18001 ( .A1 ( ctmn_14999 ) , .A2 ( ctmn_14795 ) , 
    .ZN ( ctmn_15001 ) ) ;
INV_X2 ctmTdsLR_1_2860 ( .A ( tmp_net1874 ) , .ZN ( ctmn_14961 ) ) ;
OAI221_X1 ctmi_18003 ( .B1 ( ctmn_14800 ) , .B2 ( ctmn_15004 ) , 
    .C1 ( ctmn_14800 ) , .C2 ( ctmn_15005 ) , .A ( ctmn_15021 ) , 
    .ZN ( ctmn_15022 ) ) ;
AOI22_X1 ctmi_18004 ( .A1 ( HFSNET_4 ) , .A2 ( \u_folded_mac/trk1_q[3] [5] ) , 
    .B1 ( \u_folded_mac/trk1_q[1] [5] ) , .B2 ( phfnn_1581 ) , 
    .ZN ( ctmn_15004 ) ) ;
AOI22_X1 ctmi_18005 ( .A1 ( \u_folded_mac/trk1_q[2] [5] ) , 
    .A2 ( phfnn_1590 ) , .B1 ( \u_folded_mac/trk1_q[0] [5] ) , 
    .B2 ( phfnn_1591 ) , .ZN ( ctmn_15005 ) ) ;
AOI221_X1 ctmi_18006 ( .B1 ( \cnt_idx[layer][1] ) , .B2 ( ctmn_15010 ) , 
    .C1 ( \cnt_idx[layer][1] ) , .C2 ( ctmn_15015 ) , .A ( ctmn_15020 ) , 
    .ZN ( ctmn_15021 ) ) ;
NAND4_X1 ctmi_18007 ( .A1 ( ctmn_15006 ) , .A2 ( ctmn_15007_CDR1 ) , 
    .A3 ( ctmn_15008_CDR1 ) , .A4 ( ctmn_15009 ) , .ZN ( ctmn_15010 ) ) ;
AOI22_X1 ctmi_18008 ( .A1 ( \u_folded_mac/trk3_q[3] [5] ) , 
    .A2 ( HFSNET_31 ) , .B1 ( \u_folded_mac/trk3_q[11] [5] ) , 
    .B2 ( ctmn_14936 ) , .ZN ( ctmn_15006 ) ) ;
AOI22_X1 ctmi_18009 ( .A1 ( \u_folded_mac/trk3_q[6] [5] ) , 
    .A2 ( ctmn_14923 ) , .B1 ( \u_folded_mac/trk3_q[7] [5] ) , 
    .B2 ( HFSNET_29 ) , .ZN ( ctmn_15007_CDR1 ) ) ;
AOI22_X1 ctmi_18010 ( .A1 ( ctmn_14792 ) , 
    .A2 ( \u_folded_mac/trk3_q[15] [5] ) , 
    .B1 ( \u_folded_mac/trk3_q[0] [5] ) , .B2 ( ctmn_14956 ) , 
    .ZN ( ctmn_15008_CDR1 ) ) ;
AOI22_X1 ctmi_18011 ( .A1 ( \u_folded_mac/trk3_q[5] [5] ) , 
    .A2 ( ctmn_14929 ) , .B1 ( \u_folded_mac/trk3_q[2] [5] ) , 
    .B2 ( ctmn_14966 ) , .ZN ( ctmn_15009 ) ) ;
NAND4_X1 ctmi_18012 ( .A1 ( ctmn_15011_CDR1 ) , .A2 ( ctmn_15012 ) , 
    .A3 ( ctmn_15013_CDR1 ) , .A4 ( ctmn_15014_CDR1 ) , .ZN ( ctmn_15015 ) ) ;
AOI22_X1 ctmi_18013 ( .A1 ( \u_folded_mac/trk3_q[1] [5] ) , 
    .A2 ( ctmn_14949 ) , .B1 ( \u_folded_mac/trk3_q[12] [5] ) , 
    .B2 ( ctmn_14941 ) , .ZN ( ctmn_15011_CDR1 ) ) ;
AOI22_X1 ctmi_18014 ( .A1 ( \u_folded_mac/trk3_q[9] [5] ) , 
    .A2 ( ctmn_14952 ) , .B1 ( \u_folded_mac/trk3_q[13] [5] ) , 
    .B2 ( ctmn_14964 ) , .ZN ( ctmn_15012 ) ) ;
AOI22_X1 ctmi_18015 ( .A1 ( \u_folded_mac/trk3_q[4] [5] ) , 
    .A2 ( ctmn_14945 ) , .B1 ( \u_folded_mac/trk3_q[10] [5] ) , 
    .B2 ( ctmn_14933 ) , .ZN ( ctmn_15013_CDR1 ) ) ;
AOI22_X1 ctmi_18016 ( .A1 ( \u_folded_mac/trk3_q[14] [5] ) , 
    .A2 ( ctmn_14961 ) , .B1 ( \u_folded_mac/trk3_q[8] [5] ) , 
    .B2 ( ctmn_14959 ) , .ZN ( ctmn_15014_CDR1 ) ) ;
NAND4_X1 ctmi_18017 ( .A1 ( ctmn_15016_CDR1 ) , .A2 ( ctmn_15017_CDR1 ) , 
    .A3 ( ctmn_15018_CDR1 ) , .A4 ( ctmn_15019_CDR1 ) , .ZN ( ctmn_15020 ) ) ;
AOI22_X1 ctmi_18018 ( .A1 ( \u_folded_mac/trk2_q[6] [5] ) , 
    .A2 ( phfnn_1628 ) , .B1 ( \u_folded_mac/trk2_q[2] [5] ) , 
    .B2 ( phfnn_1735 ) , .ZN ( ctmn_15016_CDR1 ) ) ;
AOI22_X1 ctmi_18019 ( .A1 ( \u_folded_mac/trk2_q[3] [5] ) , 
    .A2 ( phfnn_1723 ) , .B1 ( \u_folded_mac/trk2_q[0] [5] ) , 
    .B2 ( phfnn_1737 ) , .ZN ( ctmn_15017_CDR1 ) ) ;
AOI22_X1 ctmi_18020 ( .A1 ( \u_folded_mac/trk2_q[4] [5] ) , 
    .A2 ( phfnn_1643 ) , .B1 ( phfnn_1626 ) , 
    .B2 ( \u_folded_mac/trk2_q[7] [5] ) , .ZN ( ctmn_15018_CDR1 ) ) ;
AOI22_X1 ctmi_18021 ( .A1 ( \u_folded_mac/trk2_q[5] [5] ) , 
    .A2 ( phfnn_1730 ) , .B1 ( \u_folded_mac/trk2_q[1] [5] ) , 
    .B2 ( phfnn_1648 ) , .ZN ( ctmn_15019_CDR1 ) ) ;
OAI221_X1 ctmi_18022 ( .B1 ( acc_q[11] ) , .B2 ( ctmn_15000 ) , 
    .C1 ( ctmn_15001 ) , .C2 ( acc_q[12] ) , .A ( ctmn_15002 ) , 
    .ZN ( ctmn_15023 ) ) ;
OAI221_X1 ctmi_18023 ( .B1 ( phfnn_1717 ) , .B2 ( ctmn_15046 ) , 
    .C1 ( phfnn_1716 ) , .C2 ( phfnn_1803 ) , .A ( ctmn_15121 ) , 
    .ZN ( ctmn_15122 ) ) ;
OAI221_X1 ctmi_18024 ( .B1 ( acc_q[9] ) , .B2 ( ctmn_15000 ) , 
    .C1 ( ctmn_15001 ) , .C2 ( acc_q[10] ) , .A ( ctmn_15002 ) , 
    .ZN ( ctmn_15024 ) ) ;
NAND2_X1 ctmTdsLR_2_2861 ( .A1 ( ctmn_14921 ) , .A2 ( phfnn_1575 ) , 
    .ZN ( tmp_net1874 ) ) ;
AOI221_X1 ctmi_18026 ( .B1 ( \cnt_idx[layer][1] ) , .B2 ( ctmn_15036 ) , 
    .C1 ( ctmn_15040 ) , .C2 ( phfnn_1594 ) , .A ( ctmn_15045 ) , 
    .ZN ( ctmn_15046 ) ) ;
OR2_X1 ctmi_18027 ( .A1 ( ctmn_15030_CDR1 ) , .A2 ( ctmn_15035_CDR1 ) , 
    .ZN ( ctmn_15036 ) ) ;
NAND4_X1 ctmi_18028 ( .A1 ( ctmn_15026_CDR1 ) , .A2 ( ctmn_15027_CDR1 ) , 
    .A3 ( ctmn_15028_CDR1 ) , .A4 ( ctmn_15029_CDR1 ) , 
    .ZN ( ctmn_15030_CDR1 ) ) ;
AOI22_X1 ctmi_18029 ( .A1 ( HFSNET_29 ) , 
    .A2 ( \u_folded_mac/trk3_q[7] [3] ) , 
    .B1 ( \u_folded_mac/trk3_q[2] [3] ) , .B2 ( ctmn_14966 ) , 
    .ZN ( ctmn_15026_CDR1 ) ) ;
AOI22_X1 ctmi_18030 ( .A1 ( \u_folded_mac/trk3_q[4] [3] ) , 
    .A2 ( ctmn_14945 ) , .B1 ( ctmn_14929 ) , 
    .B2 ( \u_folded_mac/trk3_q[5] [3] ) , .ZN ( ctmn_15027_CDR1 ) ) ;
AOI22_X1 ctmi_18031 ( .A1 ( ctmn_14956 ) , 
    .A2 ( \u_folded_mac/trk3_q[0] [3] ) , 
    .B1 ( \u_folded_mac/trk3_q[8] [3] ) , .B2 ( ctmn_14959 ) , 
    .ZN ( ctmn_15028_CDR1 ) ) ;
AOI22_X1 ctmi_18032 ( .A1 ( ctmn_14961 ) , 
    .A2 ( \u_folded_mac/trk3_q[14] [3] ) , .B1 ( ctmn_14923 ) , 
    .B2 ( \u_folded_mac/trk3_q[6] [3] ) , .ZN ( ctmn_15029_CDR1 ) ) ;
NAND4_X1 ctmi_18033 ( .A1 ( ctmn_15031_CDR1 ) , .A2 ( ctmn_15032_CDR1 ) , 
    .A3 ( ctmn_15033_CDR1 ) , .A4 ( ctmn_15034_CDR1 ) , 
    .ZN ( ctmn_15035_CDR1 ) ) ;
AOI22_X1 ctmi_18034 ( .A1 ( ctmn_14792 ) , 
    .A2 ( \u_folded_mac/trk3_q[15] [3] ) , .B1 ( HFSNET_31 ) , 
    .B2 ( \u_folded_mac/trk3_q[3] [3] ) , .ZN ( ctmn_15031_CDR1 ) ) ;
AOI22_X1 ctmi_18035 ( .A1 ( \u_folded_mac/trk3_q[9] [3] ) , 
    .A2 ( ctmn_14952 ) , .B1 ( ctmn_14941 ) , 
    .B2 ( \u_folded_mac/trk3_q[12] [3] ) , .ZN ( ctmn_15032_CDR1 ) ) ;
AOI22_X1 ctmi_18036 ( .A1 ( \u_folded_mac/trk3_q[11] [3] ) , 
    .A2 ( ctmn_14936 ) , .B1 ( ctmn_14964 ) , 
    .B2 ( \u_folded_mac/trk3_q[13] [3] ) , .ZN ( ctmn_15033_CDR1 ) ) ;
AOI22_X1 ctmi_18037 ( .A1 ( ctmn_14933 ) , 
    .A2 ( \u_folded_mac/trk3_q[10] [3] ) , .B1 ( ctmn_14949 ) , 
    .B2 ( \u_folded_mac/trk3_q[1] [3] ) , .ZN ( ctmn_15034_CDR1 ) ) ;
OAI221_X1 ctmi_18038 ( .B1 ( ctmn_14895 ) , .B2 ( ctmn_15037 ) , 
    .C1 ( ctmn_14918 ) , .C2 ( ctmn_15038 ) , .A ( ctmn_15039 ) , 
    .ZN ( ctmn_15040 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20389 ( .A1 ( \u_folded_mac/op_a [5] ) , 
    .A2 ( \u_folded_mac/op_a [6] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16744 ) ) ;
OAI221_X1 \DP_OP_397_376_58205_J1/ctmi_20390 ( 
    .B1 ( \u_folded_mac/op_w [5] ) , .B2 ( phfnn_1827 ) , 
    .C1 ( \DP_OP_397_376_58205_J1/ctmn_16717 ) , 
    .C2 ( \u_folded_mac/op_w [6] ) , 
    .A ( \DP_OP_397_376_58205_J1/ctmn_16746 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_31 ) ) ;
AOI22_X1 ctmi_18041 ( .A1 ( HFSNET_4 ) , .A2 ( \u_folded_mac/trk1_q[3] [3] ) , 
    .B1 ( phfnn_1581 ) , .B2 ( \u_folded_mac/trk1_q[1] [3] ) , 
    .ZN ( ctmn_15039 ) ) ;
NAND4_X1 ctmi_18042 ( .A1 ( ctmn_15041_CDR1 ) , .A2 ( ctmn_15042_CDR1 ) , 
    .A3 ( ctmn_15043_CDR1 ) , .A4 ( ctmn_15044 ) , .ZN ( ctmn_15045 ) ) ;
AOI22_X1 ctmi_18043 ( .A1 ( \u_folded_mac/trk2_q[6] [3] ) , 
    .A2 ( phfnn_1628 ) , .B1 ( \u_folded_mac/trk2_q[2] [3] ) , 
    .B2 ( phfnn_1735 ) , .ZN ( ctmn_15041_CDR1 ) ) ;
AOI22_X1 ctmi_18044 ( .A1 ( phfnn_1723 ) , 
    .A2 ( \u_folded_mac/trk2_q[3] [3] ) , .B1 ( phfnn_1626 ) , 
    .B2 ( \u_folded_mac/trk2_q[7] [3] ) , .ZN ( ctmn_15042_CDR1 ) ) ;
AOI22_X1 ctmi_18045 ( .A1 ( phfnn_1737 ) , 
    .A2 ( \u_folded_mac/trk2_q[0] [3] ) , .B1 ( phfnn_1643 ) , 
    .B2 ( \u_folded_mac/trk2_q[4] [3] ) , .ZN ( ctmn_15043_CDR1 ) ) ;
AOI22_X1 ctmi_18046 ( .A1 ( phfnn_1648 ) , 
    .A2 ( \u_folded_mac/trk2_q[1] [3] ) , .B1 ( phfnn_1730 ) , 
    .B2 ( \u_folded_mac/trk2_q[5] [3] ) , .ZN ( ctmn_15044 ) ) ;
INV_X2 ctmTdsLR_1_2862 ( .A ( tmp_net1875 ) , .ZN ( ctmn_14923 ) ) ;
NAND2_X1 ctmTdsLR_2_2863 ( .A1 ( ctmn_14807 ) , .A2 ( ctmn_14921 ) , 
    .ZN ( tmp_net1875 ) ) ;
OAI221_X1 ctmi_18049 ( .B1 ( ctmn_15024 ) , .B2 ( phfnn_1799 ) , 
    .C1 ( ctmn_15095 ) , .C2 ( ctmn_15096 ) , .A ( phfnn_1817 ) , 
    .ZN ( ctmn_15121 ) ) ;
INV_X2 ctmTdsLR_1_2864 ( .A ( tmp_net1876 ) , .ZN ( ctmn_14941 ) ) ;
OAI21_X1 ctmi_18051 ( .B1 ( phfnn_1718 ) , .B2 ( ctmn_15073 ) , 
    .A ( ctmn_15094 ) , .ZN ( ctmn_15095 ) ) ;
OAI221_X1 ctmi_18052 ( .B1 ( acc_q[8] ) , .B2 ( ctmn_15001 ) , 
    .C1 ( ctmn_15000 ) , .C2 ( acc_q[7] ) , .A ( ctmn_15002 ) , 
    .ZN ( ctmn_15050 ) ) ;
NAND2_X1 ctmTdsLR_2_2865 ( .A1 ( \cnt_idx[oc][3] ) , .A2 ( ctmn_14940 ) , 
    .ZN ( tmp_net1876 ) ) ;
AOI221_X1 ctmi_18054 ( .B1 ( \cnt_idx[layer][1] ) , .B2 ( ctmn_15063 ) , 
    .C1 ( ctmn_15067 ) , .C2 ( phfnn_1594 ) , .A ( ctmn_15072 ) , 
    .ZN ( ctmn_15073 ) ) ;
NAND3_X1 ctmi_18055 ( .A1 ( ctmn_15052 ) , .A2 ( ctmn_15053 ) , 
    .A3 ( ctmn_15062 ) , .ZN ( ctmn_15063 ) ) ;
AOI22_X1 ctmi_18056 ( .A1 ( ctmn_14792 ) , 
    .A2 ( \u_folded_mac/trk3_q[15] [0] ) , 
    .B1 ( \u_folded_mac/trk3_q[10] [0] ) , .B2 ( ctmn_14933 ) , 
    .ZN ( ctmn_15052 ) ) ;
AOI22_X1 ctmi_18057 ( .A1 ( \u_folded_mac/trk3_q[6] [0] ) , 
    .A2 ( ctmn_14923 ) , .B1 ( \u_folded_mac/trk3_q[14] [0] ) , 
    .B2 ( ctmn_14961 ) , .ZN ( ctmn_15053 ) ) ;
AOI221_X1 ctmi_18058 ( .B1 ( ctmn_14807 ) , .B2 ( ctmn_15058 ) , 
    .C1 ( \u_folded_mac/trk3_q[4] [0] ) , .C2 ( ctmn_14945 ) , 
    .A ( ctmn_15061 ) , .ZN ( ctmn_15062 ) ) ;
NAND4_X1 ctmi_18059 ( .A1 ( ctmn_15054 ) , .A2 ( ctmn_15055 ) , 
    .A3 ( ctmn_15056 ) , .A4 ( ctmn_15057 ) , .ZN ( ctmn_15058 ) ) ;
AOI22_X1 ctmi_18060 ( .A1 ( \u_folded_mac/trk3_q[2] [0] ) , 
    .A2 ( phfnn_1640 ) , .B1 ( \u_folded_mac/trk3_q[1] [0] ) , 
    .B2 ( ctmn_14947 ) , .ZN ( ctmn_15054 ) ) ;
AOI22_X1 ctmi_18061 ( .A1 ( ctmn_14790 ) , 
    .A2 ( \u_folded_mac/trk3_q[7] [0] ) , 
    .B1 ( \u_folded_mac/trk3_q[5] [0] ) , .B2 ( phfnn_1633 ) , 
    .ZN ( ctmn_15055 ) ) ;
NAND2_X1 ctmi_18062 ( .A1 ( \u_folded_mac/trk3_q[0] [0] ) , 
    .A2 ( phfnn_1641 ) , .ZN ( ctmn_15056 ) ) ;
NAND2_X1 ctmi_18063 ( .A1 ( \u_folded_mac/trk3_q[3] [0] ) , 
    .A2 ( HFSNET_31 ) , .ZN ( ctmn_15057 ) ) ;
AOI21_X1 ctmi_18064 ( .B1 ( ctmn_15059 ) , .B2 ( ctmn_15060 ) , 
    .A ( ctmn_14807 ) , .ZN ( ctmn_15061 ) ) ;
AOI222_X1 ctmi_18065 ( .A1 ( phfnn_1629 ) , 
    .A2 ( \u_folded_mac/trk3_q[11] [0] ) , 
    .B1 ( \u_folded_mac/trk3_q[13] [0] ) , .B2 ( phfnn_1633 ) , 
    .C1 ( \u_folded_mac/trk3_q[12] [0] ) , .C2 ( ctmn_14940 ) , 
    .ZN ( ctmn_15059 ) ) ;
AOI22_X1 ctmi_18066 ( .A1 ( \u_folded_mac/trk3_q[8] [0] ) , 
    .A2 ( phfnn_1641 ) , .B1 ( \u_folded_mac/trk3_q[9] [0] ) , 
    .B2 ( ctmn_14947 ) , .ZN ( ctmn_15060 ) ) ;
OAI221_X1 ctmi_18067 ( .B1 ( ctmn_14895 ) , .B2 ( ctmn_15064 ) , 
    .C1 ( ctmn_15065 ) , .C2 ( ctmn_14918 ) , .A ( ctmn_15066 ) , 
    .ZN ( ctmn_15067 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20391 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16718 ) , 
    .A2 ( \u_folded_mac/op_w [6] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16746 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20392 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16747 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16711 ) , .B1 ( phfnn_1828 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16734 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_48 ) ) ;
AOI22_X1 ctmi_18070 ( .A1 ( HFSNET_4 ) , .A2 ( \u_folded_mac/trk1_q[3] [0] ) , 
    .B1 ( phfnn_1581 ) , .B2 ( \u_folded_mac/trk1_q[1] [0] ) , 
    .ZN ( ctmn_15066 ) ) ;
NAND4_X1 ctmi_18071 ( .A1 ( ctmn_15068_CDR1 ) , .A2 ( ctmn_15069_CDR1 ) , 
    .A3 ( ctmn_15070_CDR1 ) , .A4 ( ctmn_15071_CDR1 ) , .ZN ( ctmn_15072 ) ) ;
AOI22_X1 ctmi_18072 ( .A1 ( \u_folded_mac/trk2_q[3] [0] ) , 
    .A2 ( phfnn_1723 ) , .B1 ( \u_folded_mac/trk2_q[6] [0] ) , 
    .B2 ( phfnn_1628 ) , .ZN ( ctmn_15068_CDR1 ) ) ;
AOI22_X1 ctmi_18073 ( .A1 ( \u_folded_mac/trk2_q[2] [0] ) , 
    .A2 ( phfnn_1735 ) , .B1 ( phfnn_1626 ) , 
    .B2 ( \u_folded_mac/trk2_q[7] [0] ) , .ZN ( ctmn_15069_CDR1 ) ) ;
AOI22_X1 ctmi_18074 ( .A1 ( \u_folded_mac/trk2_q[0] [0] ) , 
    .A2 ( phfnn_1737 ) , .B1 ( \u_folded_mac/trk2_q[1] [0] ) , 
    .B2 ( phfnn_1648 ) , .ZN ( ctmn_15070_CDR1 ) ) ;
AOI22_X1 ctmi_18075 ( .A1 ( \u_folded_mac/trk2_q[5] [0] ) , 
    .A2 ( phfnn_1730 ) , .B1 ( \u_folded_mac/trk2_q[4] [0] ) , 
    .B2 ( phfnn_1643 ) , .ZN ( ctmn_15071_CDR1 ) ) ;
OAI21_X1 ctmi_18076 ( .B1 ( phfnn_1802 ) , .B2 ( ctmn_15050 ) , 
    .A ( ctmn_15093 ) , .ZN ( ctmn_15094 ) ) ;
NAND2_X1 ctmTdsLR_2_2867 ( .A1 ( tmp_net1877 ) , .A2 ( ctmn_15022 ) , 
    .ZN ( tmp_net1878 ) ) ;
OAI221_X1 ctmi_18078 ( .B1 ( ctmn_14800 ) , .B2 ( ctmn_15075 ) , 
    .C1 ( ctmn_14800 ) , .C2 ( ctmn_15076 ) , .A ( ctmn_15092 ) , 
    .ZN ( ctmn_15093 ) ) ;
AOI22_X1 ctmi_18079 ( .A1 ( HFSNET_4 ) , .A2 ( \u_folded_mac/trk1_q[3] [1] ) , 
    .B1 ( phfnn_1581 ) , .B2 ( \u_folded_mac/trk1_q[1] [1] ) , 
    .ZN ( ctmn_15075 ) ) ;
AOI22_X1 ctmi_18080 ( .A1 ( phfnn_1590 ) , 
    .A2 ( \u_folded_mac/trk1_q[2] [1] ) , 
    .B1 ( \u_folded_mac/trk1_q[0] [1] ) , .B2 ( phfnn_1591 ) , 
    .ZN ( ctmn_15076 ) ) ;
AOI221_X1 ctmi_18081 ( .B1 ( \cnt_idx[layer][1] ) , .B2 ( ctmn_15081 ) , 
    .C1 ( \cnt_idx[layer][1] ) , .C2 ( ctmn_15086 ) , .A ( ctmn_15091 ) , 
    .ZN ( ctmn_15092 ) ) ;
NAND4_X1 ctmi_18082 ( .A1 ( ctmn_15077 ) , .A2 ( ctmn_15078_CDR1 ) , 
    .A3 ( ctmn_15079_CDR1 ) , .A4 ( ctmn_15080_CDR1 ) , .ZN ( ctmn_15081 ) ) ;
AOI22_X1 ctmi_18083 ( .A1 ( \u_folded_mac/trk3_q[2] [1] ) , 
    .A2 ( ctmn_14966 ) , .B1 ( \u_folded_mac/trk3_q[5] [1] ) , 
    .B2 ( ctmn_14929 ) , .ZN ( ctmn_15077 ) ) ;
AOI22_X1 ctmi_18084 ( .A1 ( \u_folded_mac/trk3_q[12] [1] ) , 
    .A2 ( ctmn_14941 ) , .B1 ( \u_folded_mac/trk3_q[1] [1] ) , 
    .B2 ( ctmn_14949 ) , .ZN ( ctmn_15078_CDR1 ) ) ;
AOI22_X1 ctmi_18085 ( .A1 ( \u_folded_mac/trk3_q[3] [1] ) , 
    .A2 ( HFSNET_31 ) , .B1 ( ctmn_14792 ) , 
    .B2 ( \u_folded_mac/trk3_q[15] [1] ) , .ZN ( ctmn_15079_CDR1 ) ) ;
AOI22_X1 ctmi_18086 ( .A1 ( \u_folded_mac/trk3_q[7] [1] ) , 
    .A2 ( HFSNET_29 ) , .B1 ( \u_folded_mac/trk3_q[11] [1] ) , 
    .B2 ( ctmn_14936 ) , .ZN ( ctmn_15080_CDR1 ) ) ;
NAND4_X1 ctmi_18087 ( .A1 ( ctmn_15082 ) , .A2 ( ctmn_15083_CDR1 ) , 
    .A3 ( ctmn_15084 ) , .A4 ( ctmn_15085_CDR1 ) , .ZN ( ctmn_15086 ) ) ;
AOI22_X1 ctmi_18088 ( .A1 ( \u_folded_mac/trk3_q[4] [1] ) , 
    .A2 ( ctmn_14945 ) , .B1 ( \u_folded_mac/trk3_q[10] [1] ) , 
    .B2 ( ctmn_14933 ) , .ZN ( ctmn_15082 ) ) ;
AOI22_X1 ctmi_18089 ( .A1 ( \u_folded_mac/trk3_q[8] [1] ) , 
    .A2 ( ctmn_14959 ) , .B1 ( \u_folded_mac/trk3_q[9] [1] ) , 
    .B2 ( ctmn_14952 ) , .ZN ( ctmn_15083_CDR1 ) ) ;
AOI22_X1 ctmi_18090 ( .A1 ( \u_folded_mac/trk3_q[13] [1] ) , 
    .A2 ( ctmn_14964 ) , .B1 ( \u_folded_mac/trk3_q[0] [1] ) , 
    .B2 ( ctmn_14956 ) , .ZN ( ctmn_15084 ) ) ;
AOI22_X1 ctmi_18091 ( .A1 ( \u_folded_mac/trk3_q[14] [1] ) , 
    .A2 ( ctmn_14961 ) , .B1 ( \u_folded_mac/trk3_q[6] [1] ) , 
    .B2 ( ctmn_14923 ) , .ZN ( ctmn_15085_CDR1 ) ) ;
NAND4_X1 ctmi_18092 ( .A1 ( ctmn_15087_CDR1 ) , .A2 ( ctmn_15088_CDR1 ) , 
    .A3 ( ctmn_15089_CDR1 ) , .A4 ( ctmn_15090_CDR1 ) , .ZN ( ctmn_15091 ) ) ;
AOI22_X1 ctmi_18093 ( .A1 ( \u_folded_mac/trk2_q[0] [1] ) , 
    .A2 ( phfnn_1737 ) , .B1 ( \u_folded_mac/trk2_q[4] [1] ) , 
    .B2 ( phfnn_1643 ) , .ZN ( ctmn_15087_CDR1 ) ) ;
AOI22_X1 ctmi_18094 ( .A1 ( \u_folded_mac/trk2_q[3] [1] ) , 
    .A2 ( phfnn_1723 ) , .B1 ( \u_folded_mac/trk2_q[6] [1] ) , 
    .B2 ( phfnn_1628 ) , .ZN ( ctmn_15088_CDR1 ) ) ;
AOI22_X1 ctmi_18095 ( .A1 ( \u_folded_mac/trk2_q[1] [1] ) , 
    .A2 ( phfnn_1648 ) , .B1 ( \u_folded_mac/trk2_q[5] [1] ) , 
    .B2 ( phfnn_1730 ) , .ZN ( ctmn_15089_CDR1 ) ) ;
AOI22_X1 ctmi_18096 ( .A1 ( \u_folded_mac/trk2_q[2] [1] ) , 
    .A2 ( phfnn_1735 ) , .B1 ( phfnn_1626 ) , 
    .B2 ( \u_folded_mac/trk2_q[7] [1] ) , .ZN ( ctmn_15090_CDR1 ) ) ;
OAI221_X1 ctmi_18097 ( .B1 ( acc_q[9] ) , .B2 ( ctmn_15001 ) , 
    .C1 ( ctmn_15000 ) , .C2 ( acc_q[8] ) , .A ( ctmn_15002 ) , 
    .ZN ( ctmn_15096 ) ) ;
INV_X1 ctmTdsLR_3_2868 ( .A ( HFSNET_0 ) , .ZN ( tmp_net1877 ) ) ;
CLKBUF_X1 copt_h_inst_2872 ( .A ( copt_net_1882 ) , .Z ( copt_net_1881 ) ) ;
CLKBUF_X1 copt_h_inst_2873 ( .A ( copt_net_1883 ) , .Z ( copt_net_1882 ) ) ;
AOI221_X1 ctmi_18101 ( .B1 ( \cnt_idx[layer][1] ) , .B2 ( ctmn_15109 ) , 
    .C1 ( ctmn_15113 ) , .C2 ( phfnn_1594 ) , .A ( ctmn_15118 ) , 
    .ZN ( ctmn_15119 ) ) ;
OR2_X1 ctmi_18102 ( .A1 ( ctmn_15103_CDR1 ) , .A2 ( ctmn_15108_CDR1 ) , 
    .ZN ( ctmn_15109 ) ) ;
NAND4_X1 ctmi_18103 ( .A1 ( ctmn_15099 ) , .A2 ( ctmn_15100 ) , 
    .A3 ( ctmn_15101_CDR1 ) , .A4 ( ctmn_15102_CDR1 ) , 
    .ZN ( ctmn_15103_CDR1 ) ) ;
AOI22_X1 ctmi_18104 ( .A1 ( \u_folded_mac/trk3_q[0] [2] ) , 
    .A2 ( ctmn_14956 ) , .B1 ( HFSNET_29 ) , 
    .B2 ( \u_folded_mac/trk3_q[7] [2] ) , .ZN ( ctmn_15099 ) ) ;
AOI22_X1 ctmi_18105 ( .A1 ( \u_folded_mac/trk3_q[3] [2] ) , 
    .A2 ( HFSNET_31 ) , .B1 ( \u_folded_mac/trk3_q[11] [2] ) , 
    .B2 ( ctmn_14936 ) , .ZN ( ctmn_15100 ) ) ;
AOI22_X1 ctmi_18106 ( .A1 ( \u_folded_mac/trk3_q[12] [2] ) , 
    .A2 ( ctmn_14941 ) , .B1 ( \u_folded_mac/trk3_q[13] [2] ) , 
    .B2 ( ctmn_14964 ) , .ZN ( ctmn_15101_CDR1 ) ) ;
AOI22_X1 ctmi_18107 ( .A1 ( \u_folded_mac/trk3_q[5] [2] ) , 
    .A2 ( ctmn_14929 ) , .B1 ( \u_folded_mac/trk3_q[2] [2] ) , 
    .B2 ( ctmn_14966 ) , .ZN ( ctmn_15102_CDR1 ) ) ;
NAND4_X1 ctmi_18108 ( .A1 ( ctmn_15104_CDR1 ) , .A2 ( ctmn_15105 ) , 
    .A3 ( ctmn_15106 ) , .A4 ( ctmn_15107_CDR1 ) , .ZN ( ctmn_15108_CDR1 ) ) ;
AOI22_X1 ctmi_18109 ( .A1 ( \u_folded_mac/trk3_q[4] [2] ) , 
    .A2 ( ctmn_14945 ) , .B1 ( \u_folded_mac/trk3_q[1] [2] ) , 
    .B2 ( ctmn_14949 ) , .ZN ( ctmn_15104_CDR1 ) ) ;
AOI22_X1 ctmi_18110 ( .A1 ( \u_folded_mac/trk3_q[14] [2] ) , 
    .A2 ( ctmn_14961 ) , .B1 ( \u_folded_mac/trk3_q[6] [2] ) , 
    .B2 ( ctmn_14923 ) , .ZN ( ctmn_15105 ) ) ;
AOI22_X1 ctmi_18111 ( .A1 ( ctmn_14792 ) , 
    .A2 ( \u_folded_mac/trk3_q[15] [2] ) , 
    .B1 ( \u_folded_mac/trk3_q[9] [2] ) , .B2 ( ctmn_14952 ) , 
    .ZN ( ctmn_15106 ) ) ;
AOI22_X1 ctmi_18112 ( .A1 ( \u_folded_mac/trk3_q[10] [2] ) , 
    .A2 ( ctmn_14933 ) , .B1 ( \u_folded_mac/trk3_q[8] [2] ) , 
    .B2 ( ctmn_14959 ) , .ZN ( ctmn_15107_CDR1 ) ) ;
OAI221_X1 ctmi_18113 ( .B1 ( ctmn_14895 ) , .B2 ( ctmn_15110 ) , 
    .C1 ( ctmn_14918 ) , .C2 ( ctmn_15111 ) , .A ( ctmn_15112 ) , 
    .ZN ( ctmn_15113 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20393 ( .A ( \u_folded_mac/op_a [3] ) , 
    .B ( \u_folded_mac/op_w [4] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16747 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20395 ( .A ( \u_folded_mac/op_w [2] ) , 
    .B ( \u_folded_mac/op_a [5] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16748 ) ) ;
AOI22_X1 ctmi_18116 ( .A1 ( HFSNET_4 ) , .A2 ( \u_folded_mac/trk1_q[3] [2] ) , 
    .B1 ( phfnn_1581 ) , .B2 ( \u_folded_mac/trk1_q[1] [2] ) , 
    .ZN ( ctmn_15112 ) ) ;
NAND4_X1 ctmi_18117 ( .A1 ( ctmn_15114_CDR1 ) , .A2 ( ctmn_15115_CDR1 ) , 
    .A3 ( ctmn_15116_CDR1 ) , .A4 ( ctmn_15117 ) , .ZN ( ctmn_15118 ) ) ;
AOI22_X1 ctmi_18118 ( .A1 ( \u_folded_mac/trk2_q[3] [2] ) , 
    .A2 ( phfnn_1723 ) , .B1 ( phfnn_1737 ) , 
    .B2 ( \u_folded_mac/trk2_q[0] [2] ) , .ZN ( ctmn_15114_CDR1 ) ) ;
AOI22_X1 ctmi_18119 ( .A1 ( phfnn_1643 ) , 
    .A2 ( \u_folded_mac/trk2_q[4] [2] ) , 
    .B1 ( \u_folded_mac/trk2_q[1] [2] ) , .B2 ( phfnn_1648 ) , 
    .ZN ( ctmn_15115_CDR1 ) ) ;
AOI22_X1 ctmi_18120 ( .A1 ( \u_folded_mac/trk2_q[5] [2] ) , 
    .A2 ( phfnn_1730 ) , .B1 ( phfnn_1626 ) , 
    .B2 ( \u_folded_mac/trk2_q[7] [2] ) , .ZN ( ctmn_15116_CDR1 ) ) ;
AOI22_X1 ctmi_18121 ( .A1 ( \u_folded_mac/trk2_q[2] [2] ) , 
    .A2 ( phfnn_1735 ) , .B1 ( \u_folded_mac/trk2_q[6] [2] ) , 
    .B2 ( phfnn_1628 ) , .ZN ( ctmn_15117 ) ) ;
AOI22_X1 ctmi_18122 ( .A1 ( ctmn_15126 ) , .A2 ( ctmn_15145 ) , 
    .B1 ( ctmn_15023 ) , .B2 ( ctmn_15022 ) , .ZN ( ctmn_15146 ) ) ;
NAND2_X1 ctmi_18123 ( .A1 ( ctmn_15002 ) , .A2 ( ctmn_15125 ) , 
    .ZN ( ctmn_15126 ) ) ;
OAI211_X1 ctmi_18124 ( .C1 ( ctmn_14795 ) , .C2 ( ctmn_15124 ) , 
    .A ( ctmn_14999 ) , .B ( ctmn_14995 ) , .ZN ( ctmn_15125 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20452 ( .A1 ( \u_folded_mac/op_w [1] ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16718 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16777 ) ) ;
OAI221_X1 ctmi_18126 ( .B1 ( ctmn_14800 ) , .B2 ( ctmn_15127 ) , 
    .C1 ( ctmn_14800 ) , .C2 ( ctmn_15128 ) , .A ( ctmn_15144 ) , 
    .ZN ( ctmn_15145 ) ) ;
AOI22_X1 ctmi_18127 ( .A1 ( HFSNET_4 ) , .A2 ( \u_folded_mac/trk1_q[3] [6] ) , 
    .B1 ( \u_folded_mac/trk1_q[1] [6] ) , .B2 ( phfnn_1581 ) , 
    .ZN ( ctmn_15127 ) ) ;
AOI22_X1 ctmi_18128 ( .A1 ( \u_folded_mac/trk1_q[2] [6] ) , 
    .A2 ( phfnn_1590 ) , .B1 ( \u_folded_mac/trk1_q[0] [6] ) , 
    .B2 ( phfnn_1591 ) , .ZN ( ctmn_15128 ) ) ;
AOI221_X1 ctmi_18129 ( .B1 ( \cnt_idx[layer][1] ) , .B2 ( ctmn_15133 ) , 
    .C1 ( \cnt_idx[layer][1] ) , .C2 ( ctmn_15138 ) , .A ( ctmn_15143 ) , 
    .ZN ( ctmn_15144 ) ) ;
NAND4_X1 ctmi_18130 ( .A1 ( ctmn_15129_CDR1 ) , .A2 ( ctmn_15130_CDR1 ) , 
    .A3 ( ctmn_15131 ) , .A4 ( ctmn_15132_CDR1 ) , .ZN ( ctmn_15133 ) ) ;
AOI22_X1 ctmi_18131 ( .A1 ( \u_folded_mac/trk3_q[1] [6] ) , 
    .A2 ( ctmn_14949 ) , .B1 ( \u_folded_mac/trk3_q[10] [6] ) , 
    .B2 ( ctmn_14933 ) , .ZN ( ctmn_15129_CDR1 ) ) ;
AOI22_X1 ctmi_18132 ( .A1 ( \u_folded_mac/trk3_q[6] [6] ) , 
    .A2 ( ctmn_14923 ) , .B1 ( \u_folded_mac/trk3_q[7] [6] ) , 
    .B2 ( HFSNET_29 ) , .ZN ( ctmn_15130_CDR1 ) ) ;
AOI22_X1 ctmi_18133 ( .A1 ( ctmn_14792 ) , 
    .A2 ( \u_folded_mac/trk3_q[15] [6] ) , 
    .B1 ( \u_folded_mac/trk3_q[0] [6] ) , .B2 ( ctmn_14956 ) , 
    .ZN ( ctmn_15131 ) ) ;
AOI22_X1 ctmi_18134 ( .A1 ( \u_folded_mac/trk3_q[14] [6] ) , 
    .A2 ( ctmn_14961 ) , .B1 ( \u_folded_mac/trk3_q[5] [6] ) , 
    .B2 ( ctmn_14929 ) , .ZN ( ctmn_15132_CDR1 ) ) ;
NAND4_X1 ctmi_18135 ( .A1 ( ctmn_15134 ) , .A2 ( ctmn_15135 ) , 
    .A3 ( ctmn_15136 ) , .A4 ( ctmn_15137 ) , .ZN ( ctmn_15138 ) ) ;
AOI22_X1 ctmi_18136 ( .A1 ( \u_folded_mac/trk3_q[3] [6] ) , 
    .A2 ( HFSNET_31 ) , .B1 ( \u_folded_mac/trk3_q[13] [6] ) , 
    .B2 ( ctmn_14964 ) , .ZN ( ctmn_15134 ) ) ;
AOI22_X1 ctmi_18137 ( .A1 ( \u_folded_mac/trk3_q[8] [6] ) , 
    .A2 ( ctmn_14959 ) , .B1 ( \u_folded_mac/trk3_q[12] [6] ) , 
    .B2 ( ctmn_14941 ) , .ZN ( ctmn_15135 ) ) ;
AOI22_X1 ctmi_18138 ( .A1 ( \u_folded_mac/trk3_q[9] [6] ) , 
    .A2 ( ctmn_14952 ) , .B1 ( \u_folded_mac/trk3_q[2] [6] ) , 
    .B2 ( ctmn_14966 ) , .ZN ( ctmn_15136 ) ) ;
AOI22_X1 ctmi_18139 ( .A1 ( \u_folded_mac/trk3_q[4] [6] ) , 
    .A2 ( ctmn_14945 ) , .B1 ( \u_folded_mac/trk3_q[11] [6] ) , 
    .B2 ( ctmn_14936 ) , .ZN ( ctmn_15137 ) ) ;
NAND4_X1 ctmi_18140 ( .A1 ( ctmn_15139_CDR1 ) , .A2 ( ctmn_15140_CDR1 ) , 
    .A3 ( ctmn_15141_CDR1 ) , .A4 ( ctmn_15142_CDR1 ) , .ZN ( ctmn_15143 ) ) ;
AOI22_X1 ctmi_18141 ( .A1 ( \u_folded_mac/trk2_q[6] [6] ) , 
    .A2 ( phfnn_1628 ) , .B1 ( \u_folded_mac/trk2_q[2] [6] ) , 
    .B2 ( phfnn_1735 ) , .ZN ( ctmn_15139_CDR1 ) ) ;
AOI22_X1 ctmi_18142 ( .A1 ( \u_folded_mac/trk2_q[1] [6] ) , 
    .A2 ( phfnn_1648 ) , .B1 ( phfnn_1626 ) , 
    .B2 ( \u_folded_mac/trk2_q[7] [6] ) , .ZN ( ctmn_15140_CDR1 ) ) ;
AOI22_X1 ctmi_18143 ( .A1 ( \u_folded_mac/trk2_q[3] [6] ) , 
    .A2 ( phfnn_1723 ) , .B1 ( \u_folded_mac/trk2_q[0] [6] ) , 
    .B2 ( phfnn_1737 ) , .ZN ( ctmn_15141_CDR1 ) ) ;
AOI22_X1 ctmi_18144 ( .A1 ( \u_folded_mac/trk2_q[4] [6] ) , 
    .A2 ( phfnn_1643 ) , .B1 ( \u_folded_mac/trk2_q[5] [6] ) , 
    .B2 ( phfnn_1730 ) , .ZN ( ctmn_15142_CDR1 ) ) ;
CLKBUF_X1 copt_h_inst_2874 ( .A ( copt_net_1884 ) , .Z ( copt_net_1883 ) ) ;
CLKBUF_X1 copt_h_inst_2875 ( .A ( copt_net_1885 ) , .Z ( copt_net_1884 ) ) ;
AND3_X1 ctmi_18147 ( .A1 ( ctmn_14761 ) , .A2 ( phfnn_1614 ) , 
    .A3 ( phfnn_1691 ) , .ZN ( ctmn_15150 ) ) ;
CLKBUF_X1 copt_h_inst_2876 ( .A ( copt_net_1886 ) , .Z ( copt_net_1885 ) ) ;
CLKBUF_X1 copt_h_inst_2877 ( .A ( copt_net_1888 ) , .Z ( copt_net_1886 ) ) ;
CLKBUF_X1 copt_h_inst_2878 ( .A ( copt_net_1888 ) , .Z ( copt_net_1887 ) ) ;
NAND2_X1 ctmi_18156 ( .A1 ( ctmn_15156 ) , .A2 ( phfnn_1619 ) , 
    .ZN ( ctmn_15158 ) ) ;
CLKBUF_X1 copt_h_inst_2879 ( .A ( copt_net_1889 ) , .Z ( copt_net_1888 ) ) ;
CLKBUF_X1 copt_h_inst_2880 ( .A ( rst_sync_q[1] ) , .Z ( copt_net_1889 ) ) ;
CLKBUF_X1 copt_h_inst_2881 ( .A ( copt_net_1887 ) , .Z ( copt_net_1890 ) ) ;
CLKBUF_X1 copt_h_inst_2882 ( .A ( copt_net_1890 ) , .Z ( copt_net_1891 ) ) ;
CLKBUF_X1 copt_h_inst_2883 ( .A ( copt_net_1891 ) , .Z ( copt_net_1892 ) ) ;
AND3_X1 ctmi_18162 ( .A1 ( ctmn_15165 ) , .A2 ( phfnn_1786 ) , 
    .A3 ( ctmn_15171 ) , .ZN ( ctmn_15172 ) ) ;
OR2_X1 ctmi_18163 ( .A1 ( ctmn_14788 ) , .A2 ( ctmn_15164 ) , 
    .ZN ( ctmn_15165 ) ) ;
NAND3_X1 ctmi_18164 ( .A1 ( \cnt_idx[oc][2] ) , .A2 ( \cnt_idx[oc][3] ) , 
    .A3 ( phfnn_1793 ) , .ZN ( ctmn_15164 ) ) ;
NAND2_X1 ctmi_18165 ( .A1 ( ctmn_14787 ) , .A2 ( ctmn_15160 ) , 
    .ZN ( ctmn_15162 ) ) ;
CLKBUF_X1 copt_h_inst_2884 ( .A ( \u_shift_reg/N2 ) , .Z ( copt_net_1893 ) ) ;
CLKBUF_X1 copt_h_inst_2885 ( .A ( copt_net_1893 ) , .Z ( copt_net_1894 ) ) ;
NAND2_X1 ctmi_18168 ( .A1 ( phfnn_1806 ) , .A2 ( ctmn_15170 ) , 
    .ZN ( ctmn_15171 ) ) ;
NAND2_X1 ctmi_18169 ( .A1 ( phfnn_1793 ) , .A2 ( ctmn_14807 ) , 
    .ZN ( ctmn_15167 ) ) ;
CLKBUF_X1 copt_h_inst_2886 ( .A ( copt_net_1894 ) , .Z ( copt_net_1895 ) ) ;
NAND2_X1 ctmi_18171 ( .A1 ( \cnt_idx[oc][0] ) , .A2 ( ctmn_15169 ) , 
    .ZN ( ctmn_15170 ) ) ;
NAND2_X1 ctmi_18172 ( .A1 ( \cnt_idx[oc][2] ) , .A2 ( ctmn_14893 ) , 
    .ZN ( ctmn_15169 ) ) ;
DFFR_X1 \rst_sync_q_reg[1] ( .D ( rst_sync_q[0] ) , .CK ( sbcto_ht1_0 ) , 
    .RN ( rst_n ) , .Q ( rst_sync_q[1] ) , .QN ( SYNOPSYS_UNCONNECTED_906 ) ) ;
XOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20453 ( 
    .A ( \DP_OP_397_376_58205_J1/ctmn_16778 ) , 
    .B ( \u_folded_mac/acc_base [1] ) , .Z ( \DP_OP_397_376_58205_J1/N_92 ) ) ;
CLKBUF_X1 copt_h_inst_2887 ( .A ( deser_q[0] ) , .Z ( copt_net_1896 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20397 ( .A ( \u_folded_mac/op_a [3] ) , 
    .B ( \u_folded_mac/op_w [5] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16749 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20398 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16750 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16731 ) , 
    .B1 ( \DP_OP_397_376_58205_J1/ctmn_16738 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16748 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_66 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20399 ( .A ( \u_folded_mac/op_w [3] ) , 
    .B ( \u_folded_mac/op_a [5] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16750 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20400 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16751 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16745 ) , 
    .B1 ( \DP_OP_397_376_58205_J1/ctmn_16752 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16756 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_83 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20401 ( .A ( \u_folded_mac/op_w [1] ) , 
    .B ( \u_folded_mac/op_a [7] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16751 ) ) ;
MUX2_X1 \DP_OP_397_376_58205_J1/ctmi_20402 ( .A ( phfnn_1826 ) , 
    .B ( \DP_OP_397_376_58205_J1/ctmn_16744 ) , 
    .S ( \u_folded_mac/op_w [0] ) , 
    .Z ( \DP_OP_397_376_58205_J1/ctmn_16752 ) ) ;
NOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20403 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16753 ) , .A2 ( phfnn_1829 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16756 ) ) ;
NOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20404 ( .A1 ( \u_folded_mac/op_a [7] ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16742 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16753 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20405 ( .A1 ( \u_folded_mac/op_a [7] ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16744 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16754 ) ) ;
CLKBUF_X1 copt_h_inst_2888 ( .A ( copt_net_1896 ) , .Z ( copt_net_1897 ) ) ;
NOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20407 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16754 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/N_82 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_91 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20408 ( .A1 ( phfnn_1830 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16718 ) , 
    .B1 ( \u_folded_mac/op_w [7] ) , .B2 ( \u_folded_mac/op_a [1] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_33 ) ) ;
CLKBUF_X1 copt_h_inst_2889 ( .A ( copt_net_1897 ) , .Z ( copt_net_1898 ) ) ;
AND2_X1 \DP_OP_397_376_58205_J1/ctmi_20410 ( 
    .A1 ( \u_folded_mac/acc_base [7] ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16758 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_117 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20411 ( .A1 ( phfnn_1827 ) , 
    .A2 ( \u_folded_mac/op_w [6] ) , 
    .B1 ( \DP_OP_397_376_58205_J1/ctmn_16715 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/N_33 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16758 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20432 ( .A ( \u_folded_mac/op_a [5] ) , 
    .B ( \u_folded_mac/op_w [6] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16770 ) ) ;
XOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20412 ( 
    .A ( \u_folded_mac/acc_base [7] ) , 
    .B ( \DP_OP_397_376_58205_J1/ctmn_16758 ) , 
    .Z ( \DP_OP_397_376_58205_J1/N_116 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20413 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16759 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16731 ) , 
    .B1 ( \DP_OP_397_376_58205_J1/ctmn_16738 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16750 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_67 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20414 ( .A ( \u_folded_mac/op_w [4] ) , 
    .B ( \u_folded_mac/op_a [5] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16759 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20415 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16760 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16745 ) , 
    .B1 ( \DP_OP_397_376_58205_J1/ctmn_16762 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16751 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_84 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20416 ( .A ( \u_folded_mac/op_w [2] ) , 
    .B ( \u_folded_mac/op_a [7] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16760 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20417 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16745 ) , .A2 ( phfnn_1832 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16762 ) ) ;
CLKBUF_X1 copt_h_inst_2890 ( .A ( deser_q[4] ) , .Z ( copt_net_1899 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20419 ( 
    .A1 ( \DP_OP_397_376_58205_J1/N_124 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16766 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_125 ) ) ;
OR2_X1 \DP_OP_397_376_58205_J1/ctmi_20420 ( 
    .A1 ( \u_folded_mac/acc_base [8] ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16764 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_124 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20421 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16763 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16711 ) , .B1 ( phfnn_1828 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16749 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16764 ) ) ;
CLKBUF_X1 copt_h_inst_2891 ( .A ( copt_net_1899 ) , .Z ( copt_net_1900 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20459 ( 
    .A ( \DP_OP_397_376_58205_J1/N_233 ) , 
    .B ( \u_folded_mac/acc_base [20] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16779 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20422 ( .A ( \u_folded_mac/op_a [3] ) , 
    .B ( \u_folded_mac/op_w [6] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16763 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20423 ( 
    .A1 ( \u_folded_mac/acc_base [8] ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16764 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16766 ) ) ;
CLKBUF_X1 copt_h_inst_2892 ( .A ( copt_net_1900 ) , .Z ( copt_net_1901 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20425 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16767 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16711 ) , .B1 ( phfnn_1828 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16763 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_51 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20426 ( .A1 ( phfnn_1812 ) , 
    .A2 ( phfnn_1830 ) , .B1 ( \u_folded_mac/op_a [3] ) , 
    .B2 ( \u_folded_mac/op_w [7] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16767 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20427 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16768 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16731 ) , 
    .B1 ( \DP_OP_397_376_58205_J1/ctmn_16738 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16759 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_68 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20428 ( .A ( \u_folded_mac/op_a [5] ) , 
    .B ( \u_folded_mac/op_w [5] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16768 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20429 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16769 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16745 ) , 
    .B1 ( \DP_OP_397_376_58205_J1/ctmn_16762 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16760 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_85 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20430 ( .A ( \u_folded_mac/op_w [3] ) , 
    .B ( \u_folded_mac/op_a [7] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16769 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20433 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16771 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16745 ) , 
    .B1 ( \DP_OP_397_376_58205_J1/ctmn_16762 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16769 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_86 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20434 ( .A ( \u_folded_mac/op_w [4] ) , 
    .B ( \u_folded_mac/op_a [7] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16771 ) ) ;
CLKBUF_X1 copt_h_inst_2893 ( .A ( deser_q[1] ) , .Z ( copt_net_1902 ) ) ;
CLKBUF_X1 copt_h_inst_2894 ( .A ( copt_net_1902 ) , .Z ( copt_net_1903 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20442 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16775 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16745 ) , 
    .B1 ( \DP_OP_397_376_58205_J1/ctmn_16762 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16774 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_88 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_93 ( .A ( \u_folded_mac/acc_base [2] ) , 
    .B ( \DP_OP_397_376_58205_J1/N_44 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_27 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_95 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_94 ) ) ;
XNOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20443 ( .A ( \u_folded_mac/op_w [6] ) , 
    .B ( \u_folded_mac/op_a [7] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16775 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_95 ( .A ( \DP_OP_397_376_58205_J1/N_45 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_53 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_96 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_99 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_98 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_96 ( .A ( \u_folded_mac/acc_base [4] ) , 
    .B ( \DP_OP_397_376_58205_J1/N_63 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_29 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_101 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_100 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_97 ( .A ( \DP_OP_397_376_58205_J1/N_46 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_97 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_100 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_103 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_102 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20444 ( 
    .A1 ( \DP_OP_397_376_58205_J1/ctmn_16737 ) , .A2 ( phfnn_1831 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_71 ) ) ;
CLKBUF_X1 copt_h_inst_2895 ( .A ( copt_net_1903 ) , .Z ( copt_net_1904 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_99 ( .A ( \DP_OP_397_376_58205_J1/N_47 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_64 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_72 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_107 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_106 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_100 ( .A ( \DP_OP_397_376_58205_J1/N_104 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_101 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_106 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_109 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_108 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_101 ( .A ( \u_folded_mac/acc_base [6] ) , 
    .B ( \DP_OP_397_376_58205_J1/N_82 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_31 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_111 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_110 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_102 ( .A ( \DP_OP_397_376_58205_J1/N_48 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_65 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_105 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_113 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_112 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_103 ( .A ( \DP_OP_397_376_58205_J1/N_107 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_110 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_112 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_115 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_114 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_105 ( .A ( \DP_OP_397_376_58205_J1/N_49 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_66 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_83 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_119 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_118 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_106 ( .A ( \DP_OP_397_376_58205_J1/N_91 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_116 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_111 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_121 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_120 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_107 ( .A ( \DP_OP_397_376_58205_J1/N_118 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_113 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_120 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_123 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_122 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_110 ( .A ( \DP_OP_397_376_58205_J1/N_67 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_84 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_117 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_127 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_126 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_111 ( .A ( \DP_OP_397_376_58205_J1/N_125 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_33 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_119 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_129 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_128 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_112 ( .A ( \DP_OP_397_376_58205_J1/N_126 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_121 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_128 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_131 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_130 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_114 ( .A ( phfnn_1816 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_51 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_68 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_134 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_133 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_115 ( .A ( \DP_OP_397_376_58205_J1/N_85 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_124 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_133 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_136 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_135 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_116 ( .A ( \DP_OP_397_376_58205_J1/N_127 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_129 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_135 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_138 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_137 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_117 ( .A ( \u_folded_mac/acc_base [10] ) , 
    .B ( \u_folded_mac/acc_base [9] ) , .CI ( \DP_OP_397_376_58205_J1/N_69 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_140 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_139 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_118 ( .A ( \DP_OP_397_376_58205_J1/N_86 ) , 
    .B ( phfnn_1835 ) , .CI ( \DP_OP_397_376_58205_J1/N_134 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_142 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_141 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_119 ( .A ( \DP_OP_397_376_58205_J1/N_139 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_136 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_141 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_144 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_143 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_121 ( .A ( phfnn_1825 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_70 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_87 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_147 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_146 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_122 ( .A ( \DP_OP_397_376_58205_J1/N_140 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_146 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_142 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_149 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_148 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_123 ( .A ( \u_folded_mac/acc_base [12] ) , 
    .B ( \u_folded_mac/acc_base [11] ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_88 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_151 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_150 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_124 ( .A ( \DP_OP_397_376_58205_J1/N_71 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_147 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_150 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_153 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_152 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_126 ( .A ( phfnn_1824 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_89 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_151 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_156 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_155 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_127 ( .A ( \u_folded_mac/acc_base [14] ) , 
    .B ( \u_folded_mac/acc_base [13] ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_90 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_158 ) , 
    .S ( \DP_OP_397_376_58205_J1/N_157 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_137 ( .A ( \DP_OP_397_376_58205_J1/N_34 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_92 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_166 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_170 ) , .S ( N816 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_139 ( .A ( \DP_OP_397_376_58205_J1/N_93 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_94 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_170 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_173 ) , .S ( N815 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_142 ( .A ( \DP_OP_397_376_58205_J1/N_95 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_98 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_173 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_177 ) , .S ( N814 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_144 ( .A ( \DP_OP_397_376_58205_J1/N_99 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_102 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_177 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_180 ) , .S ( N813 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_147 ( .A ( \DP_OP_397_376_58205_J1/N_103 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_108 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_180 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_184 ) , .S ( N812 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_149 ( .A ( \DP_OP_397_376_58205_J1/N_109 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_114 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_184 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_187 ) , .S ( N811 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_152 ( .A ( \DP_OP_397_376_58205_J1/N_115 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_122 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_187 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_191 ) , .S ( N810 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_154 ( .A ( \DP_OP_397_376_58205_J1/N_123 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_130 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_191 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_194 ) , .S ( N809 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_157 ( .A ( \DP_OP_397_376_58205_J1/N_131 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_137 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_194 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_198 ) , .S ( N808 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_159 ( .A ( \DP_OP_397_376_58205_J1/N_138 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_143 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_198 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_201 ) , .S ( N807 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_162 ( .A ( \DP_OP_397_376_58205_J1/N_148 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_144 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_201 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_205 ) , .S ( N806 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_164 ( .A ( \DP_OP_397_376_58205_J1/N_152 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_149 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_205 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_208 ) , .S ( N805 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_167 ( .A ( \DP_OP_397_376_58205_J1/N_155 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_153 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_208 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_212 ) , .S ( N804 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_169 ( .A ( \DP_OP_397_376_58205_J1/N_157 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_156 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_212 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_215 ) , .S ( N803 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_172 ( .A ( phfnn_1823 ) , 
    .B ( \DP_OP_397_376_58205_J1/N_158 ) , 
    .CI ( \DP_OP_397_376_58205_J1/N_215 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_219 ) , .S ( N802 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_174 ( .A ( \u_folded_mac/acc_base [15] ) , 
    .B ( phfnn_1822 ) , .CI ( \DP_OP_397_376_58205_J1/N_219 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_222 ) , .S ( N801 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_177 ( .A ( \u_folded_mac/acc_base [16] ) , 
    .B ( phfnn_1821 ) , .CI ( \DP_OP_397_376_58205_J1/N_222 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_226 ) , .S ( N800 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_179 ( .A ( \u_folded_mac/acc_base [17] ) , 
    .B ( phfnn_1820 ) , .CI ( \DP_OP_397_376_58205_J1/N_226 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_229 ) , .S ( N799 ) ) ;
FA_X1 \DP_OP_397_376_58205_J1/U_182 ( .A ( \u_folded_mac/acc_base [18] ) , 
    .B ( phfnn_1819 ) , .CI ( \DP_OP_397_376_58205_J1/N_229 ) , 
    .CO ( \DP_OP_397_376_58205_J1/N_233 ) , .S ( N798 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20337 ( .A1 ( \u_folded_mac/op_w [0] ) , 
    .A2 ( \u_folded_mac/op_a [0] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16708 ) ) ;
AND2_X1 ctmi_946 ( .A1 ( \cnt_idx[oc][3] ) , .A2 ( phfnn_1641 ) , 
    .ZN ( ctmn_14959 ) ) ;
CLKBUF_X1 copt_h_inst_2896 ( .A ( deser_q[2] ) , .Z ( copt_net_1905 ) ) ;
CLKBUF_X1 copt_h_inst_2897 ( .A ( copt_net_1905 ) , .Z ( copt_net_1906 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20341 ( .A1 ( \u_folded_mac/op_a [1] ) , 
    .A2 ( \u_folded_mac/op_a [2] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16710 ) ) ;
CLKBUF_X1 copt_h_inst_2898 ( .A ( copt_net_1906 ) , .Z ( copt_net_1907 ) ) ;
CLKBUF_X1 copt_h_inst_2899 ( .A ( deser_q[3] ) , .Z ( copt_net_1908 ) ) ;
NOR2_X1 \DP_OP_397_376_58205_J1/ctmi_20345 ( .A1 ( phfnn_1813 ) , 
    .A2 ( \u_folded_mac/op_a [0] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16715 ) ) ;
CLKBUF_X1 copt_h_inst_2900 ( .A ( copt_net_1908 ) , .Z ( copt_net_1909 ) ) ;
CLKBUF_X1 copt_h_inst_2901 ( .A ( copt_net_1909 ) , .Z ( copt_net_1910 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20348 ( .A1 ( \u_folded_mac/op_a [0] ) , 
    .A2 ( \u_folded_mac/op_a [1] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16717 ) ) ;
NAND2_X1 \DP_OP_397_376_58205_J1/ctmi_20349 ( .A1 ( \u_folded_mac/op_w [2] ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16718 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16719 ) ) ;
AND2_X1 \DP_OP_397_376_58205_J1/ctmi_20350 ( .A1 ( phfnn_1813 ) , 
    .A2 ( \u_folded_mac/op_a [0] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16718 ) ) ;
OR2_X1 \DP_OP_397_376_58205_J1/ctmi_20355 ( .A1 ( \u_folded_mac/op_a [1] ) , 
    .A2 ( \u_folded_mac/op_a [2] ) , 
    .ZN ( \DP_OP_397_376_58205_J1/ctmn_16722 ) ) ;
CLKBUF_X1 copt_h_inst_2902 ( .A ( deser_q[5] ) , .Z ( copt_net_1911 ) ) ;
OAI22_X1 \DP_OP_397_376_58205_J1/ctmi_20357 ( .A1 ( phfnn_1833 ) , 
    .A2 ( \u_folded_mac/op_a [3] ) , .B1 ( \u_folded_mac/op_w [0] ) , 
    .B2 ( phfnn_1812 ) , .ZN ( \DP_OP_397_376_58205_J1/ctmn_16726 ) ) ;
CLKBUF_X1 copt_h_inst_2903 ( .A ( copt_net_1911 ) , .Z ( copt_net_1912 ) ) ;
CLKBUF_X1 copt_h_inst_2904 ( .A ( copt_net_1912 ) , .Z ( copt_net_1913 ) ) ;
FA_X1 \u_folded_mac/add_232/U_5 ( .A ( \u_folded_mac/N87 ) , 
    .B ( clkgt_nextstate_net_60 ) , .CI ( \u_folded_mac/add_232/N_31 ) , 
    .CO ( \u_folded_mac/add_232/N_34 ) , .S ( \u_folded_mac/N100 ) ) ;
CLKBUF_X1 copt_h_inst_2905 ( .A ( \u_fsm/idx_d[layer][0] ) , 
    .Z ( copt_net_1914 ) ) ;
CLKBUF_X1 copt_h_inst_2906 ( .A ( copt_net_1914 ) , .Z ( copt_net_1915 ) ) ;
FA_X1 \u_folded_mac/add_232/U_8 ( .A ( \u_folded_mac/N88 ) , 
    .B ( clkgt_nextstate_net_62 ) , .CI ( \u_folded_mac/add_232/N_34 ) , 
    .CO ( \u_folded_mac/add_232/N_38 ) , .S ( \u_folded_mac/N101 ) ) ;
XOR2_X1 \u_folded_mac/add_232/ctmi_20466 ( 
    .A ( \u_folded_mac/add_232/ctmn_16780 ) , .B ( \u_folded_mac/N94 ) , 
    .Z ( \u_folded_mac/N107 ) ) ;
FA_X1 \u_folded_mac/add_232/U_10 ( .A ( \u_folded_mac/N89 ) , 
    .B ( clkgt_nextstate_net_64 ) , .CI ( \u_folded_mac/add_232/N_38 ) , 
    .CO ( \u_folded_mac/add_232/N_41 ) , .S ( \u_folded_mac/N102 ) ) ;
CLKBUF_X1 copt_h_inst_2907 ( .A ( \u_shift_reg/N332 ) , .Z ( copt_net_1916 ) ) ;
CLKBUF_X1 copt_h_inst_2908 ( .A ( \u_folded_mac/trk2_q[2] [4] ) , 
    .Z ( copt_net_1917 ) ) ;
FA_X1 \u_folded_mac/add_232/U_13 ( .A ( \u_folded_mac/N90 ) , 
    .B ( clkgt_nextstate_net_66 ) , .CI ( \u_folded_mac/add_232/N_41 ) , 
    .CO ( \u_folded_mac/add_232/N_45 ) , .S ( \u_folded_mac/N103 ) ) ;
CLKBUF_X1 copt_h_inst_2909 ( .A ( \u_folded_mac/trk2_q[3] [1] ) , 
    .Z ( copt_net_1918 ) ) ;
FA_X1 \u_folded_mac/add_232/U_15 ( .A ( \u_folded_mac/N91 ) , 
    .B ( clkgt_nextstate_net_68 ) , .CI ( \u_folded_mac/add_232/N_45 ) , 
    .CO ( \u_folded_mac/add_232/N_48 ) , .S ( \u_folded_mac/N104 ) ) ;
XOR2_X1 \u_folded_mac/add_232/ctmi_20470 ( .A ( \u_folded_mac/add_232/N_48 ) , 
    .B ( \u_folded_mac/N92 ) , .Z ( \u_folded_mac/N105 ) ) ;
AND2_X1 \u_folded_mac/add_232/ctmi_20471 ( .A1 ( \u_folded_mac/N85 ) , 
    .A2 ( HFSNET_45 ) , .ZN ( \u_folded_mac/add_232/N_27 ) ) ;
CLKBUF_X1 copt_h_inst_2910 ( .A ( \u_shift_reg/N365 ) , .Z ( copt_net_1919 ) ) ;
XNOR2_X1 \u_folded_mac/add_232/ctmi_20473 ( .A ( \u_folded_mac/N97 ) , 
    .B ( \u_folded_mac/add_232/ctmn_16786 ) , .ZN ( \u_folded_mac/N110 ) ) ;
NAND2_X1 \u_folded_mac/add_232/ctmi_20474 ( 
    .A1 ( \u_folded_mac/add_232/ctmn_16781 ) , .A2 ( \u_folded_mac/N96 ) , 
    .ZN ( \u_folded_mac/add_232/ctmn_16786 ) ) ;
XOR2_X1 \u_folded_mac/add_232/ctmi_20460 ( 
    .A ( \u_folded_mac/add_232/ctmn_16781 ) , .B ( \u_folded_mac/N96 ) , 
    .Z ( \u_folded_mac/N109 ) ) ;
AND3_X1 \u_folded_mac/add_232/ctmi_20461 ( 
    .A1 ( \u_folded_mac/add_232/ctmn_16780 ) , .A2 ( \u_folded_mac/N94 ) , 
    .A3 ( \u_folded_mac/N95 ) , .ZN ( \u_folded_mac/add_232/ctmn_16781 ) ) ;
AND3_X1 \u_folded_mac/add_232/ctmi_20462 ( 
    .A1 ( \u_folded_mac/add_232/N_48 ) , .A2 ( \u_folded_mac/N92 ) , 
    .A3 ( \u_folded_mac/N93 ) , .ZN ( \u_folded_mac/add_232/ctmn_16780 ) ) ;
CLKBUF_X1 copt_h_inst_2911 ( .A ( \u_folded_mac/trk2_q[3] [4] ) , 
    .Z ( copt_net_1920 ) ) ;
AND2_X1 ctmi_947 ( .A1 ( \cnt_idx[oc][3] ) , .A2 ( ctmn_14947 ) , 
    .ZN ( ctmn_14952 ) ) ;
AND2_X1 ctmi_948 ( .A1 ( \cnt_idx[oc][3] ) , .A2 ( phfnn_1640 ) , 
    .ZN ( ctmn_14933 ) ) ;
AND2_X2 ctmi_949 ( .A1 ( \cnt_idx[oc][3] ) , .A2 ( phfnn_1629 ) , 
    .ZN ( ctmn_14936 ) ) ;
AND2_X2 ctmi_950 ( .A1 ( \cnt_idx[oc][3] ) , .A2 ( phfnn_1633 ) , 
    .ZN ( ctmn_14964 ) ) ;
AND2_X1 ctmi_951 ( .A1 ( \cnt_idx[oc][3] ) , .A2 ( ctmn_14790 ) , 
    .ZN ( ctmn_14792 ) ) ;
CLKBUF_X1 copt_h_inst_2912 ( .A ( \u_folded_mac/trk2_q[2] [1] ) , 
    .Z ( copt_net_1921 ) ) ;
CLKBUF_X1 copt_h_inst_2913 ( .A ( \u_folded_mac/trk2_q[1] [4] ) , 
    .Z ( copt_net_1922 ) ) ;
AND2_X1 ctmi_954 ( .A1 ( ctmn_14947 ) , .A2 ( ctmn_14807 ) , 
    .ZN ( ctmn_14949 ) ) ;
AND2_X1 ctmi_955 ( .A1 ( phfnn_1641 ) , .A2 ( ctmn_14807 ) , 
    .ZN ( ctmn_14956 ) ) ;
AND2_X1 ctmi_956 ( .A1 ( phfnn_1629 ) , .A2 ( ctmn_14807 ) , 
    .ZN ( ctmn_14939 ) ) ;
AND2_X2 ctmi_957 ( .A1 ( ctmn_14807 ) , .A2 ( phfnn_1640 ) , 
    .ZN ( ctmn_14966 ) ) ;
AND2_X2 ctmi_958 ( .A1 ( ctmn_14807 ) , .A2 ( phfnn_1633 ) , 
    .ZN ( ctmn_14929 ) ) ;
AND2_X1 ctmi_959 ( .A1 ( ctmn_14940 ) , .A2 ( ctmn_14807 ) , 
    .ZN ( ctmn_14945 ) ) ;
CLKBUF_X1 copt_h_inst_2914 ( .A ( \u_folded_mac/trk2_q[2] [0] ) , 
    .Z ( copt_net_1923 ) ) ;
CLKBUF_X1 copt_h_inst_2915 ( .A ( \u_folded_mac/trk2_q[3] [2] ) , 
    .Z ( copt_net_1924 ) ) ;
CLKBUF_X1 copt_h_inst_2916 ( .A ( \u_folded_mac/trk2_q[6] [4] ) , 
    .Z ( copt_net_1925 ) ) ;
CLKBUF_X1 copt_h_inst_2917 ( .A ( \u_folded_mac/trk2_q[4] [2] ) , 
    .Z ( copt_net_1926 ) ) ;
NOR2_X1 ctmi_964 ( .A1 ( ctmn_14761 ) , .A2 ( ctmn_14763 ) , .ZN ( valid_d ) ) ;
CLKBUF_X1 copt_h_inst_2918 ( .A ( \u_folded_mac/trk2_q[5] [2] ) , 
    .Z ( copt_net_1927 ) ) ;
CLKBUF_X1 copt_h_inst_2919 ( .A ( \u_folded_mac/trk2_q[6] [0] ) , 
    .Z ( copt_net_1928 ) ) ;
CLKBUF_X1 copt_h_inst_2920 ( .A ( \u_folded_mac/trk2_q[0] [2] ) , 
    .Z ( copt_net_1929 ) ) ;
AND2_X1 ctmi_968 ( .A1 ( ctmn_14787 ) , .A2 ( ctmn_14792 ) , 
    .ZN ( ctmn_14794 ) ) ;
AND2_X1 ctmi_969 ( .A1 ( \cnt_idx[layer][1] ) , .A2 ( ctmn_14785 ) , 
    .ZN ( ctmn_14787 ) ) ;
CLKBUF_X1 copt_h_inst_2921 ( .A ( \u_shift_reg/N82 ) , .Z ( copt_net_1930 ) ) ;
CLKBUF_X1 copt_h_inst_2922 ( .A ( ctmn_15111 ) , .Z ( copt_net_1931 ) ) ;
CLKBUF_X1 ropt_h_inst_2935 ( .A ( \u_shift_reg/lb2_q[0][2] [1] ) , 
    .Z ( ropt_net_1944 ) ) ;
AND2_X1 ctmi_976 ( .A1 ( ctmn_14833 ) , .A2 ( ctmn_14832 ) , 
    .ZN ( ctmn_15156 ) ) ;
AND2_X1 ctmi_977 ( .A1 ( \cnt_idx[ic][2] ) , .A2 ( phfnn_1600 ) , 
    .ZN ( ctmn_15329 ) ) ;
AND2_X1 ctmi_978 ( .A1 ( ctmn_15412 ) , .A2 ( phfnn_1707 ) , 
    .ZN ( ctmn_15673 ) ) ;
OR2_X1 ctmi_979 ( .A1 ( ctmn_14842 ) , .A2 ( ctmn_14841 ) , 
    .ZN ( ctmn_1285 ) ) ;
CLKBUF_X1 copt_h_inst_2927 ( .A ( \u_shift_reg/lb2_q[0][3] [0] ) , 
    .Z ( copt_net_1936 ) ) ;
AND2_X1 ctmi_981 ( .A1 ( ctmn_14910 ) , .A2 ( ctmn_15329 ) , 
    .ZN ( ctmn_15672 ) ) ;
AND2_X1 ctmi_983 ( .A1 ( ctmn_15361 ) , .A2 ( phfnn_1711 ) , 
    .ZN ( ctmn_15659 ) ) ;
AND2_X1 ctmi_984 ( .A1 ( phfnn_1599 ) , .A2 ( ctmn_14842 ) , 
    .ZN ( ctmn_15332 ) ) ;
AND2_X1 ctmi_985 ( .A1 ( \cnt_idx[ic][0] ) , .A2 ( ctmn_14838 ) , 
    .ZN ( ctmn_15315 ) ) ;
AND2_X1 ctmi_986 ( .A1 ( phfnn_1787 ) , .A2 ( ctmn_15158 ) , 
    .ZN ( ctmn_15456 ) ) ;
OR2_X1 ctmi_987 ( .A1 ( ctmn_14905 ) , .A2 ( \cnt_idx[ic][2] ) , 
    .ZN ( ctmn_1286 ) ) ;
NOR2_X2 ctmi_989 ( .A1 ( ctmn_15349 ) , .A2 ( ctmn_1285 ) , 
    .ZN ( ctmn_15369 ) ) ;
AND2_X1 ctmi_991 ( .A1 ( ctmn_15432 ) , .A2 ( ctmn_15455 ) , 
    .ZN ( ctmn_15791 ) ) ;
AND2_X1 ctmi_992 ( .A1 ( \cnt_idx[ic][2] ) , .A2 ( phfnn_1578 ) , 
    .ZN ( ctmn_15322 ) ) ;
NOR2_X2 ctmi_993 ( .A1 ( ctmn_14909 ) , .A2 ( ctmn_1286 ) , 
    .ZN ( ctmn_15481 ) ) ;
AND2_X1 ctmi_995 ( .A1 ( phfnn_1665 ) , .A2 ( ctmn_15371 ) , 
    .ZN ( ctmn_15373 ) ) ;
AND2_X1 ctmi_996 ( .A1 ( ctmn_15156 ) , .A2 ( ctmn_15339 ) , 
    .ZN ( ctmn_15341 ) ) ;
CLKBUF_X1 copt_h_inst_2932 ( .A ( \u_fsm/idx_d[layer][1] ) , 
    .Z ( copt_net_1941 ) ) ;
AND2_X1 ctmi_998 ( .A1 ( phfnn_1664 ) , .A2 ( ctmn_15320 ) , 
    .ZN ( ctmn_15461 ) ) ;
AND2_X1 ctmi_999 ( .A1 ( phfnn_1583 ) , .A2 ( ctmn_15339 ) , 
    .ZN ( ctmn_15459 ) ) ;
CLKBUF_X1 copt_h_inst_2933 ( .A ( copt_net_1941 ) , .Z ( copt_net_1942 ) ) ;
AND2_X1 ctmi_1001 ( .A1 ( ctmn_15158 ) , .A2 ( phfnn_1665 ) , 
    .ZN ( ctmn_15342 ) ) ;
AND2_X1 ctmi_1002 ( .A1 ( ctmn_14952 ) , .A2 ( ctmn_15395 ) , 
    .ZN ( ctmn_15445 ) ) ;
NOR2_X2 ctmi_1003 ( .A1 ( ctmn_15349 ) , .A2 ( ctmn_1286 ) , 
    .ZN ( ctmn_15475 ) ) ;
AND2_X1 ctmi_1005 ( .A1 ( ctmn_15323 ) , .A2 ( ctmn_15371 ) , 
    .ZN ( ctmn_16135 ) ) ;
AND2_X1 ctmi_1007 ( .A1 ( ctmn_15347 ) , .A2 ( phfnn_1684 ) , 
    .ZN ( ctmn_15668 ) ) ;
AND2_X1 ctmi_1008 ( .A1 ( HFSNET_23 ) , .A2 ( phfnn_1657 ) , 
    .ZN ( ctmn_15708 ) ) ;
AND2_X1 ctmi_1009 ( .A1 ( ctmn_15320 ) , .A2 ( phfnn_1653 ) , 
    .ZN ( ctmn_15937 ) ) ;
AND2_X1 ctmi_1010 ( .A1 ( ctmn_15356 ) , .A2 ( phfnn_1707 ) , 
    .ZN ( ctmn_15840 ) ) ;
AND2_X1 ctmi_1011 ( .A1 ( ctmn_15394 ) , .A2 ( ctmn_15415 ) , 
    .ZN ( ctmn_15442 ) ) ;
AND2_X1 ctmi_1012 ( .A1 ( ctmn_15353 ) , .A2 ( phfnn_1707 ) , 
    .ZN ( ctmn_15801 ) ) ;
AND2_X1 ctmi_1013 ( .A1 ( phfnn_1758 ) , .A2 ( ctmn_15371 ) , 
    .ZN ( ctmn_15788 ) ) ;
AND2_X1 ctmi_1014 ( .A1 ( ctmn_14959 ) , .A2 ( ctmn_15351 ) , 
    .ZN ( ctmn_16100 ) ) ;
AND2_X1 ctmi_1015 ( .A1 ( phfnn_1725 ) , .A2 ( ctmn_15411 ) , 
    .ZN ( ctmn_16113 ) ) ;
AND2_X1 ctmi_1016 ( .A1 ( ctmn_15324 ) , .A2 ( ctmn_15395 ) , 
    .ZN ( ctmn_15814 ) ) ;
AND2_X1 ctmi_1017 ( .A1 ( phfnn_1665 ) , .A2 ( HFSNET_18 ) , 
    .ZN ( ctmn_15938 ) ) ;
AND2_X1 ctmi_1018 ( .A1 ( phfnn_1763 ) , .A2 ( ctmn_15361 ) , 
    .ZN ( ctmn_15448 ) ) ;
AND2_X1 ctmi_1019 ( .A1 ( HFSNET_7 ) , .A2 ( ctmn_15583 ) , 
    .ZN ( ctmn_15678 ) ) ;
AND2_X1 ctmi_1020 ( .A1 ( ctmn_14964 ) , .A2 ( phfnn_1749 ) , 
    .ZN ( ctmn_16106 ) ) ;
AND2_X1 ctmi_1021 ( .A1 ( phfnn_1741 ) , .A2 ( ctmn_15353 ) , 
    .ZN ( ctmn_15366 ) ) ;
AND2_X1 ctmi_1022 ( .A1 ( ctmn_14936 ) , .A2 ( ctmn_15432 ) , 
    .ZN ( ctmn_16114 ) ) ;
NOR2_X1 ctmi_1023 ( .A1 ( ctmn_14905 ) , .A2 ( phfnn_1584 ) , 
    .ZN ( ctmn_15647 ) ) ;
AND2_X1 ctmi_1025 ( .A1 ( ctmn_15351 ) , .A2 ( ctmn_15363 ) , 
    .ZN ( ctmn_15500 ) ) ;
AND2_X1 ctmi_1027 ( .A1 ( ctmn_15356 ) , .A2 ( ctmn_15455 ) , 
    .ZN ( ctmn_15670 ) ) ;
AND2_X1 ctmi_1028 ( .A1 ( ctmn_15415 ) , .A2 ( ctmn_15583 ) , 
    .ZN ( ctmn_15996 ) ) ;
NOR2_X2 ctmi_1029 ( .A1 ( phfnn_1584 ) , .A2 ( ctmn_15517 ) , 
    .ZN ( ctmn_15640 ) ) ;
AND2_X1 ctmi_1030 ( .A1 ( ctmn_14802 ) , .A2 ( ctmn_14953 ) , 
    .ZN ( ctmn_15254 ) ) ;
AND2_X1 ctmi_1032 ( .A1 ( ctmn_14797 ) , .A2 ( phfnn_1600 ) , 
    .ZN ( ctmn_15546 ) ) ;
AND2_X1 ctmi_1033 ( .A1 ( phfnn_1610 ) , .A2 ( ctmn_14804 ) , 
    .ZN ( ctmn_15971 ) ) ;
AND2_X1 ctmi_1036 ( .A1 ( phfnn_1594 ) , .A2 ( ctmn_15156 ) , 
    .ZN ( ctmn_15539 ) ) ;
NOR2_X2 ctmi_1037 ( .A1 ( ctmn_14909 ) , .A2 ( ctmn_15566 ) , 
    .ZN ( ctmn_15753 ) ) ;
NOR2_X2 ctmi_1038 ( .A1 ( ctmn_14909 ) , .A2 ( ctmn_15517 ) , 
    .ZN ( ctmn_15520 ) ) ;
OR2_X1 ctmi_1039 ( .A1 ( ctmn_14832 ) , .A2 ( ctmn_15515 ) , 
    .ZN ( ctmn_1287 ) ) ;
AND2_X1 ctmi_1041 ( .A1 ( ctmn_14797 ) , .A2 ( ctmn_15464 ) , 
    .ZN ( ctmn_15728 ) ) ;
AND2_X1 ctmi_1042 ( .A1 ( ctmn_14910 ) , .A2 ( ctmn_15318 ) , 
    .ZN ( ctmn_15464 ) ) ;
AND2_X1 ctmi_1043 ( .A1 ( ctmn_14804 ) , .A2 ( ctmn_14894 ) , 
    .ZN ( ctmn_15947 ) ) ;
NOR2_X2 ctmi_1045 ( .A1 ( phfnn_1606 ) , .A2 ( ctmn_15517 ) , 
    .ZN ( ctmn_15551 ) ) ;
OR2_X1 ctmi_1046 ( .A1 ( ctmn_14921 ) , .A2 ( ctmn_15971 ) , 
    .ZN ( ctmn_15616 ) ) ;
NOR2_X2 ctmi_1047 ( .A1 ( ctmn_14909 ) , .A2 ( ctmn_15515 ) , 
    .ZN ( ctmn_15573 ) ) ;
AND2_X1 ctmi_1048 ( .A1 ( ctmn_14926 ) , .A2 ( ctmn_15241 ) , 
    .ZN ( ctmn_15569 ) ) ;
AND2_X1 ctmi_1049 ( .A1 ( phfnn_1673 ) , .A2 ( ctmn_15169 ) , 
    .ZN ( ctmn_15953 ) ) ;
NOR2_X2 ctmi_1050 ( .A1 ( phfnn_1584 ) , .A2 ( ctmn_15515 ) , 
    .ZN ( ctmn_15553 ) ) ;
NOR2_X2 ctmi_1052 ( .A1 ( phfnn_1606 ) , .A2 ( ctmn_15515 ) , 
    .ZN ( ctmn_15571 ) ) ;
NOR2_X2 ctmi_1055 ( .A1 ( ctmn_15349 ) , .A2 ( ctmn_15566 ) , 
    .ZN ( ctmn_15642 ) ) ;
NOR2_X1 ctmi_1056 ( .A1 ( phfnn_1606 ) , .A2 ( ctmn_15566 ) , 
    .ZN ( ctmn_15628 ) ) ;
NOR2_X2 ctmi_1057 ( .A1 ( ctmn_14800 ) , .A2 ( ctmn_14909 ) , 
    .ZN ( ctmn_15606 ) ) ;
OAI22_X1 ctmi_1058 ( .A1 ( phfnn_1801 ) , .A2 ( ctmn_1290 ) , 
    .B1 ( ctmn_14894 ) , .B2 ( ctmn_15185 ) , .ZN ( ctmn_15276 ) ) ;
AND2_X1 ctmi_1059 ( .A1 ( phfnn_1594 ) , .A2 ( ctmn_15160 ) , 
    .ZN ( ctmn_15237 ) ) ;
OAI211_X1 ctmi_1061 ( .C1 ( ctmn_14946 ) , .C2 ( ctmn_15167 ) , 
    .A ( ctmn_15187 ) , .B ( phfnn_1639 ) , .ZN ( ctmn_1290 ) ) ;
NOR2_X2 ctmi_1063 ( .A1 ( ctmn_14763 ) , .A2 ( phfnn_1589 ) , 
    .ZN ( ctmn_15198 ) ) ;
AND2_X1 ctmi_1067 ( .A1 ( phfnn_1586 ) , .A2 ( clkgt_nextstate_net_64 ) , 
    .ZN ( \u_shift_reg/N187 ) ) ;
AOI22_X2 ctmi_1068 ( .A1 ( ctmn_15151 ) , .A2 ( ctmn_15046 ) , 
    .B1 ( HFSNET_0 ) , .B2 ( ctmn_15024 ) , .ZN ( clkgt_nextstate_net_62 ) ) ;
AND2_X1 ctmi_1070 ( .A1 ( phfnn_1586 ) , .A2 ( clkgt_nextstate_net_62 ) , 
    .ZN ( \u_shift_reg/N188 ) ) ;
AND2_X1 ctmi_1071 ( .A1 ( phfnn_1586 ) , .A2 ( clkgt_nextstate_net_60 ) , 
    .ZN ( \u_shift_reg/N189 ) ) ;
XNOR2_X1 ctmi_1072 ( .A ( N2265 ) , .B ( \u_folded_mac/N85 ) , 
    .ZN ( \u_folded_mac/N98 ) ) ;
OR3_X1 ctmi_1073 ( .A1 ( ctmn_15551 ) , .A2 ( ctmn_15553 ) , 
    .A3 ( ctmn_15753 ) , .ZN ( ctmn_15759 ) ) ;
AND2_X1 ctmi_1077 ( .A1 ( ctmn_14895 ) , .A2 ( ctmn_14926 ) , 
    .ZN ( ctmn_15183 ) ) ;
NOR2_X1 ctmi_1078 ( .A1 ( ctmn_15341 ) , .A2 ( phfnn_1693 ) , 
    .ZN ( ctmn_16009 ) ) ;
AND2_X1 ctmi_1082 ( .A1 ( phfnn_1757 ) , .A2 ( ctmn_15316 ) , 
    .ZN ( ctmn_15922 ) ) ;
AND2_X1 ctmi_1083 ( .A1 ( phfnn_1664 ) , .A2 ( ctmn_15411 ) , 
    .ZN ( ctmn_15888 ) ) ;
AND2_X1 ctmi_1084 ( .A1 ( phfnn_1781 ) , .A2 ( phfnn_1657 ) , 
    .ZN ( ctmn_15476 ) ) ;
AND2_X1 ctmi_1085 ( .A1 ( ctmn_15337 ) , .A2 ( phfnn_1684 ) , 
    .ZN ( ctmn_16079 ) ) ;
NAND4_X1 ctmi_1086 ( .A1 ( ctmn_15363 ) , .A2 ( phfnn_1671 ) , 
    .A3 ( HFSNET_9 ) , .A4 ( phfnn_1726 ) , .ZN ( ctmn_16091 ) ) ;
AND2_X1 ctmi_1088 ( .A1 ( ctmn_15320 ) , .A2 ( ctmn_15411 ) , 
    .ZN ( ctmn_15697 ) ) ;
AND2_X1 ctmi_1089 ( .A1 ( ctmn_15344 ) , .A2 ( phfnn_1658 ) , 
    .ZN ( ctmn_15860 ) ) ;
AND2_X1 ctmi_1090 ( .A1 ( ctmn_15337 ) , .A2 ( ctmn_15363 ) , 
    .ZN ( ctmn_16099 ) ) ;
AND2_X1 ctmi_1091 ( .A1 ( ctmn_14939 ) , .A2 ( phfnn_1724 ) , 
    .ZN ( ctmn_15799 ) ) ;
NOR2_X1 ctmi_1092 ( .A1 ( ctmn_15400 ) , .A2 ( phfnn_1745 ) , 
    .ZN ( ctmn_16111 ) ) ;
AND2_X1 ctmi_1093 ( .A1 ( ctmn_14966 ) , .A2 ( ctmn_15412 ) , 
    .ZN ( ctmn_15936 ) ) ;
OR2_X1 ctmi_1094 ( .A1 ( ctmn_15637 ) , .A2 ( ctmn_15753 ) , 
    .ZN ( ctmn_15970 ) ) ;
AOI21_X1 ctmi_1098 ( .B1 ( ctmn_14761 ) , .B2 ( ctmn_14969 ) , 
    .A ( HFSNET_19 ) , .ZN ( ctmn_15250 ) ) ;
AND2_X1 ctmi_1100 ( .A1 ( ctmn_14831 ) , .A2 ( clkgt_enable_net_702 ) , 
    .ZN ( ctmn_14889 ) ) ;
AND2_X1 ctmi_1109 ( .A1 ( phfnn_1587 ) , .A2 ( ctmn_14912 ) , 
    .ZN ( \u_fsm/idx_d[k][1] ) ) ;
AND2_X1 ctmi_1111 ( .A1 ( phfnn_1586 ) , .A2 ( ctmn_14794 ) , 
    .ZN ( \u_folded_mac/N31 ) ) ;
AND2_X1 ctmi_1112 ( .A1 ( HFSNET_29 ) , .A2 ( ctmn_15198 ) , 
    .ZN ( \u_folded_mac/N43 ) ) ;
AND2_X1 ctmi_1113 ( .A1 ( ctmn_14923 ) , .A2 ( ctmn_15198 ) , 
    .ZN ( \u_folded_mac/N44 ) ) ;
AND2_X1 ctmi_1114 ( .A1 ( ctmn_14929 ) , .A2 ( ctmn_15198 ) , 
    .ZN ( \u_folded_mac/N45 ) ) ;
AND2_X1 ctmi_1115 ( .A1 ( HFSNET_31 ) , .A2 ( ctmn_15198 ) , 
    .ZN ( \u_folded_mac/N49 ) ) ;
AND2_X1 ctmi_1116 ( .A1 ( ctmn_14949 ) , .A2 ( ctmn_15198 ) , 
    .ZN ( \u_folded_mac/N52 ) ) ;
AND2_X1 ctmi_1117 ( .A1 ( ctmn_15986 ) , .A2 ( phfnn_1711 ) , 
    .ZN ( ctmn_15390 ) ) ;
NOR2_X1 ctmi_1118 ( .A1 ( ctmn_15385 ) , .A2 ( phfnn_1632 ) , 
    .ZN ( ctmn_15986 ) ) ;
NOR3_X1 ctmi_1119 ( .A1 ( ctmn_15396 ) , .A2 ( ctmn_15402 ) , 
    .A3 ( ctmn_15406 ) , .ZN ( ctmn_15408 ) ) ;
NOR2_X1 ctmi_1120 ( .A1 ( ctmn_15427 ) , .A2 ( ctmn_15409 ) , 
    .ZN ( ctmn_15430 ) ) ;
AND2_X1 ctmi_1121 ( .A1 ( ctmn_15415 ) , .A2 ( ctmn_15432 ) , 
    .ZN ( ctmn_15434 ) ) ;
AND2_X1 ctmi_1122 ( .A1 ( phfnn_1653 ) , .A2 ( ctmn_15391 ) , 
    .ZN ( ctmn_15451 ) ) ;
AND2_X1 ctmi_1124 ( .A1 ( phfnn_1658 ) , .A2 ( ctmn_15482 ) , 
    .ZN ( ctmn_15484 ) ) ;
AND2_X1 ctmi_1126 ( .A1 ( ctmn_15356 ) , .A2 ( ctmn_15347 ) , 
    .ZN ( ctmn_15495 ) ) ;
AND2_X1 ctmi_1127 ( .A1 ( ctmn_15411 ) , .A2 ( phfnn_1658 ) , 
    .ZN ( ctmn_15497 ) ) ;
AND2_X1 ctmi_1129 ( .A1 ( ctmn_15571 ) , .A2 ( ctmn_15227 ) , 
    .ZN ( ctmn_15649 ) ) ;
OR2_X1 ctmi_1131 ( .A1 ( ctmn_1287 ) , .A2 ( ctmn_14790 ) , 
    .ZN ( ctmn_15619 ) ) ;
OR2_X1 ctmi_1134 ( .A1 ( ctmn_15649 ) , .A2 ( ctmn_15737 ) , 
    .ZN ( ctmn_15969 ) ) ;
AND2_X1 ctmi_1136 ( .A1 ( ctmn_15356 ) , .A2 ( ctmn_15395 ) , 
    .ZN ( ctmn_15712 ) ) ;
NAND4_X1 ctmi_1137 ( .A1 ( ctmn_15323 ) , .A2 ( ctmn_15395 ) , 
    .A3 ( ctmn_15384 ) , .A4 ( phfnn_1774 ) , .ZN ( ctmn_16000 ) ) ;
AND2_X1 ctmi_1139 ( .A1 ( ctmn_14964 ) , .A2 ( phfnn_1664 ) , 
    .ZN ( ctmn_15931 ) ) ;
AND2_X1 ctmi_1140 ( .A1 ( ctmn_15344 ) , .A2 ( ctmn_15353 ) , 
    .ZN ( ctmn_16014 ) ) ;
NAND3_X1 ctmi_1141 ( .A1 ( ctmn_14966 ) , .A2 ( phfnn_1795 ) , 
    .A3 ( phfnn_1759 ) , .ZN ( ctmn_16021 ) ) ;
AND2_X1 ctmi_1143 ( .A1 ( ctmn_14959 ) , .A2 ( ctmn_15437 ) , 
    .ZN ( ctmn_15841 ) ) ;
AND2_X1 ctmi_1144 ( .A1 ( ctmn_15316 ) , .A2 ( ctmn_15384 ) , 
    .ZN ( ctmn_15850 ) ) ;
AND2_X1 ctmi_1145 ( .A1 ( ctmn_14949 ) , .A2 ( ctmn_15351 ) , 
    .ZN ( ctmn_15870 ) ) ;
AND2_X1 ctmi_1153 ( .A1 ( ctmn_14933 ) , .A2 ( phfnn_1664 ) , 
    .ZN ( ctmn_15665 ) ) ;
OR3_X1 ctmi_1154 ( .A1 ( ctmn_15427 ) , .A2 ( HFSNET_12 ) , 
    .A3 ( ctmn_15382 ) , .ZN ( ctmn_15674 ) ) ;
AND2_X1 ctmi_1155 ( .A1 ( phfnn_1665 ) , .A2 ( ctmn_15391 ) , 
    .ZN ( ctmn_15709 ) ) ;
AND2_X1 ctmi_1157 ( .A1 ( ctmn_15482 ) , .A2 ( phfnn_1707 ) , 
    .ZN ( ctmn_15724 ) ) ;
OR3_X1 ctmi_1159 ( .A1 ( ctmn_15520 ) , .A2 ( phfnn_1706 ) , 
    .A3 ( ctmn_15737 ) , .ZN ( ctmn_15739 ) ) ;
AND2_X1 ctmi_1160 ( .A1 ( clkgt_enable_net_89 ) , 
    .A2 ( clkgt_nextstate_net_68 ) , .ZN ( \u_shift_reg/N43 ) ) ;
AND2_X1 ctmi_1161 ( .A1 ( phfnn_1586 ) , .A2 ( clkgt_nextstate_net_68 ) , 
    .ZN ( \u_shift_reg/N185 ) ) ;
AND2_X1 ctmi_1162 ( .A1 ( clkgt_enable_net_89 ) , 
    .A2 ( clkgt_nextstate_net_66 ) , .ZN ( \u_shift_reg/N44 ) ) ;
AND2_X1 ctmi_1163 ( .A1 ( phfnn_1586 ) , .A2 ( clkgt_nextstate_net_66 ) , 
    .ZN ( \u_shift_reg/N186 ) ) ;
AND2_X1 ctmi_1164 ( .A1 ( clkgt_enable_net_89 ) , 
    .A2 ( clkgt_nextstate_net_64 ) , .ZN ( \u_shift_reg/N45 ) ) ;
AND2_X1 ctmi_1165 ( .A1 ( clkgt_enable_net_89 ) , 
    .A2 ( clkgt_nextstate_net_62 ) , .ZN ( \u_shift_reg/N46 ) ) ;
AND2_X1 ctmi_1166 ( .A1 ( clkgt_enable_net_89 ) , 
    .A2 ( clkgt_nextstate_net_60 ) , .ZN ( \u_shift_reg/N47 ) ) ;
NOR2_X1 ctmi_1167 ( .A1 ( phfnn_1833 ) , 
    .A2 ( \DP_OP_397_376_58205_J1/ctmn_16711 ) , 
    .ZN ( \DP_OP_397_376_58205_J1/N_44 ) ) ;
AND2_X1 ctmi_1169 ( .A1 ( HFSNET_8 ) , .A2 ( ctmn_15415 ) , 
    .ZN ( ctmn_15879 ) ) ;
NAND4_X1 ctmi_1170 ( .A1 ( ctmn_15455 ) , .A2 ( phfnn_1740 ) , 
    .A3 ( ctmn_15986 ) , .A4 ( phfnn_1790 ) , .ZN ( ctmn_15885 ) ) ;
AND2_X1 ctmi_1171 ( .A1 ( ctmn_15323 ) , .A2 ( phfnn_1711 ) , 
    .ZN ( ctmn_15836 ) ) ;
AND2_X1 ctmi_1173 ( .A1 ( ctmn_15415 ) , .A2 ( phfnn_1684 ) , 
    .ZN ( ctmn_15924 ) ) ;
OR2_X1 ctmi_1175 ( .A1 ( ctmn_15520 ) , .A2 ( phfnn_1704 ) , 
    .ZN ( ctmn_15779 ) ) ;
XOR2_X1 ctmi_1177 ( .A ( \u_folded_mac/acc_base [19] ) , 
    .B ( \DP_OP_397_376_58205_J1/ctmn_16779 ) , .Z ( N797 ) ) ;
OR4_X1 ctmi_1179 ( .A1 ( ctmn_15737 ) , .A2 ( phfnn_1715 ) , 
    .A3 ( ctmn_15644 ) , .A4 ( ctmn_15753 ) , .ZN ( ctmn_15764 ) ) ;
AOI21_X1 ctmi_1180 ( .B1 ( ctmn_15632 ) , .B2 ( ctmn_15730 ) , 
    .A ( ctmn_15545 ) , .ZN ( ctmn_1302 ) ) ;
AND2_X1 ctmi_1183 ( .A1 ( ctmn_15347 ) , .A2 ( ctmn_15361 ) , 
    .ZN ( ctmn_15821 ) ) ;
AND2_X1 ctmi_1184 ( .A1 ( ctmn_15394 ) , .A2 ( HFSNET_7 ) , 
    .ZN ( ctmn_15828_CDR1 ) ) ;
AND2_X1 ctmi_1185 ( .A1 ( ctmn_15158 ) , .A2 ( phfnn_1657 ) , 
    .ZN ( ctmn_15838 ) ) ;
AOI21_X1 ctmi_1188 ( .B1 ( phfnn_1828 ) , 
    .B2 ( \DP_OP_397_376_58205_J1/ctmn_16711 ) , 
    .A ( \DP_OP_397_376_58205_J1/ctmn_16767 ) , .ZN ( ctmn_1304 ) ) ;
endmodule


