#ifndef PARAMETERS_H_
#define PARAMETERS_H_

#include "ap_fixed.h"
#include "ap_int.h"

#include "nnet_utils/nnet_code_gen.h"
#include "nnet_utils/nnet_helpers.h"
// hls-fpga-machine-learning insert includes
#include "nnet_utils/nnet_activation.h"
#include "nnet_utils/nnet_activation_stream.h"
#include "nnet_utils/nnet_conv1d.h"
#include "nnet_utils/nnet_conv1d_stream.h"
#include "nnet_utils/nnet_dense.h"
#include "nnet_utils/nnet_dense_compressed.h"
#include "nnet_utils/nnet_dense_stream.h"
#include "nnet_utils/nnet_padding.h"
#include "nnet_utils/nnet_padding_stream.h"
#include "nnet_utils/nnet_pooling.h"
#include "nnet_utils/nnet_pooling_stream.h"
#include "nnet_utils/nnet_transpose.h"
#include "nnet_utils/nnet_transpose_stream.h"

// hls-fpga-machine-learning insert weights
#include "weights/w2.h"
#include "weights/b2.h"
#include "weights/w6.h"
#include "weights/b6.h"
#include "weights/w10.h"
#include "weights/b10.h"
#include "weights/w15.h"
#include "weights/b15.h"


// hls-fpga-machine-learning insert layer-config
// transpose_input_for_x
struct config16 {
    static const unsigned dims = 3;
    static const unsigned N = 1000;
    static const unsigned* const from_shape;
    static const unsigned* const to_shape;
    static const unsigned* const perm;
    static const unsigned* const perm_strides;
};

unsigned config16_from_shape[3] = {1, 1, 1000};
unsigned config16_to_shape[3] = {1, 1000, 1};
unsigned config16_perm[3] = {1, 2, 0};
unsigned config16_perm_strides[3] = {1000, 1, 1000};

const unsigned* const config16::from_shape = config16_from_shape;
const unsigned* const config16::to_shape = config16_to_shape;
const unsigned* const config16::perm = config16_perm;
const unsigned* const config16::perm_strides = config16_perm_strides;

// zp1d_features_0
struct config18 : nnet::padding1d_config {
    static const unsigned in_width = 1000;
    static const unsigned n_chan = 1;
    static const unsigned out_width = 1010;
    static const unsigned pad_left = 5;
    static const unsigned pad_right = 5;
};

// features_0
struct config2_mult : nnet::dense_config {
    static const unsigned n_in = 11;
    static const unsigned n_out = 6;
    static const unsigned reuse_factor = 11;
    static const unsigned strategy = nnet::resource;
    static const unsigned n_zeros = 0;
    static const unsigned multiplier_limit = DIV_ROUNDUP(n_in * n_out, reuse_factor) - n_zeros / reuse_factor;
    typedef model_default_t accum_t;
    typedef features_0_bias_t bias_t;
    typedef features_0_weight_t weight_t;
    template<class data_T, class res_T, class CONFIG_T>
    using kernel = nnet::DenseResource_rf_leq_nin<data_T, res_T, CONFIG_T>;
    template<class x_T, class y_T>
    using product = nnet::product::mult<x_T, y_T>;
};

struct config2 : nnet::conv1d_config {
    static const unsigned pad_left = 0;
    static const unsigned pad_right = 0;
    static const unsigned in_width = 1010;
    static const unsigned n_chan = 1;
    static const unsigned filt_width = 11;
    static const unsigned kernel_size = filt_width;
    static const unsigned n_filt = 6;
    static const unsigned stride_width = 1;
    static const unsigned dilation = 1;
    static const unsigned out_width = 1000;
    static const unsigned reuse_factor = 11;
    static const unsigned n_zeros = 0;
    static const unsigned multiplier_limit =
        DIV_ROUNDUP(kernel_size * n_chan * n_filt, reuse_factor) - n_zeros / reuse_factor;
    static const bool store_weights_in_bram = false;
    static const unsigned strategy = nnet::resource;
    static const nnet::conv_implementation implementation = nnet::conv_implementation::linebuffer;
    static const unsigned min_width = 1010;
    static const ap_uint<filt_width> pixels[min_width];
    static const unsigned n_partitions = 1000;
    static const unsigned n_pixels = out_width / n_partitions;
    template<class data_T, class CONFIG_T>
    using fill_buffer = nnet::FillConv1DBuffer<data_T, CONFIG_T>;
    typedef model_default_t accum_t;
    typedef features_0_bias_t bias_t;
    typedef features_0_weight_t weight_t;
    typedef config2_mult mult_config;
    template<unsigned K, unsigned S, unsigned W>
    using scale_index = nnet::scale_index_regular<K, S, W>;
    template<class data_T, class res_T, class CONFIG_T>
    using conv_kernel = nnet::Conv1DResource<data_T, res_T, CONFIG_T>;
};
const ap_uint<config2::filt_width> config2::pixels[] = {0};

// features_2
struct relu_config4 : nnet::activ_config {
    static const unsigned n_in = 6000;
    static const unsigned table_size = 1024;
    static const unsigned io_type = nnet::io_stream;
    static const unsigned reuse_factor = 1;
    typedef features_2_table_t table_t;
};

