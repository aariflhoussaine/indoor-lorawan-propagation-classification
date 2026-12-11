% === Script: pdr_session_window_and_node_tests.m ===
% Reproduces two analyses of Section 4.1 of the paper that use the per-node
% files (Dataset/By_Environment_and_Node/):
%
% 1) Session-window PDR (subsection "Packet Delivery Rate"). The start and stop
%    times of the nodes were not logged. Every node is given the window of its
%    recording session instead of its own first-to-last window. The nodes of a
%    session were switched on together: within an environment, files are sorted
%    by their first packet and a new session starts when a file starts more than
%    30 minutes after the previous one (11 sessions in total). The session window
%    runs from the earliest first packet to the latest last packet of its nodes.
%    Expected packets = floor(T / 30 s) + 1, as in CalculPDR.m.
%
% 2) Node-level tests (subsections "RSSI Analysis" and "SNR Analysis"). Packets
%    of a node are correlated, so the tests use the mean of each per-node
%    recording (50 recordings) as the unit: Kruskal-Wallis and one-way ANOVA
%    across the four environments (RSSI and SNR), and Mann-Whitney (ranksum) on
%    mean SNR for Residential LOS vs NLOS, Laboratory LOS vs NLOS and Underground
%    Scenario 1 vs Scenario 2 (same scenario mapping as CalculPDR.m).
%
% Outputs (folder resultats_matlab/):
%   PDR_session_window.csv          pooled PDR per environment, node and session windows
%   PDR_session_window_summary.csv  number of sessions, durations, start/stop delays,
%                                   largest drop of a single node
%   Node_level_tests.csv            test statistics and p-values
%   Node_level_env_means.csv        environment means of the per-recording means
%
% Requires the Statistics and Machine Learning Toolbox (kruskalwallis, anova1,
% ranksum, prctile).

clear; clc;
OUTPUT_DIR = 'resultats_matlab';  % all CSV tables and PDF figures are written here
if ~exist(OUTPUT_DIR, 'dir'); mkdir(OUTPUT_DIR); end

NODE_DIR = '../Dataset/By_Environment_and_Node/';
ENVS = {'Nodes_Laboratory', 'Laboratory';
        'Nodes_Residential', 'Residential';
        'Nodes_MultiFloorBuilding', 'Multi-floor';
        'Nodes_UndergroundIndustrial', 'Underground'};
INTERVAL = 30;          % s, fixed transmission interval
SESSION_GAP = 30 * 60;  % s, a file starting later than this after the previous one opens a new session
COL_TIME = 9; COL_RSSI = 12; COL_SNR = 14;

% Underground scenarios (same mapping as CalculPDR.m)
SCENARIO1 = {'Node1_UP_LOS', 'Node2_UP_LOS', 'Node3_UP_LOS', 'Node4_LI7UP_NLOS', ...
             'Node5_BTUP_NLOS', 'Node6_LCSE2UP_NLOS', 'Node7_LI3UP_NLOS'};

% ---------------------------------------------------------------
% Read every per-node file once
% ---------------------------------------------------------------
Env = strings(0,1); File = strings(0,1); Cond = strings(0,1);
T1 = zeros(0,1); T2 = zeros(0,1);   % first / last packet, POSIX seconds (UTC)
Received = zeros(0,1); MeanRSSI = zeros(0,1); MeanSNR = zeros(0,1);
for e = 1:size(ENVS,1)
    d = dir(fullfile(NODE_DIR, ENVS{e,1}, '*.csv'));
    for k = 1:numel(d)
        data = readtable(fullfile(d(k).folder, d(k).name), 'FileType', 'text', ...
            'ReadVariableNames', false, 'Delimiter', {';', ','}, 'TextType', 'string');
        t = posixtime(parse_time(data{:, COL_TIME}));
        [~, name] = fileparts(d(k).name);
        Env(end+1,1) = ENVS{e,2};                                   %#ok<SAGROW>
        File(end+1,1) = string(name);                               %#ok<SAGROW>
        if strcmp(ENVS{e,2}, 'Underground')
            if any(strcmp(name, SCENARIO1)); c = "Scenario 1"; else; c = "Scenario 2"; end
        elseif contains(upper(name), 'NLOS'); c = "NLOS";
        else; c = "LOS";
        end
        Cond(end+1,1) = c;                                          %#ok<SAGROW>
        T1(end+1,1) = min(t); T2(end+1,1) = max(t);                 %#ok<SAGROW>
        Received(end+1,1) = height(data);                           %#ok<SAGROW>
        MeanRSSI(end+1,1) = mean(to_num(data{:, COL_RSSI}), 'omitnan');  %#ok<SAGROW>
        MeanSNR(end+1,1)  = mean(to_num(data{:, COL_SNR}),  'omitnan');  %#ok<SAGROW>
    end
