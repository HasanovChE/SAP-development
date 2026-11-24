CLASS zcl_abap_test_cockpit DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.



  INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_ABAP_TEST_COCKPIT IMPLEMENTATION.


METHOD if_oo_adt_classrun~main.
*ls_final_print-qrcode = '02' && ls_label-exidv && c_sep && " HUnum
*                                                '04' && ls_label-matnr  && c_sep && " Prod
*                                                '05' && ls_final_print-charg && c_sep && " Batch
*                                                '06' && ls_label-sernr && c_sep && " Serial No.
*                                                '07' && lv_lifnr && c_sep && " vendor
*                                                '08' && ls_final_print-lichn && c_sep && " Supplier Batch
*                                                '09' && lv_str && c_sep. " Batch Expiry Date
*
*ls_final_print-qrcode = '02' && ls_label-exidv && c_sep && " HUnum
*                                        '04' && ls_label-matnr  && c_sep && " Prod
*                                        '05' && ls_final_print-charg && c_sep && " Batch
*                                        '06' && ls_label-sernr && c_sep &&
*                                        '07' && lv_lifnr && c_sep && " vendor
*                                        '08' && ls_final_print-lichn && c_sep && " Supplier Batch
*                                        '09' && lv_str && c_sep. " Batch Expiry Date





ENDMETHOD.
ENDCLASS.
