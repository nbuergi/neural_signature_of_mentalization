%
% Results and figures for: "A neural signature of adaptive mentalization"
% by Buergi, Aydogan, Konovalov, & Ruff (Nature Neuroscience, 2026)
%
% To re-create the files used herein, use run_model_fitting and run_fmri_analysis
%

%% set folder

project_folder = cd;

% code
addpath(fullfile(project_folder,'source'));
addpath(fullfile(project_folder,'source','MERLIN_toolbox'));

%% preparation

% plotting
colors = get_matlab_colors();
level_colors(1,:) = [50,130,150]/255;
level_colors(2,:) = [60,130,100]/255;
level_colors(3,:) = [130,170,80]/255;
level_colors(4,:) = [180,200,60]/255;

set(groot, ...
    'DefaultAxesFontName', 'Arial', ...
    'DefaultTextFontName', 'Arial', ...
    'DefaultAxesFontSize', 7, ...
    'DefaultTextFontSize', 7, ...
    'DefaultLineLineWidth', 0.5, ...
    'DefaultAxesLineWidth', 0.5, ...
    'DefaultAxesXColor',      [0 0 0], ...
    'DefaultAxesYColor',      [0 0 0], ...
    'DefaultTextColor',       [0 0 0], ...
    'DefaultLegendTextColor', [0 0 0], ...
    'DefaultColorbarColor',   [0 0 0], ...     % text color in colorbars
    'DefaultTextInterpreter', 'none');

% data
results_folder = fullfile(project_folder,'results');
load(fullfile(results_folder,'fits_CHASE_table.mat'),'data'); % in table format
all_fits = data;

%% -------------------------------------------------------------------------- %
%                    Fig 2: Behavioral findings
% -------------------------------------------------------------------------- %%

fig = figure('Name','Behavioral and model-based evidence for adaptive mentalization.',...
             'Units', 'centimeters', ...
             'Position', [5 5 18 13.5], ...
             'PaperUnits', 'centimeters', ...
             'PaperPosition', [0 0 18 13.5], ...
             'Color', 'w');

%% 2a) perception of opponents

load(fullfile(project_folder,'data','ratings.mat'));

w = 0.2;
new_c = colors;
new_c(2,:) = w*colors(2,:) + (1-w)*colors(3,:);
new_c(3,:) = w*colors(2,:) + (1-w)*colors(3,:);

subplot(3,19,1:5); hold on;

for i_group = 1:3
    curr_data = data.rating_per_opp(data.group == i_group,:);
    mn_sinaplot(curr_data(:),0.5:0.1:5.5,i_group,new_c(i_group,:),8,1.25,[],[],0.25);
end
xlim([0.25,3.75]); ylim([0.5,5.5]);
xticks(1:3); yticks(1:5);
xticklabels({"Human","Bot","Bot"});
yticklabels({"Clearly  \newlinehuman  ","...      ","...      ","...      ","   Clearly\newlinea machine"});
set(gca,TickLabelInterpreter = 'tex')
title('Perception of opponents');
xlabel('Behavioral session');

text(-0.2,1.1,'a','Units','normalized','Fontsize',14,'FontWeight','bold');

[~,p,ksstat] = kstest2(data.rating_overall(data.group == 1),data.rating_overall(data.group ~= 1))

x1 = data.rating_per_opp(data.group == 1,:);
x2 = data.rating_per_opp(data.group ~= 1,:);
[~,p,ksstat] = kstest2(x1(:),x2(:))

% exportgraphics(gcf,'figures/1A_Perception_of_opponents.pdf', 'ContentType', 'vector');

%% 2b) model comparison
            
load(fullfile(results_folder,'model_comparison.mat'));

subplot(3,19,8:12);

[~,stats] = mn_compare(fits,'group','dataset','use_current_fig');
title('Model comparison');
xlabel('Protected exceedance prob.');
l = legend;
set(legend,'FontSize',4,'ItemTokenSize',[15,3],'Location','southeast');

yticklabels({'Fict','EWA','RL','ToMk','EWA-S','CHASE'});
text(-0.2,1.1,'b','Units','normalized','Fontsize',14,'FontWeight','bold');

% exportgraphics(gca,'model_comparison.png','Resolution',300);

pxp_dataset = arrayfun(@(dataset) dataset.rand.AIC.pxp(1),stats)

% per opponent type
[~,stats] = mn_compare(fits,'group','opp_type','flag_plot',0);
pxp_opp_type = arrayfun(@(dataset) dataset.rand.AIC.pxp(1),stats)

% exportgraphics(gcf,'figures/1B_Model_comparison.pdf', 'ContentType', 'vector');

%% 2c) model recovery

subplot(3,19,15:19);

load(fullfile(project_folder,'results','model_recovery.mat'),'sim_fits');
counts = BAKR_2024_model_recovery_plot(sim_fits,[1,6,3,5,2,4]);

% shorten labels
a = gca;
a.YTickLabel{3} = 'EWA-S';
a.YTickLabel{4} = 'Fict';
a.YTickLabel{5} = 'RL';
a.YTickLabel{6} = 'EWA';

y = yticklabels;
for i_y = 1:numel(y)
    y{i_y} = sprintf('%s (%i)',y{i_y},i_y);
end
yticklabels(y);
xticklabels({'(1)','(2)','(3)','(4)','(5)','(6)'});
xtickangle(0);
ylabel("");
xlabel("Fitted model")
title("Model recovery",'Units','Normalized','Position',[0.5,1.13]);

text(-0.4,1.23,'c','Units','Normalized','Fontsize',14,'FontWeight','bold');

% misattributions
mean(counts(1,2:end))
mean(counts(2:end,1))

% exportgraphics(gcf,'figures/1C_Model_recovery.pdf', 'ContentType', 'vector');

%% 2d) posterior predictive check

% subplot(3,19,20); hold on;
% text(-0.2,1.18,'d','Units','normalized','Fontsize',14,'FontWeight','bold');

BAKR_2024_posterior_predictive_check(project_folder,'main',{3,19,20:31});
l = legend;
set(l,'FontSize',4,'ItemTokenSize',[15,3],'Location','northeast')
l.Position(1:2) = [0.5,0.57];

%% 2e) performance per opponent type (model-free)

fit = all_fits(contains(all_fits.dataset,{'2d','2e'}),:);
subjects = unique(fit.subjID);

% compute scores against different opponent types
win_rate = NaN(numel(subjects),3);
for i_subj = 1:numel(subjects)
    for bot = 0:2
        idx = (fit.subjID == subjects(i_subj) & fit.bot_level == bot);
        win_rate(i_subj,bot+1) = nanmean(fit.score_own(idx));
    end
end

% compute chance (whole sample)
n = 1000;
pi = [0 1 -1]; % <- overall score
sample_score = NaN(n,1);
for ii = 1:n
    a = mnrnd(80,[1/3 1/3 1/3],numel(subjects));
    individual_scores = a * pi' / 80; 
    sample_score(ii) = mean(individual_scores);
