CLASS zcl_testttt DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.

    TYPES: BEGIN OF ty_receivable,
             belnr      TYPE char10,
             kunnr      TYPE char10,
             wrbtr      TYPE p LENGTH 9 DECIMALS 2,
             sp_gl_ind  TYPE char1,
           END OF ty_receivable,
           tt_receivable TYPE STANDARD TABLE OF ty_receivable WITH EMPTY KEY.

    METHODS:
      fill_test_data
        RETURNING VALUE(rt_data) TYPE tt_receivable,

      method_1_value_for_base
        CHANGING ct_data TYPE tt_receivable,

     method_2_loop_assigning
        CHANGING ct_data TYPE tt_receivable,

      print_table
        IMPORTING it_data  TYPE tt_receivable
                  iv_title TYPE string
                  io_out   TYPE REF TO if_oo_adt_classrun_out.

ENDCLASS.



CLASS ZCL_TESTTTT IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    DATA(lt_source) = fill_test_data( ).

    DATA(lt_method1) = lt_source.
    method_1_value_for_base( CHANGING ct_data = lt_method1 ).
    print_table(
      it_data  = lt_method1
      iv_title = |1) VALUE #( FOR ... BASE ... ) neticesi|
      io_out   = out ).

    DATA(lt_method2) = lt_source.
    method_2_loop_assigning( CHANGING ct_data = lt_method2 ).
    print_table(
      it_data  = lt_method2
      iv_title = |2) LOOP AT ... ASSIGNING FIELD-SYMBOL neticesi|
      io_out   = out ).

    IF lt_method1 = lt_method2.
      out->write( |NETICE: Her iki usul da EYNI melumati verdi.| ).
    ELSE.
      out->write( |NETICE: Neticeler FERQLIDIR!| ).
    ENDIF.

  ENDMETHOD.


  METHOD fill_test_data.
    rt_data = VALUE tt_receivable(
      ( belnr = '1000000001' kunnr = 'K0001' wrbtr = '150.00' sp_gl_ind = '' )
      ( belnr = '1000000002' kunnr = 'K0002' wrbtr = '275.50' sp_gl_ind = 'A' )
      ( belnr = '1000000003' kunnr = 'K0003' wrbtr = '999.99' sp_gl_ind = '' )
    ).
  ENDMETHOD.


  METHOD method_1_value_for_base.
    DATA(ct_data_a) = VALUE tt_receivable( FOR receivable IN ct_data
                        ( VALUE #( BASE receivable sp_gl_ind = 'E' ) ) ).
    ct_data = ct_data_a.
  ENDMETHOD.


  METHOD method_2_loop_assigning.
    LOOP AT ct_data ASSIGNING FIELD-SYMBOL(<receivable>).
      <receivable>-sp_gl_ind = 'E'.
    ENDLOOP.
  ENDMETHOD.


  METHOD print_table.
    io_out->write( iv_title ).
    io_out->write( it_data ).
    io_out->write( |--------------------------------------------------| ).
  ENDMETHOD.
ENDCLASS.
