FUNCTION conversion_exit_zsign_output.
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


  output = |-0{ input }0-|.

ENDFUNCTION.
