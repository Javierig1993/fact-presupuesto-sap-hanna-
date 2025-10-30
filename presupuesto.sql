WITH PRESUPUESTO AS (
  SELECT 
    OBGT."AbsId" AS "Cod_Presupuesto",
    OBGT."AbsId" || '-' || BGT1."Instance" || '-' || BGT1."Line_ID" AS "Cod_presupuesto2",
    BGT1."Line_ID" AS "Linea_Cod_presupuesto",
    BGT1."Instance" AS "Instancia",
    OBGS."OcrCode" AS "Cod_CentroCosto",
    BGT1."AcctCode" AS "Cod_CuentaContable",
    
    TO_DATE(
      (YEAR(OBGT."FinancYear") * 10000) + ((BGT1."Line_ID" + 1) * 100) + 01,
      'YYYYMMDD'
    ) AS "Id_FechaPresupuesto",
    
    BGT1."CredLTotal" AS "Monto_PresupuestoCreditoLocal",
    BGT1."DebLTotal" AS "Monto_PresupuestoDebitoLocal",
    
    CASE WHEN OBGS."IsMain" = 'N' THEN 0 ELSE 1 END AS "Flag_EsPrincipal",
    CASE WHEN OBGS."IsMain" = 'N' THEN BGT1."CredLTotal" ELSE 0 END AS "MontoCreditoAperturadoxCentroCosto",
    CASE WHEN OBGS."IsMain" = 'N' THEN BGT1."DebLTotal" ELSE 0 END AS "MontoDebitoAperturadoxCentroCosto",
    
    SUM(CASE WHEN OBGS."IsMain" = 'N' THEN BGT1."CredLTotal" ELSE 0 END)
      OVER (PARTITION BY BGT1."AcctCode", 
            TO_DATE((YEAR(OBGT."FinancYear") * 10000) + ((BGT1."Line_ID" + 1) * 100) + 01, 'YYYYMMDD'))
      AS "TotalCreditoAperturadoxCentroCosto",
    
    SUM(CASE WHEN OBGS."IsMain" = 'N' THEN BGT1."DebLTotal" ELSE 0 END)
      OVER (PARTITION BY BGT1."AcctCode", 
            TO_DATE((YEAR(OBGT."FinancYear") * 10000) + ((BGT1."Line_ID" + 1) * 100) + 01, 'YYYYMMDD'))
      AS "TotalDebitoAperturadoxCentroCosto",
    
    OACT."FormatCode"
  FROM "TECNOFAST"."BGT1"
  INNER JOIN "TECNOFAST"."OBGT" ON BGT1."BudgId" = OBGT."AbsId"
  INNER JOIN "TECNOFAST"."OBGS" ON OBGS."AbsId" = BGT1."Instance"
  LEFT JOIN "TECNOFAST"."OACT" AS OACT ON OACT."AcctCode" = BGT1."AcctCode"
)

SELECT
  YEAR("Id_FechaPresupuesto") AS "Anio_Presupuesto",
  MONTH("Id_FechaPresupuesto") AS "Mes_Presupuesto",
  COUNT("Linea_Cod_presupuesto") AS "Cantidad_Lineas",
  
  SUM(
    CASE 
      WHEN "Flag_EsPrincipal" = 0 THEN "Monto_PresupuestoCreditoLocal"
      ELSE "Monto_PresupuestoCreditoLocal" - "TotalCreditoAperturadoxCentroCosto"
    END
  ) AS "Monto_PresupuestoCreditoLocal_Total",
  
  SUM(
    CASE 
      WHEN "Flag_EsPrincipal" = 0 THEN "Monto_PresupuestoDebitoLocal"
      ELSE "Monto_PresupuestoDebitoLocal" - "TotalDebitoAperturadoxCentroCosto"
    END
  ) AS "Monto_PresupuestoDebitoLocal_Total"

FROM PRESUPUESTO
WHERE YEAR("Id_FechaPresupuesto") = 2024

GROUP BY 
  YEAR("Id_FechaPresupuesto"),
  MONTH("Id_FechaPresupuesto")
ORDER BY 
  "Anio_Presupuesto",
  "Mes_Presupuesto";

