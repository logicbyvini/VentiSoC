// =============================================================================
// File: afib_ref_pkg.sv
// DPI-C imports of the bit-true reference model (afib_ref_model.c, M2).
// Layer index: 0 = Conv1, 1 = Conv2, 2 = Conv3. Positions are conv/pool indices.
//
// Typical use in the scoreboard:
//   byte win[1500];
//   int  pred = afib_ref_pkg::afib_dpi_run_window(win);   // < 0 means model error
//   for (int p = 0; p < afib_ref_pkg::afib_dpi_conv_len(0); p++)
//     for (int c = 0; c < afib_ref_pkg::afib_dpi_num_ch(0); c++)
//       exp_q.push_back(afib_ref_pkg::afib_dpi_conv(0, c, p)); // position-major = RTL order
//
// Parameter consistency check at time 0 (vPlan TP23), in a scope that includes
// afib_params.svh:
//   initial if (afib_ref_pkg::afib_dpi_param_hash32() != int'(AFIB_PARAM_HASH32))
//     $fatal(1, "afib_params.svh and afib_params.h come from different exports");
// =============================================================================
package afib_ref_pkg;

  import "DPI-C" function int afib_dpi_run_window(input byte x[1500]);

  import "DPI-C" function int afib_dpi_conv_len (input int layer);
  import "DPI-C" function int afib_dpi_pool_len (input int layer);
  import "DPI-C" function int afib_dpi_num_ch   (input int layer);

  import "DPI-C" function int afib_dpi_conv     (input int layer, input int ch, input int pos);
  import "DPI-C" function int afib_dpi_pool     (input int layer, input int ch, input int pos);
  import "DPI-C" function int afib_dpi_gap_sum  (input int ch);
  import "DPI-C" function int afib_dpi_gap_int8 (input int ch);
  import "DPI-C" function int afib_dpi_logit    ();
  import "DPI-C" function int afib_dpi_pred     ();

  import "DPI-C" function int afib_dpi_param_hash32 ();

endpackage : afib_ref_pkg
