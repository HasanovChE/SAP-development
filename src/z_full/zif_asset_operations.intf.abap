INTERFACE zif_asset_operations
  PUBLIC .


  CLASS-METHODS insert_data
           IMPORTING !iv_data_assets TYPE zassettabletype
           RAISING  zcx_invalid_status.

  METHODS:
           update_name
           IMPORTING iv_asset_id TYPE zasset_id
                     iv_asset_name TYPE zasset_name
           RAISING  zcxnotfound,



           update_status
           IMPORTING iv_asset_id TYPE zasset_id
                     iv_asset_status TYPE zasset_status
           RAISING zcx_invalid_status zcxnotfound.

ENDINTERFACE.