end    
chance_upper = prctile(sample_score,97.5);
chance_lower = prctile(sample_score,2.5);

% plot
subplot(3,19,33:38);
fill([0.26,0.26,3.75,3.75],[chance_lower,chance_upper,chance_upper,chance_lower],[0.9,0.9,0.9],'FaceAlpha',0.8,'EdgeAlpha',0);
for ii = 1:3
    mn_sinaplot(win_rate(:,ii),-1:0.01:1,ii,level_colors(ii,:),8,0.12);
end

title('Performance per opponent type','Units','Normalized','Position',[0.5,1.1]);
ylim([-0.35,0.65]);
yticks(-0.2:0.2:0.6);
xlim([0.25,3.75]);
xticks(1:3);
% xticklabels({"\itk\rm\bf = 0","\itk\rm\bf = 1","\itk\rm\bf = 2"});
xticklabels({" "," "," "})
set(gca, 'TickLabelInterpreter', 'tex')
xlabel("Opponent level");
ylabel("Normalized score",'Units','normalized','Position',[-0.13,0.5]);
box off

text(-0.2,1.18,'e','Units','normalized','Fontsize',14,'FontWeight','bold');

labels = {"\itk\rm\bf = 0","\itk\rm\bf = 1","\itk \rm= 2"};
for i = 1:numel(labels)
    text(i, -0.45, labels(i), ...
        'HorizontalAlignment','center', ...
        'Color', level_colors(i,:), ...
        'FontSize', 8, ...
        'Units','data', ...
        'Interpreter','tex');
end

% ----------------------------------- stats ---------------------------------- %

% test against chance per level
for k = 1:3
    [~,p(k),~,STATS] = ttest(win_rate(:,k));
    tstat(k) = STATS.tstat;
end
max(p)
min(tstat)

% mixed model for effect of k
t = table();
t.subj = repmat(1:size(win_rate,1),1,3)';
t.k = repelem(1:3,size(win_rate,1))';
t.score = win_rate(:);
lme = fitlme(t,'score ~ 1 + k + (k|subj)')
tbl = anova(lme,'DFMethod','satterthwaite')

% ---------------------------- model-based stats ----------------------------- %

% kappa distribution
subjects = unique(fit.subjID);
for i_subj = 1:numel(subjects)
    kappa(i_subj) = unique(fit.kappa(fit.subjID == subjects(i_subj)));
end
histcounts(kappa,'Normalization','probability')

% correctly inferring level-2 opponent above chance (belief > .5)
correct_inf = NaN(numel(subjects),1);
for i_subj = 1:numel(subjects)
    correct_inf(i_subj) = any(fit.beliefs(fit.subjID == subjects(i_subj) & fit.bot_level == 2,3) > 0.5);
end
mean(correct_inf)

%% 2f) gameplay per opponent type (model-based)

% infer played level based on best-response to beliefs (i.e. k+1)
fit.exp_k_played = zeros(height(fit),4);
fit.exp_k_played(fit.kappa == 0,1) = 1;
fit.exp_k_played(fit.kappa == 1,2) = 1;
fit.exp_k_played(fit.kappa == 2,2:3) = fit.beliefs(fit.kappa == 2,1:2);
fit.exp_k_played(fit.kappa == 3,2:4) = fit.beliefs(fit.kappa == 3,:);

subjects = unique(fit.subjID);
n_subj = numel(subjects);

