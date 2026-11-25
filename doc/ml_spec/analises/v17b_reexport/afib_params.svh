// =============================================================================
// AFib_ASIC Hardwired Parameters - v17b_TapeOutCandidate
// Target: TSMC 65nm LP | Folded MAC (8x8 -> 21-bit) | Symmetric INT8 PTQ
// Input Quantization: x_int8 = clip(round(x_zscore / 0.05280653), -128, 127)
// Input Clip Range: +/-6.7064 | Clinical Logit Offset (tau): +0.2697
// Note: Half-LSB rounding (+2^(SHIFT-1)) & Bias Correction pre-absorbed in Biases
// Parameter SHA-256: 942d22c37bfc9f5f26a45cfe40852b4be916283121901863262fffb1bafa5c50
// GENERATED FILE - DO NOT EDIT (afib_golden.write_svh_header)
// =============================================================================

`ifndef AFIB_PARAMS_SVH
`define AFIB_PARAMS_SVH

// --- Parameter identity (compare with afib_dpi_param_hash32() at time 0) ---
localparam logic [31:0] AFIB_PARAM_HASH32 = 32'h942D22C3;
`ifndef SYNTHESIS
localparam string AFIB_VERSION_TAG  = "v17b_TapeOutCandidate";
localparam string AFIB_PARAM_SHA256 = "942d22c37bfc9f5f26a45cfe40852b4be916283121901863262fffb1bafa5c50";
`endif

// --- Requantization Arithmetic Right Shifts (>>>) ---
localparam int unsigned SHIFT_CONV1 = 8;
localparam int unsigned SHIFT_CONV2 = 7;
localparam int unsigned SHIFT_CONV3 = 5;
localparam int unsigned SHIFT_GAP   = 6;