// features_3
struct config5 : nnet::pooling1d_config {
    static const unsigned n_in = 1000;
    static const unsigned n_out = 200;
    static const unsigned n_filt = 6;
    static const unsigned pool_width = 5;

    static const unsigned filt_width = pool_width;
    static const unsigned n_chan = n_filt;

    static const unsigned pad_left = 0;
    static const unsigned pad_right = 0;
    static const bool count_pad = true;
    static const unsigned stride_width = 5;
    static const nnet::Pool_Op pool_op = nnet::Max;
    static const nnet::conv_implementation implementation = nnet::conv_implementation::linebuffer;
    static const unsigned reuse_factor = 1;
    typedef model_default_t accum_t;
};

// zp1d_features_4
struct config19 : nnet::padding1d_config {
    static const unsigned in_width = 200;
    static const unsigned n_chan = 6;
    static const unsigned out_width = 206;
    static const unsigned pad_left = 3;
    static const unsigned pad_right = 3;
};

// features_4
struct config6_mult : nnet::dense_config {
    static const unsigned n_in = 42;
    static const unsigned n_out = 12;
    static const unsigned reuse_factor = 42;
    static const unsigned strategy = nnet::resource;
    static const unsigned n_zeros = 0;
    static const unsigned multiplier_limit = DIV_ROUNDUP(n_in * n_out, reuse_factor) - n_zeros / reuse_factor;
    typedef model_default_t accum_t;
    typedef features_4_bias_t bias_t;
    typedef features_4_weight_t weight_t;
    template<class data_T, class res_T, class CONFIG_T>
    using kernel = nnet::DenseResource_rf_leq_nin<data_T, res_T, CONFIG_T>;
    template<class x_T, class y_T>
    using product = nnet::product::mult<x_T, y_T>;
};

struct config6 : nnet::conv1d_config {
    static const unsigned pad_left = 0;
    static const unsigned pad_right = 0;
    static const unsigned in_width = 206;
    static const unsigned n_chan = 6;
    static const unsigned filt_width = 7;
    static const unsigned kernel_size = filt_width;
    static const unsigned n_filt = 12;
    static const unsigned stride_width = 1;
    static const unsigned dilation = 1;
    static const unsigned out_width = 200;
    static const unsigned reuse_factor = 42;
    static const unsigned n_zeros = 0;
    static const unsigned multiplier_limit =
        DIV_ROUNDUP(kernel_size * n_chan * n_filt, reuse_factor) - n_zeros / reuse_factor;
    static const bool store_weights_in_bram = false;
    static const unsigned strategy = nnet::resource;
    static const nnet::conv_implementation implementation = nnet::conv_implementation::linebuffer;
    static const unsigned min_width = 206;
    static const ap_uint<filt_width> pixels[min_width];
    static const unsigned n_partitions = 200;
    static const unsigned n_pixels = out_width / n_partitions;
    template<class data_T, class CONFIG_T>
    using fill_buffer = nnet::FillConv1DBuffer<data_T, CONFIG_T>;
    typedef model_default_t accum_t;
    typedef features_4_bias_t bias_t;
    typedef features_4_weight_t weight_t;
    typedef config6_mult mult_config;
    template<unsigned K, unsigned S, unsigned W>
    using scale_index = nnet::scale_index_regular<K, S, W>;
    template<class data_T, class res_T, class CONFIG_T>
    using conv_kernel = nnet::Conv1DResource<data_T, res_T, CONFIG_T>;
};
const ap_uint<config6::filt_width> config6::pixels[] = {0};

// features_6
struct relu_config8 : nnet::activ_config {
    static const unsigned n_in = 2400;
    static const unsigned table_size = 1024;
    static const unsigned io_type = nnet::io_stream;
    static const unsigned reuse_factor = 1;
    typedef features_6_table_t table_t;
};

// features_7
struct config9 : nnet::pooling1d_config {
    static const unsigned n_in = 200;
    static const unsigned n_out = 40;
    static const unsigned n_filt = 12;
    static const unsigned pool_width = 5;

    static const unsigned filt_width = pool_width;
    static const unsigned n_chan = n_filt;

    static const unsigned pad_left = 0;
    static const unsigned pad_right = 0;
    static const bool count_pad = true;
    static const unsigned stride_width = 5;
    static const nnet::Pool_Op pool_op = nnet::Max;
    static const nnet::conv_implementation implementation = nnet::conv_implementation::linebuffer;
    static const unsigned reuse_factor = 1;
    typedef model_default_t accum_t;
};

// zp1d_features_8
struct config20 : nnet::padding1d_config {
    static const unsigned in_width = 40;
    static const unsigned n_chan = 12;
    static const unsigned out_width = 44;
    static const unsigned pad_left = 2;
    static const unsigned pad_right = 2;
};

