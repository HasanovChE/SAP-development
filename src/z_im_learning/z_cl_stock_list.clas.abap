CLASS z_cl_stock_list DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .
    TYPES: BEGIN OF ts_stock,
             material TYPE i,
             quantity TYPE i,
           END OF ts_stock,

           tt_stock TYPE STANDARD TABLE OF ts_stock WITH DEFAULT KEY.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS Z_CL_STOCK_LIST IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: ls_stock      TYPE ts_stock,
          lt_stock_list TYPE tt_stock.

    DO 17 TIMES.
      ls_stock-material = sy-index. " 1, 2, 3... 17
      ls_stock-quantity = 100.
      APPEND ls_stock TO lt_stock_list.
    ENDDO.

    out->write( name = 'STOCK LIST REPORT'
                data = lt_stock_list ).

  ENDMETHOD.
ENDCLASS.