for curr_bot = 0:2

    subplot(3,19,[39:42]+curr_bot*4); hold on;
    idx = (fit.bot_level == curr_bot);

    % count trials above cutoff
    level_counts = NaN(numel(subjects),4);
    for i_subj = 1:n_subj
        idx_subj = (idx & fit.subjID == subjects(i_subj));
        level_counts(i_subj,:) = mean(fit.exp_k_played(idx_subj,:) > 0.5); % exp_p_k
    end

    b = bar(mean(level_counts),'FaceAlpha',0.5,'FaceColor',level_colors(curr_bot+1,:),'EdgeColor',level_colors(curr_bot+1,:));
    b = bar(sort(level_counts',2),'FaceAlpha',0.2,'FaceColor',level_colors(curr_bot+1,:),'EdgeColor',level_colors(curr_bot+1,:),'EdgeAlpha',0.2);

    xticks(1:4); xticklabels(0:3); 
    xlim([0,5]); ylim([0,1]);
    yticks(0:0.2:1); yticklabels({});
    box off
    
    if curr_bot == 0
        text(-0.27,1.18,'f','Units','normalized','Fontsize',14,'FontWeight','bold');
        yticklabels({'0','0.2','0.4','0.6','0.8','1'});
        ylabel("% of trials");
    end
    if curr_bot == 1
        title('Gameplay per opponent type','Units','Normalized','Position',[0.5,1.1]);
        xlabel("Estimated subject level");
    end
    text(0.5,1.05,"Bot \itk\rm\bf = " + (curr_bot) ,'FontWeight','bold','HorizontalAlignment','center','Units','Normalized','Interpreter','tex','Color',level_colors(curr_bot+1,:));

end

%% 2g) opponent level belief updates

% extract z-scored timecourses
fit_z = fit;
kl_div = [];
ii = 1;
for subj = unique(fit.subjID)'
    fit_z.subj_KL_div(fit.subjID == subj & ~fit.missing) = zscore(fit.subj_KL_div(fit.subjID == subj & ~fit.missing));
    for block = 1:6
        kl_div(ii,:) = fit_z.subj_KL_div(fit_z.subjID == subj & fit_z.block == block);
        ii = ii + 1;
    end
end

% plot
subplot(3,19,52:57); hold on;
p = plot(kl_div','Color',[colors(1,:) 0.02]);
stdshade(kl_div,0.2,colors(1,:));
plot(nanmean(kl_div), 'k');
ylim([-1.5,4]);
xlim([0,40]);
xlabel("Trials with current opponent");
ylabel("Belief update");
title("Opponent level belief updates",'Units','Normalized','Position',[0.5,1.1]);

text(-0.2,1.18,'g','Units','normalized','Fontsize',14,'FontWeight','bold');

% ------------------------- additional analyses ------------------------------ &

% time course
data = table();
kl_div_T = kl_div';
n_blocks = 6;
n_trials = 40;
n_subj = size(kl_div,1)/n_blocks;
data.kl_div = kl_div_T(:);
data.trial = repmat([1:40]',n_subj*n_blocks,1);
data.subj = repelem([1:n_subj]',n_blocks*n_trials,1);
lme = fitlme(data,'kl_div ~ 1 + trial + (trial | subj)')
tbl = anova(lme,'DFMethod','satterthwaite')

% level and RTs
data = all_fits;
data.logRT = log(data.RT);

% compute level point estimate
data.subj_level(data.kappa == 3) = data.beliefs(data.kappa == 3,:) * [0 1 2]';
data.subj_level(data.kappa == 2) = data.beliefs(data.kappa == 2,1:2) * [0 1]';

data_z = data;
vars = {'subj_level','bot_level','logRT'};
for i_var = 1:numel(vars)
    idx = ~isnan(data.(vars{i_var}));
    data_z.(vars{i_var})(idx) = zscore(data_z.(vars{i_var})(idx));
end

idx = contains(data_z.dataset,'2a');
lme = fitlme(data_z(idx,:),'logRT ~ 1 + bot_level + subj_level + (1 + bot_level + subj_level | subjID)')
tbl = anova(lme,'DFMethod','satterthwaite')

idx = contains(data_z.dataset,'2e');
lme = fitlme(data_z(idx,:),'logRT ~ 1 + bot_level + subj_level + (1 + bot_level + subj_level | subjID)')
tbl = anova(lme,'DFMethod','satterthwaite')

%% save figure

% increase spacing
ax = findall(gcf, 'Type', 'axes');
for i = 1:numel(ax)
    ax(i).Position(2) = 0.4 + (ax(i).Position(2)-0.4) * 1.1; % vertical
end
for i = 1:numel(ax)
    ax(i).Position(1) = 0.5 + (ax(i).Position(1)-0.5) * 1.03; % horizontal
end

% exportgraphics(gcf,'figures/Fig_2_final.pdf', 'ContentType', 'vector');

%% -------------------------------------------------------------------------- %
%                    Fig 3: fMRI univariate
% -------------------------------------------------------------------------- %%

% left panels
% SPMs saved in results\pmods_whole_run\2L_ttest_np\socialbrain\*
% run BAKR_2024_Fig_3_clusters_main.py in MRIcroGL for plotting

set(groot, ...
    'DefaultAxesFontSize', 13, ...
    'DefaultTextFontSize', 13);

% right panels
if isfolder(fullfile(project_folder,'results','pmods_whole_run'))
    figure('Name','Key model variables are encoded in different patterns of brain activity.',...
           'Units','centimeters','Position',[5 5 11.5 25.875],'PaperUnits','centimeters', ... % 6, 13.5
           'PaperPosition',[0 0 11.5 25.875],'Color', 'w'); % 6, 13.5
    BAKR_2024_plot_neural_effect_sizes(project_folder);
end
% exportgraphics(gcf,'figures/3_right_panels_final.pdf', 'ContentType', 'vector');
% print(gcf,'figures/3_right_panels_final_3','-dsvg','-r600');

% overlap APE/BU in rTPJ
APE = niftiread(fullfile(project_folder,'masks','BU_clusters','APE_TPJ_R.nii'));
BU = niftiread(fullfile(project_folder,'masks','BU_clusters','BU_TPJ_R.nii'));
n_shared = sum(APE(:) & BU(:));
n_shared / sum(APE(:)) % .63
n_shared / sum(BU(:)) % .64

% correlation with action prediction errors
clear kl_div
fit_fmri = all_fits(contains(all_fits.dataset,'2e'),:);
subjects = unique(fit_fmri.subjID);
ii = 1;
for i_subj = 1:numel(subjects)
    curr_subj = fit_fmri(fit_fmri.subjID == subjects(i_subj),:);
    curr_subj.subj_KL_div(~curr_subj.missing) = zscore(curr_subj.subj_KL_div(~curr_subj.missing));
    for i_run = 1:6
        curr_run = curr_subj(curr_subj.block == i_run,:);
        kl_div(ii,:) = curr_run.subj_KL_div;
        ape(ii,:) = curr_run.subj_APE;
        ii = ii + 1;
    end
end

data = table();
n_blocks = 6;
n_trials = 40;
n_subj = size(kl_div,1)/n_blocks;
kl_div_T = kl_div';
data.kl_div = kl_div_T(:);
ape_T = ape';
data.ape = ape_T(:);
data.subj = repelem([1:n_subj]',n_blocks*n_trials,1);
lme = fitlme(data,'kl_div ~ 1 + ape + (ape|subj)')
tbl = anova(lme,'DFMethod','satterthwaite')

% individual subject correlations
for i_subj = 1:numel(unique(data.subj))
    idx = (data.subj == i_subj);
    r(i_subj) = corr(data.kl_div(idx),data.ape(idx),'rows','pairwise');
end
r(isnan(r)) = []; % remove subj without belief updates
mean(abs(r) < .3)
mean(abs(r) < .5)

% quantifying monoticity
subjects = unique(fit.subjID(fit.kappa > 1));
for i_subj = 1:numel(subjects)
    for block = 1:6
        kl_div = fit_z.subj_KL_div(fit_z.subjID == subjects(i_subj) & fit_z.block == block);
        m(i_subj,block) = mean(diff(kl_div) > 0);
    end
end
m_subj = mean(m,2);
mean(m_subj)
std(m_subj)
min(m_subj)
max(m_subj)

%% functional connectivity

% batch to run in CONN (folder path adjustments needed):
% BAKR_2024_conn_batch.m

%% -------------------------------------------------------------------------- %
%                    Fig 4: Decoding
% -------------------------------------------------------------------------- %%

% load decoding data
load(fullfile(project_folder,'results','decoding','decoding.mat'),'stats');

% load permutation data
load(fullfile(project_folder,'results','decoding','decoding_permutations.mat'),'r_all');

figure('Name','Adaptive mentalization - dynamic update of opponent-level beliefs - can be decoded with high out-of-sample accuracy from neural activity.',...
       'Units','centimeters','Position',[5 5 18*1.96 12*1.96],'PaperUnits','centimeters', ...
       'PaperPosition',[0 0 18 12]*1.96,'Color', 'w');

%% 4a) regression lines

subplot(3,4,1); hold on;

% regression lines individual subjects
clear r
bins = linspace(-1,1,5);
for i_subj = 1:numel(stats.teIdx)
    
    idx = stats.teIdx{i_subj};
    
    % regression lines
    lm = fitlm(stats.Y(idx),stats.yfit(idx));
    p_values(i_subj) = lm.Coefficients.pValue(2);
    b = lm.Coefficients.Estimate;
    all_bs(i_subj) = b(2);
    p = plot(b(1) + bins*b(2),bins);
    p.Color = [colors(1,:) 0.2];
    
    % correlations
    [r(i_subj),p_val(i_subj)] = corr(stats.yfit(idx),stats.Y(idx));
    
end

% regression line pooled data
b = regress(stats.yfit,[ones(size(stats.Y)) stats.Y]);
plot(b(1) + bins*b(2),bins,'Color',colors(1,:),'LineWidth',2);
xlim([-2,2]);
xticks(-2:2);
yticks(-1:0.5:1);

% identity
plot(bins,bins,'k--');

set(gca,'XTickLabelMode','auto')
title('Decoding the belief update');
xlabel('Decoded belief update');
ylabel('True belief update');

text(-0.25,1.1,'a','Units','normalized','Fontsize',14*1.85,'FontWeight','bold'); %-0.36

% ---------------------------------- stats ----------------------------------- %
r_mean = tanh(mean(atanh(r)))
mean(r >= .5)

%% 4b) permutations

subplot(3,4,5); hold on;
h = histogram(r_all,'Normalization','probability','EdgeColor',colors(1,:),'FaceAlpha',0.2);
x = xline(r_mean,'Color',colors(2,:));
x.LineWidth = 2;
xlim([-0.5,0.95]);
ylim([0,0.105]);

xticks([-0.4:0.4:0.8]);
yticks([0,0.05,0.1]);
title('Permutation test');
xlabel('Average correlation');
ylabel('Frequency');

text(-0.27,1.1,'b','Units','normalized','Fontsize',14*1.85,'FontWeight','bold'); %-0.37

%% 4c) ROI analyses

multivariate_folder = fullfile(project_folder,'results','decoding','ROIs');
files = dir(fullfile(multivariate_folder,'canlab_*'));
files(contains({files.name},{'bootstrap','NAcc','Amy','nonsocial'})) = [];

for i_file = 1:numel(files)
    load(fullfile(multivariate_folder,files(i_file).name),'stats');
    for i_subj = 1:numel(stats.teIdx)
        idx = stats.teIdx{i_subj};
        [rs(i_subj),ps(i_subj)] = corr(stats.yfit(idx),stats.Y(idx));
    end
    r_average(i_file) = tanh(mean(atanh(rs)));
    r_sem(i_file) = tanh(1/sqrt(numel(rs)-3));
end

% create labels
labels = cellfun(@(x) x(8:end-4),{files.name},'UniformOutput',false);
labels(strcmp(labels,'gm_social')) = {'social brain'};
labels(strcmp(labels,'gm')) = {'whole brain'};
for i_label = 1:numel(labels)
    if contains(labels{i_label},'_')
    	labels{i_label} = sprintf('%s (%s)',labels{i_label}(1:end-2),lower(labels{i_label}(end)));           
    end
end

% plot chance band
subplot(3,4,9:10); hold on;
[~,idx] = sort(r_average,'descend');
chance_upper = prctile(r_all,97.5);
chance_lower = prctile(r_all,2.5);
fill([0,0,numel(labels)+1,numel(labels)+1],[chance_lower,chance_upper,chance_upper,chance_lower],[0.9,0.9,0.9],'FaceAlpha',0.8,'EdgeAlpha',0);

% plot ROI mean and sem
yline(0,'k--'); 
e = errorbar(r_average(idx),r_sem(idx),':','Color',[0.1 0.1 0.1 0.8],...
             'LineWidth',0.75,'CapSize',0,'LineStyle','none');
s = scatter(1:numel(idx),r_average(idx),'MarkerFaceColor',colors(1,:),...
            'MarkerEdgeColor','k','LineWidth',0.5,'SizeData',15); 

yticks(0:0.2:1);
xlim([0,numel(idx)+1]);
ylim([-0.15,1]);
set(gca,'Layer','Top');
set(gca,'XTickLabelMode','auto')
xticks(1:numel(idx)); xticklabels(labels(idx)); xtickangle(45); set(gca,'TickLabelInterpreter','none');
title('Whole-brain versus ROI decoding');
ylabel('Correlation');

text(-0.1,1.1,'c','Units','normalized','Fontsize',14*1.85,'FontWeight','bold'); %-0.16

% placeholders for neural figures
subplot(3,4,2:4); title('Multivariate activation pattern');
text(0,1.1,'d','Units','normalized','Fontsize',14*1.85,'FontWeight','bold');
a = gca; a.XAxis.Visible = 0; a.YAxis.Visible = 0;

subplot(3,4,11:12); title('Overlap with univariate analysis');
text(-0.1,1.1,'e','Units','normalized','Fontsize',14*1.85,'FontWeight','bold'); 
a = gca; a.XAxis.Visible = 0; a.YAxis.Visible = 0;

ax = findall(gcf, 'Type', 'axes');
for i = 1:numel(ax)
    ax(i).Position(2) = ax(i).Position(2) * 1.05; % vertical
end

% exportgraphics(gcf,'figures/4_data_panels_3.pdf', 'ContentType', 'vector');
% print(gcf,'figures/4_data_panels_final2','-dsvg','-r600');

%% 4d) multivariate activation pattern

% % files to visualize the pattern (folder path adjustments needed):
% BAKR_2024_plotWeights()
% BAKR_2024_plotActivations()
% BAKR_2024_plotSlopes()

%% 4e) univariate - multivariate overlap

