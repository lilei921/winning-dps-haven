----病理蜡块质量标签_主表 
DROP TABLE 
  IF EXISTS tmp.PIS_WAX_main; 
 
CREATE TABLE 
  tmp.PIS_WAX_main AS 
SELECT 
  DISTINCT CAST(l.ApplyNo as varchar(64)) AS PIS_WAX_BLOCK_ID 
FROM 
  ods_wn_ris.RIS_LIST l 
  INNER JOIN ods_wn_ris.Instrument i ON l.ReportID = i.InstID 
  AND i.SubSysCode = 'RIS_BL' 
  INNER JOIN ods_wn_ris.Pis_SampleInfo si on si.ApplyNo = l.ApplyNo 
  left join ods_wn_ris.pis_GetPartProcess g2 on g2.GetPartNo = si.SeriesNo 
  and g2.status = 2 
  left join ods_wn_ris.pis_GetPartProcess g0 on g0.GetPartNo = si.SeriesNo 
  and g0.status = 0 
WHERE 
  l.lake_modified_at:: TIMESTAMP > ${QCTAG_INCREMENT_TIME} 
  or si.lake_modified_at:: TIMESTAMP > ${QCTAG_INCREMENT_TIME} 
  or g2.lake_modified_at:: TIMESTAMP > ${QCTAG_INCREMENT_TIME} 
  or g0.lake_modified_at:: TIMESTAMP > ${QCTAG_INCREMENT_TIME} --and l.deleteflag=0 and l.status=60 --需要放到最后写入正式表的时候限制，否则数据变化后无法获取，就不能删掉历史数据 
; 
 
----病理蜡块质量标签_临时表 
DROP TABLE 
  IF EXISTS tmp.PIS_WAX; 
 
CREATE TABLE 
  tmp.PIS_WAX ( 
    PIS_WAX_BLOCK_ID VARCHAR(64) NOT NULL, 
    PIS_REGISTRATION_ID VARCHAR(64) NULL, 
    PIS_SPECIMEN_ID VARCHAR(64) NULL, 
    WAX_BLOCK_NO VARCHAR(64) NULL, 
    TISSUE_NAME VARCHAR(128) NULL, 
    TISSUE_QTY INTEGER NULL, 
    TISSUE_UNIT_CODE VARCHAR(64) NULL, 
    TISSUE_UNIT_NO VARCHAR(64) NULL, 
    TISSUE_UNIT_NAME VARCHAR(128) NULL, 
    WAX_BLOCK_STATUS VARCHAR(64) NULL, 
    WAX_BLOCK_STATUS_NO VARCHAR(64) NULL, 
    WAX_BLOCK_STATUS_NAME VARCHAR(128) NULL, 
    DECALCIFICATION_FLAG VARCHAR(8) NULL, 
    RENOVATION_FLAG VARCHAR(8) NULL, 
    RESERVATION_FLAG VARCHAR(8) NULL, 
    DRAW_DOCTOR_ID VARCHAR(64) NULL, 
    DRAW_DOCTOR_NO VARCHAR(64) NULL, 
    DRAW_DOC_NAME VARCHAR(128) NULL, 
    DRAWN_AT TIMESTAMP(0) NULL, 
    DRAW_REC_DOCTOR_ID VARCHAR(64) NULL, 
    DRAW_REC_DOCTOR_NO VARCHAR(64) NULL, 
    DRAW_REC_DOCTOR_NAME VARCHAR(128) NULL, 
    DRAW_REC_AT TIMESTAMP(0) NULL, 
    DRAW_REMARK VARCHAR(256) NULL, 
    DEHYDRATE_FLAG VARCHAR(8) NULL, 
    DEHYDRATE_DOCTOR_ID VARCHAR(64) NULL, 
    DEHYDRATE_DOCTOR_NO VARCHAR(64) NULL, 
    DEHYDRATE_DOCTOR_NAME VARCHAR(128) NULL, 
    DEHYDRATE_START_AT TIMESTAMP(0) NULL, 
    DEHYDRATE_TERMINATE_AT TIMESTAMP(0) NULL, 
    EMBEDDING_DOCTOR_ID VARCHAR(64) NULL, 
    EMBEDDING_DOCTOR_NO VARCHAR(64) NULL, 
    EMBEDDING_DOCTOR_NAME VARCHAR(128) NULL, 
    EMBEDDED_AT TIMESTAMP(0) NULL, 
    HOSPITAL_SOID VARCHAR(64) NOT NULL, 
    SYS_SOID VARCHAR(64) NOT NULL, 
    IS_DEL SMALLINT DEFAULT 0 NOT NULL, 
    CREATED_AT TIMESTAMP(0) NOT NULL, 
    MODIFIED_AT TIMESTAMP(0) NOT NULL, 
    REPORT_STATUS_NO VARCHAR(64) NULL, 
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL 
  ); 
 
