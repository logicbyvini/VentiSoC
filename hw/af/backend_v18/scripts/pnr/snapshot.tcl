# =============================================================================
# snapshot.tcl - layout screenshots of the final block for the documentation
#   headless: xvfb-run -a -s "-screen 0 1600x1600x24" fc_shell -f snapshot.tcl
# =============================================================================
source [file dirname [info script]]/../common/setup.tcl
set IMG_DIR $BE_ROOT/doc/img
file mkdir $IMG_DIR

open_lib -read $FC_LIB
open_block -read ${DESIGN}/finish
link_block

gui_start
set w [gui_get_current_window -types Layout -mru]
if {$w eq ""} { set w [gui_create_window -type LayoutWindow] }
catch {gui_zoom -window $w -full}
gui_write_window_image -window $w -file $IMG_DIR/layout_full.png -format png
puts "SNAPSHOT layout_full.png"

# Placement view: hide the routing layers, keep cells and the PG ring/mesh.
if {![catch {gui_set_layout_layer_visibility -window $w -layers [get_layers {metal2 metal3 metal4 metal5 metal6 via*}] -visible false}]} {
  gui_write_window_image -window $w -file $IMG_DIR/layout_place.png -format png
  puts "SNAPSHOT layout_place.png"
}
gui_stop
exit