% significant univariate voxels: results\BU_voxels_univariate.nii
% significant multivariate voxels: results\BU_voxels_multivariate.nii

% run BAKR_2024_Fig_4_voxel_overlap.py in MRIcroGL for plotting

%% control analyses

if isfolder(fullfile(project_folder,'results','pmod_ordinal'))

    %% control analysis I: decoder predictions vs APE (or alternative variables)

    % get subject names/folders
    folders.prepro = fullfile(project_folder,'data','fmri','primary');
    subj_files = dir(fullfile(folders.prepro, 'sub-00*'));
    subj_folders = subj_files([subj_files.isdir]');
    subjects = {subj_folders.name}';
    
    % exclude subjects meeting exclusion criteria
    subjects(strcmp(subjects,'sub-00006')) = []; % SUBID 7
    subjects(strcmp(subjects,'sub-00087')) = []; % SUBID 94
    
    % get control variables data
    ii = 1;
    targets = table();
    vars = {'APE','reward','RT'};
    warning('Off');
    for i_subj = 1:numel(subjects)
        load(fullfile(folders.prepro,subjects{i_subj},'ses-00001','beh','decoding_controls.mat'));
        for i_bin = 1:numel(controls.run(1).bin)
            targets.subj(ii) = i_subj;
            targets.bin(ii) = i_bin;
            jj = 1;
            if ~isempty(controls.run(end).bin(i_bin).RT)
                for i_run = 1:numel(controls.run)
                    if ~isempty(controls.run(i_run).bin(i_bin).RT)
                        for i_var = 1:numel(vars)
                            mean_per_run.(vars{i_var})(jj) = mean(controls.run(i_run).bin(i_bin).(vars{i_var}));
                        end
                        jj = jj + 1;
                    end
                end
                for i_var = 1:numel(vars)
                    targets.(vars{i_var})(ii) = mean(mean_per_run.(vars{i_var}));
                end
                ii = ii + 1;
            end
        end
    end
    warning('On');
    
    % z-score
    idx = ~isnan(targets.RT);
    targets_z = targets;
    for i_var = 1:numel(vars)
        targets_z.(vars{i_var})(idx) = zscore(targets.(vars{i_var})(idx));
    end
    
    % load decoding data
    load(fullfile(project_folder,'results','decoding','decoding.mat'),'stats');
    load(fullfile(project_folder,'results','decoding','decoding_permutations.mat'),'r_all');
    
    % regression lines
    figure;
    vars = {'APE','reward','RT'};
    for i_var = 1:numel(vars)
    
        subplot(1,numel(vars),i_var); hold on;
    
        clear r
        bins = linspace(-2,2,5);
        for i_subj = 1:numel(stats.teIdx)
            
            idx = stats.teIdx{i_subj};
            
            % regression lines
            lm = fitlm(targets_z.(vars{i_var})(idx),stats.yfit(idx)); % % stats.Y(idx)
            p_values(i_subj) = lm.Coefficients.pValue(2);
            b = lm.Coefficients.Estimate;
            all_bs(i_subj) = b(2);
            p = plot(b(1) + bins*b(2),bins);
            p.Color = [colors(1,:) 0.2];
            
            % correlations
            [r(i_subj),p_val(i_subj)] = corr(targets_z.(vars{i_var})(idx),stats.Y(idx));
            
        end
    
        % regression line pooled data
        b = regress(stats.yfit,[ones(size(stats.Y)) targets_z.(vars{i_var})]); % % stats.Y
        plot(b(1) + bins*b(2),bins,'LineWidth',3,'Color',colors(1,:));
        xlim([-2,2]);
        xticks(-2:2);
        yticks(-2:2);% yticks(-1:0.5:1);
    
        axis square;
    
        % identity
        plot(bins,bins,'k--');
        
        set(gca,'XTickLabelMode','auto')
        xlabel('Decoder prediction'); 
        ylabel(vars{i_var});
    
        r_mean(i_var) = tanh(mean(atanh(r)));
        p_val(i_var) = mean(abs(r_all) > abs(r_mean(i_var)) );
        fprintf('%s: r_mean = %.2f, p = %.2f\n',vars{i_var},r_mean(i_var),p_val(i_var));
    
    end
    
    % exportgraphics(gcf,'decoding_control_variables.png');
    
    %% control analysis II: decoder predictions vs linear/quadratic decrease
    
    % get (decoded/model-inferred) BUs
    t = table();
    bins = linspace(-1,1,5);
    for i_subj = 1:numel(stats.teIdx)
        
        idx = stats.teIdx{i_subj};
        
        new_subj = table();
        new_subj.subj = repelem(i_subj,sum(idx),1);
        new_subj.BU = stats.Y(idx);
        new_subj.BU_hat = stats.yfit(idx);
    
        t = [t; new_subj];
        
    end
    
    % get time and time.^2
    ii = 1;
    vars = {'trials','trials_2'};
    warning('Off');
    for i_subj = 1:numel(subjects)
        load(fullfile(folders.prepro,subjects{i_subj},'ses-00001','beh','decoding_controls.mat'));
        for i_bin = 1:numel(controls.run(1).bin)
            jj = 1;
            if ~isempty(controls.run(end).bin(i_bin).RT)
                for i_run = 1:numel(controls.run)
                    if ~isempty(controls.run(i_run).bin(i_bin).RT)
                        for i_var = 1:numel(vars)
                            mean_per_run.(vars{i_var})(jj) = mean(controls.run(i_run).bin(i_bin).(vars{i_var}));
                        end
                        jj = jj + 1;
                    end
                end
                for i_var = 1:numel(vars)
                    targets.(vars{i_var})(ii) = mean(mean_per_run.(vars{i_var}));
                end
                ii = ii + 1;
            end
        end
    end
    warning('On');
    
    % create data table
    t.APE = targets.APE;
    t.trials = targets.trials;
    t.trials_2 = targets.trials_2;
    
    % normalize
    vars = {'BU','BU_hat','APE','trials','trials_2'};
    for i_var = 1:numel(vars)
        idx = ~isnan(t.(vars{i_var}));
        t.(vars{i_var})(idx) = zscore(t.(vars{i_var})(idx));
    end
    
    % run models
    lme = fitlme(t,'BU_hat ~ 1 + APE + BU + (1 + APE + BU | subj)');
    anovaTbl = anova(lme, 'DFMethod', 'satterthwaite')
    
    lme = fitlme(t,'BU_hat ~ 1 + trials + BU + (1 + trials + BU | subj)');
    anovaTbl = anova(lme, 'DFMethod', 'satterthwaite')
    
    lme = fitlme(t,'BU_hat ~ 1 + trials + trials_2 + BU + (1 + trials + trials_2 + BU | subj)');
    anovaTbl = anova(lme, 'DFMethod', 'satterthwaite')
    
    %% control analysis III: decoding based on mean ROI signals
    
    decoding_folder = fullfile(project_folder,'results','pmod_ordinal','decoding_belief_updates','fb_meanbetas');
    
    load(fullfile(decoding_folder,'train_control_analyses','univariate_models.mat'),'r_average','r_overall','labels');
    labels{strcmp(labels,'ALL_COMBINED')} = 'social brain';
    idx_lat = contains(labels,'_');
    labels(idx_lat) = cellfun(@(label) [label(1:end-2) ' (' lower(label(end)) ')'],labels(idx_lat),'UniformOutput',0);
    
    idx_del = contains(labels,{'gm','Amy','NAcc'});
    labels(idx_del) = [];
    r_average(idx_del) = [];
    
    figure; hold on;
    
    % plot chance band
    load(fullfile(project_folder,'results','decoding','decoding_permutations.mat'),'r_all');
    chance_upper = prctile(r_all,97.5);
    chance_lower = prctile(r_all,2.5);
    fill([0,0,numel(labels)+3,numel(labels)+3],[chance_lower,chance_upper,chance_upper,chance_lower],[0.9,0.9,0.9],'FaceAlpha',0.8,'EdgeAlpha',0);
    
    [~,idx] = sort(r_average,'descend');
    s1 = scatter(3:numel(r_average)+1,r_average(idx(2:end)),'filled'); ylim([-0.15,1]);
    s2 = scatter(1,0.8242,'filled'); ylim([-0.25,1]);
    s3 = scatter(2,r_average(idx(1)),'filled'); ylim([-0.15,1]);
    xticks(1:numel(r_average)+1); xticklabels([{'whole brain'} labels(idx)]); 
    set(groot,'defaultAxesTickLabelInterpreter','none');
    xlim([0,numel(r_average)+2]);
    legend([s2,s3,s1],{'Multi-voxel pattern','ROI averages (multivariate)','ROI averages (univariate)'});
    ylabel('Average correlation');
    ylim([0,1]);
    
    f = gcf;
    set(f.Children(2),'Layer','top');
    title('Decoding based on single voxel PCs vs average ROI activity');
    
    % exportgraphics(gcf,'decoding_ROI_means.png');

end

%% -------------------------------------------------------------------------- %
%                              Fig 5: Replication
% -------------------------------------------------------------------------- %%

load(fullfile(project_folder,'results','decoding','decoding_replication.mat'),'data');
data(32,:) = []; % remove chance participant (3035)

figure('Name','Replication of the neural results in an independent, demographically more diverse sample.',...
       'Units','centimeters','Position',[5 5 5*1.92 9*1.92],'PaperUnits','centimeters', ...
       'PaperPosition',[0 0 5 9]*1.92,'Color', 'w');

set(groot, ...
    'DefaultAxesFontSize', 15, ...
    'DefaultTextFontSize', 15);

%% 5a:c)