----插入数据(来源:RIS_LIST + 关联表) 
INSERT INTO 
  tmp.PIS_WAX( 
    PIS_WAX_BLOCK_ID, 
    PIS_REGISTRATION_ID, 
    PIS_SPECIMEN_ID, 
    WAX_BLOCK_NO, 
    TISSUE_NAME, 
    TISSUE_QTY, 
    TISSUE_UNIT_CODE, 
    TISSUE_UNIT_NO, 
    TISSUE_UNIT_NAME, 
    WAX_BLOCK_STATUS, 
    WAX_BLOCK_STATUS_NO, 
    WAX_BLOCK_STATUS_NAME, 
    DECALCIFICATION_FLAG, 
    RENOVATION_FLAG, 
    RESERVATION_FLAG, 
    DRAW_DOCTOR_ID, 
    DRAW_DOCTOR_NO, 
    DRAW_DOC_NAME, 
    DRAWN_AT, 
    DRAW_REC_DOCTOR_ID, 
    DRAW_REC_DOCTOR_NO, 
    DRAW_REC_DOCTOR_NAME, 
    DRAW_REC_AT, 
    DRAW_REMARK, 
    DEHYDRATE_FLAG, 
    DEHYDRATE_DOCTOR_ID, 
    DEHYDRATE_DOCTOR_NO, 
    DEHYDRATE_DOCTOR_NAME, 
    DEHYDRATE_START_AT, 
    DEHYDRATE_TERMINATE_AT, 
    EMBEDDING_DOCTOR_ID, 
    EMBEDDING_DOCTOR_NO, 
    EMBEDDING_DOCTOR_NAME, 
    EMBEDDED_AT, 
    HOSPITAL_SOID, 
    SYS_SOID, 
    IS_DEL, 
    CREATED_AT, 
    MODIFIED_AT, 
    REPORT_STATUS_NO, 
    HOSP_SCOPE_SOID 
  ) 
SELECT 
  CAST(si.SeriesNo as varchar(64)) AS PIS_WAX_BLOCK_ID -- 病理蜡块ID(全院唯一标识) 
, 
  CAST(l.ApplyNo as varchar(64)) AS PIS_REGISTRATION_ID -- 病理登记ID 
, 
  NULL AS PIS_SPECIMEN_ID -- 病理标本ID 
, 
  CAST(si.SeriesNo as Varchar(64)) AS WAX_BLOCK_NO -- 蜡块编号 
, 
  si.Samplename AS TISSUE_NAME -- 组织名称 
, 
  si.SampleNum AS TISSUE_QTY -- 材块数 
, 
  NULL AS TISSUE_UNIT_CODE -- 材块单位代码 
, 
  NULL AS TISSUE_UNIT_NO -- 材块单位编码 
, 
  si.SampleUnit AS TISSUE_UNIT_NAME -- 材块单位名称 
, 
  case 
    when g1.Processid is not null then '399630828' 
    when g0.Processid is not null then '399630827' 
    when g2.Processid is not null then '399630826' 
    else '399630825' 
  end AS WAX_BLOCK_STATUS -- 蜡块状态代码 
, 
  case 
    when g1.Processid is not null then '399630828' 
    when g0.Processid is not null then '399630827' 
    when g2.Processid is not null then '399630826' 
    else '399630825' 
  end AS WAX_BLOCK_STATUS_NO -- 蜡块状态编码 
, 
  case 
    when g1.Processid is not null then '已切片' 
    when g0.Processid is not null then '已包埋' 
    when g2.Processid is not null then '已脱水' 
    else '已取材' 
  end AS WAX_BLOCK_STATUS_NAME -- 蜡块状态名称 
, 
  NULL AS DECALCIFICATION_FLAG -- 需要脱钙标志 
, 
  NULL AS RENOVATION_FLAG -- 需要翻盖标志 
, 
  NULL AS RESERVATION_FLAG -- 需要保留标志 
, 
  uQC.UserID AS DRAW_DOCTOR_ID -- 取材医生标识 
, 
  uQC.ExternCode AS DRAW_DOCTOR_NO -- 取材医生编码 
