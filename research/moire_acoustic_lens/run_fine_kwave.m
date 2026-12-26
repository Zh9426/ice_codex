function run_fine_kwave(group)
% Use one GPU job at a time. Raw solver outputs stay beneath tmp/fine.
if nargin==0, group="all"; end
assert(ismember(string(group),["all" "controls" "sweep" "finest" "boundary" "report"]))
root=setup_lens;
if group=="all" || group=="controls"
 fine_case('ax5',5,'bodyaxial',[0 45],.2)
 fine_case('bare5',5,'bare',0,0)
 fine_case('ideal5',5,'fixed',0,0)
 fine_case('single5',5,'bodyfixed',0,0)
end
if group=="all" || group=="sweep"
 fine_case('ax6',6,'bodyaxial',[0 45],.2)
 fine_case('gap5',5,'bodyaxial',[0 45],.5)
 fine_case('near5',5,'bodyaxial',[0 60],.2)
 T=readtable(fullfile(root,'results','paths.csv'));
 fine_case('three5',5,'bodythree',T{34,{'a1','a2','a3'}},.2)
 fine_case('late5',5,'bodyaxial',[0 45],.2,30)
 fine_case('ax8',8,'bodyaxial',[0 45],.2)
end
if group=="all" || group=="finest"
 fine_case('thin5',5,'axial',[0 45],0)
 [rc,s]=system('nvidia-smi --id=0 --query-gpu=memory.free --format=csv,noheader,nounits');
 assert(rc==0 && str2double(strtrim(s))>=4400,'Insufficient free VRAM for PPW 10')
 fine_case('ax10',10,'bodyaxial',[0 45],.2)
end
if group=="all" || group=="boundary"
 fine_case('wide5',5,'bodyaxial',[0 45],.2)
end
if group=="all" || group=="report", fine_report; end
end
