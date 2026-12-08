-- Step 5: 更新已存在的年报记录
UPDATE public.BLD_QCTAG_HRC hrc
SET STAT_DATE_AT           = TO_CHAR(NOW(), 'YYYY')::VARCHAR(8),
    STAT_TYPE_NO           = '03'::VARCHAR(64),
    STAT_TYPE_NAME         = '年报'::VARCHAR(64),
    STAT_SOURCE_NO         = '01'::VARCHAR(64),
    STAT_SOURCE_NAME       = '业务定期汇总'::VARCHAR(64),
    STAT_DAT_VER           = NOW(),
    DEPT_ID                = COALESCE(u.deptid::VARCHAR, ''),
    DEPT_NO                = d.deptcode,
    DEPT_NAME              = d.deptname,
    BLD_TECH_ID            = COALESCE(u.userid::VARCHAR, ''),
    BLD_TECH_NO            = u.usercode,
    BLD_TECH_NAME          = u.username,
    PROF_TECH_STAFF_FLAG   = CASE
                                 WHEN u.protitlename LIKE '%输血%' THEN '98175'::VARCHAR(8)
                                 ELSE '98176'::VARCHAR(8)
        END,
    HOSPITAL_AREA_ID       = COALESCE(d.hospitalcode, ''),
    HOSPITAL_AREA_NO       = d.hospitalcode,
    HOSP_SCOPE_SOID        = bop.parent_id,
    HOSPITAL_SOID          = bop.code,
    SYS_SOID               = 'WN_LIS'::VARCHAR(64),
    IS_DEL                 = 0::SMALLINT,
    MODIFIED_AT            = NOW(),
    LOCAL_TABLE_CREATED_AT = NOW()
FROM ods_wn_lis.xk_list xk
         INNER JOIN ods_wn_lis.sys_users u ON xk.PUBCODE = u.userid::varchar
         INNER JOIN ods_wn_lis.sys_dept d ON u.deptid = d.deptid
         INNER JOIN public.basedata_organization bop ON d.hospitalcode = bop.code
WHERE hrc.REPORT_DETAIL_ID = CONCAT_WS('_', d.deptid, d.hospitalcode, xk.applyno)
  AND hrc.SYS_SOID = 'WN_LIS'
  --AND hrc.HOSP_SCOPE_SOID = bop.PARENT_ID
  AND hrc.HOSP_SCOPE_SOID = bop.id
  --AND hrc.HOSPITAL_SOID = bop.CODE
  ;

-- Step 6: 处理年报数据（示例：插入年报记录）
INSERT INTO public.BLD_QCTAG_HRC (REPORT_DETAIL_ID,
                                  STAT_DATE_AT,
                                  STAT_TYPE_NO,
                                  STAT_TYPE_NAME,
                                  STAT_SOURCE_NO,
                                  STAT_SOURCE_NAME,
                                  STAT_DAT_VER,
                                  DEPT_ID,
                                  DEPT_NO,
                                  DEPT_NAME,
                                  BLD_TECH_ID,
                                  BLD_TECH_NO,
                                  BLD_TECH_NAME,
                                  PROF_TECH_STAFF_FLAG,
                                  HOSPITAL_AREA_ID,
                                  HOSPITAL_AREA_NO,
                                  HOSP_SCOPE_SOID,
                                  HOSPITAL_SOID,
                                  SYS_SOID,
                                  IS_DEL,
                                  CREATED_AT,
                                  MODIFIED_AT,
                                  LOCAL_TABLE_CREATED_AT)
SELECT CONCAT_WS('_', d.deptid, d.hospitalcode, xk.applyno) AS REPORT_DETAIL_ID,
       TO_CHAR(NOW(), 'YYYY')::VARCHAR(8)                   AS STAT_DATE_AT,
       '03'::VARCHAR(64)                                    AS STAT_TYPE_NO,
       '年报'::VARCHAR(64)                                  AS STAT_TYPE_NAME,
       '01'::VARCHAR(64)                                    AS STAT_SOURCE_NO,
       '业务定期汇总'::VARCHAR(64)                          AS STAT_SOURCE_NAME,
       NOW()                                                AS STAT_DAT_VER,
       COALESCE(u.deptid::VARCHAR, '')                      AS DEPT_ID,
       d.deptcode                                           AS DEPT_NO,
       d.deptname                                           AS DEPT_NAME,
       COALESCE(u.userid::VARCHAR, '')                      AS BLD_TECH_ID,
       u.usercode                                           AS BLD_TECH_NO,
       u.username                                           AS BLD_TECH_NAME,
       CASE
           WHEN u.protitlename LIKE '%输血%' THEN '98175'::VARCHAR(8)
           ELSE '98176'::VARCHAR(8)
           END                                              AS PROF_TECH_STAFF_FLAG,
       COALESCE(d.hospitalcode, '')                         AS HOSPITAL_AREA_ID,
       d.hospitalcode                                       AS HOSPITAL_AREA_NO,
       bop.id                                        AS HOSP_SCOPE_SOID,
       bop.id                                             AS HOSPITAL_SOID,
       'WN_LIS'::VARCHAR(64)                                AS SYS_SOID,
       0::SMALLINT                                          AS IS_DEL,
       NOW()                                                AS CREATED_AT,
       NOW()                                                AS MODIFIED_AT,
       NOW()                                                AS LOCAL_TABLE_CREATED_AT
FROM ods_wn_lis.xk_list xk
         INNER JOIN ods_wn_lis.sys_users u ON xk.PUBCODE = u.userid::varchar
         INNER JOIN ods_wn_lis.sys_dept d ON u.deptid = d.deptid
         INNER JOIN public.basedata_organization bop ON d.hospitalcode = bop.code
WHERE u.protitlename LIKE '%输血%'
  AND NOT EXISTS (SELECT 1
                  FROM public.BLD_QCTAG_HRC e
                  WHERE e.REPORT_DETAIL_ID = CONCAT_WS('_', d.deptid, d.hospitalcode, xk.applyno)
                    --AND e.HOSP_SCOPE_SOID = bop.parent_id
				         AND e.HOSP_SCOPE_SOID = bop.id
                    --AND e.HOSPITAL_SOID = bop.code
                    AND e.SYS_SOID = 'WN_LIS');