CLASS zcl_test_method1 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_receivable,
             belnr     TYPE char10,
             kunnr     TYPE char10,
             wrbtr     TYPE p LENGTH 9 DECIMALS 2,
             sp_gl_ind TYPE char1,
           END OF ty_receivable,
           tt_receivable TYPE STANDARD TABLE OF ty_receivable WITH EMPTY KEY.

    METHODS:
      fill_test_data RETURNING VALUE(rt_data) TYPE tt_receivable,
      method_1_value_for_base CHANGING ct_data TYPE tt_receivable.
ENDCLASS.



CLASS ZCL_TEST_METHOD1 IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA(lt_data) = fill_test_data( ).

    method_1_value_for_base( CHANGING ct_data = lt_data ).

    out->write( |1) VALUE #( FOR ... BASE ... ) neticesi| ).
    out->write( lt_data ).
  ENDMETHOD.


  METHOD fill_test_data.
    rt_data = VALUE tt_receivable(
      ( belnr = '1000000001' kunnr = 'K0001' wrbtr = '150.00' sp_gl_ind = '' )
      ( belnr = '1000000002' kunnr = 'K0002' wrbtr = '275.50' sp_gl_ind = 'A' )
      ( belnr = '1000000003' kunnr = 'K0003' wrbtr = '999.99' sp_gl_ind = '' )
    ).
  ENDMETHOD.


  METHOD method_1_value_for_base.
*    ct_data = VALUE #( FOR receivable IN ct_data
*                        ( VALUE #( BASE receivable sp_gl_ind = 'E' ) ) ).
    DATA(lt_result) = VALUE tt_receivable( FOR receivable IN ct_data
                        ( VALUE #( BASE receivable sp_gl_ind = 'E' ) ) ).
    ct_data = lt_result.
  ENDMETHOD.
ENDCLASS.
