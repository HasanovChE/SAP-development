CLASS z_cl_helloworld DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .


  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS Z_CL_HELLOWORLD IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    out->write( 'Hello World!' ).


    DATA: lv_original   TYPE string VALUE 'ABAP',
          lv_output_res TYPE string,
          lv_user_input TYPE string,
          lv_input_res  TYPE string.

    CALL FUNCTION 'CONVERSION_EXIT_ZSIGN_OUTPUT'
      EXPORTING
        input  = lv_original
      IMPORTING
        output = lv_output_res.

    out->write( '===== OUTPUT MODULU TESTI =====' ).
    out->write( |İlkin Məlumat: { lv_original }| ).
    out->write( |Konversiyadan Sonra Çıxış: { lv_output_res }| ).


    lv_user_input = 'WORLD'.

    CALL FUNCTION 'CONVERSION_EXIT_ZSIGN_INPUT'
      EXPORTING
        input  = lv_user_input
      IMPORTING
        output = lv_input_res.

    out->write( '===== INPUT MODULU TESTİ =====' ).
    out->write( |İstifadəçi Daxil Edib: { lv_user_input }| ).
    out->write( |Sistemə Yazılan Format: { lv_input_res }| ).

  ENDMETHOD.
ENDCLASS.