// --- Block 1: Folded Conv1 + BN1 ---
localparam logic signed [7:0] W_CONV1 [0:3][0:0][0:4] = '{
    '{ '{8'sd110, 8'sd40, -8'sd31, 8'sd91, -8'sd103} },
    '{ '{-8'sd17, -8'sd69, 8'sd103, 8'sd127, -8'sd50} },
    '{ '{8'sd88, 8'sd16, 8'sd78, 8'sd7, 8'sd73} },
    '{ '{-8'sd4, 8'sd37, 8'sd107, -8'sd21, 8'sd56} }
};

localparam logic signed [20:0] B_CONV1 [0:3] = '{
    -21'sd533, 21'sd493, -21'sd35, 21'sd1038
};

// --- Block 2: Folded Conv2 + BN2 ---
localparam logic signed [7:0] W_CONV2 [0:7][0:3][0:4] = '{
    '{ '{-8'sd24, -8'sd29, 8'sd16, -8'sd11, 8'sd27}, '{-8'sd67, 8'sd73, 8'sd0, -8'sd5, 8'sd9}, '{-8'sd20, 8'sd14, 8'sd70, 8'sd21, 8'sd7}, '{-8'sd23, 8'sd21, -8'sd8, -8'sd3, -8'sd3} },
    '{ '{-8'sd29, -8'sd11, -8'sd17, -8'sd22, 8'sd5}, '{-8'sd82, -8'sd127, -8'sd102, -8'sd101, 8'sd14}, '{8'sd80, 8'sd47, 8'sd42, 8'sd9, 8'sd57}, '{-8'sd12, -8'sd3, -8'sd16, 8'sd15, -8'sd10} },
    '{ '{8'sd24, -8'sd8, 8'sd80, -8'sd17, -8'sd1}, '{-8'sd15, 8'sd51, 8'sd7, 8'sd74, -8'sd95}, '{-8'sd89, -8'sd49, 8'sd10, 8'sd31, 8'sd16}, '{8'sd19, -8'sd3, -8'sd40, 8'sd34, -8'sd73} },
    '{ '{8'sd48, -8'sd55, 8'sd41, 8'sd5, -8'sd31}, '{-8'sd24, 8'sd42, -8'sd31, 8'sd14, 8'sd6}, '{-8'sd23, -8'sd10, 8'sd71, -8'sd40, -8'sd29}, '{-8'sd112, 8'sd41, 8'sd18, -8'sd29, -8'sd73} },
    '{ '{-8'sd44, -8'sd40, -8'sd57, -8'sd95, -8'sd57}, '{-8'sd90, -8'sd4, 8'sd8, 8'sd8, -8'sd84}, '{-8'sd33, 8'sd0, 8'sd41, 8'sd30, -8'sd38}, '{-8'sd9, 8'sd37, 8'sd10, 8'sd40, -8'sd35} },
    '{ '{-8'sd30, -8'sd35, -8'sd19, -8'sd10, 8'sd11}, '{8'sd10, 8'sd24, -8'sd10, -8'sd95, 8'sd38}, '{-8'sd32, -8'sd13, -8'sd49, -8'sd47, -8'sd14}, '{8'sd16, 8'sd15, -8'sd23, -8'sd18, -8'sd20} },
    '{ '{-8'sd24, -8'sd29, 8'sd16, 8'sd53, 8'sd8}, '{-8'sd95, 8'sd12, -8'sd20, -8'sd1, 8'sd1}, '{8'sd66, -8'sd15, 8'sd43, 8'sd7, 8'sd1}, '{-8'sd114, 8'sd20, 8'sd0, 8'sd20, -8'sd25} },
    '{ '{-8'sd1, -8'sd37, 8'sd4, 8'sd16, 8'sd32}, '{-8'sd98, -8'sd95, -8'sd39, -8'sd3, 8'sd3}, '{8'sd9, 8'sd58, 8'sd20, 8'sd20, 8'sd29}, '{-8'sd51, 8'sd11, 8'sd7, -8'sd14, -8'sd6} }
};

localparam logic signed [20:0] B_CONV2 [0:7] = '{
    -21'sd203, 21'sd1691, 21'sd102, 21'sd1801, 21'sd1152, 21'sd802, 21'sd502, 21'sd619
};

// --- Block 3: Folded Conv3 + BN3 ---
localparam logic signed [7:0] W_CONV3 [0:15][0:7][0:4] = '{
    '{ '{-8'sd20, -8'sd10, -8'sd41, -8'sd21, -8'sd9}, '{-8'sd32, 8'sd44, -8'sd24, -8'sd71, 8'sd4}, '{-8'sd30, -8'sd19, -8'sd24, -8'sd45, -8'sd24}, '{8'sd15, 8'sd11, 8'sd27, 8'sd22, 8'sd27}, '{-8'sd28, -8'sd127, -8'sd63, -8'sd51, -8'sd38}, '{8'sd13, -8'sd11, -8'sd22, -8'sd38, 8'sd3}, '{8'sd20, 8'sd28, 8'sd34, 8'sd28, 8'sd34}, '{8'sd33, 8'sd9, 8'sd13, 8'sd10, 8'sd57} },
    '{ '{-8'sd1, -8'sd12, -8'sd6, -8'sd2, -8'sd19}, '{8'sd31, -8'sd22, -8'sd53, 8'sd18, -8'sd11}, '{-8'sd13, -8'sd20, -8'sd48, -8'sd20, -8'sd14}, '{8'sd5, 8'sd10, 8'sd18, 8'sd23, 8'sd20}, '{-8'sd95, -8'sd53, -8'sd24, -8'sd66, -8'sd64}, '{-8'sd4, -8'sd8, -8'sd24, -8'sd7, -8'sd14}, '{8'sd28, 8'sd11, 8'sd17, 8'sd31, 8'sd27}, '{8'sd15, 8'sd4, -8'sd2, 8'sd26, 8'sd12} },
    '{ '{-8'sd9, -8'sd21, -8'sd13, 8'sd5, -8'sd35}, '{8'sd43, 8'sd13, -8'sd65, 8'sd25, 8'sd27}, '{-8'sd16, -8'sd14, -8'sd25, -8'sd27, -8'sd8}, '{8'sd15, 8'sd20, 8'sd16, 8'sd22, 8'sd32}, '{-8'sd118, -8'sd87, -8'sd27, -8'sd64, -8'sd90}, '{-8'sd11, -8'sd3, -8'sd16, 8'sd3, 8'sd7}, '{8'sd25, 8'sd19, -8'sd2, 8'sd18, 8'sd22}, '{8'sd20, 8'sd12, 8'sd21, 8'sd41, 8'sd48} },
    '{ '{8'sd6, -8'sd4, 8'sd27, 8'sd26, 8'sd39}, '{8'sd49, 8'sd50, 8'sd23, -8'sd44, 8'sd2}, '{8'sd1, 8'sd6, 8'sd6, 8'sd16, 8'sd35}, '{-8'sd36, -8'sd55, -8'sd49, -8'sd16, 8'sd10}, '{-8'sd10, 8'sd30, 8'sd60, 8'sd60, 8'sd19}, '{8'sd60, 8'sd14, 8'sd25, 8'sd4, 8'sd45}, '{8'sd4, -8'sd25, -8'sd48, -8'sd52, -8'sd44}, '{-8'sd19, -8'sd2, -8'sd30, -8'sd51, -8'sd41} },
    '{ '{8'sd7, -8'sd2, 8'sd7, 8'sd14, 8'sd28}, '{8'sd37, 8'sd21, 8'sd38, -8'sd30, 8'sd6}, '{-8'sd2, 8'sd8, 8'sd19, 8'sd13, 8'sd37}, '{-8'sd36, -8'sd59, -8'sd48, -8'sd26, 8'sd14}, '{8'sd1, 8'sd46, 8'sd15, 8'sd65, 8'sd26}, '{8'sd74, 8'sd54, -8'sd5, -8'sd12, 8'sd47}, '{8'sd8, -8'sd32, -8'sd42, -8'sd23, -8'sd44}, '{8'sd0, -8'sd7, -8'sd32, -8'sd55, -8'sd24} },
    '{ '{-8'sd4, -8'sd25, -8'sd27, 8'sd7, -8'sd7}, '{8'sd25, 8'sd41, -8'sd35, -8'sd33, 8'sd52}, '{-8'sd26, -8'sd9, -8'sd11, -8'sd39, -8'sd15}, '{8'sd10, 8'sd15, 8'sd12, 8'sd9, 8'sd25}, '{-8'sd87, -8'sd115, -8'sd34, -8'sd25, -8'sd58}, '{-8'sd1, -8'sd22, -8'sd11, -8'sd9, 8'sd7}, '{8'sd33, 8'sd46, 8'sd29, 8'sd17, 8'sd23}, '{8'sd2, 8'sd3, 8'sd4, 8'sd20, 8'sd49} },
    '{ '{8'sd35, 8'sd10, 8'sd5, 8'sd4, 8'sd2}, '{-8'sd50, 8'sd19, 8'sd38, 8'sd64, 8'sd7}, '{8'sd23, 8'sd38, 8'sd7, -8'sd3, -8'sd7}, '{-8'sd1, 8'sd8, -8'sd41, -8'sd43, -8'sd45}, '{8'sd69, -8'sd31, 8'sd3, 8'sd3, 8'sd43}, '{8'sd48, 8'sd58, 8'sd26, 8'sd16, -8'sd11}, '{-8'sd34, -8'sd59, -8'sd7, -8'sd18, -8'sd13}, '{-8'sd41, -8'sd20, -8'sd1, 8'sd4, -8'sd41} },
    '{ '{-8'sd20, -8'sd28, -8'sd31, 8'sd13, -8'sd41}, '{8'sd30, 8'sd15, -8'sd61, 8'sd30, 8'sd31}, '{-8'sd12, -8'sd15, -8'sd24, -8'sd23, -8'sd10}, '{8'sd14, 8'sd18, 8'sd22, 8'sd15, 8'sd34}, '{-8'sd127, -8'sd85, -8'sd12, -8'sd70, -8'sd81}, '{-8'sd3, -8'sd13, -8'sd7, -8'sd5, 8'sd1}, '{8'sd42, 8'sd33, 8'sd17, 8'sd23, 8'sd32}, '{8'sd2, 8'sd4, -8'sd1, 8'sd29, 8'sd26} },
    '{ '{-8'sd15, -8'sd35, -8'sd38, -8'sd13, -8'sd1}, '{-8'sd1, 8'sd41, -8'sd34, -8'sd45, 8'sd37}, '{-8'sd28, -8'sd5, -8'sd3, -8'sd41, -8'sd13}, '{8'sd13, 8'sd19, 8'sd11, 8'sd8, 8'sd21}, '{-8'sd70, -8'sd124, -8'sd46, -8'sd9, -8'sd42}, '{8'sd3, -8'sd30, -8'sd5, -8'sd22, 8'sd1}, '{8'sd27, 8'sd34, 8'sd36, 8'sd27, 8'sd23}, '{8'sd13, 8'sd26, -8'sd2, 8'sd10, 8'sd37} },
    '{ '{-8'sd22, 8'sd3, -8'sd34, -8'sd39, 8'sd0}, '{-8'sd8, -8'sd1, 8'sd49, -8'sd25, 8'sd8}, '{-8'sd5, -8'sd22, -8'sd18, -8'sd6, -8'sd5}, '{8'sd10, -8'sd8, 8'sd24, 8'sd14, 8'sd1}, '{-8'sd57, -8'sd66, -8'sd58, -8'sd77, -8'sd64}, '{8'sd36, -8'sd2, -8'sd25, -8'sd12, -8'sd42}, '{8'sd33, 8'sd15, 8'sd43, 8'sd32, 8'sd12}, '{8'sd37, -8'sd11, 8'sd42, 8'sd32, 8'sd57} },
    '{ '{-8'sd18, -8'sd17, -8'sd32, -8'sd5, 8'sd2}, '{-8'sd31, 8'sd49, -8'sd35, -8'sd50, 8'sd26}, '{-8'sd38, -8'sd13, -8'sd15, -8'sd46, -8'sd20}, '{8'sd21, 8'sd19, 8'sd24, 8'sd18, 8'sd24}, '{-8'sd43, -8'sd114, -8'sd49, -8'sd14, -8'sd30}, '{8'sd0, -8'sd24, 8'sd0, -8'sd31, 8'sd4}, '{8'sd18, 8'sd27, 8'sd22, 8'sd7, 8'sd23}, '{8'sd20, 8'sd13, 8'sd7, 8'sd10, 8'sd31} },
    '{ '{-8'sd31, -8'sd9, -8'sd26, -8'sd51, -8'sd64}, '{-8'sd15, -8'sd41, -8'sd26, 8'sd48, -8'sd60}, '{-8'sd18, -8'sd17, -8'sd44, -8'sd21, -8'sd16}, '{8'sd20, 8'sd1, 8'sd17, 8'sd37, 8'sd30}, '{8'sd12, 8'sd6, -8'sd44, -8'sd68, -8'sd61}, '{-8'sd24, 8'sd47, 8'sd15, -8'sd11, -8'sd8}, '{8'sd27, 8'sd3, 8'sd42, 8'sd42, 8'sd37}, '{8'sd38, 8'sd25, 8'sd21, 8'sd32, 8'sd16} },
    '{ '{-8'sd9, -8'sd7, -8'sd25, 8'sd0, -8'sd30}, '{8'sd25, -8'sd9, -8'sd69, 8'sd10, 8'sd8}, '{-8'sd19, -8'sd10, -8'sd29, -8'sd22, -8'sd17}, '{8'sd12, -8'sd1, 8'sd14, 8'sd20, 8'sd33}, '{-8'sd94, -8'sd76, -8'sd5, -8'sd65, -8'sd106}, '{-8'sd3, 8'sd5, -8'sd29, -8'sd12, -8'sd4}, '{8'sd34, 8'sd17, 8'sd14, 8'sd21, 8'sd38}, '{8'sd33, 8'sd22, 8'sd29, 8'sd28, 8'sd41} },
    '{ '{8'sd5, 8'sd0, 8'sd21, 8'sd22, 8'sd23}, '{8'sd41, 8'sd45, 8'sd8, -8'sd34, 8'sd2}, '{-8'sd2, 8'sd8, 8'sd5, 8'sd27, 8'sd41}, '{-8'sd35, -8'sd53, -8'sd51, -8'sd23, 8'sd0}, '{-8'sd13, 8'sd40, 8'sd54, 8'sd55, 8'sd17}, '{8'sd46, 8'sd23, 8'sd34, 8'sd2, 8'sd27}, '{8'sd15, -8'sd16, -8'sd46, -8'sd56, -8'sd26}, '{-8'sd30, -8'sd5, -8'sd21, -8'sd48, -8'sd38} },
    '{ '{-8'sd41, -8'sd6, -8'sd25, -8'sd51, -8'sd18}, '{-8'sd4, -8'sd43, 8'sd29, -8'sd7, -8'sd29}, '{-8'sd14, -8'sd20, -8'sd35, -8'sd11, -8'sd10}, '{8'sd24, -8'sd1, 8'sd24, 8'sd32, 8'sd8}, '{-8'sd20, -8'sd58, -8'sd31, -8'sd67, -8'sd81}, '{8'sd12, 8'sd30, -8'sd19, -8'sd7, -8'sd30}, '{8'sd34, 8'sd14, 8'sd26, 8'sd20, 8'sd22}, '{8'sd41, 8'sd19, 8'sd50, 8'sd39, 8'sd33} },
    '{ '{8'sd40, 8'sd8, 8'sd7, -8'sd1, 8'sd0}, '{-8'sd48, 8'sd16, 8'sd42, 8'sd60, 8'sd8}, '{8'sd19, 8'sd32, 8'sd3, -8'sd4, -8'sd8}, '{8'sd3, 8'sd13, -8'sd35, -8'sd41, -8'sd46}, '{8'sd63, -8'sd41, -8'sd5, -8'sd3, 8'sd44}, '{8'sd56, 8'sd58, 8'sd26, 8'sd13, -8'sd7}, '{-8'sd39, -8'sd54, 8'sd1, -8'sd10, -8'sd3}, '{-8'sd39, -8'sd24, -8'sd8, 8'sd4, -8'sd49} }
};

localparam logic signed [20:0] B_CONV3 [0:15] = '{
    21'sd1247, 21'sd867, 21'sd72, 21'sd282, 21'sd423, -21'sd119, 21'sd247, 21'sd220, 21'sd598, 21'sd305, 21'sd660, 21'sd763, 21'sd691, 21'sd578, 21'sd697, 21'sd160
};

// --- Final Classifier: Fused GAP (N=55, >>6) + FC + Clinical Threshold ---
localparam logic signed [7:0] W_FC [0:15] = '{
    8'sd72, 8'sd83, 8'sd73, -8'sd111, -8'sd127, 8'sd68, -8'sd113, 8'sd73, 8'sd78, 8'sd69, 8'sd87, 8'sd93, 8'sd63, -8'sd122, 8'sd85, -8'sd113
};

localparam logic signed [20:0] B_FC = -21'sd2403;

`endif // AFIB_PARAMS_SVH