% as in Figure 3, with statistical maps from replication overlayed
% run BAKR_2024_Fig_5_clusters_replication.py in MRIcroGL for visualization

%% 5d) decoding regression lines (replication sample)

r = data.r;
BU_hat = data.BU_hat;

% regression lines individual subjects
clear new_r
subplot(2,1,1); hold on;
bins = linspace(-1,1,5)';
for i_subj = 1:size(BU_hat,1)
    
    % regression lines
    lm = fitlm(linspace(-1,1,5),BU_hat(i_subj,:));
    p_values(i_subj) = lm.Coefficients.pValue(2);
    b = lm.Coefficients.Estimate;
    all_bs(i_subj) = b(2);
    p = plot(b(1) + bins*b(2),bins); % flip axes
    p.Color = [colors(1,:) 0.2];
    
end

% regression line pooled data
lm = fitlm(repelem(bins,size(BU_hat,1)),BU_hat(:));
p_values(i_subj) = lm.Coefficients.pValue(2);
b = lm.Coefficients.Estimate;
plot(b(1) + bins*b(2),bins,'LineWidth',2,'Color',colors(1,:));

xlim([-2,2]);
xticks(-2:2);
yticks(-1:0.5:1);

% identity line
plot(bins,bins,'k--');

% title('Decoding the belief update');
xlabel('Decoded belief update');
ylabel('True belief update');

