clear all
%close all
% Load necessary toolbox (SPM or other that handles NIfTI files)
addpath('~/spm12'); % Adjust to your path

% Required: SPM (Statistical Parametric Mapping) toolbox
% Change these paths as needed
beta_file = 'fingerprint.nii';
masks_folder = 'masks';

% Load the beta map
beta_vol = spm_vol(beta_file);
beta_data = spm_read_vols(beta_vol);

%%
% Define the directories and file patterns
%lowAct = dir('~/Dropbox/CHASE_high_vs_los_BU/subj_*_bin_1_mean.nii');
%highAct = dir('~/Dropbox/CHASE_high_vs_los_BU/subj_*_bin_5_mean.nii');

% Get all files for bins 1 to 5
allFiles = dir('~/Dropbox/CHASE_high_vs_los_BU/subj_*_bin_*_mean.nii');

% Extract unique subject IDs
subjectIDs = unique(extractBefore({allFiles.name}, '_bin_'));

% Define bins
bins = 1:5;  % Bins go from 1 to 5
numBins = length(bins);
numSubjects = length(subjectIDs);

% Loop through each subject
for s = 1:numSubjects
    subjID = subjectIDs{s};
    
    % Initialize storage for voxel data
    binData = [];
    
    % Load NIfTI volumes for bins 1 to 5
    for b = bins
        % Find matching file
        fileIdx = find(contains({allFiles.name}, sprintf('%s_bin_%d', subjID, b)));
        if isempty(fileIdx)
            error('Missing file for subject %s at bin %d', subjID, b);
        end
        
        % Load NIfTI file
        V = spm_vol(fullfile(allFiles(fileIdx).folder, allFiles(fileIdx).name));
        img = spm_read_vols(V).*beta_data;
        
        % Store volume data
        if b == 1
            binData = zeros([size(img), numBins]);
        end
        binData(:,:,:,b) = img;
    end
    
    % Define the design matrix for linear regression (y = m*x + c)
    X = [bins' ones(numBins,1)]; % [Bin Number, Intercept]
    
    % Reshape voxel data for linear regression
    [dim1, dim2, dim3, ~] = size(binData);
    Y = reshape(binData, [], numBins)'; % Reshape to (numBins x numVoxels)
    
    % Solve linear regression: beta = (X'X)^-1 X'Y
    beta = (X' * X) \ (X' * Y); % beta(1,:) = slope, beta(2,:) = intercept
    
    % Extract slope and reshape to original image dimensions
    slopeImg = reshape(beta(1,:), dim1, dim2, dim3);
    %info = niftiinfo(fullfile(allFiles(fileIdx).folder, allFiles(fileIdx).name));
    
    % Save the slope image as a new NIfTI file
    V.fname = fullfile(sprintf('%s_slope.nii', subjID));
    spm_write_vol(V, slopeImg);
    %niftiwrite( slopeImg,V.fname);
end

disp('Slope calculation completed and saved.');

%%

% Get all slope NIfTI files
slopeFiles = dir('subj_*_slope.nii');

numSubjects = length(slopeFiles);
if numSubjects == 0
    error('No slope files found.');
end

% Initialize sum for mean calculation
sumSlope = 0;

% Loop through all slope files
for i = 1:numSubjects
    V = spm_vol(fullfile(slopeFiles(i).folder, slopeFiles(i).name)); % Load header
    img = spm_read_vols(V); % Read image data
    
    if i == 1
        sumSlope = img; % Initialize with first subject's data
    else
        sumSlope = sumSlope + img; % Accumulate
    end
end

% Compute the mean slope
meanSlope = sumSlope / numSubjects;

% Save the mean slope image as a new NIfTI file
V.fname = fullfile('mean_slope.nii');
spm_write_vol(V, meanSlope);

disp('Mean slope image saved successfully.');


%%

beta_data = meanSlope;
%niftiwrite(beta_data,'DiffActMask.nii')

%%
% Get list of ROI masks
mask_files = dir(fullfile(masks_folder, '*.nii'));

% Initialize storage for ROI data
roi_data = {};
roi_names = {};

% Loop through each ROI mask
for i = 1:length(mask_files)
    % Load ROI mask
    mask_file = fullfile(masks_folder, mask_files(i).name);
    mask_vol = spm_vol(mask_file);
    mask_data = spm_read_vols(mask_vol);
    
    % Extract beta values within the ROI
    roi_beta_values = beta_data(mask_data > 0);
    
    % Sort beta values by magnitude
    roi_beta_values_sorted = sort(roi_beta_values, 'descend');
    
    % Store ROI data and name
    roi_data{end + 1} = roi_beta_values_sorted;
    [~, roi_name, ~] = fileparts(mask_files(i).name);
    roi_name = strsplit(roi_name,'_');
    if length(roi_name)>1
        roi_names{end + 1} = [roi_name{1} ' (' lower(roi_name{2}) ')'];  % Store the name of the ROI
    else
        roi_names{end + 1} = roi_name{1};  % Store the name of the ROI

    end
    
    
end

% Plotting
figure;
set(gcf,'Color','w')
hold on;

% Loop through each ROI for plotting
for i = 1:length(roi_data)
    % Generate x values as indices for this ROI
    x = i * ones(size(roi_data{i}));
    
    % Use swarmchart to plot each ROI's sorted beta values
    S = swarmchart(x, roi_data{i}, 'filled', 'SizeData', 100,XJitterWidth = .5); % Adjust size as needed

    
end

%violinplot(roi_data, coloredge='w');

% Set plot labels and formatting
%xlabel('ROI Index (Grouped by ROI)');
ylabel('Fingerprint contribution of each voxel');
%title('Beta Values across ROIs');
xticks(1:length(roi_data));
xticklabels(roi_names);
xtickangle(45);

hold off;
fontsize(32,"points")
%%

% create thresholded map

% Define input files

slopeFiles = dir('subj_*_slope.nii');
numSubjects = length(slopeFiles);

if numSubjects == 0
    error('No slope files found in the directory: %s', dataDir);
end

% Initialize array for voxel values
V = spm_vol(fullfile(slopeFiles(1).folder, slopeFiles(1).name)); % Load first file header
dim = V.dim; % Get volume dimensions
allData = zeros([dim, numSubjects]); % Store all subject maps

% Load data from all subjects
for i = 1:numSubjects
    V = spm_vol(fullfile(slopeFiles(i).folder, slopeFiles(i).name)); % Load header
    allData(:,:,:,i) = spm_read_vols(V); % Read volume data
end

% Compute voxel-wise mean
meanSlope = mean(allData, 4); % Compute mean across subjects

% Perform voxel-wise one-sample t-test
tVals = zeros(dim); % Initialize t-map
pVals = ones(dim); % Initialize p-value map

for x = 1:dim(1)
    for y = 1:dim(2)
        for z = 1:dim(3)
            voxelData = squeeze(allData(x, y, z, :)); % Get voxel values across subjects
            [~, p, ~, stats] = ttest(voxelData, 0); % One-sample t-test
            tVals(x, y, z) = stats.tstat; % Store t-value
            pVals(x, y, z) = p; % Store p-value
        end
    end
end

% Apply threshold (p < 0.005, uncorrected)
z_vals = norminv(1 - (pVals / 2));
% Restore the original sign of the t-values to the z-values
z_vals = sign(tVals) .* z_vals;
thresholdedMean = z_vals;
thresholdedMean(pVals >= 0.001) = 0; % Set non-significant voxels to 0

PosThreshMean = (thresholdedMean > 0).*thresholdedMean;
NegThreshMean = (thresholdedMean < 0).*thresholdedMean;

% Save the mean slope map
%V.fname = fullfile('mean_slopeOUT.nii');
%spm_write_vol(V, meanSlope);

% Save the thresholded mean slope map
V.fname = fullfile('PosThreshMean_p001.nii');
spm_write_vol(V, PosThreshMean);

V.fname = fullfile('NegThreshMean_p001.nii');
spm_write_vol(V, NegThreshMean);

V.fname = fullfile('thresholded_mean_slope_p001.nii');
spm_write_vol(V, thresholdedMean);

disp('Mean and thresholded slope maps saved successfully.');


%%

% Assume thresholdedMean is already in your workspace.
%figure;
%--- Example MATLAB Code using imshow ---
%--- Example MATLAB Code to Display 0-valued Cells as Black ---
close all

% (1) Process your data (make sure tVals and pVals exist in your workspace)
% Here, you set values in meanSlope to zero where pVals >= 0.001.
% (Adjust this step as needed for your application.)
meanSlope(pVals >= 0.001) = 0; 

% Extract a slice from your 3D t-statistic volume.
Slice = squeeze(meanSlope(:,28,:));

% Determine display range.
minVal = min(Slice(:));
maxVal = max(Slice(:));

% (2) Display the slice using imshow.
figure;
imshow(Slice, [minVal maxVal]);
colormap(jet);   % Use the jet colormap
hColorbar = colorbar;
% Set custom tick labels: [min, 0, max]
ticks = [minVal, 0, maxVal];
set(hColorbar, 'Ticks', ticks, ...
    'TickLabels', arrayfun(@(x) sprintf('z = %.0f', x), ticks, 'UniformOutput', false));
hColorbar.FontSize = 22;
set(gcf, 'Color', 'white')
title('Activation Brain Image');

% (3) Overlay a black mask on all pixels with a value of 0.
hold on;
% Create a logical mask where the slice equals 0.
maskZero = (Slice == 0);
% Create an RGB image of the same size (all zeros = black).
blackOverlay = zeros([size(Slice), 3]);
% Overlay the black image only on 0-valued pixels using AlphaData.
hOverlay = imshow(blackOverlay);
set(hOverlay, 'AlphaData', double(maskZero));  % 1 where value is 0, 0 elsewhere
hold off;

%%

close all

% (1) Process your data (ensure tVals, pVals, and meanSlope exist)
% For example, setting meanSlope to zero where pVals >= 0.001.
thresholdedMean(pVals >= 0.001) = 0; 
%thresholdedMean(isnan(thresholdedMean)) = 0; 

% Extract a slice from your 3D volume.
Slice = squeeze(thresholdedMean(:,27,:));  % for TPJ: y=27

% Determine display range.
minVal = -6;%min(Slice(:));
maxVal = 6;%max(Slice(:));

% (2) Display the image using imagesc (which maps data to colormap indices).
figure;
imagesc(Slice);
axis image;             % keep aspect ratio
set(gca, 'YDir', 'normal');  % adjust y-axis so that it increases upward

% (3) Build a custom colormap.
nLevels = 256;   % total number of colors in the colormap

if minVal < 0 && maxVal > 0
    % Determine the number of levels for negatives and positives.
    % The negative range spans from minVal to 0, and the positive from 0 to maxVal.
    nNeg = max(1, round(nLevels * (-minVal) / (maxVal - minVal)));
    nPos = nLevels - nNeg;
    % Build the combined colormap: negatives use 'cool', positives use 'hot'
    cmap = [cool(nNeg); hot(nPos)];
elseif maxVal <= 0
    % All values are non-positive: use the cool colormap.
    cmap = cool(nLevels);
elseif minVal >= 0
    % All values are non-negative: use the hot colormap.
    cmap = hot(nLevels);
end

% Apply the custom colormap and set color axis limits.
colormap(cmap);
caxis([minVal maxVal]);

% (4) Add a colorbar with custom ticks.
hColorbar = colorbar;
if minVal < 0 && maxVal > 0
    ticks = [minVal, 0,  maxVal];
else
    ticks = linspace(minVal, maxVal, 5);
end
set(hColorbar, 'Ticks', ticks, ...
    'TickLabels', arrayfun(@(x) sprintf('z = %.0f', x), ticks, 'UniformOutput', false));
hColorbar.FontSize = 22;
set(gcf, 'Color', 'white')

% (5) Add a title.
title('Activation Brain Image');
