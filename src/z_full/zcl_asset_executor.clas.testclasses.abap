*class ltcl_ definition final for testing
*  duration short
*  risk level harmless.
*
*  private section.
*    methods:
*      test_success for testing raising cx_static_check.
*
*
*      METHODS test_fail for TESTING.
*endclass.
*
*
*class ltcl_ implementation.
*
*  method test_success.
*    cl_abap_unit_assert=>fail( 'Implement your first test here' ).
*  endmethod.
*
*  method test_fail.
*
*  endmethod.
*
*endclass.





CLASS ltcl_asset_test DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA: mo_laptop TYPE REF TO zcl_laptop_asset.

    METHODS: setup.
    METHODS:
      test_invalid_status_insert FOR TESTING,
      test_update_status_success FOR TESTING,
      test_update_name_not_found FOR TESTING.
ENDCLASS.

CLASS ltcl_asset_test IMPLEMENTATION.

  METHOD setup.
    mo_laptop = NEW zcl_laptop_asset( ).
  ENDMETHOD.

  METHOD test_invalid_status_insert.
    TRY.
        DATA(lt_new_assets) = VALUE zassettabletype(
          ( asset_id = 'LAP-003' asset_name = 'ThinkPad X1' asset_status = 'H' )
        ).
        MODIFY zit_assets FROM TABLE @lt_new_assets.

        cl_abap_unit_assert=>fail( msg = 'An exception should have been raised for an invalid status.' ).

      CATCH zcx_invalid_status INTO DATA(lx_status_err).
        cl_abap_unit_assert=>assert_equals(
          exp = 'H'
          act = lx_status_err->status_value
          msg = 'The status value in the exception object must match the invalid status.'
        ).
    ENDTRY.
  ENDMETHOD.

  METHOD test_update_status_success.
    TRY.
        mo_laptop->zif_asset_operations~update_status(
          iv_asset_id     = 'LAP-003'
          iv_asset_status = 'A'
        ).

      CATCH zcx_invalid_status zcxnotfound.
        cl_abap_unit_assert=>fail( msg = 'Status update should succeed without throwing exceptions.' ).
    ENDTRY.
  ENDMETHOD.

  METHOD test_update_name_not_found.
    TRY.
        mo_laptop->zif_asset_operations~update_name(
          iv_asset_id   = 'LAP-999'
          iv_asset_name = 'New Name'
        ).

        cl_abap_unit_assert=>fail( msg = 'Updating a non-existent asset must raise ZCXNOTFOUND.' ).

      CATCH zcxnotfound INTO DATA(lx_not_found).
        cl_abap_unit_assert=>assert_bound(
          act = lx_not_found
          msg = 'Exception instance ZCXNOTFOUND must be bound.'
        ).
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