% text(-0.23,1.1,'d','Units','normalized','Fontsize',14,'FontWeight','bold');

% -------------------------------- stats ------------------------------------- %

r_mean = tanh(mean(atanh(r)))

data_z = data;
data_z.edu = zscore(data.edu);
data_z.age = zscore(data.age);
data_z.IQ = zscore(data.IQ);
data_z.r   = zscore(data.r);
data_z.sex = categorical(data.sex);
lm = fitlm(data_z,'r ~ age + sex + edu + IQ')

%% 5e) decoding vs permutations (replication sample)

subplot(2,1,2);
hold on;
h = histogram(r_all,'Normalization','probability','EdgeColor',colors(1,:),'FaceAlpha',0.2);
x = xline(r_mean,'Color',colors(2,:),'LineWidth',2);

xlim([-0.5,0.95]);
ylim([0,0.105]);
xticks([-0.4:0.4:0.8]);
yticks([0,0.05,0.1]);

xticks([-0.4:0.4:0.8]);
yticks([0,0.05,0.1]);
% title('Permutation test');
xlabel('Average correlation');
ylabel('Frequency');

% text(-0.23,1.1,'e','Units','normalized','Fontsize',14,'FontWeight','bold');

ax = findall(gcf, 'Type', 'axes');
for i = 1:numel(ax)
    ax(i).Position(2) = 0.5 + (ax(i).Position(2)-0.5) * 1.04; % horizontal
end

% exportgraphics(gcf,'figures/5_data_panels.pdf', 'ContentType', 'vector');
% print(gcf,'figures/5_data_panels_v4','-dsvg','-r600');

%% -------------------------------------------------------------------------- %
%                          Supplementary analyses
% -------------------------------------------------------------------------- %%

%% level distribution in human-human gameplay

load(fullfile(project_folder,'results','supplementary','fits_LK_perblock.mat'),'fits_LK_perblock');
ks = arrayfun(@(subj) [subj.params.kappa],fits_LK_perblock.subj,'UniformOutput',0);

datasets = arrayfun(@(subj) subj.data.dataset,fits_LK_perblock.subj);
idx_RPS3 = contains(datasets,'Human, RPS-3');
idx_RPS4 = contains(datasets,'Human, RPS-4');

figure;
subplot(1,3,1);
histogram([ks{idx_RPS3 | idx_RPS4}],'Normalization','probability');ylim([0,0.4]); title('All human data'); ylabel('Frequency'); xlabel('Levels');
subplot(1,3,2);
histogram([ks{idx_RPS4}],'Normalization','probability'); ylim([0,0.4]); title('Only RPS-4'); xlabel('Levels');
subplot(1,3,3);
histogram([ks{idx_RPS3}],'Normalization','probability'); ylim([0,0.4]); title('Only RPS-3'); xlabel('Levels');

% exportgraphics(gcf,'level_distribution_human_human.png');

%% LR recovery

figure; 
load(fullfile(project_folder,'results','supplementary','model_recovery_LR.mat'),'sim_fits');
BAKR_2024_model_recovery_plot(sim_fits,[1,2,4,3]);

% exportgraphics(gcf,'model_recovery_LR.png','Resolution',300);

%% LR comparisons

load(fullfile(project_folder,'results','supplementary','model_comparison_LR.mat'),'fits_LR');
fits_LR(3:4) = [];

% per opponent type
figure;
subplot(1,2,1); 
[~,stats_opp_type] = mn_compare(fits_LR,'group','opp_type','use_current_fig');
title('Opponent type'); xlabel('PXP');

% adjust colors
a = gca;
a.Children = flipud(a.Children);
f = gcf;
f.Children(1).String = fliplr(f.Children(1).String);
legend('Bot','Human');
col =  0.5*colors(2,:) + 0.5*(colors(3,:));
f.Children(2).Children(2).FaceColor = col;
f.Children(2).Children(2).EdgeColor = col;
f.Children(2).Children(2).EdgeAlpha = .8;
f.Children(2).Children(2).FaceAlpha = .7;
f.Children(2).Children(1).EdgeAlpha = .7;
f.Children(2).Children(1).FaceAlpha = .6;

% per dataset
subplot(1,2,2);
[~,stats_datasets] = mn_compare(fits_LR,'group','dataset','use_current_fig');
title('Individual datasets'); xlabel('PXP');
f.Children(1).FontSize = 8;

% stats
pxp_opp_type = arrayfun(@(dataset) dataset.rand.AIC.pxp(1),stats_opp_type)
pxp_dataset = arrayfun(@(dataset) dataset.rand.AIC.pxp(1),stats_datasets)

%% param recovery

load(fullfile(project_folder,'results','supplementary','parameter_recovery.mat'),'prec');

figure;
params = {prec.model.params.name};
gen = prec.params.gen;
est = prec.params.est;
est(est(:,end) < 2,3) = NaN; % no gamma
est(est(:,end) == 0,2) = NaN; % no lambda, either
param_lims = [0.4,4.2; 0,3.6; 0,10; 0,1; -0.5,3.5];

% individual parameters
ii = 1;
for i_param = [4,1:3,5]
    subplot(2,numel(params),ii); hold on;
    plot(param_lims(i_param,:),param_lims(i_param,:),'k--','Color',ones(1,4)*0.7);
    if i_param == 5
        noise = normrnd(0,0.15,size(gen,1),2);
        scatter(gen(:,i_param)+noise(:,1),est(:,i_param)+noise(:,2),'filled','MarkerFaceAlpha',0.1,'MarkerEdgeAlpha',0.3,'MarkerEdgeColor',colors(1,:),'CData',colors(1,:));
    else
        scatter(gen(:,i_param),est(:,i_param),'filled','MarkerFaceAlpha',0.1,'MarkerEdgeAlpha',0.3,'MarkerEdgeColor',colors(1,:),'CData',colors(1,:));
    end
    [r,p] = corr(gen(:,i_param),est(:,i_param),'rows','pairwise');
    title({params{i_param},sprintf('r = %.2f',r)});
    xlim(param_lims(i_param,:)), ylim(param_lims(i_param,:));
    xlabel('Generating');
    axis square;
    ii = ii + 1;
    if i_param == 3, rectangle('Position',[0,0,2.5,2.5],'LineWidth',0.1,'EdgeColor',[0 0 0 0.7]); end
    if i_param == 4, ylabel('Recovered'); end