// features_8
struct config10_mult : nnet::dense_config {
    static const unsigned n_in = 60;
    static const unsigned n_out = 19;
    static const unsigned reuse_factor = 60;
    static const unsigned strategy = nnet::resource;
    static const unsigned n_zeros = 0;
    static const unsigned multiplier_limit = DIV_ROUNDUP(n_in * n_out, reuse_factor) - n_zeros / reuse_factor;
    typedef model_default_t accum_t;
    typedef features_8_bias_t bias_t;
    typedef features_8_weight_t weight_t;
    template<class data_T, class res_T, class CONFIG_T>
    using kernel = nnet::DenseResource_rf_leq_nin<data_T, res_T, CONFIG_T>;
    template<class x_T, class y_T>
    using product = nnet::product::mult<x_T, y_T>;
};

struct config10 : nnet::conv1d_config {
    static const unsigned pad_left = 0;
    static const unsigned pad_right = 0;
    static const unsigned in_width = 44;
    static const unsigned n_chan = 12;
    static const unsigned filt_width = 5;
    static const unsigned kernel_size = filt_width;
    static const unsigned n_filt = 19;
    static const unsigned stride_width = 1;
    static const unsigned dilation = 1;
    static const unsigned out_width = 40;
    static const unsigned reuse_factor = 60;
    static const unsigned n_zeros = 0;
    static const unsigned multiplier_limit =
        DIV_ROUNDUP(kernel_size * n_chan * n_filt, reuse_factor) - n_zeros / reuse_factor;
    static const bool store_weights_in_bram = false;
    static const unsigned strategy = nnet::resource;
    static const nnet::conv_implementation implementation = nnet::conv_implementation::linebuffer;
    static const unsigned min_width = 44;
    static const ap_uint<filt_width> pixels[min_width];
    static const unsigned n_partitions = 40;
    static const unsigned n_pixels = out_width / n_partitions;
    template<class data_T, class CONFIG_T>
    using fill_buffer = nnet::FillConv1DBuffer<data_T, CONFIG_T>;
    typedef model_default_t accum_t;
    typedef features_8_bias_t bias_t;
    typedef features_8_weight_t weight_t;
    typedef config10_mult mult_config;
    template<unsigned K, unsigned S, unsigned W>
    using scale_index = nnet::scale_index_regular<K, S, W>;
    template<class data_T, class res_T, class CONFIG_T>
    using conv_kernel = nnet::Conv1DResource<data_T, res_T, CONFIG_T>;
};
const ap_uint<config10::filt_width> config10::pixels[] = {0};

// features_10
struct relu_config12 : nnet::activ_config {
    static const unsigned n_in = 760;
    static const unsigned table_size = 1024;
    static const unsigned io_type = nnet::io_stream;
    static const unsigned reuse_factor = 1;
    typedef features_10_table_t table_t;
};

// features_11
struct config13 : nnet::pooling1d_config {
    static const unsigned n_in = 40;
    static const unsigned n_out = 1;
    static const unsigned n_filt = 19;
    static const unsigned pool_width = 40;

    static const unsigned filt_width = pool_width;
    static const unsigned n_chan = n_filt;

    static const unsigned pad_left = 0;
    static const unsigned pad_right = 0;
    static const bool count_pad = true;
    static const unsigned stride_width = 40;
    static const nnet::Pool_Op pool_op = nnet::Average;
    static const nnet::conv_implementation implementation = nnet::conv_implementation::linebuffer;
    static const unsigned reuse_factor = 1;
    typedef model_default_t accum_t;
};

// transpose_input_for_classifier_0
struct config17 {
    static const unsigned dims = 2;
    static const unsigned N = 19;
    static const unsigned* const from_shape;
    static const unsigned* const to_shape;
    static const unsigned* const perm;
    static const unsigned* const perm_strides;
};

unsigned config17_from_shape[2] = {1, 19};
unsigned config17_to_shape[2] = {19, 1};
unsigned config17_perm[2] = {1, 0};
unsigned config17_perm_strides[2] = {1, 19};

const unsigned* const config17::from_shape = config17_from_shape;
const unsigned* const config17::to_shape = config17_to_shape;
const unsigned* const config17::perm = config17_perm;
const unsigned* const config17::perm_strides = config17_perm_strides;

// classifier_2
struct config15 : nnet::dense_config {
    static const unsigned n_in = 19;
    static const unsigned n_out = 3;
    static const unsigned io_type = nnet::io_stream;
    static const unsigned strategy = nnet::resource;
    static const unsigned reuse_factor = 57;
    static const unsigned n_zeros = 0;
    static const unsigned n_nonzeros = 57;
    static const unsigned multiplier_limit = DIV_ROUNDUP(n_in * n_out, reuse_factor) - n_zeros / reuse_factor;
    static const bool store_weights_in_bram = false;
    typedef classifier_2_accum_t accum_t;
    typedef classifier_2_bias_t bias_t;
    typedef classifier_2_weight_t weight_t;
    typedef layer15_index index_t;
    template<class data_T, class res_T, class CONFIG_T>
    using kernel = nnet::DenseResource_rf_gt_nin_rem0<data_T, res_T, CONFIG_T>;
    template<class x_T, class y_T>
    using product = nnet::product::mult<x_T, y_T>;
};



#endif
