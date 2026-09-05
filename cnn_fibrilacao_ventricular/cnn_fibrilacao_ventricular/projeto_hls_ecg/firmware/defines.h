#ifndef DEFINES_H_
#define DEFINES_H_

#include "ap_fixed.h"
#include "ap_int.h"
#include "nnet_utils/nnet_types.h"
#include <array>
#include <cstddef>
#include <cstdio>
#include <tuple>
#include <tuple>


// hls-fpga-machine-learning insert numbers

// hls-fpga-machine-learning insert layer-precision
typedef nnet::array<ap_fixed<16,6>, 1000*1> input_t;
typedef nnet::array<ap_fixed<16,6>, 1*1> layer16_t;
typedef nnet::array<ap_fixed<16,6>, 1*1> layer18_t;
typedef ap_fixed<16,6> model_default_t;
typedef nnet::array<ap_fixed<37,17>, 6*1> features_0_result_t;
typedef ap_fixed<16,6> features_0_weight_t;
typedef ap_fixed<16,6> features_0_bias_t;
typedef nnet::array<ap_fixed<16,6>, 6*1> layer4_t;
typedef ap_fixed<18,8> features_2_table_t;
typedef nnet::array<ap_fixed<16,6>, 6*1> layer5_t;
typedef nnet::array<ap_fixed<16,6>, 6*1> layer19_t;
typedef nnet::array<ap_fixed<39,19>, 12*1> features_4_result_t;
typedef ap_fixed<16,6> features_4_weight_t;
typedef ap_fixed<16,6> features_4_bias_t;
typedef nnet::array<ap_fixed<16,6>, 12*1> layer8_t;
typedef ap_fixed<18,8> features_6_table_t;
typedef nnet::array<ap_fixed<16,6>, 12*1> layer9_t;
typedef nnet::array<ap_fixed<16,6>, 12*1> layer20_t;
typedef nnet::array<ap_fixed<39,19>, 19*1> features_8_result_t;
typedef ap_fixed<16,6> features_8_weight_t;
typedef ap_fixed<16,6> features_8_bias_t;
typedef nnet::array<ap_fixed<16,6>, 19*1> layer12_t;
typedef ap_fixed<18,8> features_10_table_t;
typedef nnet::array<ap_fixed<16,6>, 19*1> layer13_t;
typedef nnet::array<ap_fixed<16,6>, 1*1> layer17_t;
typedef ap_fixed<18,8> classifier_2_accum_t;
typedef nnet::array<ap_fixed<18,8>, 3*1> result_t;
typedef ap_fixed<18,8> classifier_2_weight_t;
typedef ap_fixed<18,8> classifier_2_bias_t;
typedef ap_uint<1> layer15_index;

// hls-fpga-machine-learning insert emulator-defines


#endif
