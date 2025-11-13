import gl
import os

# Set working directory
os.chdir("//kfs/nbuergi/Windows Folders/My Documents/GitHub/neural_fingerprint_of_mentalization/")

# Load background
gl.loadimage('spm152')
gl.backcolor(255,255,255)

# Overlay 1: Univariate voxels
gl.overlayload('results/BU_voxels_univariate.nii')
gl.colorname(1, "6bluegrn")

# Overlay 2: Multivariate voxels
gl.overlayload('results/BU_voxels_multivariate.nii')
gl.colorname(2, "1red")

# Set view and slices
gl.view(3)

gl.orthoviewmm(100, 100, -8)
gl.savebmp('figures/FIG_4E_Overlap_Z_-8.png')

gl.orthoviewmm(100, 100, 30)
gl.savebmp('figures/FIG_4E_Overlap_Z_30.png')
