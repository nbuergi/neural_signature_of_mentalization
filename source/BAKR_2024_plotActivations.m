clear all
%close all
% Load necessary toolbox (SPM or other that handles NIfTI files)
addpath('~/spm12'); % Adjust to your path

%%
% Define the directories and file patterns
lowAct = dir('~/Dropbox/CHASE_high_vs_los_BU/subj_*_bin_1_mean.nii');
highAct = dir('~/Dropbox/CHASE_high_vs_los_BU/subj_*_bin_5_mean.nii');

% Process Low Activity files
lowSum = 0;  % Initialize sum
numLow = length(lowAct);  % Number of files

for i = 1:numLow
    V = spm_vol(fullfile(lowAct(i).folder, lowAct(i).name)); % Load header
    img = spm_read_vols(V); % Read data
    if i == 1
        lowSum = img;
    else
        lowSum = lowSum + img;
    end
end

lowAvg = lowSum / numLow; % Compute the average

% Save the low activity average NIfTI file
V.fname = fullfile('~/Dropbox/CHASE_high_vs_los_BU/', 'lowAct_avg.nii');
%spm_write_vol(V, lowAvg);

% Process High Activity files
highSum = 0;  % Initialize sum
numHigh = length(highAct);  % Number of files

for i = 1:numHigh
    V = spm_vol(fullfile(highAct(i).folder, highAct(i).name)); % Load header
    img = spm_read_vols(V); % Read data
    if i == 1
        highSum = img;
    else
        highSum = highSum + img;
    end
end

highAvg = highSum / numHigh; % Compute the average

% Save the high activity average NIfTI file
V.fname = fullfile('~/Dropbox/CHASE_high_vs_los_BU/', 'highAct_avg.nii');
%spm_write_vol(V, highAvg);

disp('Averaged NIfTI files have been saved.');


%%

% Required: SPM (Statistical Parametric Mapping) toolbox
% Change these paths as needed
beta_file = 'fingerprint.nii';
masks_folder = 'masks';

% Load the beta map
beta_vol = spm_vol(beta_file);
beta_data = spm_read_vols(beta_vol);

beta_data = highAvg.*beta_data - lowAvg.*beta_data;
niftiwrite(beta_data,'DiffActMask.nii')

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
ylabel('Fingerprint weight (w) of each voxel');
%title('Beta Values across ROIs');
xticks(1:length(roi_data));
xticklabels(roi_names);
xtickangle(45);

hold off;
fontsize(32,"points")
