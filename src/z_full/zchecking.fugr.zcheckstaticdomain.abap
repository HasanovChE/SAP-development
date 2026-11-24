FUNCTION zcheckstaticdomain.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(IV_ASSET_STATUS) TYPE  ZASSET_STATUS
*"  EXPORTING
*"     VALUE(RES) TYPE  ABAP_BOOL
*"----------------------------------------------------------------------
res = abap_false.

  DATA(lv_status_upper) = to_upper( iv_asset_status ).

  TRY.
      DATA(lo_elem) = CAST cl_abap_elemdescr( cl_abap_typedescr=>describe_by_name( 'ZASSET_STATUS' ) ).
      DATA(lt_fixed_values) = lo_elem->get_ddic_fixed_values( ).


      IF line_exists( lt_fixed_values[ low = lv_status_upper ] ).
        res = abap_true.
      ENDIF.

    CATCH cx_root.
      res = abap_false.
  ENDTRY.

ENDFUNCTION.