end
nFiles = numel(File);

% ---------------------------------------------------------------
% 1) Session-window PDR
% ---------------------------------------------------------------
Session = zeros(nFiles,1); sid = 0;
for e = 1:size(ENVS,1)
    idx = find(Env == ENVS{e,2});
    [~, order] = sort(T1(idx)); idx = idx(order);
    for k = 1:numel(idx)
        if k == 1 || T1(idx(k)) - T1(idx(k-1)) > SESSION_GAP
            sid = sid + 1;
        end
        Session(idx(k)) = sid;
    end
end
S_start = zeros(sid,1); S_end = zeros(sid,1);
for s = 1:sid
    S_start(s) = min(T1(Session == s)); S_end(s) = max(T2(Session == s));
end
ExpNode = floor((T2 - T1) / INTERVAL) + 1;
ExpSess = floor((S_end(Session) - S_start(Session)) / INTERVAL) + 1;
DelayStart_s = T1 - S_start(Session);   % first packet after session start
DelayEnd_s   = S_end(Session) - T2;     % last packet before session end
Drop_points  = 100 * (Received ./ ExpNode - Received ./ ExpSess);

envNames = string(ENVS(:,2));
PDR_node = zeros(numel(envNames),1); PDR_session = PDR_node; Rec = PDR_node; EN = PDR_node; ES = PDR_node; nSess = PDR_node;
for e = 1:numel(envNames)
    m = Env == envNames(e);
    Rec(e) = sum(Received(m)); EN(e) = sum(ExpNode(m)); ES(e) = sum(ExpSess(m));
    PDR_node(e) = round(100 * Rec(e) / EN(e), 2);
    PDR_session(e) = round(100 * Rec(e) / ES(e), 2);
    nSess(e) = numel(unique(Session(m)));
end
T_pdr = table(envNames, nSess, Rec, EN, ES, PDR_node, PDR_session, round(PDR_node - PDR_session, 2), ...
    'VariableNames', {'Environment','Sessions','Received','Expected_node_window', ...
    'Expected_session_window','PDR_node_window_percent','PDR_session_window_percent','Decrease_points'});
disp(T_pdr);
writetable(T_pdr, fullfile(OUTPUT_DIR, 'PDR_session_window.csv'));

dur_h = (S_end - S_start) / 3600;
Quantity = ["Number of sessions"; "Shortest session (h)"; "Longest session (h)"; ...
    "Median delay of first packet after session start (s)"; ...
    "90th percentile of that delay (s)"; "Maximum of that delay (min)"; ...
    "Median gap between last packet and session end (min)"; "Maximum of that gap (min)"; ...
    "Largest PDR drop of a single node (points)"];
Value = round([sid; min(dur_h); max(dur_h); median(DelayStart_s); prctile(DelayStart_s, 90); ...
    max(DelayStart_s)/60; median(DelayEnd_s)/60; max(DelayEnd_s)/60; max(Drop_points)], 2);
T_sum = table(Quantity, Value);
disp(T_sum);
writetable(T_sum, fullfile(OUTPUT_DIR, 'PDR_session_window_summary.csv'));

