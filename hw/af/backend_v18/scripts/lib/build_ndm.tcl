# =============================================================================
# build_ndm.tcl - Library Manager (icc2_lm_shell)
# Builds the NDM reference library of the Nangate45 Open Cell Library from
#   - Synopsys technology file (.tf)            : layers, vias, rules, site
#   - Compiled Liberty (.db), typical corner     : timing / power / function
#   - Cell abstract LEF (macro.mod.lef)           : pins, blockages, sizes
# No Library Compiler is installed, so the .lib cannot be compiled locally;
# the pre-compiled .db of the enablement is used (backend issue BE-02).
# =============================================================================
source [file dirname [info script]]/../common/setup.tcl

file delete -force $NDM_DIR
file mkdir $NDM_DIR
cd $NDM_DIR

create_workspace -flow normal -technology $TECH_TF NangateOpenCellLibrary

read_db $CELL_DB

# LEF site FreePDK45_38x28_10R_NP_162NW_34O and technology-file tile "unit"
# describe the same 0.19 x 1.40 um site (BE-04): map the LEF name onto the tf.
read_lef -convert_sites [list [list $LEF_SITE $TF_SITE]] $CELL_LEF

check_workspace
commit_workspace -force -output $CELL_NDM

report_app_options -non_default
exit
