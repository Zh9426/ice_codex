# 单阵元与旋转摩尔声透镜

2026-12-26 · MATLAB R2024a Update 9 · synthetic，离线连续波 · [阶段日志](CHANGELOG.md)

**第二轮更新**　[6 mm 浮雕透镜三维全波验证](reports/6mm摩尔透镜三维全波验证.md)给出与下方第一轮薄板不同的结果。45° 双片实体流体模型的近场峰突出，三片代表点也未复现零隙定位。先查[工况表](results/fine/summary.csv)和[复现说明](theory/全波细网格复现.md)。新增 GPU 入口为 `run_fine_kwave`，独立于下方 CPU 流程。已下载仓库的电脑可执行 `setup_lens; check_fine; fine_plots` 复核并重绘结果，无需下载求解器。

**结论**　双片可以调深或扫向。将两个功能合成到三片独立旋转的板上，理想水中小范围内可以控制三个坐标。当前最明显的困难是纵向选择性和小孔径竞争峰。建议保留为简单覆盖、近距离台架研究备选，精密三维打印继续以矩阵方案作主对照。

![声场对比](figures/fields.png)

## 复现

在 MATLAB 中进入本目录。无须运行仓库启动脚本。常规计算仅用 CPU，k-Wave 1.4.1 须已在路径上，或置于仓库 independent_simulation/dependencies/k-wave-1.4.1/k-Wave。此依赖可能未随 Git 同步。不要将厂商目录加入路径。

~~~matlab
setup_lens
check_lens
B = run_baseline;
A = run_axial_moire;
L = run_lateral_moire;
T = run_custom_path([-1 0 9;0 0 9;1 0 9;0 0 28;0 0 0]);
run_figures
run_interactive_demo
% 第一轮完整重算含附加验证、三维轨迹、动画与 k-Wave
run_all
~~~

[默认参数](config/defaults.m)集中管理水、孔径、频率、材料及网格。单个自定义工况示例见 [脚本](examples/single_case.m)。运行入口只重建本模块同名产物。临时切面在 tmp/，未进 Git，重新画图先重跑对应计算。交互界面松开滑块后计算三片板，显示包裹相位、零隙合相、实际水隙传播后的过峰切面、指令投影与峰位。负焦距不标前方目标，轴上方位无物理意义。读数限于当前窗口。修改频率会重新定义理想板，不代表实体板宽带工作。

[自定义轨迹](run_custom_path.m) 接收 N×3 毫米坐标并返回表格。[示例](results/custom_example.csv)末两行超出当前反查范围，保留目标并将未计算字段置 NaN。outside_model 只说明该控制律不支持，miss 表示域峰误差超过 0.5 mm，clipped 表示焦域触边，positioned 只评价位置。按相邻指令选取接近的等价板角，不限制机械行程。

## 证据索引

|研究问题|说明|数据|
|---|---|---|
|符号、分支、机械角|[理论推导](reports/摩尔声透镜理论推导.md)|[板函数](src/plates.m)|
|无透镜、球面、连续、可编程|[基准](reports/单阵元基准声场分析.md)|[四组](results/baseline.csv)|
|轴向|[调深](reports/双透镜轴向调焦仿真.md)|[49 个设置](results/axial.csv) · [圆环复核](results/rings.csv)|
|横向与共转|[扫向](reports/双透镜横向扫焦仿真.md)|[偏转和方位](results/lateral.csv)|
|三维控制|[自由度](reports/三自由度扫焦可行性分析.md)|[逐点角度与域峰](results/paths.csv) · [空间](results/workspace.csv) · [汇总](results/path_summary.csv)|
|缩小孔径、实体板|[微型化](reports/ICE微型化可行性分析.md)|[频率和孔径](results/mini.csv) · [结构](results/structure.csv) · [实体轴线](results/relief.csv)|
|选型|[矩阵对比](reports/单阵元摩尔透镜与矩阵相控阵对比.md)|[层数对照](results/stacks.csv)|
|来源|[文献核实边界](reports/参考文献与参数来源.md)|[数值方法、字段及验证](theory/方法与指标.md)|

[相位与结构](figures/structure.png) · [扫角曲线](figures/scans.png) · [轨迹](figures/paths.png) · [缩放与全波](figures/scale.png)

动画按整段共用色轴，跨动画请看 kPa 刻度。[调深](animations/depth.gif) · [横扫](animations/tilt.gif) · [共转](animations/azimuth.gif) · [螺旋](animations/helix.gif) · [孔径](animations/diameter.gif)。所有点均为静态稳态解，动画帧率无机械速度含义。
