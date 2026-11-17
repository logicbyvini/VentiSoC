// =============================================================================
// AFib_ASIC Hardwired Parameters - v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC
// Target: TSMC 65nm LP | Folded MAC (8x8 -> 21-bit) | Symmetric INT8 PTQ
// Input Quantization: x_int8 = clip(round(x_zscore / 0.05280653), -128, 127)
// Input Clip Range: +/-6.7064 | Clinical Logit Offset (tau): +0.2405
// Note: Half-LSB rounding (+2^(SHIFT-1)) & Bias Correction pre-absorbed in Biases
// Parameter SHA-256: 772d2ac1788eacc0a8bb4e3acdfc240d5fcbeb2895e6f6ef2bc8555a647dd66c
// GENERATED FILE - DO NOT EDIT (afib_golden.write_svh_header)
// =============================================================================

`ifndef AFIB_PARAMS_SVH
`define AFIB_PARAMS_SVH

// --- Parameter identity (compare with afib_dpi_param_hash32() at time 0) ---
localparam logic [31:0] AFIB_PARAM_HASH32 = 32'h772D2AC1;
`ifndef SYNTHESIS
localparam string AFIB_VERSION_TAG  = "v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC";
localparam string AFIB_PARAM_SHA256 = "772d2ac1788eacc0a8bb4e3acdfc240d5fcbeb2895e6f6ef2bc8555a647dd66c";
`endif

// --- Requantization Arithmetic Right Shifts (>>>) ---
localparam int unsigned SHIFT_CONV1 = 8;
localparam int unsigned SHIFT_CONV2 = 7;
localparam int unsigned SHIFT_CONV3 = 8;
localparam int unsigned SHIFT_GAP   = 6;

