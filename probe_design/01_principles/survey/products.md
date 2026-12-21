# 国内外 ICE 产品与供应商规格

[返回调研结论](README.md) · [原型剖面与论文](papers.md) · [专利](patents.md)

下表沿用资料中的尺寸名称。Fr（F）标称外径除以 3 得毫米近似值。鞘管规格独立记录，实际通径须查对应鞘型号。未列的头端最大外径、不可弯长度、行列数、阵元间距、内部厚度和连续工作能力均为 unknown。分辨率、扇角、阵元数和引线数不能互相换算。

## 国内整机、临床研究与在研线索

|型号与证据|尺寸与转向|阵列与结构|还需要核对|
|---|---|---|---|
|霆升 TINGSN Sonic Eyes 10 标准版，[项目实物身份与资料](../../../docs/verasonics/sonic_eyes_10_public_parameters_2026-11-07.md)、[审评报告正文 p.4](https://www.cmde.org.cn/directory/web/cmde/images/1701915304286009406.pdf)、[规格报道](https://www.qimingvc.com/cn/node/6949)、[阵元报道](https://www.vbdata.cn/1518964937)|公开系列资料 10 Fr、95 cm、四向 160°|压电陶瓷相控阵，头端温度传感器。报道 64 元、4.5–9.5 MHz 多档|项目已有样品，优先量外形。软件别名中的 0.13 mm 不作实物节距|
|TINGSN Sonic Eyes 10 Eco，[FDA K250913 设备描述及表 2](https://www.accessdata.fda.gov/cdrh_docs/pdf25/K250913.pdf)|10 Fr、可插入长 95 cm、四向|远端 64 元线性相控阵，4.5–9.5 MHz，Pebax 轴身、牵引丝|单列型号，内部构造不能直接赋给标准版|
|赛禾 UCC10090T，[厂家规格表](https://www.sonosemi.com/list/25.html)|10 F、90 cm、180°|64 元相控阵|索取短轴宽度与硬段长度|
|欢影 NaviHeart，[产品](https://www.hyusmeditec.com/prd1/171.html)及[企业注册公告](https://www.hyusmeditec.com/news1/225.html)|8 F、10 F|系列介绍 80 元相控阵|逐规格确认配置。宣传的 0.25 mm 分辨率不能填入 pitch|
|Arch Echo，[临床论文方法和图 1](https://www.frontiersin.org/journals/cardiovascular-medicine/articles/10.3389/fcvm.2024.1406470/pdf#page=2)|10 F、四向|64 元，6.5 ± 0.5 MHz|文中 matrix 一词不足以确定二维独立寻址|
|微创电生理磁定位导管，[上海药监局公告](https://yjj.sh.gov.cn/zjyw/20260129/4d2f5eda8a174ee299e66e879c64f925.html)|尺寸 unknown|磁定位与超声成像集成，可与三维标测结合|索取传感器相对声窗的位置与标定精度。三维标测不能证明换能器为二维矩阵|
|霆升 4D ICE，[南京江北新区报道](https://njna.nanjing.gov.cn/xwzx/bmdt/202506/t20250627_5595719.html)及[临床研究报道](https://www.sigma-stat.com/index.php?a=index&aid=3501&c=View&m=home)|头端尺寸 unknown|矩阵、ASIC 路线|列作在研线索。行列、节距、上市状态待核|

## 国内可询价的阵列平台

[怡声微纳导管详情](https://www.innosonics.com/ultrasound-imaging-series/2.html)披露了少见的节距数据。以下按供应商目录整理，不能据此认定具体整机采用了这些模组。

|规格|直径 mm|元数 N|节距 p mm|频率 MHz|目录带宽|单排首末中心距 mm，推算|
|---|---:|---:|---:|---|---:|---:|
|6 F|2.00|48|0.10|7 或 10|50%|4.70|
|8 F|2.67|64|0.11|7 或 10|60%|6.93|
|10 F|3.33|64|0.12|7|60%|7.56|

假设沿轴等距单排，首末中心距为 (N−1)p，因为 N 个中心只有 N−1 个间隔。有源长还要加一个阵元的轴向宽度，封装再加边框、接线过渡。若实际分排或错列，须改用坐标表。这三行不支持推断标准版 Sonic Eyes 的 pitch，也不代表固化阵可用同样工艺。

## 国际产品

|型号与来源|导管与头端|阵列及成像|可借鉴的结构|
|---|---|---|---|
|Abbott [ViewFlex Xtra 目录 p.4](https://www.cardiovascular.abbott/content/dam/bss/divisionalsites/cv/hcp/products/electrophysiology/ensite/documents/int-ep-prod-cat-intracardiac.pdf#page=4)|9 F，配 10 F 导入鞘，90 cm|64 元相控阵|四向调弯，独立记录配鞘|
|Siemens [经典 AcuNav 技术论文 §B、图 4–6](https://engineering.purdue.edu/oxidemems/conferences/ultrasonics2005/DATA/F4F_5.PDF)|历史型号 10 Fr / 90 cm、8 Fr / 110 cm|64 元一维，约 7 MHz。文中 10 Fr 对照约 7 × 2.5 mm|柔性电路折回阵列背部，详见[论文页](papers.md)|
|Philips [VeriSight Pro VSICE3D 规格 p.1](https://www.documents.philips.com/assets/20241204/6a689b2abe654aaa898cb23c01557b1c.pdf#page=1)|外径 9 F、最小鞘 10 F、工作长 90 cm、弯曲段 75 mm、固定头端 20 mm|840 元 xMATRIX，4–10 MHz|四向操控。固定长度是整个头端的预算，窗长 unknown|
|NuVera / GE [NUVISION，FDA K201775 摘要](https://www.accessdata.fda.gov/cdrh_docs/pdf20/K201775.pdf#page=4)、[GE 产品页](https://www.gehealthcare.com/en-us/products/ultrasound/vivid/4d-ice)|轴身 10 Fr|二维压电阵列，综述列 840 元|头端可旋转 360°|
|J&J [NUVISION NAV 产品特性](https://www.jnjmedtech.com/en-US/products/cardiovascular/ultrasound-solutions/nuvision-nav-ultrasound-catheter/)|轴身 10.5 Fr、90 cm|4D，具体行列 unknown|头端独立旋转 360°。对于换面需要另测远端回差和漂移|
|Siemens [ACUSON AcuNav Volume 规格](https://www.siemens-healthineers.com/en-us/ultrasound/cardiovascular/acunav-volume-ice)|12.5 F、90 cm|综述列 128 元扭转线阵|容积成像另一路线，不能按全采样矩阵计算|

[EuroIntervention 综述表 3](https://eurointervention.pcronline.com/article/three-dimensional-intracardiac-echocardiography-in-structural-heart-disease-interventions/pdf#page=7)将 AcuNav Volume、VeriSight Pro、NUVISION 的容积视场分别列为 90° × 50°、90° × 90°、90° × 90°，频率均列为 4–10 MHz。此处采用其架构分类，具体版本以原厂资料为准。视场角属于成像指标，无法直接充当固化扫焦角。840 元如何排布、如何在片上分组以及可独立控制的发射通道数仍为 unknown。
