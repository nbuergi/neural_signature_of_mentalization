import gl
import os

# Set working directory
os.chdir("//kfs/nbuergi/Windows Folders/My Documents/GitHub/neural_fingerprint_of_mentalization/")

# Load background
gl.loadimage('spm152')
gl.backcolor(255,255,255)

# ==================== SV ==================== #

# Overlay 1: Discovery activations
gl.overlayload('results/pmods_whole_run/2L_ttest_np/socialbrain/con-3_SV_ch_all/SV_ch_all_01_POS.nii')
gl.colorname(1, "1red")
gl.opacity(1,30)

# Overlay 2: Discovery deactivations
gl.overlayload('results/pmods_whole_run/2L_ttest_np/socialbrain/con-3_SV_ch_all/SV_ch_all_01_NEG.nii')
gl.colorname(2, "3blue")
gl.opacity(2,30)

# Overlay 3: Replication activations
gl.overlayload('results/replication/pmods_whole_run/2L_ttest_np/previous_clusters/con-3_SV_ch_all/SV_ch_all_01_POS.nii')
gl.colorname(3, "6warm")
gl.minmax(3, 0, 6)

# Overlay 4: Replication deactivations
gl.overlayload('results/replication/pmods_whole_run/2L_ttest_np/previous_clusters/con-3_SV_ch_all/SV_ch_all_01_NEG.nii')
gl.colorname(4, "7cool")
gl.minmax(4, 0, 4.5)

# Set view and slices
gl.view(3)

# Set view and slices
gl.orthoviewmm(-5, 100, 100)
gl.savebmp('figures/FIG_5A_SV_X_-5.png')

# ==================== APE ==================== #

gl.overlaycloseall()

# Overlay 1: Discovery activations
gl.overlayload('results/pmods_whole_run/2L_ttest_np/socialbrain/con-5_APE_fb_all/APE_fb_all_01_POS.nii')
gl.colorname(1, "1red")
gl.opacity(1,30)

# Overlay 2: Discovery deactivations
gl.overlayload('results/pmods_whole_run/2L_ttest_np/socialbrain/con-5_APE_fb_all/APE_fb_all_01_NEG.nii')
gl.colorname(2, "3blue")
gl.opacity(2,30)

# Overlay 3: Replication activations
gl.overlayload('results/replication/pmods_whole_run/2L_ttest_np/previous_clusters/con-5_APE_fb_all/APE_fb_all_01_POS.nii')
gl.colorname(3, "6warm")
gl.minmax(3, 0, 6)

# Set view and slices
gl.view(3)

gl.orthoviewmm(100, 100, 44)
gl.savebmp('figures/FIG_5B_APE_Z_44.png')

gl.orthoviewmm(54, 100, 100)
gl.savebmp('figures/FIG_5B_APE_X_59.png')

# ==================== BU ==================== #

gl.overlaycloseall()

# Overlay 1: Discovery activations
gl.overlayload('results/pmods_whole_run/2L_ttest_np/socialbrain/con-4_subj_KL_div_fb_all/subj_KL_div_fb_all_01_POS.nii')
gl.colorname(1, "1red")
gl.opacity(1,30)

# Overlay 2: Discovery deactivations
gl.overlayload('results/pmods_whole_run/2L_ttest_np/socialbrain/con-4_subj_KL_div_fb_all/subj_KL_div_fb_all_01_NEG.nii')
gl.colorname(2, "3blue")
gl.opacity(2,30)

# Overlay 3: Replication activations
gl.overlayload('results/replication/pmods_whole_run/2L_ttest_np/previous_clusters/con-4_subj_KL_div_fb_all/subj_KL_div_fb_all_01_POS.nii')
gl.colorname(3, "6warm")
gl.minmax(3, 0, 6)

# Set view and slices
gl.view(3)

gl.orthoviewmm(100, 100, -5)
gl.savebmp('figures/FIG_5C_BU_Z_-5.png')

gl.orthoviewmm(100, 100, 22)
gl.savebmp('figures/FIG_5C_BU_Z_22.png')

gl.orthoviewmm(54, 100, 100)
gl.savebmp('figures/FIG_5C_BU_X_54.png')
