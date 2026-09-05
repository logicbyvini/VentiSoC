#include <iostream>

#include "myproject.h"
#include "parameters.h"


void myproject(
    hls::stream<input_t> &x,
    hls::stream<result_t> &layer15_out
) {

    // hls-fpga-machine-learning insert IO
    #pragma HLS INTERFACE axis port=x,layer15_out 
    #pragma HLS DATAFLOW

    // hls-fpga-machine-learning insert load weights
#ifndef __SYNTHESIS__
    static bool loaded_weights = false;
    if (!loaded_weights) {
        nnet::load_weights_from_txt<features_0_weight_t, 66>(w2, "w2.txt");
        nnet::load_weights_from_txt<features_0_bias_t, 6>(b2, "b2.txt");
        nnet::load_weights_from_txt<features_4_weight_t, 504>(w6, "w6.txt");
        nnet::load_weights_from_txt<features_4_bias_t, 12>(b6, "b6.txt");
        nnet::load_weights_from_txt<features_8_weight_t, 1140>(w10, "w10.txt");
        nnet::load_weights_from_txt<features_8_bias_t, 19>(b10, "b10.txt");
        nnet::load_weights_from_txt<classifier_2_weight_t, 57>(w15, "w15.txt");
        nnet::load_weights_from_txt<classifier_2_bias_t, 3>(b15, "b15.txt");
        loaded_weights = true;    }
#endif
    // ****************************************
    // NETWORK INSTANTIATION
    // ****************************************

    // hls-fpga-machine-learning insert layers

    hls::stream<layer16_t> layer16_out("layer16_out");
    #pragma HLS STREAM variable=layer16_out depth=1000

    hls::stream<layer18_t> layer18_out("layer18_out");
    #pragma HLS STREAM variable=layer18_out depth=1010

    hls::stream<features_0_result_t> layer2_out("layer2_out");
    #pragma HLS STREAM variable=layer2_out depth=1000

    hls::stream<layer4_t> layer4_out("layer4_out");
    #pragma HLS STREAM variable=layer4_out depth=1000

    hls::stream<layer5_t> layer5_out("layer5_out");
    #pragma HLS STREAM variable=layer5_out depth=200

    hls::stream<layer19_t> layer19_out("layer19_out");
    #pragma HLS STREAM variable=layer19_out depth=206

    hls::stream<features_4_result_t> layer6_out("layer6_out");
    #pragma HLS STREAM variable=layer6_out depth=200

    hls::stream<layer8_t> layer8_out("layer8_out");
    #pragma HLS STREAM variable=layer8_out depth=200

    hls::stream<layer9_t> layer9_out("layer9_out");
    #pragma HLS STREAM variable=layer9_out depth=40

    hls::stream<layer20_t> layer20_out("layer20_out");
    #pragma HLS STREAM variable=layer20_out depth=44

    hls::stream<features_8_result_t> layer10_out("layer10_out");
    #pragma HLS STREAM variable=layer10_out depth=40

    hls::stream<layer12_t> layer12_out("layer12_out");
    #pragma HLS STREAM variable=layer12_out depth=40

    hls::stream<layer13_t> layer13_out("layer13_out");
    #pragma HLS STREAM variable=layer13_out depth=1

    hls::stream<layer17_t> layer17_out("layer17_out");
    #pragma HLS STREAM variable=layer17_out depth=19

    auto& layer14_out = layer17_out;
    nnet::transpose<input_t, layer16_t, config16>(x, layer16_out); // transpose_input_for_x

    nnet::zeropad1d_cl<layer16_t, layer18_t, config18>(layer16_out, layer18_out); // zp1d_features_0

    nnet::conv_1d_cl<layer18_t, features_0_result_t, config2>(layer18_out, layer2_out, w2, b2); // features_0

    nnet::relu<features_0_result_t, layer4_t, relu_config4>(layer2_out, layer4_out); // features_2

    nnet::pooling1d_cl<layer4_t, layer5_t, config5>(layer4_out, layer5_out); // features_3

    nnet::zeropad1d_cl<layer5_t, layer19_t, config19>(layer5_out, layer19_out); // zp1d_features_4

    nnet::conv_1d_cl<layer19_t, features_4_result_t, config6>(layer19_out, layer6_out, w6, b6); // features_4

    nnet::relu<features_4_result_t, layer8_t, relu_config8>(layer6_out, layer8_out); // features_6

    nnet::pooling1d_cl<layer8_t, layer9_t, config9>(layer8_out, layer9_out); // features_7

    nnet::zeropad1d_cl<layer9_t, layer20_t, config20>(layer9_out, layer20_out); // zp1d_features_8

    nnet::conv_1d_cl<layer20_t, features_8_result_t, config10>(layer20_out, layer10_out, w10, b10); // features_8

    nnet::relu<features_8_result_t, layer12_t, relu_config12>(layer10_out, layer12_out); // features_10

    nnet::pooling1d_cl<layer12_t, layer13_t, config13>(layer12_out, layer13_out); // features_11

    nnet::transpose<layer13_t, layer17_t, config17>(layer13_out, layer17_out); // transpose_input_for_classifier_0

    nnet::dense<layer17_t, result_t, config15>(layer14_out, layer15_out, w15, b15); // classifier_2

}

