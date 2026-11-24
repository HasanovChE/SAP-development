CLASS zcl_asset_executor DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_ASSET_EXECUTOR IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    TRY.
        " 1. Define the mock data with invalid statuses ('H' and 'K')
        DATA(lt_new_assets) = VALUE zassettabletype(
          ( asset_id = 'LAP-111' asset_name = 'ThinkPad X1 PRVZ' asset_status = 'A' )
*          ( asset_id = 'PHN-000' asset_name = 'iPhone 15674'  asset_status = 'A' )
*          ( asset_id = 'PHN-0004' asset_name = 'iPhone 16674'  asset_status = 'A' )
*
*           ( asset_id = 'PHN-566' asset_name = 'iPhone 1664'  asset_status = 'A' )
        ).

        " 2. CALL your validation/processing method here instead of a direct MODIFY
        zcl_base_asset=>zif_asset_operations~insert_data(
          !iv_data_assets = lt_new_assets
        ).

        out->write( 'Initial data inserted successfully.' ).

      CATCH zcx_invalid_status INTO DATA(lx_status_err).
        " 3. Catch works perfectly now because the internal method raises it
        MESSAGE e001(zmc_asset2) WITH lx_status_err->status_value INTO DATA(lv_msg_status).
        out->write( lv_msg_status ).
    ENDTRY.

    DATA(lo_laptop) = NEW zcl_laptop_asset( ).

    TRY.
        TRY.
            lo_laptop->zif_asset_operations~update_status(
              iv_asset_id = 'LAP-003455'
              iv_asset_status   = 'A'
            ).
            out->write( 'Laptop status updated.' ).

          CATCH zcxnotfound INTO DATA(lx_status_err_).
            MESSAGE e002(zmc_asset2) WITH lx_status_err_->id_value INTO DATA(lv_msg_notfound).
            out->write( lv_msg_notfound ).
        ENDTRY.

      CATCH zcx_invalid_status INTO DATA(lx_status_errr).
        MESSAGE e001(zmc_asset2) WITH lx_status_errr->status_value INTO DATA(lv_msg_status2).
        out->write( lv_msg_status2 ).
    ENDTRY.

    TRY.
        lo_laptop->zif_asset_operations~update_name(
          iv_asset_id = 'LAP-003455'
          iv_asset_name   = 'New NameeWSWSWS'
        ).
        out->write( 'Laptop name updated.' ).

      CATCH zcxnotfound INTO DATA(lx_status_err2).
        MESSAGE e002(zmc_asset2) WITH lx_status_err2->id_value INTO DATA(lv_msg_notfound1).
        out->write( lv_msg_notfound1 ).
    ENDTRY.


    SELECT *
      FROM zi_it_assets
      INTO TABLE @DATA(lt_cds_results).

    out->write( 'Current Asset Inventory:' ).
    out->write( lt_cds_results ).



  ENDMETHOD.
ENDCLASS.
