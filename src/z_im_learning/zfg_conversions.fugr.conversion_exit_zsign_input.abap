FUNCTION CONVERSION_EXIT_ZSIGN_INPUT.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(INPUT) TYPE  STRING
*"  EXPORTING
*"     VALUE(OUTPUT) TYPE  STRING
*"----------------------------------------------------------------------

  CLEAR output.

  IF input IS INITIAL.
    RETURN.
  ENDIF.

  DATA: lv_input TYPE string.
  lv_input = CONDENSE( input ).

  DATA(lv_output) = reverse( lv_input ).

  output = lv_output.
ENDFUNCTION.