, 
  uQC.UserName AS DRAW_DOC_NAME -- 取材医生名称 
, 
  si.SampleDate:: TIMESTAMP AS DRAWN_AT -- 取材日期时间 
, 
  uRC.UserID AS DRAW_REC_DOCTOR_ID -- 取材记录医生标识 
, 
  uRC.ExternCode AS DRAW_REC_DOCTOR_NO -- 取材记录医生编码 
, 
  uQC.UserName AS DRAW_REC_DOCTOR_NAME -- 取材记录医生名称 
, 
  si.SampleDate:: TIMESTAMP AS DRAW_REC_AT -- 取材记录日期时间 
, 
  si.SampleRemark AS DRAW_REMARK -- 取材备注 
, 
  case 
    when g2.ProcessID is not null then '98175' 
    else NULL 
  end AS DEHYDRATE_FLAG -- 是否脱水标志 
, 
  g2d.UserID AS DEHYDRATE_DOCTOR_ID -- 脱水医生标识 
, 
  g2d.ExternCode AS DEHYDRATE_DOCTOR_NO -- 脱水医生编码 
, 
  g2d.UserName AS DEHYDRATE_DOCTOR_NAME -- 脱水医生名称 
, 
  g2.ProcessStartDate:: TIMESTAMP AS DEHYDRATE_START_AT -- 脱水开始日期时间 
, 
  g2.ProcessDate:: TIMESTAMP AS DEHYDRATE_TERMINATE_AT -- 脱水结束日期时间 
, 
  g0d.UserID AS EMBEDDING_DOCTOR_ID -- 包埋医生标识 
, 
  g0d.ExternCode AS EMBEDDING_DOCTOR_NO -- 包埋医生编码 
, 
  g0d.UserName AS EMBEDDING_DOCTOR_NAME -- 包埋医生名称 
, 
  g0.ProcessDate:: TIMESTAMP AS EMBEDDED_AT -- 包埋日期时间 
, 
  COALESCE(BO.id, CAST(i.HOSPITALCODE AS VARCHAR)) AS HOSPITAL_SOID -- 医院SOID 
, 
  'Miis60Pro' AS SYS_SOID -- 系统SOID 
, 
  l.DeleteFlag AS IS_DEL -- 逻辑删除 
, 
  l.AcceptTime:: TIMESTAMP AS CREATED_AT -- 原始创建时间 
, 
  l.FinallyEditTime:: TIMESTAMP AS MODIFIED_AT -- 原始修改时间 
, 
  l.Status AS REPORT_STATUS_NO -- 报告状态编码 
, 
  COALESCE(BO.id, CAST(i.HOSPITALCODE AS VARCHAR)) AS HOSP_SCOPE_SOID -- 医疗机构SOID 
FROM 
  tmp.PIS_WAX_main main 
  INNER JOIN ods_wn_ris.RIS_LIST l ON main.PIS_WAX_BLOCK_ID = CAST(l.ApplyNo as varchar(64)) 
  INNER JOIN ods_wn_ris.Instrument i ON l.ReportID = i.InstID 
  AND i.SubSysCode = 'RIS_BL' 
  INNER JOIN ods_wn_ris.Pis_SampleInfo si on si.ApplyNo = l.ApplyNo 
  left join ods_wn_ris.pis_GetPartProcess g2 on g2.GetPartNo = si.SeriesNo 
  and g2.status = 2 
  left join ods_wn_ris.pis_GetPartProcess g0 on g0.GetPartNo = si.SeriesNo 
  and g0.status = 0 
  left join ods_wn_ris.pis_GetPartProcess g1 on g1.GetPartNo = si.SeriesNo 
  and g1.status = 1 
  and g1.Type >= 0 
  left join ods_wn_ris.Users uQC on uQC.UserID = si.DoctorCode 
  and uQC.HOSPITALCODE = i.HOSPITALCODE 
  left join ods_wn_ris.Users uRC on uRC.UserID = si.RecorderCode 
  and uRC.HOSPITALCODE = i.HOSPITALCODE 
  left join ods_wn_ris.Users g2d on g2d.UserID = g2.ProcessCode 
  and g2d.HOSPITALCODE = i.HOSPITALCODE 
  left join ods_wn_ris.Users g0d on g0d.UserID = g0.ProcessCode 
  and g0d.HOSPITALCODE = i.HOSPITALCODE 
  LEFT JOIN public.basedata_organization BO ON CAST(i.HOSPITALCODE AS VARCHAR) = BO.code; 
 
