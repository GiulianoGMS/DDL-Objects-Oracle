CREATE OR REPLACE PROCEDURE NAGP_CURVAABC_FAM AS

  i INTEGER := 0;

BEGIN

  FOR abc IN (
            SELECT DISTINCT /*+ DRIVING_SITE(X) */ 
                   UPPER(TRIM(X."CURVA_ABC")) Curva, "CodigoProduto"
              FROM GMR_TBL_RUPTURA_HIST@DBL_AUXNAGUMO X
             WHERE 1=1 --X."CodigoProduto" = TO_CHAR(R.SEQPRODUTO)
               AND X."DataProc" = TRUNC(SYSDATE) - 1
               AND UPPER(TRIM(X."CURVA_ABC")) IN ('A', 'B', 'C')
                  )
                  
  LOOP
            i := i + 1;
            
            UPDATE MAD_FAMSEGMENTO X
               SET X.CLASSIFCOMERCABC = abc.Curva
             WHERE X.SEQFAMILIA = (SELECT SEQFAMILIA FROM MAP_PRODUTO P WHERE P.SEQPRODUTO = abc."CodigoProduto")
             
               AND EXISTS (
                       SELECT 1
                         FROM MAP_CLASSIFABC C
                        WHERE C.CLASSIFCOMERCABC = abc.Curva
                          AND C.NROSEGMENTO = X.NROSEGMENTO);
                          
            IF i = 100 THEN COMMIT;
               i := 0;
            END IF;

    END LOOP;
    
    COMMIT;

END;