// --- Block 1: Folded Conv1 + BN1 ---
localparam logic signed [7:0] W_CONV1 [0:3][0:0][0:4] = '{
    '{ '{8'sd71, 8'sd88, -8'sd20, 8'sd102, -8'sd39} },
    '{ '{8'sd18, -8'sd78, 8'sd86, 8'sd127, -8'sd79} },
    '{ '{8'sd77, 8'sd24, 8'sd78, 8'sd15, 8'sd50} },
    '{ '{-8'sd27, 8'sd126, 8'sd49, -8'sd58, 8'sd72} }
};

localparam logic signed [20:0] B_CONV1 [0:3] = '{
    -21'sd42, 21'sd222, -21'sd53, 21'sd207
};

// --- Block 2: Folded Conv2 + BN2 ---
localparam logic signed [7:0] W_CONV2 [0:7][0:3][0:4] = '{
    '{ '{-8'sd57, -8'sd36, -8'sd18, -8'sd35, 8'sd5}, '{-8'sd72, 8'sd50, -8'sd48, 8'sd38, 8'sd12}, '{-8'sd28, 8'sd32, 8'sd8, 8'sd49, 8'sd5}, '{-8'sd31, 8'sd7, -8'sd18, 8'sd31, 8'sd40} },
    '{ '{8'sd39, -8'sd31, 8'sd27, -8'sd6, 8'sd27}, '{-8'sd63, -8'sd88, -8'sd48, -8'sd78, 8'sd58}, '{8'sd27, 8'sd33, 8'sd6, -8'sd20, 8'sd46}, '{-8'sd59, -8'sd1, -8'sd72, 8'sd4, -8'sd34} },
    '{ '{8'sd30, -8'sd8, 8'sd73, -8'sd71, -8'sd61}, '{-8'sd36, 8'sd106, 8'sd23, 8'sd76, -8'sd91}, '{-8'sd99, -8'sd69, -8'sd75, 8'sd22, 8'sd21}, '{8'sd84, -8'sd32, -8'sd63, 8'sd46, -8'sd49} },
    '{ '{8'sd72, -8'sd11, 8'sd85, -8'sd49, -8'sd53}, '{8'sd16, 8'sd0, -8'sd2, 8'sd78, 8'sd45}, '{-8'sd60, -8'sd29, 8'sd127, -8'sd6, -8'sd45}, '{-8'sd101, -8'sd50, 8'sd32, 8'sd9, -8'sd89} },
    '{ '{8'sd6, -8'sd45, -8'sd52, -8'sd31, -8'sd38}, '{-8'sd33, 8'sd52, 8'sd10, 8'sd10, -8'sd60}, '{-8'sd38, -8'sd27, 8'sd1, -8'sd40, -8'sd14}, '{-8'sd34, -8'sd5, -8'sd19, 8'sd0, -8'sd41} },
    '{ '{-8'sd62, -8'sd48, -8'sd16, -8'sd43, 8'sd40}, '{-8'sd27, 8'sd50, 8'sd13, -8'sd51, 8'sd48}, '{-8'sd36, -8'sd30, -8'sd44, -8'sd69, 8'sd2}, '{-8'sd30, 8'sd17, -8'sd40, 8'sd43, -8'sd47} },
    '{ '{-8'sd26, 8'sd5, 8'sd44, 8'sd75, 8'sd62}, '{-8'sd76, 8'sd7, -8'sd22, 8'sd1, -8'sd45}, '{8'sd53, -8'sd61, 8'sd50, 8'sd31, 8'sd16}, '{-8'sd51, 8'sd50, 8'sd15, 8'sd17, -8'sd55} },
    '{ '{8'sd29, -8'sd14, -8'sd11, 8'sd65, 8'sd25}, '{-8'sd40, -8'sd44, 8'sd9, 8'sd28, -8'sd5}, '{-8'sd35, -8'sd16, -8'sd29, 8'sd40, 8'sd62}, '{-8'sd59, 8'sd5, 8'sd40, 8'sd5, -8'sd13} }
};

localparam logic signed [20:0] B_CONV2 [0:7] = '{
    21'sd473, 21'sd1467, 21'sd893, 21'sd250, 21'sd2246, 21'sd1948, -21'sd304, -21'sd212
};

// --- Block 3: Folded Conv3 + BN3 ---
localparam logic signed [7:0] W_CONV3 [0:15][0:7][0:4] = '{
    '{ '{8'sd66, 8'sd105, 8'sd10, -8'sd26, 8'sd4}, '{-8'sd3, 8'sd39, 8'sd47, -8'sd120, -8'sd32}, '{8'sd64, 8'sd37, -8'sd3, -8'sd58, -8'sd73}, '{-8'sd77, -8'sd13, 8'sd69, 8'sd90, 8'sd60}, '{-8'sd112, -8'sd94, -8'sd58, 8'sd72, -8'sd20}, '{-8'sd44, 8'sd25, -8'sd59, -8'sd106, 8'sd44}, '{-8'sd25, 8'sd5, -8'sd73, 8'sd111, 8'sd115}, '{8'sd48, -8'sd52, -8'sd82, -8'sd63, 8'sd92} },
    '{ '{8'sd47, 8'sd63, 8'sd52, 8'sd20, 8'sd13}, '{-8'sd49, -8'sd77, -8'sd70, 8'sd33, -8'sd46}, '{-8'sd19, -8'sd67, -8'sd30, -8'sd64, -8'sd59}, '{8'sd36, -8'sd5, 8'sd52, -8'sd1, -8'sd41}, '{-8'sd39, -8'sd71, -8'sd47, -8'sd91, 8'sd32}, '{-8'sd67, 8'sd13, 8'sd19, 8'sd45, -8'sd72}, '{8'sd82, -8'sd15, 8'sd43, 8'sd100, -8'sd4}, '{8'sd10, -8'sd6, -8'sd58, 8'sd45, -8'sd65} },
    '{ '{8'sd45, 8'sd62, 8'sd74, -8'sd15, -8'sd56}, '{-8'sd1, 8'sd51, -8'sd89, -8'sd10, -8'sd45}, '{-8'sd12, -8'sd74, -8'sd62, -8'sd27, -8'sd79}, '{8'sd77, 8'sd67, -8'sd1, 8'sd15, -8'sd5}, '{-8'sd101, -8'sd125, 8'sd8, -8'sd56, -8'sd63}, '{-8'sd34, -8'sd62, -8'sd55, -8'sd7, -8'sd6}, '{-8'sd8, -8'sd32, -8'sd64, 8'sd92, -8'sd25}, '{8'sd18, -8'sd16, 8'sd13, 8'sd93, 8'sd66} },
    '{ '{-8'sd55, 8'sd9, 8'sd48, 8'sd27, 8'sd62}, '{8'sd53, 8'sd10, 8'sd2, -8'sd26, -8'sd2}, '{8'sd47, 8'sd9, -8'sd55, -8'sd40, -8'sd20}, '{-8'sd84, -8'sd73, -8'sd27, 8'sd46, 8'sd23}, '{-8'sd37, -8'sd56, 8'sd50, -8'sd28, 8'sd20}, '{8'sd21, -8'sd31, -8'sd4, 8'sd21, 8'sd13}, '{-8'sd33, -8'sd66, -8'sd66, -8'sd55, 8'sd54}, '{-8'sd30, -8'sd49, -8'sd2, 8'sd5, 8'sd44} },
    '{ '{8'sd68, 8'sd63, -8'sd87, 8'sd11, 8'sd40}, '{-8'sd13, -8'sd55, 8'sd107, -8'sd52, -8'sd61}, '{-8'sd120, 8'sd26, 8'sd69, 8'sd39, 8'sd15}, '{-8'sd79, -8'sd110, -8'sd9, 8'sd76, 8'sd31}, '{-8'sd50, 8'sd22, -8'sd56, -8'sd12, 8'sd49}, '{8'sd77, 8'sd116, -8'sd68, 8'sd92, -8'sd58}, '{8'sd21, 8'sd51, -8'sd27, 8'sd73, -8'sd108}, '{-8'sd57, 8'sd47, -8'sd39, -8'sd22, -8'sd71} },
    '{ '{8'sd57, 8'sd29, 8'sd24, -8'sd45, -8'sd42}, '{8'sd2, 8'sd19, -8'sd30, -8'sd48, 8'sd82}, '{-8'sd3, -8'sd18, -8'sd39, -8'sd83, -8'sd58}, '{-8'sd19, -8'sd45, 8'sd29, 8'sd4, -8'sd13}, '{8'sd49, 8'sd6, 8'sd37, -8'sd41, -8'sd65}, '{8'sd1, -8'sd81, -8'sd83, -8'sd10, -8'sd25}, '{-8'sd32, 8'sd68, 8'sd70, 8'sd29, 8'sd17}, '{-8'sd57, -8'sd36, 8'sd27, 8'sd53, 8'sd23} },
    '{ '{-8'sd6, 8'sd30, -8'sd65, 8'sd31, -8'sd55}, '{-8'sd2, -8'sd35, 8'sd22, -8'sd10, 8'sd25}, '{8'sd27, 8'sd84, 8'sd68, -8'sd45, -8'sd72}, '{8'sd71, 8'sd42, -8'sd81, -8'sd34, -8'sd83}, '{-8'sd41, 8'sd27, 8'sd25, 8'sd25, -8'sd4}, '{8'sd104, 8'sd17, -8'sd29, 8'sd8, -8'sd6}, '{8'sd18, -8'sd55, 8'sd15, -8'sd57, -8'sd75}, '{-8'sd26, 8'sd62, 8'sd44, 8'sd44, 8'sd22} },
    '{ '{8'sd50, -8'sd38, -8'sd50, 8'sd49, -8'sd36}, '{-8'sd91, -8'sd15, -8'sd2, 8'sd59, -8'sd43}, '{-8'sd30, -8'sd17, -8'sd59, -8'sd62, 8'sd43}, '{8'sd5, 8'sd77, 8'sd113, 8'sd27, 8'sd59}, '{-8'sd13, -8'sd22, 8'sd2, -8'sd23, -8'sd6}, '{8'sd49, -8'sd48, -8'sd49, -8'sd29, -8'sd77}, '{8'sd51, 8'sd44, 8'sd70, 8'sd68, -8'sd48}, '{-8'sd34, -8'sd46, -8'sd11, 8'sd20, -8'sd69} },
    '{ '{8'sd14, -8'sd70, -8'sd52, -8'sd93, 8'sd74}, '{-8'sd84, 8'sd81, 8'sd4, -8'sd40, 8'sd73}, '{-8'sd40, 8'sd27, 8'sd45, -8'sd80, 8'sd31}, '{8'sd6, -8'sd2, 8'sd45, 8'sd50, -8'sd42}, '{-8'sd56, 8'sd63, 8'sd39, -8'sd12, -8'sd103}, '{-8'sd27, -8'sd98, 8'sd48, -8'sd83, -8'sd23}, '{8'sd11, 8'sd37, 8'sd111, 8'sd42, 8'sd79}, '{8'sd81, 8'sd75, -8'sd13, -8'sd10, 8'sd58} },
    '{ '{-8'sd2, 8'sd56, 8'sd3, -8'sd43, 8'sd37}, '{8'sd26, 8'sd57, 8'sd127, 8'sd67, 8'sd96}, '{-8'sd6, -8'sd73, -8'sd44, -8'sd36, -8'sd85}, '{-8'sd19, -8'sd57, -8'sd47, -8'sd24, -8'sd81}, '{-8'sd86, 8'sd20, 8'sd64, -8'sd51, -8'sd53}, '{8'sd36, -8'sd45, -8'sd39, 8'sd46, -8'sd105}, '{8'sd52, 8'sd112, 8'sd38, 8'sd52, -8'sd16}, '{8'sd32, 8'sd22, 8'sd56, 8'sd68, 8'sd108} },
    '{ '{-8'sd44, 8'sd7, -8'sd49, -8'sd67, -8'sd2}, '{-8'sd88, 8'sd70, 8'sd6, -8'sd59, 8'sd52}, '{-8'sd85, -8'sd32, -8'sd30, -8'sd98, -8'sd53}, '{8'sd17, 8'sd76, 8'sd84, 8'sd61, -8'sd28}, '{-8'sd78, 8'sd50, 8'sd1, -8'sd30, -8'sd13}, '{-8'sd92, -8'sd47, 8'sd56, -8'sd52, -8'sd19}, '{-8'sd39, -8'sd10, 8'sd16, -8'sd25, 8'sd4}, '{8'sd68, -8'sd58, 8'sd28, -8'sd36, -8'sd30} },
    '{ '{8'sd30, 8'sd66, -8'sd35, -8'sd25, -8'sd75}, '{-8'sd56, -8'sd90, -8'sd26, 8'sd36, -8'sd87}, '{8'sd62, 8'sd41, -8'sd107, -8'sd18, 8'sd24}, '{-8'sd3, 8'sd1, -8'sd28, 8'sd106, -8'sd27}, '{8'sd43, -8'sd16, 8'sd6, 8'sd58, -8'sd51}, '{-8'sd91, -8'sd43, 8'sd74, -8'sd72, -8'sd3}, '{-8'sd57, 8'sd63, 8'sd36, 8'sd26, 8'sd69}, '{8'sd27, 8'sd51, -8'sd77, 8'sd9, 8'sd61} },
    '{ '{8'sd92, 8'sd54, -8'sd49, 8'sd54, -8'sd7}, '{8'sd1, -8'sd88, -8'sd1, 8'sd60, 8'sd21}, '{-8'sd25, 8'sd36, -8'sd34, 8'sd62, -8'sd80}, '{8'sd1, -8'sd55, -8'sd26, 8'sd28, 8'sd86}, '{8'sd7, 8'sd62, -8'sd6, 8'sd36, 8'sd44}, '{8'sd76, -8'sd57, 8'sd50, 8'sd25, -8'sd48}, '{-8'sd11, -8'sd39, 8'sd33, -8'sd46, 8'sd44}, '{8'sd45, -8'sd44, 8'sd32, 8'sd6, 8'sd51} },
    '{ '{8'sd27, -8'sd56, 8'sd51, 8'sd65, 8'sd36}, '{-8'sd55, -8'sd5, -8'sd39, -8'sd13, 8'sd46}, '{8'sd2, 8'sd40, -8'sd33, 8'sd32, 8'sd51}, '{-8'sd90, -8'sd76, -8'sd30, 8'sd43, -8'sd68}, '{-8'sd46, 8'sd50, 8'sd25, 8'sd63, -8'sd35}, '{-8'sd36, 8'sd53, 8'sd50, 8'sd60, 8'sd33}, '{-8'sd4, 8'sd53, -8'sd55, -8'sd45, 8'sd36}, '{-8'sd72, -8'sd33, 8'sd37, 8'sd10, 8'sd19} },
    '{ '{-8'sd21, -8'sd2, 8'sd70, -8'sd69, -8'sd16}, '{8'sd38, -8'sd81, 8'sd90, -8'sd67, -8'sd18}, '{8'sd7, -8'sd47, -8'sd95, 8'sd16, -8'sd6}, '{-8'sd38, -8'sd34, 8'sd72, 8'sd28, 8'sd30}, '{-8'sd48, -8'sd36, -8'sd37, -8'sd47, -8'sd71}, '{8'sd6, 8'sd2, -8'sd38, -8'sd19, -8'sd59}, '{8'sd46, 8'sd50, -8'sd24, -8'sd77, 8'sd47}, '{8'sd42, -8'sd22, 8'sd87, -8'sd38, 8'sd46} },
    '{ '{8'sd69, -8'sd68, 8'sd71, -8'sd120, -8'sd95}, '{-8'sd19, -8'sd29, 8'sd95, -8'sd29, 8'sd16}, '{-8'sd71, 8'sd77, 8'sd0, -8'sd73, -8'sd22}, '{8'sd75, 8'sd74, -8'sd49, -8'sd83, -8'sd27}, '{8'sd33, 8'sd56, 8'sd81, -8'sd8, 8'sd68}, '{8'sd102, 8'sd8, 8'sd81, 8'sd47, 8'sd85}, '{-8'sd70, -8'sd43, -8'sd28, -8'sd17, 8'sd29}, '{-8'sd50, 8'sd61, -8'sd46, 8'sd48, -8'sd47} }
};

localparam logic signed [20:0] B_CONV3 [0:15] = '{
    21'sd650, 21'sd3484, 21'sd4418, 21'sd3303, 21'sd675, 21'sd2908, 21'sd49, 21'sd1025, -21'sd1726, -21'sd2433, 21'sd5852, 21'sd1157, -21'sd3993, -21'sd513, 21'sd3267, -21'sd1640
};

// --- Final Classifier: Fused GAP (N=55, >>6) + FC + Clinical Threshold ---
localparam logic signed [7:0] W_FC [0:15] = '{
    8'sd46, 8'sd95, 8'sd39, -8'sd69, -8'sd127, 8'sd28, -8'sd81, 8'sd52, 8'sd70, 8'sd33, 8'sd94, 8'sd96, 8'sd9, -8'sd106, 8'sd90, -8'sd77
};

localparam logic signed [20:0] B_FC = -21'sd2197;

`endif // AFIB_PARAMS_SVH
