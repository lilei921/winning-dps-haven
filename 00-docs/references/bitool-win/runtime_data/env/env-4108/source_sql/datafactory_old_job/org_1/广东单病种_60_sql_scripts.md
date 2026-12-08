# 作业: 广东单病种_60 - SQL脚本

共 2 个子作业

## 子作业 1 (job529276707758080 - inp_qctag_sg_dise_enc)

目标表：PUBLIC.INP_QCTAG_SG_DISE_ENC


```sql
-- ============================================================
-- INP_QCTAG_SG_DISE_ENC 单病种 HDW 抽取脚本
-- 目标表: public.INP_QCTAG_SG_DISE_ENC
-- 源库: ods_win60 / ods_wn_sm
-- 目标库: public
-- 生成日期: 2026-10-29
-- 规则: 指标清单 TERM 物化；flag 98175/98176；主表增量 lake_modified_at
-- ============================================================
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_enc_rule_code;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_enc_rule_code (
rule_id int,
branch_id int,
group_key varchar(32),
polarity varchar(16),
code_raw varchar(2056),
code_norm varchar(2056),
match_kind varchar(16),
range_end varchar(64)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_enc_rule_code (
rule_id,
branch_id,
group_key,
polarity,
code_raw,
code_norm,
match_kind,
range_end
)
VALUES
(
1,
1,
'dx_pri',
'include',
'J44.0',
'J44.0',
'exact',
''
),
(
1,
1,
'dx_pri',
'include',
'J44.1',
'J44.1',
'exact',
''
),
(2,
     1,
     'dx_pri',
     'include',
     'I48',
     'I48',
     'exact',
     ''),
(
3,
1,
'dx_pri',
'include',
'I21.0',
'I21.0',
'exact',
''
),
(
3,
1,
'dx_pri',
'include',
'I21.1',
'I21.1',
'exact',
''
),
(
3,
1,
'dx_pri',
'include',
'I21.2',
'I21.2',
'exact',
''
),
(
3,
1,
'dx_pri',
'include',
'I21.3',
'I21.3',
'exact',
''
),
(
3,
1,
'dx_pri',
'exclude',
'I21.400',
'I21.400',
'exact',
''
),
(
3,
1,
'dx_pri',
'exclude',
'I21.400x001',
'I21.400X001',
'exact',
''
),
(
3,
1,
'dx_pri',
'exclude',
'I21.401',
'I21.401',
'exact',
''
),
(
3,
1,
'dx_pri',
'exclude',
'I21.900x001',
'I21.900X001',
'exact',
''
),
(
4,
1,
'dx_pri',
'include',
'C92.4',
'C92.4',
'exact',
''
),
(
5,
1,
'dx_pri',
'include',
'C91.0',
'C91.0',
'exact',
''
),
(
6,
1,
'dx_pri',
'include',
'J13-J16',
'J13',
'range',
'J16'
),
(6,
     1,
     'dx_pri',
     'include',
     'J18',
     'J18',
     'exact',
     ''),
(
6,
1,
'dx_sec',
'exclude',
'J95.802',
'J95.802',
'exact',
''
),
(
6,
1,
'dx_sec',
'exclude',
'J18.800x011',
'J18.800X011',
'exact',
''
),
(
7,
1,
'dx_pri',
'include',
'J13-J16',
'J13',
'range',
'J16'
),
(7,
     1,
     'dx_pri',
     'include',
     'J18',
     'J18',
     'exact',
     ''),
(
7,
1,
'dx_sec',
'exclude',
'J95.802',
'J95.802',
'exact',
''
),
(
7,
1,
'dx_sec',
'exclude',
'J18.800x011',
'J18.800X011',
'exact',
''
),
(8,
     1,
     'dx_pri',
     'include',
     'J45',
     'J45',
     'exact',
     ''),
(8,
     1,
     'dx_pri',
     'include',
     'J46',
     'J46',
     'exact',
     ''),
(9,
     1,
     'dx_pri',
     'include',
     'J45',
     'J45',
     'exact',
     ''),
(9,
     1,
     'dx_pri',
     'include',
     'J46',
     'J46',
     'exact',
     ''),
(
10,
1,
'dx_pri',
'include',
'G41.0',
'G41.0',
'exact',
''
),
(
10,
1,
'dx_pri',
'include',
'G41.8',
'G41.8',
'exact',
''
),
(
10,
1,
'dx_pri',
'include',
'G41.9',
'G41.9',
'exact',
''
),
(
11,
1,
'dx_pri',
'include',
'E10-E14',
'E10',
'range',
'E14'
),
(
11,
1,
'dx_any',
'exclude',
'C00-D48',
'C00',
'range',
'D48'
),
(
12,
1,
'dx_pri',
'include',
'I05-I09',
'I05',
'range',
'I09'
),
(
12,
1,
'dx_pri',
'include',
'I11-I13',
'I11',
'range',
'I13'
),
(
12,
1,
'dx_pri',
'include',
'I20-I21',
'I20',
'range',
'I21'
),
(
12,
1,
'dx_pri',
'include',
'I40-I41',
'I40',
'range',
'I41'
),
(
12,
1,
'dx_pri',
'include',
'I42-I43',
'I42',
'range',
'I43'
),
(12,
     2,
     'dx_pri',
     'include',
     'I50',
     'I50',
     'exact',
     ''),
(12,
     2,
     'surg',
     'exclude',
     '35-39',
     '35',
     'range',
     '39'),
(
12,
2,
'dx_any',
'exclude',
'O75.4',
'O75.4',
'exact',
''
),
(
12,
2,
'dx_any',
'exclude',
'O00-O07',
'O00',
'range',
'O07'
),
(
12,
2,
'dx_any',
'exclude',
'O08.8',
'O08.8',
'exact',
''
),
(
12,
2,
'dx_any',
'exclude',
'P29.0',
'P29.0',
'exact',
''
),
(12,
     2,
     'dx_any',
     'exclude',
     'I15',
     'I15',
     'exact',
     ''),
(
12,
2,
'dx_any',
'exclude',
'Z95.0',
'Z95.0',
'exact',
''
),
(
13,
1,
'dx_any',
'include',
'O98.4',
'O98.4',
'exact',
''
),
(
13,
1,
'dx_any',
'include',
'Z22.5',
'Z22.5',
'exact',
''
),
(13,
     1,
     'dx_any',
     'include',
     'Z37',
     'Z37',
     'exact',
     ''),
(
14,
1,
'dx_pri',
'include',
'I61.0-I61.9',
'I61.0',
'range',
'I61.9'
),
(
14,
1,
'dx_pri',
'exclude',
'I63.903',
'I63.903',
'exact',
''
),
(
15,
1,
'dx_pri',
'include',
'I63.0-I63.9',
'I63.0',
'range',
'I63.9'
),
(
15,
1,
'dx_pri',
'exclude',
'I69.3',
'I69.3',
'exact',
''
),
(
15,
1,
'dx_pri',
'exclude',
'I63.801',
'I63.801',
'exact',
''
),
(
15,
1,
'dx_pri',
'exclude',
'I63.904',
'I63.904',
'exact',
''
),
(
15,
1,
'dx_pri',
'exclude',
'I63.903',
'I63.903',
'exact',
''
),
(
16,
1,
'dx_pri',
'include',
'G20.x00',
'G20.X00',
'exact',
''
),
(
17,
1,
'dx_pri',
'include',
'F00-F99',
'F00',
'range',
'F99'
),
(
18,
1,
'dx_pri',
'include',
'K85.002',
'K85.002',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.102',
'K85.102',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.202',
'K85.202',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.302',
'K85.302',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.800x017',
'K85.800X017',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.800x018',
'K85.800X018',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.800x019',
'K85.800X019',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.813',
'K85.813',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.814',
'K85.814',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.815',
'K85.815',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.816',
'K85.816',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.817',
'K85.817',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.818',
'K85.818',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.821',
'K85.821',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.822',
'K85.822',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.902',
'K85.902',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'A02.1',
'A02.1',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'A22.7',
'A22.7',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'A32.7',
'A32.7',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'A40.0-A40.9',
'A40.0',
'range',
'A40.9'
),
(
19,
1,
'dx_pri',
'include',
'A41.0-A41.9',
'A41.0',
'range',
'A41.9'
),
(
19,
1,
'dx_pri',
'include',
'A42.70',
'A42.70',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'A54.8',
'A54.8',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'B00.701',
'B00.701',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'B37.700',
'B37.700',
'exact',
''
),
(19,
     1,
     'dx_pri',
     'include',
     'B49',
     'B49',
     'exact',
     ''),
(
19,
1,
'dx_pri',
'include',
'R57.2',
'R57.2',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'R57.8',
'R57.8',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'T80.2',
'T80.2',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'T81.40',
'T81.40',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'T81.41',
'T81.41',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'T88.0',
'T88.0',
'exact',
''
),
(
20,
1,
'dx_pri',
'include',
'G45.0-G45.4',
'G45.0',
'range',
'G45.4'
),
(
20,
1,
'dx_pri',
'include',
'G45.8',
'G45.8',
'exact',
''
),
(
20,
1,
'dx_pri',
'include',
'G45.9',
'G45.9',
'exact',
''
),
(
20,
1,
'dx_pri',
'exclude',
'G45.004',
'G45.004',
'exact',
''
),
(
21,
1,
'dx_pri',
'include',
'N18.0',
'N18.0',
'exact',
''
),
(
22,
1,
'dx_pri',
'include',
'N18.0',
'N18.0',
'exact',
''
),
(23,
     1,
     'surg',
     'include',
     '06.12',
     '06.12',
     'exact',
     ''),
(
23,
1,
'surg',
'include',
'06.2-06.5',
'06.2',
'range',
'06.5'
),
(23,
     1,
     'surg',
     'include',
     '80.6',
     '80.6',
     'exact',
     ''),
(
23,
1,
'surg',
'include',
'13.0-13.9',
'13.0',
'range',
'13.9'
),
(
23,
1,
'surg',
'include',
'17.11-17.13',
'17.11',
'range',
'17.13'
),
(
23,
1,
'surg',
'include',
'17.21-17.24',
'17.21',
'range',
'17.24'
),
(
23,
1,
'surg',
'include',
'53.00-53.17',
'53.00',
'range',
'53.17'
),
(
23,
1,
'surg',
'include',
'85.2-85.4',
'85.2',
'range',
'85.4'
),
(23,
     1,
     'surg',
     'include',
     '38.1',
     '38.1',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '81.1',
     '81.1',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '01.24',
     '01.24',
     'exact',
     ''),
(
23,
1,
'surg',
'include',
'80.50-80.59',
'80.50',
'range',
'80.59'
),
(23,
     1,
     'surg',
     'include',
     '03.53',
     '03.53',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '21.72',
     '21.72',
     'exact',
     ''),
(
23,
1,
'surg',
'include',
'76.72-76.79',
'76.72',
'range',
'76.79'
),
(
23,
1,
'surg',
'include',
'79.31-79.39',
'79.31',
'range',
'79.39'
),
(23,
     1,
     'surg',
     'include',
     '76.94',
     '76.94',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '79.8',
     '79.8',
     'exact',
     ''),
(
23,
1,
'surg',
'include',
'78.5-78.6',
'78.5',
'range',
'78.6'
),
(
23,
1,
'surg',
'include',
'65.2-65.6',
'65.2',
'range',
'65.6'
),
(
23,
1,
'surg',
'include',
'83.11-83.14',
'83.11',
'range',
'83.14'
),
(
23,
1,
'surg',
'include',
'62.0-62.9',
'62.0',
'range',
'62.9'
),
(
23,
1,
'surg',
'include',
'64.0-64.4',
'64.0',
'range',
'64.4'
),
(23,
     1,
     'surg',
     'include',
     '64.9',
     '64.9',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '35.53',
     '35.53',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '35.55',
     '35.55',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '35.62',
     '35.62',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '35.72',
     '35.72',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '35.51',
     '35.51',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '35.52',
     '35.52',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '35.61',
     '35.61',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '35.71',
     '35.71',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '00.7',
     '00.7',
     'exact',
     ''),
(
23,
1,
'surg',
'include',
'81.51-81.53',
'81.51',
'range',
'81.53'
),
(
23,
1,
'surg',
'include',
'00.80-00.84',
'00.80',
'range',
'00.84'
),
(23,
     1,
     'surg',
     'include',
     '81.54',
     '81.54',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '81.55',
     '81.55',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '36.1',
     '36.1',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '74.0',
     '74.0',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '74.1',
     '74.1',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '74.2',
     '74.2',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '74.4',
     '74.4',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '74.99',
     '74.99',
     'exact',
     ''),
(23,
     1,
     'surg',
     'exclude',
     '76.75',
     '76.75',
     'exact',
     ''),
(
24,
1,
'surg',
'include',
'35.00-35.04',
'35.00',
'range',
'35.04'
),
(
24,
1,
'surg',
'include',
'35.21-35.28',
'35.21',
'range',
'35.28'
),
(
24,
1,
'surg',
'include',
'81.01-81.08',
'81.01',
'range',
'81.08'
),
(
24,
1,
'surg',
'include',
'81.31-81.38',
'81.31',
'range',
'81.38'
),
(24,
     1,
     'surg',
     'include',
     '43.6',
     '43.6',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '43.7',
     '43.7',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '43.8',
     '43.8',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '43.9',
     '43.9',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '45.7',
     '45.7',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '48.5',
     '48.5',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '48.6',
     '48.6',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '50.3',
     '50.3',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '55.4',
     '55.4',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '55.5',
     '55.5',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '57.6',
     '57.6',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '57.7',
     '57.7',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '65.2',
     '65.2',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '65.3',
     '65.3',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '65.4',
     '65.4',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '65.5',
     '65.5',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '65.6',
     '65.6',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '68.2',
     '68.2',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '68.3',
     '68.3',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '68.4',
     '68.4',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '68.5',
     '68.5',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '68.6',
     '68.6',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '68.7',
     '68.7',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '68.8',
     '68.8',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '00.7',
     '00.7',
     'exact',
     ''),
(
24,
1,
'surg',
'include',
'81.51-81.53',
'81.51',
'range',
'81.53'
),
(
24,
1,
'surg',
'include',
'00.80-00.84',
'00.80',
'range',
'00.84'
),
(24,
     1,
     'surg',
     'include',
     '81.54',
     '81.54',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '81.55',
     '81.55',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '36.1',
     '36.1',
     'exact',
     ''),
(
25,
1,
'dx_pri',
'exclude',
'I26.0',
'I26.0',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I26.9',
'I26.9',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I74.0-I74.5',
'I74.0',
'range',
'I74.5'
),
(
25,
1,
'dx_pri',
'exclude',
'I74.8',
'I74.8',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I74.9',
'I74.9',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I80.0',
'I80.0',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I80.3',
'I80.3',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I80.8',
'I80.8',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I80.9',
'I80.9',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I82.0-I82.3',
'I82.0',
'range',
'I82.3'
),
(
25,
1,
'dx_pri',
'exclude',
'I82.8',
'I82.8',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I82.9',
'I82.9',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O03.2',
'O03.2',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O03.7',
'O03.7',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O04.2',
'O04.2',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O04.7',
'O04.7',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O05.2',
'O05.2',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O05.7',
'O05.7',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O06.2',
'O06.2',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O06.7',
'O06.7',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O07.2',
'O07.2',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O07.7',
'O07.7',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O08.2',
'O08.2',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O08.7',
'O08.7',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O22.2',
'O22.2',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O22.3',
'O22.3',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O22.5',
'O22.5',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O22.8',
'O22.8',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O87.0',
'O87.0',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O87.1',
'O87.1',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O87.3',
'O87.3',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O87.8',
'O87.8',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O87.9',
'O87.9',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O88.0-O88.3',
'O88.0',
'range',
'O88.3'
),
(
25,
1,
'dx_pri',
'exclude',
'O88.8',
'O88.8',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I63.0-I63.8',
'I63.0',
'range',
'I63.8'
),
(
25,
1,
'dx_pri',
'exclude',
'I63.9',
'I63.9',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'F00-F99',
'F00',
'range',
'F99'
),
(
25,
1,
'surg',
'exclude',
'38.0-39.9',
'38.0',
'range',
'39.9'
),
(
25,
1,
'dx_any',
'exclude',
'99.25',
'99.25',
'exact',
''
),
(25,
     1,
     'dx_any',
     'exclude',
     '92.2',
     '92.2',
     'exact',
     ''),
(
26,
1,
'dx_pri',
'include',
'I60.0-I60.9',
'I60.0',
'range',
'I60.9'
),
(
26,
1,
'dx_pri',
'include',
'I60.902+H45.0*',
'I60.902',
'exact',
''
),
(
26,
1,
'dx_pri',
'include',
'I60.902+H45.0*',
'H45.0*',
'exact',
''
),
(27,
     1,
     'surg',
     'include',
     '35.51',
     '35.51',
     'exact',
     ''),
(27,
     1,
     'surg',
     'include',
     '35.52',
     '35.52',
     'exact',
     ''),
(27,
     1,
     'surg',
     'include',
     '35.61',
     '35.61',
     'exact',
     ''),
(27,
     1,
     'surg',
     'include',
     '35.71',
     '35.71',
     'exact',
     ''),
(28,
     1,
     'surg',
     'include',
     '35.05',
     '35.05',
     'exact',
     ''),
(28,
     1,
     'surg',
     'include',
     '35.06',
     '35.06',
     'exact',
     ''),
(28,
     1,
     'surg',
     'include',
     '35.21',
     '35.21',
     'exact',
     ''),
(28,
     1,
     'surg',
     'include',
     '35.22',
     '35.22',
     'exact',
     ''),
(29,
     1,
     'dx_pri',
     'include',
     'C50*',
     'C50*',
     'exact',
     ''),
(30,
     1,
     'surg',
     'include',
     '36.1',
     '36.1',
     'exact',
     ''),
(31,
     1,
     'dx_pri',
     'include',
     'C18',
     'C18',
     'exact',
     ''),
(
32,
1,
'dx_pri',
'include',
'E10.300x053+H36.0*',
'E10.300X053',
'exact',
''
),
(
32,
1,
'dx_pri',
'include',
'E10.300x053+H36.0*',
'H36.0*',
'exact',
''
),
(
32,
1,
'dx_pri',
'include',
'E11.300x053+H36.0*',
'E11.300X053',
'exact',
''
),
(
32,
1,
'dx_pri',
'include',
'E11.300x053+H36.0*',
'H36.0*',
'exact',
''
),
(
32,
1,
'dx_pri',
'include',
'E14.300x053+H36.0*',
'E14.300X053',
'exact',
''
),
(
32,
1,
'dx_pri',
'include',
'E14.300x053+H36.0*',
'H36.0*',
'exact',
''
),
(
32,
1,
'dx_pri',
'include',
'H33.0-H33.5',
'H33.0',
'range',
'H33.5'
),
(
32,
1,
'dx_pri',
'include',
'H59.800x009',
'H59.800X009',
'exact',
''
),
(
32,
1,
'dx_pri',
'include',
'H59.800x010',
'H59.800X010',
'exact',
''
),
(33,
     1,
     'surg',
     'include',
     '74.0',
     '74.0',
     'exact',
     ''),
(33,
     1,
     'surg',
     'include',
     '74.1',
     '74.1',
     'exact',
     ''),
(33,
     1,
     'surg',
     'include',
     '74.2',
     '74.2',
     'exact',
     ''),
(33,
     1,
     'surg',
     'include',
     '74.4',
     '74.4',
     'exact',
     ''),
(33,
     1,
     'surg',
     'include',
     '74.99',
     '74.99',
     'exact',
     ''),
(34,
     1,
     'dx_pri',
     'include',
     'C53*',
     'C53*',
     'exact',
     ''),
(
35,
1,
'dx_pri',
'include',
'Q65.0-Q65.6',
'Q65.0',
'range',
'Q65.6'
),
(
35,
1,
'dx_pri',
'include',
'Q65.8',
'Q65.8',
'exact',
''
),
(
35,
1,
'dx_pri',
'include',
'Q65.9',
'Q65.9',
'exact',
''
),
(36,
     1,
     'surg',
     'include',
     '23.5',
     '23.5',
     'exact',
     ''),
(36,
     1,
     'surg',
     'include',
     '23.6',
     '23.6',
     'exact',
     ''),
(36,
     1,
     'surg',
     'include',
     '76.09',
     '76.09',
     'exact',
     ''),
(36,
     1,
     'surg',
     'include',
     '76.91',
     '76.91',
     'exact',
     ''),
(36,
     1,
     'surg',
     'include',
     '76.92',
     '76.92',
     'exact',
     ''),
(36,
     1,
     'surg',
     'include',
     '22.79',
     '22.79',
     'exact',
     ''),
(37,
     1,
     'dx_pri',
     'include',
     'O00*',
     'O00*',
     'exact',
     ''),
(38,
     1,
     'surg',
     'include',
     '39.71',
     '39.71',
     'exact',
     ''),
(38,
     1,
     'surg',
     'include',
     '39.73',
     '39.73',
     'exact',
     ''),
(38,
     1,
     'surg',
     'include',
     '39.78',
     '39.78',
     'exact',
     ''),
(39,
     1,
     'dx_pri',
     'include',
     'C16*',
     'C16*',
     'exact',
     ''),
(40,
     1,
     'dx_pri',
     'include',
     'C71',
     'C71',
     'exact',
     ''),
(41,
     1,
     'dx_pri',
     'include',
     'C34*',
     'C34*',
     'exact',
     ''),
(
42,
1,
'dx_pri',
'include',
'C70.0',
'C70.0',
'exact',
''
),
(
42,
1,
'dx_pri',
'include',
'C70.9',
'C70.9',
'exact',
''
),
(
42,
1,
'dx_pri',
'include',
'D32.0',
'D32.0',
'exact',
''
),
(
42,
1,
'dx_pri',
'include',
'D32.9',
'D32.9',
'exact',
''
),
(
42,
1,
'dx_pri',
'include',
'D42.0',
'D42.0',
'exact',
''
),
(
42,
1,
'dx_pri',
'include',
'D42.9',
'D42.9',
'exact',
''
),
(43,
     1,
     'surg',
     'include',
     '35.23',
     '35.23',
     'exact',
     ''),
(43,
     1,
     'surg',
     'include',
     '35.24',
     '35.24',
     'exact',
     ''),
(
43,
1,
'surg',
'include',
'35.9700x001',
'35.9700X001',
'exact',
''
),
(
43,
1,
'surg',
'include',
'35.9700x002',
'35.9700X002',
'exact',
''
),
(
44,
1,
'dx_pri',
'include',
'H40.2',
'H40.2',
'exact',
''
),
(
45,
1,
'dx_pri',
'include',
'D11.0',
'D11.0',
'exact',
''
),
(45,
     1,
     'dx_pri',
     'include',
     'C07',
     'C07',
     'exact',
     ''),
(
46,
1,
'dx_pri',
'include',
'D35.2',
'D35.2',
'exact',
''
),
(
46,
1,
'dx_pri',
'include',
'C75.1',
'C75.1',
'exact',
''
),
(
46,
1,
'dx_pri',
'include',
'D44.3',
'D44.3',
'exact',
''
),
(
46,
1,
'dx_pri',
'include',
'E22.0',
'E22.0',
'exact',
''
),
(
46,
1,
'dx_pri',
'include',
'E23.6',
'E23.6',
'exact',
''
),
(47,
     1,
     'dx_pri',
     'include',
     'C73*',
     'C73*',
     'exact',
     ''),
(48,
     1,
     'surg',
     'include',
     '00.7',
     '00.7',
     'exact',
     ''),
(
48,
1,
'surg',
'include',
'81.51-81.53',
'81.51',
'range',
'81.53'
),
(
49,
1,
'surg',
'include',
'00.80-00.84',
'00.80',
'range',
'00.84'
),
(49,
     1,
     'surg',
     'include',
     '81.54',
     '81.54',
     'exact',
     ''),
(49,
     1,
     'surg',
     'include',
     '81.55',
     '81.55',
     'exact',
     ''),
(50,
     1,
     'dx_pri',
     'include',
     'D34',
     'D34',
     'exact',
     ''),
(
50,
1,
'dx_pri',
'include',
'E04.0',
'E04.0',
'exact',
''
),
(
50,
1,
'dx_pri',
'include',
'E04.1',
'E04.1',
'exact',
''
),
(
50,
1,
'dx_pri',
'include',
'E04.2',
'E04.2',
'exact',
''
),
(
50,
1,
'dx_pri',
'include',
'E04.9',
'E04.9',
'exact',
''
),
(50,
     1,
     'dx_any',
     'exclude',
     'C73',
     'C73',
     'exact',
     ''),
(
50,
1,
'dx_any',
'exclude',
'C79.805',
'C79.805',
'exact',
''
),
(
50,
1,
'dx_any',
'exclude',
'C85.900x036',
'C85.900X036',
'exact',
''
),
(51,
     1,
     'dx_pri',
     'include',
     'C01',
     'C01',
     'exact',
     ''),
(51,
     1,
     'dx_pri',
     'include',
     'C02',
     'C02',
     'exact',
     ''),
(52,
     1,
     'dx_pri',
     'include',
     'D25*',
     'D25*',
     'exact',
     ''),
(53,
     1,
     'surg',
     'include',
     '35.53',
     '35.53',
     'exact',
     ''),
(53,
     1,
     'surg',
     'include',
     '35.55',
     '35.55',
     'exact',
     ''),
(53,
     1,
     'surg',
     'include',
     '35.62',
     '35.62',
     'exact',
     ''),
(53,
     1,
     'surg',
     'include',
     '35.72',
     '35.72',
     'exact',
     '');
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_enc_rule_meta;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_enc_rule_meta (
rule_id int,
target_flag varchar(64),
target_table varchar(16),
skip_flag varchar(8),
skip_reason varchar(256)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_enc_rule_meta (
rule_id,
target_flag,
target_table,
skip_flag,
skip_reason
)
VALUES
(1,
     'ADM_AECOPD_FLAG',
     'enc',
     '0',
     ''),
(2,
     'ADM_AF_FLAG',
     'enc',
     '0',
     ''),
(3,
     'ADM_STEMI_FLAG',
     'enc',
     '0',
     ''),
(4,
     'STG_APL_INIT_TX_FLAG',
     'enc',
     '0',
     ''),
(5,
     'STG_ALL_INIT_TX_FLAG',
     'enc',
     '0',
     ''),
(6,
     'ADM_CAP_FLAG',
     'enc',
     '0',
     ''),
(7,
     'ADM_CAP2_FLAG',
     'enc',
     '0',
     ''),
(8,
     'ADM_CAC_FLAG',
     'enc',
     '0',
     ''),
(9,
     'ADM_CAC2_FLAG',
     'enc',
     '0',
     ''),
(10,
     'ADM_CSE_FLAG',
     'enc',
     '0',
     ''),
(11,
     'ADM_DKD_FLAG',
     'enc',
     '0',
     ''),
(12,
     'ADM_HF_FLAG',
     'enc',
     '0',
     ''),
(13,
     'STG_HBV_BLOCK_FLAG',
     'enc',
     '0',
     ''),
(14,
     'ADM_ICH_FLAG',
     'enc',
     '0',
     ''),
(15,
     'ADM_STK_FLAG',
     'enc',
     '0',
     ''),
(16,
     'ADM_PD_FLAG',
     'enc',
     '0',
     ''),
(17,
     'ADM_HBIPS_FLAG',
     'enc',
     '0',
     ''),
(18,
     'STG_SAP_INIT_TX_FLAG',
     'enc',
     '0',
     ''),
(19,
     'STG_SEPSIS_FLAG',
     'enc',
     '0',
     ''),
(20,
     'ADM_TIA_FLAG',
     'enc',
     '0',
     ''),
(21,
     'STG_ESRD_HD_FLAG',
     'enc',
     '0',
     ''),
(22,
     'STG_ESRD_PD_FLAG',
     'enc',
     '0',
     ''),
(23,
     'SQC_PIP_FLAG',
     'enc',
     '0',
     ''),
(24,
     'SQC_VTE_FLAG',
     'enc',
     '0',
     ''),
(25,
     'SQC_VTE_FLAG',
     'enc',
     '0',
     ''),
(26,
     'SURG_ASAH_FLAG',
     'surg',
     '0',
     ''),
(27,
     'SURG_ASD_FLAG',
     'surg',
     '0',
     ''),
(28,
     'SURG_AVR_FLAG',
     'surg',
     '0',
     ''),
(29,
     'SURG_BC_FLAG',
     'surg',
     '0',
     ''),
(30,
     'SURG_CABG_FLAG',
     'surg',
     '0',
     ''),
(31,
     'SURG_CC_FLAG',
     'surg',
     '0',
     ''),
(32,
     'SURG_RD_FLAG',
     'surg',
     '0',
     ''),
(33,
     'SURG_CS_FLAG',
     'surg',
     '0',
     ''),
(34,
     'SURG_COC_FLAG',
     'surg',
     '0',
     ''),
(35,
     'SURG_DDH_FLAG',
     'surg',
     '0',
     ''),
(36,
     'SURG_OIT_FLAG',
     'surg',
     '0',
     ''),
(37,
     'SURG_EP_FLAG',
     'surg',
     '0',
     ''),
(38,
     'SURG_EVAR_FLAG',
     'surg',
     '0',
     ''),
(39,
     'SURG_GC_FLAG',
     'surg',
     '0',
     ''),
(40,
     'SURG_GLI_FLAG',
     'surg',
     '0',
     ''),
(41,
     'SURG_LC_FLAG',
     'surg',
     '0',
     ''),
(42,
     'SURG_MEN_FLAG',
     'surg',
     '0',
     ''),
(43,
     'SURG_MVR_FLAG',
     'surg',
     '0',
     ''),
(44,
     'SURG_PACG_FLAG',
     'surg',
     '0',
     ''),
(45,
     'SURG_PT_FLAG',
     'surg',
     '0',
     ''),
(46,
     'SURG_PA_FLAG',
     'surg',
     '0',
     ''),
(47,
     'SURG_TC_FLAG',
     'surg',
     '0',
     ''),
(48,
     'SURG_THR_FLAG',
     'surg',
     '0',
     ''),
(49,
     'SURG_TKR_FLAG',
     'surg',
     '0',
     ''),
(50,
     'SURG_TN_FLAG',
     'surg',
     '0',
     ''),
(51,
     'SURG_TCSS_FLAG',
     'surg',
     '0',
     ''),
(52,
     'SURG_UM_FLAG',
     'surg',
     '0',
     ''),
(53,
     'SURG_VSD_FLAG',
     'surg',
     '0',
     '');
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_enc_main;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_enc_main (
ENCOUNTER_ID varchar(64),
SOURCE_ENCOUNTER_ID numeric,
SOURCE_HOSPITAL_SOID numeric,
PERSON_ID numeric,
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
HOSPITAL_AREA_ID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_enc_main (
ENCOUNTER_ID,
SOURCE_ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
PERSON_ID,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
HOSPITAL_AREA_ID,
SYS_SOID
)
SELECT
DISTINCT CAST(ie.encounter_id AS VARCHAR),
ie.encounter_id,
ie.hospital_soid,
ie.person_id,
CAST(COALESCE(org.id,
     '1') AS VARCHAR),
CAST(hos.id AS VARCHAR),
CAST(ie.source_hospital_area_id AS VARCHAR),
'WIN60'
FROM
ods_win60.inpatient_encounter ie
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx ON dx.encounter_id = ie.encounter_id
AND dx.hospital_soid = ie.hospital_soid
LEFT JOIN ods_wn_sm.th_busi_operation_info op ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.discharged_from_hospital_at IS NOT NULL
AND COALESCE(ie.is_del,
     0) = 0
AND (
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
);
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_enc_dx_raw;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_enc_dx_raw (
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
code_norm varchar(128),
dx_scope varchar(16)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_enc_dx_raw
SELECT
DISTINCT m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
UPPER(
REPLACE(TRIM(CAST(dx.diagnosis_no AS VARCHAR)),
     ' ',
     '')
),
CASE
WHEN dx.diagnosis_pri_sec_code = 98451 
THEN 'dx_pri'
ELSE 'dx_any'
END
FROM
tmp.tmp_inp_qctag_sg_dise_enc_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON dx.encounter_id = m.SOURCE_ENCOUNTER_ID
AND dx.hospital_soid = m.SOURCE_HOSPITAL_SOID
WHERE
COALESCE(dx.is_del,
     0) = 0
AND COALESCE(CAST(dx.diagnosis_no AS VARCHAR),
     '') <> '';
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_enc_surg_raw;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_enc_surg_raw (
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
code_norm varchar(128)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_enc_surg_raw
SELECT
DISTINCT m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
UPPER(
REPLACE(TRIM(CAST(op.designedoptcode AS VARCHAR)),
     ' ',
     '')
)
FROM
tmp.tmp_inp_qctag_sg_dise_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie ON ie.encounter_id = m.SOURCE_ENCOUNTER_ID
AND ie.hospital_soid = m.SOURCE_HOSPITAL_SOID
INNER JOIN ods_wn_sm.th_busi_operation_info op ON ie.inpat_enc_reg_seq_no = op.inhospitalno
WHERE
COALESCE(op.lake_del_flag,
     0) = 0
AND COALESCE(CAST(op.designedoptcode AS VARCHAR),
     '') <> '';
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_enc_code_hit;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_enc_code_hit (
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
rule_id int,
branch_id int,
group_key varchar(32),
polarity varchar(16)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_enc_code_hit
SELECT
DISTINCT d.ENCOUNTER_ID,
d.HOSP_SCOPE_SOID,
d.SYS_SOID,
rc.rule_id,
rc.branch_id,
rc.group_key,
rc.polarity
FROM
tmp.tmp_inp_qctag_sg_dise_enc_dx_raw d
INNER JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_code rc ON rc.group_key = 'dx_any'
AND rc.polarity = 'include'
WHERE
(
(
rc.match_kind = 'exact'
AND d.code_norm = rc.code_norm
)
OR (
rc.match_kind = 'prefix'
AND d.code_norm LIKE rc.code_norm || '%'
)
OR (
rc.match_kind = 'range'
AND (
(
d.code_norm >= rc.code_norm
AND d.code_norm <= rc.range_end
)
OR d.code_norm LIKE rc.code_norm || '%'
)
)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_enc_code_hit
SELECT
DISTINCT d.ENCOUNTER_ID,
d.HOSP_SCOPE_SOID,
d.SYS_SOID,
rc.rule_id,
rc.branch_id,
rc.group_key,
rc.polarity
FROM
tmp.tmp_inp_qctag_sg_dise_enc_dx_raw d
INNER JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_code rc ON rc.group_key = 'dx_pri'
AND rc.polarity = 'include'
WHERE
d.dx_scope = 'dx_pri'
AND (
(
rc.match_kind = 'exact'
AND d.code_norm = rc.code_norm
)
OR (
rc.match_kind = 'prefix'
AND d.code_norm LIKE rc.code_norm || '%'
)
OR (
rc.match_kind = 'range'
AND (
(
d.code_norm >= rc.code_norm
AND d.code_norm <= rc.range_end
)
OR d.code_norm LIKE rc.code_norm || '%'
)
)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_enc_code_hit
SELECT
DISTINCT d.ENCOUNTER_ID,
d.HOSP_SCOPE_SOID,
d.SYS_SOID,
rc.rule_id,
rc.branch_id,
rc.group_key,
rc.polarity
FROM
tmp.tmp_inp_qctag_sg_dise_enc_dx_raw d
INNER JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_code rc ON rc.group_key = 'dx_sec'
AND rc.polarity = 'include'
WHERE
d.dx_scope = 'dx_any'
AND (
(
rc.match_kind = 'exact'
AND d.code_norm = rc.code_norm
)
OR (
rc.match_kind = 'prefix'
AND d.code_norm LIKE rc.code_norm || '%'
)
OR (
rc.match_kind = 'range'
AND (
(
d.code_norm >= rc.code_norm
AND d.code_norm <= rc.range_end
)
OR d.code_norm LIKE rc.code_norm || '%'
)
)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_enc_code_hit
SELECT
DISTINCT s.ENCOUNTER_ID,
s.HOSP_SCOPE_SOID,
s.SYS_SOID,
rc.rule_id,
rc.branch_id,
rc.group_key,
rc.polarity
FROM
tmp.tmp_inp_qctag_sg_dise_enc_surg_raw s
INNER JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_code rc ON rc.group_key = 'surg'
AND rc.polarity = 'include'
WHERE
(
(
rc.match_kind = 'exact'
AND s.code_norm = rc.code_norm
)
OR (
rc.match_kind = 'prefix'
AND s.code_norm LIKE rc.code_norm || '%'
)
OR (
rc.match_kind = 'range'
AND (
(
s.code_norm >= rc.code_norm
AND s.code_norm <= rc.range_end
)
OR s.code_norm LIKE rc.code_norm || '%'
)
)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_enc_code_hit
SELECT
DISTINCT s.ENCOUNTER_ID,
s.HOSP_SCOPE_SOID,
s.SYS_SOID,
rc.rule_id,
rc.branch_id,
rc.group_key,
rc.polarity
FROM
tmp.tmp_inp_qctag_sg_dise_enc_surg_raw s
INNER JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_code rc ON rc.group_key = 'proc'
AND rc.polarity = 'include'
WHERE
(
(
rc.match_kind = 'exact'
AND s.code_norm = rc.code_norm
)
OR (
rc.match_kind = 'prefix'
AND s.code_norm LIKE rc.code_norm || '%'
)
OR (
rc.match_kind = 'range'
AND (
(
s.code_norm >= rc.code_norm
AND s.code_norm <= rc.range_end
)
OR s.code_norm LIKE rc.code_norm || '%'
)
)
);
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_enc_rule_hit;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_enc_rule_hit (
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
rule_id int,
target_flag varchar(64),
rule_ok int
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_enc_rule_hit
SELECT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
rm.rule_id,
rm.target_flag,
CASE
WHEN MAX(
CASE
WHEN h.ENCOUNTER_ID IS NOT NULL 
THEN 1
ELSE 0
END
) = 1 
THEN 1
ELSE 0
END
FROM
tmp.tmp_inp_qctag_sg_dise_enc_main m
INNER JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_meta rm ON rm.skip_flag = '0'
AND rm.target_table = 'enc'
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_code_hit h ON h.ENCOUNTER_ID = m.ENCOUNTER_ID
AND h.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND h.SYS_SOID = m.SYS_SOID
AND h.rule_id = rm.rule_id
AND h.polarity = 'include'
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
rm.rule_id,
rm.target_flag;
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_enc_op_elective;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_enc_op_elective (
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
elective_hit int
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_enc_op_elective
SELECT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
MAX(
CASE
WHEN COALESCE(op.emergency,
     0) = 0 
THEN 1
ELSE 0
END
)
FROM
tmp.tmp_inp_qctag_sg_dise_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie ON ie.encounter_id = m.SOURCE_ENCOUNTER_ID
AND ie.hospital_soid = m.SOURCE_HOSPITAL_SOID
INNER JOIN ods_wn_sm.th_busi_operation_info op ON ie.inpat_enc_reg_seq_no = op.inhospitalno
WHERE
COALESCE(op.lake_del_flag,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID;
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_enc_op_compl;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_enc_op_compl (
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
compl_hit int
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_enc_op_compl
SELECT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
MAX(
CASE
WHEN dx.diagnosis_no LIKE 'T81%'
OR dx.diagnosis_no LIKE 'T88%'
OR dx.diagnosis_no LIKE 'J95%' 
THEN 1
ELSE 0
END
)
FROM
tmp.tmp_inp_qctag_sg_dise_enc_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON dx.encounter_id = m.SOURCE_ENCOUNTER_ID
AND dx.hospital_soid = m.SOURCE_HOSPITAL_SOID
WHERE
COALESCE(dx.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID;
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_enc_cost;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_enc_cost (
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
total_cost numeric(19,
     4)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_enc_cost (ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
     total_cost)
SELECT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
SUM(COALESCE(bill.aggregate_amount,
     0)) AS total_cost
FROM
tmp.tmp_inp_qctag_sg_dise_enc_main m
LEFT JOIN ods_win60.inpatient_bill bill ON bill.encounter_id = m.SOURCE_ENCOUNTER_ID
AND bill.hospital_soid = m.SOURCE_HOSPITAL_SOID
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID;
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_enc_tags;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_enc_tags (
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
AGE_GE18Y_FLAG varchar(8),
AGE_GE2Y_LT18M_FLAG varchar(8),
DDH_CHILD_FLAG varchar(8),
ICU_VTE_HIGH_RISK_FLAG varchar(8),
VALID_CASE_FLAG varchar(8),
OPER_SCHED_FLAG varchar(8),
OPER_CMPL_FLAG varchar(8),
DEATH_FLAG varchar(8),
INP_DAY_COUNT numeric(9,
     2),
ACTUAL_INPAT_DAYS numeric(9,
     2),
TOTAL_COST numeric(19,
     4),
DEATH_AT timestamp
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_enc_tags
SELECT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
CASE
WHEN EXTRACT(
YEAR
FROM
AGE(
COALESCE(ie.admitted_at,
     ie.first_admitted_to_ward_at),
CAST(ie.birth_date AS DATE)
)
) >= 18 
THEN '98175'
ELSE '98176'
END,
CASE
WHEN EXTRACT(
YEAR
FROM
AGE(
COALESCE(ie.admitted_at,
     ie.first_admitted_to_ward_at),
CAST(ie.birth_date AS DATE)
)
) >= 2
AND EXTRACT(
YEAR
FROM
AGE(
COALESCE(ie.admitted_at,
     ie.first_admitted_to_ward_at),
CAST(ie.birth_date AS DATE)
)
) < 18 
THEN '98175'
ELSE '98176'
END,
CASE
WHEN (
EXTRACT(
YEAR
FROM
AGE(
COALESCE(ie.admitted_at,
     ie.first_admitted_to_ward_at),
CAST(ie.birth_date AS DATE)
)
) * 12 + EXTRACT(
MONTH
FROM
AGE(
COALESCE(ie.admitted_at,
     ie.first_admitted_to_ward_at),
CAST(ie.birth_date AS DATE)
)
)
) >= 18
AND EXTRACT(
YEAR
FROM
AGE(
COALESCE(ie.admitted_at,
     ie.first_admitted_to_ward_at),
CAST(ie.birth_date AS DATE)
)
) <= 8 
THEN '98175'
ELSE '98176'
END,
'98176',
CASE
WHEN (
CASE
WHEN ie.discharged_from_ward_at IS NOT NULL
AND COALESCE(ie.admitted_at,
     ie.admitted_to_ward_at) IS NOT NULL 
THEN GREATEST(
0,
DATE(ie.discharged_from_ward_at) - DATE(COALESCE(ie.admitted_at,
     ie.admitted_to_ward_at))
):: numeric(9,
     2)
ELSE 0:: numeric(9,
     2)
END
) > 1
OR COALESCE(outcome_vs.value_no,
     '') NOT IN ('4',
     '5',
     '9') 
THEN '98175'
ELSE '98176'
END,
CASE
WHEN COALESCE(elec.elective_hit,
     0) = 1 
THEN '98175'
ELSE '98176'
END,
CASE
WHEN COALESCE(comp.compl_hit,
     0) = 1 
THEN '98175'
ELSE '98176'
END,
CASE
WHEN COALESCE(outcome_vs.value_no,
     '') = '5' 
THEN '98175'
ELSE '98176'
END,
(
CASE
WHEN ie.discharged_from_ward_at IS NOT NULL
AND COALESCE(ie.admitted_at,
     ie.admitted_to_ward_at) IS NOT NULL 
THEN GREATEST(
0,
DATE(ie.discharged_from_ward_at) - DATE(COALESCE(ie.admitted_at,
     ie.admitted_to_ward_at))
):: numeric(9,
     2)
ELSE 0:: numeric(9,
     2)
END
),
(
CASE
WHEN ie.discharged_from_ward_at IS NOT NULL
AND COALESCE(ie.admitted_at,
     ie.admitted_to_ward_at) IS NOT NULL 
THEN GREATEST(
0,
DATE(ie.discharged_from_ward_at) - DATE(COALESCE(ie.admitted_at,
     ie.admitted_to_ward_at))
):: numeric(9,
     2)
ELSE 0:: numeric(9,
     2)
END
),
COALESCE(cost.total_cost,
     0),
CASE
WHEN COALESCE(outcome_vs.value_no,
     '') = '5' 
THEN ie.discharged_from_hospital_at
END
FROM
tmp.tmp_inp_qctag_sg_dise_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie ON ie.encounter_id = m.SOURCE_ENCOUNTER_ID
AND ie.hospital_soid = m.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_cost cost ON cost.ENCOUNTER_ID = m.ENCOUNTER_ID
AND cost.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND cost.SYS_SOID = m.SYS_SOID
LEFT JOIN public.value_set outcome_vs ON CAST(ie.discharge_outcome_code AS VARCHAR) = outcome_vs.value_id
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_op_elective elec ON elec.ENCOUNTER_ID = m.ENCOUNTER_ID
AND elec.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND elec.SYS_SOID = m.SYS_SOID
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_op_compl comp ON comp.ENCOUNTER_ID = m.ENCOUNTER_ID
AND comp.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND comp.SYS_SOID = m.SYS_SOID;
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_enc_final;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_enc_final (
ENCOUNTER_ID varchar(128),
ENCOUNTER_TYPE_CODE varchar(128),
ENCOUNTER_TYPE_NO varchar(128),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(128),
FULL_NAME varchar(128),
BIRTH_DATE date,
ADMIT_AT timestamp,
DISCHARGE_AT timestamp,
SINGLE_DISEASE_FLAG varchar(128),
SINGLE_DISEASE_NO varchar(128),
SINGLE_DISEASE_NAME varchar(128),
JUDGE_DT timestamp,
JUDGE_METHOD_NO varchar(128),
JUDGE_METHOD_DESC varchar(128),
JUDGE_NOTE varchar(128),
ADM_STEMI_FLAG varchar(128),
ADM_HF_FLAG varchar(128),
ADM_AF_FLAG varchar(128),
ADM_STK_FLAG varchar(128),
ADM_TIA_FLAG varchar(128),
ADM_ICH_FLAG varchar(128),
ADM_CSE_FLAG varchar(128),
ADM_PD_FLAG varchar(128),
ADM_CAP_FLAG varchar(128),
ADM_CAP2_FLAG varchar(128),
ADM_AECOPD_FLAG varchar(128),
ADM_CAC_FLAG varchar(128),
ADM_CAC2_FLAG varchar(128),
ADM_AP_FLAG varchar(128),
ADM_DKD_FLAG varchar(128),
ADM_HBIPS_FLAG varchar(128),
SQC_PIP_FLAG varchar(128),
SQC_VTE_FLAG varchar(128),
STG_SEPSIS_FLAG varchar(128),
STG_ALL_FLAG varchar(128),
STG_APL_FLAG varchar(128),
STG_ESRD_HD_FLAG varchar(128),
STG_ESRD_PD_FLAG varchar(128),
STG_HBV_BLOCK_FLAG varchar(128),
VALID_CASE_FLAG varchar(128),
ICU_VTE_HIGH_RISK_FLAG varchar(128),
DDH_CHILD_FLAG varchar(128),
STG_APL_INIT_TX_FLAG varchar(128),
STG_ALL_INIT_TX_FLAG varchar(128),
STG_SAP_INIT_TX_FLAG varchar(128),
AGE_GE18Y_FLAG varchar(128),
AGE_GE2Y_LT18M_FLAG varchar(128),
INP_DAY_COUNT numeric(9,
     2),
ACTUAL_INPAT_DAYS numeric(9,
     2),
TOTAL_COST numeric(19,
     4),
DEATH_FLAG varchar(128),
DEATH_AT timestamp,
OPER_SCHED_FLAG varchar(128),
OPER_CMPL_FLAG varchar(128),
CURRENT_STATUS varchar(128),
HOSPITAL_AREA_ID varchar(128),
HOSPITAL_AREA_NO varchar(128),
HOSP_SCOPE_SOID varchar(128),
HOSPITAL_SOID varchar(128),
SYS_SOID varchar(128),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp,
SYS_DATA_SOURCE varchar(128),
IS_SYNC varchar(128),
LOCAL_CREATED_AT timestamp,
LOCAL_MODIFIED_AT timestamp,
SOURCE_TABLE_CREATED_AT varchar(128),
LOCAL_TABLE_CREATED_AT varchar(128)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_enc_final (
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
ADMIT_AT,
DISCHARGE_AT,
SINGLE_DISEASE_FLAG,
SINGLE_DISEASE_NO,
SINGLE_DISEASE_NAME,
JUDGE_DT,
JUDGE_METHOD_NO,
JUDGE_METHOD_DESC,
JUDGE_NOTE,
ADM_STEMI_FLAG,
ADM_HF_FLAG,
ADM_AF_FLAG,
ADM_STK_FLAG,
ADM_TIA_FLAG,
ADM_ICH_FLAG,
ADM_CSE_FLAG,
ADM_PD_FLAG,
ADM_CAP_FLAG,
ADM_CAP2_FLAG,
ADM_AECOPD_FLAG,
ADM_CAC_FLAG,
ADM_CAC2_FLAG,
ADM_AP_FLAG,
ADM_DKD_FLAG,
ADM_HBIPS_FLAG,
SQC_PIP_FLAG,
SQC_VTE_FLAG,
STG_SEPSIS_FLAG,
STG_ALL_FLAG,
STG_APL_FLAG,
STG_ESRD_HD_FLAG,
STG_ESRD_PD_FLAG,
STG_HBV_BLOCK_FLAG,
VALID_CASE_FLAG,
ICU_VTE_HIGH_RISK_FLAG,
DDH_CHILD_FLAG,
STG_APL_INIT_TX_FLAG,
STG_ALL_INIT_TX_FLAG,
STG_SAP_INIT_TX_FLAG,
AGE_GE18Y_FLAG,
AGE_GE2Y_LT18M_FLAG,
INP_DAY_COUNT,
ACTUAL_INPAT_DAYS,
TOTAL_COST,
DEATH_FLAG,
DEATH_AT,
OPER_SCHED_FLAG,
OPER_CMPL_FLAG,
CURRENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
CREATED_AT,
MODIFIED_AT,
SYS_DATA_SOURCE,
IS_SYNC,
LOCAL_CREATED_AT,
LOCAL_MODIFIED_AT,
SOURCE_TABLE_CREATED_AT,
LOCAL_TABLE_CREATED_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
enc_vs.value_no AS ENCOUNTER_TYPE_NO,
enc_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
CAST(ie.birth_date AS DATE) AS BIRTH_DATE,
COALESCE(ie.admitted_at,
     ie.first_admitted_to_ward_at) AS ADMIT_AT,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
'98176' AS SINGLE_DISEASE_FLAG,
CAST('NA' AS VARCHAR(32)) AS SINGLE_DISEASE_NO,
CAST('NA' AS VARCHAR(64)) AS SINGLE_DISEASE_NAME,
ie.discharged_from_hospital_at AS JUDGE_DT,
CAST('CSV_V1.5' AS VARCHAR(32)) AS JUDGE_METHOD_NO,
CAST('TERM rule seed match' AS VARCHAR(128)) AS JUDGE_METHOD_DESC,
CAST('NA' AS VARCHAR(256)) AS JUDGE_NOTE,
CASE
WHEN COALESCE(rh_3.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ADM_STEMI_FLAG,
CASE
WHEN COALESCE(rh_12.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ADM_HF_FLAG,
CASE
WHEN COALESCE(rh_2.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ADM_AF_FLAG,
CASE
WHEN COALESCE(rh_15.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ADM_STK_FLAG,
CASE
WHEN COALESCE(rh_20.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ADM_TIA_FLAG,
CASE
WHEN COALESCE(rh_14.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ADM_ICH_FLAG,
CASE
WHEN COALESCE(rh_10.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ADM_CSE_FLAG,
CASE
WHEN COALESCE(rh_16.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ADM_PD_FLAG,
CASE
WHEN COALESCE(rh_6.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ADM_CAP_FLAG,
CASE
WHEN COALESCE(rh_7.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ADM_CAP2_FLAG,
CASE
WHEN COALESCE(rh_1.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ADM_AECOPD_FLAG,
CASE
WHEN COALESCE(rh_8.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ADM_CAC_FLAG,
CASE
WHEN COALESCE(rh_9.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ADM_CAC2_FLAG,
CASE
WHEN COALESCE(rh_18.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ADM_AP_FLAG,
CASE
WHEN COALESCE(rh_11.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ADM_DKD_FLAG,
CASE
WHEN COALESCE(rh_17.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ADM_HBIPS_FLAG,
CASE
WHEN COALESCE(rh_23.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SQC_PIP_FLAG,
CASE
WHEN COALESCE(rh_24.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SQC_VTE_FLAG,
CASE
WHEN COALESCE(rh_19.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS STG_SEPSIS_FLAG,
CASE
WHEN COALESCE(rh_5.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS STG_ALL_FLAG,
CASE
WHEN COALESCE(rh_4.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS STG_APL_FLAG,
CASE
WHEN COALESCE(rh_21.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS STG_ESRD_HD_FLAG,
CASE
WHEN COALESCE(rh_22.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS STG_ESRD_PD_FLAG,
CASE
WHEN COALESCE(rh_13.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS STG_HBV_BLOCK_FLAG,
COALESCE(tg.VALID_CASE_FLAG,
     '98176') AS VALID_CASE_FLAG,
COALESCE(tg.ICU_VTE_HIGH_RISK_FLAG,
     '98176') AS ICU_VTE_HIGH_RISK_FLAG,
COALESCE(tg.DDH_CHILD_FLAG,
     '98176') AS DDH_CHILD_FLAG,
CASE
WHEN COALESCE(rh_4.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS STG_APL_INIT_TX_FLAG,
CASE
WHEN COALESCE(rh_5.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS STG_ALL_INIT_TX_FLAG,
CASE
WHEN COALESCE(rh_18.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS STG_SAP_INIT_TX_FLAG,
COALESCE(tg.AGE_GE18Y_FLAG,
     '98176') AS AGE_GE18Y_FLAG,
COALESCE(tg.AGE_GE2Y_LT18M_FLAG,
     '98176') AS AGE_GE2Y_LT18M_FLAG,
COALESCE(tg.INP_DAY_COUNT,
     0) AS INP_DAY_COUNT,
COALESCE(tg.ACTUAL_INPAT_DAYS,
     tg.INP_DAY_COUNT,
     0) AS ACTUAL_INPAT_DAYS,
COALESCE(tg.TOTAL_COST,
     0) AS TOTAL_COST,
COALESCE(tg.DEATH_FLAG,
     '98176') AS DEATH_FLAG,
tg.DEATH_AT AS DEATH_AT,
COALESCE(tg.OPER_SCHED_FLAG,
     '98176') AS OPER_SCHED_FLAG,
COALESCE(tg.OPER_CMPL_FLAG,
     '98176') AS OPER_CMPL_FLAG,
CAST('active' AS VARCHAR(64)) AS CURRENT_STATUS,
m.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
hos.code AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
CURRENT_TIMESTAMP AS CREATED_AT,
CURRENT_TIMESTAMP AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CURRENT_TIMESTAMP AS LOCAL_CREATED_AT,
CURRENT_TIMESTAMP AS LOCAL_MODIFIED_AT,
CAST(ie.lake_modified_at AS VARCHAR(64)) AS SOURCE_TABLE_CREATED_AT,
CAST(ie.lake_modified_at AS VARCHAR(64)) AS LOCAL_TABLE_CREATED_AT
FROM
tmp.tmp_inp_qctag_sg_dise_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie ON ie.encounter_id = m.SOURCE_ENCOUNTER_ID
AND ie.hospital_soid = m.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_tags tg ON tg.ENCOUNTER_ID = m.ENCOUNTER_ID
AND tg.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND tg.SYS_SOID = m.SYS_SOID
LEFT JOIN public.value_set enc_vs ON CAST(ie.encounter_type_code AS VARCHAR) = enc_vs.value_id
LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_1 ON rh_1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_1.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_1.SYS_SOID = m.SYS_SOID
AND rh_1.rule_id = 1
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_2 ON rh_2.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_2.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_2.SYS_SOID = m.SYS_SOID
AND rh_2.rule_id = 2
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_3 ON rh_3.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_3.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_3.SYS_SOID = m.SYS_SOID
AND rh_3.rule_id = 3
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_4 ON rh_4.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_4.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_4.SYS_SOID = m.SYS_SOID
AND rh_4.rule_id = 4
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_5 ON rh_5.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_5.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_5.SYS_SOID = m.SYS_SOID
AND rh_5.rule_id = 5
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_6 ON rh_6.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_6.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_6.SYS_SOID = m.SYS_SOID
AND rh_6.rule_id = 6
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_7 ON rh_7.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_7.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_7.SYS_SOID = m.SYS_SOID
AND rh_7.rule_id = 7
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_8 ON rh_8.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_8.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_8.SYS_SOID = m.SYS_SOID
AND rh_8.rule_id = 8
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_9 ON rh_9.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_9.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_9.SYS_SOID = m.SYS_SOID
AND rh_9.rule_id = 9
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_10 ON rh_10.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_10.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_10.SYS_SOID = m.SYS_SOID
AND rh_10.rule_id = 10
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_11 ON rh_11.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_11.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_11.SYS_SOID = m.SYS_SOID
AND rh_11.rule_id = 11
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_12 ON rh_12.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_12.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_12.SYS_SOID = m.SYS_SOID
AND rh_12.rule_id = 12
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_13 ON rh_13.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_13.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_13.SYS_SOID = m.SYS_SOID
AND rh_13.rule_id = 13
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_14 ON rh_14.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_14.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_14.SYS_SOID = m.SYS_SOID
AND rh_14.rule_id = 14
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_15 ON rh_15.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_15.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_15.SYS_SOID = m.SYS_SOID
AND rh_15.rule_id = 15
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_16 ON rh_16.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_16.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_16.SYS_SOID = m.SYS_SOID
AND rh_16.rule_id = 16
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_17 ON rh_17.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_17.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_17.SYS_SOID = m.SYS_SOID
AND rh_17.rule_id = 17
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_18 ON rh_18.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_18.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_18.SYS_SOID = m.SYS_SOID
AND rh_18.rule_id = 18
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_19 ON rh_19.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_19.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_19.SYS_SOID = m.SYS_SOID
AND rh_19.rule_id = 19
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_20 ON rh_20.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_20.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_20.SYS_SOID = m.SYS_SOID
AND rh_20.rule_id = 20
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_21 ON rh_21.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_21.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_21.SYS_SOID = m.SYS_SOID
AND rh_21.rule_id = 21
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_22 ON rh_22.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_22.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_22.SYS_SOID = m.SYS_SOID
AND rh_22.rule_id = 22
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_23 ON rh_23.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_23.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_23.SYS_SOID = m.SYS_SOID
AND rh_23.rule_id = 23
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_24 ON rh_24.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_24.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_24.SYS_SOID = m.SYS_SOID
AND rh_24.rule_id = 24
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_enc_rule_hit rh_25 ON rh_25.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_25.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_25.SYS_SOID = m.SYS_SOID
AND rh_25.rule_id = 25;
DELETE 
FROM
public.INP_QCTAG_SG_DISE_ENC tgt USING tmp.tmp_inp_qctag_sg_dise_enc_final src
WHERE
tgt.ENCOUNTER_ID = src.ENCOUNTER_ID
AND tgt.HOSP_SCOPE_SOID = src.HOSP_SCOPE_SOID
AND tgt.SYS_SOID = src.SYS_SOID;
INSERT INTO
public.INP_QCTAG_SG_DISE_ENC (
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
ADMIT_AT,
DISCHARGE_AT,
SINGLE_DISEASE_FLAG,
SINGLE_DISEASE_NO,
SINGLE_DISEASE_NAME,
JUDGE_DT,
JUDGE_METHOD_NO,
JUDGE_METHOD_DESC,
JUDGE_NOTE,
ADM_STEMI_FLAG,
ADM_HF_FLAG,
ADM_AF_FLAG,
ADM_STK_FLAG,
ADM_TIA_FLAG,
ADM_ICH_FLAG,
ADM_CSE_FLAG,
ADM_PD_FLAG,
ADM_CAP_FLAG,
ADM_CAP2_FLAG,
ADM_AECOPD_FLAG,
ADM_CAC_FLAG,
ADM_CAC2_FLAG,
ADM_AP_FLAG,
ADM_DKD_FLAG,
ADM_HBIPS_FLAG,
SQC_PIP_FLAG,
SQC_VTE_FLAG,
STG_SEPSIS_FLAG,
STG_ALL_FLAG,
STG_APL_FLAG,
STG_ESRD_HD_FLAG,
STG_ESRD_PD_FLAG,
STG_HBV_BLOCK_FLAG,
VALID_CASE_FLAG,
ICU_VTE_HIGH_RISK_FLAG,
DDH_CHILD_FLAG,
STG_APL_INIT_TX_FLAG,
STG_ALL_INIT_TX_FLAG,
STG_SAP_INIT_TX_FLAG,
AGE_GE18Y_FLAG,
AGE_GE2Y_LT18M_FLAG,
INP_DAY_COUNT,
ACTUAL_INPAT_DAYS,
TOTAL_COST,
DEATH_FLAG,
DEATH_AT,
OPER_SCHED_FLAG,
OPER_CMPL_FLAG,
CURRENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
CREATED_AT,
MODIFIED_AT,
SYS_DATA_SOURCE,
IS_SYNC,
LOCAL_CREATED_AT,
LOCAL_MODIFIED_AT,
SOURCE_TABLE_CREATED_AT,
LOCAL_TABLE_CREATED_AT
)
SELECT
src.ENCOUNTER_ID,
src.ENCOUNTER_TYPE_CODE,
src.ENCOUNTER_TYPE_NO,
src.ENCOUNTER_TYPE_NAME,
src.PERSON_ID,
src.FULL_NAME,
CAST(src.BIRTH_DATE AS DATE),
CAST(src.ADMIT_AT AS TIMESTAMP),
CAST(src.DISCHARGE_AT AS TIMESTAMP),
src.SINGLE_DISEASE_FLAG,
src.SINGLE_DISEASE_NO,
src.SINGLE_DISEASE_NAME,
CAST(src.JUDGE_DT AS TIMESTAMP),
src.JUDGE_METHOD_NO,
src.JUDGE_METHOD_DESC,
src.JUDGE_NOTE,
src.ADM_STEMI_FLAG,
src.ADM_HF_FLAG,
src.ADM_AF_FLAG,
src.ADM_STK_FLAG,
src.ADM_TIA_FLAG,
src.ADM_ICH_FLAG,
src.ADM_CSE_FLAG,
src.ADM_PD_FLAG,
src.ADM_CAP_FLAG,
src.ADM_CAP2_FLAG,
src.ADM_AECOPD_FLAG,
src.ADM_CAC_FLAG,
src.ADM_CAC2_FLAG,
src.ADM_AP_FLAG,
src.ADM_DKD_FLAG,
src.ADM_HBIPS_FLAG,
src.SQC_PIP_FLAG,
src.SQC_VTE_FLAG,
src.STG_SEPSIS_FLAG,
src.STG_ALL_FLAG,
src.STG_APL_FLAG,
src.STG_ESRD_HD_FLAG,
src.STG_ESRD_PD_FLAG,
src.STG_HBV_BLOCK_FLAG,
src.VALID_CASE_FLAG,
src.ICU_VTE_HIGH_RISK_FLAG,
src.DDH_CHILD_FLAG,
src.STG_APL_INIT_TX_FLAG,
src.STG_ALL_INIT_TX_FLAG,
src.STG_SAP_INIT_TX_FLAG,
src.AGE_GE18Y_FLAG,
src.AGE_GE2Y_LT18M_FLAG,
CAST(src.INP_DAY_COUNT AS numeric(9,
     2)),
CAST(src.ACTUAL_INPAT_DAYS AS numeric(9,
     2)),
CAST(src.TOTAL_COST AS numeric(19,
     4)),
src.DEATH_FLAG,
CAST(src.DEATH_AT AS TIMESTAMP),
src.OPER_SCHED_FLAG,
src.OPER_CMPL_FLAG,
src.CURRENT_STATUS,
src.HOSPITAL_AREA_ID,
src.HOSPITAL_AREA_NO,
src.HOSP_SCOPE_SOID,
src.HOSPITAL_SOID,
src.SYS_SOID,
CAST(src.IS_DEL AS SMALLINT),
CAST(src.CREATED_AT AS TIMESTAMP),
CAST(src.MODIFIED_AT AS TIMESTAMP),
src.SYS_DATA_SOURCE,
src.IS_SYNC,
CAST(src.LOCAL_CREATED_AT AS TIMESTAMP),
CAST(src.LOCAL_MODIFIED_AT AS TIMESTAMP),
src.SOURCE_TABLE_CREATED_AT,
src.LOCAL_TABLE_CREATED_AT
FROM
tmp.tmp_inp_qctag_sg_dise_enc_final src;
```

