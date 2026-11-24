CLASS zcx_invalid_status DEFINITION PUBLIC INHERITING FROM cx_static_check FINAL CREATE PUBLIC .
  PUBLIC SECTION.
    DATA status_value TYPE zasset_status READ-ONLY.

    METHODS constructor
      IMPORTING
        textid       LIKE textid OPTIONAL
        previous     LIKE previous OPTIONAL
        status_value TYPE  zasset_status       OPTIONAL.
ENDCLASS.



CLASS ZCX_INVALID_STATUS IMPLEMENTATION.


  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor( textid   = textid
                        previous = previous ).
    me->status_value = status_value.
  ENDMETHOD.
ENDCLASS.