% ---------------------------------------------------------------
% 2) Node-level tests (one value per per-node recording)
% ---------------------------------------------------------------
Test = strings(0,1); Comparison = strings(0,1); Groups = strings(0,1); Statistic = zeros(0,1); p = zeros(0,1);
[pk, tb] = kruskalwallis(MeanRSSI, Env, 'off');
Test(end+1,1) = "Kruskal-Wallis"; Comparison(end+1,1) = "RSSI, four environments"; Groups(end+1,1) = groups_text(Env);
Statistic(end+1,1) = tb{2,5}; p(end+1,1) = pk;
[pk, tb] = kruskalwallis(MeanSNR, Env, 'off');
Test(end+1,1) = "Kruskal-Wallis"; Comparison(end+1,1) = "SNR, four environments"; Groups(end+1,1) = groups_text(Env);
Statistic(end+1,1) = tb{2,5}; p(end+1,1) = pk;
[pa, tb] = anova1(MeanRSSI, Env, 'off');
Test(end+1,1) = "One-way ANOVA"; Comparison(end+1,1) = "RSSI, four environments"; Groups(end+1,1) = groups_text(Env);
Statistic(end+1,1) = tb{2,5}; p(end+1,1) = pa;
[pa, tb] = anova1(MeanSNR, Env, 'off');
Test(end+1,1) = "One-way ANOVA"; Comparison(end+1,1) = "SNR, four environments"; Groups(end+1,1) = groups_text(Env);
Statistic(end+1,1) = tb{2,5}; p(end+1,1) = pa;
pairs = {"Residential", "LOS", "NLOS"; "Laboratory", "LOS", "NLOS"; "Underground", "Scenario 1", "Scenario 2"};
for k = 1:size(pairs,1)
    a = MeanSNR(Env == pairs{k,1} & Cond == pairs{k,2});
    b = MeanSNR(Env == pairs{k,1} & Cond == pairs{k,3});
    [pr, ~, st] = ranksum(a, b);
    Test(end+1,1) = "Mann-Whitney (ranksum)";                                    %#ok<SAGROW>
    Comparison(end+1,1) = sprintf("SNR, %s %s vs %s", pairs{k,1}, pairs{k,2}, pairs{k,3}); %#ok<SAGROW>
    Groups(end+1,1) = sprintf("%d vs %d recordings", numel(a), numel(b));       %#ok<SAGROW>
    Statistic(end+1,1) = st.ranksum; p(end+1,1) = pr;                           %#ok<SAGROW>
end
T_tests = table(Test, Comparison, Groups, round(Statistic, 2), p, ...
    'VariableNames', {'Test','Comparison','Units','Statistic','p_value'});
disp(T_tests);
writetable(T_tests, fullfile(OUTPUT_DIR, 'Node_level_tests.csv'));

nRec = zeros(numel(envNames),1); mR = nRec; mS = nRec;
for e = 1:numel(envNames)
    m = Env == envNames(e);
    nRec(e) = sum(m); mR(e) = round(mean(MeanRSSI(m)), 1); mS(e) = round(mean(MeanSNR(m)), 1);
end
T_means = table(envNames, nRec, mR, mS, 'VariableNames', ...
    {'Environment','Recordings','Mean_RSSI_dBm','Mean_SNR_dB'});
disp(T_means);
writetable(T_means, fullfile(OUTPUT_DIR, 'Node_level_env_means.csv'));


% ============================================================
% Local functions
% ============================================================
function t = parse_time(s)
    formats = {'yyyy-MM-dd''T''HH:mm:ss.SSS''Z''', 'yyyy-MM-dd''T''HH:mm:ss.SSSSSS''Z''', ...
               'yyyy-MM-dd HH:mm:ss.SSSSSS', 'yyyy-MM-dd HH:mm:ss.SSS'};
    if isdatetime(s)                       % readtable may already have converted the column
        t = s; if isempty(t.TimeZone); t.TimeZone = 'UTC'; end
        return
    end
    s = string(s);
    for k = 1:numel(formats)
        try
            t = datetime(s, 'InputFormat', formats{k}, 'TimeZone', 'UTC');
            if ~any(isnat(t)); return; end
        catch
        end
    end
    error('Unrecognized timestamp format: %s', s(1));
end

function v = to_num(x)
    if isnumeric(x); v = double(x); else; v = str2double(string(x)); end
end

function txt = groups_text(env)
    u = unique(env, 'stable'); parts = strings(numel(u),1);
    for k = 1:numel(u); parts(k) = sprintf('%s %d', u(k), sum(env == u(k))); end
    txt = strjoin(parts, ', ');
end