end

% zoom in on most relevant gamma range
subplot(2,numel(params),9); hold on;
lims = [0,2.5];
plot(lims,lims,'k--','Color',ones(1,4)*0.7);
scatter(gen(:,3),est(:,3),'filled','MarkerFaceAlpha',0.1,'MarkerEdgeAlpha',0.3,'MarkerEdgeColor',colors(1,:),'CData',colors(1,:));
rectangle('Position',[0,0,2.5,2.5],'LineWidth',0.1,'EdgeColor',[0 0 0 0.7]);
xlim(lims); ylim(lims);
xlabel('Generating');
axis square;
box off;

% exportgraphics(gcf,'param_rec.png','Resolution',300);

mean(gen(:,3) <= 2.5)

%% effect of lowering the upper bound on gamma

load(fullfile(project_folder,'results','supplementary','fits_bounded.mat'),'fits_bounded');

gamma = arrayfun(@(subj) subj.params.gamma,fits_bounded(1).subj);
mean(gamma > 10)
gamma = arrayfun(@(subj) subj.params.gamma,fits_bounded(2).subj);
mean(gamma == 10)
mean(gamma > 2.5)

idx_high_gamma = find(gamma > 2.5);

clear negLL
for i_fit = 1:numel(fits_bounded)
    negLL(:,i_fit) = arrayfun(@(subj) subj.optim.negLL,fits_bounded(i_fit).subj(idx_high_gamma));
end
perc_decrease = max(negLL(:,2:end) - negLL(:,1),0)./negLL(:,1)*100;

