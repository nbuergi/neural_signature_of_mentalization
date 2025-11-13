import gl
import os

# Set working directory
os.chdir("//kfs/nbuergi/Windows Folders/My Documents/GitHub/neural_fingerprint_of_mentalization/")

# Load background
gl.loadimage('spm152')
gl.backcolor(255,255,255)

# ==================== SV ==================== #

# Overlay 1: ROI mask 
gl.overlayload('masks/gm_social.nii')
gl.colorname(1, "3blue")
gl.opacity(1,30)

# Overlay 2: Activations
gl.overlayload('results/pmods_whole_run/2L_ttest_np/socialbrain/con-3_SV_ch_all/SV_ch_all_01_POS.nii')
gl.colorname(2, "4hot")
gl.minmax(2, 0, 6)

# Overlay 3: Deactivations
gl.overlayload('results/pmods_whole_run/2L_ttest_np/socialbrain/con-3_SV_ch_all/SV_ch_all_01_NEG.nii')
gl.colorname(3, "7cool")
gl.minmax(3, 0, 6)

# Set view and slices
gl.view(3)

# Set view and slices
gl.orthoviewmm(5, 100, 100)
gl.savebmp('figures/FIG_3A_SV_X_5.png')

gl.orthoviewmm(100, 100, 29)
gl.savebmp('figures/FIG_3A_SV_Z_29.png')

gl.orthoviewmm(-43, 100, 100)
gl.savebmp('figures/FIG_3A_SV_X-43.png')

# ==================== APE ==================== #

gl.overlaycloseall()

# Overlay 1: ROI mask 
gl.overlayload('masks/gm_social.nii')
gl.colorname(1, "3blue")
gl.opacity(1,30)

# Overlay 2: Activations
gl.overlayload('results/pmods_whole_run/2L_ttest_np/socialbrain/con-5_APE_fb_all/APE_fb_all_01_POS.nii')
gl.colorname(2, "4hot")
gl.minmax(2, 0, 6)

# Overlay 3: Deactivations
gl.overlayload('results/pmods_whole_run/2L_ttest_np/socialbrain/con-5_APE_fb_all/APE_fb_all_01_NEG.nii')
gl.colorname(3, "7cool")
gl.minmax(3, 0, 6)

# Set view and slices
gl.view(3)

gl.orthoviewmm(-6, 100, 100)
gl.savebmp('figures/FIG_3B_APE_X_-6.png')

gl.orthoviewmm(100, 100, 27)
gl.savebmp('figures/FIG_3B_APE_Z_27.png')

gl.orthoviewmm(50, 100, 100)
gl.savebmp('figures/FIG_3B_APE_X_50.png')

# ==================== BU ==================== #

gl.overlaycloseall()

# Overlay 1: ROI mask 
gl.overlayload('masks/gm_social.nii')
gl.colorname(1, "3blue")
gl.opacity(1,30)

# Overlay 2: Activations
gl.overlayload('results/pmods_whole_run/2L_ttest_np/socialbrain/con-4_subj_KL_div_fb_all/subj_KL_div_fb_all_01_POS.nii')
gl.colorname(2, "4hot")
gl.minmax(2, 0, 6)

# Overlay 3: Deactivations
gl.overlayload('results/pmods_whole_run/2L_ttest_np/socialbrain/con-4_subj_KL_div_fb_all/subj_KL_div_fb_all_01_NEG.nii')
gl.colorname(3, "7cool")
gl.minmax(3, 0, 6)

# Set view and slices
gl.view(3)

gl.orthoviewmm(100, 100, -5)
gl.savebmp('figures/FIG_3C_BU_Z_-5.png')

gl.orthoviewmm(100, 100, 22)
gl.savebmp('figures/FIG_3C_BU_Z_22.png')

gl.orthoviewmm(54, 100, 100)
gl.savebmp('figures/FIG_3C_BU_X_54.png')
