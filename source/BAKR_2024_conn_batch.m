clear all
%%

delete_Subs = 7;
master_folder = '/Volumes/T7/2022-StressStrategic/';

load("/Volumes/T7/2022-StressStrategic/CODE/fMRIDatFit.mat");

filename = '/Volumes/T7/2022-StressStrategic/conn_analysis_BU_and_gamma.mat';

subs = unique(fMRIDat.subjID_original);
subs(subs==delete_Subs) = [];

%%

folder_path = dir(fullfile(master_folder,'pre_processed','sub-00*'));
folder_path = folder_path([folder_path.isdir]');
folder_path = folder_path(subs);

NUMSUBS = numel(folder_path);
NUMRUNS = 6;
RT = 2.2382;

STRUCTURAL_FILE = cell(NUMSUBS,1);
FUNCTIONAL_FILE = cell(NUMRUNS,NUMSUBS);

for i = 1:NUMSUBS
     tempStructural = dir(fullfile(folder_path(i).folder,folder_path(i).name,'ses-00001','anat','sub-*_rec-1_desc-preproc_T1w.nii.gz'));
     STRUCTURAL_FILE{i,1} = fullfile(tempStructural.folder,tempStructural.name);

     tempFunctional = dir(fullfile(folder_path(i).folder,folder_path(i).name,'ses-00001','func','s6.*_space-MNI152NLin2009cAsym_desc-preproc_bold.nii'));
     run_numbers = zeros(NUMRUNS,1);
     for j = 1:NUMRUNS
         run_number = regexp(tempFunctional(j).name,'.*_run-(\d+).*','tokens');
         run_numbers(j) = str2double(run_number{1}{1});
     end
     order_array = zeros(NUMRUNS,1);
     for a = 1:NUMRUNS
         order_array(a) = find(run_numbers == a);
     end
    tempFunctional = tempFunctional(order_array);
     for j = 1:NUMRUNS
     FUNCTIONAL_FILE{j,i} = fullfile(tempFunctional(j).folder,tempFunctional(j).name);
     end
end

BU_files = cell(NUMSUBS,NUMRUNS);
for i = 1:NUMSUBS
    for j = 1:NUMRUNS
        load(fullfile(folder_path(i).folder,folder_path(i).name,'ses-00001','beh','behav_dat.mat'));
        BU = behav(j).subj_KL_div;
        convolution = onsets2fmridesign(BU(:,1:2),RT,138*RT,spm_hrf(1),'parametric_singleregressor',{[BU(:,3)]});
        BU = convolution(:,1);
        BU_files{i,j} = fullfile(master_folder,'BU_for_Conn',sprintf('BU_%i_%i.mat',i,j));
        save(BU_files{i,j},'BU');
    end
end

gammas = zeros(NUMSUBS,1);
for i = 1:NUMSUBS
    gammas(i) = unique(fMRIDat(fMRIDat.subjID_original == subs(i),:).gamma);
end

%%
clear batch;
batch.filename = fullfile(filename);

batch.Setup.isnew=1;
batch.Setup.nsubjects=NUMSUBS;
batch.Setup.nsessions = repmat(NUMRUNS,1,NUMSUBS);
batch.Setup.RT=repmat(RT,1,NUMSUBS);                                       
batch.Setup.functionals=repmat({{}},[NUMSUBS,1]);   
for nsub=1:NUMSUBS,for nrun=1:NUMRUNS,batch.Setup.functionals{nsub}{nrun}{1}=FUNCTIONAL_FILE{nrun,nsub}; end; end
batch.Setup.structurals=STRUCTURAL_FILE;


batch.Setup.conditions.names=[{'rest'}, arrayfun(@(n)sprintf('Session%d',n),1:1,'uni',0)];

for nsub=1:NUMSUBS
    for nses=1:NUMRUNS
        batch.Setup.conditions.names{1} = 'rest';
        batch.Setup.conditions.onsets{1}{nsub}{nses}=0; 
        batch.Setup.conditions.durations{1}{nsub}{nses}=inf;        
    end
end 

for nsub=1:NUMSUBS
    for nses=1:NUMRUNS
        load(fullfile(folder_path(nsub).folder,folder_path(nsub).name,'ses-00001','beh','behav_dat.mat'));
        batch.Setup.conditions.names{2} = 'Feedback';
        if ~isempty(behav)
            batch.Setup.conditions.onsets{2}{nsub}{nses} = behav(nses).Onset_Feedback(:,1); 
            batch.Setup.conditions.durations{2}{nsub}{nses} = behav(nses).Onset_Feedback(:,2); 
            
        else
            batch.Setup.conditions.onsets{2}{nsub}{nses} = 0; 
            batch.Setup.conditions.durations{2}{nsub}{nses} = inf;
            

        end
    end
end 

for nsub=1:NUMSUBS
    for nses=1:NUMRUNS
        load(fullfile(folder_path(nsub).folder,folder_path(nsub).name,'ses-00001','beh','behav_dat.mat'));
        batch.Setup.conditions.names{3} = 'Response';
        if ~isempty(behav)
            batch.Setup.conditions.onsets{3}{nsub}{nses} = behav(nses).Onset_Resp(:,1); 
            batch.Setup.conditions.durations{3}{nsub}{nses} = behav(nses).Onset_Resp(:,2);
            
        else
            batch.Setup.conditions.onsets{3}{nsub}{nses} = 0; 
            batch.Setup.conditions.durations{3}{nsub}{nses} = inf;
            
        end
    end
end 

batch.Setup.l1covariates.names{1,1} = 'BU';
for nsub=1:NUMSUBS
    for nses=1:NUMRUNS
        batch.Setup.l1covariates.files{1}{nsub}{nses} = BU_files{nsub,nses};
    end
end

roi_dir = '/Volumes/T7/2022-StressStrategic/ROI_new';
roi_files = dir(fullfile(roi_dir, '*.nii'));  
roi_files = roi_files(length(roi_files)/2 + 1:length(roi_files),:);
roi_file_paths = fullfile(roi_dir, {roi_files.name});
batch.Setup.rois.names = {roi_files.name};       
batch.Setup.rois.files = roi_file_paths;  



batch.Setup.functionals = batch.Setup.functionals';
batch.Setup.structurals = batch.Setup.structurals';


batch.Setup.done=1;
batch.Setup.overwrite='Yes';


%%
conn_batch(batch)

%%
load(filename);

CONN_x.Setup.l2covariates.names{1,1} = 'gamma';
for i = 1:NUMSUBS
    CONN_x.Setup.l2covariates.values{1,i}(1) = {gammas(i)};
end

CONN_x.Setup.rois.unsmoothedvolumes = zeros(size(CONN_x.Setup.rois.unsmoothedvolumes));

%%
save(filename,'CONN_x');