% effect on likelihoods
figure; hold on;
yline(0,'k--');
plot(perc_decrease','Color',ones(1,4)*0.2);
scatter(repelem([1:(size(negLL,2)-1)]',size(negLL,1),1),perc_decrease(:),'CData',colors(1,:));
err = nanstd(perc_decrease)./sqrt(size(perc_decrease,1));
errorbar(nanmean(perc_decrease),err,':','Color',[0.1 0.1 0.1 0.8],'LineWidth',2)
scatter(1:size(perc_decrease,2),nanmean(perc_decrease),'SizeData',75,'MarkerFaceColor',colors(1,:),'MarkerEdgeColor','k','LineWidth',2);
xticks(1:numel(fits_bounded)); xticklabels([10,5,2.5,1,0.5,0.1]);
xlabel('Upper bound on gamma');
ylabel({'% decrease in likelihood','(relative to an unbounded model)'});
lims = ylim();
ylim([-0.25,lims(2)]);
xlim([0.5,size(perc_decrease,2)+0.5]);
f = gcf;
f.Position = [1000 1022 493 216];

% exportgraphics(gcf,'gamma_UB_likelihoods.png','Resolution',300)

% effect on BU
ii = 1;
figure; hold on;
for i_fit = [2,4]

    BU = arrayfun(@(subj) subj.states.subj_KL_div,fits_bounded(i_fit).subj,'UniformOutput',0);

    BU = cat(2,BU{:});
    for i_subj = 1:size(BU,2)
        idx = ~isnan(BU(:,i_subj));
        BU(idx,i_subj) = zscore(log(BU(idx,i_subj)+1e-3));
    end
    l(ii) = stdshade(BU',0.4,colors(ii,:),[],[],'sem',0.7);
    BUs(:,:,ii) = BU;
    UB(ii) = fits_bounded(i_fit).model.params(3).support(2);
    ii = ii + 1;
    
end
xlim([0,240]);
xlabel('Trial');
xline([41,81,121,161,201],'--','Color',ones(1,3)*0.6,'LineWidth',2);
legend(l,{['UB = ' num2str(UB(1))],['UB = ' num2str(UB(2))]});
ylabel('Belief update');

f = gcf;
f.Position = [770 1064 721 142];
% exportgraphics(gcf,'gamma_UB_BUs.png','Resolution',300)

% correlations
for i_subj = 1:size(BUs,2)
    r(i_subj) = corr(BUs(:,i_subj,1),BUs(:,i_subj,2),'rows','pairwise');
end
tanh(mean(atanh(r(idx_high_gamma))))
mean(r>.8)

%% posterior predictive for alternative models

BAKR_2024_posterior_predictive_check(project_folder,'all')  

%% parameter estimates

fit = all_fits(contains(all_fits.dataset,{'2d','2e'}),:);

params = {'alpha','beta','lambda','gamma','kappa'};
labels = {'\alpha','\beta','\lambda','\gamma','\kappa'};
subjects = unique(fit.subjID);
for i_subj = 1:numel(subjects)
    for i_param = 1:numel(params)
        param.(params{i_param})(i_subj) = unique(fit.(params{i_param})(fit.subjID == subjects(i_subj)));
    end
end

figure;
for i_param = 1:numel(params)

    subplot(1,numel(params),i_param);
    curr_vals = param.(params{i_param});
    mn_sinaplot(curr_vals,linspace(min(curr_vals),max(curr_vals),100),1,colors(1,:),28);
    ylim([min(curr_vals),max(curr_vals)]);
    xticks([]);
    switch params{i_param}
        case 'alpha', yticks(0:0.2:1); ylim([0,1]);
        case 'beta', yticks(1.5:1:4.5);
        case 'lossav', yticks(0:0.4:1.6); ylim([0,max(curr_vals)]);
        case 'rho', yticks(0:2:10); ylim([0,max(curr_vals)]);
        case 'kappa', yticks(0:3);
    end
    a = gca;
    a.LineWidth = 1;
    a = get(gca,'XTickLabel');  
    set(gca,'XTickLabel',a,'fontsize',12,'FontWeight','normal');
    set(gca,'XTickLabelMode','auto')
    set(gca,'linewidth',1.5); 
    xlabel(labels{i_param},'FontSize',17,'FontWeight','bold');
    
end
f = gcf;
f.Position = [1014 1060 641 277];

%% parameter correlations

% extract estimates
data_subjlevel = table();
subjects = unique(all_fits.subjID);
n_subj = numel(subjects);
vars = {'subjID','dataset','alpha','beta','gamma','lambda','kappa'};
for i_subj = 1:n_subj

    idx_first = find(all_fits.subjID == subjects(i_subj),1);
    new_data = table();
    for i_var = 1:numel(vars)
        new_data.(vars{i_var}) = all_fits.(vars{i_var})(idx_first);
    end
    data_subjlevel = [data_subjlevel; new_data];

end

% parameter censoring (as certain parameters are effectively removed from
% the model for low values of kappa)
data_subjlevel.gamma(data_subjlevel.kappa < 2) = NaN; 
data_subjlevel.lambda(data_subjlevel.kappa == 0) = NaN;

params = vars;
data = data_subjlevel;
datasets = unique(data.dataset);

% correlations
[R_all,P_all] = corr(table2array(data(:,3:7)),'type','Spearman','rows','pairwise');
R_all .* double(P_all < 0.01) 

figure;
subplot(3,6,[1:3,7:9,13:15]);
imagesc(R_all,[-1,1]); cb = colorbar;
yl = ylabel(cb,'Correlation','FontSize',12,'Rotation',270,'FontWeight','bold');
idx_fig = [4:6,10:12,16:18];
title('Pooled data');
axis square

xticks(1:numel(params)); xticklabels(params);
yticks(1:numel(params)); yticklabels(params);

clear new_Rs Rs
params = {'alpha','beta','gamma','lambda','kappa'};
for i_dataset = 1:numel(datasets)

    idx = strcmp(data.dataset,datasets{i_dataset});
    [R,P] = corr(table2array(data(idx,3:7)),'type','Spearman','rows','pairwise');
    subplot(3,6,idx_fig(i_dataset)); 
    imagesc(R,[-1,1]);
    hold on;

    title(datasets{i_dataset}(1:2));
    xticks(1:numel(params)); xticklabels({''});
    yticks(1:numel(params)); yticklabels({''});
    axis square

    new_Rs = R(tril(ones(numel(params)),-1) == 1);
    Rs(:,i_dataset) = new_Rs;

end

% exportgraphics(gcf,'parameter_correlations.png');

r_pos = tril(reshape([1:25],5,5)',-1);
r_pos = r_pos(r_pos ~= 0);

% effect of task parameters
t = table();
t.dataset = datasets;
t.FP = [1 1 0 1 1 0 0 0]';
t.RPS4 = [1 1 0 1 0 0 0 0]';
t.human = [1 1 1 0 0 0 0 0]';
for i_corr = 1:size(Rs,1)
    t.r = Rs(i_corr,:)';
    lm = fitlm(t,'r ~ 1 + FP + RPS4 + human');
    idx_sig = (lm.Coefficients.pValue(2:end) < 0.05/size(Rs,1));
    if any(idx_sig)
        i_corr
        r_pos(i_corr)
        params{mod(r_pos(i_corr),5)}
        params{ceil(r_pos(i_corr)/5)}
        lm.Coefficients(find(idx_sig)+1,:)
    end
end

%% neural betas side-by-side

if isfolder(fullfile(project_folder,'results','pmods_whole_run'))
    BAKR_2024_plot_neural_effect_sizes(project_folder,'primary');
    BAKR_2024_plot_neural_effect_sizes(project_folder,'replication');
end

%% effect of hyperparameter tuning

if isfolder(fullfile(project_folder,'results','pmod_ordinal'))

    decoding_folder = fullfile(project_folder,'results','pmod_ordinal','decoding_belief_updates','fb_meanbetas');
    load(fullfile(decoding_folder,'train_all','effect_of_regularization.mat'),'all_stats');
    
    models = {'no regularization','nested within subj','nested 5-fold','all 5-fold'};
    
    % === primary === %
    
    figure; 
    subplot(1,2,1); hold on;
    for i_model = 1:4
    
        stats = all_stats{i_model};
        if i_model == 1
            teIdx = stats.teIdx;
        end
        for i_subj = 1:numel(teIdx)
            idx = teIdx{i_subj};
            [rs(i_subj),ps(i_subj)] = corr(stats.yfit(idx),stats.Y(idx));
        end
        if i_model == 1
            yline(mean(rs),'k--');
        end
    
        mn_sinaplot(rs,-1:0.01:1,i_model,[],[],0.2);
    
    end
    title('Primary sample (LOO-CV)');
    ylabel('Correlation coefficient');
    xticks(1:numel(models));
    xticklabels(models);
    
    % === replication === %
    
    replication_decoding_folder = fullfile(project_folder,'results','replication','pmod_ordinal','decoding_belief_updates','fb_meanbetas');
    load(fullfile(replication_decoding_folder,'predictions','pred_control_analyses.mat'),'r');
    
    subplot(1,2,2); hold on;
    for i_model = 1:4
    
        if i_model == 1
            yline(mean(r(:,i_model)),'k--');
        end
        mn_sinaplot(r(:,i_model),-1:0.1:1,i_model,[],[],0.2);
    
    end
    title('Replication sample');
    xticks(1:numel(models)); xticklabels(models);
    ylabel('Correlation coefficient');
    sgtitle('Decoding accuracy for differerent hyperparameter tuning strategies');
    
    % exportgraphics(gcf,'decoding_hyperparameter_analysis.png');

end

%% alternative decoding visualizations (individual bins)

% === primary === %

% load decoding data
load(fullfile(project_folder,'results','decoding','decoding.mat'),'stats');

figure; 
subplot(1,2,1); hold on;

% regression lines individual subjects
clear r
bins = linspace(-1,1,5);
for i_subj = 1:numel(stats.teIdx)
    
    idx = stats.teIdx{i_subj};
    p = plot(stats.yfit(idx),stats.Y(idx));
    p.Color = [colors(1,:) 0.2];

    if sum(idx) == 5
        yfit(i_subj,:) = stats.yfit(idx);
    else
        [yfit(i_subj,:),Y(i_subj,:)] = deal(NaN);
        for curr_bin = stats.Y(idx)'
            idx_curr = (idx & stats.Y == curr_bin);
            yfit(i_subj,find(bins == curr_bin)) = stats.yfit(idx_curr);
        end
    end
    
end
plot(nanmean(yfit),bins,'LineWidth',3,'Color',colors(1,:)); 

% regression line pooled data
xlim([-2,2]);
xticks(-2:2);
yticks(-1:0.5:1);

% identity
plot(bins,bins,'k--');

set(gca,'XTickLabelMode','auto')
title('Training sample (LOO-CV)');
xlabel('Decoded belief update');
ylabel('True belief update');

% === replication === %

load(fullfile(project_folder,'results','decoding','decoding_replication.mat'),'data');
data(32,:) = []; % remove chance participant (3035)
BU_hat = data.BU_hat;
r = data.r;

% regression lines individual subjects
clear new_r
subplot(1,2,2); hold on;
for i_subj = 1:size(BU_hat,1)
    p = plot(BU_hat(i_subj,:),bins);
    p.Color = [colors(1,:) 0.2];
end
plot(nanmean(BU_hat),bins,'LineWidth',3,'Color',colors(1,:)); 
xlim([-2,2]);
xticks(-2:2);
yticks(-1:0.5:1);

% identity line
plot(bins,bins,'k--');

title('Replication sample');
xlabel('Decoded belief update');
ylabel('True belief update');

% exportgraphics(gcf,'decoding_lines.png','Resolution',300);
