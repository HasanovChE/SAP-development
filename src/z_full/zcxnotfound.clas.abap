CLASS zcxnotfound DEFINITION PUBLIC INHERITING FROM cx_static_check FINAL CREATE PUBLIC .
  PUBLIC SECTION.
    DATA id_value TYPE c LENGTH 10 READ-ONLY.

    METHODS constructor
      IMPORTING
        textid       LIKE textid OPTIONAL
        previous     LIKE previous OPTIONAL
        idvalue  LIKE  id_value OPTIONAL.
ENDCLASS.



CLASS ZCXNOTFOUND IMPLEMENTATION.


  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor( textid   = textid
                        previous = previous ).
    me->id_value = idvalue.
  ENDMETHOD.
ENDCLASS.
