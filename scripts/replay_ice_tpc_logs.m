function runs = replay_ice_tpc_logs()
% Replay archived console output only. No VSX, HAL or base workspace access.
% Add verasonics/curing_mode/diagnostics to the path before calling.
root = fileparts(fileparts(mfilename('fullpath')));
rows = {};
for day = ["2026-12-17","2026-12-18"]
    files = dir(fullfile(root,'results',"loaded_bench_"+day,'loaded_bench_formal_*.txt'));
    for file = files'
        lines = splitlines(string(fileread(fullfile(file.folder,file.name))));
        starts = find(startsWith(lines,"[MODE] ") & contains(lines,"simulateMode=0, VDAS=1"));
        bounds = [starts; numel(lines)+1];
        for k = 1:numel(starts)
            % A session may contain several starts but just one final POST.
            block = lines(starts(k):bounds(k+1)-1);
            r.File = string(file.name);
            r.Line = starts(k);
            r.Preset = extractBetween(block(1),"[MODE] "," |");
            r.SetV = number(block(1),'hv');
            r.PriUs = number(block,'PRI');
            r.TimingWarning = any(contains(block,'"timeToNextAcq" duration too short'));
            r.HasEnd = any(startsWith(block,"[END] "));
            post = block(startsWith(block,"[POST] "));
            r.HasPost = ~isempty(post);
            r.HwFault = number(post,'hwFault');
            r.Batches = number(post,'batches');
            r.IsNone = number(block,'isNone');
            r.NumFaults = number(block(startsWith(block,"[FAULT] ")),'numFaults');
            first = block(startsWith(block,"[FAULT_FIRST] "));
            r.FirstId = token(first,'id=(\w+)');
            r.BusWord = token(first,'Bus Error bits: (0x\w+)');
            r.FilteredBusV = number(block,'filteredBusV');
            r.Status = "NO_POST";
            if r.HasPost
                assert(isscalar(post) && startsWith(post,"[POST] id="+r.Preset+" |"), ...
                    'Ambiguous POST in %s at line %d',r.File,r.Line);
                r.Status = replay(block,post,r);
            elseif r.HasEnd
                r.Status = "END_ONLY";
            end
            rows{end+1} = r; %#ok<AGROW>
        end
    end
end
runs = struct2table([rows{:}]);
end

function status = replay(block,post,r)
s.icePresetState = struct('presetId',r.Preset,'endReached',number(post,'endReached'), ...
    'batchCount',r.Batches,'simModeChanged',number(post,'simChg'));
s.P.numBatches = str2double(token(block,'\((\d+) batches x'));
s.isHwInFaultState = r.HwFault;
s.vsExit = number(post,'vsExit');
s.isNone = r.IsNone;
s.numFaults = r.NumFaults;
s.hasFaults = number(block,'hasFaults');
s.numCurrent = number(block(startsWith(block,"[FAULT_VF] ")),'numFaults');
s.numCached = number(block,'numCached');
s.errOccurred = number(block,'errOccurred');
s.numErr = number(block,'numErr'); %#ok<STRNU> snapshot used by evalc
evalc('result = ice_dump_post_run(s);');
status = string(result.status);
end

function value = number(lines,key)
value = str2double(token(lines,[key '=(-?\d+(?:\.\d+)?)']));
end

function value = token(lines,pattern)
value = "";
if isempty(lines)
    return
end
match = regexp(char(join(lines,newline)),pattern,'tokens','once');
if ~isempty(match)
    value = string(match{1});
end
end