----删除重复数据 
DELETE FROM 
  public.PIS_WAX a 
WHERE 
  EXISTS ( 
    SELECT 
      1 
    FROM 
      tmp.PIS_WAX b 
    WHERE 
      a.PIS_WAX_BLOCK_ID = b.PIS_WAX_BLOCK_ID 
      AND a.HOSPITAL_SOID = b.HOSPITAL_SOID 
      AND a.SYS_SOID = b.SYS_SOID 
  ); 
 
----插入数据到目标表 
INSERT INTO 
  public.PIS_WAX ( 
    PIS_WAX_BLOCK_ID, 
    PIS_REGISTRATION_ID, 
    PIS_SPECIMEN_ID, 
    WAX_BLOCK_NO, 
    TISSUE_NAME, 
    TISSUE_QTY, 
    TISSUE_UNIT_CODE, 
    TISSUE_UNIT_NO, 
    TISSUE_UNIT_NAME, 
    WAX_BLOCK_STATUS, 
    WAX_BLOCK_STATUS_NO, 
    WAX_BLOCK_STATUS_NAME, 
    DECALCIFICATION_FLAG, 
    RENOVATION_FLAG, 
    RESERVATION_FLAG, 
    DRAW_DOCTOR_ID, 
    DRAW_DOCTOR_NO, 
    DRAW_DOC_NAME, 
    DRAWN_AT, 
    DRAW_REC_DOCTOR_ID, 
    DRAW_REC_DOCTOR_NO, 
    DRAW_REC_DOCTOR_NAME, 
    DRAW_REC_AT, 
    DRAW_REMARK, 
    DEHYDRATE_FLAG, 
    DEHYDRATE_DOCTOR_ID, 
    DEHYDRATE_DOCTOR_NO, 
    DEHYDRATE_DOCTOR_NAME, 
    DEHYDRATE_START_AT, 
    DEHYDRATE_TERMINATE_AT, 
    EMBEDDING_DOCTOR_ID, 
    EMBEDDING_DOCTOR_NO, 
    EMBEDDING_DOCTOR_NAME, 
    EMBEDDED_AT, 
    HOSPITAL_SOID, 
    SYS_SOID, 
    IS_DEL, 
    CREATED_AT, 
    MODIFIED_AT, 
    HOSP_SCOPE_SOID, 
    LOCAL_TABLE_CREATED_AT 
  ) 
SELECT 
  PIS_WAX_BLOCK_ID, 
  PIS_REGISTRATION_ID, 
  PIS_SPECIMEN_ID, 
  WAX_BLOCK_NO, 
  TISSUE_NAME, 
  TISSUE_QTY, 
  TISSUE_UNIT_CODE, 
  TISSUE_UNIT_NO, 
  TISSUE_UNIT_NAME, 
  WAX_BLOCK_STATUS, 
  WAX_BLOCK_STATUS_NO, 
  WAX_BLOCK_STATUS_NAME, 
  DECALCIFICATION_FLAG, 
  RENOVATION_FLAG, 
  RESERVATION_FLAG, 
  DRAW_DOCTOR_ID, 
  DRAW_DOCTOR_NO, 
  DRAW_DOC_NAME, 
  DRAWN_AT, 
  DRAW_REC_DOCTOR_ID, 
  DRAW_REC_DOCTOR_NO, 
  DRAW_REC_DOCTOR_NAME, 
  DRAW_REC_AT, 
  DRAW_REMARK, 
  DEHYDRATE_FLAG, 
  DEHYDRATE_DOCTOR_ID, 
  DEHYDRATE_DOCTOR_NO, 
  DEHYDRATE_DOCTOR_NAME, 
  DEHYDRATE_START_AT, 
  DEHYDRATE_TERMINATE_AT, 
  EMBEDDING_DOCTOR_ID, 
  EMBEDDING_DOCTOR_NO, 
  EMBEDDING_DOCTOR_NAME, 
  EMBEDDED_AT, 
  HOSPITAL_SOID, 
  SYS_SOID, 
  IS_DEL, 
  CREATED_AT, 
  MODIFIED_AT, 
  HOSP_SCOPE_SOID, 
  CURRENT_TIMESTAMP AS LOCAL_TABLE_CREATED_AT 
FROM 
  tmp.PIS_WAX 
where 
  IS_DEL = 0 
  and REPORT_STATUS_NO = '60' --需要放到最后写入正式表的时候限制，否则数据变化后无法获取，就不能删掉历史数据 
;