## 子作业 2 (job529276698021888 - inp_qctag_sg_dise_surg)

目标表：PUBLIC.INP_QCTAG_SG_DISE_SURG


```sql
-- ============================================================
-- INP_QCTAG_SG_DISE_SURG 单病种 HDW 抽取脚本
-- 目标表: public.INP_QCTAG_SG_DISE_SURG
-- 源库: ods_win60 / ods_wn_sm
-- 目标库: public
-- 生成日期: 2026-10-29
-- 规则: 指标清单 TERM 物化；flag 98175/98176；主表增量 lake_modified_at
-- ============================================================
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_surg_rule_code;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_surg_rule_code (
rule_id int,
branch_id int,
group_key varchar(32),
polarity varchar(16),
code_raw varchar(2056),
code_norm varchar(2056),
match_kind varchar(16),
range_end varchar(64)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_surg_rule_code (
rule_id,
branch_id,
group_key,
polarity,
code_raw,
code_norm,
match_kind,
range_end
)
VALUES
(
1,
1,
'dx_pri',
'include',
'J44.0',
'J44.0',
'exact',
''
),
(
1,
1,
'dx_pri',
'include',
'J44.1',
'J44.1',
'exact',
''
),
(2,
     1,
     'dx_pri',
     'include',
     'I48',
     'I48',
     'exact',
     ''),
(
3,
1,
'dx_pri',
'include',
'I21.0',
'I21.0',
'exact',
''
),
(
3,
1,
'dx_pri',
'include',
'I21.1',
'I21.1',
'exact',
''
),
(
3,
1,
'dx_pri',
'include',
'I21.2',
'I21.2',
'exact',
''
),
(
3,
1,
'dx_pri',
'include',
'I21.3',
'I21.3',
'exact',
''
),
(
3,
1,
'dx_pri',
'exclude',
'I21.400',
'I21.400',
'exact',
''
),
(
3,
1,
'dx_pri',
'exclude',
'I21.400x001',
'I21.400X001',
'exact',
''
),
(
3,
1,
'dx_pri',
'exclude',
'I21.401',
'I21.401',
'exact',
''
),
(
3,
1,
'dx_pri',
'exclude',
'I21.900x001',
'I21.900X001',
'exact',
''
),
(
4,
1,
'dx_pri',
'include',
'C92.4',
'C92.4',
'exact',
''
),
(
5,
1,
'dx_pri',
'include',
'C91.0',
'C91.0',
'exact',
''
),
(
6,
1,
'dx_pri',
'include',
'J13-J16',
'J13',
'range',
'J16'
),
(6,
     1,
     'dx_pri',
     'include',
     'J18',
     'J18',
     'exact',
     ''),
(
6,
1,
'dx_sec',
'exclude',
'J95.802',
'J95.802',
'exact',
''
),
(
6,
1,
'dx_sec',
'exclude',
'J18.800x011',
'J18.800X011',
'exact',
''
),
(
7,
1,
'dx_pri',
'include',
'J13-J16',
'J13',
'range',
'J16'
),
(7,
     1,
     'dx_pri',
     'include',
     'J18',
     'J18',
     'exact',
     ''),
(
7,
1,
'dx_sec',
'exclude',
'J95.802',
'J95.802',
'exact',
''
),
(
7,
1,
'dx_sec',
'exclude',
'J18.800x011',
'J18.800X011',
'exact',
''
),
(8,
     1,
     'dx_pri',
     'include',
     'J45',
     'J45',
     'exact',
     ''),
(8,
     1,
     'dx_pri',
     'include',
     'J46',
     'J46',
     'exact',
     ''),
(9,
     1,
     'dx_pri',
     'include',
     'J45',
     'J45',
     'exact',
     ''),
(9,
     1,
     'dx_pri',
     'include',
     'J46',
     'J46',
     'exact',
     ''),
(
10,
1,
'dx_pri',
'include',
'G41.0',
'G41.0',
'exact',
''
),
(
10,
1,
'dx_pri',
'include',
'G41.8',
'G41.8',
'exact',
''
),
(
10,
1,
'dx_pri',
'include',
'G41.9',
'G41.9',
'exact',
''
),
(
11,
1,
'dx_pri',
'include',
'E10-E14',
'E10',
'range',
'E14'
),
(
11,
1,
'dx_any',
'exclude',
'C00-D48',
'C00',
'range',
'D48'
),
(
12,
1,
'dx_pri',
'include',
'I05-I09',
'I05',
'range',
'I09'
),
(
12,
1,
'dx_pri',
'include',
'I11-I13',
'I11',
'range',
'I13'
),
(
12,
1,
'dx_pri',
'include',
'I20-I21',
'I20',
'range',
'I21'
),
(
12,
1,
'dx_pri',
'include',
'I40-I41',
'I40',
'range',
'I41'
),
(
12,
1,
'dx_pri',
'include',
'I42-I43',
'I42',
'range',
'I43'
),
(12,
     2,
     'dx_pri',
     'include',
     'I50',
     'I50',
     'exact',
     ''),
(12,
     2,
     'surg',
     'exclude',
     '35-39',
     '35',
     'range',
     '39'),
(
12,
2,
'dx_any',
'exclude',
'O75.4',
'O75.4',
'exact',
''
),
(
12,
2,
'dx_any',
'exclude',
'O00-O07',
'O00',
'range',
'O07'
),
(
12,
2,
'dx_any',
'exclude',
'O08.8',
'O08.8',
'exact',
''
),
(
12,
2,
'dx_any',
'exclude',
'P29.0',
'P29.0',
'exact',
''
),
(12,
     2,
     'dx_any',
     'exclude',
     'I15',
     'I15',
     'exact',
     ''),
(
12,
2,
'dx_any',
'exclude',
'Z95.0',
'Z95.0',
'exact',
''
),
(
13,
1,
'dx_any',
'include',
'O98.4',
'O98.4',
'exact',
''
),
(
13,
1,
'dx_any',
'include',
'Z22.5',
'Z22.5',
'exact',
''
),
(13,
     1,
     'dx_any',
     'include',
     'Z37',
     'Z37',
     'exact',
     ''),
(
14,
1,
'dx_pri',
'include',
'I61.0-I61.9',
'I61.0',
'range',
'I61.9'
),
(
14,
1,
'dx_pri',
'exclude',
'I63.903',
'I63.903',
'exact',
''
),
(
15,
1,
'dx_pri',
'include',
'I63.0-I63.9',
'I63.0',
'range',
'I63.9'
),
(
15,
1,
'dx_pri',
'exclude',
'I69.3',
'I69.3',
'exact',
''
),
(
15,
1,
'dx_pri',
'exclude',
'I63.801',
'I63.801',
'exact',
''
),
(
15,
1,
'dx_pri',
'exclude',
'I63.904',
'I63.904',
'exact',
''
),
(
15,
1,
'dx_pri',
'exclude',
'I63.903',
'I63.903',
'exact',
''
),
(
16,
1,
'dx_pri',
'include',
'G20.x00',
'G20.X00',
'exact',
''
),
(
17,
1,
'dx_pri',
'include',
'F00-F99',
'F00',
'range',
'F99'
),
(
18,
1,
'dx_pri',
'include',
'K85.002',
'K85.002',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.102',
'K85.102',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.202',
'K85.202',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.302',
'K85.302',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.800x017',
'K85.800X017',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.800x018',
'K85.800X018',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.800x019',
'K85.800X019',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.813',
'K85.813',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.814',
'K85.814',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.815',
'K85.815',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.816',
'K85.816',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.817',
'K85.817',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.818',
'K85.818',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.821',
'K85.821',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.822',
'K85.822',
'exact',
''
),
(
18,
1,
'dx_pri',
'include',
'K85.902',
'K85.902',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'A02.1',
'A02.1',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'A22.7',
'A22.7',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'A32.7',
'A32.7',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'A40.0-A40.9',
'A40.0',
'range',
'A40.9'
),
(
19,
1,
'dx_pri',
'include',
'A41.0-A41.9',
'A41.0',
'range',
'A41.9'
),
(
19,
1,
'dx_pri',
'include',
'A42.70',
'A42.70',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'A54.8',
'A54.8',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'B00.701',
'B00.701',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'B37.700',
'B37.700',
'exact',
''
),
(19,
     1,
     'dx_pri',
     'include',
     'B49',
     'B49',
     'exact',
     ''),
(
19,
1,
'dx_pri',
'include',
'R57.2',
'R57.2',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'R57.8',
'R57.8',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'T80.2',
'T80.2',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'T81.40',
'T81.40',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'T81.41',
'T81.41',
'exact',
''
),
(
19,
1,
'dx_pri',
'include',
'T88.0',
'T88.0',
'exact',
''
),
(
20,
1,
'dx_pri',
'include',
'G45.0-G45.4',
'G45.0',
'range',
'G45.4'
),
(
20,
1,
'dx_pri',
'include',
'G45.8',
'G45.8',
'exact',
''
),
(
20,
1,
'dx_pri',
'include',
'G45.9',
'G45.9',
'exact',
''
),
(
20,
1,
'dx_pri',
'exclude',
'G45.004',
'G45.004',
'exact',
''
),
(
21,
1,
'dx_pri',
'include',
'N18.0',
'N18.0',
'exact',
''
),
(
22,
1,
'dx_pri',
'include',
'N18.0',
'N18.0',
'exact',
''
),
(23,
     1,
     'surg',
     'include',
     '06.12',
     '06.12',
     'exact',
     ''),
(
23,
1,
'surg',
'include',
'06.2-06.5',
'06.2',
'range',
'06.5'
),
(23,
     1,
     'surg',
     'include',
     '80.6',
     '80.6',
     'exact',
     ''),
(
23,
1,
'surg',
'include',
'13.0-13.9',
'13.0',
'range',
'13.9'
),
(
23,
1,
'surg',
'include',
'17.11-17.13',
'17.11',
'range',
'17.13'
),
(
23,
1,
'surg',
'include',
'17.21-17.24',
'17.21',
'range',
'17.24'
),
(
23,
1,
'surg',
'include',
'53.00-53.17',
'53.00',
'range',
'53.17'
),
(
23,
1,
'surg',
'include',
'85.2-85.4',
'85.2',
'range',
'85.4'
),
(23,
     1,
     'surg',
     'include',
     '38.1',
     '38.1',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '81.1',
     '81.1',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '01.24',
     '01.24',
     'exact',
     ''),
(
23,
1,
'surg',
'include',
'80.50-80.59',
'80.50',
'range',
'80.59'
),
(23,
     1,
     'surg',
     'include',
     '03.53',
     '03.53',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '21.72',
     '21.72',
     'exact',
     ''),
(
23,
1,
'surg',
'include',
'76.72-76.79',
'76.72',
'range',
'76.79'
),
(
23,
1,
'surg',
'include',
'79.31-79.39',
'79.31',
'range',
'79.39'
),
(23,
     1,
     'surg',
     'include',
     '76.94',
     '76.94',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '79.8',
     '79.8',
     'exact',
     ''),
(
23,
1,
'surg',
'include',
'78.5-78.6',
'78.5',
'range',
'78.6'
),
(
23,
1,
'surg',
'include',
'65.2-65.6',
'65.2',
'range',
'65.6'
),
(
23,
1,
'surg',
'include',
'83.11-83.14',
'83.11',
'range',
'83.14'
),
(
23,
1,
'surg',
'include',
'62.0-62.9',
'62.0',
'range',
'62.9'
),
(
23,
1,
'surg',
'include',
'64.0-64.4',
'64.0',
'range',
'64.4'
),
(23,
     1,
     'surg',
     'include',
     '64.9',
     '64.9',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '35.53',
     '35.53',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '35.55',
     '35.55',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '35.62',
     '35.62',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '35.72',
     '35.72',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '35.51',
     '35.51',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '35.52',
     '35.52',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '35.61',
     '35.61',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '35.71',
     '35.71',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '00.7',
     '00.7',
     'exact',
     ''),
(
23,
1,
'surg',
'include',
'81.51-81.53',
'81.51',
'range',
'81.53'
),
(
23,
1,
'surg',
'include',
'00.80-00.84',
'00.80',
'range',
'00.84'
),
(23,
     1,
     'surg',
     'include',
     '81.54',
     '81.54',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '81.55',
     '81.55',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '36.1',
     '36.1',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '74.0',
     '74.0',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '74.1',
     '74.1',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '74.2',
     '74.2',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '74.4',
     '74.4',
     'exact',
     ''),
(23,
     1,
     'surg',
     'include',
     '74.99',
     '74.99',
     'exact',
     ''),
(23,
     1,
     'surg',
     'exclude',
     '76.75',
     '76.75',
     'exact',
     ''),
(
24,
1,
'surg',
'include',
'35.00-35.04',
'35.00',
'range',
'35.04'
),
(
24,
1,
'surg',
'include',
'35.21-35.28',
'35.21',
'range',
'35.28'
),
(
24,
1,
'surg',
'include',
'81.01-81.08',
'81.01',
'range',
'81.08'
),
(
24,
1,
'surg',
'include',
'81.31-81.38',
'81.31',
'range',
'81.38'
),
(24,
     1,
     'surg',
     'include',
     '43.6',
     '43.6',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '43.7',
     '43.7',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '43.8',
     '43.8',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '43.9',
     '43.9',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '45.7',
     '45.7',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '48.5',
     '48.5',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '48.6',
     '48.6',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '50.3',
     '50.3',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '55.4',
     '55.4',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '55.5',
     '55.5',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '57.6',
     '57.6',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '57.7',
     '57.7',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '65.2',
     '65.2',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '65.3',
     '65.3',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '65.4',
     '65.4',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '65.5',
     '65.5',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '65.6',
     '65.6',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '68.2',
     '68.2',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '68.3',
     '68.3',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '68.4',
     '68.4',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '68.5',
     '68.5',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '68.6',
     '68.6',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '68.7',
     '68.7',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '68.8',
     '68.8',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '00.7',
     '00.7',
     'exact',
     ''),
(
24,
1,
'surg',
'include',
'81.51-81.53',
'81.51',
'range',
'81.53'
),
(
24,
1,
'surg',
'include',
'00.80-00.84',
'00.80',
'range',
'00.84'
),
(24,
     1,
     'surg',
     'include',
     '81.54',
     '81.54',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '81.55',
     '81.55',
     'exact',
     ''),
(24,
     1,
     'surg',
     'include',
     '36.1',
     '36.1',
     'exact',
     ''),
(
25,
1,
'dx_pri',
'exclude',
'I26.0',
'I26.0',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I26.9',
'I26.9',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I74.0-I74.5',
'I74.0',
'range',
'I74.5'
),
(
25,
1,
'dx_pri',
'exclude',
'I74.8',
'I74.8',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I74.9',
'I74.9',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I80.0',
'I80.0',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I80.3',
'I80.3',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I80.8',
'I80.8',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I80.9',
'I80.9',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I82.0-I82.3',
'I82.0',
'range',
'I82.3'
),
(
25,
1,
'dx_pri',
'exclude',
'I82.8',
'I82.8',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I82.9',
'I82.9',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O03.2',
'O03.2',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O03.7',
'O03.7',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O04.2',
'O04.2',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O04.7',
'O04.7',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O05.2',
'O05.2',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O05.7',
'O05.7',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O06.2',
'O06.2',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O06.7',
'O06.7',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O07.2',
'O07.2',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O07.7',
'O07.7',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O08.2',
'O08.2',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O08.7',
'O08.7',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O22.2',
'O22.2',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O22.3',
'O22.3',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O22.5',
'O22.5',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O22.8',
'O22.8',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O87.0',
'O87.0',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O87.1',
'O87.1',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O87.3',
'O87.3',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O87.8',
'O87.8',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O87.9',
'O87.9',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'O88.0-O88.3',
'O88.0',
'range',
'O88.3'
),
(
25,
1,
'dx_pri',
'exclude',
'O88.8',
'O88.8',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'I63.0-I63.8',
'I63.0',
'range',
'I63.8'
),
(
25,
1,
'dx_pri',
'exclude',
'I63.9',
'I63.9',
'exact',
''
),
(
25,
1,
'dx_pri',
'exclude',
'F00-F99',
'F00',
'range',
'F99'
),
(
25,
1,
'surg',
'exclude',
'38.0-39.9',
'38.0',
'range',
'39.9'
),
(
25,
1,
'dx_any',
'exclude',
'99.25',
'99.25',
'exact',
''
),
(25,
     1,
     'dx_any',
     'exclude',
     '92.2',
     '92.2',
     'exact',
     ''),
(
26,
1,
'dx_pri',
'include',
'I60.0-I60.9',
'I60.0',
'range',
'I60.9'
),
(
26,
1,
'dx_pri',
'include',
'I60.902+H45.0*',
'I60.902',
'exact',
''
),
(
26,
1,
'dx_pri',
'include',
'I60.902+H45.0*',
'H45.0*',
'exact',
''
),
(27,
     1,
     'surg',
     'include',
     '35.51',
     '35.51',
     'exact',
     ''),
(27,
     1,
     'surg',
     'include',
     '35.52',
     '35.52',
     'exact',
     ''),
(27,
     1,
     'surg',
     'include',
     '35.61',
     '35.61',
     'exact',
     ''),
(27,
     1,
     'surg',
     'include',
     '35.71',
     '35.71',
     'exact',
     ''),
(28,
     1,
     'surg',
     'include',
     '35.05',
     '35.05',
     'exact',
     ''),
(28,
     1,
     'surg',
     'include',
     '35.06',
     '35.06',
     'exact',
     ''),
(28,
     1,
     'surg',
     'include',
     '35.21',
     '35.21',
     'exact',
     ''),
(28,
     1,
     'surg',
     'include',
     '35.22',
     '35.22',
     'exact',
     ''),
(29,
     1,
     'dx_pri',
     'include',
     'C50*',
     'C50*',
     'exact',
     ''),
(30,
     1,
     'surg',
     'include',
     '36.1',
     '36.1',
     'exact',
     ''),
(31,
     1,
     'dx_pri',
     'include',
     'C18',
     'C18',
     'exact',
     ''),
(
32,
1,
'dx_pri',
'include',
'E10.300x053+H36.0*',
'E10.300X053',
'exact',
''
),
(
32,
1,
'dx_pri',
'include',
'E10.300x053+H36.0*',
'H36.0*',
'exact',
''
),
(
32,
1,
'dx_pri',
'include',
'E11.300x053+H36.0*',
'E11.300X053',
'exact',
''
),
(
32,
1,
'dx_pri',
'include',
'E11.300x053+H36.0*',
'H36.0*',
'exact',
''
),
(
32,
1,
'dx_pri',
'include',
'E14.300x053+H36.0*',
'E14.300X053',
'exact',
''
),
(
32,
1,
'dx_pri',
'include',
'E14.300x053+H36.0*',
'H36.0*',
'exact',
''
),
(
32,
1,
'dx_pri',
'include',
'H33.0-H33.5',
'H33.0',
'range',
'H33.5'
),
(
32,
1,
'dx_pri',
'include',
'H59.800x009',
'H59.800X009',
'exact',
''
),
(
32,
1,
'dx_pri',
'include',
'H59.800x010',
'H59.800X010',
'exact',
''
),
(33,
     1,
     'surg',
     'include',
     '74.0',
     '74.0',
     'exact',
     ''),
(33,
     1,
     'surg',
     'include',
     '74.1',
     '74.1',
     'exact',
     ''),
(33,
     1,
     'surg',
     'include',
     '74.2',
     '74.2',
     'exact',
     ''),
(33,
     1,
     'surg',
     'include',
     '74.4',
     '74.4',
     'exact',
     ''),
(33,
     1,
     'surg',
     'include',
     '74.99',
     '74.99',
     'exact',
     ''),
(34,
     1,
     'dx_pri',
     'include',
     'C53*',
     'C53*',
     'exact',
     ''),
(
35,
1,
'dx_pri',
'include',
'Q65.0-Q65.6',
'Q65.0',
'range',
'Q65.6'
),
(
35,
1,
'dx_pri',
'include',
'Q65.8',
'Q65.8',
'exact',
''
),
(
35,
1,
'dx_pri',
'include',
'Q65.9',
'Q65.9',
'exact',
''
),
(36,
     1,
     'surg',
     'include',
     '23.5',
     '23.5',
     'exact',
     ''),
(36,
     1,
     'surg',
     'include',
     '23.6',
     '23.6',
     'exact',
     ''),
(36,
     1,
     'surg',
     'include',
     '76.09',
     '76.09',
     'exact',
     ''),
(36,
     1,
     'surg',
     'include',
     '76.91',
     '76.91',
     'exact',
     ''),
(36,
     1,
     'surg',
     'include',
     '76.92',
     '76.92',
     'exact',
     ''),
(36,
     1,
     'surg',
     'include',
     '22.79',
     '22.79',
     'exact',
     ''),
(37,
     1,
     'dx_pri',
     'include',
     'O00*',
     'O00*',
     'exact',
     ''),
(38,
     1,
     'surg',
     'include',
     '39.71',
     '39.71',
     'exact',
     ''),
(38,
     1,
     'surg',
     'include',
     '39.73',
     '39.73',
     'exact',
     ''),
(38,
     1,
     'surg',
     'include',
     '39.78',
     '39.78',
     'exact',
     ''),
(39,
     1,
     'dx_pri',
     'include',
     'C16*',
     'C16*',
     'exact',
     ''),
(40,
     1,
     'dx_pri',
     'include',
     'C71',
     'C71',
     'exact',
     ''),
(41,
     1,
     'dx_pri',
     'include',
     'C34*',
     'C34*',
     'exact',
     ''),
(
42,
1,
'dx_pri',
'include',
'C70.0',
'C70.0',
'exact',
''
),
(
42,
1,
'dx_pri',
'include',
'C70.9',
'C70.9',
'exact',
''
),
(
42,
1,
'dx_pri',
'include',
'D32.0',
'D32.0',
'exact',
''
),
(
42,
1,
'dx_pri',
'include',
'D32.9',
'D32.9',
'exact',
''
),
(
42,
1,
'dx_pri',
'include',
'D42.0',
'D42.0',
'exact',
''
),
(
42,
1,
'dx_pri',
'include',
'D42.9',
'D42.9',
'exact',
''
),
(43,
     1,
     'surg',
     'include',
     '35.23',
     '35.23',
     'exact',
     ''),
(43,
     1,
     'surg',
     'include',
     '35.24',
     '35.24',
     'exact',
     ''),
(
43,
1,
'surg',
'include',
'35.9700x001',
'35.9700X001',
'exact',
''
),
(
43,
1,
'surg',
'include',
'35.9700x002',
'35.9700X002',
'exact',
''
),
(
44,
1,
'dx_pri',
'include',
'H40.2',
'H40.2',
'exact',
''
),
(
45,
1,
'dx_pri',
'include',
'D11.0',
'D11.0',
'exact',
''
),
(45,
     1,
     'dx_pri',
     'include',
     'C07',
     'C07',
     'exact',
     ''),
(
46,
1,
'dx_pri',
'include',
'D35.2',
'D35.2',
'exact',
''
),
(
46,
1,
'dx_pri',
'include',
'C75.1',
'C75.1',
'exact',
''
),
(
46,
1,
'dx_pri',
'include',
'D44.3',
'D44.3',
'exact',
''
),
(
46,
1,
'dx_pri',
'include',
'E22.0',
'E22.0',
'exact',
''
),
(
46,
1,
'dx_pri',
'include',
'E23.6',
'E23.6',
'exact',
''
),
(47,
     1,
     'dx_pri',
     'include',
     'C73*',
     'C73*',
     'exact',
     ''),
(48,
     1,
     'surg',
     'include',
     '00.7',
     '00.7',
     'exact',
     ''),
(
48,
1,
'surg',
'include',
'81.51-81.53',
'81.51',
'range',
'81.53'
),
(
49,
1,
'surg',
'include',
'00.80-00.84',
'00.80',
'range',
'00.84'
),
(49,
     1,
     'surg',
     'include',
     '81.54',
     '81.54',
     'exact',
     ''),
(49,
     1,
     'surg',
     'include',
     '81.55',
     '81.55',
     'exact',
     ''),
(50,
     1,
     'dx_pri',
     'include',
     'D34',
     'D34',
     'exact',
     ''),
(
50,
1,
'dx_pri',
'include',
'E04.0',
'E04.0',
'exact',
''
),
(
50,
1,
'dx_pri',
'include',
'E04.1',
'E04.1',
'exact',
''
),
(
50,
1,
'dx_pri',
'include',
'E04.2',
'E04.2',
'exact',
''
),
(
50,
1,
'dx_pri',
'include',
'E04.9',
'E04.9',
'exact',
''
),
(50,
     1,
     'dx_any',
     'exclude',
     'C73',
     'C73',
     'exact',
     ''),
(
50,
1,
'dx_any',
'exclude',
'C79.805',
'C79.805',
'exact',
''
),
(
50,
1,
'dx_any',
'exclude',
'C85.900x036',
'C85.900X036',
'exact',
''
),
(51,
     1,
     'dx_pri',
     'include',
     'C01',
     'C01',
     'exact',
     ''),
(51,
     1,
     'dx_pri',
     'include',
     'C02',
     'C02',
     'exact',
     ''),
(52,
     1,
     'dx_pri',
     'include',
     'D25*',
     'D25*',
     'exact',
     ''),
(53,
     1,
     'surg',
     'include',
     '35.53',
     '35.53',
     'exact',
     ''),
(53,
     1,
     'surg',
     'include',
     '35.55',
     '35.55',
     'exact',
     ''),
(53,
     1,
     'surg',
     'include',
     '35.62',
     '35.62',
     'exact',
     ''),
(53,
     1,
     'surg',
     'include',
     '35.72',
     '35.72',
     'exact',
     '');
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_surg_rule_meta;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_surg_rule_meta (
rule_id int,
target_flag varchar(64),
target_table varchar(16),
skip_flag varchar(8),
skip_reason varchar(256)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_surg_rule_meta (
rule_id,
target_flag,
target_table,
skip_flag,
skip_reason
)
VALUES
(1,
     'ADM_AECOPD_FLAG',
     'enc',
     '0',
     ''),
(2,
     'ADM_AF_FLAG',
     'enc',
     '0',
     ''),
(3,
     'ADM_STEMI_FLAG',
     'enc',
     '0',
     ''),
(4,
     'STG_APL_INIT_TX_FLAG',
     'enc',
     '0',
     ''),
(5,
     'STG_ALL_INIT_TX_FLAG',
     'enc',
     '0',
     ''),
(6,
     'ADM_CAP_FLAG',
     'enc',
     '0',
     ''),
(7,
     'ADM_CAP2_FLAG',
     'enc',
     '0',
     ''),
(8,
     'ADM_CAC_FLAG',
     'enc',
     '0',
     ''),
(9,
     'ADM_CAC2_FLAG',
     'enc',
     '0',
     ''),
(10,
     'ADM_CSE_FLAG',
     'enc',
     '0',
     ''),
(11,
     'ADM_DKD_FLAG',
     'enc',
     '0',
     ''),
(12,
     'ADM_HF_FLAG',
     'enc',
     '0',
     ''),
(13,
     'STG_HBV_BLOCK_FLAG',
     'enc',
     '0',
     ''),
(14,
     'ADM_ICH_FLAG',
     'enc',
     '0',
     ''),
(15,
     'ADM_STK_FLAG',
     'enc',
     '0',
     ''),
(16,
     'ADM_PD_FLAG',
     'enc',
     '0',
     ''),
(17,
     'ADM_HBIPS_FLAG',
     'enc',
     '0',
     ''),
(18,
     'STG_SAP_INIT_TX_FLAG',
     'enc',
     '0',
     ''),
(19,
     'STG_SEPSIS_FLAG',
     'enc',
     '0',
     ''),
(20,
     'ADM_TIA_FLAG',
     'enc',
     '0',
     ''),
(21,
     'STG_ESRD_HD_FLAG',
     'enc',
     '0',
     ''),
(22,
     'STG_ESRD_PD_FLAG',
     'enc',
     '0',
     ''),
(23,
     'SQC_PIP_FLAG',
     'enc',
     '0',
     ''),
(24,
     'SQC_VTE_FLAG',
     'enc',
     '0',
     ''),
(25,
     'SQC_VTE_FLAG',
     'enc',
     '0',
     ''),
(26,
     'SURG_ASAH_FLAG',
     'surg',
     '0',
     ''),
(27,
     'SURG_ASD_FLAG',
     'surg',
     '0',
     ''),
(28,
     'SURG_AVR_FLAG',
     'surg',
     '0',
     ''),
(29,
     'SURG_BC_FLAG',
     'surg',
     '0',
     ''),
(30,
     'SURG_CABG_FLAG',
     'surg',
     '0',
     ''),
(31,
     'SURG_CC_FLAG',
     'surg',
     '0',
     ''),
(32,
     'SURG_RD_FLAG',
     'surg',
     '0',
     ''),
(33,
     'SURG_CS_FLAG',
     'surg',
     '0',
     ''),
(34,
     'SURG_COC_FLAG',
     'surg',
     '0',
     ''),
(35,
     'SURG_DDH_FLAG',
     'surg',
     '0',
     ''),
(36,
     'SURG_OIT_FLAG',
     'surg',
     '0',
     ''),
(37,
     'SURG_EP_FLAG',
     'surg',
     '0',
     ''),
(38,
     'SURG_EVAR_FLAG',
     'surg',
     '0',
     ''),
(39,
     'SURG_GC_FLAG',
     'surg',
     '0',
     ''),
(40,
     'SURG_GLI_FLAG',
     'surg',
     '0',
     ''),
(41,
     'SURG_LC_FLAG',
     'surg',
     '0',
     ''),
(42,
     'SURG_MEN_FLAG',
     'surg',
     '0',
     ''),
(43,
     'SURG_MVR_FLAG',
     'surg',
     '0',
     ''),
(44,
     'SURG_PACG_FLAG',
     'surg',
     '0',
     ''),
(45,
     'SURG_PT_FLAG',
     'surg',
     '0',
     ''),
(46,
     'SURG_PA_FLAG',
     'surg',
     '0',
     ''),
(47,
     'SURG_TC_FLAG',
     'surg',
     '0',
     ''),
(48,
     'SURG_THR_FLAG',
     'surg',
     '0',
     ''),
(49,
     'SURG_TKR_FLAG',
     'surg',
     '0',
     ''),
(50,
     'SURG_TN_FLAG',
     'surg',
     '0',
     ''),
(51,
     'SURG_TCSS_FLAG',
     'surg',
     '0',
     ''),
(52,
     'SURG_UM_FLAG',
     'surg',
     '0',
     ''),
(53,
     'SURG_VSD_FLAG',
     'surg',
     '0',
     '');
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_surg_main;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_surg_main (
ENCOUNTER_ID varchar(64),
SOURCE_ENCOUNTER_ID numeric,
SOURCE_HOSPITAL_SOID numeric,
PERSON_ID numeric,
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
HOSPITAL_AREA_ID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_surg_main (
ENCOUNTER_ID,
SOURCE_ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
PERSON_ID,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
HOSPITAL_AREA_ID,
SYS_SOID
)
SELECT
DISTINCT CAST(ie.encounter_id AS VARCHAR),
ie.encounter_id,
ie.hospital_soid,
ie.person_id,
CAST(COALESCE(org.id,
     '1') AS VARCHAR),
CAST(hos.id AS VARCHAR),
CAST(ie.source_hospital_area_id AS VARCHAR),
'WIN60'
FROM
ods_win60.inpatient_encounter ie
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx ON dx.encounter_id = ie.encounter_id
AND dx.hospital_soid = ie.hospital_soid
LEFT JOIN ods_wn_sm.th_busi_operation_info op ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.discharged_from_hospital_at IS NOT NULL
AND COALESCE(ie.is_del,
     0) = 0
AND (
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
);
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_surg_dx_raw;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_surg_dx_raw (
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
code_norm varchar(128),
dx_scope varchar(16)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_surg_dx_raw
SELECT
DISTINCT m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
UPPER(
REPLACE(TRIM(CAST(dx.diagnosis_no AS VARCHAR)),
     ' ',
     '')
),
CASE
WHEN dx.diagnosis_pri_sec_code = 98451 
THEN 'dx_pri'
ELSE 'dx_any'
END
FROM
tmp.tmp_inp_qctag_sg_dise_surg_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON dx.encounter_id = m.SOURCE_ENCOUNTER_ID
AND dx.hospital_soid = m.SOURCE_HOSPITAL_SOID
WHERE
COALESCE(dx.is_del,
     0) = 0
AND COALESCE(CAST(dx.diagnosis_no AS VARCHAR),
     '') <> '';
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_surg_surg_raw;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_surg_surg_raw (
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
code_norm varchar(128)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_surg_surg_raw
SELECT
DISTINCT m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
UPPER(
REPLACE(TRIM(CAST(op.designedoptcode AS VARCHAR)),
     ' ',
     '')
)
FROM
tmp.tmp_inp_qctag_sg_dise_surg_main m
INNER JOIN ods_win60.inpatient_encounter ie ON ie.encounter_id = m.SOURCE_ENCOUNTER_ID
AND ie.hospital_soid = m.SOURCE_HOSPITAL_SOID
INNER JOIN ods_wn_sm.th_busi_operation_info op ON ie.inpat_enc_reg_seq_no = op.inhospitalno
WHERE
COALESCE(op.lake_del_flag,
     0) = 0
AND COALESCE(CAST(op.designedoptcode AS VARCHAR),
     '') <> '';
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_surg_code_hit;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_surg_code_hit (
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
rule_id int,
branch_id int,
group_key varchar(32),
polarity varchar(16)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_surg_code_hit
SELECT
DISTINCT d.ENCOUNTER_ID,
d.HOSP_SCOPE_SOID,
d.SYS_SOID,
rc.rule_id,
rc.branch_id,
rc.group_key,
rc.polarity
FROM
tmp.tmp_inp_qctag_sg_dise_surg_dx_raw d
INNER JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_code rc ON rc.group_key = 'dx_any'
AND rc.polarity = 'include'
WHERE
(
(
rc.match_kind = 'exact'
AND d.code_norm = rc.code_norm
)
OR (
rc.match_kind = 'prefix'
AND d.code_norm LIKE rc.code_norm || '%'
)
OR (
rc.match_kind = 'range'
AND (
(
d.code_norm >= rc.code_norm
AND d.code_norm <= rc.range_end
)
OR d.code_norm LIKE rc.code_norm || '%'
)
)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_surg_code_hit
SELECT
DISTINCT d.ENCOUNTER_ID,
d.HOSP_SCOPE_SOID,
d.SYS_SOID,
rc.rule_id,
rc.branch_id,
rc.group_key,
rc.polarity
FROM
tmp.tmp_inp_qctag_sg_dise_surg_dx_raw d
INNER JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_code rc ON rc.group_key = 'dx_pri'
AND rc.polarity = 'include'
WHERE
d.dx_scope = 'dx_pri'
AND (
(
rc.match_kind = 'exact'
AND d.code_norm = rc.code_norm
)
OR (
rc.match_kind = 'prefix'
AND d.code_norm LIKE rc.code_norm || '%'
)
OR (
rc.match_kind = 'range'
AND (
(
d.code_norm >= rc.code_norm
AND d.code_norm <= rc.range_end
)
OR d.code_norm LIKE rc.code_norm || '%'
)
)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_surg_code_hit
SELECT
DISTINCT d.ENCOUNTER_ID,
d.HOSP_SCOPE_SOID,
d.SYS_SOID,
rc.rule_id,
rc.branch_id,
rc.group_key,
rc.polarity
FROM
tmp.tmp_inp_qctag_sg_dise_surg_dx_raw d
INNER JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_code rc ON rc.group_key = 'dx_sec'
AND rc.polarity = 'include'
WHERE
d.dx_scope = 'dx_any'
AND (
(
rc.match_kind = 'exact'
AND d.code_norm = rc.code_norm
)
OR (
rc.match_kind = 'prefix'
AND d.code_norm LIKE rc.code_norm || '%'
)
OR (
rc.match_kind = 'range'
AND (
(
d.code_norm >= rc.code_norm
AND d.code_norm <= rc.range_end
)
OR d.code_norm LIKE rc.code_norm || '%'
)
)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_surg_code_hit
SELECT
DISTINCT s.ENCOUNTER_ID,
s.HOSP_SCOPE_SOID,
s.SYS_SOID,
rc.rule_id,
rc.branch_id,
rc.group_key,
rc.polarity
FROM
tmp.tmp_inp_qctag_sg_dise_surg_surg_raw s
INNER JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_code rc ON rc.group_key = 'surg'
AND rc.polarity = 'include'
WHERE
(
(
rc.match_kind = 'exact'
AND s.code_norm = rc.code_norm
)
OR (
rc.match_kind = 'prefix'
AND s.code_norm LIKE rc.code_norm || '%'
)
OR (
rc.match_kind = 'range'
AND (
(
s.code_norm >= rc.code_norm
AND s.code_norm <= rc.range_end
)
OR s.code_norm LIKE rc.code_norm || '%'
)
)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_surg_code_hit
SELECT
DISTINCT s.ENCOUNTER_ID,
s.HOSP_SCOPE_SOID,
s.SYS_SOID,
rc.rule_id,
rc.branch_id,
rc.group_key,
rc.polarity
FROM
tmp.tmp_inp_qctag_sg_dise_surg_surg_raw s
INNER JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_code rc ON rc.group_key = 'proc'
AND rc.polarity = 'include'
WHERE
(
(
rc.match_kind = 'exact'
AND s.code_norm = rc.code_norm
)
OR (
rc.match_kind = 'prefix'
AND s.code_norm LIKE rc.code_norm || '%'
)
OR (
rc.match_kind = 'range'
AND (
(
s.code_norm >= rc.code_norm
AND s.code_norm <= rc.range_end
)
OR s.code_norm LIKE rc.code_norm || '%'
)
)
);
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_surg_rule_hit;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_surg_rule_hit (
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
rule_id int,
target_flag varchar(64),
rule_ok int
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_surg_rule_hit
SELECT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
rm.rule_id,
rm.target_flag,
CASE
WHEN MAX(
CASE
WHEN h.ENCOUNTER_ID IS NOT NULL 
THEN 1
ELSE 0
END
) = 1 
THEN 1
ELSE 0
END
FROM
tmp.tmp_inp_qctag_sg_dise_surg_main m
INNER JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_meta rm ON rm.skip_flag = '0'
AND rm.target_table = 'surg'
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_code_hit h ON h.ENCOUNTER_ID = m.ENCOUNTER_ID
AND h.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND h.SYS_SOID = m.SYS_SOID
AND h.rule_id = rm.rule_id
AND h.polarity = 'include'
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
rm.rule_id,
rm.target_flag;
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_surg_op_elective;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_surg_op_elective (
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
elective_hit int
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_surg_op_elective
SELECT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
MAX(
CASE
WHEN COALESCE(op.emergency,
     0) = 0 
THEN 1
ELSE 0
END
)
FROM
tmp.tmp_inp_qctag_sg_dise_surg_main m
INNER JOIN ods_win60.inpatient_encounter ie ON ie.encounter_id = m.SOURCE_ENCOUNTER_ID
AND ie.hospital_soid = m.SOURCE_HOSPITAL_SOID
INNER JOIN ods_wn_sm.th_busi_operation_info op ON ie.inpat_enc_reg_seq_no = op.inhospitalno
WHERE
COALESCE(op.lake_del_flag,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID;
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_surg_op_compl;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_surg_op_compl (
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
compl_hit int
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_surg_op_compl
SELECT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
MAX(
CASE
WHEN dx.diagnosis_no LIKE 'T81%'
OR dx.diagnosis_no LIKE 'T88%'
OR dx.diagnosis_no LIKE 'J95%' 
THEN 1
ELSE 0
END
)
FROM
tmp.tmp_inp_qctag_sg_dise_surg_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON dx.encounter_id = m.SOURCE_ENCOUNTER_ID
AND dx.hospital_soid = m.SOURCE_HOSPITAL_SOID
WHERE
COALESCE(dx.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID;
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_surg_cost;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_surg_cost (
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
total_cost numeric(19,
     4)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_surg_cost (ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
     total_cost)
SELECT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
SUM(COALESCE(bill.aggregate_amount,
     0)) AS total_cost
FROM
tmp.tmp_inp_qctag_sg_dise_surg_main m
LEFT JOIN ods_win60.inpatient_bill bill ON bill.encounter_id = m.SOURCE_ENCOUNTER_ID
AND bill.hospital_soid = m.SOURCE_HOSPITAL_SOID
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID;
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_surg_tags;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_surg_tags (
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
AGE_GE18Y_FLAG varchar(8),
AGE_GE2Y_LT18M_FLAG varchar(8),
DDH_CHILD_FLAG varchar(8),
ICU_VTE_HIGH_RISK_FLAG varchar(8),
VALID_CASE_FLAG varchar(8),
OPER_SCHED_FLAG varchar(8),
OPER_CMPL_FLAG varchar(8),
DEATH_FLAG varchar(8),
INP_DAY_COUNT numeric(9,
     2),
ACTUAL_INPAT_DAYS numeric(9,
     2),
TOTAL_COST numeric(19,
     4),
DEATH_AT timestamp
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_surg_tags
SELECT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
CASE
WHEN EXTRACT(
YEAR
FROM
AGE(
COALESCE(ie.admitted_at,
     ie.first_admitted_to_ward_at),
CAST(ie.birth_date AS DATE)
)
) >= 18 
THEN '98175'
ELSE '98176'
END,
CASE
WHEN EXTRACT(
YEAR
FROM
AGE(
COALESCE(ie.admitted_at,
     ie.first_admitted_to_ward_at),
CAST(ie.birth_date AS DATE)
)
) >= 2
AND EXTRACT(
YEAR
FROM
AGE(
COALESCE(ie.admitted_at,
     ie.first_admitted_to_ward_at),
CAST(ie.birth_date AS DATE)
)
) < 18 
THEN '98175'
ELSE '98176'
END,
CASE
WHEN (
EXTRACT(
YEAR
FROM
AGE(
COALESCE(ie.admitted_at,
     ie.first_admitted_to_ward_at),
CAST(ie.birth_date AS DATE)
)
) * 12 + EXTRACT(
MONTH
FROM
AGE(
COALESCE(ie.admitted_at,
     ie.first_admitted_to_ward_at),
CAST(ie.birth_date AS DATE)
)
)
) >= 18
AND EXTRACT(
YEAR
FROM
AGE(
COALESCE(ie.admitted_at,
     ie.first_admitted_to_ward_at),
CAST(ie.birth_date AS DATE)
)
) <= 8 
THEN '98175'
ELSE '98176'
END,
'98176',
CASE
WHEN (
CASE
WHEN ie.discharged_from_ward_at IS NOT NULL
AND COALESCE(ie.admitted_at,
     ie.admitted_to_ward_at) IS NOT NULL 
THEN GREATEST(
0,
DATE(ie.discharged_from_ward_at) - DATE(COALESCE(ie.admitted_at,
     ie.admitted_to_ward_at))
):: numeric(9,
     2)
ELSE 0:: numeric(9,
     2)
END
) > 1
OR COALESCE(outcome_vs.value_no,
     '') NOT IN ('4',
     '5',
     '9') 
THEN '98175'
ELSE '98176'
END,
CASE
WHEN COALESCE(elec.elective_hit,
     0) = 1 
THEN '98175'
ELSE '98176'
END,
CASE
WHEN COALESCE(comp.compl_hit,
     0) = 1 
THEN '98175'
ELSE '98176'
END,
CASE
WHEN COALESCE(outcome_vs.value_no,
     '') = '5' 
THEN '98175'
ELSE '98176'
END,
(
CASE
WHEN ie.discharged_from_ward_at IS NOT NULL
AND COALESCE(ie.admitted_at,
     ie.admitted_to_ward_at) IS NOT NULL 
THEN GREATEST(
0,
DATE(ie.discharged_from_ward_at) - DATE(COALESCE(ie.admitted_at,
     ie.admitted_to_ward_at))
):: numeric(9,
     2)
ELSE 0:: numeric(9,
     2)
END
),
(
CASE
WHEN ie.discharged_from_ward_at IS NOT NULL
AND COALESCE(ie.admitted_at,
     ie.admitted_to_ward_at) IS NOT NULL 
THEN GREATEST(
0,
DATE(ie.discharged_from_ward_at) - DATE(COALESCE(ie.admitted_at,
     ie.admitted_to_ward_at))
):: numeric(9,
     2)
ELSE 0:: numeric(9,
     2)
END
),
COALESCE(cost.total_cost,
     0),
CASE
WHEN COALESCE(outcome_vs.value_no,
     '') = '5' 
THEN ie.discharged_from_hospital_at
END
FROM
tmp.tmp_inp_qctag_sg_dise_surg_main m
INNER JOIN ods_win60.inpatient_encounter ie ON ie.encounter_id = m.SOURCE_ENCOUNTER_ID
AND ie.hospital_soid = m.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_cost cost ON cost.ENCOUNTER_ID = m.ENCOUNTER_ID
AND cost.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND cost.SYS_SOID = m.SYS_SOID
LEFT JOIN public.value_set outcome_vs ON CAST(ie.discharge_outcome_code AS VARCHAR) = outcome_vs.value_id
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_op_elective elec ON elec.ENCOUNTER_ID = m.ENCOUNTER_ID
AND elec.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND elec.SYS_SOID = m.SYS_SOID
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_op_compl comp ON comp.ENCOUNTER_ID = m.ENCOUNTER_ID
AND comp.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND comp.SYS_SOID = m.SYS_SOID;
DROP TABLE
IF EXISTS tmp.tmp_inp_qctag_sg_dise_surg_final;
CREATE TABLE
tmp.tmp_inp_qctag_sg_dise_surg_final (
ENCOUNTER_ID varchar(128),
ENCOUNTER_TYPE_CODE varchar(128),
ENCOUNTER_TYPE_NO varchar(128),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(128),
FULL_NAME varchar(128),
BIRTH_DATE date,
ADMIT_AT timestamp,
DISCHARGE_AT timestamp,
SINGLE_DISEASE_FLAG varchar(128),
SINGLE_DISEASE_NO varchar(128),
SINGLE_DISEASE_NAME varchar(128),
JUDGE_DT timestamp,
JUDGE_METHOD_NO varchar(128),
JUDGE_METHOD_DESC varchar(128),
JUDGE_NOTE varchar(128),
SURG_CABG_FLAG varchar(128),
SURG_AVR_FLAG varchar(128),
SURG_MVR_FLAG varchar(128),
SURG_ASD_FLAG varchar(128),
SURG_VSD_FLAG varchar(128),
SURG_MEN_FLAG varchar(128),
SURG_GLI_FLAG varchar(128),
SURG_PA_FLAG varchar(128),
SURG_ASAH_FLAG varchar(128),
SURG_THR_FLAG varchar(128),
SURG_TKR_FLAG varchar(128),
SURG_LC_FLAG varchar(128),
SURG_TC_FLAG varchar(128),
SURG_BC_FLAG varchar(128),
SURG_GC_FLAG varchar(128),
SURG_TN_FLAG varchar(128),
SURG_CS_FLAG varchar(128),
SURG_EP_FLAG varchar(128),
SURG_UM_FLAG varchar(128),
SURG_DDH_FLAG varchar(128),
SURG_COC_FLAG varchar(128),
SURG_PACG_FLAG varchar(128),
SURG_RD_FLAG varchar(128),
SURG_PT_FLAG varchar(128),
SURG_TCSS_FLAG varchar(128),
SURG_OIT_FLAG varchar(128),
SURG_CC_FLAG varchar(128),
SURG_EVAR_FLAG varchar(128),
OPER_SCHED_FLAG varchar(128),
OPER_CMPL_FLAG varchar(128),
CURRENT_STATUS varchar(128),
HOSPITAL_AREA_ID varchar(128),
HOSPITAL_AREA_NO varchar(128),
HOSP_SCOPE_SOID varchar(128),
HOSPITAL_SOID varchar(128),
SYS_SOID varchar(128),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp,
SYS_DATA_SOURCE varchar(128),
IS_SYNC varchar(128),
LOCAL_CREATED_AT timestamp,
LOCAL_MODIFIED_AT timestamp,
SOURCE_TABLE_CREATED_AT varchar(128),
LOCAL_TABLE_CREATED_AT varchar(128)
);
INSERT INTO
tmp.tmp_inp_qctag_sg_dise_surg_final (
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
ADMIT_AT,
DISCHARGE_AT,
SINGLE_DISEASE_FLAG,
SINGLE_DISEASE_NO,
SINGLE_DISEASE_NAME,
JUDGE_DT,
JUDGE_METHOD_NO,
JUDGE_METHOD_DESC,
JUDGE_NOTE,
SURG_CABG_FLAG,
SURG_AVR_FLAG,
SURG_MVR_FLAG,
SURG_ASD_FLAG,
SURG_VSD_FLAG,
SURG_MEN_FLAG,
SURG_GLI_FLAG,
SURG_PA_FLAG,
SURG_ASAH_FLAG,
SURG_THR_FLAG,
SURG_TKR_FLAG,
SURG_LC_FLAG,
SURG_TC_FLAG,
SURG_BC_FLAG,
SURG_GC_FLAG,
SURG_TN_FLAG,
SURG_CS_FLAG,
SURG_EP_FLAG,
SURG_UM_FLAG,
SURG_DDH_FLAG,
SURG_COC_FLAG,
SURG_PACG_FLAG,
SURG_RD_FLAG,
SURG_PT_FLAG,
SURG_TCSS_FLAG,
SURG_OIT_FLAG,
SURG_CC_FLAG,
SURG_EVAR_FLAG,
OPER_SCHED_FLAG,
OPER_CMPL_FLAG,
CURRENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
CREATED_AT,
MODIFIED_AT,
SYS_DATA_SOURCE,
IS_SYNC,
LOCAL_CREATED_AT,
LOCAL_MODIFIED_AT,
SOURCE_TABLE_CREATED_AT,
LOCAL_TABLE_CREATED_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
enc_vs.value_no AS ENCOUNTER_TYPE_NO,
enc_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
CAST(ie.birth_date AS DATE) AS BIRTH_DATE,
COALESCE(ie.admitted_at,
     ie.first_admitted_to_ward_at) AS ADMIT_AT,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
'98176' AS SINGLE_DISEASE_FLAG,
CAST('NA' AS VARCHAR(32)) AS SINGLE_DISEASE_NO,
CAST('NA' AS VARCHAR(64)) AS SINGLE_DISEASE_NAME,
ie.discharged_from_hospital_at AS JUDGE_DT,
CAST('CSV_V1.5' AS VARCHAR(32)) AS JUDGE_METHOD_NO,
CAST('TERM rule seed match' AS VARCHAR(128)) AS JUDGE_METHOD_DESC,
CAST('NA' AS VARCHAR(256)) AS JUDGE_NOTE,
CASE
WHEN COALESCE(rh_30.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_CABG_FLAG,
CASE
WHEN COALESCE(rh_28.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_AVR_FLAG,
CASE
WHEN COALESCE(rh_43.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_MVR_FLAG,
CASE
WHEN COALESCE(rh_27.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_ASD_FLAG,
CASE
WHEN COALESCE(rh_53.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_VSD_FLAG,
CASE
WHEN COALESCE(rh_42.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_MEN_FLAG,
CASE
WHEN COALESCE(rh_40.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_GLI_FLAG,
CASE
WHEN COALESCE(rh_46.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_PA_FLAG,
CASE
WHEN COALESCE(rh_26.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_ASAH_FLAG,
CASE
WHEN COALESCE(rh_48.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_THR_FLAG,
CASE
WHEN COALESCE(rh_49.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_TKR_FLAG,
CASE
WHEN COALESCE(rh_41.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_LC_FLAG,
CASE
WHEN COALESCE(rh_47.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_TC_FLAG,
CASE
WHEN COALESCE(rh_29.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_BC_FLAG,
CASE
WHEN COALESCE(rh_39.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_GC_FLAG,
CASE
WHEN COALESCE(rh_50.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_TN_FLAG,
CASE
WHEN COALESCE(rh_33.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_CS_FLAG,
CASE
WHEN COALESCE(rh_37.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_EP_FLAG,
CASE
WHEN COALESCE(rh_52.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_UM_FLAG,
CASE
WHEN COALESCE(rh_35.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_DDH_FLAG,
CASE
WHEN COALESCE(rh_34.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_COC_FLAG,
CASE
WHEN COALESCE(rh_44.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_PACG_FLAG,
CASE
WHEN COALESCE(rh_32.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_RD_FLAG,
CASE
WHEN COALESCE(rh_45.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_PT_FLAG,
CASE
WHEN COALESCE(rh_51.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_TCSS_FLAG,
CASE
WHEN COALESCE(rh_36.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_OIT_FLAG,
CASE
WHEN COALESCE(rh_31.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_CC_FLAG,
CASE
WHEN COALESCE(rh_38.rule_ok,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_EVAR_FLAG,
COALESCE(tg.OPER_SCHED_FLAG,
     '98176') AS OPER_SCHED_FLAG,
COALESCE(tg.OPER_CMPL_FLAG,
     '98176') AS OPER_CMPL_FLAG,
CAST('active' AS VARCHAR(64)) AS CURRENT_STATUS,
m.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
hos.code AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
CURRENT_TIMESTAMP AS CREATED_AT,
CURRENT_TIMESTAMP AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CURRENT_TIMESTAMP AS LOCAL_CREATED_AT,
CURRENT_TIMESTAMP AS LOCAL_MODIFIED_AT,
CAST(ie.lake_modified_at AS VARCHAR(64)) AS SOURCE_TABLE_CREATED_AT,
CAST(ie.lake_modified_at AS VARCHAR(64)) AS LOCAL_TABLE_CREATED_AT
FROM
tmp.tmp_inp_qctag_sg_dise_surg_main m
INNER JOIN ods_win60.inpatient_encounter ie ON ie.encounter_id = m.SOURCE_ENCOUNTER_ID
AND ie.hospital_soid = m.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_tags tg ON tg.ENCOUNTER_ID = m.ENCOUNTER_ID
AND tg.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND tg.SYS_SOID = m.SYS_SOID
LEFT JOIN public.value_set enc_vs ON CAST(ie.encounter_type_code AS VARCHAR) = enc_vs.value_id
LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_26 ON rh_26.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_26.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_26.SYS_SOID = m.SYS_SOID
AND rh_26.rule_id = 26
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_27 ON rh_27.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_27.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_27.SYS_SOID = m.SYS_SOID
AND rh_27.rule_id = 27
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_28 ON rh_28.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_28.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_28.SYS_SOID = m.SYS_SOID
AND rh_28.rule_id = 28
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_29 ON rh_29.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_29.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_29.SYS_SOID = m.SYS_SOID
AND rh_29.rule_id = 29
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_30 ON rh_30.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_30.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_30.SYS_SOID = m.SYS_SOID
AND rh_30.rule_id = 30
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_31 ON rh_31.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_31.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_31.SYS_SOID = m.SYS_SOID
AND rh_31.rule_id = 31
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_32 ON rh_32.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_32.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_32.SYS_SOID = m.SYS_SOID
AND rh_32.rule_id = 32
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_33 ON rh_33.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_33.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_33.SYS_SOID = m.SYS_SOID
AND rh_33.rule_id = 33
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_34 ON rh_34.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_34.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_34.SYS_SOID = m.SYS_SOID
AND rh_34.rule_id = 34
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_35 ON rh_35.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_35.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_35.SYS_SOID = m.SYS_SOID
AND rh_35.rule_id = 35
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_36 ON rh_36.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_36.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_36.SYS_SOID = m.SYS_SOID
AND rh_36.rule_id = 36
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_37 ON rh_37.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_37.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_37.SYS_SOID = m.SYS_SOID
AND rh_37.rule_id = 37
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_38 ON rh_38.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_38.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_38.SYS_SOID = m.SYS_SOID
AND rh_38.rule_id = 38
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_39 ON rh_39.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_39.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_39.SYS_SOID = m.SYS_SOID
AND rh_39.rule_id = 39
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_40 ON rh_40.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_40.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_40.SYS_SOID = m.SYS_SOID
AND rh_40.rule_id = 40
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_41 ON rh_41.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_41.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_41.SYS_SOID = m.SYS_SOID
AND rh_41.rule_id = 41
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_42 ON rh_42.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_42.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_42.SYS_SOID = m.SYS_SOID
AND rh_42.rule_id = 42
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_43 ON rh_43.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_43.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_43.SYS_SOID = m.SYS_SOID
AND rh_43.rule_id = 43
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_44 ON rh_44.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_44.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_44.SYS_SOID = m.SYS_SOID
AND rh_44.rule_id = 44
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_45 ON rh_45.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_45.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_45.SYS_SOID = m.SYS_SOID
AND rh_45.rule_id = 45
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_46 ON rh_46.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_46.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_46.SYS_SOID = m.SYS_SOID
AND rh_46.rule_id = 46
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_47 ON rh_47.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_47.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_47.SYS_SOID = m.SYS_SOID
AND rh_47.rule_id = 47
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_48 ON rh_48.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_48.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_48.SYS_SOID = m.SYS_SOID
AND rh_48.rule_id = 48
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_49 ON rh_49.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_49.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_49.SYS_SOID = m.SYS_SOID
AND rh_49.rule_id = 49
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_50 ON rh_50.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_50.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_50.SYS_SOID = m.SYS_SOID
AND rh_50.rule_id = 50
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_51 ON rh_51.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_51.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_51.SYS_SOID = m.SYS_SOID
AND rh_51.rule_id = 51
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_52 ON rh_52.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_52.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_52.SYS_SOID = m.SYS_SOID
AND rh_52.rule_id = 52
LEFT JOIN tmp.tmp_inp_qctag_sg_dise_surg_rule_hit rh_53 ON rh_53.ENCOUNTER_ID = m.ENCOUNTER_ID
AND rh_53.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND rh_53.SYS_SOID = m.SYS_SOID
AND rh_53.rule_id = 53;
DELETE 
FROM
public.INP_QCTAG_SG_DISE_SURG tgt USING tmp.tmp_inp_qctag_sg_dise_surg_final src
WHERE
tgt.ENCOUNTER_ID = src.ENCOUNTER_ID
AND tgt.HOSP_SCOPE_SOID = src.HOSP_SCOPE_SOID
AND tgt.SYS_SOID = src.SYS_SOID;
INSERT INTO
public.INP_QCTAG_SG_DISE_SURG (
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
ADMIT_AT,
DISCHARGE_AT,
SINGLE_DISEASE_FLAG,
SINGLE_DISEASE_NO,
SINGLE_DISEASE_NAME,
JUDGE_DT,
JUDGE_METHOD_NO,
JUDGE_METHOD_DESC,
JUDGE_NOTE,
SURG_CABG_FLAG,
SURG_AVR_FLAG,
SURG_MVR_FLAG,
SURG_ASD_FLAG,
SURG_VSD_FLAG,
SURG_MEN_FLAG,
SURG_GLI_FLAG,
SURG_PA_FLAG,
SURG_ASAH_FLAG,
SURG_THR_FLAG,
SURG_TKR_FLAG,
SURG_LC_FLAG,
SURG_TC_FLAG,
SURG_BC_FLAG,
SURG_GC_FLAG,
SURG_TN_FLAG,
SURG_CS_FLAG,
SURG_EP_FLAG,
SURG_UM_FLAG,
SURG_DDH_FLAG,
SURG_COC_FLAG,
SURG_PACG_FLAG,
SURG_RD_FLAG,
SURG_PT_FLAG,
SURG_TCSS_FLAG,
SURG_OIT_FLAG,
SURG_CC_FLAG,
SURG_EVAR_FLAG,
OPER_SCHED_FLAG,
OPER_CMPL_FLAG,
CURRENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
CREATED_AT,
MODIFIED_AT,
SYS_DATA_SOURCE,
IS_SYNC,
LOCAL_CREATED_AT,
LOCAL_MODIFIED_AT,
SOURCE_TABLE_CREATED_AT,
LOCAL_TABLE_CREATED_AT
)
SELECT
src.ENCOUNTER_ID,
src.ENCOUNTER_TYPE_CODE,
src.ENCOUNTER_TYPE_NO,
src.ENCOUNTER_TYPE_NAME,
src.PERSON_ID,
src.FULL_NAME,
CAST(src.BIRTH_DATE AS DATE),
CAST(src.ADMIT_AT AS TIMESTAMP),
CAST(src.DISCHARGE_AT AS TIMESTAMP),
src.SINGLE_DISEASE_FLAG,
src.SINGLE_DISEASE_NO,
src.SINGLE_DISEASE_NAME,
CAST(src.JUDGE_DT AS TIMESTAMP),
src.JUDGE_METHOD_NO,
src.JUDGE_METHOD_DESC,
src.JUDGE_NOTE,
src.SURG_CABG_FLAG,
src.SURG_AVR_FLAG,
src.SURG_MVR_FLAG,
src.SURG_ASD_FLAG,
src.SURG_VSD_FLAG,
src.SURG_MEN_FLAG,
src.SURG_GLI_FLAG,
src.SURG_PA_FLAG,
src.SURG_ASAH_FLAG,
src.SURG_THR_FLAG,
src.SURG_TKR_FLAG,
src.SURG_LC_FLAG,
src.SURG_TC_FLAG,
src.SURG_BC_FLAG,
src.SURG_GC_FLAG,
src.SURG_TN_FLAG,
src.SURG_CS_FLAG,
src.SURG_EP_FLAG,
src.SURG_UM_FLAG,
src.SURG_DDH_FLAG,
src.SURG_COC_FLAG,
src.SURG_PACG_FLAG,
src.SURG_RD_FLAG,
src.SURG_PT_FLAG,
src.SURG_TCSS_FLAG,
src.SURG_OIT_FLAG,
src.SURG_CC_FLAG,
src.SURG_EVAR_FLAG,
src.OPER_SCHED_FLAG,
src.OPER_CMPL_FLAG,
src.CURRENT_STATUS,
src.HOSPITAL_AREA_ID,
src.HOSPITAL_AREA_NO,
src.HOSP_SCOPE_SOID,
src.HOSPITAL_SOID,
src.SYS_SOID,
CAST(src.IS_DEL AS SMALLINT),
CAST(src.CREATED_AT AS TIMESTAMP),
CAST(src.MODIFIED_AT AS TIMESTAMP),
src.SYS_DATA_SOURCE,
src.IS_SYNC,
CAST(src.LOCAL_CREATED_AT AS TIMESTAMP),
CAST(src.LOCAL_MODIFIED_AT AS TIMESTAMP),
src.SOURCE_TABLE_CREATED_AT,
src.LOCAL_TABLE_CREATED_AT
FROM
tmp.tmp_inp_qctag_sg_dise_surg_final src;
```

